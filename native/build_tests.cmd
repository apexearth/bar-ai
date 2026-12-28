@echo off
rem Builds the native tests with MSVC (the Build Tools' vcvars64): token_parity.exe (tools/native_parity.py runs it)
rem and token_bench.exe.
rem Output in native\build\. Standard C++17 only, no third-party libraries.
setlocal
set HERE=%~dp0
if defined BL_BUILD (set "OUT=%BL_BUILD%") else (set "OUT=%HERE%build")
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
if not exist "%OUT%\obj" mkdir "%OUT%\obj"
set CF=/nologo /std:c++17 /O2 /fp:precise /EHsc /W3 /MD /D_CRT_SECURE_NO_WARNINGS
cl %CF% /c /Fo"%OUT%\obj\\" "%HERE%src\arrays.cpp" "%HERE%src\tokens.cpp" "%HERE%test\token_parity.cpp" || exit /b 1
link /nologo "%OUT%\obj\arrays.obj" "%OUT%\obj\tokens.obj" "%OUT%\obj\token_parity.obj" /OUT:"%OUT%\token_parity.exe" || exit /b 1
echo built %OUT%\token_parity.exe
rem token_bench.exe: the tokenizer's time on a live View dump (the AI's dump_frames files)
cl %CF% /c /Fo"%OUT%\obj\\" "%HERE%test\token_bench.cpp" || exit /b 1
link /nologo "%OUT%\obj\arrays.obj" "%OUT%\obj\tokens.obj" "%OUT%\obj\token_bench.obj" /OUT:"%OUT%\token_bench.exe" || exit /b 1
echo built %OUT%\token_bench.exe
