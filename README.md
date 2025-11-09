# 🤖 AutoML Multi-Agent System

A complete AutoML platform with independent AI agents for automated machine learning workflows. Built with FastAPI, PyTorch, React, and Supabase.

## 🎯 System Status

✅ **All agents configured and operational**  
✅ **No port conflicts - All services on unique ports**  
✅ **Independent agent operation with auto-polling**  
✅ **Complete frontend-backend-agent integration**  
✅ **Database schema fully implemented**  
✅ **Model download and testing functional**  
✅ **Production-ready architecture**

## 📊 Architecture

```
User → Frontend (5173) → Backend (4000) → MCP Server (8000)
                                              ↓
                                          Supabase
                                              ↓
                    ┌─────────────────────────┼─────────────────────────┐
                    ↓                         ↓                         ↓
            Planner (8001)            Dataset (8002)            Training (8003)
                    ↓                         ↓                         ↓
                    └─────────────────────────┴─────────────────────────┘
                                              ↓
                                    Google Cloud Storage
```

## 🚀 Quick Start

### Option 1: Automated (Recommended)

**Windows:**
```bash
start-all-agents.bat
```

**macOS/Linux:**
```bash
./start-all-agents.sh
```

### Option 2: Docker Compose

```bash
# Configure environment
cp .env.docker.example .env
# Edit .env with your credentials

# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop all services
docker-compose down
```

### Option 3: Manual Start

See [QUICK_START.md](QUICK_START.md) for detailed instructions.

## 🔍 Verify Setup

```bash
# Windows
verify-setup.bat

# macOS/Linux
./verify-setup.sh
```

## 🌐 Service URLs

| Service | URL | Port |
|---------|-----|------|
| Frontend | http://localhost:5173 | 5173 |
| Backend | http://localhost:4000 | 4000 |
| MCP Server | http://localhost:8000 | 8000 |
| Planner Agent | http://localhost:8001 | 8001 |
| Dataset Agent | http://localhost:8002 | 8002 |
| Training Agent | http://localhost:8003 | 8003 |

## 🎮 Features

- **🧠 Planner Agent**: AI-powered project planning with Gemini
- **📦 Dataset Agent**: Automated dataset discovery from Kaggle
- **⚙️ Training Agent**: PyTorch model training with auto-polling
- **📊 Evaluation**: Automatic model evaluation and metrics
- **🎨 Modern UI**: React-based dashboard with real-time updates
- **🔐 Authentication**: Firebase auth (Google, Email, Phone)
- **☁️ Cloud Storage**: GCP bucket integration
- **📈 Monitoring**: Agent logs and status tracking

## 📚 Documentation

### Quick Start
| Document | Description |
|----------|-------------|
| [README_PORTS.md](README_PORTS.md) | Quick port reference |
| [QUICK_START.md](QUICK_START.md) | Detailed setup guide |
| [DEPLOYMENT_COMPLETE.md](DEPLOYMENT_COMPLETE.md) | Complete deployment guide |

### Configuration
| Document | Description |
|----------|-------------|
| [AGENT_PORTS_CONFIGURATION.md](AGENT_PORTS_CONFIGURATION.md) | Complete port configuration |
| [DATABASE_SETUP.md](DATABASE_SETUP.md) | Database schema and setup |
| [schema.sql](schema.sql) | Complete SQL schema |

### Architecture
| Document | Description |
|----------|-------------|
| [SYSTEM_OVERVIEW.md](SYSTEM_OVERVIEW.md) | System architecture overview |
| [CHANGES_SUMMARY.md](CHANGES_SUMMARY.md) | Recent changes and fixes |
| [MISSING_IMPLEMENTATIONS.md](MISSING_IMPLEMENTATIONS.md) | Implementation analysis |
| [IMPLEMENTATION_GUIDE.md](IMPLEMENTATION_GUIDE.md) | Step-by-step implementation |

## 🔧 Configuration

### Database Setup

1. **Create Supabase Project** at [supabase.io](https://supabase.io)
2. **Run Schema**: Copy `schema.sql` to Supabase SQL Editor and execute
3. **Get Credentials**: Copy Project URL and Service Role Key

See [DATABASE_SETUP.md](DATABASE_SETUP.md) for detailed instructions.

### Required Credentials

1. **Supabase**: Database URL + Service Role Key
2. **Gemini API**: Google AI API key
3. **Google Cloud**: Service account JSON for storage
4. **Kaggle**: Username + API key for datasets
5. **Firebase**: Project credentials for authentication

### Environment Files

Each service needs its own `.env` file (examples provided as `.env.example`):

```
Planner-Agent/agent/planner/.env          → PORT=8001
dataset_agent/agents/dataset/.env         → PORT=8002
Trainer-Agent/agent/.env                  → PORT=8003
Polaris_MCP/mcp_server/.env              → PORT=8000
Polaris_MCP/backend/.env                 → PORT=4000
Polaris_MCP/frontend/.env                → VITE_API_BASE_URL
```

## 🧪 Testing

### Health Checks

```bash
curl http://localhost:8000/health  # MCP Server
curl http://localhost:8001/health  # Planner Agent
curl http://localhost:8002/health  # Dataset Agent
curl http://localhost:8003/health  # Training Agent
```

### Complete Flow Test

1. Open http://localhost:5173
2. Sign in with Firebase
3. Navigate to ML Projects
4. Create project: "Train a model to classify plant diseases"
5. Watch agents process automatically:
   - Planner creates project plan
   - Dataset agent downloads dataset
   - Training agent trains model
   - Evaluation completes with metrics

## 🏗️ Project Structure

```
Multi-Agent/
├── Polaris_MCP/
│   ├── frontend/          # React frontend (5173)
│   ├── backend/           # Node.js backend (4000)
│   └── mcp_server/        # MCP orchestration (8000)
├── Planner-Agent/
│   └── agent/planner/     # Planner agent (8001)
├── dataset_agent/
│   └── agents/dataset/    # Dataset agent (8002)
├── Trainer-Agent/
│   └── agent/             # Training + Evaluation (8003)
├── docker-compose.yml     # Docker orchestration
├── start-all-agents.sh    # Startup script (Unix)
├── start-all-agents.bat   # Startup script (Windows)
├── verify-setup.sh        # Verification script (Unix)
├── verify-setup.bat       # Verification script (Windows)
└── README.md              # This file
```

## 🔄 Agent Workflow

```
1. User creates project → Planner Agent
   ↓
2. Status: pending_dataset → Dataset Agent (auto-polls)
   ↓
3. Status: pending_training → Training Agent (auto-polls)
   ↓
4. Status: pending_evaluation → Training Agent (evaluation)
   ↓
5. Status: completed → Results shown to user
```

## 🛠️ Technology Stack

### Frontend
- React + Vite
- Firebase Authentication
- Tailwind CSS

### Backend
- Node.js + Express
- Firebase Admin SDK
- Cookie-based sessions

### MCP Server
- FastAPI
- Gemini AI
- Supabase client

### Agents
- FastAPI
- PyTorch + Torchvision
- Kaggle API
- Google Cloud Storage
- Supabase client

### Database
- Supabase (PostgreSQL)

### Storage
- Google Cloud Storage

## 🔐 Security

- HttpOnly cookies for sessions
- Service role keys for backend
- Environment-based configuration
- No credentials in code
- Secure file uploads
- Row-level security in Supabase

## 📈 Performance

- **Planner**: ~2-5 seconds
- **Dataset**: ~1-10 minutes (depends on size)
- **Training**: ~10-60 minutes (depends on dataset)
- **Evaluation**: ~2-5 minutes

## 🐛 Troubleshooting

### Port Conflicts
```bash
# macOS/Linux
lsof -ti:8001 | xargs kill -9

# Windows
netstat -ano | findstr :8001
taskkill /PID <PID> /F
```

### Services Not Starting
- Check Python version (need 3.10+)
- Install dependencies: `pip install -r requirements.txt`
- Verify .env files exist
- Check logs for errors

### Database Connection Issues
- Verify Supabase URL and keys
- Check if tables are created
- Test connection manually

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📝 License

MIT License - See LICENSE file for details

## 🙏 Acknowledgments

- Google Gemini for AI capabilities
- Kaggle for dataset access
- Supabase for database
- PyTorch for ML framework
- Firebase for authentication

## 📞 Support

For issues or questions:
1. Check documentation files
2. Review agent logs
3. Verify configuration
4. Test health endpoints
5. Check Supabase tables

---

**Built with ❤️ by the AutoML Team**

**Status**: ✅ Production Ready | **Version**: 1.0.0 | **Last Updated**: 2025-01-09
