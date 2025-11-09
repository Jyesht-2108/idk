-- ============================================================================
-- AutoML Multi-Agent System - Complete Database Schema
-- ============================================================================
-- This schema supports the entire AutoML platform including:
-- - User authentication and profiles
-- - ML project management
-- - Dataset tracking
-- - Model storage and metadata
-- - Agent activity logging
-- - Chat history and conversations
-- ============================================================================

-- ============================================================================
-- 1. USERS TABLE
-- ============================================================================
-- Stores user profiles from Firebase Authentication
create table if not exists users (
  id uuid primary key default gen_random_uuid(),
  firebase_uid text unique not null,
  email text,
  name text,
  phone_number text,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Index for fast Firebase UID lookups
create index if not exists idx_users_firebase_uid on users(firebase_uid);

-- ============================================================================
-- 2. PROJECTS TABLE
-- ============================================================================
-- Core table for ML projects created by users
-- Status flow: draft → pending_dataset → pending_training → pending_evaluation → completed
create table if not exists projects (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references users(id) on delete cascade,
  name text not null,
  task_type text not null,                    -- e.g., 'image_classification'
  framework text default 'pytorch',            -- e.g., 'pytorch', 'tensorflow'
  dataset_source text default 'kaggle',        -- e.g., 'kaggle', 'huggingface'
  search_keywords text[],                      -- Keywords for dataset search
  status text default 'draft',                 -- Project status
  accuracy numeric,                            -- Final model accuracy (0-1)
  metadata jsonb default '{}'::jsonb,          -- Additional project data
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

-- Indexes for performance
create index if not exists idx_projects_user_id on projects(user_id);
create index if not exists idx_projects_status on projects(status);
create index if not exists idx_projects_created_at on projects(created_at desc);

-- ============================================================================
-- 3. DATASETS TABLE
-- ============================================================================
-- Tracks datasets downloaded and uploaded to GCP by Dataset Agent
create table if not exists datasets (
  id uuid primary key default gen_random_uuid(),
  project_id uuid references projects(id) on delete cascade,
  name text,                                   -- Dataset name from Kaggle
  gcs_url text,                                -- GCS URL: gs://bucket/path
  size text,                                   -- Human-readable size (e.g., "4.2 GB")
  source text default 'kaggle',                -- Source platform
  metadata jsonb default '{}'::jsonb,          -- Additional dataset info
  created_at timestamptz default now()
);

-- Index for project lookups
create index if not exists idx_datasets_project_id on datasets(project_id);

-- ============================================================================
-- 4. MODELS TABLE
-- ============================================================================
-- Stores trained model metadata and GCS locations
create table if not exists models (
  id uuid primary key default gen_random_uuid(),
  project_id uuid references projects(id) on delete cascade,
  name text,                                   -- Model name
  framework text default 'pytorch',            -- Framework used
  gcs_url text,                                -- GCS URL of model file
  accuracy numeric,                            -- Model accuracy (0-1)
  metadata jsonb default '{}'::jsonb,          -- Training metrics, hyperparameters
  created_at timestamptz default now()
);

-- Index for project lookups
create index if not exists idx_models_project_id on models(project_id);

-- ============================================================================
-- 5. AGENT_LOGS TABLE
-- ============================================================================
-- Logs all agent activities for debugging and monitoring
create table if not exists agent_logs (
  id uuid primary key default gen_random_uuid(),
  project_id uuid references projects(id) on delete cascade,
  agent_name text,                             -- 'planner', 'dataset', 'training', 'evaluation'
  message text,                                -- Log message
  log_level text default 'info',               -- 'info', 'warning', 'error', 'success'
  metadata jsonb default '{}'::jsonb,          -- Additional log data
  created_at timestamptz default now()
);

-- Indexes for efficient log queries
create index if not exists idx_agent_logs_project_id on agent_logs(project_id);
create index if not exists idx_agent_logs_agent_name on agent_logs(agent_name);
create index if not exists idx_agent_logs_created_at on agent_logs(created_at desc);

-- ============================================================================
-- 6. MESSAGES TABLE (Chat History)
-- ============================================================================
-- Stores chat messages between users and AI assistant
create table if not exists messages (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references users(id) on delete cascade,
  session_id text,                             -- Session identifier
  role text not null,                          -- 'user' or 'assistant'
  content text not null,                       -- Message content
  metadata jsonb default '{}'::jsonb,          -- Additional message data
  created_at timestamptz default now()
);

-- Indexes for chat history queries
create index if not exists idx_messages_user_id on messages(user_id);
create index if not exists idx_messages_session_id on messages(session_id);
create index if not exists idx_messages_created_at on messages(created_at desc);

-- ============================================================================
-- 7. CONVERSATIONS TABLE (Optional - for conversation management)
-- ============================================================================
-- Manages separate conversation threads
create table if not exists conversations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references users(id) on delete cascade,
  title text,
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

create index if not exists idx_conversations_user_id on conversations(user_id);

-- ============================================================================
-- 8. EMBEDDINGS TABLE (Optional - for RAG/semantic search)
-- ============================================================================
-- Stores vector embeddings for semantic search
create table if not exists embeddings (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references users(id) on delete cascade,
  content text,
  embedding vector(1536),                      -- OpenAI ada-002 dimension
  metadata jsonb default '{}'::jsonb,
  created_at timestamptz default now()
);

create index if not exists idx_embeddings_user_id on embeddings(user_id);

-- ============================================================================
-- HELPER FUNCTIONS
-- ============================================================================

-- Function to update updated_at timestamp
create or replace function update_updated_at_column()
returns trigger as $$
begin
  new.updated_at = now();
  return new;
end;
$$ language plpgsql;

-- Triggers for auto-updating updated_at
create trigger update_users_updated_at
  before update on users
  for each row
  execute function update_updated_at_column();

create trigger update_projects_updated_at
  before update on projects
  for each row
  execute function update_updated_at_column();

create trigger update_conversations_updated_at
  before update on conversations
  for each row
  execute function update_updated_at_column();

-- ============================================================================
-- ROW LEVEL SECURITY (RLS) POLICIES
-- ============================================================================
-- Enable RLS on all tables for security

-- Users table
alter table users enable row level security;

create policy "Users can view own profile"
  on users for select
  using (auth.uid()::text = firebase_uid);

create policy "Users can update own profile"
  on users for update
  using (auth.uid()::text = firebase_uid);

-- Projects table
alter table projects enable row level security;

create policy "Users can view own projects"
  on projects for select
  using (auth.uid()::text = (select firebase_uid from users where id = user_id));

create policy "Users can create own projects"
  on projects for insert
  with check (auth.uid()::text = (select firebase_uid from users where id = user_id));

create policy "Users can update own projects"
  on projects for update
  using (auth.uid()::text = (select firebase_uid from users where id = user_id));

create policy "Users can delete own projects"
  on projects for delete
  using (auth.uid()::text = (select firebase_uid from users where id = user_id));

-- Messages table
alter table messages enable row level security;

create policy "Users can view own messages"
  on messages for select
  using (auth.uid()::text = (select firebase_uid from users where id = user_id));

create policy "Users can create own messages"
  on messages for insert
  with check (auth.uid()::text = (select firebase_uid from users where id = user_id));

-- Datasets, Models, Agent Logs inherit permissions from Projects
-- (Cascade delete handles cleanup)

-- ============================================================================
-- SAMPLE DATA (Optional - for testing)
-- ============================================================================

-- Uncomment to insert sample data for testing
/*
-- Sample user
insert into users (firebase_uid, email, name) values
  ('test_user_123', 'test@example.com', 'Test User');

-- Sample project
insert into projects (user_id, name, task_type, framework, search_keywords, status) values
  ((select id from users where firebase_uid = 'test_user_123'),
   'Plant Disease Classifier',
   'image_classification',
   'pytorch',
   array['plant', 'disease', 'leaves'],
   'pending_dataset');
*/

-- ============================================================================
-- VIEWS (Optional - for easier queries)
-- ============================================================================

-- View for project details with related data
create or replace view project_details as
select 
  p.*,
  u.email as user_email,
  u.name as user_name,
  d.name as dataset_name,
  d.gcs_url as dataset_url,
  d.size as dataset_size,
  m.name as model_name,
  m.gcs_url as model_url,
  m.accuracy as model_accuracy
from projects p
left join users u on p.user_id = u.id
left join datasets d on p.id = d.project_id
left join models m on p.id = m.project_id;

-- View for recent agent activity
create or replace view recent_agent_activity as
select 
  al.*,
  p.name as project_name,
  u.email as user_email
from agent_logs al
left join projects p on al.project_id = p.id
left join users u on p.user_id = u.id
order by al.created_at desc
limit 100;

-- ============================================================================
-- MAINTENANCE QUERIES
-- ============================================================================

-- Clean up old logs (run periodically)
-- delete from agent_logs where created_at < now() - interval '30 days';

-- Clean up old messages (run periodically)
-- delete from messages where created_at < now() - interval '90 days';

-- Vacuum and analyze for performance
-- vacuum analyze;

-- ============================================================================
-- END OF SCHEMA
-- ============================================================================