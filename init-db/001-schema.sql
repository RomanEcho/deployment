CREATE TABLE IF NOT EXISTS observations (
    id BIGSERIAL PRIMARY KEY,
    obs_id TEXT UNIQUE NOT NULL,
    obs_collection TEXT NOT NULL DEFAULT 'Roman',
    instrument TEXT NOT NULL DEFAULT 'WFI',
    filter TEXT NOT NULL,
    target_name TEXT,
    ra_center DOUBLE PRECISION NOT NULL,
    dec_center DOUBLE PRECISION NOT NULL,
    ra_min DOUBLE PRECISION,
    ra_max DOUBLE PRECISION,
    dec_min DOUBLE PRECISION,
    dec_max DOUBLE PRECISION,
    calib_level INTEGER NOT NULL,
    dataproduct_type TEXT NOT NULL DEFAULT 'image',
    file_size_bytes BIGINT,
    mast_uri TEXT,
    s3_uri TEXT,
    cal_software_version TEXT,
    observation_date TIMESTAMPTZ,
    download_date TIMESTAMPTZ,
    process_date TIMESTAMPTZ,
    status TEXT NOT NULL DEFAULT 'discovered',
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_observations_status ON observations(status);
CREATE INDEX IF NOT EXISTS idx_observations_filter ON observations(filter);

CREATE TABLE IF NOT EXISTS sources (
    id BIGSERIAL PRIMARY KEY,
    observation_id BIGINT NOT NULL REFERENCES observations(id),
    x_pixel DOUBLE PRECISION NOT NULL,
    y_pixel DOUBLE PRECISION NOT NULL,
    ra DOUBLE PRECISION NOT NULL,
    dec_ DOUBLE PRECISION NOT NULL,
    flux DOUBLE PRECISION NOT NULL,
    flux_err DOUBLE PRECISION,
    peak DOUBLE PRECISION,
    fwhm DOUBLE PRECISION,
    sharpness DOUBLE PRECISION,
    roundness DOUBLE PRECISION,
    mag DOUBLE PRECISION,
    mag_err DOUBLE PRECISION,
    flags INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_sources_observation ON sources(observation_id);
CREATE INDEX IF NOT EXISTS idx_sources_radec ON sources USING gist (point(ra, dec_));

CREATE TABLE IF NOT EXISTS anomalies (
    id BIGSERIAL PRIMARY KEY,
    source_id BIGINT REFERENCES sources(id),
    observation_id BIGINT NOT NULL REFERENCES observations(id),
    anomaly_type TEXT NOT NULL,
    confidence DOUBLE PRECISION,
    evidence_path TEXT,
    catalog_match JSONB,
    status TEXT NOT NULL DEFAULT 'new',
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_anomalies_status ON anomalies(status);

CREATE TABLE IF NOT EXISTS jobs (
    id BIGSERIAL PRIMARY KEY,
    observation_id BIGINT REFERENCES observations(id),
    job_type TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'queued',
    priority INTEGER NOT NULL DEFAULT 0,
    attempts INTEGER NOT NULL DEFAULT 0,
    max_attempts INTEGER NOT NULL DEFAULT 3,
    error_message TEXT,
    worker_id TEXT,
    lease_expires_at TIMESTAMPTZ,
    parameters JSONB,
    progress DOUBLE PRECISION DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    started_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ
);

CREATE INDEX IF NOT EXISTS idx_jobs_status ON jobs(status, priority DESC);
CREATE INDEX IF NOT EXISTS idx_jobs_observation ON jobs(observation_id);

CREATE TABLE IF NOT EXISTS metrics (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    value DOUBLE PRECISION NOT NULL,
    labels JSONB,
    recorded_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_metrics_name_time ON metrics(name, recorded_at DESC);

CREATE TABLE IF NOT EXISTS processing_history (
    id BIGSERIAL PRIMARY KEY,
    observation_id BIGINT NOT NULL REFERENCES observations(id),
    step TEXT NOT NULL,
    software_version TEXT NOT NULL,
    parameters JSONB,
    input_hash TEXT,
    output_hash TEXT,
    duration_seconds DOUBLE PRECISION,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_history_observation ON processing_history(observation_id);
