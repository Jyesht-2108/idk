# 🔧 Troubleshooting Guide

## Common Errors and Solutions

### Error: "GEMINI_API_KEY not found"

**Problem:** The MCP server can't find the Gemini API key.

**Solution:**
```bash
# 1. Stop the server (Ctrl+C)

# 2. Check your .env file
cat Polaris_MCP/mcp_server/.env

# 3. Make sure GEMINI_API_KEY is set
# Get your key from: https://aistudio.google.com/app/apikey

# 4. Edit the .env file
nano Polaris_MCP/mcp_server/.env

# 5. Add or update:
GEMINI_API_KEY=your-actual-api-key-here

# 6. Restart the server
cd Polaris_MCP/mcp_server
python3 main.py
```

---

### Error: "Module not found" or Import Errors

**Problem:** Python dependencies not installed.

**Solution:**
```bash
# Run the fix script
./fix-mcp-server.sh

# Or manually:
cd Polaris_MCP/mcp_server
pip3 install -r requirements.txt
```

---

### Error: "Port already in use"

**Problem:** Another process is using the port.

**Solution:**
```bash
# Find and kill the process
lsof -ti:8000 | xargs kill -9

# Or kill all Python processes
pkill -f "python3 main.py"
```

---

### Error: "Cannot connect to Supabase"

**Problem:** Supabase credentials are incorrect or missing.

**Solution:**
```bash
# 1. Check your Supabase credentials
# Go to: https://app.supabase.io/
# Project Settings → API

# 2. Update .env file
nano Polaris_MCP/mcp_server/.env

# 3. Make sure these are correct:
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key
```

---

### Error: "google.cloud.storage" not found

**Problem:** GCP storage library not installed.

**Solution:**
```bash
cd Polaris_MCP/mcp_server
pip3 install google-cloud-storage
```

---

### Error: "torch" or "torchvision" not found

**Problem:** PyTorch not installed.

**Solution:**
```bash
cd Polaris_MCP/mcp_server
pip3 install torch torchvision
```

---

## Quick Fixes

### Reset Everything

```bash
# 1. Stop all services (Ctrl+C in each terminal)

# 2. Kill any remaining processes
pkill -f "python3 main.py"
pkill -f "npm run dev"

# 3. Reinstall dependencies
./setup-mac.sh

# 4. Start fresh
./start-all-agents.sh
```

### Check Service Status

```bash
# Check if services are running
lsof -i :8000  # MCP Server
lsof -i :8001  # Planner Agent
lsof -i :8002  # Dataset Agent
lsof -i :8003  # Training Agent
lsof -i :4000  # Backend
lsof -i :5173  # Frontend
```

### View Logs

```bash
# In the terminal where service is running
# Or redirect to file:
cd Polaris_MCP/mcp_server
python3 main.py 2>&1 | tee mcp-server.log
```

---

## Environment Variable Checklist

Make sure these are set in each .env file:

### MCP Server (.env)
- [ ] PORT=8000
- [ ] SUPABASE_URL
- [ ] SUPABASE_SERVICE_ROLE_KEY
- [ ] GEMINI_API_KEY
- [ ] GCP_BUCKET_NAME
- [ ] GOOGLE_APPLICATION_CREDENTIALS

### Planner Agent (.env)
- [ ] PORT=8001
- [ ] SUPABASE_URL
- [ ] SUPABASE_KEY
- [ ] GEMINI_API_KEY

### Dataset Agent (.env)
- [ ] PORT=8002
- [ ] SUPABASE_URL
- [ ] SUPABASE_KEY
- [ ] GCP_BUCKET_NAME
- [ ] GOOGLE_APPLICATION_CREDENTIALS
- [ ] KAGGLE_USERNAME
- [ ] KAGGLE_KEY

### Training Agent (.env)
- [ ] PORT=8003
- [ ] SUPABASE_URL
- [ ] SUPABASE_KEY
- [ ] GCP_BUCKET_NAME
- [ ] GOOGLE_APPLICATION_CREDENTIALS

---

## Still Having Issues?

1. **Check Python version**: `python3 --version` (need 3.10+)
2. **Check Node version**: `node --version` (need 18+)
3. **Check if virtual env is activated**: Look for `(venv)` in prompt
4. **Read error messages carefully**: They usually tell you what's wrong
5. **Check all .env files**: Make sure no values are missing

---

## Getting Help

1. Check the error message in terminal
2. Look for the specific error in this guide
3. Review the relevant .env file
4. Check if all dependencies are installed
5. Try the "Reset Everything" steps above

---

**Most Common Issue:** Missing or incorrect environment variables in .env files!
