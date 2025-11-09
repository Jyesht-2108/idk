#!/bin/bash

# AutoML Multi-Agent System - Setup Verification Script
# This script checks if all services are properly configured and running

echo "=========================================="
echo "AutoML System - Setup Verification"
echo "=========================================="
echo ""

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Counters
PASSED=0
FAILED=0

# Function to check if a port is in use
check_port() {
    local port=$1
    local service=$2
    
    if lsof -Pi :$port -sTCP:LISTEN -t >/dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} Port $port ($service) is in use"
        ((PASSED++))
        return 0
    else
        echo -e "${RED}✗${NC} Port $port ($service) is NOT in use"
        ((FAILED++))
        return 1
    fi
}

# Function to check health endpoint
check_health() {
    local url=$1
    local service=$2
    
    response=$(curl -s -o /dev/null -w "%{http_code}" $url 2>/dev/null)
    
    if [ "$response" = "200" ]; then
        echo -e "${GREEN}✓${NC} $service health check passed (HTTP $response)"
        ((PASSED++))
        return 0
    else
        echo -e "${RED}✗${NC} $service health check failed (HTTP $response)"
        ((FAILED++))
        return 1
    fi
}

# Function to check if file exists
check_file() {
    local file=$1
    local description=$2
    
    if [ -f "$file" ]; then
        echo -e "${GREEN}✓${NC} $description exists"
        ((PASSED++))
        return 0
    else
        echo -e "${RED}✗${NC} $description NOT found"
        ((FAILED++))
        return 1
    fi
}

# Function to check if PORT is in .env file
check_env_port() {
    local file=$1
    local expected_port=$2
    local service=$3
    
    if [ -f "$file" ]; then
        if grep -q "PORT=$expected_port" "$file"; then
            echo -e "${GREEN}✓${NC} $service .env has PORT=$expected_port"
            ((PASSED++))
            return 0
        else
            echo -e "${YELLOW}⚠${NC} $service .env missing PORT=$expected_port"
            ((FAILED++))
            return 1
        fi
    else
        echo -e "${RED}✗${NC} $service .env file not found"
        ((FAILED++))
        return 1
    fi
}

echo -e "${BLUE}[1/4] Checking Configuration Files...${NC}"
echo ""

check_file "Planner-Agent/agent/planner/.env" "Planner Agent .env"
check_file "dataset_agent/agents/dataset/.env" "Dataset Agent .env"
check_file "Trainer-Agent/agent/.env" "Training Agent .env"
check_file "Polaris_MCP/mcp_server/.env" "MCP Server .env"

echo ""
echo -e "${BLUE}[2/4] Checking PORT Configuration...${NC}"
echo ""

check_env_port "Planner-Agent/agent/planner/.env" "8001" "Planner Agent"
check_env_port "dataset_agent/agents/dataset/.env" "8002" "Dataset Agent"
check_env_port "Trainer-Agent/agent/.env" "8003" "Training Agent"

echo ""
echo -e "${BLUE}[3/4] Checking if Services are Running...${NC}"
echo ""

check_port 8000 "MCP Server"
check_port 8001 "Planner Agent"
check_port 8002 "Dataset Agent"
check_port 8003 "Training Agent"
check_port 4000 "Backend"
check_port 5173 "Frontend"

echo ""
echo -e "${BLUE}[4/4] Checking Health Endpoints...${NC}"
echo ""

check_health "http://localhost:8000/health" "MCP Server"
check_health "http://localhost:8001/health" "Planner Agent"
check_health "http://localhost:8002/health" "Dataset Agent"
check_health "http://localhost:8003/health" "Training Agent"

echo ""
echo "=========================================="
echo "Verification Summary"
echo "=========================================="
echo -e "${GREEN}Passed: $PASSED${NC}"
echo -e "${RED}Failed: $FAILED${NC}"
echo ""

if [ $FAILED -eq 0 ]; then
    echo -e "${GREEN}✓ All checks passed! System is ready.${NC}"
    exit 0
else
    echo -e "${YELLOW}⚠ Some checks failed. Please review the output above.${NC}"
    echo ""
    echo "Common issues:"
    echo "  - Services not started: Run ./start-all-agents.sh"
    echo "  - Missing .env files: Copy from .env.example"
    echo "  - Port conflicts: Check if ports are already in use"
    echo ""
    exit 1
fi
