#!/bin/bash

# Fix Python 3.13 compatibility issues
# This script reinstalls dependencies with updated versions

echo "🔧 Fixing Python 3.13 compatibility..."
echo ""

# Function to reinstall for a service
reinstall_service() {
    local dir=$1
    local name=$2
    
    echo "📦 Reinstalling $name..."
    
    pushd "$dir" > /dev/null
    
    # Remove old venv
    if [ -d "venv" ]; then
        echo "  Removing old virtual environment..."
        rm -rf venv
    fi
    
    # Create new venv
    echo "  Creating new virtual environment..."
    python3 -m venv venv
    
    # Activate and install
    echo "  Installing dependencies..."
    source venv/bin/activate
    pip install --upgrade pip > /dev/null 2>&1
    pip install -r requirements.txt
    deactivate
    
    echo "  ✅ $name fixed!"
    
    popd > /dev/null
}

# Fix all Python services
reinstall_service "Polaris_MCP/mcp_server" "MCP Server"
reinstall_service "Planner-Agent/agent/planner" "Planner Agent"
reinstall_service "dataset_agent/agents/dataset" "Dataset Agent"
reinstall_service "Trainer-Agent/agent" "Training Agent"

echo ""
echo "✅ All services fixed for Python 3.13!"
echo ""
echo "Now you can run:"
echo "  ./start-all-agents.sh"
