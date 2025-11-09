#!/bin/bash

# AutoML Multi-Agent System - Mac Setup Script
# This script helps you set up everything on Mac

set -e  # Exit on error

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}=========================================="
echo "AutoML Multi-Agent System - Mac Setup"
echo -e "==========================================${NC}"
echo ""

# Check if running on Mac
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo -e "${RED}❌ This script is for Mac only!${NC}"
    exit 1
fi

echo -e "${GREEN}✓${NC} Running on Mac"
echo ""

# Check Python
echo -e "${BLUE}[1/6] Checking Python...${NC}"
if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version)
    echo -e "${GREEN}✓${NC} Python found: $PYTHON_VERSION"
else
    echo -e "${RED}❌ Python 3 not found!${NC}"
    echo "Install with: brew install python3"
    exit 1
fi

# Check Node.js
echo -e "${BLUE}[2/6] Checking Node.js...${NC}"
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    echo -e "${GREEN}✓${NC} Node.js found: $NODE_VERSION"
else
    echo -e "${RED}❌ Node.js not found!${NC}"
    echo "Install with: brew install node"
    exit 1
fi

# Check npm
if command -v npm &> /dev/null; then
    NPM_VERSION=$(npm --version)
    echo -e "${GREEN}✓${NC} npm found: $NPM_VERSION"
else
    echo -e "${RED}❌ npm not found!${NC}"
    exit 1
fi

# Install Python dependencies
echo ""
echo -e "${BLUE}[3/6] Installing Python dependencies...${NC}"

echo "  → MCP Server..."
cd Polaris_MCP/mcp_server
pip3 install -r requirements.txt > /dev/null 2>&1
echo -e "${GREEN}  ✓${NC} MCP Server dependencies installed"
cd ../..

echo "  → Planner Agent..."
cd Planner-Agent/agent/planner
pip3 install -r requirements.txt > /dev/null 2>&1
echo -e "${GREEN}  ✓${NC} Planner Agent dependencies installed"
cd ../../..

echo "  → Dataset Agent..."
cd dataset_agent/agents/dataset
pip3 install -r requirements.txt > /dev/null 2>&1
echo -e "${GREEN}  ✓${NC} Dataset Agent dependencies installed"
cd ../../..

echo "  → Training Agent..."
cd Trainer-Agent/agent
pip3 install -r requirements.txt > /dev/null 2>&1
echo -e "${GREEN}  ✓${NC} Training Agent dependencies installed"
cd ../..

# Install Node dependencies
echo ""
echo -e "${BLUE}[4/6] Installing Node.js dependencies...${NC}"

echo "  → Backend..."
cd Polaris_MCP/backend
npm install > /dev/null 2>&1
echo -e "${GREEN}  ✓${NC} Backend dependencies installed"
cd ../..

echo "  → Frontend..."
cd Polaris_MCP/frontend
npm install > /dev/null 2>&1
echo -e "${GREEN}  ✓${NC} Frontend dependencies installed"
cd ../..

# Make scripts executable
echo ""
echo -e "${BLUE}[5/6] Making scripts executable...${NC}"
chmod +x start-all-agents.sh
chmod +x verify-setup.sh
echo -e "${GREEN}✓${NC} Scripts are now executable"

# Check .env files
echo ""
echo -e "${BLUE}[6/6] Checking configuration files...${NC}"

ENV_FILES=(
    "Polaris_MCP/mcp_server/.env"
    "Planner-Agent/agent/planner/.env"
    "dataset_agent/agents/dataset/.env"
    "Trainer-Agent/agent/.env"
    "Polaris_MCP/backend/.env"
    "Polaris_MCP/frontend/.env"
)

MISSING_ENV=0
for env_file in "${ENV_FILES[@]}"; do
    if [ -f "$env_file" ]; then
        echo -e "${GREEN}  ✓${NC} $env_file exists"
    else
        echo -e "${YELLOW}  ⚠${NC} $env_file missing (copy from .env.example)"
        MISSING_ENV=1
    fi
done

echo ""
echo -e "${BLUE}=========================================="
echo "Setup Complete!"
echo -e "==========================================${NC}"
echo ""

if [ $MISSING_ENV -eq 1 ]; then
    echo -e "${YELLOW}⚠ Warning: Some .env files are missing${NC}"
    echo "Please create them from .env.example files and add your credentials:"
    echo ""
    echo "  1. Supabase URL and keys"
    echo "  2. Gemini API key"
    echo "  3. GCP credentials"
    echo "  4. Kaggle credentials"
    echo "  5. Firebase credentials"
    echo ""
fi

echo -e "${GREEN}Next Steps:${NC}"
echo ""
echo "1. Setup Supabase database:"
echo "   → Go to https://app.supabase.io/"
echo "   → Create project"
echo "   → Run schema.sql in SQL Editor"
echo ""
echo "2. Configure .env files (if not done)"
echo ""
echo "3. Start all services:"
echo -e "   ${BLUE}./start-all-agents.sh${NC}"
echo ""
echo "4. Verify setup:"
echo -e "   ${BLUE}./verify-setup.sh${NC}"
echo ""
echo "5. Open browser:"
echo -e "   ${BLUE}http://localhost:5173${NC}"
echo ""
echo -e "${GREEN}Happy Building! 🚀${NC}"
