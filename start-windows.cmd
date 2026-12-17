@echo off
rem Kepyur's web version on this computer: builds it in Docker and serves it on http://localhost:8080.
rem Double-click this file, or run it from a terminal: start-windows.cmd [port]
rem Needs Docker Desktop (running) and Git. The first build takes a few minutes; later ones reuse its caches.
setlocal
cd /d "%~dp0"
set "PORT=%~1"
if "%PORT%"=="" set "PORT=8080"

where docker >nul 2>nul
if errorlevel 1 (
  echo Docker was not found. Install Docker Desktop from https://www.docker.com/products/docker-desktop/
  echo then start it and run this file again.
  goto :fail
)
docker info >nul 2>nul
if errorlevel 1 (
  echo Docker is installed but not running. Start Docker Desktop, wait until it says it is running, and try again.
  goto :fail
)

rem the receiver's sources (libusb, wifi-sdr and devourer) are git submodules
if not exist "third_party\wifi-sdr\external\devourer\CMakeLists.txt" (
  where git >nul 2>nul
  if errorlevel 1 (
    echo The submodules are missing and Git was not found. Install Git from https://git-scm.com/download/win
    echo or clone with: git clone --recursive https://github.com/kirek007/kepyur
    goto :fail
  )
  echo Fetching the submodules...
  git submodule update --init third_party/libusb third_party/wifi-sdr || goto :fail
  git -C third_party/wifi-sdr submodule update --init external/devourer || goto :fail
)

set "BUILD=local"
for /f %%i in ('git rev-parse --short HEAD 2^>nul') do set "BUILD=%%i"

echo Building Kepyur (%BUILD%). The first time this takes a few minutes...
docker build -f web/Dockerfile --build-arg KEPYUR_BUILD=%BUILD% -t kepyur-web . || goto :fail

docker rm -f kepyur-web >nul 2>nul
docker run -d --rm --name kepyur-web -p 127.0.0.1:%PORT%:8080 kepyur-web >nul || goto :fail

echo.
echo Kepyur is running at http://localhost:%PORT%/
echo Open it in Chrome or Edge (Firefox has no WebUSB). First time on Windows: give the adapter the
echo WinUSB driver with Zadig, as the page explains under "First time on Windows?".
echo.
start "" "http://localhost:%PORT%/"
echo Press any key to stop Kepyur.
pause >nul
docker stop kepyur-web >nul
exit /b 0

:fail
echo.
echo Kepyur did not start.
pause
exit /b 1
