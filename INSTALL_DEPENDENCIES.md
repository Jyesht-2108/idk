# 📦 Install Dependencies Guide

## Problem: "ModuleNotFoundError: No module named 'fastapi'"

This means Python dependencies are not installed.

---

## ✅ Solution: Run the Install Script

```bash
./install-all-dependencies.sh
```

This will:
- ✅ Create virtual environments for all Python services
- ✅ Install all Python dependencies
- ✅ Install all Node.js dependencies
- ✅ Set everything up correctly

**Time:** ~5-10 minutes depending on your internet speed

---

## 🔍 What It Does

The script sets up:

1. **MCP Server** (Polaris_MCP/mcp_server)
   - Creates venv
   - Installs FastAPI, Uvicorn, etc.

2. **Planner Agent** (Planner-Agent/agent/planner)
   - Creates venv
   - Installs FastAPI, Gemini, etc.

3. **Dataset Agent** (dataset_agent/agents/dataset)
   - Creates venv
   - Installs FastAPI, Kaggle, GCP, etc.

4. **Training Agent** (Trainer-Agent/agent)
   - Creates venv
   - Installs FastAPI, PyTorch, etc.

5. **Backend** (Polaris_MCP/backend)
   - Installs Node.js packages

6. **Frontend** (Polaris_MCP/frontend)
   - Installs Node.js packages

---

## 🚀 After Installation

Once dependencies are installed, start all services:

```bash
./start-all-agents.sh
```

Or manually (remember to activate venv):

```bash
# Terminal 1 - MCP Server
cd Polaris_MCP/mcp_server
source venv/bin/activate
python main.py

# Terminal 2 - Planner Agent
cd Planner-Agent/agent/planner
source venv/bin/activate
python main.py

# Terminal 3 - Dataset Agent
cd dataset_agent/agents/dataset
source venv/bin/activate
python main.py

# Terminal 4 - Training Agent
cd Trainer-Agent/agent
source venv/bin/activate
python main.py

# Terminal 5 - Backend
cd Polaris_MCP/backend
npm run dev

# Terminal 6 - Frontend
cd Polaris_MCP/frontend
npm run dev
```

---

## 🔧 Manual Installation (If Script Fails)

### For Each Python Service:

```bash
# Example for Dataset Agent
cd dataset_agent/agents/dataset

# Create virtual environment
python3 -m venv venv

# Activate it
source venv/bin/activate

# Install dependencies
pip install --upgrade pip
pip install -r requirements.txt

# Deactivate when done
deactivate
```

Repeat for:
- `Polaris_MCP/mcp_server`
- `Planner-Agent/agent/planner`
- `dataset_agent/agents/dataset`
- `Trainer-Agent/agent`

### For Node.js Services:

```bash
# Backend
cd Polaris_MCP/backend
npm install

# Frontend
cd Polaris_MCP/frontend
npm install
```

---

## ⚠️ Common Issues

### "python3: command not found"
```bash
# Install Python 3
brew install python3
```

### "npm: command not found"
```bash
# Install Node.js
brew install node
```

### "Permission denied"
```bash
# Make script executable
chmod +x install-all-dependencies.sh
```

### "pip: externally-managed-environment"
This is why we use virtual environments! The script handles this automatically.

---

## ✅ Verify Installation

After running the install script, check if venv folders exist:

```bash
ls -la Polaris_MCP/mcp_server/venv
ls -la Planner-Agent/agent/planner/venv
ls -la dataset_agent/agents/dataset/venv
ls -la Trainer-Agent/agent/venv
```

All should show a `venv` directory.

---

## 🎯 Quick Commands

```bash
# Install everything
./install-all-dependencies.sh

# Start everything
./start-all-agents.sh

# Stop everything
./kill-all-services.sh
```

---

**Run `./install-all-dependencies.sh` now to fix the error!** 🚀
