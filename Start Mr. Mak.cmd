@echo off
setlocal
set "MRMAK_LAUNCH_ROOT=%~dp0"
rem This update fork runs its own service and UI from app-update (scripts\deploy-update-app.mjs),
rem never the original installation, so the update is always what opens.
if exist "%MRMAK_LAUNCH_ROOT%app-update\mrmak-workspace.exe" (
  start "" "%MRMAK_LAUNCH_ROOT%app-update\mrmak-workspace.exe" --repo "%MRMAK_LAUNCH_ROOT%."
  exit /b 0
)
echo The update app is missing. Run: npm run build ^&^& node scripts\deploy-update-app.mjs
pause
exit /b 1
