/*
 * apex: the army model bridge inside the AI (AI option "armynet", his 11-23: "set it up so my next game online could be
 * with the armynet"). The dev gadget game-patches/gadgets/dev_armynet.lua did this from synced Lua, which a hosted
 * multiplayer game cannot load; here the AI does it host-side:
 *   - armynet-t<team>/armynet_static.txt once: map size, unit types (id, name, class; tools/armynet/serve.py fills the
 *     stats from runtime/armynet/defs.json by the recorder's own formula), ally teams, teams, holder, metal spots,
 *     heights -- the gadget's line format;
 *   - armynet_state.txt every 10 frames: every unit this side sees (own and allied in full, enemies in sight or on
 *     radar as the AI is told of them -- no hidden information), with this side's sight bits, and the hits taken;
 *   - armynet_orders.txt from serve.py: orders for the units the model holds;
 *   - the model's units (mobile, armed or a sensor, not the commander, a builder or a scout) are taken off the AI's
 *     own control when they finish, as the gadget's disableAiControl mark did.
 * Orders go out as ordinary unit commands (netted, desync-safe); the files are host-local.
 */

// included at the end of CircuitAI.cpp (a new .cpp is not picked up without a CMake reconfigure)
#include "CircuitAI.h"
#include "resource/MetalManager.h"
#include "terrain/TerrainManager.h"
#include "unit/CircuitUnit.h"
#include "unit/ally/AllyUnit.h"
#include "unit/ally/AllyTeam.h"
#include "unit/enemy/EnemyUnit.h"
#include "task/UnitTask.h"
#include "util/Utils.h"

#include "Game.h"
#include "Unit.h"
#include "UnitDef.h"
#include "WeaponMount.h"
#include "WeaponDef.h"
#include "Damage.h"
#include "Shield.h"
#include "MoveData.h"
#include "Resource.h"
#include "Command.h"

#include <algorithm>
#include <cmath>
#include <cstdio>
#include <chrono>
#include <cstdlib>
#include <cstring>
#include <thread>
#include <filesystem>
#include <map>
#include <fstream>
#include <set>
#include <sstream>
#include <vector>
#include <atomic>
#include <condition_variable>
#include <mutex>
#ifdef _WIN32
#include <process.h>
#ifndef NOMINMAX
#define NOMINMAX
#endif
#ifndef WIN32_LEAN_AND_MEAN
#define WIN32_LEAN_AND_MEAN
#endif
#ifndef NOGDI
#define NOGDI
#endif
#include <windows.h>
#else
#include <spawn.h>
#include <cerrno>
#include <csignal>
#include <fcntl.h>
#include <sys/file.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <poll.h>
#include <arpa/inet.h>
#include <unistd.h>
extern char** environ;
#endif

namespace circuit {

using namespace springai;

// The Apex seats with a bridge in this engine, and whether each runs the zone layer (1) or was switched to the
// per-unit model alone by chat (0); shared by every seat in the process, so one command reaches all of them.
static std::map<int, int> gArmyNetZone;
// and whether each flies its aircraft through the per-unit model (1) or the rules air layer (0)
static std::map<int, int> gArmyNetAir;

// Every path the bridge opens goes through these (a non-Latin user name): on Windows a path string is read as UTF-8,
// or in the system code page when it is not valid UTF-8, and opened wide; a path built here goes back out as UTF-8,
// which the helper's launch line (CreateProcessW) and the helper (UTF-8 code page) read the same way.
static std::filesystem::path ArmyNetFsPath(const std::string& s)
{
#ifdef _WIN32
	for (UINT cp : {(UINT)CP_UTF8, (UINT)CP_ACP}) {
		const DWORD fl = (cp == CP_UTF8) ? MB_ERR_INVALID_CHARS : 0;
		const int n = MultiByteToWideChar(cp, fl, s.data(), (int)s.size(), nullptr, 0);
		if (n > 0) {
			std::wstring w(n, L'\0');
			MultiByteToWideChar(cp, fl, s.data(), (int)s.size(), &w[0], n);
			return std::filesystem::path(w);
		}
	}
	return std::filesystem::path(std::wstring(s.begin(), s.end()));
#else
	return std::filesystem::path(s);
#endif
}

static std::string ArmyNetU8(const std::filesystem::path& p)
{
#ifdef _WIN32
	const std::wstring w = p.wstring();
	const int n = WideCharToMultiByte(CP_UTF8, 0, w.data(), (int)w.size(), nullptr, 0, nullptr, nullptr);
	std::string s(n > 0 ? n : 0, '\0');
	if (n > 0) {
		WideCharToMultiByte(CP_UTF8, 0, w.data(), (int)w.size(), &s[0], n, nullptr, nullptr);
	}
	return s;
#else
	return p.string();
#endif
}

// The orders file, read whole without blocking the server's replace of it (11-30). On Windows an ifstream holds the
// file without delete sharing, so the server's rename fails while it is open; and the file's time from std::filesystem
// is whole seconds under MinGW, so two answers of one size in one second looked unchanged and the second was never
// read. Read with full sharing, and decide by the content.
static bool ArmyNetSlurp(const std::string& path, std::string& out)
{
	out.clear();
#ifdef _WIN32
	HANDLE h = CreateFileW(ArmyNetFsPath(path).c_str(), GENERIC_READ, FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE, nullptr,
		OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
	if (h == INVALID_HANDLE_VALUE) {
		return false;
	}
	char buf[8192];
	DWORD n = 0;
	while (ReadFile(h, buf, sizeof(buf), &n, nullptr) && (n > 0)) {
		out.append(buf, n);
	}
	CloseHandle(h);
	return true;
#else
	std::ifstream fh(ArmyNetFsPath(path), std::ios::binary);
	if (!fh) {
		return false;
	}
	std::ostringstream ss;
	ss << fh.rdbuf();
	out = ss.str();
	return true;
#endif
}

// The state and answer channel off freshly written files (Fable L18/L22, bridge phase 2): the serve names its pipe (a
// Unix socket off Windows) in armynet_pipe.txt; a seat connects and sends each state as one message and takes the
// latest answer. One I/O thread per seat moves bytes only; it never calls the engine. A newer state replaces an unsent
// one. Messages: on Windows one pipe message each (multiprocessing's PipeConnection), elsewhere a 4-byte big-endian
// length and the bytes (its Unix-socket Connection). A failure ends the I/O thread; the seat drops the channel at its
// next write and goes back to files.
#ifndef _WIN32
#ifndef MSG_NOSIGNAL
#define MSG_NOSIGNAL 0
#endif
#endif
class CArmyNetPipe {
public:
	CArmyNetPipe() = default;
	~CArmyNetPipe() { Close(); }

	bool Open(const std::string& name)
	{
#ifdef _WIN32
		static const char pfx[] = "\\\\.\\pipe\\barai-armynet-";
		if (name.compare(0, sizeof(pfx) - 1, pfx) != 0) {
			return false;
		}
		// identification level only: the serve cannot act as this process
		h = CreateFileA(name.c_str(), GENERIC_READ | GENERIC_WRITE, 0, nullptr, OPEN_EXISTING,
			FILE_FLAG_OVERLAPPED | SECURITY_SQOS_PRESENT | SECURITY_IDENTIFICATION, nullptr);
		if (h == INVALID_HANDLE_VALUE) {
			h = nullptr;
			return false;
		}
		DWORD mode = PIPE_READMODE_MESSAGE;
		wake = CreateEventA(nullptr, FALSE, FALSE, nullptr);
		if (!SetNamedPipeHandleState(h, &mode, nullptr, nullptr) || (wake == nullptr)) {
			Release();
			return false;
		}
#else
		if ((name.find("barai-armynet-") == std::string::npos) || (name.size() >= sizeof(sockaddr_un::sun_path))) {
			return false;
		}
		fd = socket(AF_UNIX, SOCK_STREAM, 0);
		if (fd < 0) {
			return false;
		}
		fcntl(fd, F_SETFD, FD_CLOEXEC);
#ifdef SO_NOSIGPIPE
		const int one = 1;
		setsockopt(fd, SOL_SOCKET, SO_NOSIGPIPE, &one, sizeof(one));
#endif
		sockaddr_un addr{};
		addr.sun_family = AF_UNIX;
		std::strncpy(addr.sun_path, name.c_str(), sizeof(addr.sun_path) - 1);
		int fds[2];
		if ((connect(fd, (sockaddr*)&addr, sizeof(addr)) != 0) || (::pipe(fds) != 0)) {
			Release();
			return false;
		}
		wakeR = fds[0];
		wakeW = fds[1];
		for (int f : fds) {
			fcntl(f, F_SETFD, FD_CLOEXEC);
			fcntl(f, F_SETFL, fcntl(f, F_GETFL) | O_NONBLOCK);
		}
#endif
		alive = true;
		try {
			io = std::thread(&CArmyNetPipe::Run, this);
		} catch (...) {
			alive = false;
			Release();
			return false;
		}
		return true;
	}

	void Close()
	{
		stop = true;
#ifdef _WIN32
		if (wake != nullptr) {
			SetEvent(wake);
		}
#else
		if (fd >= 0) {
			shutdown(fd, SHUT_RDWR);   // a send blocked on a stalled serve returns
		}
		if (wakeW >= 0) {
			const char c = 0;
			(void)!write(wakeW, &c, 1);
		}
#endif
		if (io.joinable()) {
			io.join();
		}
		Release();
		SetDead();
	}

	bool IsAlive() const { return alive; }

	void Send(std::string&& msg)
	{
		{
			std::lock_guard<std::mutex> lk(mx);
			out.swap(msg);
			outPending = true;
		}
#ifdef _WIN32
		SetEvent(wake);
#else
		const char c = 1;
		(void)!write(wakeW, &c, 1);
#endif
	}

	// the newest answer not yet taken
	bool Take(std::string& text)
	{
		std::lock_guard<std::mutex> lk(mx);
		if (!inNew) {
			return false;
		}
		text.swap(in);
		inNew = false;
		return true;
	}

	// wait mode: until an answer for minFrame or later arrives or ms pass; the answer stays to be taken
	bool Wait(int ms, int minFrame)
	{
		std::unique_lock<std::mutex> lk(mx);
		auto ready = [this, minFrame] { return inNew && (in.rfind("O ", 0) == 0) && (std::atoi(in.c_str() + 2) >= minFrame); };
		cv.wait_for(lk, std::chrono::milliseconds(ms), [this, &ready] { return ready() || !alive; });
		return ready();
	}

private:
	void SetDead()
	{
		{
			std::lock_guard<std::mutex> lk(mx);
			alive = false;
		}
		cv.notify_all();
	}

	void Release()
	{
#ifdef _WIN32
		if (h != nullptr) {
			CloseHandle(h);
			h = nullptr;
		}
		if (wake != nullptr) {
			CloseHandle(wake);
			wake = nullptr;
		}
#else
		for (int* f : {&fd, &wakeR, &wakeW}) {
			if (*f >= 0) {
				close(*f);
				*f = -1;
			}
		}
#endif
	}

	void Arrived(std::string& msg)
	{
		{
			std::lock_guard<std::mutex> lk(mx);
			in.swap(msg);
			inNew = true;
		}
		msg.clear();
		cv.notify_all();
	}

	void Run()
	{
		std::string acc, writing;
#ifdef _WIN32
		OVERLAPPED rd{}, wr{};
		rd.hEvent = CreateEventA(nullptr, TRUE, FALSE, nullptr);
		wr.hEvent = CreateEventA(nullptr, TRUE, FALSE, nullptr);
		std::vector<char> buf(1 << 16);
		bool reading = false, writeBusy = false;
		while (!stop && (rd.hEvent != nullptr) && (wr.hEvent != nullptr)) {
			if (!reading) {
				ResetEvent(rd.hEvent);
				if (!ReadFile(h, buf.data(), (DWORD)buf.size(), nullptr, &rd)) {
					const DWORD e = GetLastError();
					if ((e != ERROR_IO_PENDING) && (e != ERROR_MORE_DATA)) {
						break;
					}
				}
				reading = true;
			}
			if (!writeBusy) {
				bool have = false;
				{
					std::lock_guard<std::mutex> lk(mx);
					if (outPending) {
						writing.swap(out);
						outPending = false;
						have = true;
					}
				}
				if (have) {
					ResetEvent(wr.hEvent);
					if (!WriteFile(h, writing.data(), (DWORD)writing.size(), nullptr, &wr) && (GetLastError() != ERROR_IO_PENDING)) {
						break;
					}
					writeBusy = true;
				}
			}
			HANDLE evs[3] = {rd.hEvent, wake, wr.hEvent};
			const DWORD w = WaitForMultipleObjects(writeBusy ? 3 : 2, evs, FALSE, 1000);
			if (w == WAIT_OBJECT_0) {
				DWORD n = 0;
				const BOOL ok = GetOverlappedResult(h, &rd, &n, FALSE);
				const DWORD e = ok ? 0 : GetLastError();
				reading = false;
				if (ok || (e == ERROR_MORE_DATA)) {
					acc.append(buf.data(), n);
					if (ok) {
						Arrived(acc);
					}
				} else {
					break;
				}
			} else if (w == WAIT_OBJECT_0 + 2) {
				DWORD n = 0;
				if (!GetOverlappedResult(h, &wr, &n, FALSE)) {
					break;
				}
				writeBusy = false;
			} else if (w == WAIT_FAILED) {
				break;
			}
		}
		CancelIo(h);
		if (reading || writeBusy) {
			DWORD n = 0;
			if (reading) {
				GetOverlappedResult(h, &rd, &n, TRUE);
			}
			if (writeBusy) {
				GetOverlappedResult(h, &wr, &n, TRUE);
			}
		}
		if (rd.hEvent != nullptr) {
			CloseHandle(rd.hEvent);
		}
		if (wr.hEvent != nullptr) {
			CloseHandle(wr.hEvent);
		}
#else
		std::vector<char> buf(1 << 16);
		uint32_t need = 0;
		bool haveLen = false;
		std::string lenBuf;
		while (!stop) {
			bool have = false;
			{
				std::lock_guard<std::mutex> lk(mx);
				if (outPending) {
					writing.swap(out);
					outPending = false;
					have = true;
				}
			}
			if (have) {
				const uint32_t n = htonl((uint32_t)writing.size());
				if ((send(fd, &n, 4, MSG_NOSIGNAL) != 4) || (send(fd, writing.data(), writing.size(), MSG_NOSIGNAL) != (ssize_t)writing.size())) {
					break;
				}
			}
			pollfd p[2] = {{fd, POLLIN, 0}, {wakeR, POLLIN, 0}};
			if (poll(p, 2, 1000) < 0) {
				if (errno == EINTR) {
					continue;
				}
				break;
			}
			if (p[1].revents & POLLIN) {
				char c[64];
				while (read(wakeR, c, sizeof(c)) > 0) {
				}
			}
			if (p[0].revents & (POLLIN | POLLHUP | POLLERR)) {
				const ssize_t r = recv(fd, buf.data(), buf.size(), 0);
				if (r <= 0) {
					break;
				}
				size_t at = 0;
				while (at < (size_t)r) {
					if (!haveLen) {
						const size_t take = std::min((size_t)r - at, 4 - lenBuf.size());
						lenBuf.append(buf.data() + at, take);
						at += take;
						if (lenBuf.size() == 4) {
							uint32_t n;
							std::memcpy(&n, lenBuf.data(), 4);
							need = ntohl(n);
							haveLen = true;
							lenBuf.clear();
						}
					} else {
						const size_t take = std::min((size_t)r - at, (size_t)need - acc.size());
						acc.append(buf.data() + at, take);
						at += take;
					}
					if (haveLen && (acc.size() == need)) {
						Arrived(acc);
						haveLen = false;
					}
				}
			}
		}
#endif
		SetDead();
	}

#ifdef _WIN32
	HANDLE h = nullptr;
	HANDLE wake = nullptr;
#else
	int fd = -1, wakeR = -1, wakeW = -1;
#endif
	std::thread io;
	std::mutex mx;
	std::condition_variable cv;
	std::string out, in;
	bool outPending = false, inNew = false;
	std::atomic<bool> alive{false}, stop{false};
};

// connect when the serve has named its channel (armynet_pipe.txt), tried every 10 s while unconnected
void CCircuitAI::ArmyNetPipeTry(int frame)
{
	if ((armyNetPipe != nullptr) && armyNetPipe->IsAlive()) {
		return;
	}
	if (armyNetPipe != nullptr) {
		armyNetPipe->Take(armyNetPipeStash);   // an answer that arrived before the break is still read
		delete armyNetPipe;
		armyNetPipe = nullptr;
		LOG("apex: armynet t=%i channel closed: back to files", teamId);
	}
	if (frame < armyNetPipeNext) {
		return;
	}
	armyNetPipeNext = frame + FRAMES_PER_SEC * 10;
	std::string name;
	if (!ArmyNetSlurp(armyNetDir + "armynet_pipe.txt", name)) {
		return;
	}
	name.erase(name.find_last_not_of(" \r\n") + 1);
	if (name.empty()) {
		return;
	}
	CArmyNetPipe* p = new CArmyNetPipe();
	if (p->Open(name)) {
		armyNetPipe = p;
		++armyNetPipeOpens;
		armyNetPipeFileUntil = frame + FRAMES_PER_SEC * 2;   // the answer in flight at the switch may still come by file
		LOG("apex: armynet t=%i channel %s open", teamId, name.c_str());
	} else {
		delete p;
	}
}

static constexpr int ARMYNET_DEAD_KEEP = 60 * FRAMES_PER_SEC;  // the K line's seen-dead ids, kept 60 s

static const char* ArmyNetClass(CCircuitDef* d)
{
	// the gadget's cls(): com, static, builder, jammer, radar (unarmed), air, army (armed), other
	if (d->IsRoleComm()) {
		return "com";
	}
	if (!d->IsMobile()) {
		return "static";
	}
	UnitDef* ud = d->GetDef();
	if (d->IsBuilder() || ((ud != nullptr) && (ud->GetBuildSpeed() > 0.f))) {
		return "builder";
	}
	int weapons = 0;
	if (ud != nullptr) {
		std::vector<WeaponMount*> mounts = ud->GetWeaponMounts();
		weapons = (int)mounts.size();
		for (WeaponMount* m : mounts) {
			delete m;
		}
	}
	if (d->GetJammerRadius() > 0.f) {
		return "jammer";
	}
	if ((d->GetRadarRadius() > 0.f) && (weapons == 0)) {
		return "radar";
	}
	if (d->IsAbleToFly()) {
		return "air";
	}
	if (weapons > 0) {
		return "army";
	}
	return "other";
}

// THE one rule for which units the model commands; the static file's K line carries its complement to the helper, so
// the helper never orders a unit this bridge will not hold. Mobile, not a commander, a builder or a scout by its MAIN
// role (the config also gives raiders -- armpw, corak, corgator -- the scout attribute, and IsRoleScout() kept them
// from the model in every game while the gadget trained on them); armed or a sensor.
static bool ArmyNetFocusDef(CCircuitDef* d, bool scoutAttr = false, bool airRules = false)
{
	if ((d == nullptr) || !d->IsMobile() || d->IsRoleComm() || d->IsBuilder() || (scoutAttr ? d->IsRoleScout() : (d->GetMainRole() == ROLE_TYPE(SCOUT)))
		|| (airRules && d->IsAbleToFly())) {
		return false;
	}
	UnitDef* ud = d->GetDef();
	if ((ud != nullptr) && (ud->GetBuildSpeed() > 0.f)) {
		return false;
	}
	return (d->GetRawDps() > 0.f) || (d->GetRadarRadius() > 0.f) || (d->GetJammerRadius() > 0.f);
}

bool CCircuitAI::ArmyNetFocus(CCircuitUnit* unit) const
{
	return ArmyNetFocusDef(unit->GetCircuitDef(), armyNetScoutAttr, armyNetAirRules);
}

void CCircuitAI::ArmyNetUpdate(int frame)
{
	if (const char* ct = std::getenv("BARAI_ARMYNET_CHATTEST")) {   // tests only: "<frame>:<text>;..."
		std::istringstream cs(ct);
		for (std::string item; std::getline(cs, item, ';'); ) {
			const size_t c = item.find(':');
			if ((c != std::string::npos) && (std::atoi(item.substr(0, c).c_str()) == frame)) {
				std::string m = item.substr(c + 1);
				for (char& ch : m) {
					ch = (char)tolower((unsigned char)ch);
				}
				LOG("apex: armynet t=%i chat-test at f=%i: %s", teamId, frame, m.c_str());
				ArmyNetChatCmd(-1, m);
			}
		}
	}
	ArmyNetAirSync();
	if (armyNetDir.empty()) {
		return;
	}
	if (!armyNetStaticDone) {
		armyNetStaticDone = true;
		std::string dir = armyNetDir;
		if (!dir.empty() && (dir.back() != '/') && (dir.back() != '\\')) {
			dir += "/";
		}
		dir += "armynet-t" + std::to_string(teamId) + "/";
		std::error_code ec;
		std::filesystem::create_directories(ArmyNetFsPath(dir), ec);
		if (ec) {
			LOG("apex: armynet t=%i cannot create %s", teamId, dir.c_str());
			armyNetDir.clear();
			return;
		}
		armyNetDir = dir;
		// the folder outlives the game: a previous game's orders (a later frame) would block this one's
		std::filesystem::remove(ArmyNetFsPath(armyNetDir + "armynet_orders.txt"), ec);
		std::filesystem::remove(ArmyNetFsPath(armyNetDir + "armynet_state.txt"), ec);
		std::filesystem::remove(ArmyNetFsPath(armyNetDir + "armynet_pipe.txt"), ec);
		std::filesystem::remove(ArmyNetFsPath(armyNetDir + "armynet_air_ask.txt"), ec);
		std::filesystem::remove(ArmyNetFsPath(armyNetDir + "armynet_air_reply.txt"), ec);
		for (int t = 0; t < game->GetTeams(); ++t) {
			if ((t != teamId) && (game->GetTeamAllyTeam(t) != allyTeamId)) {
				armyNetEnemyTeam = t;
				break;
			}
		}
		ArmyNetWriteStatic();
		const char* wait = std::getenv("BARAI_ARMYNET_WAIT");
		armyNetWait = (wait != nullptr) && (wait[0] == '1');
		const char* parity = std::getenv("BARAI_ARMYNET_PARITY");
		armyNetParity = (parity != nullptr) && (parity[0] == '1');
		const char* pipeCheck = std::getenv("BARAI_ARMYNET_PIPECHECK");   // the file as well as the channel (byte check)
		armyNetPipeCheck = (pipeCheck != nullptr) && (pipeCheck[0] == '1');
		if (armyNetParity) {
			std::filesystem::create_directories(ArmyNetFsPath(armyNetDir + "parity/"), ec);
		}
		gArmyNetZone[teamId] = 1;
		gArmyNetAir[teamId] = armyNetAirRules ? 0 : 1;
		LOG("apex: armynet t=%i bridge on dir=%s wait=%i focus=%s mode=%s air=%s", teamId, armyNetDir.c_str(), armyNetWait ? 1 : 0,
			armyNetScoutAttr ? "scout-attr" : "main-role",
			(armyNetMode == 2) ? "external" : "model", armyNetAirRules ? "rules" : "model");
		armyNetVerDir = dir.substr(0, dir.size() - std::string("armynet-t" + std::to_string(teamId) + "/").size());
		if (armyNetMode != 1) {
			// external: the host runs the server; nothing launched
		} else if (ArmyNetSeatTaken()) {
			LOG("apex: armynet t=%i a model server already holds this seat: no helper launched", teamId);
		} else {
			ArmyNetLaunch(armyNetVerDir);
		}
	}
	// model mode: a helper that ended (a pause past its 120 s, a crash) is replaced while the seat is free, at most 3
	// times a game; a seat another server took is left to it
	if ((armyNetMode == 1) && (armyNetHelper != nullptr) && (frame % (FRAMES_PER_SEC * 30) == 11)) {
		int code = -1;
#ifdef _WIN32
		const bool ended = (WaitForSingleObject((HANDLE)armyNetHelper, 0) == WAIT_OBJECT_0);
		if (ended) {
			DWORD c = 0;
			if (GetExitCodeProcess((HANDLE)armyNetHelper, &c)) {
				code = (int)c;
			}
			CloseHandle((HANDLE)armyNetHelper);
		}
#else
		int st = 0;
		const pid_t hp = (pid_t)(intptr_t)armyNetHelper;
		const bool ended = (waitpid(hp, &st, WNOHANG) == hp);
		if (ended && WIFEXITED(st)) {
			code = WEXITSTATUS(st);
		}
#endif
		if (ended) {
			armyNetHelper = nullptr;
		}
		if (!ended) {
			// still running
		} else if (code == 2) {
			// it refused to start (an unknown size, a model whose files differ, arguments it does not take): the same
			// launch fails the same way, so the seat plays the rules army for the game
			LOG("apex: armynet t=%i helper refused to start (exit 2); no relaunch", teamId);
		} else if (armyNetLaunches > 3) {
			LOG("apex: armynet t=%i helper ended; no relaunch (%i launches this game)", teamId, armyNetLaunches);
		} else if (ArmyNetSeatTaken()) {
			LOG("apex: armynet t=%i helper ended; another server holds the seat", teamId);
		} else {
			LOG("apex: armynet t=%i helper relaunch %i of 3 (the last one ended)", teamId, armyNetLaunches);
			ArmyNetLaunch(armyNetVerDir);
		}
	}
	if (frame % FRAMES_PER_SEC == 7) {
		CScheduler::STimed timed(scheduler.get(), "anet.hold");
		ArmyNetHold();
	}
	// a bot no server answers writes its state every 10 s, enough for one to find it; served (an answer inside the
	// same 20 s that holds the army), every 10 frames. With the option on for every seat, only the served one pays.
	const bool served = (armyNetLastOrders >= 0) && (frame - armyNetLastOrders <= FRAMES_PER_SEC * 20);
	if ((frame % 10 == 0) && (served || (frame % (FRAMES_PER_SEC * 10) == 0))) {
		CScheduler::STimed timed(scheduler.get(), "anet.write");
		ArmyNetPipeTry(frame);
		ArmyNetWriteState(frame, served);
		armyNetStateFrame = frame;
	}
	if (frame % 10 == 5) {
		CScheduler::STimed timed(scheduler.get(), "anet.read");
		if (armyNetWait && served && (armyNetStateFrame >= 0) && (armyNetLastOrders < armyNetStateFrame)) {
			ArmyNetWaitOrders(armyNetStateFrame);
		}
		ArmyNetReadOrders();
	}
	if ((frame % (FRAMES_PER_SEC * 60) == 0) && (frame > 0)) {
		// who the model commands, by kind: held air / all armed air of ours, and focus units it does not hold
		int heldAir = 0, air = 0, focusFree = 0;
		for (auto& kv : teamUnits) {
			CCircuitUnit* unit = kv.second;
			if ((unit == nullptr) || unit->IsDead() || (unit->GetCircuitDef() == nullptr)) {
				continue;
			}
			const bool held = armyNetHeld.find(kv.first) != armyNetHeld.end();
			const bool focus = ArmyNetFocus(unit);
			if (focus && unit->GetCircuitDef()->IsAbleToFly()) {
				++air;
				heldAir += held ? 1 : 0;
			}
			focusFree += (focus && !held) ? 1 : 0;
		}
		// held 3 minutes or more, never given an order, of a type this seat has never ordered: the helper keeps a type the
		// bridge holds (a single unit the model leaves standing, a lone radar, is not counted)
		std::map<std::string, int> neverByDef;
		int never = 0;
		for (auto it = armyNetNeverOrdered.begin(); it != armyNetNeverOrdered.end(); ) {
			CCircuitUnit* unit = GetTeamUnit(it->first);
			if ((armyNetHeld.find(it->first) == armyNetHeld.end()) || (unit == nullptr) || unit->IsDead()) {
				it = armyNetNeverOrdered.erase(it);
				continue;
			}
			if ((frame - it->second >= FRAMES_PER_SEC * 180)
				&& (armyNetOrderedDefs.find(unit->GetCircuitDef()->GetId()) == armyNetOrderedDefs.end())) {
				++never;
				++neverByDef[unit->GetCircuitDef()->GetDef()->GetName()];
			}
			++it;
		}
		LOG("apex: armynet t=%i f=%i held=%i applied=%i lastOrders=%i released=%i heldAir=%i/%i focusNotHeld=%i "
			"eco=%.0fus/%i wait=%i waited=%i/%.0fms timeouts=%i refused=%i neverOrdered3m=%i capOver=%i capOverKept=%i capOut=%i capReleased=%i "
			"moveMode=%i moveSet=%i moveRestored=%i moveHolding=%i channel=%s opens=%i airToGround=%i airBack=%i", teamId, frame,
			(int)armyNetHeld.size(), armyNetApplied, armyNetLastOrders, armyNetReleased, heldAir, air, focusFree,
			armyNetEcoWrites ? armyNetEcoUs / armyNetEcoWrites : 0., armyNetEcoWrites, armyNetWait ? 1 : 0, armyNetWaits,
			armyNetWaitMs, armyNetWaitTimeouts, armyNetRefused, never,
			armyNetCapOver, armyNetCapOverKept, (int)armyNetCapOut.size(), armyNetCapReleased,
			armyNetMoveMode, armyNetMsSet, armyNetMsRestored, (int)armyNetMoveHeld.size(),
			((armyNetPipe != nullptr) && armyNetPipe->IsAlive()) ? "pipe" : "files", armyNetPipeOpens,
			armyNetAirToGround, armyNetAirBack);
		if (never > 0) {
			std::string s;
			for (auto& kv : neverByDef) {
				s += " " + kv.first + ":" + std::to_string(kv.second);
			}
			LOG("apex: armynet t=%i f=%i never ordered, held 3 min or more:%s", teamId, frame, s.c_str());
		}
	}
}

// his 11-24: "can the 'server' auto launch through the DLL". armynet-launch.txt, in the version folder or the Apex folder
// above it, holds the model server's command, one argument per line (python, serve.py, --model, ...); each bot with the
// option starts its own server on its own folder. No file, no launch: the option then waits for an outside server and
// the bot keeps its army meanwhile (ArmyNetHold).
// a server holds this seat: its serve.lock is open with no sharing (cpp/armynet/helper.cpp, tools/armynet/seatlock.py)
bool CCircuitAI::ArmyNetSeatTaken() const
{
#ifdef _WIN32
	const std::string path = armyNetDir + "serve.lock";
	HANDLE h = CreateFileW(ArmyNetFsPath(path).c_str(), GENERIC_READ, FILE_SHARE_READ | FILE_SHARE_WRITE | FILE_SHARE_DELETE, nullptr,
		OPEN_EXISTING, FILE_ATTRIBUTE_NORMAL, nullptr);
	if (h != INVALID_HANDLE_VALUE) {
		CloseHandle(h);
		return false;  // a lock nobody holds (a stale file) opens
	}
	return (GetLastError() == ERROR_SHARING_VIOLATION) || (GetLastError() == ERROR_ACCESS_DENIED);
#else
	// flock: the holder keeps an exclusive lock on the file for its life
	const int fd = open((armyNetDir + "serve.lock").c_str(), O_RDONLY | O_CLOEXEC);
	if (fd < 0) {
		return false;
	}
	const bool taken = (flock(fd, LOCK_EX | LOCK_NB) != 0) && (errno == EWOULDBLOCK);
	close(fd);  // closing drops our test lock if we got it
	return taken;
#endif
}

// game end: the job closes and takes the helper with it (Linux: the helper's parent-death signal does that when the
// engine dies; at a normal end it is killed here)
// Chat: "!apex help", "!apex status", "!apex model zone|4m [team]", any case. Any player in the game may give one
// (in his games the people are the AI's opponents); a spectator may not. Only the lowest-team Apex seat answers.
// The player whose machine runs this AI: Host in the [aiN] section of the start script that has our team. -1: not found
int CCircuitAI::HostPlayer()
{
	std::string s = GetGame()->GetSetupScript();
	std::transform(s.begin(), s.end(), s.begin(), [](unsigned char c) { return (char)std::tolower(c); });
	s.erase(std::remove_if(s.begin(), s.end(), [](unsigned char c) { return std::isspace(c); }), s.end());
	auto num = [](const std::string& b, const std::string& key) {
		size_t at = b.find(";" + key);
		return (at == std::string::npos) ? -1 : std::atoi(b.c_str() + at + 1 + key.size());
	};
	for (size_t i = s.find("[ai"); i != std::string::npos; i = s.find("[ai", i + 3)) {
		if (!std::isdigit((unsigned char)s[std::min(i + 3, s.size() - 1)])) {
			continue;
		}
		const size_t open = s.find('{', i);
		size_t end = open;
		int depth = 0;
		std::string flat = ";";  // this section's own keys, not those of [options] in it
		for (; (end != std::string::npos) && (end < s.size()); ++end) {
			if (s[end] == '{') {
				++depth;
			} else if (s[end] == '}') {
				flat += ';';
				if (--depth == 0) {
					break;
				}
			} else if (depth == 1) {
				flat += s[end];
			}
		}
		if (num(flat, "team=") == teamId) {
			return num(flat, "host=");
		}
	}
	return -1;
}

void CCircuitAI::ArmyNetChat(int playerId, const char* message)
{
	std::string m(message);
	for (char& ch : m) {
		ch = (char)tolower((unsigned char)ch);
	}
	std::istringstream ss(m);
	std::vector<std::string> w;
	for (std::string t; ss >> t; ) {
		w.push_back(t);
	}
	// "!apex attack" / "!apex normal", from the player whose machine runs this AI: every army and wing goes at once (stockarmy.as AllOutTick)
	if ((w.size() > 1) && (w[0] == "!apex") && ((w[1] == "attack") || (w[1] == "normal"))) {
		if (playerId != HostPlayer()) {
			LOG("apex: chat t=%i order from player %i refused, the host is %i", teamId, playerId, HostPlayer());
			return;
		}
		tunables["apex_attack_now"] = (w[1] == "attack") ? 1.f : 0.f;
		LOG("apex: chat t=%i %s from player %i", teamId, w[1].c_str(), playerId);
		return;
	}
	if (w.empty() || (w[0] != "!apex") || gArmyNetZone.empty()) {
		return;
	}
	if (game->GetPlayerTeam(playerId) < 0) {
		LOG("apex: armynet t=%i chat from spectator %i ignored: %s", teamId, playerId, message);
		return;
	}
	LOG("apex: armynet t=%i chat from player %i (team %i): %s", teamId, playerId, game->GetPlayerTeam(playerId), message);
	ArmyNetChatCmd(playerId, m);
}

void CCircuitAI::ArmyNetChatCmd(int playerId, const std::string& m)
{
	std::istringstream ss(m);
	std::vector<std::string> w;
	for (std::string t; ss >> t; ) {
		w.push_back(t);
	}
	if (w.empty() || (w[0] != "!apex") || gArmyNetZone.empty()) {
		return;
	}
	const bool answer = gArmyNetZone.begin()->first == teamId;
	auto say = [&](const std::string& s) {
		if (answer) {
			// an AI's plain text reaches no one (AICallback::SendTextMsg runs only '/' actions): say it, under the
			// name of the player whose machine runs the AI
			game->SendTextMessage(("/say Apex: " + s).c_str(), 0);
			LOG("apex: armynet t=%i chat-reply %s", teamId, s.c_str());
		}
	};
	const std::string verb = (w.size() > 1) ? w[1] : "help";
	if (verb == "status") {
		std::string s = "army";
		for (const auto& z : gArmyNetZone) {
			const auto a = gArmyNetAir.find(z.first);
			s += " t" + std::to_string(z.first) + "=" + (z.second ? "zone" : "4m")
				+ ((a != gArmyNetAir.end()) && a->second ? "/air:4m" : "/air:rules");
		}
		s += armyNetZoneLaunch ? "" : " (no zone layer installed)";
		say(s);
		return;
	}
	// the optional team: "3" or "t3"; anything else is refused rather than read as team 0
	int only = -1;
	if (w.size() > 3) {
		std::string a = w[3];
		if (!a.empty() && (a[0] == 't')) {
			a.erase(0, 1);
		}
		if (a.empty() || (a.size() > 3) || !std::all_of(a.begin(), a.end(), [](char c) { return (c >= '0') && (c <= '9'); })) {
			say("no team \"" + w[3] + "\": give a team number, as in !apex status");
			return;
		}
		only = std::atoi(a.c_str());
		if (gArmyNetZone.find(only) == gArmyNetZone.end()) {
			say("no Apex seat on team " + std::to_string(only));
			return;
		}
	}
	if ((verb == "model") && (w.size() > 2) && ((w[2] == "zone") || (w[2] == "4m"))) {
		const int to = (w[2] == "zone") ? 1 : 0;
		std::string s = "army set to " + w[2] + " for";
		for (auto& z : gArmyNetZone) {
			if ((only < 0) || (z.first == only)) {
				z.second = to;
				s += " t" + std::to_string(z.first);
			}
		}
		if ((only < 0) || (only == teamId)) {
			LOG("apex: armynet t=%i chat-switch zone=%i by player %i (game marked: army model switched mid-game)", teamId, to,
				playerId);
		}
		say(s);
	} else if ((verb == "air") && (w.size() > 2) && ((w[2] == "model") || (w[2] == "rules"))) {
		const int to = (w[2] == "model") ? 1 : 0;
		std::string s = std::string("air flown by ") + (to ? "the 4m model (experimental)" : "the rules") + " for";
		for (auto& a : gArmyNetAir) {
			if ((only < 0) || (a.first == only)) {
				a.second = to;
				s += " t" + std::to_string(a.first);
			}
		}
		if ((only < 0) || (only == teamId)) {
			LOG("apex: armynet t=%i chat-switch air=%i by player %i (game marked: air control switched mid-game)", teamId,
				to, playerId);
		}
		say(s);
	} else {
		say("!apex status | !apex model zone|4m [team] | !apex air model|rules [team] (air under the model is experimental)");
	}
}

void CCircuitAI::ArmyNetAirSync()
{
	const auto a = gArmyNetAir.find(teamId);
	if ((a == gArmyNetAir.end()) || ((a->second == 0) == armyNetAirRules)) {
		return;
	}
	armyNetAirRules = (a->second == 0);
	int back = 0, capped = 0;
	if (!armyNetAirRules) {
		// to model: hold them in this update, before a state saying so reaches the helper, so its first orders are not
		// refused while it marks them ordered and committed
		ArmyNetHold();
	} else {   // to rules: every aircraft of the model's goes back to the air layer now and flies home until it elects
		const AIFloat3& basePos = GetSetupManager()->GetBasePos();
		for (auto it = armyNetCapOut.begin(); it != armyNetCapOut.end(); ) {   // the cap gave these a stock attack task
			CCircuitUnit* unit = GetTeamUnit(it->first);
			if ((unit == nullptr) || unit->IsDead() || !unit->GetCircuitDef()->IsAbleToFly()
				|| (armyNetHeld.find(it->first) != armyNetHeld.end()))
			{
				++it;
				continue;
			}
			armyNetCapSince.erase(it->first);
			it = armyNetCapOut.erase(it);
			if ((unit->GetTask() != nullptr) && (unit->GetTask()->GetType() != IUnitTask::Type::PLAYER)) {
				UnitControl(unit, false);
			}
			if (UnitControl(unit, true)) {
				unit->CmdMoveTo(basePos);
				++capped;
			}
		}
		for (auto it = armyNetHeld.begin(); it != armyNetHeld.end(); ) {
			CCircuitUnit* unit = GetTeamUnit(*it);
			if ((unit == nullptr) || unit->IsDead() || !unit->GetCircuitDef()->IsAbleToFly()) {
				++it;
				continue;
			}
			ArmyNetMoveRestore(unit);
			armyNetNeverOrdered.erase(*it);
			armyNetMoveHeld.erase(*it);
			it = armyNetHeld.erase(it);
			if (UnitControl(unit, true)) {
				unit->CmdMoveTo(basePos);
				++back;
			}
		}
	}
	LOG("apex: armynet t=%i f=%i air-switch to %s: %i held aircraft and %i past the cap back to the air layer; held now %i",
		teamId, lastFrame, armyNetAirRules ? "rules" : "model", back, capped, (int)armyNetHeld.size());
}

void CCircuitAI::ArmyNetStopHelper()
{
	gArmyNetZone.erase(teamId);   // a dead seat leaves the chat maps, so the lowest live seat answers
	gArmyNetAir.erase(teamId);
	// the serve first, so the channel's thread is not left waiting on it; the channel after
#ifdef _WIN32
	if (armyNetJob != nullptr) {
		CloseHandle((HANDLE)armyNetJob);
		armyNetJob = nullptr;
	}
	if (armyNetHelper != nullptr) {
		TerminateProcess((HANDLE)armyNetHelper, 0);
		CloseHandle((HANDLE)armyNetHelper);
		armyNetHelper = nullptr;
	}
#else
	if (armyNetHelper != nullptr) {
		const pid_t hp = (pid_t)(intptr_t)armyNetHelper;
		kill(hp, SIGKILL);
		int st = 0;
		waitpid(hp, &st, 0);
		armyNetHelper = nullptr;
	}
#endif
	delete armyNetPipe;
	armyNetPipe = nullptr;
}

void CCircuitAI::ArmyNetLaunch(const std::string& verDir)
{
	std::vector<std::string> args;
	std::filesystem::path base;
	// a file in the writable folder overrides the package's (tests, his own setup); a release ships it beside the library
	std::string install = armyNetInstallDir;
	if (!install.empty() && (install.back() != '/') && (install.back() != '\\')) {
		install += "/";
	}
	for (const std::string& at : {verDir + "armynet-launch.txt", install + "armynet-launch.txt",
	                              ArmyNetU8(ArmyNetFsPath(verDir).parent_path().parent_path()) + "/armynet-launch.txt"}) {
		if (at == "armynet-launch.txt") {
			continue;
		}
		base = ArmyNetFsPath(at).parent_path();
		std::ifstream fh(ArmyNetFsPath(at));
		std::string ln;
		while (fh && std::getline(fh, ln)) {
			while (!ln.empty() && ((ln.back() == '\r') || (ln.back() == ' '))) {
				ln.pop_back();
			}
			if (!ln.empty() && (ln[0] != '#')) {
				args.push_back(ln);
			}
		}
		if (!args.empty()) {
			break;
		}
	}
	armyNetZoneLaunch = std::find(args.begin(), args.end(), "--zone") != args.end();
	armyNetEnemyHits = std::find(args.begin(), args.end(), "--enemy-hits") != args.end();
	armyNetAirAsk = std::find(args.begin(), args.end(), "--air-ask") != args.end();
	if (args.empty()) {
		LOG("apex: armynet t=%i no armynet-launch.txt in %s or %s: no helper launched, waiting for an outside server",
			teamId, verDir.c_str(), install.c_str());
		return;
	}
	// the packaged server's file names its parts relative to its own folder (tools/armynet/package_serve.py)
	for (std::string& s : args) {
		std::error_code ec;
		const std::filesystem::path p = ArmyNetFsPath(s);
		if ((s[0] != '-') && p.is_relative() && std::filesystem::exists(base / p, ec)) {
			s = ArmyNetU8((base / p).lexically_normal());
		}
	}
#ifndef _WIN32
	// the package names the Windows helper; its Linux build sits in linux/ beside it (package_native.py)
	{
		const std::filesystem::path exe(args[0]);
		std::error_code ec;
		const std::filesystem::path lin = exe.parent_path() / "linux" / exe.stem();
		if ((exe.extension() == ".exe") && std::filesystem::exists(lin, ec)) {
			args[0] = lin.string();
		}
	}
#endif
	++armyNetLaunches;
	const std::string log = armyNetDir + ((armyNetLaunches > 1) ? "serve-" + std::to_string(armyNetLaunches) + ".log" : "serve.log");
	args.insert(args.end(), {"--dir", armyNetDir, "--log", log});
#ifdef _WIN32
	args.insert(args.end(), {"--parent", std::to_string(GetCurrentProcessId())});
	if (!armyNetSize.empty()) {
		args.insert(args.end(), {"--size", armyNetSize});
	}
	std::string cmd;
	for (const std::string& s : args) {
		cmd += (cmd.empty() ? "" : " ") + ((s.find(' ') != std::string::npos) ? ("\"" + s + "\"") : s);
	}
	// the helper lives in a job that ends it when the job closes: at game end (ArmyNetStopHelper) or when this
	// engine process dies for any reason, so no helper outlives its game on a player's machine
	if (armyNetJob == nullptr) {
		HANDLE job = CreateJobObjectA(nullptr, nullptr);
		if (job != nullptr) {
			JOBOBJECT_EXTENDED_LIMIT_INFORMATION li = {};
			li.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
			SetInformationJobObject(job, JobObjectExtendedLimitInformation, &li, sizeof(li));
		}
		armyNetJob = job;
	}
	// a non-Latin user name: the paths are UTF-8 (the system code page when they are not valid UTF-8), passed wide; the
	// helper runs with the UTF-8 code page and reads them back as UTF-8
	std::wstring wcmd;
	for (UINT cp : {(UINT)CP_UTF8, (UINT)CP_ACP}) {
		const DWORD fl = (cp == CP_UTF8) ? MB_ERR_INVALID_CHARS : 0;
		const int n = MultiByteToWideChar(cp, fl, cmd.data(), (int)cmd.size(), nullptr, 0);
		if (n > 0) {
			wcmd.assign(n, L'\0');
			MultiByteToWideChar(cp, fl, cmd.data(), (int)cmd.size(), &wcmd[0], n);
			break;
		}
	}
	STARTUPINFOW si = {};
	si.cb = sizeof(si);
	PROCESS_INFORMATION pi = {};
	std::vector<wchar_t> line(wcmd.begin(), wcmd.end());
	line.push_back(L'\0');
	bool ok = CreateProcessW(nullptr, line.data(), nullptr, nullptr, FALSE,
		CREATE_SUSPENDED | CREATE_NO_WINDOW, nullptr, nullptr, &si, &pi) != 0;
	if (ok) {
		const bool jobbed = (armyNetJob != nullptr) && (AssignProcessToJobObject((HANDLE)armyNetJob, pi.hProcess) != 0);
		if (!jobbed) {
			LOG("apex: armynet t=%i helper not in a job (error %lu): it relies on its own parent watch", teamId,
				(unsigned long)GetLastError());
		}
		ResumeThread(pi.hThread);
		CloseHandle(pi.hThread);
		armyNetHelper = pi.hProcess;
	}
#else
	args.insert(args.end(), {"--parent", std::to_string((long)getpid())});
	if (!armyNetSize.empty()) {
		args.insert(args.end(), {"--size", armyNetSize});
	}
	std::vector<char*> argv;
	for (std::string& s : args) {
		argv.push_back(&s[0]);
	}
	argv.push_back(nullptr);
	// an archive unpacked on Linux may have lost the helper's exec bits (a zip made on Windows carries none)
	struct stat hs;
	if ((stat(args[0].c_str(), &hs) == 0) && ((hs.st_mode & S_IXUSR) == 0)) {
		const int rc = chmod(args[0].c_str(), hs.st_mode | S_IXUSR | S_IXGRP | S_IXOTH);
		LOG("apex: armynet t=%i helper had no exec bit: chmod %s", teamId, (rc == 0) ? "set it" : strerror(errno));
	}
	pid_t pid;
	const bool ok = (posix_spawnp(&pid, args[0].c_str(), nullptr, nullptr, argv.data(), environ) == 0);
	if (ok) {
		armyNetHelper = (void*)(intptr_t)pid;
	}
#endif
	LOG("apex: armynet t=%i launch %s: %s", teamId, ok ? "started" : "FAILED", args[0].c_str());
}

// Every per-type number the army model reads, from the live definitions (after the lobby's tweaks), so nothing per
// unit comes from a shipped file (his ruling, 12-02). Raw engine fields; serve and the helper derive the features.
//   C <bit> <category name>              names by bit, read-only (GetCategoryFlag creates an unknown name)
//   E <def> <metal> <health> <speed> <turn> <accel> <sight> <radar> <jammer> <cloak> <stealth> <shield> <fly> <fx>
//       <fz> <armor> <moveclass -1 none> <submarine> <maxslope 1-cos> <depth> <extracts> <emake> <eupkeep> <wind>
//       <tidal> <conv capacity> <conv efficiency> <weapons>
//   W <def> <type> <range> <reload> <salvo> <projectiles> <aoe> <proj speed> <high> <paralyzer> <stockpile>
//       <interceptor> <only mask> <bad mask> <n> <damage per armor type x n>
void CCircuitAI::ArmyNetWriteDefs(std::ofstream& fh)
{
	fh.precision(9);
	for (int bit = 0; bit < 32; ++bit) {
		char name[256] = {0};
		game->GetCategoryName((int)(1u << bit), name, sizeof(name));
		if (name[0] != '\0') {
			fh << "C " << bit << " " << name << "\n";
		}
	}
	springai::Resource* mres = callback->GetResourceByName(RES_NAME_METAL);
	springai::Resource* eres = callback->GetResourceByName(RES_NAME_ENERGY);
	auto param = [](const std::map<std::string, std::string>& cp, const char* k) {
		auto it = cp.find(k);
		return (it == cp.end()) ? 0.f : utils::string_to_float(it->second);
	};
	int nTypes = 0;
	for (CCircuitDef& d : GetCircuitDefs()) {
		UnitDef* ud = d.GetDef();
		if (ud == nullptr) {
			continue;
		}
		float shield = 0.f;
		if (WeaponDef* sd = ud->GetShieldDef()) {
			springai::Shield* s = sd->GetShield();
			shield = s->GetPower();
			delete s;
			delete sd;
		}
		int mclass = -1, sub = 0;
		float slope = 0.f, depth = 0.f;
		if (springai::MoveData* md = ud->GetMoveData()) {
			mclass = md->GetSpeedModClass();
			sub = md->IsSubMarine() ? 1 : 0;
			slope = md->GetMaxSlope();
			depth = md->GetDepth();
			delete md;
		}
		const std::map<std::string, std::string> cp = ud->GetCustomParams();
		std::vector<WeaponMount*> mounts = ud->GetWeaponMounts();
		fh << "E " << d.GetId() << " " << ud->GetCost(mres) << " " << ud->GetHealth() << " " << ud->GetSpeed() << " "
			<< ud->GetTurnRate() << " " << ud->GetMaxAcceleration() << " " << ud->GetLosRadius() << " "
			<< ud->GetRadarRadius() << " " << ud->GetJammerRadius() << " " << (ud->IsAbleToCloak() ? 1 : 0) << " "
			<< (ud->IsStealth() ? 1 : 0) << " " << shield << " " << (ud->IsAbleToFly() ? 1 : 0) << " " << ud->GetXSize()
			<< " " << ud->GetZSize() << " " << ud->GetArmorType() << " " << mclass << " " << sub << " " << slope << " "
			<< depth << " " << ud->GetExtractsResource(mres) << " " << ud->GetResourceMake(eres) << " "
			<< ud->GetUpkeep(eres) << " " << ud->GetWindResourceGenerator(eres) << " "
			<< ud->GetTidalResourceGenerator(eres) << " " << param(cp, "energyconv_capacity") << " "
			<< param(cp, "energyconv_efficiency") << " " << mounts.size() << "\n";
		for (WeaponMount* m : mounts) {
			WeaponDef* wd = m->GetWeaponDef();
			springai::Damage* dmg = wd->GetDamage();
			const std::vector<float> types = dmg->GetTypes();
			delete dmg;
			fh << "W " << d.GetId() << " " << wd->GetType() << " " << wd->GetRange() << " " << wd->GetReload() << " "
				<< wd->GetSalvoSize() << " " << wd->GetProjectilesPerShot() << " " << wd->GetAreaOfEffect() << " "
				<< wd->GetProjectileSpeed() << " " << wd->GetHighTrajectory() << " " << (wd->IsParalyzer() ? 1 : 0) << " "
				<< (wd->IsStockpileable() ? 1 : 0) << " " << wd->GetInterceptor() << " "
				<< (unsigned)m->GetOnlyTargetCategory() << " " << (unsigned)m->GetBadTargetCategory() << " "
				<< types.size();
			for (float t : types) {
				fh << " " << t;
			}
			fh << "\n";
			delete wd;
			delete m;
		}
		++nTypes;
	}
	delete mres;
	delete eres;
	LOG("apex: armynet t=%i unit stats for %i types from the live definitions", teamId, nTypes);
}

void CCircuitAI::ArmyNetWriteStatic()
{
	std::ofstream fh(ArmyNetFsPath(armyNetDir + "armynet_static.txt"), std::ios::out | std::ios::trunc);
	if (!fh) {
		LOG("apex: armynet t=%i cannot write static", teamId);
		return;
	}
	const int mapX = CTerrainManager::GetTerrainWidth();
	const int mapZ = CTerrainManager::GetTerrainHeight();
	fh << "V 2 " << mapX << " " << mapZ << "\n";
	// an outside server (play_online's --find) takes only the seats set to it; a helper's seat is never its
	fh << "M " << ((armyNetMode == 2) ? "external" : "model") << "\n";
	for (CCircuitDef& d : GetCircuitDefs()) {
		UnitDef* ud = d.GetDef();
		if (ud == nullptr) {
			continue;
		}
		fh << "D " << d.GetId() << " " << ud->GetName() << " " << ArmyNetClass(&d) << "\n";
	}
	// K replaces the helper's --keep with this bridge's own complement, always: a --keep name the bridge holds would be
	// a held unit nobody orders (armsh, corsh, corpt under the scout attribute)
	{
		fh << "K";
		for (CCircuitDef& d : GetCircuitDefs()) {
			if ((d.GetDef() != nullptr) && d.IsMobile() && !ArmyNetFocusDef(&d, armyNetScoutAttr, armyNetAirRules)) {
				fh << " " << d.GetId();
			}
		}
		fh << "\n";
	}
	fh << "Y";   // the aircraft that are the model's while air is (chat can switch it mid-game)
	for (CCircuitDef& d : GetCircuitDefs()) {
		if ((d.GetDef() != nullptr) && d.IsAbleToFly() && ArmyNetFocusDef(&d, armyNetScoutAttr, false)) {
			fh << " " << d.GetId();
		}
	}
	fh << "\n";
	if (armyNetAirRules) {   // armynet_air_rules: aircraft stay with the rules air layer; X adds them to the helper's keep
		fh << "X";
		for (CCircuitDef& d : GetCircuitDefs()) {
			if ((d.GetDef() != nullptr) && d.IsMobile() && d.IsAbleToFly()) {
				fh << " " << d.GetId();
			}
		}
		fh << "\n";
	}
	ArmyNetWriteDefs(fh);
	const int nTeams = game->GetTeams();
	std::set<int> allies;
	for (int t = 0; t < nTeams; ++t) {
		allies.insert(game->GetTeamAllyTeam(t));
	}
	fh << "A";
	for (int a : allies) {
		fh << " " << a;
	}
	fh << "\n";
	for (int t = 0; t < nTeams; ++t) {
		fh << "T " << t << " " << game->GetTeamAllyTeam(t) << " " << ((t == teamId) ? "true" : "false") << "\n";
	}
	fh << "Q " << teamId << " " << teamId << "\n";
	int i = 0;
	for (const auto& spot : metalManager->GetSpots()) {
		++i;
		fh << "S " << i << " " << (int)std::lround(spot.position.x) << " " << (int)std::lround(spot.position.z) << "\n";
	}
	const int step = 64;
	fh << "H " << step;
	for (int z = step / 2; z <= mapZ; z += step) {
		for (int x = step / 2; x <= mapX; x += step) {
			fh << " " << (int)std::lround(GetElevationAt(AIFloat3(x, 0.f, z)));
		}
	}
	fh << "\n";
}

// a row into rows[count], reusing the string already there; snprintf's length clamped to what the buffer holds
static size_t ArmyNetPutRow(std::vector<std::string>& rows, size_t& count, const char* line, int n, size_t cap)
{
	const size_t len = (n < 0) ? 0 : std::min((size_t)n, cap - 1);
	if (count < rows.size()) {
		rows[count].assign(line, len);
	} else {
		rows.emplace_back(line, len);
	}
	++count;
	return len;
}

// One writer per ally team (Fable L14/L23): the first served seat to write at a frame reads every row of the ally team
// from the engine (engine AIs update one after another on the sim thread) into the team block, and the others reuse it.
// A seat no server answers builds its own copy and never the team's, so the team block always walks a served seat's
// enemy list. Every value is read at the frame.
void CCircuitAI::ArmyNetBuildRows(int frame, long long shift, bool bldStep, CAllyTeam::SArmyNetRows& block)
{
	static const char cmdTail[] = " -1 -1 -1\n";
	block.frame = frame;
	block.count = 0;
	block.mobile.clear();
	block.hp.clear();
	char line[256];
	for (auto& kv : allyTeam->GetFriendlyUnits()) {
		CAllyUnit* au = kv.second;
		CCircuitDef* d = (au != nullptr) ? au->GetCircuitDef() : nullptr;
		Unit* u = (au != nullptr) ? au->GetUnit() : nullptr;
		if ((d == nullptr) || (u == nullptr)) {
			continue;
		}
		if (!bldStep && !d->IsMobile() && !u->IsBeingBuilt()) {
			block.hp[au->GetId()] = std::make_pair(u->GetTeam(), u->GetHealth());
			continue;
		}
		const AIFloat3 pos = au->GetPos(frame);
		const AIFloat3 vel = u->GetVel();
		const float mh = std::max(u->GetMaxHealth(), 1.f);
		const float h = u->GetHealth();
		const float bp = u->IsBeingBuilt() ? u->GetBuildProgress() : 1.f;
		const int team = u->GetTeam();
		block.hp[au->GetId()] = std::make_pair(team, h);
		const int n = std::snprintf(line, sizeof(line), "U %d %d %d %d %.0f %.0f %.1f %.1f %.2f %.2f %lld%s", frame,
			au->GetId(), d->GetId(), team, pos.x, pos.z, vel.x * 30.f, vel.z * 30.f, h / mh, bp, 3LL * shift, cmdTail);
		const size_t row = block.count;
		const size_t len = ArmyNetPutRow(block.rows, block.count, line, n, sizeof(line));
		if (d->IsMobile()) {
			const size_t tail = sizeof(cmdTail) - 1;
			block.mobile[au->GetId()] = {row, (len >= tail) ? len - tail : 0, team, vel.x, vel.z};
		}
	}
	block.enemyStart = block.count;
	ArmyNetEnemyRows(frame, shift, bldStep, true, block);
}

// live: position, velocity and health read from the engine now, through the callback (a radar-only unit's position is
// the radar-error one a player sees); otherwise the enemy cache's copy, as the bridge wrote it before (the parity file).
// Appended to block.rows at block.count. The last-seen team of a blip is kept on the ally team (foeTeam).
void CCircuitAI::ArmyNetEnemyRows(int frame, long long shift, bool bldStep, bool live, CAllyTeam::SArmyNetRows& block)
{
	CAllyTeam::SArmyNetRows& team = allyTeam->armyNetRows;
	char line[256];
	for (auto& kv : GetEnemyInfos()) {
		CEnemyInfo* e = kv.second;
		if (e == nullptr) {
			continue;
		}
		CCircuitDef* d = e->GetCircuitDef();
		if (!bldStep && (d != nullptr) && !d->IsMobile() && !e->IsBeingBuilt()) {
			continue;
		}
		const bool los = e->IsInLOS();
		const bool radar = e->IsInRadarOrLOS() && !los;   // CEnemyInfo exposes "radar or sight"; radar here means radar without sight
		if (!los && !radar) {
			continue;  // a remembered ghost: the model keeps its own memory of what it saw
		}
		// out of sight the engine names no team (-1) and data.py drops such a unit as no enemy: its team when last in
		// sight, or an enemy team for a blip never seen (a player knows a blip is hostile)
		int foe = -1;
		Unit* u = e->GetUnit();
		if ((u != nullptr) && los) {
			foe = u->GetTeam();
			if (foe >= 0) {
				team.foeTeam[e->GetId()] = foe;
			}
		}
		if (foe < 0) {
			auto it = team.foeTeam.find(e->GetId());
			foe = (it != team.foeTeam.end()) ? it->second : armyNetEnemyTeam;
		}
		AIFloat3 pos = e->GetPos();
		AIFloat3 vel = e->GetVel();
		const float mh = (d != nullptr) ? std::max(d->GetHealth(), 1.f) : 1.f;
		float hp = ((d != nullptr) && los) ? e->GetHealth() / mh : 1.f;
		if (live && (u != nullptr)) {
			const AIFloat3 p = u->GetPos();
			if ((p.x == 0.f) && (p.z == 0.f)) {
				++team.zeroPos;
			} else {
				pos = p;
				vel = u->GetVel();
				if ((d != nullptr) && los) {
					hp = u->GetHealth() / mh;
				}
			}
		}
		const long long bits = los ? 1LL : 2LL;   // the recorder's bits for this side: 1 in sight, 2 on radar only
		const int n = std::snprintf(line, sizeof(line), "U %d %d %d %d %.0f %.0f %.1f %.1f %.2f %.2f %lld %d %.0f %.0f\n",
			frame, e->GetId(), (d != nullptr) ? d->GetId() : 0, foe, pos.x, pos.z, vel.x * 30.f, vel.z * 30.f, hp,
			(los && e->IsBeingBuilt()) ? 0.5f : 1.f, bits * shift, -1, -1.f, -1.f);
		ArmyNetPutRow(block.rows, block.count, line, n, sizeof(line));
	}
}

void CCircuitAI::ArmyNetWriteState(int frame, bool served)
{
	// this side's bits in the sight mask: two bits per ally team, in ally-id order (the gadget's sightMask)
	int k = 0;
	{
		const int nTeams = game->GetTeams();
		std::set<int> allies;
		for (int t = 0; t < nTeams; ++t) {
			allies.insert(game->GetTeamAllyTeam(t));
		}
		for (int a : allies) {
			if (a == allyTeamId) {
				break;
			}
			++k;
		}
	}
	const long long shift = 1LL << (2 * k);
	// BUILDINGS EVERY 10 S, as the replay recorder writes them (the training data): the model's memory keeps them in
	// between. Our own still read their health, for the hits they take.
	const bool bldStep = (frame % (FRAMES_PER_SEC * 10) == 0);
	CAllyTeam::SArmyNetRows& team = allyTeam->armyNetRows;
	const int minute = frame / (FRAMES_PER_SEC * 60);
	if (minute != team.zeroMin) {
		team.zeroPrev = team.zeroPos;
		team.zeroPos = 0;
		team.zeroMin = minute;
	}
	CAllyTeam::SArmyNetRows own;
	const CAllyTeam::SArmyNetRows* use = &team;
	if (team.frame != frame) {
		if (served) {
			ArmyNetBuildRows(frame, shift, bldStep, team);
		} else {
			ArmyNetBuildRows(frame, shift, bldStep, own);
			use = &own;
		}
	}
	const CAllyTeam::SArmyNetRows& block = *use;
	char line[256];
	std::unordered_map<ICoreUnit::Id, float> hpNow;
	hpNow.reserve(armyNetHp.size() + 16);
	for (auto& kv : block.hp) {
		if (kv.second.first == teamId) {
			hpNow[kv.first] = kv.second.second;
		}
	}
	// our own mobiles' rows carry their command: the ally team's unit wrappers belong to whichever of our seats made
	// them, and through another seat's they read an empty queue. The block is filtered by team, not walked through
	// GetTeamUnits: a unit of ours the ally team does not list has no row to carry it.
	std::unordered_map<size_t, std::pair<size_t, std::string>> mine;   // row -> (prefix length, command fields)
	int scOwn = 0, scCmd = 0, scHeldMoving = 0, scHeldMovingCmd = 0;
	for (auto& kv : block.mobile) {
		const CAllyTeam::SArmyNetMobile& m = kv.second;
		CCircuitUnit* unit = (m.team == teamId) ? GetTeamUnit(kv.first) : nullptr;
		if (unit == nullptr) {
			continue;
		}
		int c = -1;
		float tx = -1.f, tz = -1.f;
		std::vector<springai::Command*> cmds = unit->GetUnit()->GetCurrentCommands();
		if (!cmds.empty()) {
			c = cmds[0]->GetId();
			std::vector<float> p = cmds[0]->GetParams();
			if (p.size() >= 3) {
				tx = p[0];
				tz = p[2];
			} else if (p.size() == 1) {
				CEnemyInfo* en = GetEnemyInfo((ICoreUnit::Id)p[0]);
				if (en != nullptr) {
					tx = en->GetPos().x;
					tz = en->GetPos().z;
				}
			}
		}
		for (springai::Command* cmd : cmds) {
			delete cmd;
		}
		++scOwn;
		scCmd += (c != -1) ? 1 : 0;
		// raw velocity, elmos a frame (the row holds it x30)
		if ((armyNetHeld.find(kv.first) != armyNetHeld.end()) && (m.vx * m.vx + m.vz * m.vz > 0.04f)) {
			++scHeldMoving;
			scHeldMovingCmd += (c != -1) ? 1 : 0;
		}
		if (c != -1) {
			const int n = std::snprintf(line, sizeof(line), " %d %.0f %.0f\n", c, tx, tz);
			mine[m.row] = std::make_pair(m.prefix, std::string(line, (n < 0) ? 0 : std::min((size_t)n, sizeof(line) - 1)));
		}
	}
	if (frame % (FRAMES_PER_SEC * 60) < 10) {
		LOG("apex: armynet t=%i seat_check f=%i own=%i cmd=%i heldMoving=%i heldMovingCmd=%i zeroPosLastMin=%i %s", teamId,
			frame, scOwn, scCmd, scHeldMoving, scHeldMovingCmd, team.zeroPrev,
			((scHeldMoving >= 3) && (scHeldMovingCmd == 0)) ? "FAIL" : "ok");
	}
	size_t headLen = 16;
	for (size_t i = 0; i < block.enemyStart; ++i) {
		headLen += block.rows[i].size();
	}
	std::string head;
	head.reserve(headLen + mine.size() * 8);
	head += "F ";
	head += std::to_string(frame);
	head += "\n";
	for (size_t i = 0; i < block.enemyStart; ++i) {
		auto it = mine.find(i);
		if (it != mine.end()) {
			head.append(block.rows[i], 0, it->second.first);
			head += it->second.second;
		} else {
			head += block.rows[i];
		}
	}
	std::ostringstream out;
	// the hits our units took since the last write: health lost, credited to the last attacker the engine named
	for (auto& kv : armyNetHitBy) {
		auto was = armyNetHp.find(kv.first);
		auto now = hpNow.find(kv.first);
		if ((was == armyNetHp.end()) || (now == hpNow.end())) {
			continue;
		}
		const float dmg = was->second - now->second;
		if (dmg > 0.f) {
			std::snprintf(line, sizeof(line), "X %d %d %d %.0f\n", frame, kv.second, kv.first, dmg);
			out << line;
		}
	}
	armyNetHitBy.clear();
	armyNetHp.swap(hpNow);
	if (armyNetEnemyHits) {
		// health enemies lost in our sight since the last write (in sight at both), and the last health of those that
		// died in sight, at the frame they were last listed (Y frame victim damage; training's plane 22)
		std::unordered_map<ICoreUnit::Id, float> eNow;
		eNow.reserve(armyNetEnemyHp.size() + 16);
		for (auto& kv : GetEnemyInfos()) {
			CEnemyInfo* e = kv.second;
			if ((e == nullptr) || !e->IsInLOS()) {
				continue;
			}
			Unit* u = e->GetUnit();
			if (u == nullptr) {
				continue;
			}
			const float h = u->GetHealth();
			eNow[e->GetId()] = h;
			auto was = armyNetEnemyHp.find(e->GetId());
			if ((was != armyNetEnemyHp.end()) && (was->second > h)) {
				std::snprintf(line, sizeof(line), "Y %d %d %.0f\n", frame, e->GetId(), was->second - h);
				out << line;
			}
		}
		for (ICoreUnit::Id id : armyNetEnemyKilled) {
			auto was = armyNetEnemyHp.find(id);
			if ((was != armyNetEnemyHp.end()) && (was->second > 0.f) && (armyNetEnemyHpFrame >= 0)) {
				std::snprintf(line, sizeof(line), "Y %d %d %.0f\n", armyNetEnemyHpFrame, id, was->second);
				out << line;
			}
		}
		armyNetEnemyKilled.clear();
		armyNetEnemyHp.swap(eNow);
		armyNetEnemyHpFrame = frame;
	}
	ArmyNetWriteEconomy(frame, out);
	std::snprintf(line, sizeof(line), "K %d %.0f %.0f %.0f %.0f %.0f", frame, armyNetLostMob, armyNetLostBld,
		armyNetKillMob, armyNetKillBld, armyNetDmgTaken);
	out << line;
	for (const std::pair<int, ICoreUnit::Id>& p : armyNetSeenDead) {
		if (p.first >= frame - ARMYNET_DEAD_KEEP) {
			out << " " << p.second;
		}
	}
	out << "\n";
	for (const auto& z : gArmyNetZone) {
		out << "Z " << z.first << " " << z.second << "\n";
	}
	for (const auto& a : gArmyNetAir) {
		out << "J " << a.first << " " << a.second << "\n";
	}
	out << "E " << frame << "\n";
	const std::string tail = out.str();
	auto put = [&](const std::string& path, const std::vector<std::string>& rows, size_t from, size_t to) {
		std::ofstream fh(ArmyNetFsPath(path), std::ios::out | std::ios::trunc);
		if (fh) {
			fh << head;
			for (size_t i = from; i < to; ++i) {
				fh << rows[i];
			}
			fh << tail;
		}
	};
	if ((armyNetPipe != nullptr) && armyNetPipe->IsAlive()) {
		std::string msg;
		size_t len = head.size() + tail.size();
		for (size_t i = block.enemyStart; i < block.count; ++i) {
			len += block.rows[i].size();
		}
		msg.reserve(len);
		msg += head;
		for (size_t i = block.enemyStart; i < block.count; ++i) {
			msg += block.rows[i];
		}
		msg += tail;
		armyNetPipe->Send(std::move(msg));
	}
	if ((armyNetPipe == nullptr) || !armyNetPipe->IsAlive() || armyNetPipeCheck) {
		put(armyNetDir + "armynet_state.txt", block.rows, block.enemyStart, block.count);
	}
	if (armyNetParity && (frame % 60 == 0)) {
		// the same state twice, live enemy rows and the enemy cache's (this seat's own enemy list, the team's blip
		// teams), for the parity read (serve_replay on both)
		CAllyTeam::SArmyNetRows cached;
		ArmyNetEnemyRows(frame, shift, bldStep, false, cached);
		char name[64];
		std::snprintf(name, sizeof(name), "parity/live-%07d.txt", frame);
		put(armyNetDir + name, block.rows, block.enemyStart, block.count);
		std::snprintf(name, sizeof(name), "parity/cached-%07d.txt", frame);
		put(armyNetDir + name, cached.rows, 0, cached.count);
	}
}

// The economy line (Fable 11-29, roadmap 11: the army knows the economy), our own team's only, recomputed once a second
// and written with every state:
//   B frame metalIncome metalPull metalStored metalStorage energyIncome energyPull energyStored armySpend
// income and pull (what we try to spend) are means of the last 10 one-second samples; armySpend is the metal put into
// our armed mobile units (finished at cost, building at cost x progress) over those 10 s, per second;
//   L def x z cost built kind
// one per build in flight (built = its progress) or ordered and not started (built 0): every factory, and the
// ECO_TOP costliest other builds. No size rule here (Fable 11-29): what is large against income (on the B line) is
// the reader's to decide, so a change needs no rebuild. kind: lab (a factory), gantry (a factory costing GANTRY_X
// times our cheapest factory type or more: C++ has no tier), energy (it makes energy), other.
static constexpr int ECO_TOP = 6;
static constexpr float GANTRY_X = 8.f;

void CCircuitAI::ArmyNetWriteEconomy(int frame, std::ostringstream& out)
{
	std::string& text = armyNetEcoText;
	if ((armyNetEcoAt < 0) || (frame - armyNetEcoAt >= FRAMES_PER_SEC)) {
		const auto t0 = std::chrono::steady_clock::now();
		armyNetEcoAt = frame;
		CEconomyManager* em = economyManager.get();
		auto isLab = [](CCircuitDef& cd) {
			return !cd.IsMobile() && cd.IsBuilder() && !cd.IsAssist() && (cd.GetDef() != nullptr)
				&& (cd.GetDef()->GetBuildSpeed() > 0.f);
		};
		if (armyNetMinLab < 0.f) {
			armyNetMinLab = 0.f;
			for (CCircuitDef& cd : GetCircuitDefs()) {
				if (isLab(cd) && (cd.GetCostM() > 0.f) && ((armyNetMinLab <= 0.f) || (cd.GetCostM() < armyNetMinLab))) {
					armyNetMinLab = cd.GetCostM();
				}
			}
		}
		const float mInc = em->GetAvgMetalIncome();
		auto kindOf = [&](CCircuitDef* d) -> const char* {
			if (isLab(*d)) {
				return ((armyNetMinLab > 0.f) && (d->GetCostM() >= GANTRY_X * armyNetMinLab)) ? "gantry" : "lab";
			}
			return (em->GetEnergyMake(d) > 0.f) ? "energy" : "other";
		};
		char line[256];
		std::string lines;
		// the other builds: the ECO_TOP costliest, kept by insertion (no sort of the whole list)
		struct SBuild { float cost; std::string text; };
		std::array<SBuild, ECO_TOP> top;
		int nTop = 0;
		auto offer = [&](float cost, const char* text) {
			if ((nTop == ECO_TOP) && (cost <= top[ECO_TOP - 1].cost)) {
				return;
			}
			int i = std::min(nTop, ECO_TOP - 1);
			while ((i > 0) && (top[i - 1].cost < cost)) {
				top[i] = top[i - 1];
				--i;
			}
			top[i] = {cost, text};
			nTop = std::min(nTop + 1, ECO_TOP);
		};
		float inProgress = 0.f;
		for (auto& kv : teamUnits) {
			CCircuitUnit* cu = kv.second;
			CCircuitDef* d = (cu != nullptr) ? cu->GetCircuitDef() : nullptr;
			Unit* u = (cu != nullptr) ? cu->GetUnit() : nullptr;
			if ((d == nullptr) || (u == nullptr) || cu->IsDead()) {
				continue;
			}
			const bool building = u->IsBeingBuilt();
			const float bp = building ? u->GetBuildProgress() : 1.f;
			UnitDef* ud = d->GetDef();
			const bool armedMobile = d->IsMobile() && !d->IsRoleComm() && (d->GetRawDps() > 0.f)
				&& ((ud == nullptr) || (ud->GetBuildSpeed() <= 0.f));
			if (armedMobile) {
				if (building) {
					inProgress += d->GetCostM() * bp;
				} else if (armyNetArmyDoneIds.insert(kv.first).second) {
					armyNetArmyDone += d->GetCostM();
				}
			}
			if (building && (ud != nullptr)) {
				const AIFloat3 pos = cu->GetPos(frame);
				std::snprintf(line, sizeof(line), "L %s %.0f %.0f %.0f %.2f %s\n", ud->GetName(), pos.x, pos.z,
					d->GetCostM(), bp, kindOf(d));
				if (isLab(*d)) {
					lines += line;
				} else {
					offer(d->GetCostM(), line);
				}
			}
		}
		for (int t = 0; t < static_cast<int>(IBuilderTask::BuildType::_SIZE_); ++t) {
			for (IBuilderTask* task : builderManager->GetTasks(static_cast<IBuilderTask::BuildType>(t))) {
				CCircuitDef* d = task->GetBuildDef();
				if ((task->GetTarget() != nullptr) || (d == nullptr) || (d->GetDef() == nullptr)) {
					continue;  // started ones are in flight above
				}
				const AIFloat3& pos = task->GetPosition();
				std::snprintf(line, sizeof(line), "L %s %.0f %.0f %.0f 0.00 %s\n", d->GetDef()->GetName(), pos.x, pos.z,
					d->GetCostM(), kindOf(d));
				if (isLab(*d)) {
					lines += line;
				} else {
					offer(d->GetCostM(), line);
				}
			}
		}
		for (int i = 0; i < nTop; ++i) {
			lines += top[i].text;
		}
		std::array<float, 6>& s = armyNetEco[armyNetEcoCount % ARMYNET_ECO_N];
		s = {(float)frame, mInc, em->GetMetalPull(), em->GetAvgEnergyIncome(), em->GetEnergyPull(),
			armyNetArmyDone + inProgress};
		++armyNetEcoCount;
		const int n = std::min(armyNetEcoCount, ARMYNET_ECO_N);
		float mi = 0.f, mp = 0.f, ei = 0.f, ep = 0.f;
		int oldest = -1;
		for (int i = 0; i < n; ++i) {
			const std::array<float, 6>& r = armyNetEco[i];
			mi += r[1];
			mp += r[2];
			ei += r[3];
			ep += r[4];
			if ((oldest < 0) || (r[0] < armyNetEco[oldest][0])) {
				oldest = i;
			}
		}
		const std::array<float, 6>& o = armyNetEco[oldest];
		const float dt = (s[0] - o[0]) / FRAMES_PER_SEC;
		const float armySpend = (dt > 0.f) ? (s[5] - o[5]) / dt : 0.f;
		std::snprintf(line, sizeof(line), "B %d %.1f %.1f %.0f %.0f %.1f %.1f %.0f %.1f\n", frame, mi / n, mp / n,
			em->GetMetalCur(), em->GetMetalStore(), ei / n, ep / n, em->GetEnergyCur(), armySpend);
		text = std::string(line) + lines;
		armyNetEcoUs += std::chrono::duration<double, std::micro>(std::chrono::steady_clock::now() - t0).count();
		++armyNetEcoWrites;
	}
	out << text;
}

// Wait mode: block until armynet_orders.txt holds a complete answer ("O <frame>" ... "E") for stateFrame or later, at
// most ARMYNET_WAIT_MS, reading the file every 2 ms with ArmyNetSlurp (it never blocks the server).
static constexpr int ARMYNET_WAIT_MS = 2000;

void CCircuitAI::ArmyNetWaitOrders(int stateFrame)
{
	const auto t0 = std::chrono::steady_clock::now();
	if ((armyNetPipe != nullptr) && armyNetPipe->IsAlive() && (lastFrame >= armyNetPipeFileUntil)) {
		// the channel's answers arrive whole; the condition wakes on one
		if (armyNetPipe->Wait(ARMYNET_WAIT_MS, stateFrame)) {
			++armyNetWaits;
			armyNetWaitMs += std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
		} else {
			++armyNetWaitTimeouts;
			LOG("apex: armynet t=%i wait timeout: no orders for frame %i after %ims", teamId, stateFrame,
				ARMYNET_WAIT_MS);
		}
		return;
	}
	const std::string path = armyNetDir + "armynet_orders.txt";
	bool waited = false;
	std::string text;
	while (true) {
		if ((armyNetPipe != nullptr) && armyNetPipe->Wait(0, stateFrame)) {   // just after connecting: either way
			break;
		}
		// a complete answer: "O <frame>" first, frame at least the state's, and "E" as the last line
		if (ArmyNetSlurp(path, text) && (text.rfind("O ", 0) == 0) && (std::atoi(text.c_str() + 2) >= stateFrame)) {
			size_t end = text.find_last_not_of("\r\n");
			size_t start = (end == std::string::npos) ? std::string::npos : text.find_last_of('\n', end);
			const std::string last = (end == std::string::npos) ? std::string()
				: text.substr((start == std::string::npos) ? 0 : start + 1, end - ((start == std::string::npos) ? 0 : start + 1) + 1);
			if (last == "E") {
				break;
			}
		}
		const double ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
		if (ms >= ARMYNET_WAIT_MS) {
			++armyNetWaitTimeouts;
			LOG("apex: armynet t=%i wait timeout: no orders for frame %i after %ims", teamId, stateFrame,
				ARMYNET_WAIT_MS);
			break;
		}
		waited = true;
		std::this_thread::sleep_for(std::chrono::milliseconds(2));
	}
	if (waited) {
		++armyNetWaits;
		armyNetWaitMs += std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
	}
}


// The rules air's scorer (Fable L128). At each WAIT/GO the script hands the helper the candidates it priced
// (armynet_air_ask.txt: a "Q <dec> ..." line, "A ..." lines, "E") and waits at most ARMYNET_AIR_WAIT_MS for
// armynet_air_reply.txt to hold "W <dec> ..." and end in "E". The reply goes back to the script; "" when the launch
// file lacks --air-ask, no helper has answered this seat in 5 s, or the time ran out (the script keeps its numbers).
static constexpr int ARMYNET_AIR_WAIT_MS = 150;

std::string CCircuitAI::ArmyNetAirAsk(const std::string& ask)
{
	if (!armyNetAirAsk || armyNetDir.empty() || (ask.rfind("Q ", 0) != 0)) {
		return "";
	}
	if ((armyNetOrdersAt < 0) || (lastFrame - armyNetOrdersAt > FRAMES_PER_SEC * 5)) {
		++armyNetAirNoHelper;
		LOG("apex: armynet t=%i air-ask f=%i no helper", teamId, lastFrame);
		return "";
	}
	const int dec = std::atoi(ask.c_str() + 2);
	{
		std::ofstream fh(ArmyNetFsPath(armyNetDir + "armynet_air_ask.txt"), std::ios::out | std::ios::trunc | std::ios::binary);
		if (!fh) {
			return "";
		}
		fh << ask << "E\n";
	}
	const auto t0 = std::chrono::steady_clock::now();
	const std::string path = armyNetDir + "armynet_air_reply.txt";
	const std::string want = "W " + std::to_string(dec) + " ";
	std::string text;
	while (true) {
		if (ArmyNetSlurp(path, text)) {
			const size_t end = text.find_last_not_of("\r\n");
			const size_t w = text.find(want);
			if ((end != std::string::npos) && (text[end] == 'E') && ((end == 0) || (text[end - 1] == '\n'))
				&& (w != std::string::npos) && ((w == 0) || (text[w - 1] == '\n')))
			{
				break;
			}
		}
		const double ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
		if (ms >= ARMYNET_AIR_WAIT_MS) {
			++armyNetAirTimeouts;
			LOG("apex: armynet t=%i air-ask f=%i dec=%i timeout %ims (asks %i, timeouts %i)", teamId, lastFrame, dec,
				ARMYNET_AIR_WAIT_MS, armyNetAirAsks + 1, armyNetAirTimeouts);
			++armyNetAirAsks;
			return "";
		}
		std::this_thread::sleep_for(std::chrono::milliseconds(1));
	}
	const double ms = std::chrono::duration<double, std::milli>(std::chrono::steady_clock::now() - t0).count();
	++armyNetAirAsks;
	armyNetAirMs += ms;
	armyNetAirMaxMs = std::max(armyNetAirMaxMs, ms);
	LOG("apex: armynet t=%i air-ask f=%i dec=%i ms=%.1f (asks %i, timeouts %i, mean %.1f, max %.1f)", teamId, lastFrame,
		dec, ms, armyNetAirAsks, armyNetAirTimeouts, armyNetAirMs / std::max(1, armyNetAirAsks - armyNetAirTimeouts),
		armyNetAirMaxMs);
	return text;
}
void CCircuitAI::ArmyNetDamaged(CCircuitUnit* unit, ICoreUnit::Id attackerId)
{
	if (unit != nullptr) {
		armyNetHitBy[unit->GetId()] = attackerId;
	}
}

// The K line (Fable 11-30, the history inputs; recent trading is his central example), written with every state:
//   K frame lostMobile lostBuildings killedMobile killedBuildings damageTaken [id ...]
// metal totals since the start: our armed mobile units (class army, or air with a weapon) and our buildings lost;
// enemy units and buildings killed while in our LOS (what a player sees die); damage our units took, as metal
// (damage over the type's health times its cost; X lines are per state and lost when the reader skips one). Deaths
// count finished units only, as the replay
// side counts them (tools/armynet/history.py). Then the ids of the enemies seen to die in the last 60 s, so the
// reader's memory drops them from their army. Totals and a 60-s list, so a reader that skips states misses nothing.
static bool ArmyNetArmedMobile(CCircuitDef* d)
{
	const char* c = ArmyNetClass(d);
	if (std::strcmp(c, "army") == 0) {
		return true;
	}
	if (std::strcmp(c, "air") != 0) {
		return false;
	}
	UnitDef* ud = d->GetDef();
	if (ud == nullptr) {
		return false;
	}
	std::vector<WeaponMount*> mounts = ud->GetWeaponMounts();
	const bool armed = !mounts.empty();
	for (WeaponMount* m : mounts) {
		delete m;
	}
	return armed;
}

void CCircuitAI::ArmyNetUnitDestroyed(CCircuitUnit* unit)
{
	if (unit == nullptr) {
		return;
	}
	armyNetNeverOrdered.erase(unit->GetId());
	armyNetCapOut.erase(unit->GetId());
	armyNetCapSince.erase(unit->GetId());
	if (!unit->IsFinished()) {
		return;
	}
	CCircuitDef* d = unit->GetCircuitDef();
	if (!d->IsMobile()) {
		armyNetLostBld += d->GetCostM();
	} else if (ArmyNetArmedMobile(d)) {
		armyNetLostMob += d->GetCostM();
	}
}

void CCircuitAI::ArmyNetEnemyDestroyed(CEnemyInfo* enemy, int frame)
{
	if ((enemy == nullptr) || !enemy->IsInLOS()) {
		return;
	}
	if (armyNetEnemyHits) {
		armyNetEnemyKilled.push_back(enemy->GetId());
	}
	if (enemy->IsBeingBuilt()) {
		return;
	}
	CCircuitDef* d = enemy->GetCircuitDef();
	if (d == nullptr) {
		return;
	}
	(d->IsMobile() ? armyNetKillMob : armyNetKillBld) += d->GetCostM();
	auto old = std::find_if(armyNetSeenDead.begin(), armyNetSeenDead.end(),
		[frame](const std::pair<int, ICoreUnit::Id>& p) { return p.first >= frame - ARMYNET_DEAD_KEEP; });
	armyNetSeenDead.erase(armyNetSeenDead.begin(), old);
	armyNetSeenDead.emplace_back(frame, enemy->GetId());
}

void CCircuitAI::ArmyNetHold()
{
	// NO MODEL, NO HOLD: the option on with serve.py not running (or stopped) would leave the army standing where it
	// was made. Units are held only while new orders arrive; after 20 s without, every held unit goes back to the AI.
	const bool modelLive = (armyNetOrdersAt >= 0) && (lastFrame - armyNetOrdersAt <= FRAMES_PER_SEC * 20);
	if (!modelLive) {
		if (!armyNetHeld.empty()) {
			int back = 0;
			for (ICoreUnit::Id id : armyNetHeld) {
				CCircuitUnit* unit = GetTeamUnit(id);
				if ((unit != nullptr) && !unit->IsDead()) {
					ArmyNetMoveRestore(unit);
				}
				if ((unit != nullptr) && UnitControl(unit, true)) {
					++back;
				}
			}
			armyNetHeld.clear();
			armyNetMoveHeld.clear();
			armyNetNeverOrdered.clear();
			LOG("apex: armynet t=%i f=%i no orders for 20 s: %i units back to the AI", teamId, lastFrame, back);
		}
		return;
	}
	// a held id whose unit is gone (dead, given away): drop it, so a reused id is not taken as held
	for (auto it = armyNetHeld.begin(); it != armyNetHeld.end(); ) {
		CCircuitUnit* unit = GetTeamUnit(*it);
		if ((unit == nullptr) || unit->IsDead()) {
			armyNetMoveHeld.erase(*it);
			it = armyNetHeld.erase(it);
		} else {
			++it;
		}
	}
	for (auto it = armyNetReleasedUntil.begin(); it != armyNetReleasedUntil.end(); ) {
		it = (it->second <= lastFrame) ? armyNetReleasedUntil.erase(it) : std::next(it);
	}
	// past the token cap: held again once off the helper's list for 30 s, so a unit at the edge does not flap
	for (auto it = armyNetCapOut.begin(); it != armyNetCapOut.end(); ) {
		it = (lastFrame - it->second > FRAMES_PER_SEC * 30) ? armyNetCapOut.erase(it) : std::next(it);
	}
	for (auto& kv : teamUnits) {
		CCircuitUnit* unit = kv.second;
		if ((unit == nullptr) || unit->IsDead() || (armyNetHeld.find(kv.first) != armyNetHeld.end()) || !ArmyNetFocus(unit)
			|| (armyNetReleasedUntil.find(kv.first) != armyNetReleasedUntil.end())
			|| (armyNetCapOut.find(kv.first) != armyNetCapOut.end()))
		{
			continue;
		}
		if (unit->GetUnit()->IsBeingBuilt()) {
			continue;
		}
		if ((unit->GetTask() != nullptr) && (unit->GetTask()->GetType() != IUnitTask::Type::PLAYER)) {
			UnitControl(unit, false);
		}
		// the model commands it now: clear a set target our fight logic left on (his 11-25)
		unit->GetUnit()->ExecuteCustomCommand(CMD_UNIT_CANCEL_TARGET, {});
		armyNetHeld.insert(kv.first);
		armyNetNeverOrdered.emplace(kv.first, lastFrame);
		ArmyNetMoveHold(unit);
	}
}

void CCircuitAI::ArmyNetMoveHold(CCircuitUnit* unit)
{
	CCircuitDef* d = unit->GetCircuitDef();
	if ((armyNetMoveMode == 0) || d->IsAbleToFly()) {
		return;
	}
	if (armyNetMoveMode == 1) {
		if (armyNetMeanRange < 0.f) {
			// the ground field: the armed mobile land defs a player can reach from a commander's build tree (the
			// script's Catalog reach cut: no scavenger or raptor defs), available, not builders or commanders
			std::set<CCircuitDef::Id> reach;
			std::vector<CCircuitDef*> q;
			for (CCircuitDef& g : GetCircuitDefs()) {
				if ((g.GetDef() != nullptr) && g.IsRoleComm() && reach.insert(g.GetId()).second) {
					q.push_back(&g);
				}
			}
			for (size_t qi = 0; qi < q.size(); ++qi) {
				for (CCircuitDef::Id b : q[qi]->GetBuildOptions()) {
					CCircuitDef* bd = GetCircuitDef(b);
					if ((bd == nullptr) || (bd->GetDef() == nullptr) || !bd->IsAvailable() || !reach.insert(b).second) {
						continue;
					}
					if (bd->IsBuilder()) {
						q.push_back(bd);
					}
				}
			}
			float sum = 0.f;
			int n = 0;
			for (CCircuitDef& g : GetCircuitDefs()) {
				if ((g.GetDef() != nullptr) && (reach.find(g.GetId()) != reach.end()) && g.IsMobile() && !g.IsAbleToFly()
					&& !g.IsFloater() && !g.IsSubmarine() && !g.IsBuilder() && !g.IsRoleComm()
					&& (g.GetRawDps() > 0.f) && (g.GetMaxRange(CCircuitDef::RangeType::LAND) > 0.f))
				{
					sum += g.GetMaxRange(CCircuitDef::RangeType::LAND);
					++n;
				}
			}
			armyNetMeanRange = (n > 0) ? sum / n : 0.f;
			LOG("apex: armynet t=%i movestate reach: ground field mean range %.0f over %i defs", teamId, armyNetMeanRange, n);
		}
		if (d->GetMaxRange(CCircuitDef::RangeType::LAND) <= armyNetMeanRange) {
			return;
		}
	}
	unit->TrySetMoveState(CCircuitDef::MoveType::HOLD_POS);
	armyNetMoveHeld.insert(unit->GetId());
	++armyNetMsSet;
}

void CCircuitAI::ArmyNetMoveRestore(CCircuitUnit* unit)
{
	if (armyNetMoveHeld.erase(unit->GetId()) == 0) {
		return;
	}
	unit->TrySetMoveState(unit->GetCircuitDef()->GetMoveState());
	++armyNetMsRestored;
}

void CCircuitAI::ArmyNetReadOrders()
{
	// read whole each time (a small file, three reads a game-second): whether it is new is its frame, not the file's
	// time, which MinGW gives in whole seconds (11-30: two same-size answers in one second, the second never read)
	std::string text;
	bool got = (armyNetPipe != nullptr) && armyNetPipe->Take(text);
	if (!got && !armyNetPipeStash.empty()) {
		text.swap(armyNetPipeStash);
		armyNetPipeStash.clear();
		got = true;
	}
	if (!got) {
		// on the channel nothing new; just after connecting the file may still bring the answer in flight
		if ((armyNetPipe != nullptr) && armyNetPipe->IsAlive() && (lastFrame >= armyNetPipeFileUntil)) {
			return;
		}
		if (!ArmyNetSlurp(armyNetDir + "armynet_orders.txt", text)) {
			return;
		}
	}
	std::istringstream fh(text);
	std::string head;
	if (!std::getline(fh, head) || (head.rfind("O ", 0) != 0)) {
		return;
	}
	const int frame = std::atoi(head.c_str() + 2);
	if (frame <= armyNetLastOrders) {   // already applied
		return;
	}
	if (frame > lastFrame + FRAMES_PER_SEC) {   // from another game
		return;
	}
	std::vector<std::string> lines;
	std::string ln;
	bool complete = false;
	while (std::getline(fh, ln)) {
		if (!ln.empty() && (ln.back() == '\r')) {
			ln.pop_back();
		}
		if (ln == "E") {
			complete = true;
			break;
		}
		if (!ln.empty()) {
			lines.push_back(ln);
		}
	}
	if (!complete) {
		return;  // serve.py is still writing it
	}
	armyNetLastOrders = frame;
	armyNetOrdersAt = lastFrame;
	std::vector<CCircuitUnit*> released;
	armyNetCapOver = armyNetCapOverKept = 0;
	std::set<ICoreUnit::Id> capListed;
	for (const std::string& item : lines) {
		if (item[0] == 'C') {
			// own units the helper had no token for (its 160 cap): nobody would order them. One on this list for 5 s
			// running goes to the rules army, fighting where it stands as the hybrid release does (the cheapest units,
			// often at the front); it is held again after 30 s off the list (ArmyNetHold)
			std::istringstream cs(item.substr(1));
			ICoreUnit::Id cid;
			while (cs >> cid) {
				CCircuitUnit* unit = GetTeamUnit(cid);
				if ((unit == nullptr) || unit->IsDead()) {
					continue;
				}
				capListed.insert(cid);
				armyNetCapOut[cid] = lastFrame;
				armyNetCapSince.emplace(cid, lastFrame);
				const bool held = armyNetHeld.find(cid) != armyNetHeld.end();
				++(held ? armyNetCapOver : armyNetCapOverKept);
				if (held && (lastFrame - armyNetCapSince[cid] >= FRAMES_PER_SEC * 5)) {
					armyNetHeld.erase(cid);
					armyNetNeverOrdered.erase(cid);
					ArmyNetMoveRestore(unit);
					released.push_back(unit);
					++armyNetCapReleased;
				}
			}
			continue;
		}
		std::vector<float> f;
		std::stringstream ss(item);
		std::string tok;
		while (std::getline(ss, tok, ',')) {
			f.push_back((float)std::atof(tok.c_str()));
		}
		if (f.size() < 2) {
			continue;
		}
		const ICoreUnit::Id uid = (ICoreUnit::Id)f[0];
		const int cmd = (int)f[1];
		if ((cmd == -1) && (f.size() == 3)) {
			// serve --hybrid: a unit in contact goes to the AI's own fight logic for f[2] frames, renewed while in contact
			armyNetReleasedUntil[uid] = lastFrame + (int)f[2];
			armyNetNeverOrdered.erase(uid);
			if (armyNetHeld.erase(uid) > 0) {
				CCircuitUnit* unit = GetTeamUnit(uid);
				if ((unit != nullptr) && !unit->IsDead()) {
					ArmyNetMoveRestore(unit);
					released.push_back(unit);
					++armyNetReleased;
				}
			}
			continue;
		}
		if (armyNetHeld.find(uid) == armyNetHeld.end()) {
			++armyNetRefused;
			continue;
		}
		CCircuitUnit* unit = GetTeamUnit(uid);
		if (unit == nullptr) {
			continue;
		}
		++armyNetApplied;
		armyNetNeverOrdered.erase(uid);
		armyNetOrderedDefs.insert(unit->GetCircuitDef()->GetId());
		if (cmd == 0) {
			TRY_UNIT(this, unit,
				unit->CmdStop();
			)
		} else if ((cmd == 20) && (f.size() == 3)) {
			CEnemyInfo* enemy = GetEnemyInfo((ICoreUnit::Id)f[2]);
			if (enemy != nullptr) {
				TRY_UNIT(this, unit,
					unit->CmdAttack(enemy);
				)
			}
		} else if (f.size() >= 4) {
			AIFloat3 pos(f[2], 0.f, f[3]);
			CTerrainManager::CorrectPosition(pos);
			pos.y = GetElevationAt(pos);
			TRY_UNIT(this, unit,
				if (cmd == 16) {
					unit->CmdFightTo(pos);
				} else if (cmd == 15) {
					unit->CmdPatrolTo(pos);
				} else {
					unit->CmdMoveTo(pos);
				}
			)
		}
	}
	// a unit missing from this answer's C line starts its 5 s again
	for (auto it = armyNetCapSince.begin(); it != armyNetCapSince.end(); ) {
		it = (capListed.find(it->first) == capListed.end()) ? armyNetCapSince.erase(it) : std::next(it);
	}
	ArmyNetFightHere(released);
}

// serve --hybrid: units handed back mid-fight fight where they stand, as squads of the ones within 800 of each other.
// Returned as fresh units (the massing pool) they walked home: Mac 11-24, -941 a unit-minute toward home, damage 264 a
// unit-minute in contact against stock's 631.
void CCircuitAI::ArmyNetFightHere(std::vector<CCircuitUnit*>& units)
{
	CMilitaryManager* mil = GetMilitaryManager();
	std::vector<bool> done(units.size(), false);
	for (size_t i = 0; i < units.size(); ++i) {   // an aircraft is the air layer's, never a ground attack task's
		if (!done[i] && units[i]->GetCircuitDef()->IsAbleToFly()) {
			done[i] = true;
			if ((units[i]->GetTask() != nullptr) && (units[i]->GetTask()->GetType() == IUnitTask::Type::PLAYER)
				&& UnitControl(units[i], true))
			{
				++armyNetAirBack;
			}
		}
	}
	for (size_t i = 0; i < units.size(); ++i) {
		if (done[i] || (units[i]->GetTask() == nullptr) || (units[i]->GetTask()->GetType() != IUnitTask::Type::PLAYER)) {
			continue;
		}
		IFighterTask* task = mil->Enqueue(TaskF::Common(IFighterTask::FightType::ATTACK));
		const AIFloat3 p = units[i]->GetPos(lastFrame);
		for (size_t j = i; j < units.size(); ++j) {
			if (done[j] || (units[j]->GetTask() == nullptr) || (units[j]->GetTask()->GetType() != IUnitTask::Type::PLAYER)
				|| (units[j]->GetPos(lastFrame).SqDistance2D(p) > SQUARE(800.f)))
			{
				continue;
			}
			done[j] = true;
			armyNetAirToGround += units[j]->GetCircuitDef()->IsAbleToFly() ? 1 : 0;
			mil->AssignTask(units[j], task);
			if (units[j]->GetTask()->GetType() == IUnitTask::Type::PLAYER) {
				UnitControl(units[j], true);  // the join refused: never leave it on the model's hold
			}
		}
	}
}

}  // namespace circuit
