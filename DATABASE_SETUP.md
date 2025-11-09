# 🗄️ Database Setup Guide - Supabase Schema

## 📋 Overview

The AutoML Multi-Agent System uses Supabase (PostgreSQL) as its central database for:
- User authentication and profiles
- ML project management
- Dataset and model tracking
- Agent activity logging
- Chat history storage

All agents, frontend, and backend communicate through this database.

---

## 🚀 Quick Setup

### Step 1: Create Supabase Project

1. Go to [Supabase Dashboard](https://app.supabase.io/)
2. Click "New Project"
3. Fill in:
   - **Name**: AutoML-Platform
   - **Database Password**: (save this securely)
   - **Region**: Choose closest to you
4. Wait for project to be created (~2 minutes)

### Step 2: Get Connection Details

1. Go to **Project Settings** → **API**
2. Copy these values:
   - **Project URL**: `https://your-project.supabase.co`
   - **Service Role Key**: (under "Project API keys")

### Step 3: Run Schema

1. Go to **SQL Editor** in Supabase Dashboard
2. Click **New Query**
3. Copy entire contents of `schema.sql`
4. Paste into SQL Editor
5. Click **Run** (or press Ctrl+Enter)

**Expected Result:**
```
Success. No rows returned
```

### Step 4: Verify Tables

Go to **Table Editor** and verify these tables exist:
- ✅ users
- ✅ projects
- ✅ datasets
- ✅ models
- ✅ agent_logs
- ✅ messages
- ✅ conversations
- ✅ embeddings

---

## 📊 Database Schema

### Table Relationships

```
users (1) ──────┬──────> projects (many)
                │
                ├──────> messages (many)
                │
                └──────> conversations (many)

projects (1) ───┬──────> datasets (many)
                │
                ├──────> models (many)
                │
                └──────> agent_logs (many)
```

### Core Tables

#### 1. **users**
Stores user profiles from Firebase Authentication.

| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key |
| firebase_uid | text | Firebase user ID (unique) |
| email | text | User email |
| name | text | User display name |
| phone_number | text | User phone |
| created_at | timestamptz | Account creation time |
| updated_at | timestamptz | Last update time |

**Indexes:**
- `idx_users_firebase_uid` on `firebase_uid`

---

#### 2. **projects**
Core table for ML projects.

| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key |
| user_id | uuid | Foreign key to users |
| name | text | Project name |
| task_type | text | ML task (e.g., 'image_classification') |
| framework | text | Framework (default: 'pytorch') |
| dataset_source | text | Source (default: 'kaggle') |
| search_keywords | text[] | Keywords for dataset search |
| status | text | Current status |
| accuracy | numeric | Final model accuracy (0-1) |
| metadata | jsonb | Additional project data |
| created_at | timestamptz | Creation time |
| updated_at | timestamptz | Last update time |

**Status Flow:**
```
draft → pending_dataset → pending_training → pending_evaluation → completed
```

**Indexes:**
- `idx_projects_user_id` on `user_id`
- `idx_projects_status` on `status`
- `idx_projects_created_at` on `created_at`

---

#### 3. **datasets**
Tracks datasets downloaded by Dataset Agent.

| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key |
| project_id | uuid | Foreign key to projects |
| name | text | Dataset name |
| gcs_url | text | GCS URL (gs://bucket/path) |
| size | text | Human-readable size |
| source | text | Source platform |
| metadata | jsonb | Additional dataset info |
| created_at | timestamptz | Upload time |

**Indexes:**
- `idx_datasets_project_id` on `project_id`

---

#### 4. **models**
Stores trained model metadata.

| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key |
| project_id | uuid | Foreign key to projects |
| name | text | Model name |
| framework | text | Framework used |
| gcs_url | text | GCS URL of model file |
| accuracy | numeric | Model accuracy (0-1) |
| metadata | jsonb | Training metrics |
| created_at | timestamptz | Training completion time |

**Indexes:**
- `idx_models_project_id` on `project_id`

---

#### 5. **agent_logs**
Logs all agent activities.

| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key |
| project_id | uuid | Foreign key to projects |
| agent_name | text | Agent name |
| message | text | Log message |
| log_level | text | Log level (info/warning/error) |
| metadata | jsonb | Additional log data |
| created_at | timestamptz | Log time |

**Agent Names:**
- `planner` - Planner Agent
- `dataset` - Dataset Agent
- `training` - Training Agent
- `evaluation` - Evaluation Agent

**Indexes:**
- `idx_agent_logs_project_id` on `project_id`
- `idx_agent_logs_agent_name` on `agent_name`
- `idx_agent_logs_created_at` on `created_at`

---

#### 6. **messages**
Stores chat history.

| Column | Type | Description |
|--------|------|-------------|
| id | uuid | Primary key |
| user_id | uuid | Foreign key to users |
| session_id | text | Session identifier |
| role | text | 'user' or 'assistant' |
| content | text | Message content |
| metadata | jsonb | Additional message data |
| created_at | timestamptz | Message time |

**Indexes:**
- `idx_messages_user_id` on `user_id`
- `idx_messages_session_id` on `session_id`
- `idx_messages_created_at` on `created_at`

---

## 🔐 Row Level Security (RLS)

The schema includes RLS policies to ensure users can only access their own data.

### Enabled Policies

**Users Table:**
- Users can view their own profile
- Users can update their own profile

**Projects Table:**
- Users can view their own projects
- Users can create projects
- Users can update their own projects
- Users can delete their own projects

**Messages Table:**
- Users can view their own messages
- Users can create messages

**Note:** Datasets, models, and agent_logs inherit permissions from projects via cascade delete.

---

## 🔍 Useful Queries

### Get User's Projects with Details

```sql
select 
  p.*,
  d.name as dataset_name,
  m.accuracy as model_accuracy
from projects p
left join datasets d on p.id = d.project_id
left join models m on p.id = m.project_id
where p.user_id = 'user-uuid-here'
order by p.created_at desc;
```

### Get Recent Agent Activity

```sql
select 
  al.agent_name,
  al.message,
  al.log_level,
  al.created_at,
  p.name as project_name
from agent_logs al
join projects p on al.project_id = p.id
where p.user_id = 'user-uuid-here'
order by al.created_at desc
limit 50;
```

### Get Projects by Status

```sql
select 
  name,
  status,
  created_at,
  updated_at
from projects
where status = 'pending_training'
order by created_at asc;
```

### Get Model Performance Stats

```sql
select 
  p.name,
  p.task_type,
  m.accuracy,
  m.framework,
  m.created_at
from models m
join projects p on m.project_id = p.id
where m.accuracy is not null
order by m.accuracy desc;
```

---

## 🧹 Maintenance

### Clean Old Logs (Run Monthly)

```sql
-- Delete logs older than 30 days
delete from agent_logs 
where created_at < now() - interval '30 days';
```

### Clean Old Messages (Run Quarterly)

```sql
-- Delete messages older than 90 days
delete from messages 
where created_at < now() - interval '90 days';
```

### Optimize Database

```sql
-- Vacuum and analyze for performance
vacuum analyze;
```

### Check Table Sizes

```sql
select 
  schemaname,
  tablename,
  pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) as size
from pg_tables
where schemaname = 'public'
order by pg_total_relation_size(schemaname||'.'||tablename) desc;
```

---

## 📈 Monitoring

### Active Projects Count

```sql
select 
  status,
  count(*) as count
from projects
group by status
order by count desc;
```

### Agent Activity Summary

```sql
select 
  agent_name,
  log_level,
  count(*) as count
from agent_logs
where created_at > now() - interval '24 hours'
group by agent_name, log_level
order by agent_name, log_level;
```

### User Activity

```sql
select 
  u.email,
  count(distinct p.id) as project_count,
  count(distinct m.id) as message_count
from users u
left join projects p on u.id = p.user_id
left join messages m on u.id = m.user_id
group by u.email
order by project_count desc;
```

---

## 🔧 Troubleshooting

### Issue: Tables Not Created

**Solution:**
1. Check SQL Editor for error messages
2. Ensure you have admin permissions
3. Try running schema in smaller chunks

### Issue: RLS Blocking Queries

**Solution:**
```sql
-- Temporarily disable RLS for testing (NOT for production)
alter table projects disable row level security;

-- Re-enable after testing
alter table projects enable row level security;
```

### Issue: Slow Queries

**Solution:**
1. Check if indexes exist:
```sql
select * from pg_indexes where tablename = 'projects';
```

2. Analyze query performance:
```sql
explain analyze
select * from projects where status = 'pending_training';
```

---

## 🎯 Best Practices

1. **Always use indexes** for frequently queried columns
2. **Enable RLS** in production for security
3. **Regular maintenance** - vacuum and clean old data
4. **Monitor table sizes** - archive old data if needed
5. **Use transactions** for multi-table operations
6. **Backup regularly** - Supabase provides automatic backups

---

## 📚 Additional Resources

- [Supabase Documentation](https://supabase.com/docs)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Row Level Security Guide](https://supabase.com/docs/guides/auth/row-level-security)

---

## ✅ Verification Checklist

After running the schema, verify:

- [ ] All 8 tables created
- [ ] All indexes created
- [ ] RLS policies enabled
- [ ] Triggers working (test by updating a record)
- [ ] Views accessible
- [ ] Can insert test data
- [ ] Can query with user context

---

**Schema Version:** 2.0.0  
**Last Updated:** 2025-01-09  
**Compatible With:** Supabase PostgreSQL 15+
