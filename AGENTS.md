# Deployment Development Guidelines

## Structure

- docker-compose.yml defines all services
- .env.example documents required variables (never commit .env)
- docs/ contains operational documentation

## Services

All backend containers are defined here:
- romanecho-api (Rust, port 127.0.0.1:8080)
- romanecho-collector (Python)
- romanecho-processor (Python)
- romanecho-analyzer (Python)
- romanecho-monitoring (Rust)
- postgres (official image)
- prometheus (official image, internal only)

## Rules

- Never commit secrets or .env files
- Caddy runs on the host, not in Docker
- All containers bind published ports to 127.0.0.1 only
- Use GHCR image tags with digests in production
- Document every operational change

## Commits

- English commit messages
- No Co-Authored-By trailers
- Work on feature branches, PR to main
