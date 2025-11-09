# ⚡ Quick Fix Guide

## Port Already in Use Error

### Problem
```
ERROR: [Errno 48] error while attempting to bind on address: address already in use
```

### Solution

**Option 1: Kill All Services and Restart**
```bash
# 1. Stop everything
./kill-all-services.sh

# 2. Wait 2 seconds
sleep 2

# 3. Start everything fresh
./start-all-agents.sh
```

**Option 2: Kill Specific Port**
```bash
# Kill the specific port that's in use
./kill-port.sh 8001  # Replace with your port number

# Then restart that service
cd Planner-Agent/agent/planner
python3 main.py
```

**Option 3: Manual Kill**
```bash
# Find the process
lsof -i :8001

# Kill it (replace PID with actual process ID)
kill -9 <PID>

# Or kill all Python processes
pkill -f "python3 main.py"
```

---

## Common Port Issues

### Port 8000 (MCP Server)
```bash
./kill-port.sh 8000
cd Polaris_MCP/mcp_server && python3 main.py
```

### Port 8001 (Planner Agent)
```bash
./kill-port.sh 8001
cd Planner-Agent/agent/planner && python3 main.py
```

### Port 8002 (Dataset Agent)
```bash
./kill-port.sh 8002
cd dataset_agent/agents/dataset && python3 main.py
```

### Port 8003 (Training Agent)
```bash
./kill-port.sh 8003
cd Trainer-Agent/agent && python3 main.py
```

### Port 4000 (Backend)
```bash
./kill-port.sh 4000
cd Polaris_MCP/backend && npm run dev
```

### Port 5173 (Frontend)
```bash
./kill-port.sh 5173
cd Polaris_MCP/frontend && npm run dev
```

---

## Clean Restart Procedure

```bash
# 1. Kill everything
./kill-all-services.sh

# 2. Wait a moment
sleep 2

# 3. Verify all ports are free
lsof -i :8000,8001,8002,8003,4000,5173
# Should return nothing

# 4. Start services one by one
# Terminal 1
cd Polaris_MCP/mcp_server && python3 main.py

# Terminal 2
cd Planner-Agent/agent/planner && python3 main.py

# Terminal 3
cd dataset_agent/agents/dataset && python3 main.py

# Terminal 4
cd Trainer-Agent/agent && python3 main.py

# Terminal 5
cd Polaris_MCP/backend && npm run dev

# Terminal 6
cd Polaris_MCP/frontend && npm run dev
```

---

## Prevention Tips

1. **Always use Ctrl+C to stop services** - Don't just close terminal windows
2. **Use the kill scripts** - They ensure clean shutdown
3. **Check ports before starting** - Run `lsof -i :8001` to verify port is free
4. **One service per terminal** - Don't run multiple services in same terminal

---

## Quick Commands Reference

```bash
# Kill all services
./kill-all-services.sh

# Kill specific port
./kill-port.sh 8001

# Check if port is in use
lsof -i :8001

# Check all AutoML ports
lsof -i :8000,8001,8002,8003,4000,5173

# Start all services
./start-all-agents.sh
```

---

## Still Having Issues?

1. **Restart your Mac** - Sometimes processes get stuck
2. **Check Activity Monitor** - Look for Python/Node processes
3. **Use different ports** - Edit .env files to use different ports
4. **Check firewall** - Make sure ports aren't blocked

---

**Most Common Fix:** Just run `./kill-all-services.sh` then restart! 🚀
