# 🚀 Run Commands - Quick Reference

## Start All Services (6 Terminals)

### Terminal 1: MCP Server (Port 8000)
```bash
cd Polaris_MCP/mcp_server
python3 main.py
```
**Expected Output:**
```
INFO:     Uvicorn running on http://127.0.0.1:8000
```

---

### Terminal 2: Planner Agent (Port 8001)
```bash
cd Planner-Agent/agent/planner
python3 main.py
```
**Expected Output:**
```
Starting Planner Agent on port 8001
INFO:     Uvicorn running on http://0.0.0.0:8001
```

---

### Terminal 3: Dataset Agent (Port 8002)
```bash
cd dataset_agent/agents/dataset
python3 main.py
```
**Expected Output:**
```
Starting Dataset Agent on port 8002
🤖 AUTO-POLLING STARTED
INFO:     Uvicorn running on http://0.0.0.0:8002
```

---

### Terminal 4: Training Agent (Port 8003)
```bash
cd Trainer-Agent/agent
python3 main.py
```
**Expected Output:**
```
Starting Training Agent on port 8003
Automatic polling service started
INFO:     Uvicorn running on http://0.0.0.0:8003
```

---

### Terminal 5: Backend (Port 4000)
```bash
cd Polaris_MCP/backend
npm run dev
```
**Expected Output:**
```
Server running on port 4000
```

---

### Terminal 6: Frontend (Port 5173)
```bash
cd Polaris_MCP/frontend
npm run dev
```
**Expected Output:**
```
VITE ready in XXX ms
Local: http://localhost:5173/
```

---

## Verify All Services

```bash
# Open a new terminal and run:
curl http://localhost:8000/health  # Should return: {"status":"ok"}
curl http://localhost:8001/health  # Should return: {"status":"healthy"}
curl http://localhost:8002/health  # Should return: {"status":"healthy"}
curl http://localhost:8003/health  # Should return: {"status":"healthy"}
```

---

## Stop All Services

**Option 1: Use the script (Recommended)**
```bash
./kill-all-services.sh
```

**Option 2: Manual**
Press `Ctrl+C` in each terminal window.

**Option 3: Kill specific port**
```bash
./kill-port.sh 8001  # Replace 8001 with the port you want to kill
```

**Option 4: Kill all Python/Node processes**
```bash
pkill -f "python3 main.py"
pkill -f "npm run dev"
```

---

## Restart a Single Service

If one service crashes, just restart it in its terminal:

**Example - Restart MCP Server:**
```bash
# Press Ctrl+C to stop
# Then run again:
cd Polaris_MCP/mcp_server
python3 main.py
```

---

## Common Issues

### "Port already in use"
```bash
# Kill the process using the port
lsof -ti:8000 | xargs kill -9
```

### "Module not found"
```bash
# Reinstall dependencies
cd Polaris_MCP/mcp_server
pip3 install -r requirements.txt
```

### "GEMINI_API_KEY not found"
```bash
# Check your .env file
cat Polaris_MCP/mcp_server/.env
# Make sure GEMINI_API_KEY is set
```

---

## Quick Test

After all services are running:

1. Open browser: http://localhost:5173
2. Sign in with Firebase
3. Go to "ML Projects" tab
4. Type: "Train a model to classify plant diseases"
5. Click Send
6. Watch the agents work!

---

## Logs Location

All logs appear in the terminal where each service is running.

To save logs to file:
```bash
cd Polaris_MCP/mcp_server
python3 main.py 2>&1 | tee mcp-server.log
```

---

## Status Check

```bash
# Check which ports are in use
lsof -i :8000,8001,8002,8003,4000,5173

# Should show all 6 services running
```

---

**Keep this file open for quick reference!** 📋
