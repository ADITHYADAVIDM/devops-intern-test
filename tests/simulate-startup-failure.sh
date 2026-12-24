#!/usr/bin/env bash
set -euo pipefail

export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/config}"

restore_app() {
  echo "Restoring the healthy app setting..."
  helm upgrade devops-demo charts/devops-demo -n devops --set startupFail=false
  kubectl rollout restart deployment/devops-demo -n devops
  kubectl rollout status deployment/devops-demo -n devops --timeout=180s
}
trap restore_app EXIT INT TERM

helm upgrade devops-demo charts/devops-demo -n devops --set startupFail=true
echo "Startup failure enabled. Check DevopsDemoPodNotReady in Grafana."
sleep 135
kubectl get pods -n devops
