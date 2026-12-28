@echo off
rem Builds the network check (net_parity.exe) with MSVC (VS 2022 Build Tools) into native\build\net\.
rem   native\build_net.cmd
rem   native\build\net\net_parity.exe G:/bar-ai-archive/models/<model>/onnx <path to onnxruntime.dll>
setlocal
set HERE=%~dp0
set OUT=%HERE%build\net
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
if not exist "%OUT%\obj" mkdir "%OUT%\obj"
set CF=/nologo /std:c++17 /O2 /fp:precise /EHsc /W3 /MD /D_CRT_SECURE_NO_WARNINGS
cl %CF% /c /Fo"%OUT%\obj\\" "%HERE%src\arrays.cpp" "%HERE%src\net.cpp" "%HERE%src\line.cpp" "%HERE%test\net_parity.cpp" || exit /b 1
link /nologo "%OUT%\obj\arrays.obj" "%OUT%\obj\net.obj" "%OUT%\obj\line.obj" "%OUT%\obj\net_parity.obj" /OUT:"%OUT%\net_parity.exe" || exit /b 1
echo built %OUT%\net_parity.exe
