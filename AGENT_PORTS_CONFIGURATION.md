# Agent Ports Configuration

## Overview
This document outlines the port configuration for all services in the AutoML Multi-Agent System to ensure no conflicts and proper connectivity.

## Port Assignments

| Service | Port | URL | Status |
|---------|------|-----|--------|
| **MCP Server** | 8000 | http://localhost:8000 | ✅ Configured |
| **Planner Agent** | 8001 | http://localhost:8001 | ✅ Configured |
| **Dataset Agent** | 8002 | http://localhost:8002 | ✅ Configured |
| **Training Agent** | 8003 | http://localhost:8003 | ✅ Configured |
| **Backend (Node.js)** | 4000 | http://localhost:4000 | ✅ Configured |
| **Frontend (Vite)** | 5173 | http://localhost:5173 | ✅ Default |

## Agent Independence

All agents are **independent microservices** that:
- Run on their own ports
- Communicate through Supabase (database-driven coordination)
- Have auto-polling capabilities to watch for status changes
- Can be started/stopped independently

## Architecture Flow

```
User → Frontend (5173) → Backend (4000) → MCP Server (8000)
                                              ↓
                                         Supabase
                                              ↓
                    ┌─────────────────────────┼─────────────────────────┐
                    ↓                         ↓                         ↓
            Planner Agent (8001)      Dataset Agent (8002)     Training Agent (8003)
                    ↓                         ↓                         ↓
                    └─────────────────────────┴─────────────────────────┘
                                              ↓
                                         Supabase
                                              ↓
                                    (Status Updates & Logs)
```

## How Agents Communicate

**Database-Driven Coordination:**
1. Planner Agent creates project → status: `pending_dataset`
2. Dataset Agent polls Supabase → finds `pending_dataset` → processes → updates status: `pending_training`
3. Training Agent polls Supabase → finds `pending_training` → trains → updates status: `pending_evaluation`
4. Training Agent (evaluation service) → finds `pending_evaluation` → evaluates → updates status: `completed`

**No Direct API Calls Between Agents** - All coordination happens through Supabase tables.

## Starting the Services

### 1. Start MCP Server
```bash
cd Polaris_MCP/mcp_server
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
python main.py
# Runs on port 8000
```

### 2. Start Planner Agent
```bash
cd Planner-Agent/agent/planner
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
python main.py
# Runs on port 8001
```

### 3. Start Dataset Agent
```bash
cd dataset_agent/agents/dataset
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
python main.py
# Runs on port 8002
# Auto-polling enabled by default
```

### 4. Start Training Agent
```bash
cd Trainer-Agent/agent
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
python main.py
# Runs on port 8003
# Auto-polling enabled by default
```

### 5. Start Backend
```bash
cd Polaris_MCP/backend
npm install
npm run dev
# Runs on port 4000
```

### 6. Start Frontend
```bash
cd Polaris_MCP/frontend
npm install
npm run dev
# Runs on port 5173
```

## Environment Variables

### MCP Server (.env)
```env
PORT=8000
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_ROLE_KEY=your-key
GEMINI_API_KEY=your-key
NODE_ENV=development
```

### Planner Agent (.env)
```env
PORT=8001
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_KEY=your-key
GEMINI_API_KEY=your-key
LOG_LEVEL=INFO
```

### Dataset Agent (.env)
```env
PORT=8002
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_KEY=your-key
GCP_BUCKET_NAME=your-bucket
GOOGLE_APPLICATION_CREDENTIALS=path/to/credentials.json
KAGGLE_USERNAME=your-username
KAGGLE_KEY=your-key
AUTO_POLL_ON_START=true
POLL_INTERVAL_SECONDS=10
LOG_LEVEL=INFO
```

### Training Agent (.env)
```env
PORT=8003
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_KEY=your-key
GCP_BUCKET_NAME=your-bucket
GOOGLE_APPLICATION_CREDENTIALS=path/to/credentials.json
AUTO_POLL_ON_START=true
POLL_INTERVAL_SECONDS=10
LOG_LEVEL=INFO
```

### Backend (.env)
```env
PORT=4000
FIREBASE_PROJECT_ID=your-project-id
GOOGLE_APPLICATION_CREDENTIALS=./serviceAccount.json
SESSION_COOKIE_NAME=__session
SESSION_EXPIRES_IN=432000000
NODE_ENV=development
MCP_SERVER_URL=http://localhost:8000
```

## Health Check Endpoints

Test if all services are running:

```bash
# MCP Server
curl http://localhost:8000/health

# Planner Agent
curl http://localhost:8001/health

# Dataset Agent
curl http://localhost:8002/health

# Training Agent
curl http://localhost:8003/health

# Backend
curl http://localhost:4000/api/health
```

## Agent API Endpoints

### Planner Agent (8001)
- `POST /agents/planner/handle_message` - Create project plan
- `GET /agents/planner/project/{id}` - Get project details
- `GET /health` - Health check

### Dataset Agent (8002)
- `POST /agents/dataset/start` - Manually trigger dataset job
- `GET /agents/dataset/status/{project_id}` - Get dataset status
- `POST /agents/dataset/polling/start` - Start auto-polling
- `POST /agents/dataset/polling/stop` - Stop auto-polling
- `GET /health` - Health check

### Training Agent (8003)
- `POST /agents/training/start` - Manually trigger training
- `GET /agents/training/status/{project_id}` - Get training status
- `GET /agents/training/polling/status` - Get polling status
- `GET /health` - Health check

## Troubleshooting

### Port Already in Use
```bash
# Find process using port (macOS/Linux)
lsof -ti:8001 | xargs kill -9

# Find process using port (Windows)
netstat -ano | findstr :8001
taskkill /PID <PID> /F
```

### Agent Not Polling
Check the agent logs and verify:
- `AUTO_POLL_ON_START=true` in .env
- Supabase connection is working
- Project status matches what agent is looking for

### Connection Refused
- Ensure all services are started in order
- Check firewall settings
- Verify port numbers in .env files

## Testing the Complete Flow

1. **Create a project** (via Frontend or MCP Server)
2. **Check Planner Agent logs** - Should create project with status `pending_dataset`
3. **Check Dataset Agent logs** - Should auto-detect and process
4. **Check Training Agent logs** - Should auto-detect and train
5. **Check final status** - Should be `completed` with metrics

## Notes

- All agents use **auto-polling** by default (can be disabled in .env)
- Agents are **stateless** - all state is in Supabase
- Each agent can be **scaled independently**
- **No direct dependencies** between agents (loose coupling)
- Training Agent includes **evaluation functionality** (no separate evaluation agent needed)

## Production Deployment

For production, consider:
- Using environment-specific ports
- Setting up reverse proxy (nginx)
- Using process managers (PM2, systemd)
- Containerizing with Docker
- Using orchestration (Kubernetes, Docker Compose)
