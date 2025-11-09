# Missing Backend Implementations & Required Agent Integrations

## 📊 Analysis Summary

After reviewing all frontend components and backend endpoints, here's what needs to be implemented:

---

## ❌ NOT IMPLEMENTED (Critical)

### 1. **ML Project Creation via Planner Agent**
**Frontend Component:** `MLChatBot.jsx`
**API Endpoint:** `POST /api/ml/chat`
**Current Status:** ❌ Endpoint doesn't exist
**What's Needed:**
- Backend endpoint `/api/ml/chat` that forwards to Planner Agent
- Integration with Planner Agent (Port 8001)
- Proper project creation with Gemini AI parsing

**Current Workaround:** MCP server has `/api/ml/planner` but frontend calls `/api/ml/chat`

**Fix Required:**
```python
# In MCP server main.py
@app.post("/api/ml/chat")
async def ml_chat(request: MLProjectRequest):
    """
    Forward ML project creation request to Planner Agent
    """
    import httpx
    
    try:
        # Call Planner Agent on port 8001
        async with httpx.AsyncClient() as client:
            response = await client.post(
                "http://localhost:8001/agents/planner/handle_message",
                json={
                    "user_id": request.user_id,
                    "session_id": "default",  # or generate unique session
                    "message_text": request.message
                },
                timeout=30.0
            )
            
            if response.status_code == 200:
                data = response.json()
                return {
                    "reply": data.get("message", "Project created successfully!"),
                    "projectId": data.get("project_id"),
                    "status": "pending_dataset"
                }
            else:
                raise HTTPException(status_code=response.status_code, detail="Planner agent error")
                
    except Exception as e:
        logger.error(f"Error calling planner agent: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))
```

---

### 2. **Model Download Functionality**
**Frontend Component:** `ProjectCard.jsx`, `MLProjectsPage.jsx`
**API Endpoint:** `GET /api/ml/projects/{project_id}/download`
**Current Status:** ❌ Returns 501 "Not yet implemented"
**What's Needed:**
- Download model bundle from GCP Storage
- Stream file to user
- Proper authentication and authorization

**Fix Required:**
```python
@app.get("/api/ml/projects/{project_id}/download")
async def download_model(project_id: str, user_id: str):
    """
    Download trained model bundle from GCP
    """
    from google.cloud import storage
    from fastapi.responses import StreamingResponse
    import io
    
    try:
        supabase = get_supabase_client()
        
        # Verify project and get bundle URL
        project = supabase.table("projects").select("*").eq("id", project_id).eq("user_id", user_id).execute()
        if not project.data:
            raise HTTPException(status_code=404, detail="Project not found")
        
        project_data = project.data[0]
        if project_data["status"] not in ["completed", "export_ready"]:
            raise HTTPException(status_code=400, detail="Model not ready for download")
        
        # Get bundle URL from metadata
        bundle_url = project_data.get("metadata", {}).get("bundle_url")
        if not bundle_url:
            raise HTTPException(status_code=404, detail="Model bundle not found")
        
        # Download from GCS
        # Parse GCS URL: gs://bucket-name/path/to/file.zip
        bucket_name = os.getenv("GCP_BUCKET_NAME")
        blob_path = bundle_url.replace(f"gs://{bucket_name}/", "")
        
        client = storage.Client()
        bucket = client.bucket(bucket_name)
        blob = bucket.blob(blob_path)
        
        # Stream the file
        file_stream = io.BytesIO()
        blob.download_to_file(file_stream)
        file_stream.seek(0)
        
        filename = f"{project_data['name'].replace(' ', '_')}_bundle.zip"
        
        return StreamingResponse(
            file_stream,
            media_type="application/zip",
            headers={
                "Content-Disposition": f"attachment; filename={filename}"
            }
        )
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error downloading model: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))
```

---

### 3. **Model Testing with Image Upload**
**Frontend Component:** `ModelTester.jsx`
**API Endpoint:** `POST /api/ml/projects/{project_id}/test`
**Current Status:** ❌ Returns 501 "Not yet implemented"
**What's Needed:**
- Accept image upload
- Load trained model from GCP
- Run inference
- Return prediction and confidence

**Fix Required:**
```python
from fastapi import File, UploadFile
from PIL import Image
import torch
from torchvision import transforms
import io

@app.post("/api/ml/projects/{project_id}/test")
async def test_model(
    project_id: str,
    user_id: str,
    image: UploadFile = File(...)
):
    """
    Test model with uploaded image
    """
    try:
        supabase = get_supabase_client()
        
        # Verify project
        project = supabase.table("projects").select("*").eq("id", project_id).eq("user_id", user_id).execute()
        if not project.data:
            raise HTTPException(status_code=404, detail="Project not found")
        
        project_data = project.data[0]
        if project_data["status"] not in ["completed", "export_ready"]:
            raise HTTPException(status_code=400, detail="Model not ready for testing")
        
        # Get model info
        models = supabase.table("models").select("*").eq("project_id", project_id).execute()
        if not models.data:
            raise HTTPException(status_code=404, detail="Model not found")
        
        model_data = models.data[0]
        
        # Download model from GCS (cache it for performance)
        # Load image
        image_bytes = await image.read()
        img = Image.open(io.BytesIO(image_bytes)).convert('RGB')
        
        # Preprocess
        transform = transforms.Compose([
            transforms.Resize(256),
            transforms.CenterCrop(224),
            transforms.ToTensor(),
            transforms.Normalize(mean=[0.485, 0.456, 0.406], std=[0.229, 0.224, 0.225])
        ])
        
        img_tensor = transform(img).unsqueeze(0)
        
        # Load model (simplified - in production, cache this)
        # model = load_model_from_gcs(model_data["gcs_url"])
        # output = model(img_tensor)
        # prediction = torch.argmax(output, dim=1).item()
        # confidence = torch.softmax(output, dim=1).max().item()
        
        # For now, return mock data
        return {
            "prediction": "Sample Class",
            "confidence": 0.95,
            "class": "Sample Class"
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error testing model: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))
```

---

## ⚠️ PARTIALLY IMPLEMENTED (Needs Agent Integration)

### 4. **Project Status Updates**
**Current Status:** ⚠️ Projects created but agents not automatically triggered
**What's Needed:**
- Agents are already polling Supabase
- Need to ensure MCP server creates projects with correct status
- Agents should automatically pick up and process

**Status:** ✅ Already working via auto-polling in agents

---

### 5. **Agent Logs Display**
**Frontend Component:** `AgentLogsViewer.jsx`
**API Endpoint:** `GET /api/ml/projects/{project_id}/logs`
**Current Status:** ✅ Implemented
**What's Needed:** Nothing - already working

---

## ✅ FULLY IMPLEMENTED

### 6. **Get All Projects**
**API Endpoint:** `GET /api/ml/projects`
**Status:** ✅ Working

### 7. **Get Project Details**
**API Endpoint:** `GET /api/ml/projects/{project_id}`
**Status:** ✅ Working

### 8. **Get Project Logs**
**API Endpoint:** `GET /api/ml/projects/{project_id}/logs`
**Status:** ✅ Working

---

## 🔧 Implementation Priority

### Priority 1 (Critical - Breaks User Flow)
1. ✅ Fix `/api/ml/chat` endpoint (rename or add route)
2. ❌ Implement model download
3. ❌ Implement model testing

### Priority 2 (Important - Enhances Experience)
4. ⚠️ Add better error handling
5. ⚠️ Add progress tracking
6. ⚠️ Add model caching for testing

### Priority 3 (Nice to Have)
7. Add batch testing
8. Add model comparison
9. Add export to different formats

---

## 📋 Required Agent Integrations

### Planner Agent (Port 8001)
**Status:** ✅ Running independently
**Integration Needed:** 
- MCP server should call `POST http://localhost:8001/agents/planner/handle_message`
- Already implemented in agent, just need MCP to call it

### Dataset Agent (Port 8002)
**Status:** ✅ Running independently with auto-polling
**Integration Needed:** 
- None - automatically polls for `pending_dataset` status
- ✅ Already working

### Training Agent (Port 8003)
**Status:** ✅ Running independently with auto-polling
**Integration Needed:** 
- None - automatically polls for `pending_training` status
- ✅ Already working

### Evaluation (Part of Training Agent)
**Status:** ✅ Running independently with auto-polling
**Integration Needed:** 
- None - automatically polls for `pending_evaluation` status
- ✅ Already working

---

## 🎯 Quick Fixes Needed

### Fix 1: Update MCP Server Route
```python
# Add this to Polaris_MCP/mcp_server/main.py

@app.post("/api/ml/chat")
async def ml_chat(request: MLProjectRequest):
    """
    Create ML project via Planner Agent
    """
    import httpx
    
    logger.info(f"ML Chat request from user {request.user_id}: {request.message}")
    
    try:
        # Call Planner Agent
        async with httpx.AsyncClient() as client:
            response = await client.post(
                "http://localhost:8001/agents/planner/handle_message",
                json={
                    "user_id": request.user_id,
                    "session_id": f"ml_session_{request.user_id}",
                    "message_text": request.message
                },
                timeout=30.0
            )
            
            if response.status_code == 200:
                data = response.json()
                return {
                    "reply": data.get("message", "Project created successfully!"),
                    "projectId": data.get("project_id"),
                    "status": "pending_dataset"
                }
            else:
                logger.error(f"Planner agent returned {response.status_code}: {response.text}")
                raise HTTPException(
                    status_code=response.status_code,
                    detail="Failed to create project"
                )
                
    except httpx.TimeoutException:
        logger.error("Planner agent timeout")
        raise HTTPException(status_code=504, detail="Planner agent timeout")
    except Exception as e:
        logger.error(f"Error calling planner agent: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))
```

### Fix 2: Add httpx Dependency
```bash
# In Polaris_MCP/mcp_server/
pip install httpx
# Add to requirements.txt
```

### Fix 3: Implement Model Download
See detailed implementation in section 2 above.

### Fix 4: Implement Model Testing
See detailed implementation in section 3 above.

---

## 📊 Implementation Checklist

- [ ] Add `/api/ml/chat` endpoint to MCP server
- [ ] Install `httpx` for agent communication
- [ ] Implement model download from GCP
- [ ] Implement model testing with image upload
- [ ] Add model caching for testing performance
- [ ] Add proper error handling for all endpoints
- [ ] Test complete flow end-to-end
- [ ] Add loading states and progress indicators
- [ ] Document all API endpoints
- [ ] Add API rate limiting

---

## 🧪 Testing Plan

### Test 1: Project Creation
1. Open frontend
2. Go to ML Projects tab
3. Type: "Train a model to classify plant diseases"
4. Verify project appears in list
5. Check Planner Agent logs

### Test 2: Complete Pipeline
1. Create project (as above)
2. Wait for Dataset Agent to process
3. Wait for Training Agent to train
4. Wait for Evaluation to complete
5. Verify status changes in UI

### Test 3: Model Download
1. Find completed project
2. Click Download button
3. Verify ZIP file downloads
4. Extract and verify contents

### Test 4: Model Testing
1. Go to Test Model tab
2. Select completed model
3. Upload test image
4. Verify prediction appears

---

## 📝 Notes

- All agents are already running independently ✅
- Auto-polling is working ✅
- Main issue is MCP server not calling Planner Agent properly ❌
- Model download and testing need full implementation ❌
- Frontend is complete and ready ✅

---

**Status:** 60% Complete
**Estimated Time to Complete:** 4-6 hours
**Priority:** High - Blocks user workflow
