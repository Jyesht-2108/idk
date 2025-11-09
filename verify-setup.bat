@echo off
REM AutoML Multi-Agent System - Setup Verification Script (Windows)
REM This script checks if all services are properly configured and running

echo ==========================================
echo AutoML System - Setup Verification
echo ==========================================
echo.

set PASSED=0
set FAILED=0

echo [1/4] Checking Configuration Files...
echo.

call :check_file "Planner-Agent\agent\planner\.env" "Planner Agent .env"
call :check_file "dataset_agent\agents\dataset\.env" "Dataset Agent .env"
call :check_file "Trainer-Agent\agent\.env" "Training Agent .env"
call :check_file "Polaris_MCP\mcp_server\.env" "MCP Server .env"

echo.
echo [2/4] Checking PORT Configuration...
echo.

call :check_env_port "Planner-Agent\agent\planner\.env" "8001" "Planner Agent"
call :check_env_port "dataset_agent\agents\dataset\.env" "8002" "Dataset Agent"
call :check_env_port "Trainer-Agent\agent\.env" "8003" "Training Agent"

echo.
echo [3/4] Checking if Services are Running...
echo.

call :check_port 8000 "MCP Server"
call :check_port 8001 "Planner Agent"
call :check_port 8002 "Dataset Agent"
call :check_port 8003 "Training Agent"
call :check_port 4000 "Backend"
call :check_port 5173 "Frontend"

echo.
echo [4/4] Checking Health Endpoints...
echo.

call :check_health "http://localhost:8000/health" "MCP Server"
call :check_health "http://localhost:8001/health" "Planner Agent"
call :check_health "http://localhost:8002/health" "Dataset Agent"
call :check_health "http://localhost:8003/health" "Training Agent"

echo.
echo ==========================================
echo Verification Summary
echo ==========================================
echo Passed: %PASSED%
echo Failed: %FAILED%
echo.

if %FAILED% EQU 0 (
    echo [OK] All checks passed! System is ready.
) else (
    echo [WARNING] Some checks failed. Please review the output above.
    echo.
    echo Common issues:
    echo   - Services not started: Run start-all-agents.bat
    echo   - Missing .env files: Copy from .env.example
    echo   - Port conflicts: Check if ports are already in use
    echo.
)

pause
exit /b

:check_file
if exist "%~1" (
    echo [OK] %~2 exists
    set /a PASSED+=1
) else (
    echo [FAIL] %~2 NOT found
    set /a FAILED+=1
)
exit /b

:check_env_port
if exist "%~1" (
    findstr /C:"PORT=%~2" "%~1" >nul
    if %errorlevel% EQU 0 (
        echo [OK] %~3 .env has PORT=%~2
        set /a PASSED+=1
    ) else (
        echo [WARN] %~3 .env missing PORT=%~2
        set /a FAILED+=1
    )
) else (
    echo [FAIL] %~3 .env file not found
    set /a FAILED+=1
)
exit /b

:check_port
netstat -ano | findstr ":%~1" | findstr "LISTENING" >nul
if %errorlevel% EQU 0 (
    echo [OK] Port %~1 ^(%~2^) is in use
    set /a PASSED+=1
) else (
    echo [FAIL] Port %~1 ^(%~2^) is NOT in use
    set /a FAILED+=1
)
exit /b

:check_health
curl -s -o nul -w "%%{http_code}" %~1 > temp_status.txt 2>nul
set /p status=<temp_status.txt
del temp_status.txt 2>nul

if "%status%"=="200" (
    echo [OK] %~2 health check passed ^(HTTP %status%^)
    set /a PASSED+=1
) else (
    echo [FAIL] %~2 health check failed ^(HTTP %status%^)
    set /a FAILED+=1
)
exit /b
