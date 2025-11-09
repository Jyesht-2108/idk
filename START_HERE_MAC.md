# 🍎 START HERE - Mac Users

## 🚀 Quick Setup (3 Commands)

### 1. Run Setup Script
```bash
./setup-mac.sh
```

This will:
- ✅ Check Python and Node.js
- ✅ Install all dependencies
- ✅ Make scripts executable
- ✅ Verify configuration

### 2. Configure Database

1. Go to https://app.supabase.io/
2. Create new project
3. Go to SQL Editor
4. Copy all content from `schema.sql`
5. Paste and click "Run"
6. Copy your Project URL and Service Role Key

### 3. Update .env Files

Edit these files with your credentials:
```bash
# Use your favorite editor (nano, vim, or VS Code)
nano Polaris_MCP/mcp_server/.env
nano Planner-Agent/agent/planner/.env
nano dataset_agent/agents/dataset/.env
nano Trainer-Agent/agent/.env
```

Add:
- `SUPABASE_URL=https://your-project.supabase.co`
- `SUPABASE_KEY=your-service-role-key`
- Other credentials as needed

---

## ▶️ Start Everything

```bash
./start-all-agents.sh
```

This opens 6 terminal windows with all services.

---

## ✅ Verify

```bash
./verify-setup.sh
```

---

## 🌐 Open App

```
http://localhost:5173
```

---

## 📚 Need More Help?

- **Detailed Guide**: See `MAC_QUICKSTART.md`
- **Full Documentation**: See `README.md`
- **Deployment Guide**: See `DEPLOYMENT_COMPLETE.md`

---

## 🆘 Quick Troubleshooting

**Python not found?**
```bash
brew install python3
```

**Node.js not found?**
```bash
brew install node
```

**Port already in use?**
```bash
lsof -ti:8000 | xargs kill -9
```

---

**That's it! You're ready to go! 🎉**
