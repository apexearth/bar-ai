@echo off
rem Builds the native army helper (armynet.exe) and its parity tool (parity.exe) with MSVC (the Build Tools'
rem vcvars64) against ONNX Runtime 1.21.0 (vendor/ort-1.21.0, the NuGet package). Output in runtime/armynet/native/.
setlocal
set HERE=%~dp0
set REPO=%HERE%..\..
set ORT=%REPO%\vendor\ort-1.21.0
if defined ARMYNET_OUT (set "OUT=%ARMYNET_OUT%") else (set "OUT=%REPO%\runtime\armynet\native")
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
if not exist "%OUT%\obj" mkdir "%OUT%\obj"
set CF=/nologo /std:c++17 /O2 /fp:precise /EHsc /W3 /MD /D_CRT_SECURE_NO_WARNINGS /I"%ORT%\build\native\include"
cl %CF% /c /Fo"%OUT%\obj\\" "%HERE%npmath.cpp" "%HERE%state.cpp" "%HERE%livedefs.cpp" "%HERE%history.cpp" "%HERE%inputs.cpp" ^
   "%HERE%model.cpp" "%HERE%server.cpp" "%HERE%zones.cpp" "%HERE%zone_serve.cpp" "%HERE%parity.cpp" "%HERE%helper.cpp" || exit /b 1
set LIB_OBJ="%OUT%\obj\npmath.obj" "%OUT%\obj\state.obj" "%OUT%\obj\livedefs.obj" "%OUT%\obj\history.obj" "%OUT%\obj\inputs.obj" "%OUT%\obj\model.obj" "%OUT%\obj\server.obj" "%OUT%\obj\zones.obj" "%OUT%\obj\zone_serve.obj"
link /nologo %LIB_OBJ% "%OUT%\obj\parity.obj" /OUT:"%OUT%\parity.exe" /LIBPATH:"%ORT%\runtimes\win-x64\native" onnxruntime.lib || exit /b 1
link /nologo %LIB_OBJ% "%OUT%\obj\helper.obj" /MANIFEST:EMBED /MANIFESTINPUT:"%HERE%armynet.manifest" /OUT:"%OUT%\armynet.exe" /LIBPATH:"%ORT%\runtimes\win-x64\native" onnxruntime.lib || exit /b 1
copy /y "%ORT%\runtimes\win-x64\native\onnxruntime.dll" "%OUT%\" >nul
copy /y "%ORT%\runtimes\win-x64\native\onnxruntime_providers_shared.dll" "%OUT%\" >nul
echo built %OUT%\parity.exe %OUT%\armynet.exe
