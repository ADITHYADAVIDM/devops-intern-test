# DevOps Intern Evaluation PoC

A small API deployed to a single-node k3s cluster, with CI/CD and observability.

## Current environment

- Ubuntu 24.04 LTS under WSL 2
- Single-node k3s
- Helm chart: `charts/devops-demo`
- Image registry: GitHub Container Registry (GHCR)

## Project layout

- `app/` - API source and Dockerfile
- `charts/devops-demo/` - Kubernetes Helm chart
- `.github/workflows/` - CI/CD workflows
- `observability/` - Prometheus, Grafana, and Loki configuration
- `tests/` - failure-simulation scripts
- `docs/` - runbooks and incident postmortems

## API endpoints

- `/` - service status
- `/healthz` - liveness probe
- `/readyz` - readiness probe
- `/metrics` - Prometheus metrics
- `/work?seconds=5` - bounded CPU load demonstration

More setup and demo instructions will be added as the implementation is completed.
