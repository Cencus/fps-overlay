@echo off
REM FPS Overlay MSVC Build Script
REM Builds the project using Visual Studio Build Tools

setlocal

REM Find vcvars64.bat
set "VCVARS="
if exist "C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools\VC\Auxiliary\Build\vcvars64.bat" (
    set "VCVARS=C:\Program Files (x86)\Microsoft Visual Studio\18\BuildTools\VC\Auxiliary\Build\vcvars64.bat"
) else if exist "C:\Program Files\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat" (
    set "VCVARS=C:\Program Files\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvars64.bat"
) else if exist "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" (
    set "VCVARS=C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat"
) else if exist "C:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvars64.bat" (
    set "VCVARS=C:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvars64.bat"
)

if "%VCVARS%"=="" (
    echo ERROR: Could not find Visual Studio vcvars64.bat
    echo Please install Visual Studio Build Tools with C++ workload
    exit /b 1
)

echo Setting up Visual Studio environment...
call "%VCVARS%"

echo.
echo Building FPS Overlay (Release x64)...
echo.

REM If a previous overlay.exe is still running, the link step fails with LNK1104.
REM The overlay always runs elevated (UAC manifest), so a plain taskkill from a
REM non-admin shell is denied — stop it through an elevated taskkill (UAC prompt).
tasklist /FI "IMAGENAME eq overlay.exe" 2>nul | findstr /I "overlay.exe" >nul
if %ERRORLEVEL% NEQ 0 goto skipkill
echo A running overlay.exe was detected — stopping it before linking (UAC prompt)...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath 'taskkill' -ArgumentList '/F','/IM','overlay.exe' -Verb RunAs -Wait" >nul 2>&1
set /a KILLWAIT=0
:waitkill
tasklist /FI "IMAGENAME eq overlay.exe" 2>nul | findstr /I "overlay.exe" >nul
if %ERRORLEVEL% NEQ 0 goto killed
set /a KILLWAIT+=1
if %KILLWAIT% GEQ 10 (
    echo ERROR: overlay.exe could not be stopped - close it manually and rebuild.
    exit /b 1
)
REM ping-sleep: timeout /t 1 refuses to run when stdin is redirected (CI / background shells)
ping -n 2 127.0.0.1 >nul 2>&1
goto waitkill
:killed
REM Give the OS a moment to release the file handle
ping -n 2 127.0.0.1 >nul 2>&1
:skipkill

if not exist "build\overlay" mkdir "build\overlay"

REM Build using MSBuild
msbuild FPSOverlay.vcxproj /p:Configuration=Release /p:Platform=x64 /m /verbosity:minimal

if %ERRORLEVEL% NEQ 0 (
    echo.
    echo BUILD FAILED!
    exit /b 1
)

echo.
echo Build successful!
echo.

REM Copy required DLLs to build\overlay
echo Copying required DLLs...
if exist "libs\lhwm\lhwm-wrapper.dll" (
    copy /Y "libs\lhwm\lhwm-wrapper.dll" "build\overlay\" >nul
    echo   - lhwm-wrapper.dll copied
)
if exist "libs\lhwm\LibreHardwareMonitorLib.dll" (
    copy /Y "libs\lhwm\LibreHardwareMonitorLib.dll" "build\overlay\" >nul
    echo   - LibreHardwareMonitorLib.dll copied
)

REM Copy localization packs
if exist "locales" (
    if not exist "build\overlay\locales" mkdir "build\overlay\locales"
    copy /Y "locales\*.json" "build\overlay\locales\" >nul
    echo   - locales\*.json copied
)

REM Clean up intermediate files (obj folder)
echo Cleaning up intermediate files...
if exist "build\obj" (
    rmdir /S /Q "build\obj" >nul 2>&1
    echo   - obj folder removed
)

echo.
echo ========================================
echo   Build complete!
echo   Output: build\overlay\overlay.exe
echo ========================================
echo.
echo Required files in build\overlay:
echo   - overlay.exe
echo   - lhwm-wrapper.dll (for LHWM support)
echo   - LibreHardwareMonitorLib.dll (for LHWM support)
echo.
echo Run as Administrator for full functionality.

endlocal
