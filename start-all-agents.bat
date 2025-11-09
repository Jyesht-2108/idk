@echo off
REM AutoML Multi-Agent System - Start All Services (Windows)
REM This script starts all agents and services in separate command windows

echo ==========================================
echo AutoML Multi-Agent System Startup
echo ==========================================
echo.

echo Starting services...
echo.

REM 1. Start MCP Server
echo [1/6] Starting MCP Server on port 8000...
start "MCP Server" cmd /k "cd Polaris_MCP\mcp_server && python main.py"
timeout /t 2 /nobreak >nul

REM 2. Start Planner Agent
echo [2/6] Starting Planner Agent on port 8001...
start "Planner Agent" cmd /k "cd Planner-Agent\agent\planner && python main.py"
timeout /t 2 /nobreak >nul

REM 3. Start Dataset Agent
echo [3/6] Starting Dataset Agent on port 8002...
start "Dataset Agent" cmd /k "cd dataset_agent\agents\dataset && python main.py"
timeout /t 2 /nobreak >nul

REM 4. Start Training Agent
echo [4/6] Starting Training Agent on port 8003...
start "Training Agent" cmd /k "cd Trainer-Agent\agent && python main.py"
timeout /t 2 /nobreak >nul

REM 5. Start Backend
echo [5/6] Starting Backend on port 4000...
start "Backend" cmd /k "cd Polaris_MCP\backend && npm run dev"
timeout /t 2 /nobreak >nul

REM 6. Start Frontend
echo [6/6] Starting Frontend on port 5173...
start "Frontend" cmd /k "cd Polaris_MCP\frontend && npm run dev"

echo.
echo ==========================================
echo All services are starting!
echo ==========================================
echo.
echo Service URLs:
echo   Frontend:       http://localhost:5173
echo   Backend:        http://localhost:4000
echo   MCP Server:     http://localhost:8000
echo   Planner Agent:  http://localhost:8001
echo   Dataset Agent:  http://localhost:8002
echo   Training Agent: http://localhost:8003
echo.
echo Health checks:
echo   curl http://localhost:8000/health
echo   curl http://localhost:8001/health
echo   curl http://localhost:8002/health
echo   curl http://localhost:8003/health
echo.
echo Note: Each service is running in a separate command window
echo.
pause
