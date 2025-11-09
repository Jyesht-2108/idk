#!/bin/bash

# Fix Training Agent module import issue

echo "🔧 Fixing Training Agent..."
echo ""

cd Trainer-Agent/agent

# Activate venv
source venv/bin/activate

# Install the agent package in editable mode
echo "Installing agent package..."
pip install -e .

echo ""
echo "✅ Training Agent fixed!"
echo ""
echo "Now run:"
echo "  cd Trainer-Agent/agent"
echo "  source venv/bin/activate"
echo "  python main.py"
