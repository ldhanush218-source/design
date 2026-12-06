@echo off
rem ------------------------------------------------------------
rem  My Laboratory, My Home - double-click to start (Windows).
rem  Opens home.html in your browser AND starts the hand-gesture
rem  camera (gesture_control.py) at the same time.
rem  Stop: press Q (or Esc) in the camera window, or close this window.
rem ------------------------------------------------------------
setlocal
cd /d "%~dp0"
chcp 65001 >nul
set PYTHONUTF8=1
set PYTHONIOENCODING=utf-8
title My Laboratory, My Home
echo.
echo   My Laboratory, My Home
echo.

rem 1) Find a Python that already has the gesture libraries
set "PY="
call :hasLibs py -3.12
if not defined PY call :hasLibs py -3.11
if not defined PY call :hasLibs py -3.10
if not defined PY call :hasLibs py -3
if not defined PY call :hasLibs python
if not defined PY call :hasLibs python3
if defined PY goto :start

rem 2) Not found: find any Python 3.9-3.12 to install them into
set "BASE="
call :goodPython py -3.12
if not defined BASE call :goodPython py -3.11
if not defined BASE call :goodPython py -3.10
if not defined BASE call :goodPython py -3.9
if not defined BASE call :goodPython python
if not defined BASE call :goodPython python3
if not defined BASE goto :noPython

echo The hand-gesture libraries are not installed yet.
echo They need internet once and take a few minutes.
choice /c YN /m "Install them now"
if errorlevel 2 goto :noGesture
%BASE% -m pip install --upgrade pip
%BASE% -m pip install -r requirements.txt
call :hasLibs %BASE%
if defined PY goto :start
echo.
echo   The install did not finish. Scroll up to see the error.
goto :noGesture

:start
start "" "home.html"
echo   Opened home.html in your browser.
echo   Starting the gesture camera... (the first start can take 20-30 seconds)
echo     RIGHT hand: open = explode, fist = assemble
echo     LEFT hand : fist + twist = rotate, thumb-index spread = speed
echo     Press Q in the camera window to stop.
echo.
%PY% gesture_control.py %*
echo.
echo   Gesture camera stopped. You can close this window.
pause
exit /b 0

:noPython
echo   Python 3.12 is needed for the hand-gesture camera.
echo   1. Download Python 3.12 from https://www.python.org/downloads/windows/
echo   2. In the installer, tick "Add python.exe to PATH", then Install.
echo   3. Double-click Start My Lab.bat again.
echo.
echo   (Python 3.13 or newer will not work yet: MediaPipe needs 3.9 - 3.12.)
echo.

:noGesture
start "" "home.html"
echo   Opened home.html. Gesture control is not running - the pages still work with the mouse.
pause
exit /b 1

rem ---- helpers ----
:hasLibs
%* -c "import importlib.util as u,sys;sys.exit(any(u.find_spec(m) is None for m in ('cv2','mediapipe','websockets','PIL','numpy')))" >nul 2>&1
if not errorlevel 1 set "PY=%*"
exit /b 0

:goodPython
%* -c "import sys;sys.exit(not((3,9)<=sys.version_info[:2]<=(3,12)))" >nul 2>&1
if not errorlevel 1 set "BASE=%*"
exit /b 0
