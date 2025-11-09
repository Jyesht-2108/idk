#!/bin/bash

# Kill process on specified port
# Usage: ./kill-port.sh 8001

if [ -z "$1" ]; then
    echo "Usage: ./kill-port.sh <port>"
    echo "Example: ./kill-port.sh 8001"
    exit 1
fi

PORT=$1

echo "🔍 Looking for process on port $PORT..."

PID=$(lsof -ti:$PORT)

if [ -z "$PID" ]; then
    echo "✅ No process found on port $PORT"
else
    echo "🔪 Killing process $PID on port $PORT..."
    kill -9 $PID
    echo "✅ Process killed!"
fi
