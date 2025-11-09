#!/bin/bash

# AutoML Multi-Agent System - Start All Services
# This script starts all agents and services in separate terminal windows

echo "=========================================="
echo "AutoML Multi-Agent System Startup"
echo "=========================================="
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if running on macOS or Linux
if [[ "$OSTYPE" == "darwin"* ]]; then
    TERMINAL_CMD="osascript -e 'tell app \"Terminal\" to do script"
    TERMINAL_END="'"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    TERMINAL_CMD="gnome-terminal -- bash -c"
    TERMINAL_END=""
else
    echo "Unsupported OS. Please start services manually."
    exit 1
fi

echo -e "${BLUE}Starting services...${NC}"
echo ""

# 1. Start MCP Server
echo -e "${GREEN}[1/6] Starting MCP Server on port 8000...${NC}"
$TERMINAL_CMD "cd Polaris_MCP/mcp_server && echo 'Starting MCP Server...' && source venv/bin/activate && python main.py; exec bash" $TERMINAL_END
sleep 2

# 2. Start Planner Agent
echo -e "${GREEN}[2/6] Starting Planner Agent on port 8001...${NC}"
$TERMINAL_CMD "cd Planner-Agent/agent/planner && echo 'Starting Planner Agent...' && source venv/bin/activate && python main.py; exec bash" $TERMINAL_END
sleep 2

# 3. Start Dataset Agent
echo -e "${GREEN}[3/6] Starting Dataset Agent on port 8002...${NC}"
$TERMINAL_CMD "cd dataset_agent/agents/dataset && echo 'Starting Dataset Agent...' && source venv/bin/activate && python main.py; exec bash" $TERMINAL_END
sleep 2

# 4. Start Training Agent
echo -e "${GREEN}[4/6] Starting Training Agent on port 8003...${NC}"
$TERMINAL_CMD "cd Trainer-Agent/agent && echo 'Starting Training Agent...' && source venv/bin/activate && python main.py; exec bash" $TERMINAL_END
sleep 2

# 5. Start Backend
echo -e "${GREEN}[5/6] Starting Backend on port 4000...${NC}"
$TERMINAL_CMD "cd Polaris_MCP/backend && echo 'Starting Backend...' && npm run dev; exec bash" $TERMINAL_END
sleep 2

# 6. Start Frontend
echo -e "${GREEN}[6/6] Starting Frontend on port 5173...${NC}"
$TERMINAL_CMD "cd Polaris_MCP/frontend && echo 'Starting Frontend...' && npm run dev; exec bash" $TERMINAL_END

echo ""
echo -e "${YELLOW}=========================================="
echo "All services are starting!"
echo "==========================================${NC}"
echo ""
echo "Service URLs:"
echo "  Frontend:       http://localhost:5173"
echo "  Backend:        http://localhost:4000"
echo "  MCP Server:     http://localhost:8000"
echo "  Planner Agent:  http://localhost:8001"
echo "  Dataset Agent:  http://localhost:8002"
echo "  Training Agent: http://localhost:8003"
echo ""
echo "Health checks:"
echo "  curl http://localhost:8000/health"
echo "  curl http://localhost:8001/health"
echo "  curl http://localhost:8002/health"
echo "  curl http://localhost:8003/health"
echo ""
echo -e "${YELLOW}Note: Each service is running in a separate terminal window${NC}"
echo ""
