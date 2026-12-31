# RomanEcho Deployment

Docker Compose configuration, reverse proxy setup, backup scripts, and operational documentation.

## Overview

This repository contains everything needed to deploy and operate the RomanEcho backend on the production VPS.

## Structure

```
docker-compose.yml     — Service definitions
.env.example           — Environment variables template
docs/                  — Operational documentation
  architecture.md      — System architecture
  disaster-recovery.md — Recovery procedures
  runbook.md           — Common operations
```

## Quick Start

```bash
cp .env.example .env
# Edit .env with actual values
docker compose up -d
```

## License

MIT
