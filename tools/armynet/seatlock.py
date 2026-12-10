#!/usr/bin/env python3
"""One model server per seat (12-02): the first server to hold `armynet-t<N>/serve.lock` keeps the seat for the game.
The same lock the native helper takes (cpp/armynet/helper.cpp): opened with no sharing and deleted on close, so the
OS drops it when the holder ends, however it ends. A second server, Python or native, cannot open it.

    handle = take_seat(folder)      # exits 4 with a plain line when another server holds the seat
"""
import ctypes
import os
import sys
from ctypes import wintypes

GENERIC_WRITE, OPEN_ALWAYS = 0x40000000, 4
FILE_ATTRIBUTE_NORMAL, FILE_FLAG_DELETE_ON_CLOSE = 0x80, 0x04000000
INVALID = ctypes.c_void_p(-1).value


def take_seat(folder):
    if os.name != "nt":
        return None
    k32 = ctypes.WinDLL("kernel32", use_last_error=True)
    k32.CreateFileW.restype = wintypes.HANDLE
    k32.CreateFileW.argtypes = [wintypes.LPCWSTR, wintypes.DWORD, wintypes.DWORD, ctypes.c_void_p, wintypes.DWORD,
                                wintypes.DWORD, wintypes.HANDLE]
    h = k32.CreateFileW(str(os.path.join(folder, "serve.lock")), GENERIC_WRITE, 0, None, OPEN_ALWAYS,
                        FILE_ATTRIBUTE_NORMAL | FILE_FLAG_DELETE_ON_CLOSE, None)
    if h is None or h == INVALID:
        print("seat %s is already served by another model server; this one exits (set the bot's army option to "
              "own server to use your own)" % os.path.basename(os.path.normpath(str(folder))), flush=True)
        raise SystemExit(4)
    msg = ("%d python serve\n" % os.getpid()).encode()
    k32.WriteFile(h, msg, len(msg), ctypes.byref(wintypes.DWORD()), None)
    return h   # held for the life of the process


if __name__ == "__main__":
    take_seat(sys.argv[1])
    input("holding %s; Enter to release " % sys.argv[1])
