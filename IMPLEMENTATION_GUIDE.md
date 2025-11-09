# Implementation Guide - Complete Backend Integration

## 🎯 Goal
Connect all frontend components to working backend endpoints and agent services.

---

## 📋 Step-by-Step Implementation

### Step 1: Install Required Dependencies

```bash
cd Polaris_MCP/mcp_server
pip install httpx google-cloud-storage pillow
```

Add to `requirements.txt`:
```
httpx==0.25.0
google-cloud-storage==2.10.0
pillow==10.1.0
```

---

### Step 2: Update MCP Server with Agent Integration

Create a new file `Polaris_MCP/mcp_server/agent_client.py`:

```python
"""
Agent Client - Handles communication with all agents
"""
import httpx
import logging
from typing import Dict, Any

logger = logging.getLogger(__name__)

class AgentClient:
    def __init__(self):
        self.planner_url = "http://localhost:8001"
        self.dataset_url = "http://localhost:8002"
        self.training_url = "http://localhost:8003"
        self.timeout = 30.0
    
    async def create_project_with_planner(
        self,
        user_id: str,
        message: str
    ) -> Dict[str, Any]:
        """
        Call Planner Agent to create ML project
        """
        try:
            async with httpx.AsyncClient() as client:
                response = await client.post(
                    f"{self.planner_url}/agents/planner/handle_message",
                    json={
                        "user_id": user_id,
                        "session_id": f"ml_session_{user_id}",
                        "message_text": message
                    },
                    timeout=self.timeout
                )
                
                if response.status_code == 200:
                    return response.json()
                else:
                    logger.error(f"Planner agent error: {response.status_code} - {response.text}")
                    raise Exception(f"Planner agent returned {response.status_code}")
                    
        except httpx.TimeoutException:
            logger.error("Planner agent timeout")
            raise Exception("Planner agent timeout")
        except Exception as e:
            logger.error(f"Error calling planner agent: {str(e)}")
            raise
    
    async def check_agent_health(self, agent_name: str) -> bool:
        """
        Check if an agent is healthy
        """
        urls = {
            "planner": f"{self.planner_url}/health",
            "dataset": f"{self.dataset_url}/health",
            "training": f"{self.training_url}/health"
        }
        
        try:
            async with httpx.AsyncClient() as client:
                response = await client.get(urls[agent_name], timeout=5.0)
                return response.status_code == 200
        except:
            return False

# Global instance
agent_client = AgentClient()
```

---

### Step 3: Update MCP Server Main File

Add these imports to `Polaris_MCP/mcp_server/main.py`:

```python
from fastapi import File, UploadFile
from fastapi.responses import StreamingResponse
from google.cloud import storage
from PIL import Image
import torch
from torchvision import transforms
import io
import os
from agent_client import agent_client
```

Replace the `/api/ml/planner` endpoint with `/api/ml/chat`:

```python
@app.post("/api/ml/chat")
async def ml_chat(request: MLProjectRequest):
    """
    Create ML project via Planner Agent
    """
    logger.info(f"ML Chat request from user {request.user_id}: {request.message}")
    
    try:
        # Check if Planner Agent is healthy
        is_healthy = await agent_client.check_agent_health("planner")
        if not is_healthy:
            logger.warning("Planner agent is not responding, using fallback")
            # Fallback: create project directly
            from supabase_client import get_supabase_client
            supabase = get_supabase_client()
            
            project_data = {
                "user_id": request.user_id,
                "name": f"ML Project - {request.message[:50]}",
                "task_type": "image_classification",
                "framework": "pytorch",
                "dataset_source": "kaggle",
                "search_keywords": ["dataset", "classification"],
                "status": "pending_dataset",
                "metadata": {
                    "user_message": request.message,
                    "created_via": "chat_fallback"
                }
            }
            
            result = supabase.table("projects").insert(project_data).execute()
            project_id = result.data[0]["id"] if result.data else None
            
            return {
                "reply": "✅ Project created! Agents will process it automatically.",
                "projectId": project_id,
                "status": "pending_dataset"
            }
        
        # Call Planner Agent
        result = await agent_client.create_project_with_planner(
            request.user_id,
            request.message
        )
        
        return {
            "reply": result.get("message", "Project created successfully!"),
            "projectId": result.get("project_id"),
            "status": "pending_dataset"
        }
        
    except Exception as e:
        logger.error(f"Error in ML Chat: {str(e)}")
        raise HTTPException(status_code=500, detail=str(e))
```

---

### Step 4: Implement Model Download

Replace the download endpoint in `Polaris_MCP/mcp_server/main.py`:

```python
@app.get("/api/ml/projects/{project_id}/download")
async def download_model(project_id: str, user_id: str):
    """
    Download trained model bundle from GCP
    """
    logger.info(f"Download request for project {project_id} by user {user_id}")
    
    try:
        from supabase_client import get_supabase_client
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
        bucket_name = os.getenv("GCP_BUCKET_NAME")
        if not bucket_name:
            raise HTTPException(status_code=500, detail="GCP bucket not configured")
        
        # Parse GCS URL: gs://bucket-name/path/to/file.zip
        blob_path = bundle_url.replace(f"gs://{bucket_name}/", "")
        
        client = storage.Client()
        bucket = client.bucket(bucket_name)
        blob = bucket.blob(blob_path)
        
        if not blob.exists():
            raise HTTPException(status_code=404, detail="Model bundle file not found in storage")
        
        # Stream the file
        file_stream = io.BytesIO()
        blob.download_to_file(file_stream)
        file_stream.seek(0)
        
        filename = f"{project_data['name'].replace(' ', '_')}_bundle.zip"
        
        logger.info(f"Streaming model bundle: {filename}")
        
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
        import traceback
        logger.error(f"Traceback: {traceback.format_exc()}")
        raise HTTPException(status_code=500, detail=str(e))
```

---

### Step 5: Implement Model Testing

Replace the test endpoint in `Polaris_MCP/mcp_server/main.py`:

```python
# Add this helper function at the top level
def load_model_from_gcs(gcs_url: str, num_classes: int, architecture: str = "resnet18"):
    """
    Load PyTorch model from GCS
    """
    from torchvision import models
    import tempfile
    
    # Download model to temp file
    bucket_name = os.getenv("GCP_BUCKET_NAME")
    blob_path = gcs_url.replace(f"gs://{bucket_name}/", "")
    
    client = storage.Client()
    bucket = client.bucket(bucket_name)
    blob = bucket.blob(blob_path)
    
    with tempfile.NamedTemporaryFile(delete=False, suffix=".pth") as tmp:
        blob.download_to_filename(tmp.name)
        
        # Load model
        if architecture == "resnet18":
            model = models.resnet18()
            model.fc = torch.nn.Linear(model.fc.in_features, num_classes)
        elif architecture == "resnet50":
            model = models.resnet50()
            model.fc = torch.nn.Linear(model.fc.in_features, num_classes)
        else:
            model = models.resnet18()
            model.fc = torch.nn.Linear(model.fc.in_features, num_classes)
        
        model.load_state_dict(torch.load(tmp.name, map_location='cpu'))
        model.eval()
        
        os.unlink(tmp.name)
        return model

@app.post("/api/ml/projects/{project_id}/test")
async def test_model(
    project_id: str,
    user_id: str = None,
    image: UploadFile = File(...)
):
    """
    Test model with uploaded image
    """
    logger.info(f"Test request for project {project_id}")
    
    try:
        from supabase_client import get_supabase_client
        supabase = get_supabase_client()
        
        # Get project
        project = supabase.table("projects").select("*").eq("id", project_id).execute()
        if not project.data:
            raise HTTPException(status_code=404, detail="Project not found")
        
        project_data = project.data[0]
        
        # Verify user owns project (if user_id provided)
        if user_id and project_data["user_id"] != user_id:
            raise HTTPException(status_code=403, detail="Access denied")
        
        if project_data["status"] not in ["completed", "export_ready"]:
            raise HTTPException(status_code=400, detail="Model not ready for testing")
        
        # Get model info
        models_result = supabase.table("models").select("*").eq("project_id", project_id).execute()
        if not models_result.data:
            raise HTTPException(status_code=404, detail="Model not found")
        
        model_data = models_result.data[0]
        
        # Get class labels from metadata
        metadata = project_data.get("metadata", {})
        evaluation_metrics = metadata.get("evaluation_metrics", {})
        
        # Try to get class names from evaluation metrics
        class_names = []
        if evaluation_metrics:
            for key in evaluation_metrics.keys():
                if key not in ["accuracy", "macro avg", "weighted avg"]:
                    class_names.append(key)
        
        num_classes = len(class_names) if class_names else 2
        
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
        
        # Load model
        architecture = metadata.get("preferred_model", "resnet18")
        model = load_model_from_gcs(model_data["gcs_url"], num_classes, architecture)
        
        # Run inference
        with torch.no_grad():
            output = model(img_tensor)
            probabilities = torch.nn.functional.softmax(output, dim=1)
            confidence, predicted = torch.max(probabilities, 1)
        
        predicted_idx = predicted.item()
        confidence_score = confidence.item()
        
        # Get class name
        if class_names and predicted_idx < len(class_names):
            predicted_class = class_names[predicted_idx]
        else:
            predicted_class = f"Class {predicted_idx}"
        
        logger.info(f"Prediction: {predicted_class} ({confidence_score:.2%})")
        
        return {
            "prediction": predicted_class,
            "confidence": confidence_score,
            "class": predicted_class,
            "class_index": predicted_idx
        }
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error testing model: {str(e)}")
        import traceback
        logger.error(f"Traceback: {traceback.format_exc()}")
        raise HTTPException(status_code=500, detail=str(e))
```

---

### Step 6: Update Requirements

Update `Polaris_MCP/mcp_server/requirements.txt`:

```txt
fastapi==0.104.1
uvicorn==0.24.0
pydantic==2.5.0
pydantic-settings==2.1.0
python-dotenv==1.0.0
supabase==2.0.3
google-generativeai==0.3.1
httpx==0.25.0
google-cloud-storage==2.10.0
pillow==10.1.0
torch==2.1.0
torchvision==0.16.0
```

---

### Step 7: Test the Implementation

```bash
# Terminal 1: Start MCP Server
cd Polaris_MCP/mcp_server
python main.py

# Terminal 2: Start Planner Agent
cd Planner-Agent/agent/planner
python main.py

# Terminal 3: Start Dataset Agent
cd dataset_agent/agents/dataset
python main.py

# Terminal 4: Start Training Agent
cd Trainer-Agent/agent
python main.py

# Terminal 5: Start Backend
cd Polaris_MCP/backend
npm run dev

# Terminal 6: Start Frontend
cd Polaris_MCP/frontend
npm run dev
```

---

## 🧪 Testing Checklist

- [ ] Create ML project via chat
- [ ] Verify project appears in list
- [ ] Wait for agents to process
- [ ] Check agent logs in UI
- [ ] Download completed model
- [ ] Test model with image upload
- [ ] Verify prediction results

---

## 🔧 Troubleshooting

### Issue: Planner Agent Not Responding
**Solution:** Check if agent is running on port 8001
```bash
curl http://localhost:8001/health
```

### Issue: Model Download Fails
**Solution:** Verify GCP credentials and bucket name
```bash
echo $GOOGLE_APPLICATION_CREDENTIALS
echo $GCP_BUCKET_NAME
```

### Issue: Model Testing Fails
**Solution:** Check if model file exists in GCS
- Verify bundle_url in project metadata
- Check GCS bucket for file

---

## 📊 Expected Flow

1. User types: "Train a model to classify plant diseases"
2. Frontend calls: `POST /api/ml/chat`
3. MCP Server calls: `POST http://localhost:8001/agents/planner/handle_message`
4. Planner Agent creates project with status `pending_dataset`
5. Dataset Agent (auto-polling) picks up project
6. Dataset Agent downloads dataset, uploads to GCS, updates status to `pending_training`
7. Training Agent (auto-polling) picks up project
8. Training Agent trains model, uploads to GCS, updates status to `pending_evaluation`
9. Training Agent evaluates model, creates bundle, updates status to `completed`
10. User can download model bundle
11. User can test model with images

---

## ✅ Success Criteria

- [ ] All agents running on different ports
- [ ] MCP server successfully calls Planner Agent
- [ ] Projects created with correct status
- [ ] Agents automatically process projects
- [ ] Model download works
- [ ] Model testing works
- [ ] Complete end-to-end flow functional

---

**Estimated Implementation Time:** 2-3 hours
**Difficulty:** Medium
**Priority:** Critical
