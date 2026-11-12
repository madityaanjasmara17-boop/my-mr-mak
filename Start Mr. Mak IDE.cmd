@echo off
setlocal
set "MRMAK_LAUNCH_ROOT=%~dp0"
rem Starts Mr. Mak with Claude Code for new chats: Mr. Mak's own Claude Code chat,
rem which uses your own AdFree Browser (mrmak-adfree tools) for Flow and ElevenLabs.
if not exist "%MRMAK_LAUNCH_ROOT%app-update\mrmak-workspace.exe" (
  echo The update app is missing. Run: npm run build ^&^& node scripts\deploy-update-app.mjs
  pause
  exit /b 1
)
"%MRMAK_LAUNCH_ROOT%app-update\runtime\node.exe" "%MRMAK_LAUNCH_ROOT%scripts\start-mode.mjs" terminal
if errorlevel 2 timeout /t 6 >nul
start "" "%MRMAK_LAUNCH_ROOT%app-update\mrmak-workspace.exe" --repo "%MRMAK_LAUNCH_ROOT%."
exit /b 0
