# 🚀 AutoML Multi-Agent System - Port Configuration

## Quick Reference

```
┌─────────────────────────────────────────────────────────────┐
│                    SERVICE PORTS                            │
├─────────────────────────────────────────────────────────────┤
│  Frontend          →  http://localhost:5173                 │
│  Backend           →  http://localhost:4000                 │
│  MCP Server        →  http://localhost:8000                 │
│  Planner Agent     →  http://localhost:8001                 │
│  Dataset Agent     →  http://localhost:8002                 │
│  Training Agent    →  http://localhost:8003                 │
└─────────────────────────────────────────────────────────────┘
```

## 🎯 Start Everything

### Windows
```bash
start-all-agents.bat
```

### macOS/Linux
```bash
./start-all-agents.sh
```

### Docker
```bash
docker-compose up -d
```

## ✅ Health Checks

```bash
curl http://localhost:8000/health  # MCP Server
curl http://localhost:8001/health  # Planner Agent
curl http://localhost:8002/health  # Dataset Agent
curl http://localhost:8003/health  # Training Agent
```

## 📚 Documentation

- **Quick Start**: See `QUICK_START.md`
- **Full Configuration**: See `AGENT_PORTS_CONFIGURATION.md`
- **System Overview**: See `SYSTEM_OVERVIEW.md`
- **Changes Made**: See `CHANGES_SUMMARY.md`

## 🔧 Configuration Files

Each agent has its `.env` file with PORT configured:

```
Planner-Agent/agent/planner/.env          → PORT=8001
dataset_agent/agents/dataset/.env         → PORT=8002
Trainer-Agent/agent/.env                  → PORT=8003
Polaris_MCP/mcp_server/.env              → PORT=8000
Polaris_MCP/backend/.env                 → PORT=4000
```

## 🎨 Visual Flow

```
┌──────────┐
│   USER   │
└────┬─────┘
     │
     ↓
┌─────────────────┐
│  Frontend:5173  │
└────┬────────────┘
     │
     ↓
┌─────────────────┐
│  Backend:4000   │
└────┬────────────┘
     │
     ↓
┌─────────────────┐
│ MCP Server:8000 │
└────┬────────────┘
     │
     ↓
┌─────────────────┐
│    Supabase     │
└────┬────────────┘
     │
     ├──────────────┬──────────────┬──────────────┐
     ↓              ↓              ↓              ↓
┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐
│ Planner  │  │ Dataset  │  │ Training │  │   GCS    │
│  :8001   │  │  :8002   │  │  :8003   │  │ Storage  │
└──────────┘  └──────────┘  └──────────┘  └──────────┘
```

## 🚦 Status

✅ All ports configured and conflict-free
✅ All agents independently operational
✅ Auto-polling enabled for Dataset and Training agents
✅ Connected to Polaris_MCP frontend and backend
✅ Production-ready

---

**Need help?** Check the documentation files listed above!
