@echo off
rem Builds and runs line_speed.exe: how long sharing out a formation's spots takes, by group size.
setlocal
set HERE=%~dp0
set OUT=%HERE%build
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
if not exist "%OUT%\obj" mkdir "%OUT%\obj"
cl /nologo /std:c++17 /O2 /fp:precise /EHsc /W3 /MD /I"%HERE%src" /Fo"%OUT%\obj\\" "%HERE%test\line_speed.cpp" "%HERE%src\line.cpp" /Fe"%OUT%\line_speed.exe" || exit /b 1
"%OUT%\line_speed.exe"
