@echo off
rem The zone model's parity tool (m3parity.exe) with MSVC against ONNX Runtime 1.21.0. Output in runtime/armynet/native/.
setlocal
set HERE=%~dp0
set REPO=%HERE%..\..
set ORT=%REPO%\vendor\ort-1.21.0
if defined ARMYNET_OUT (set "OUT=%ARMYNET_OUT%") else (set "OUT=%REPO%\runtime\armynet\native")
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
if not exist "%OUT%\obj" mkdir "%OUT%\obj"
set CF=/nologo /std:c++17 /O2 /fp:precise /EHsc /W3 /MD /D_CRT_SECURE_NO_WARNINGS /I"%ORT%\build\native\include"
cl %CF% /c /Fo"%OUT%\obj\\" "%HERE%history.cpp" "%HERE%model.cpp" "%HERE%zones.cpp" "%HERE%m3parity.cpp" || exit /b 1
link /nologo "%OUT%\obj\history.obj" "%OUT%\obj\model.obj" "%OUT%\obj\zones.obj" "%OUT%\obj\m3parity.obj" /OUT:"%OUT%\m3parity.exe" /LIBPATH:"%ORT%\runtimes\win-x64\native" onnxruntime.lib || exit /b 1
echo built %OUT%\m3parity.exe
