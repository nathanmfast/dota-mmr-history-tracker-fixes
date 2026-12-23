@echo off
cd /d "%~dp0"
echo Dashboard: http://127.0.0.1:8789
echo Keep this window open while using the dashboard. Ctrl+C stops it.
powershell.exe -NoProfile -Command "$exe=Join-Path (Get-Location) 'dota-mmr-history-tracker-windows-ws.exe'; $db=Join-Path (Get-Location) 'data\ledger.sqlite'; try { $r=Invoke-WebRequest -UseBasicParsing 'http://127.0.0.1:8789/' -TimeoutSec 2; if($r.Content -match 'Dota MMR History Tracker') { Start-Process 'http://127.0.0.1:8789/'; exit 0 }; throw 'Port 8789 is already in use by another app.' } catch { if(Get-NetTCPConnection -LocalPort 8789 -State Listen -ErrorAction SilentlyContinue){Write-Host 'Port 8789 is already in use.';exit 1} }; $p=Start-Process -FilePath $exe -ArgumentList @('serve','--db',$db,'--addr','127.0.0.1:8789') -PassThru -WindowStyle Hidden; try { for($i=0;$i -lt 30;$i++){ if($p.HasExited){throw 'Dashboard stopped unexpectedly'};try{$r=Invoke-WebRequest -UseBasicParsing 'http://127.0.0.1:8789/' -TimeoutSec 1;if($r.Content -match 'Dota MMR History Tracker'){break}}catch{};Start-Sleep -Milliseconds 250 }; if($r.Content -notmatch 'Dota MMR History Tracker'){throw 'Dashboard did not start'};Start-Process 'http://127.0.0.1:8789/'; Wait-Process -Id $p.Id } finally { if(!$p.HasExited){Stop-Process -Id $p.Id} }"
pause


