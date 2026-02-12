-- ENUMS
CREATE TYPE run_status AS ENUM (
    'pending',
    'running',
    'failed',
    'completed',
    'cancelled'
);

CREATE TYPE node_type AS ENUM (
    'import',
    'motioncorr',
    'ctf',
    '2d_classification',
    '3d_classification',
    '3d_refine'
);

-- USERS TABLE
CREATE TABLE users (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    email TEXT NOT NULL UNIQUE,
    hashed_password TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- PROJECTS TABLE
CREATE TABLE projects (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    description TEXT,
    owner_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_projects_owner_id ON projects(owner_id);

-- PIPELINES TABLE
CREATE TABLE pipelines (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    project_id UUID NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    version TEXT NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE(project_id, name, version)
);

CREATE INDEX idx_pipelines_project_id ON pipelines(project_id);

-- RESOURCE PROFILE TABLE
CREATE TABLE resource_profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL UNIQUE,
    gpu_count INTEGER NOT NULL CHECK (gpu_count > 0),
    memory_gb INTEGER NOT NULL CHECK (memory_gb > 0),
    walltime_hours INTEGER NOT NULL CHECK (walltime_hours > 0),
    gpu_type TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- PIPELINE NODES TABLE
CREATE TABLE pipeline_nodes (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    pipeline_id UUID NOT NULL REFERENCES pipelines(id) ON DELETE CASCADE,
    node_type node_type NOT NULL,
    parameters JSONB NOT NULL,
    container_image TEXT NOT NULL,
    resource_profile_id UUID REFERENCES resource_profiles(id),
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_pipeline_nodes_pipeline_id ON pipeline_nodes(pipeline_id);
CREATE INDEX idx_pipeline_nodes_parameters ON pipeline_nodes USING GIN (parameters);

-- NODE DEPENDENCIES TABLE
CREATE TABLE node_dependencies (
    parent_node_id UUID NOT NULL REFERENCES pipeline_nodes(id) ON DELETE CASCADE,
    child_node_id UUID NOT NULL REFERENCES pipeline_nodes(id) ON DELETE CASCADE,
    PRIMARY KEY (parent_node_id, child_node_id),
    CHECK (parent_node_id <> child_node_id)
);

CREATE INDEX idx_node_dependencies_parent ON node_dependencies(parent_node_id);
CREATE INDEX idx_node_dependencies_child ON node_dependencies(child_node_id);

-- PIPELINE RUNS TABLE
CREATE TABLE runs (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    pipeline_id UUID NOT NULL REFERENCES pipelines(id),
    project_id UUID NOT NULL REFERENCES projects(id),
    triggered_by UUID NOT NULL REFERENCES users(id),
    status run_status NOT NULL DEFAULT 'pending',
    version_tag TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ
);

CREATE INDEX idx_runs_status ON runs(status);
CREATE INDEX idx_runs_project_id ON runs(project_id);
CREATE INDEX idx_runs_pipeline_id ON runs(pipeline_id);

-- NODE EXECUTIONS TABLE
CREATE TABLE run_node_executions (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    run_id UUID NOT NULL REFERENCES runs(id) ON DELETE CASCADE,
    pipeline_node_id UUID NOT NULL REFERENCES pipeline_nodes(id),
    slurm_job_id TEXT,
    relion_command TEXT NOT NULL,
    container_image TEXT NOT NULL,
    gpu_count INTEGER NOT NULL CHECK (gpu_count > 0),
    memory_gb INTEGER NOT NULL CHECK (memory_gb > 0),
    estimated_runtime_hours NUMERIC(6,2),
    actual_runtime_seconds INTEGER,
    status run_status NOT NULL DEFAULT 'pending',
    log_path TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ
);

CREATE INDEX idx_run_node_exec_run_id ON run_node_executions(run_id);
CREATE INDEX idx_run_node_exec_slurm_id ON run_node_executions(slurm_job_id);
CREATE INDEX idx_run_node_exec_status ON run_node_executions(status);

-- CLUSTER SNAPSHOT TABLE
CREATE TABLE cluster_snapshots (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    total_gpus INTEGER NOT NULL,
    busy_gpus INTEGER NOT NULL,
    queued_jobs INTEGER NOT NULL,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_cluster_snapshots_recorded_at ON cluster_snapshots(recorded_at);

-- UPDATE_AT TRIGGER
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
   NEW.updated_at = now();
   RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_users
BEFORE UPDATE ON users
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trigger_update_projects
BEFORE UPDATE ON projects
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER trigger_update_pipelines
BEFORE UPDATE ON pipelines
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
