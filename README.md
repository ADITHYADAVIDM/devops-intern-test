# DevOps Intern Evaluation PoC

A small Flask API packaged as a container, deployed to single-node k3s with Helm, and monitored with Prometheus, Grafana, and Loki.

## Architecture

```mermaid
flowchart LR
  Dev[GitHub push to main] --> CI[GitHub Actions build]
  CI --> GHCR[GitHub Container Registry]
  CI --> Runner[Self-hosted runner in WSL 2]
  Runner --> K3s[k3s single-node cluster]
  K3s --> API[Flask API]
  Prom[Prometheus] --> API
  Alloy[Grafana Alloy] --> Loki[Loki]
  Grafana[Grafana] --> Prom
  Grafana --> Loki

```

## Components

- `app/` - Flask API, metrics, and Dockerfile
- `charts/devops-demo/` - Helm deployment, probes, resources, configuration, and ServiceMonitor
- `.github/workflows/build-image.yml` - builds and publishes the image, then deploys with Helm
- `observability/` - Prometheus, Grafana, Loki, Alloy, and dashboards
- `tests/` - controlled high-CPU load script
- `docs/` - incident postmortems and runbooks

## API

- `/` - service status
- `/healthz` - liveness
- `/readyz` - readiness
- `/metrics` - Prometheus metrics
- `/work?seconds=5` - bounded CPU load demonstration

## Environment and deployment

The cluster runs locally in Ubuntu 24.04 under WSL 2. GitHub Actions uses a self-hosted runner on this machine, so WSL and the runner must be running for deployments.

The image is published to `ghcr.io/adithyadavidm/devops-intern-test`. Kubernetes pulls it using the `ghcr-auth` secret in namespace `devops`.

## Access

Run port-forwarding commands in separate WSL terminals and leave them open:

- `kubectl port-forward -n devops service/devops-demo 8080:8080`
- `kubectl port-forward -n monitoring service/monitoring-grafana 3000:80`

Open `http://127.0.0.1:8080/` for the API and `http://127.0.0.1:3000/` for Grafana. The Grafana admin password is stored locally at `~/.config/devops-demo/grafana-password`.

## Observability

Prometheus scrapes app and Kubernetes metrics. Grafana has Service Health and Cluster Metrics dashboards. Grafana Alloy collects pod logs for Loki.

Alert rules:
- `DevopsDemoPodNotReady` - app pod remains unready for two minutes
- `DevopsDemoHighCPU` - app CPU remains above 0.3 cores for two minutes

Alloy is used for log collection instead of Promtail. Alertmanager notifications are disabled. This is a local, single-node cluster with no public endpoint; the local environment was approved for this evaluation.

## Demonstrations

- `tests/simulate-high-cpu.sh` generates bounded CPU load for about seven minutes.
- `docs/postmortem-startup-failure.md` records the startup-failure simulation and recovery.
- `docs/postmortem-high-cpu.md` records the CPU alert simulation and observed result.
