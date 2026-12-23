@echo off
setlocal EnableExtensions
cd /d "%~dp0"
if not exist "dota-mmr-history-tracker-windows-ws.exe" (
  echo Run Build Tracker.cmd first.
  pause
  exit /b 1
)
echo Close Dota 2 before syncing. Approve only your own Steam Mobile QR request.
echo Avoid repeated full backfills if Steam returns an empty response.
powershell.exe -NoProfile -Command "$u=Read-Host 'Steam account login name'; if([string]::IsNullOrWhiteSpace($u)){exit 1}; & '.\dota-mmr-history-tracker-windows-ws.exe' sync --username ($u.Trim()) --qr --auto --matches 500 --timeout 20m --page-delay 2s --db '.\data\ledger.sqlite'; exit $LASTEXITCODE"
echo.
pause
