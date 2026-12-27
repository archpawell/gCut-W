@echo off
setlocal EnableExtensions

cd /d "%~dp0"

if "%PORT%"=="" set "PORT=3456"
set "URL=http://localhost:%PORT%"
set "LOG_FILE=%~dp0gCut-w.log"
set "GCUT_LOG_FILE=%LOG_FILE%"

title gCut-W - Windows Video Editor (Port %PORT%)

set "PATH=%~dp0local_tools\bin;%~dp0bin;%PATH%"

> "%LOG_FILE%" echo === gCut-W Launcher Start (%DATE% %TIME%) ===
call :Log "Source dir: %~dp0"
call :Log "Log file: %LOG_FILE%"
call :Log "PORT=%PORT%"
call :Log "USERPROFILE=%USERPROFILE%"
call :Log "PROCESSOR_ARCHITECTURE=%PROCESSOR_ARCHITECTURE%"

if not exist "%~dp0server.py" (
  call :Log "ERROR: server.py not found in %~dp0"
  echo.
  echo See log: %LOG_FILE%
  pause
  exit /b 1
)

call :Log "Checking port %PORT% for existing listeners..."
powershell -NoProfile -ExecutionPolicy Bypass -Command "$port = %PORT%; $log = $env:LOG_FILE; $pids = @(); try { $pids = @(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique) } catch {}; if (-not $pids -or $pids.Count -eq 0) { $lines = netstat -ano 2>$null | Select-String -Pattern (':\s*' + $port + '\s+.*LISTENING\s+(\d+)\s*$'); foreach ($l in $lines) { if ($l.Matches.Count -gt 0) { $pids += [int]$l.Matches[0].Groups[1].Value } }; $pids = @($pids | Select-Object -Unique) }; foreach ($p in $pids) { if ($p -and $p -ne $PID -and $p -gt 0) { $msg = '[LAUNCHER] Stopping previous gCut-W instance on port ' + $port + ' (PID: ' + $p + ')...'; Write-Host $msg; Add-Content -LiteralPath $log -Value $msg -Encoding UTF8; Stop-Process -Id $p -Force -ErrorAction SilentlyContinue } }; if ($pids.Count -gt 0) { for ($i = 0; $i -lt 20; $i++) { Start-Sleep -Milliseconds 150; $busy = $null; try { $busy = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue } catch {}; if (-not $busy) { break } }; $still = @(); try { $still = @(Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique) } catch {}; if (-not $still -or $still.Count -eq 0) { $rlines = netstat -ano 2>$null | Select-String -Pattern (':\s*' + $port + '\s+.*LISTENING\s+(\d+)\s*$'); foreach ($rl in $rlines) { if ($rl.Matches.Count -gt 0) { $still += [int]$rl.Matches[0].Groups[1].Value } }; $still = @($still | Select-Object -Unique) }; if ($still -and $still.Count -gt 0) { $smsg = '[LAUNCHER] ERROR: Port ' + $port + ' is still held by PID(s): ' + ($still -join ', ') + '. End python.exe in Task Manager and rerun start.bat.'; Write-Host $smsg; Add-Content -LiteralPath $log -Value $smsg -Encoding UTF8; exit 2 } }"

if "%ERRORLEVEL%"=="2" (
  call :Log "ERROR: Could not free port %PORT%. Close all gCut-W windows or end python.exe in Task Manager, then run start.bat again."
  echo.
  echo See log: %LOG_FILE%
  pause
  exit /b 1
)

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

call :Log "ERROR: Python 3.9 or newer was not found on this PC."
call :Log "(Note: Windows Store python.exe stubs are skipped automatically.)"
call :Log "Install Python 3.11 x64: winget install Python.Python.3.11"
call :Log "Or download from: https://www.python.org/downloads/"
echo.
echo See log: %LOG_FILE%
pause
exit /b 1

:FoundPython
if defined PY_ARGS (
  call :Log "Selected Python: %PY_EXE% %PY_ARGS%"
  "%PY_EXE%" %PY_ARGS% -c "import sys; print('[LAUNCHER] Python resolved:', sys.executable, sys.version.splitlines()[0])" >> "%LOG_FILE%" 2>&1
) else (
  call :Log "Selected Python: %PY_EXE%"
  "%PY_EXE%" -c "import sys; print('[LAUNCHER] Python resolved:', sys.executable, sys.version.splitlines()[0])" >> "%LOG_FILE%" 2>&1
)

if not "%GCUT_NO_OPEN%"=="1" (
  set "GCUT_OPEN_BROWSER=1"
  call :Log "Browser auto-open enabled for %URL%"
) else (
  set "GCUT_OPEN_BROWSER=0"
  call :Log "Browser auto-open disabled (GCUT_NO_OPEN=1)"
)

call :Log "Starting gCut-W on %URL%..."
if defined PY_ARGS (
  "%PY_EXE%" %PY_ARGS% -u "%~dp0server.py"
) else (
  "%PY_EXE%" -u "%~dp0server.py"
)
set "EXIT_CODE=%ERRORLEVEL%"
call :Log "server.py exited with code %EXIT_CODE%"
if not "%EXIT_CODE%"=="0" (
  echo.
  echo gCut-W exited with error code %EXIT_CODE%.
  echo See log: %LOG_FILE%
  pause
)
exit /b %EXIT_CODE%

:Log
echo %~1
>> "%LOG_FILE%" echo [LAUNCHER] %~1
exit /b 0

:TryPython
set "_CAND=%~1"
set "_CARGS=%~2"
if defined _CARGS (
  >> "%LOG_FILE%" echo [LAUNCHER] Checking Python candidate: %_CAND% %_CARGS%
  "%_CAND%" %_CARGS% -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 9) else 1)" >nul 2>nul
) else (
  >> "%LOG_FILE%" echo [LAUNCHER] Checking Python candidate: %_CAND%
  "%_CAND%" -c "import sys; raise SystemExit(0 if sys.version_info >= (3, 9) else 1)" >nul 2>nul
)
if "%ERRORLEVEL%"=="0" (
  set "PY_EXE=%_CAND%"
  set "PY_ARGS=%_CARGS%"
)
exit /b 0
