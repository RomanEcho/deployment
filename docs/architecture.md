# RomanEcho Architecture

## System Overview

```
Internet
  │
  ├── romanecho.de (GitHub Pages)
  │     └── Svelte/TS frontend
  │
  └── api.romanecho.de (Netcup VPS)
        │
        Caddy (host, TLS)
        │
        127.0.0.1:8080
        │
        ┌─────────────────────────────────┐
        │  Docker Compose                 │
        │                                 │
        │  API (Rust/Axum) ◄──► PostgreSQL│
        │  Collector (Python)             │
        │  Processor (Python)             │
        │  Analyzer  (Python)             │
        │  Monitoring (Rust)              │
        └─────────────────────────────────┘
              │
              S3 (Hetzner, via boto3)
```

## Data Flow

1. Collector discovers new observations via MAST
2. Downloads to local spool volume
3. Processor reads ASDF, detects sources, measures photometry
4. Analyzer classifies sources, detects anomalies
5. API serves results publicly
6. Frontend visualizes on GitHub Pages
