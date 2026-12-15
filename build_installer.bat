@echo off
setlocal
cd /d "%~dp0"

if not exist "redist\vc_redist.x64.exe" (
  echo ERROR: Offline installer dependency is missing: redist\vc_redist.x64.exe
  echo Download the official x64 Visual C++ Redistributable on the build PC:
  echo https://aka.ms/vs/17/release/vc_redist.x64.exe
  echo Save it as redist\vc_redist.x64.exe, then run this script again.
  exit /b 1
)

echo The signed offline VC++ redistributable will be embedded in the installer.

echo Cleaning Flutter build...
call flutter clean
if errorlevel 1 goto :failed

echo Getting Flutter packages...
call flutter pub get
if errorlevel 1 goto :failed

echo Building Windows release...
call flutter build windows --release
if errorlevel 1 goto :failed

set "ISCC=C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" set "ISCC=%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" (
  echo ERROR: Inno Setup compiler not found. Install Inno Setup 6 on the build PC.
  exit /b 1
)

"%ISCC%" installer.iss
if errorlevel 1 goto :failed

echo.
echo Offline installer created: "%CD%\installer_output\SchoolMS_Offline_Setup.exe"
echo Copy this complete setup file to the client PC. Do not copy the older SchoolMS_Setup.exe.
exit /b 0

:failed
echo Build failed. Review the output above.
exit /b 1
