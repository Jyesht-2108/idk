# 🍎 Mac Quick Start Guide

## 🚀 Running the AutoML System on Mac

Follow these steps to get everything running on your Mac.

---

## ⚡ Quick Start (5 Minutes)

### Step 1: Setup Database (One-Time)

1. **Go to Supabase**: https://app.supabase.io/
2. **Create New Project** (if you haven't already)
3. **Go to SQL Editor**
4. **Copy all content from `schema.sql`**
5. **Paste and click "Run"**
6. **Copy your credentials**:
   - Project URL: `https://your-project.supabase.co`
   - Service Role Key: (from Settings → API)

### Step 2: Configure Environment Variables

Update these files with your credentials:

```bash
# Edit these files (use nano, vim, or VS Code)
nano Polaris_MCP/mcp_server/.env
nano Planner-Agent/agent/planner/.env
nano dataset_agent/agents/dataset/.env
nano Trainer-Agent/agent/.env
```

**Required in each .env:**
- `SUPABASE_URL=https://your-project.supabase.co`
- `SUPABASE_KEY=your-service-role-key`
- Other credentials as needed

### Step 3: Install Python Dependencies

```bash
# Install for MCP Server
cd Polaris_MCP/mcp_server
pip3 install -r requirements.txt
cd ../..

# Install for Planner Agent
cd Planner-Agent/agent/planner
pip3 install -r requirements.txt
cd ../../..

# Install for Dataset Agent
cd dataset_agent/agents/dataset
pip3 install -r requirements.txt
cd ../../..

# Install for Training Agent
cd Trainer-Agent/agent
pip3 install -r requirements.txt
cd ../..
```

### Step 4: Install Node Dependencies

```bash
# Backend
cd Polaris_MCP/backend
npm install
cd ../..

# Frontend
cd Polaris_MCP/frontend
npm install
cd ../..
```

### Step 5: Start Everything

**Option 1: Automated (Recommended)**
```bash
# Make script executable
chmod +x start-all-agents.sh

# Run it
./start-all-agents.sh
```

**Option 2: Manual (6 Separate Terminal Windows)**

Open 6 terminal windows/tabs and run these commands:

**Terminal 1 - MCP Server:**
```bash
cd Polaris_MCP/mcp_server
python3 main.py
```

**Terminal 2 - Planner Agent:**
```bash
cd Planner-Agent/agent/planner
python3 main.py
```

**Terminal 3 - Dataset Agent:**
```bash
cd dataset_agent/agents/dataset
python3 main.py
```

**Terminal 4 - Training Agent:**
```bash
cd Trainer-Agent/agent
python3 main.py
```

**Terminal 5 - Backend:**
```bash
cd Polaris_MCP/backend
npm run dev
```

**Terminal 6 - Frontend:**
```bash
cd Polaris_MCP/frontend
npm run dev
```

### Step 6: Verify Everything is Running

Open a new terminal and run:

```bash
# Make verification script executable
chmod +x verify-setup.sh

# Run verification
./verify-setup.sh
```

Or manually check:

```bash
curl http://localhost:8000/health  # MCP Server
curl http://localhost:8001/health  # Planner Agent
curl http://localhost:8002/health  # Dataset Agent
curl http://localhost:8003/health  # Training Agent
```

### Step 7: Open the App

Open your browser and go to:
```
http://localhost:5173
```

---

## 🎯 Testing the System

1. **Sign in** with Firebase (Google/Email/Phone)
2. **Go to ML Projects** tab
3. **Type in chat**: "Train a model to classify plant diseases"
4. **Click Send**
5. **Watch the magic happen!**

The agents will automatically:
- Create project plan
- Download dataset from Kaggle
- Train PyTorch model
- Evaluate and create bundle
- Update status to "Completed"

---

## 🛠️ Troubleshooting

### Issue: "command not found: python3"

**Solution:**
```bash
# Install Python 3 using Homebrew
brew install python3
```

### Issue: "command not found: npm"

**Solution:**
```bash
# Install Node.js using Homebrew
brew install node
```

### Issue: "Port already in use"

**Solution:**
```bash
# Find and kill process using port (e.g., 8000)
lsof -ti:8000 | xargs kill -9
```

### Issue: "Permission denied" when running scripts

**Solution:**
```bash
# Make scripts executable
chmod +x start-all-agents.sh
chmod +x verify-setup.sh
```

### Issue: Python packages not installing

**Solution:**
```bash
# Use pip3 instead of pip
pip3 install -r requirements.txt

# Or create virtual environment
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

### Issue: "Module not found" errors

**Solution:**
```bash
# Make sure you're in the right directory
# Each agent needs its own dependencies installed
cd Polaris_MCP/mcp_server && pip3 install -r requirements.txt
cd Planner-Agent/agent/planner && pip3 install -r requirements.txt
cd dataset_agent/agents/dataset && pip3 install -r requirements.txt
cd Trainer-Agent/agent && pip3 install -r requirements.txt
```

---

## 📱 Using iTerm2 (Recommended)

If you use iTerm2, you can split panes:

1. **Open iTerm2**
2. **Split horizontally**: `Cmd + D`
3. **Split vertically**: `Cmd + Shift + D`
4. **Navigate panes**: `Cmd + [` or `Cmd + ]`
5. **Run each service in a pane**

---

## 🔄 Stopping Everything

### If using automated script:
```bash
# Press Ctrl+C in each terminal window
# Or close all terminal windows
```

### To kill all processes:
```bash
# Kill Python processes
pkill -f "python3 main.py"

# Kill Node processes
pkill -f "npm run dev"
```

---

## 📊 Monitoring

### View Logs in Real-Time

**MCP Server:**
```bash
cd Polaris_MCP/mcp_server
tail -f logs.txt  # if logging to file
```

**Or watch in terminal where service is running**

### Check System Resources

```bash
# CPU and Memory usage
top

# Or use Activity Monitor (GUI)
open -a "Activity Monitor"
```

---

## 🎨 Mac-Specific Tips

### 1. Use Homebrew for Dependencies

```bash
# Install Homebrew if you don't have it
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# Install everything you need
brew install python3 node
```

### 2. Use VS Code Terminal

If you use VS Code:
1. Open project in VS Code
2. Press `` Ctrl + ` `` to open terminal
3. Click "+" to create new terminals
4. Run each service in separate terminal

### 3. Create Aliases (Optional)

Add to your `~/.zshrc` or `~/.bash_profile`:

```bash
# AutoML shortcuts
alias automl-start="cd ~/path/to/Multi-Agent && ./start-all-agents.sh"
alias automl-verify="cd ~/path/to/Multi-Agent && ./verify-setup.sh"
alias automl-mcp="cd ~/path/to/Multi-Agent/Polaris_MCP/mcp_server && python3 main.py"
```

Then reload:
```bash
source ~/.zshrc  # or source ~/.bash_profile
```

---

## ✅ Quick Checklist

- [ ] Supabase project created
- [ ] schema.sql executed
- [ ] All .env files configured
- [ ] Python dependencies installed
- [ ] Node dependencies installed
- [ ] All 6 services started
- [ ] Health checks pass
- [ ] Frontend loads at http://localhost:5173
- [ ] Can create ML project
- [ ] Agents processing automatically

---

## 🎉 You're Ready!

Your AutoML system is now running on your Mac!

**Next Steps:**
1. Create your first ML project
2. Watch the agents work
3. Download and test models
4. Build something amazing!

---

## 📞 Need Help?

- Check logs in terminal windows
- Run `./verify-setup.sh`
- Review `DEPLOYMENT_COMPLETE.md`
- Check `DATABASE_SETUP.md`

---

**Happy Building on Mac! 🍎🚀**
