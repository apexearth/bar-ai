@echo off
rem Starts the match viewer (list, live view, New match, Stop) and opens it in the browser.
rem Close this window to stop the viewer. A match that is playing keeps running without it.
cd /d "%~dp0"
if not defined BAR_ROOT set "BAR_ROOT=C:\Program Files\Beyond-All-Reason"
set "BARAI_LANE=shared"
title BAR match viewer - http://127.0.0.1:8765/
py -u tools\gameview.py --port 8765
echo.
echo The viewer stopped. If it says the address is already in use, it is already running:
echo open http://127.0.0.1:8765/ in the browser.
pause
