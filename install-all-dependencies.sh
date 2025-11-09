#!/bin/bash

# Install all dependencies for all agents
# This script creates virtual environments and installs dependencies

set -e

echo "🔧 Installing dependencies for all agents..."
echo ""

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to setup Python service
setup_python_service() {
    local dir=$1
    local name=$2
    
    echo -e "${BLUE}Setting up $name...${NC}"
    
    # Navigate to directory
    pushd "$dir" > /dev/null
    
    # Create venv if it doesn't exist
    if [ ! -d "venv" ]; then
        echo "  Creating virtual environment..."
        python3 -m venv venv
    fi
    
    # Activate venv and install
    echo "  Installing dependencies..."
    source venv/bin/activate
    pip install --upgrade pip > /dev/null 2>&1
    pip install -r requirements.txt
    deactivate
    
    echo -e "${GREEN}  ✓ $name ready${NC}"
    
    popd > /dev/null
}

# Setup MCP Server
setup_python_service "Polaris_MCP/mcp_server" "MCP Server"

# Setup Planner Agent
setup_python_service "Planner-Agent/agent/planner" "Planner Agent"

# Setup Dataset Agent
setup_python_service "dataset_agent/agents/dataset" "Dataset Agent"

# Setup Training Agent (needs special handling - install as package)
echo -e "${BLUE}Setting up Training Agent...${NC}"
pushd "Trainer-Agent/agent" > /dev/null
if [ ! -d "venv" ]; then
    echo "  Creating virtual environment..."
    python3 -m venv venv
fi
echo "  Installing dependencies..."
source venv/bin/activate
pip install --upgrade pip > /dev/null 2>&1
pip install -r requirements.txt
echo "  Installing agent package..."
pip install -e . > /dev/null 2>&1
deactivate
echo -e "${GREEN}  ✓ Training Agent ready${NC}"
popd > /dev/null

# Setup Node services
echo ""
echo -e "${BLUE}Setting up Node.js services...${NC}"

# Backend
echo "  Installing Backend dependencies..."
pushd Polaris_MCP/backend > /dev/null
npm install > /dev/null 2>&1
echo -e "${GREEN}  ✓ Backend ready${NC}"
popd > /dev/null

# Frontend
echo "  Installing Frontend dependencies..."
pushd Polaris_MCP/frontend > /dev/null
npm install > /dev/null 2>&1
echo -e "${GREEN}  ✓ Frontend ready${NC}"
popd > /dev/null

echo ""
echo -e "${GREEN}=========================================="
echo "✅ All dependencies installed!"
echo "==========================================${NC}"
echo ""
echo "Next steps:"
echo "  1. Configure .env files (if not done)"
echo "  2. Run: ./start-all-agents.sh"
echo ""
