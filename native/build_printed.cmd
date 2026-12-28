@echo off
rem Builds and runs printed_check.exe: the fast rounding of engine.h against writing the number out, bit for bit.
setlocal
set HERE=%~dp0
set OUT=%HERE%build
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
if not exist "%OUT%\obj" mkdir "%OUT%\obj"
cl /nologo /std:c++17 /O2 /fp:precise /EHsc /W3 /MD /D_CRT_SECURE_NO_WARNINGS /DBUILDING_AI /DBUILDING_SKIRMISH_AI /I"%HERE%third_party" /I"%HERE%src" /Fo"%OUT%\obj\\" "%HERE%test\printed_check.cpp" /Fe"%OUT%\printed_check.exe" || exit /b 1
"%OUT%\printed_check.exe"
