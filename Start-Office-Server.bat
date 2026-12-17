@echo off
cd /d "%~dp0"
set "NODE_BIN=node"
if exist "%~dp0portable\node.exe" set "NODE_BIN=%~dp0portable\node.exe"

echo Starting Global Infotech CCTV Inventory Server (SQLite Local DB)...
echo Access on this PC: http://localhost:5173
"%NODE_BIN%" --no-warnings "%~dp0frontend\node_modules\vite\bin\vite.js" preview --host 0.0.0.0 --port 5173
pause
