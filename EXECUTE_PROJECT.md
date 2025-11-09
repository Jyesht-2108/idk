# ⚡ Execute the Entire Project - Simple Guide

## 🚀 One-Command Execution

```bash
./setup-and-run.sh
```

This single command will:
1. ✅ Stop any existing services
2. ✅ Install all dependencies
3. ✅ Fix all compatibility issues
4. ✅ Start all 6 services in separate terminals
5. ✅ Open everything automatically

**Time:** ~15-20 minutes (first time only)

---

## 📋 What Happens

The script will:

### Phase 1: Cleanup
- Kill any processes on ports 8000-8003, 4000, 5173
- Remove old virtual environments

### Phase 2: Python Services Setup
- Create fresh virtual environments
- Install updated dependencies (Python 3.13 compatible)
- Install Training Agent as package

### Phase 3: Node.js Services Setup
- Install backend dependencies
- Install frontend dependencies

### Phase 4: Verification
- Check all .env files exist
- Verify configuration

### Phase 5: Launch
- Open 6 terminal windows
- Start each service with proper activation
- Display service URLs

---

## 🎯 After Script Completes

Wait ~10 seconds for all services to start, then:

1. **Open browser:** http://localhost:5173
2. **Sign in** with Firebase
3. **Go to ML Projects** tab
4. **Create project:** Type "Train a model to classify plant diseases"
5. **Watch the magic!** Agents will automatically:
   - Create project plan
   - Download dataset
   - Train model
   - Evaluate and create bundle

---

## ✅ Verify Services

In a new terminal:

```bash
# Check all services
curl http://localhost:8000/health
curl http://localhost:8001/health
curl http://localhost:8002/health
curl http://localhost:8003/health
```

All should return healthy status.

---

## 🛑 Stop Everything

```bash
./kill-all-services.sh
```

---

## 🔧 Manual Execution (If Automated Fails)

### Step 1: Install Dependencies
```bash
./install-all-dependencies.sh

# Then for Training Agent
cd Trainer-Agent/agent
source venv/bin/activate
pip install -e .
deactivate
cd ../..
```

### Step 2: Start Services (6 Terminals)

**Terminal 1:**
```bash
cd Polaris_MCP/mcp_server
source venv/bin/activate
python main.py
```

**Terminal 2:**
```bash
cd Planner-Agent/agent/planner
source venv/bin/activate
python main.py
```

**Terminal 3:**
```bash
cd dataset_agent/agents/dataset
source venv/bin/activate
python main.py
```

**Terminal 4:**
```bash
cd Trainer-Agent/agent
source venv/bin/activate
python main.py
```

**Terminal 5:**
```bash
cd Polaris_MCP/backend
npm run dev
```

**Terminal 6:**
```bash
cd Polaris_MCP/frontend
npm run dev
```

---

## 📊 Expected Terminal Output

### MCP Server (8000)
```
INFO: Uvicorn running on http://127.0.0.1:8000
INFO: Application startup complete.
```

### Planner Agent (8001)
```
Starting Planner Agent on port 8001
INFO: Uvicorn running on http://0.0.0.0:8001
```

### Dataset Agent (8002)
```
Starting Dataset Agent on port 8002
🤖 AUTO-POLLING STARTED
Watching for projects with status='pending_dataset'
INFO: Uvicorn running on http://0.0.0.0:8002
```

### Training Agent (8003)
```
Starting Training Agent on port 8003
Training Agent starting up...
Automatic polling service started
INFO: Uvicorn running on http://0.0.0.0:8003
```

### Backend (4000)
```
Server running on port 4000
```

### Frontend (5173)
```
VITE v5.x.x ready in XXX ms
➜  Local:   http://localhost:5173/
```

---

## 🆘 Common Issues

### "ModuleNotFoundError: No module named 'fastapi'"
**Solution:** Virtual environment not activated or dependencies not installed
```bash
cd <service-directory>
source venv/bin/activate
pip install -r requirements.txt
```

### "Port already in use"
**Solution:**
```bash
./kill-port.sh 8001  # Replace with your port
```

### "ModuleNotFoundError: No module named 'agent'" (Training Agent)
**Solution:**
```bash
cd Trainer-Agent/agent
source venv/bin/activate
pip install -e .
```

---

## ✅ Success Indicators

You'll know everything is working when:
- ✅ All 6 terminals show "running" or "started" messages
- ✅ No error messages in any terminal
- ✅ Health checks return 200 OK
- ✅ Frontend loads at http://localhost:5173
- ✅ You can sign in and create projects

---

## 🎉 You're Done!

Once all services are running:
1. Open http://localhost:5173
2. Sign in
3. Create your first ML project
4. Watch the agents work automatically!

---

**Run `./setup-and-run.sh` to execute everything!** 🚀
