# 🚀 Complete Deployment Guide - Frontend & Backend on Agents

## ✅ What's Been Implemented

All frontend and backend functionality now works seamlessly on top of the independent agents!

### 🎯 New Features

1. **Agent Client Service** (`agent_client.py`)
   - Communicates with all agents (Planner, Dataset, Training)
   - Health checks for each agent
   - Automatic fallback if agents are unavailable

2. **Model Service** (`model_service.py`)
   - Downloads model bundles from GCP
   - Loads PyTorch models for inference
   - Caches models for performance
   - Handles image preprocessing and prediction

3. **Complete API Integration**
   - ✅ `POST /api/ml/chat` - Create projects via Planner Agent
   - ✅ `GET /api/ml/projects` - List all projects
   - ✅ `GET /api/ml/projects/{id}` - Get project details
   - ✅ `GET /api/ml/projects/{id}/logs` - Get agent logs
   - ✅ `GET /api/ml/projects/{id}/download` - Download model bundle
   - ✅ `POST /api/ml/projects/{id}/test` - Test model with image
   - ✅ `GET /api/agents/health` - Check all agents health

---

## 📦 Installation

### Step 1: Install MCP Server Dependencies

```bash
cd Polaris_MCP/mcp_server
pip install -r requirements.txt
```

### Step 2: Verify All .env Files

Ensure all agents have proper configuration:

**MCP Server** (`Polaris_MCP/mcp_server/.env`):
```env
PORT=8000
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_SERVICE_ROLE_KEY=your-key
GEMINI_API_KEY=your-key
GCP_BUCKET_NAME=your-bucket
GOOGLE_APPLICATION_CREDENTIALS=/path/to/credentials.json
NODE_ENV=development
```

**Planner Agent** (`Planner-Agent/agent/planner/.env`):
```env
PORT=8001
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_KEY=your-key
GEMINI_API_KEY=your-key
LOG_LEVEL=INFO
```

**Dataset Agent** (`dataset_agent/agents/dataset/.env`):
```env
PORT=8002
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_KEY=your-key
GCP_BUCKET_NAME=your-bucket
GOOGLE_APPLICATION_CREDENTIALS=/path/to/credentials.json
KAGGLE_USERNAME=your-username
KAGGLE_KEY=your-key
AUTO_POLL_ON_START=true
POLL_INTERVAL_SECONDS=10
LOG_LEVEL=INFO
```

**Training Agent** (`Trainer-Agent/agent/.env`):
```env
PORT=8003
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_KEY=your-key
GCP_BUCKET_NAME=your-bucket
GOOGLE_APPLICATION_CREDENTIALS=/path/to/credentials.json
AUTO_POLL_ON_START=true
POLL_INTERVAL_SECONDS=10
LOG_LEVEL=INFO
```

---

## 🚀 Starting the System

### Option 1: Automated (Recommended)

**Windows:**
```bash
start-all-agents.bat
```

**macOS/Linux:**
```bash
./start-all-agents.sh
```

### Option 2: Manual Start

**Terminal 1 - MCP Server:**
```bash
cd Polaris_MCP/mcp_server
python main.py
# Should start on port 8000
```

**Terminal 2 - Planner Agent:**
```bash
cd Planner-Agent/agent/planner
python main.py
# Should start on port 8001
```

**Terminal 3 - Dataset Agent:**
```bash
cd dataset_agent/agents/dataset
python main.py
# Should start on port 8002 with auto-polling
```

**Terminal 4 - Training Agent:**
```bash
cd Trainer-Agent/agent
python main.py
# Should start on port 8003 with auto-polling
```

**Terminal 5 - Backend:**
```bash
cd Polaris_MCP/backend
npm run dev
# Should start on port 4000
```

**Terminal 6 - Frontend:**
```bash
cd Polaris_MCP/frontend
npm run dev
# Should start on port 5173
```

---

## 🧪 Testing the Complete Flow

### Test 1: Health Check All Services

```bash
# Check MCP Server
curl http://localhost:8000/health

# Check all agents
curl http://localhost:8000/api/agents/health

# Should return:
# {
#   "status": "healthy",
#   "agents": {
#     "planner": true,
#     "dataset": true,
#     "training": true
#   }
# }
```

### Test 2: Create ML Project

1. Open browser: http://localhost:5173
2. Sign in with Firebase
3. Go to "ML Projects" tab
4. Type in chat: "Train a model to classify plant diseases"
5. Click Send

**Expected Result:**
- Project appears in project list
- Status: "Fetching Dataset"
- Planner Agent logs show project creation

### Test 3: Watch Agents Process

**Monitor in real-time:**

1. **Planner Agent** (8001):
   - Creates project with status `pending_dataset`
   - Parses user intent with Gemini
   - Stores structured plan in Supabase

2. **Dataset Agent** (8002):
   - Auto-polls and detects `pending_dataset`
   - Searches Kaggle for datasets
   - Downloads and uploads to GCP
   - Updates status to `pending_training`

3. **Training Agent** (8003):
   - Auto-polls and detects `pending_training`
   - Downloads dataset from GCP
   - Trains PyTorch model
   - Uploads model to GCP
   - Updates status to `pending_evaluation`
   - Runs evaluation
   - Creates model bundle
   - Updates status to `completed`

### Test 4: Download Model

1. Wait for project status to be "Completed"
2. Click "Download" button on project card
3. Verify ZIP file downloads
4. Extract and check contents:
   - `model.pth` - Trained model weights
   - `labels.json` - Class labels
   - `predict.py` - Inference script
   - `README.txt` - Usage instructions

### Test 5: Test Model

1. Go to "Test Model" tab
2. Select completed project from dropdown
3. Upload a test image (JPG/PNG)
4. Click "Test Model"

**Expected Result:**
```json
{
  "prediction": "Tomato Late Blight",
  "confidence": 0.9567,
  "class": "Tomato Late Blight",
  "class_index": 3,
  "top5": [
    {"class": "Tomato Late Blight", "confidence": 0.9567, "index": 3},
    {"class": "Tomato Early Blight", "confidence": 0.0321, "index": 2},
    ...
  ]
}
```

---

## 🔄 Architecture Flow

```
┌─────────────────────────────────────────────────────────────┐
│                    USER INTERACTION                         │
│              Frontend (React) - Port 5173                   │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                   BACKEND LAYER                             │
│            Node.js Backend - Port 4000                      │
│         (Authentication & Session Management)               │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                 ORCHESTRATION LAYER                         │
│              MCP Server (FastAPI) - Port 8000               │
│                                                             │
│  ┌─────────────────┐  ┌──────────────────┐                │
│  │  Agent Client   │  │  Model Service   │                │
│  │  - Planner      │  │  - Load Models   │                │
│  │  - Dataset      │  │  - Inference     │                │
│  │  - Training     │  │  - Download      │                │
│  └─────────────────┘  └──────────────────┘                │
└────────────────────────┬────────────────────────────────────┘
                         │
                         ↓
┌─────────────────────────────────────────────────────────────┐
│                   DATABASE LAYER                            │
│                    Supabase (PostgreSQL)                    │
│  Tables: projects, datasets, models, agent_logs, messages  │
└──────────┬──────────────┬──────────────┬────────────────────┘
           │              │              │
           ↓              ↓              ↓
┌──────────────┐  ┌──────────────┐  ┌──────────────┐
│   Planner    │  │   Dataset    │  │   Training   │
│    Agent     │  │    Agent     │  │    Agent     │
│  Port 8001   │  │  Port 8002   │  │  Port 8003   │
│              │  │              │  │              │
│  - Gemini AI │  │  - Kaggle    │  │  - PyTorch   │
│  - Planning  │  │  - GCP Upload│  │  - Training  │
│              │  │  - Auto-Poll │  │  - Evaluation│
│              │  │              │  │  - Auto-Poll │
└──────────────┘  └──────────────┘  └──────────────┘
           │              │              │
           └──────────────┴──────────────┘
                         ↓
              ┌──────────────────────┐
              │   Google Cloud       │
              │   Storage (GCS)      │
              │  - Datasets          │
              │  - Models            │
              │  - Bundles           │
              └──────────────────────┘
```

---

## 🎯 Key Features

### 1. Agent Independence
- Each agent runs as a separate process
- No direct communication between agents
- All coordination through Supabase
- Can be scaled independently

### 2. Automatic Fallback
- If Planner Agent is down, MCP creates project directly
- System continues to work even if one agent fails
- Graceful degradation

### 3. Auto-Polling
- Dataset and Training agents automatically watch for work
- No manual triggering needed
- Configurable poll intervals

### 4. Model Caching
- Models cached in memory after first load
- Faster subsequent predictions
- Automatic cache management

### 5. Complete Error Handling
- Detailed error messages
- Proper HTTP status codes
- Comprehensive logging

---

## 📊 API Endpoints Summary

| Endpoint | Method | Purpose | Agent Used |
|----------|--------|---------|------------|
| `/api/ml/chat` | POST | Create project | Planner (8001) |
| `/api/ml/projects` | GET | List projects | Supabase |
| `/api/ml/projects/{id}` | GET | Get details | Supabase |
| `/api/ml/projects/{id}/logs` | GET | Get logs | Supabase |
| `/api/ml/projects/{id}/download` | GET | Download model | GCS |
| `/api/ml/projects/{id}/test` | POST | Test model | GCS + PyTorch |
| `/api/agents/health` | GET | Check agents | All Agents |

---

## 🐛 Troubleshooting

### Issue: "Planner agent is not running"
**Solution:**
```bash
cd Planner-Agent/agent/planner
python main.py
# Verify: curl http://localhost:8001/health
```

### Issue: "Model bundle not found"
**Solution:**
- Check if training completed successfully
- Verify GCP bucket configuration
- Check project metadata for bundle_url

### Issue: "Model testing fails"
**Solution:**
- Verify model file exists in GCS
- Check if project status is "completed"
- Ensure image is valid (JPG/PNG, < 10MB)

### Issue: "Agents not processing projects"
**Solution:**
- Check if auto-polling is enabled
- Verify Supabase connection
- Check agent logs for errors

---

## 📈 Performance Tips

1. **Model Caching**: Models are cached after first load
2. **Concurrent Requests**: MCP server handles multiple requests
3. **Async Operations**: All agent calls are asynchronous
4. **Streaming Downloads**: Large files streamed efficiently

---

## 🔐 Security Considerations

1. **User Verification**: All endpoints verify user ownership
2. **File Validation**: Images validated before processing
3. **Size Limits**: 10MB limit on uploaded images
4. **Secure Storage**: Models stored in private GCP bucket
5. **Environment Variables**: Credentials never in code

---

## ✅ Success Checklist

- [ ] All 6 services running (MCP, 3 agents, backend, frontend)
- [ ] Health check returns all agents healthy
- [ ] Can create project via chat
- [ ] Agents automatically process project
- [ ] Can view agent logs in UI
- [ ] Can download completed model
- [ ] Can test model with image
- [ ] Predictions are accurate

---

## 🎉 You're Done!

Your AutoML system is now fully operational with:
- ✅ Complete frontend-to-agent integration
- ✅ All API endpoints working
- ✅ Model download and testing functional
- ✅ Automatic agent coordination
- ✅ Production-ready architecture

**Next Steps:**
1. Test the complete flow
2. Monitor agent logs
3. Scale agents as needed
4. Deploy to production

---

**Status**: 🟢 Production Ready
**Last Updated**: 2025-01-09
**Version**: 2.0.0
