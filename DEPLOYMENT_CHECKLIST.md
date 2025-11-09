# ✅ Deployment Checklist

Use this checklist to ensure everything is properly set up and working.

---

## 📋 Pre-Deployment

### Database Setup
- [ ] Supabase project created
- [ ] `schema.sql` executed successfully
- [ ] All 8 tables created (users, projects, datasets, models, agent_logs, messages, conversations, embeddings)
- [ ] Indexes created
- [ ] RLS policies enabled
- [ ] Supabase URL and Service Role Key copied

### Environment Configuration
- [ ] `Polaris_MCP/mcp_server/.env` configured
- [ ] `Planner-Agent/agent/planner/.env` configured
- [ ] `dataset_agent/agents/dataset/.env` configured
- [ ] `Trainer-Agent/agent/.env` configured
- [ ] `Polaris_MCP/backend/.env` configured
- [ ] `Polaris_MCP/frontend/.env` configured

### Dependencies Installed
- [ ] MCP Server: `pip install -r requirements.txt`
- [ ] Planner Agent: `pip install -r requirements.txt`
- [ ] Dataset Agent: `pip install -r requirements.txt`
- [ ] Training Agent: `pip install -r requirements.txt`
- [ ] Backend: `npm install`
- [ ] Frontend: `npm install`

---

## 🚀 Deployment

### Start Services
- [ ] MCP Server started on port 8000
- [ ] Planner Agent started on port 8001
- [ ] Dataset Agent started on port 8002
- [ ] Training Agent started on port 8003
- [ ] Backend started on port 4000
- [ ] Frontend started on port 5173

### Health Checks
- [ ] `curl http://localhost:8000/health` returns OK
- [ ] `curl http://localhost:8001/health` returns OK
- [ ] `curl http://localhost:8002/health` returns OK
- [ ] `curl http://localhost:8003/health` returns OK
- [ ] `curl http://localhost:8000/api/agents/health` shows all agents healthy

---

## 🧪 Testing

### Basic Functionality
- [ ] Frontend loads at http://localhost:5173
- [ ] Can sign in with Firebase
- [ ] Can access ML Projects tab
- [ ] Can access Test Model tab

### Project Creation
- [ ] Can type message in ML chat
- [ ] Project appears in project list
- [ ] Project has status "Fetching Dataset"
- [ ] Can view project details
- [ ] Can see agent logs

### Agent Processing
- [ ] Planner Agent creates project
- [ ] Dataset Agent auto-detects and processes
- [ ] Training Agent auto-detects and trains
- [ ] Status updates automatically
- [ ] Logs appear in real-time

### Model Operations
- [ ] Can download completed model
- [ ] ZIP file contains all files (model.pth, labels.json, predict.py, README.txt)
- [ ] Can select model in Test Model tab
- [ ] Can upload image
- [ ] Prediction returns with confidence score

---

## 🔍 Verification

### Database
- [ ] Projects table has data
- [ ] Datasets table has data
- [ ] Models table has data
- [ ] Agent_logs table has data
- [ ] All foreign keys working

### Logs
- [ ] MCP Server logs show requests
- [ ] Planner Agent logs show project creation
- [ ] Dataset Agent logs show downloads
- [ ] Training Agent logs show training progress
- [ ] No error messages in logs

### Performance
- [ ] Project creation < 5 seconds
- [ ] Model testing < 3 seconds
- [ ] Model download streams properly
- [ ] No memory leaks
- [ ] CPU usage reasonable

---

## 🔐 Security

- [ ] RLS enabled in Supabase
- [ ] Firebase authentication working
- [ ] Users can only see own projects
- [ ] Environment variables not in code
- [ ] GCP credentials secure
- [ ] Kaggle credentials secure

---

## 📊 Monitoring

- [ ] Can view agent health status
- [ ] Can see project status changes
- [ ] Can view agent logs in UI
- [ ] Can query Supabase tables
- [ ] Error handling works

---

## 🎯 Final Checks

- [ ] Complete end-to-end flow works
- [ ] All features functional
- [ ] No console errors
- [ ] Documentation complete
- [ ] Ready for production

---

## ✅ Sign-Off

- [ ] All checklist items completed
- [ ] System tested thoroughly
- [ ] Documentation reviewed
- [ ] Ready to deploy

**Deployment Date**: _______________  
**Deployed By**: _______________  
**Status**: _______________

---

## 🆘 If Something Fails

1. Check logs in all terminals
2. Verify environment variables
3. Check Supabase connection
4. Run `verify-setup.sh`
5. Review documentation
6. Check port conflicts

---

**Use this checklist every time you deploy!**
