@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0"
set "TRACKER_ROOT=%~dp0"
set "TARGET=%TRACKER_ROOT%dota-mmr-history-tracker-windows-ws.exe"
if exist "%TARGET%" (
  echo Tracker is already built. Run Sync MMR.cmd or View MMR.cmd.
  exit /b 0
)
if /i not "%PROCESSOR_ARCHITECTURE%"=="AMD64" (
  if /i not "%PROCESSOR_ARCHITEW6432%"=="AMD64" (
    echo This setup is for ordinary 64-bit Intel/AMD Windows PCs.
    exit /b 1
  )
)
set "BUILD_ROOT=%TEMP%\DotaMMRTrackerBuild-%RANDOM%-%RANDOM%"
if exist "%BUILD_ROOT%" exit /b 1
mkdir "%BUILD_ROOT%" || exit /b 1
set "SRC=%BUILD_ROOT%\dota-mmr-history-tracker-41a167aafcfa918751739852090746214b282536"
echo [1/5] Downloading the official source and Go compiler...
curl.exe --fail --location --silent --show-error --retry 2 -o "%BUILD_ROOT%\source.zip" "https://codeload.github.com/platzebo/dota-mmr-history-tracker/zip/41a167aafcfa918751739852090746214b282536" || goto fail
curl.exe --fail --location --silent --show-error --retry 2 -o "%BUILD_ROOT%\go.zip" "https://go.dev/dl/go1.27.5.windows-amd64.zip" || goto fail
echo [2/5] Verifying SHA-256 and extracting...
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; $b=$env:BUILD_ROOT; function Get-TrackerSha256([string]$p){$f=[IO.File]::OpenRead($p); try{$a=[Security.Cryptography.SHA256]::Create(); try{return [BitConverter]::ToString($a.ComputeHash($f)).Replace('-','')}finally{$a.Dispose()}}finally{$f.Dispose()}}; if((Get-TrackerSha256 (Join-Path $b 'source.zip')) -ne 'F8EF29F48BB6CDE20FB97440A23BD5A452CC5D6BAF645DAFC952141ED87CBDD1'){throw 'Source checksum mismatch'}; if((Get-TrackerSha256 (Join-Path $b 'go.zip')) -ne 'D32FAC0B088B92C35DF5C230FD5E8A71F3B68C5196C5C53DD349CBCB989E1847'){throw 'Go checksum mismatch'}" || goto fail
tar.exe -xf "%BUILD_ROOT%\source.zip" -C "%BUILD_ROOT%" || goto fail
tar.exe -xf "%BUILD_ROOT%\go.zip" -C "%BUILD_ROOT%" || goto fail
echo [3/5] Applying the pinned Steam WebSocket dependencies and hero label fix...
powershell.exe -NoProfile -Command "$ErrorActionPreference='Stop'; foreach($name in @('heroes.go','heroes_test.go')){$p=Join-Path $env:SRC ('internal\ledger\'+$name); $s=[IO.File]::ReadAllText($p); $anchor=[string][char]9+'145: '+[char]34+'Kez'+[char]34+','; if(-not $s.Contains($anchor)){throw 'Unexpected hero list'}; $new=$anchor+[char]10+[char]9+'150: '+[char]34+'Bex '+[char]38+' Bogg'+[char]34+','; [IO.File]::WriteAllText($p,$s.Replace($anchor,$new),[Text.UTF8Encoding]::new($false))}" || goto fail
set "GOROOT=%BUILD_ROOT%\go"
set "GOPATH=%BUILD_ROOT%\gopath"
set "GOMODCACHE=%BUILD_ROOT%\gopath\pkg\mod"
set "GOCACHE=%BUILD_ROOT%\gocache"
set "GOENV=off"
set "GOWORK=off"
set "GOTOOLCHAIN=local"
set "GOFLAGS="
set "GOPROXY=https://proxy.golang.org,direct"
set "GOSUMDB=sum.golang.org"
set "GOPRIVATE="
set "GONOSUMDB="
set "GONOPROXY="
set "CGO_ENABLED=0"
set "GOOS=windows"
set "GOARCH=amd64"
pushd "%SRC%" || goto fail
echo [4/5] Downloading checksum-pinned dependencies and running tests...
"%GOROOT%\bin\go.exe" version || goto fail
"%GOROOT%\bin\gofmt.exe" -w internal\ledger\heroes.go internal\ledger\heroes_test.go || goto fail
"%GOROOT%\bin\go.exe" get github.com/paralin/go-steam@9a7f19d8abe870053addc3f565238efe67737053 github.com/paralin/go-dota2@6d32dc38d0751b315d6abfd38542729573e73315 || goto fail
"%GOROOT%\bin\go.exe" mod tidy || goto fail
"%GOROOT%\bin\go.exe" mod download || goto fail
"%GOROOT%\bin\go.exe" mod verify || goto fail
"%GOROOT%\bin\go.exe" test -mod=readonly ./... || goto fail
echo [5/5] Building the fixed Windows tracker...
"%GOROOT%\bin\go.exe" build -mod=readonly -trimpath -ldflags="-s -w" -o "%BUILD_ROOT%\tracker.exe" ./cmd/dota-mmr-history-tracker || goto fail
"%BUILD_ROOT%\tracker.exe" export --db "%BUILD_ROOT%\smoke.sqlite" --out "%BUILD_ROOT%\smoke.csv" || goto fail
copy /Y "%BUILD_ROOT%\tracker.exe" "%TARGET%" >nul || goto fail
popd
echo.
echo Setup complete. Open Sync MMR.cmd, then View MMR.cmd.
echo Build files are in "%BUILD_ROOT%" and may be deleted when finished.
if /i not "%~1"=="--no-pause" pause
exit /b 0
:fail
echo.
echo Build failed. Read the error above. No Steam request was made.
echo Build files are in "%BUILD_ROOT%".
if /i not "%~1"=="--no-pause" pause
exit /b 1
