# Operations runbook

## Prerequisites
- Ubuntu 24.04 under WSL 2 with k3s and Helm installed
- GitHub self-hosted runner online for automated deployments
- Kubeconfig at `~/.kube/config`

Set the kubeconfig for each new WSL shell with `export KUBECONFIG="$HOME/.kube/config"`.

## Deploy
Push a change to `main` under `app/` or `charts/`. GitHub Actions builds and pushes the image, then deploys the chart through the WSL runner. Check the workflow with `gh run list --workflow build-image.yml --limit 1` and `gh run watch`.

Manual deployment: `helm upgrade --install devops-demo charts/devops-demo -n devops --wait --timeout 3m`.

## Verify service
- `kubectl get pods -n devops`
- `kubectl get servicemonitor -n devops`
- `kubectl logs -n devops deployment/devops-demo --tail=50`
- Forward the service with `kubectl port-forward -n devops service/devops-demo 8080:8080`.
- Check `/healthz`, `/readyz`, and `/metrics` at `http://127.0.0.1:8080`.

## Recover a startup failure
1. Check `kubectl get pods -n devops` and `kubectl logs -n devops deployment/devops-demo --previous`.
2. Confirm `kubectl get configmap devops-demo-config -n devops -o yaml` shows `STARTUP_FAIL: "false"`.
3. Apply the healthy setting: `helm upgrade devops-demo charts/devops-demo -n devops --set startupFail=false`.
4. Restart pods to reload the ConfigMap environment: `kubectl rollout restart deployment/devops-demo -n devops`.
5. Wait for recovery: `kubectl rollout status deployment/devops-demo -n devops --timeout=180s`.
6. Confirm `DevopsDemoPodNotReady` returns to normal in Grafana.

## CPU alert demonstration
Run `tests/simulate-high-cpu.sh` from the repository. It starts its own port-forward and sends bounded load for about seven minutes. Check `DevopsDemoHighCPU` in Grafana. The alert clears after CPU falls below threshold and its five-minute query window rolls forward.

## Monitoring access
Forward Grafana with `kubectl port-forward -n monitoring service/monitoring-grafana 3000:80`. Login is `admin`; the local password is in `~/.config/devops-demo/grafana-password`.
