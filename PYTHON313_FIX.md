# 🐍 Python 3.13 Compatibility Fix

## Problem

You're getting this error:
```
TypeError: ForwardRef._evaluate() missing 1 required keyword-only argument: 'recursive_guard'
ERROR: Failed building wheel for pydantic-core
```

This happens because old versions of Pydantic don't support Python 3.13.

---

## ✅ Solution: Run the Fix Script

```bash
./fix-python313.sh
```

This will:
- Update all requirements.txt files to use Python 3.13 compatible versions
- Remove old virtual environments
- Create new virtual environments
- Install updated dependencies

**Time:** ~10-15 minutes

---

## 🔍 What Changed

Updated these packages to Python 3.13 compatible versions:
- `pydantic`: 2.5.3 → 2.8.0+ (supports Python 3.13)
- `fastapi`: Updated to latest
- `uvicorn`: Updated to latest
- All other dependencies updated

---

## 🚀 After Running the Fix

Start all services:
```bash
./start-all-agents.sh
```

Or manually:
```bash
# Terminal 1
cd Polaris_MCP/mcp_server
source venv/bin/activate
python main.py

# Terminal 2
cd Planner-Agent/agent/planner
source venv/bin/activate
python main.py

# Terminal 3
cd dataset_agent/agents/dataset
source venv/bin/activate
python main.py

# Terminal 4
cd Trainer-Agent/agent
source venv/bin/activate
python main.py

# Terminal 5
cd Polaris_MCP/backend
npm run dev

# Terminal 6
cd Polaris_MCP/frontend
npm run dev
```

---

## 🔧 Manual Fix (If Script Fails)

For each Python service, run:

```bash
# Example for Dataset Agent
cd dataset_agent/agents/dataset

# Remove old venv
rm -rf venv

# Create new venv
python3 -m venv venv

# Activate
source venv/bin/activate

# Upgrade pip
pip install --upgrade pip

# Install dependencies (now with updated versions)
pip install -r requirements.txt

# Deactivate
deactivate
```

Repeat for:
- `Polaris_MCP/mcp_server`
- `Planner-Agent/agent/planner`
- `dataset_agent/agents/dataset`
- `Trainer-Agent/agent`

---

## ⚠️ Why This Happened

- You're using Python 3.13 (latest version)
- Old Pydantic versions (2.5.x) don't support Python 3.13
- Pydantic 2.8.0+ added Python 3.13 support
- The fix updates all dependencies to compatible versions

---

## ✅ Verify Fix

After running the fix script:

```bash
# Check Python version
python3 --version
# Should show: Python 3.13.x

# Check if venvs were recreated
ls -la Polaris_MCP/mcp_server/venv
ls -la Planner-Agent/agent/planner/venv
ls -la dataset_agent/agents/dataset/venv
ls -la Trainer-Agent/agent/venv

# All should show fresh venv directories
```

---

## 🎯 Quick Commands

```bash
# Fix Python 3.13 compatibility
./fix-python313.sh

# Start all services
./start-all-agents.sh

# Verify everything works
./verify-setup.sh
```

---

**Run `./fix-python313.sh` now to fix the issue!** 🚀
