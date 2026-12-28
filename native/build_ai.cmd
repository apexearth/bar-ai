@echo off
rem Builds the BARLearned Skirmish AI (SkirmishAI.dll) with MSVC (the Build Tools' vcvars64), against the engine's
rem plain C AI interface in native/third_party. Output: %BL_BUILD% (default G:\bar-ai-archive\native-build).
rem Deploy with: python tools/native_deploy.py
setlocal
set HERE=%~dp0
if defined BL_BUILD (set "OUT=%BL_BUILD%") else (set "OUT=G:\bar-ai-archive\native-build")
call "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" >nul || exit /b 1
if not exist "%OUT%\obj" mkdir "%OUT%\obj"
set CF=/nologo /std:c++17 /O2 /fp:precise /EHsc /W3 /MD /D_CRT_SECURE_NO_WARNINGS /DBUILDING_AI /DBUILDING_SKIRMISH_AI /I"%HERE%third_party" /I"%HERE%src"
set SRC="%HERE%ai\export.cpp" "%HERE%ai\ai.cpp" "%HERE%ai\reader.cpp" "%HERE%ai\writer.cpp" "%HERE%src\brain.cpp" "%HERE%src\net.cpp" "%HERE%src\pointer.cpp" "%HERE%src\line.cpp" "%HERE%src\tokens.cpp" "%HERE%ai\test_orders.cpp" "%HERE%src\arrays.cpp"
cl %CF% /c /Fo"%OUT%\obj\\" %SRC% || exit /b 1
link /nologo /DLL /OUT:"%OUT%\SkirmishAI.dll" "%OUT%\obj\export.obj" "%OUT%\obj\ai.obj" "%OUT%\obj\reader.obj" "%OUT%\obj\writer.obj" "%OUT%\obj\brain.obj" "%OUT%\obj\net.obj" "%OUT%\obj\pointer.obj" "%OUT%\obj\line.obj" "%OUT%\obj\tokens.obj" "%OUT%\obj\test_orders.obj" "%OUT%\obj\arrays.obj" || exit /b 1
copy /y "%HERE%data\AIInfo.lua" "%OUT%\" >nul
copy /y "%HERE%data\AIOptions.lua" "%OUT%\" >nul
rem the network's runtime, kept on G (ONNX Runtime 1.21.0, MIT licence)
copy /y "G:\bar-ai-archive\ort-1.21.0\win-x64\onnxruntime.dll" "%OUT%\" >nul || exit /b 1
echo built %OUT%\SkirmishAI.dll
