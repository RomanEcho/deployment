CREATE TABLE IF NOT EXISTS observations (
    id SERIAL PRIMARY KEY,
    obs_id VARCHAR(256) UNIQUE NOT NULL,
    filter VARCHAR(32),
    target_name VARCHAR(256),
    ra_center DOUBLE PRECISION,
    dec_center DOUBLE PRECISION,
    ra_min DOUBLE PRECISION,
    ra_max DOUBLE PRECISION,
    dec_min DOUBLE PRECISION,
    dec_max DOUBLE PRECISION,
    calib_level INTEGER,
    file_size_bytes BIGINT,
    cal_software_version VARCHAR(64),
    mast_uri TEXT,
    s3_uri TEXT,
    download_date TIMESTAMPTZ,
    process_date TIMESTAMPTZ,
    status VARCHAR(32) NOT NULL DEFAULT 'discovered',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_observations_status ON observations(status);
CREATE INDEX IF NOT EXISTS idx_observations_filter ON observations(filter);

CREATE TABLE IF NOT EXISTS sources (
    id SERIAL PRIMARY KEY,
    observation_id INTEGER NOT NULL REFERENCES observations(id),
    x_pixel DOUBLE PRECISION NOT NULL,
    y_pixel DOUBLE PRECISION NOT NULL,
    ra DOUBLE PRECISION,
    dec_ DOUBLE PRECISION,
    flux DOUBLE PRECISION,
    peak DOUBLE PRECISION,
    fwhm DOUBLE PRECISION,
    sharpness DOUBLE PRECISION,
    roundness DOUBLE PRECISION,
    mag DOUBLE PRECISION
);

CREATE INDEX IF NOT EXISTS idx_sources_observation ON sources(observation_id);
CREATE INDEX IF NOT EXISTS idx_sources_coords ON sources(ra, dec_);

CREATE TABLE IF NOT EXISTS anomalies (
    id SERIAL PRIMARY KEY,
    source_id INTEGER REFERENCES sources(id),
    observation_id INTEGER NOT NULL REFERENCES observations(id),
    anomaly_type VARCHAR(64) NOT NULL,
    confidence DOUBLE PRECISION,
    evidence_path TEXT,
    catalog_match JSONB,
    status VARCHAR(32) NOT NULL DEFAULT 'new',
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_anomalies_status ON anomalies(status);

CREATE TABLE IF NOT EXISTS jobs (
    id SERIAL PRIMARY KEY,
    observation_id INTEGER,
    job_type VARCHAR(32) NOT NULL,
    status VARCHAR(32) NOT NULL DEFAULT 'queued',
    priority INTEGER NOT NULL DEFAULT 0,
    attempts INTEGER NOT NULL DEFAULT 0,
    max_attempts INTEGER NOT NULL DEFAULT 3,
    error_message TEXT,
    worker_id VARCHAR(64),
    lease_expires TIMESTAMPTZ,
    parameters JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_jobs_queue ON jobs(job_type, status, priority DESC, created_at ASC);

CREATE TABLE IF NOT EXISTS metrics (
    id SERIAL PRIMARY KEY,
    name VARCHAR(128) NOT NULL,
    value DOUBLE PRECISION NOT NULL,
    labels JSONB,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_metrics_name_time ON metrics(name, recorded_at DESC);

CREATE TABLE IF NOT EXISTS processing_history (
    id SERIAL PRIMARY KEY,
    observation_id INTEGER NOT NULL REFERENCES observations(id),
    step VARCHAR(64) NOT NULL,
    software_version VARCHAR(64) NOT NULL,
    parameters JSONB,
    input_hash VARCHAR(64),
    output_hash VARCHAR(64),
    duration_seconds DOUBLE PRECISION,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_history_observation ON processing_history(observation_id);
