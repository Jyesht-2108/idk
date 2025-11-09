#!/bin/bash

# Complete setup and run script for AutoML Multi-Agent System
# This script fixes all issues and starts all services

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${BLUE}=========================================="
echo "AutoML Multi-Agent System"
echo "Complete Setup and Run"
echo -e "==========================================${NC}"
echo ""

# Step 1: Kill any existing processes
echo -e "${BLUE}[1/5] Stopping any existing services...${NC}"
./kill-all-services.sh 2>/dev/null || true
sleep 2
echo ""

# Step 2: Setup Python services
echo -e "${BLUE}[2/5] Setting up Python services...${NC}"

setup_python_service() {
    local dir=$1
    local name=$2
    
    echo -e "  ${YELLOW}→${NC} $name"
    
    pushd "$dir" > /dev/null
    
    # Remove old venv
    rm -rf venv
    
    # Create new venv
    python3 -m venv venv
    
    # Activate and install
    source venv/bin/activate
    pip install --upgrade pip > /dev/null 2>&1
    pip install -r requirements.txt
    
    # Special handling for Training Agent
    if [ -f "setup.py" ]; then
        echo "    Installing package..."
        pip install -e . > /dev/null 2>&1
    fi
    
    deactivate
    
    echo -e "    ${GREEN}✓${NC} Done"
    
    popd > /dev/null
}

setup_python_service "Polaris_MCP/mcp_server" "MCP Server"
setup_python_service "Planner-Agent/agent/planner" "Planner Agent"
setup_python_service "dataset_agent/agents/dataset" "Dataset Agent"
setup_python_service "Trainer-Agent/agent" "Training Agent"

echo ""

# Step 3: Setup Node services
echo -e "${BLUE}[3/5] Setting up Node.js services...${NC}"

echo -e "  ${YELLOW}→${NC} Backend"
pushd Polaris_MCP/backend > /dev/null
npm install > /dev/null 2>&1
echo -e "    ${GREEN}✓${NC} Done"
popd > /dev/null

echo -e "  ${YELLOW}→${NC} Frontend"
pushd Polaris_MCP/frontend > /dev/null
npm install > /dev/null 2>&1
echo -e "    ${GREEN}✓${NC} Done"
popd > /dev/null

echo ""

# Step 4: Verify configuration
echo -e "${BLUE}[4/5] Verifying configuration...${NC}"

check_env() {
    if [ -f "$1" ]; then
        echo -e "  ${GREEN}✓${NC} $1"
        return 0
    else
        echo -e "  ${RED}✗${NC} $1 missing"
        return 1
    fi
}

check_env "Polaris_MCP/mcp_server/.env"
check_env "Planner-Agent/agent/planner/.env"
check_env "dataset_agent/agents/dataset/.env"
check_env "Trainer-Agent/agent/.env"
check_env "Polaris_MCP/backend/.env"
check_env "Polaris_MCP/frontend/.env"

echo ""

# Step 5: Start all services
echo -e "${BLUE}[5/5] Starting all services...${NC}"
echo ""

# Check if running on macOS
if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "Opening 6 terminal windows..."
    echo ""
    
    # Start MCP Server
    osascript -e 'tell app "Terminal" to do script "cd '"$(pwd)"'/Polaris_MCP/mcp_server && source venv/bin/activate && echo \"🚀 Starting MCP Server (Port 8000)...\" && python main.py"'
    sleep 2
    
    # Start Planner Agent
    osascript -e 'tell app "Terminal" to do script "cd '"$(pwd)"'/Planner-Agent/agent/planner && source venv/bin/activate && echo \"🧠 Starting Planner Agent (Port 8001)...\" && python main.py"'
    sleep 2
    
    # Start Dataset Agent
    osascript -e 'tell app "Terminal" to do script "cd '"$(pwd)"'/dataset_agent/agents/dataset && source venv/bin/activate && echo \"📦 Starting Dataset Agent (Port 8002)...\" && python main.py"'
    sleep 2
    
    # Start Training Agent
    osascript -e 'tell app "Terminal" to do script "cd '"$(pwd)"'/Trainer-Agent/agent && source venv/bin/activate && echo \"⚙️ Starting Training Agent (Port 8003)...\" && python main.py"'
    sleep 2
    
    # Start Backend
    osascript -e 'tell app "Terminal" to do script "cd '"$(pwd)"'/Polaris_MCP/backend && echo \"🔧 Starting Backend (Port 4000)...\" && npm run dev"'
    sleep 2
    
    # Start Frontend
    osascript -e 'tell app "Terminal" to do script "cd '"$(pwd)"'/Polaris_MCP/frontend && echo \"🎨 Starting Frontend (Port 5173)...\" && npm run dev"'
    
    echo -e "${GREEN}✅ All services are starting in separate terminal windows!${NC}"
else
    echo -e "${RED}Not running on macOS. Please start services manually.${NC}"
    exit 1
fi

echo ""
echo -e "${YELLOW}=========================================="
echo "Services Starting!"
echo -e "==========================================${NC}"
echo ""
echo "Service URLs:"
echo "  Frontend:       http://localhost:5173"
echo "  Backend:        http://localhost:4000"
echo "  MCP Server:     http://localhost:8000"
echo "  Planner Agent:  http://localhost:8001"
echo "  Dataset Agent:  http://localhost:8002"
echo "  Training Agent: http://localhost:8003"
echo ""
echo "Wait ~10 seconds for all services to start, then:"
echo ""
echo "1. Open browser: http://localhost:5173"
echo "2. Sign in with Firebase"
echo "3. Go to ML Projects tab"
echo "4. Create your first project!"
echo ""
echo -e "${GREEN}Happy Building! 🚀${NC}"
