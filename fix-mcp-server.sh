#!/bin/bash

# Quick fix script for MCP server issues

echo "🔧 Fixing MCP Server..."
echo ""

# Navigate to MCP server directory
cd Polaris_MCP/mcp_server

# Check if venv exists
if [ ! -d "venv" ]; then
    echo "Creating virtual environment..."
    python3 -m venv venv
fi

# Activate venv
source venv/bin/activate

# Install/upgrade dependencies
echo "Installing dependencies..."
pip install --upgrade pip > /dev/null 2>&1
pip install -r requirements.txt

echo ""
echo "✅ MCP Server fixed!"
echo ""
echo "Now run:"
echo "  cd Polaris_MCP/mcp_server"
echo "  source venv/bin/activate"
echo "  python main.py"
