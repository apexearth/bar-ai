@echo off
rem Compiles every shared source (no link) with MSVC: a quick check that the pieces fit together.
setlocal
set HERE=%~dp0
set OUT=%HERE%build\check
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
if not exist "%OUT%" mkdir "%OUT%"
cl /nologo /std:c++17 /O2 /fp:precise /EHsc /W3 /MD /D_CRT_SECURE_NO_WARNINGS /c /Fo"%OUT%\\" "%HERE%src\arrays.cpp" "%HERE%src\net.cpp" "%HERE%src\tokens.cpp" "%HERE%src\brain.cpp" || exit /b 1
echo compiled
