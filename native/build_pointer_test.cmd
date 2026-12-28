@echo off
rem pointer_parity.exe for tools/pointer_parity.py
setlocal
set HERE=%~dp0
set "OUT=%HERE%build"
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
if not exist "%OUT%\pobj" mkdir "%OUT%\pobj"
cl /nologo /std:c++17 /O2 /fp:precise /EHsc /W3 /MD /D_CRT_SECURE_NO_WARNINGS /Fo"%OUT%\pobj\\" /Fe"%OUT%\pointer_parity.exe" "%HERE%src\arrays.cpp" "%HERE%src\pointer.cpp" "%HERE%test\pointer_parity.cpp" || exit /b 1
