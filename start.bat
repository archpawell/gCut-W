@echo off
setlocal EnableExtensions

cd /d "%~dp0"

if "%PORT%"=="" set "PORT=3456"
set "URL=http://localhost:%PORT%"

title gCut-W - Windows Video Editor (Port %PORT%)

set "PATH=%~dp0local_tools\bin;%~dp0bin;%PATH%"

echo Checking port %PORT%...
powershell -NoProfile -ExecutionPolicy Bypass -Command "$port = %PORT%; $pids = @(); try { $pids = @(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique) } catch {}; if (-not $pids -or $pids.Count -eq 0) { $lines = netstat -ano 2>$null | Select-String -Pattern (':\s*' + $port + '\s+.*LISTENING\s+(\d+)\s*$'); foreach ($l in $lines) { if ($l.Matches.Count -gt 0) { $pids += [int]$l.Matches[0].Groups[1].Value } }; $pids = @($pids | Select-Object -Unique) }; foreach ($p in $pids) { if ($p -and $p -ne $PID -and $p -gt 0) { Write-Host ('Stopping previous gCut-W instance on port ' + $port + ' (PID: ' + $p + ')...'); Stop-Process -Id $p -Force -ErrorAction SilentlyContinue } }; if ($pids.Count -gt 0) { for ($i = 0; $i -lt 20; $i++) { Start-Sleep -Milliseconds 150; $busy = $null; try { $busy = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue } catch {}; if (-not $busy) { break } } }"

set "PY_EXE="
set "PY_ARGS="

call :TryPython "py" "-3"
if defined PY_EXE goto :FoundPython

call :TryPython "python" ""
if defined PY_EXE goto :FoundPython

call :TryPython "python3" ""
if defined PY_EXE goto :FoundPython

for /d %%D in ("%LOCALAPPDATA%\Programs\Python\Python3*") do (
  if not defined PY_EXE if exist "%%~D\python.exe" call :TryPython "%%~D\python.exe" ""
)
if defined PY_EXE goto :FoundPython

for /d %%D in ("C:\Program Files\Python3*") do (
  if not defined PY_EXE if exist "%%~D\python.exe" call :TryPython "%%~D\python.exe" ""
)
if defined PY_EXE goto :FoundPython

for /d %%D in ("C:\Program Files (x86)\Microsoft Visual Studio\Shared\Python3*_64") do (
  if not defined PY_EXE if exist "%%~D\python.exe" call :TryPython "%%~D\python.exe" ""
)
if defined PY_EXE goto :FoundPython

echo.
echo Error: Python 3.9 or newer was not found on this PC.
echo (Note: Windows Store python.exe stubs are skipped automatically.)
echo.
echo Install Python 3.11 x64 using one of these options:
echo   1. Run: winget install Python.Python.3.11
echo   2. Or download the Windows x64 installer from https://www.python.org/downloads/
echo.
pause
exit /b 1

:FoundPython
echo Using Python: %PY_EXE% %PY_ARGS%

if not "%GCUT_NO_OPEN%"=="1" (
  start "" /b powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -Command "$url = '%URL%'; for ($i = 0; $i -lt 40; $i++) { try { $r = Invoke-WebRequest -UseBasicParsing -Uri ($url + '/api/system/status') -TimeoutSec 2 -ErrorAction Stop; if ($r.StatusCode -eq 200) { Start-Process $url; break } } catch {}; Start-Sleep -Milliseconds 250 }"
)

echo Starting gCut-W on %URL%...
if defined PY_ARGS (
  "%PY_EXE%" %PY_ARGS% "%~dp0server.py"
) else (
  "%PY_EXE%" "%~dp0server.py"
)
set "EXIT_CODE=%ERRORLEVEL%"
if not "%EXIT_CODE%"=="0" (
  echo.
  echo gCut-W exited with error code %EXIT_CODE%.
  pause
)
exit /b %EXIT_CODE%

:TryPython
set "_CAND=%~1"
set "_CARGS=%~2"
if defined _CARGS (
  "%_CAND%" %_CARGS% -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 9) else 1)" >nul 2>nul
) else (
  "%_CAND%" -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 9) else 1)" >nul 2>nul
)
if "%ERRORLEVEL%"=="0" (
  set "PY_EXE=%_CAND%"
  set "PY_ARGS=%_CARGS%"
)
exit /b 0
