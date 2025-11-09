# Quick Start Guide - AutoML Multi-Agent System

## 🚀 Quick Start (3 Options)

### Option 1: Automated Script (Recommended)

**Windows:**
```bash
start-all-agents.bat
```

**macOS/Linux:**
```bash
chmod +x start-all-agents.sh
./start-all-agents.sh
```

### Option 2: Docker Compose (Production-Ready)

```bash
# 1. Copy and configure environment
cp .env.docker.example .env
# Edit .env with your credentials

# 2. Start all services
docker-compose up -d

# 3. Check logs
docker-compose logs -f

# 4. Stop all services
docker-compose down
```

### Option 3: Manual Start (Development)

Open 6 separate terminals and run:

**Terminal 1 - MCP Server:**
```bash
cd Polaris_MCP/mcp_server
python main.py
```

**Terminal 2 - Planner Agent:**
```bash
cd Planner-Agent/agent/planner
python main.py
```

**Terminal 3 - Dataset Agent:**
```bash
cd dataset_agent/agents/dataset
python main.py
```

**Terminal 4 - Training Agent:**
```bash
cd Trainer-Agent/agent
python main.py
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

## ✅ Verify All Services

Run these health checks:

```bash
curl http://localhost:8000/health  # MCP Server
curl http://localhost:8001/health  # Planner Agent
curl http://localhost:8002/health  # Dataset Agent
curl http://localhost:8003/health  # Training Agent
curl http://localhost:4000/api/health  # Backend (if endpoint exists)
```

Expected response: `{"status": "healthy"}` or similar

## 🌐 Access the Application

- **Frontend:** http://localhost:5173
- **Backend API:** http://localhost:4000
- **MCP Server:** http://localhost:8000

## 📋 Prerequisites

### Required Software
- Python 3.10+
- Node.js 18+
- npm or yarn
- Git

### Required Accounts & Keys
- Supabase account (database)
- Google Cloud Platform (storage)
- Gemini API key (AI)
- Kaggle API credentials (datasets)
- Firebase project (authentication)

## ⚙️ Configuration

### 1. Supabase Setup

Create these tables in your Supabase project:

```sql
-- Run the SQL from Polaris_MCP/doc2/README.md
-- Tables: users, projects, datasets, models, agent_logs, messages
```

### 2. Environment Variables

Each service needs its own `.env` file:

**MCP Server** (`Polaris_MCP/mcp_server/.env`):
```env
PORT=8000
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_ROLE_KEY=your-key
GEMINI_API_KEY=your-key
```

**Planner Agent** (`Planner-Agent/agent/planner/.env`):
```env
PORT=8001
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_KEY=your-key
GEMINI_API_KEY=your-key
```

**Dataset Agent** (`dataset_agent/agents/dataset/.env`):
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
```

**Training Agent** (`Trainer-Agent/agent/.env`):
```env
PORT=8003
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_KEY=your-key
GCP_BUCKET_NAME=your-bucket
GOOGLE_APPLICATION_CREDENTIALS=path/to/credentials.json
AUTO_POLL_ON_START=true
POLL_INTERVAL_SECONDS=10
```

**Backend** (`Polaris_MCP/backend/.env`):
```env
PORT=4000
FIREBASE_PROJECT_ID=your-project-id
GOOGLE_APPLICATION_CREDENTIALS=./serviceAccount.json
MCP_SERVER_URL=http://localhost:8000
```

**Frontend** (`Polaris_MCP/frontend/.env`):
```env
VITE_API_BASE_URL=http://localhost:4000
VITE_FIREBASE_API_KEY=your-key
VITE_FIREBASE_AUTH_DOMAIN=your-project.firebaseapp.com
VITE_FIREBASE_PROJECT_ID=your-project-id
VITE_FIREBASE_APP_ID=your-app-id
```

## 🧪 Test the Complete Flow

1. **Open Frontend:** http://localhost:5173
2. **Sign in** with Google/Email/Phone
3. **Navigate to ML Projects** tab
4. **Create a project:** "Train a model to classify plant diseases"
5. **Watch the agents work:**
   - Planner Agent creates project plan
   - Dataset Agent finds and downloads dataset
   - Training Agent trains the model
   - Evaluation completes and shows results

## 📊 Monitor Agent Activity

Check agent logs in their respective terminals or use:

```bash
# View Supabase agent_logs table
# Or check individual agent endpoints:

curl http://localhost:8002/agents/dataset/status/{project_id}
curl http://localhost:8003/agents/training/status/{project_id}
```

## 🐛 Troubleshooting

### Port Already in Use
```bash
# macOS/Linux
lsof -ti:8001 | xargs kill -9

# Windows
netstat -ano | findstr :8001
taskkill /PID <PID> /F
```

### Agent Not Starting
- Check Python version: `python --version` (need 3.10+)
- Install dependencies: `pip install -r requirements.txt`
- Check .env file exists and has correct values

### Database Connection Failed
- Verify Supabase URL and keys
- Check if tables are created
- Test connection: `curl https://your-project.supabase.co/rest/v1/`

### Agents Not Polling
- Check `AUTO_POLL_ON_START=true` in .env
- Verify Supabase connection
- Check agent logs for errors

## 📚 Additional Documentation

- **Port Configuration:** See `AGENT_PORTS_CONFIGURATION.md`
- **Architecture:** See `Polaris_MCP/doc2/README.md`
- **Features:** See `Polaris_MCP/FEATURES_OVERVIEW.md`
- **Setup Guide:** See `Polaris_MCP/SETUP_GUIDE.md`

## 🎯 What's Working

✅ All agents run on different ports (no conflicts)
✅ Independent agent operation (can start/stop individually)
✅ Auto-polling for status changes
✅ Database-driven coordination (no direct API calls)
✅ Complete ML pipeline (plan → dataset → train → evaluate)
✅ Frontend connected to backend
✅ Backend connected to MCP server
✅ All agents connected to Supabase

## 🔄 Agent Communication Flow

```
User Input → Frontend → Backend → MCP Server
                                      ↓
                                  Supabase
                                      ↓
                    ┌─────────────────┼─────────────────┐
                    ↓                 ↓                 ↓
            Planner (8001)    Dataset (8002)    Training (8003)
                    ↓                 ↓                 ↓
                    └─────────────────┴─────────────────┘
                                      ↓
                                  Supabase
                                      ↓
                            Status Updates & Results
```

## 💡 Tips

- Start services in order (MCP → Agents → Backend → Frontend)
- Wait 2-3 seconds between starting each service
- Check health endpoints before testing
- Monitor agent logs for debugging
- Use auto-polling for production (enabled by default)

## 🆘 Need Help?

1. Check service logs in terminal windows
2. Verify all .env files are configured
3. Test health endpoints
4. Check Supabase tables for data
5. Review `AGENT_PORTS_CONFIGURATION.md` for details
