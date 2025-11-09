#!/bin/bash

# Kill all AutoML services
# This script stops all running services on their respective ports

echo "🛑 Stopping all AutoML services..."
echo ""

PORTS=(8000 8001 8002 8003 4000 5173)
PORT_NAMES=("MCP Server" "Planner Agent" "Dataset Agent" "Training Agent" "Backend" "Frontend")

for i in "${!PORTS[@]}"; do
    PORT=${PORTS[$i]}
    NAME=${PORT_NAMES[$i]}
    
    PID=$(lsof -ti:$PORT 2>/dev/null)
    
    if [ -z "$PID" ]; then
        echo "✓ $NAME (port $PORT) - not running"
    else
        echo "🔪 Killing $NAME (port $PORT, PID $PID)..."
        kill -9 $PID 2>/dev/null
        echo "✅ $NAME stopped"
    fi
done

echo ""
echo "✅ All services stopped!"
echo ""
echo "To start again, run:"
echo "  ./start-all-agents.sh"
