#!/usr/bin/env bash
set -euo pipefail

export KUBECONFIG="${KUBECONFIG:-$HOME/.kube/config}"
port=8083
url="http://127.0.0.1:${port}"

kubectl port-forward -n devops service/devops-demo "${port}:8080" >/tmp/devops-demo-port-forward.log 2>&1 &
forward_pid=$!
trap 'kill "$forward_pid" 2>/dev/null || true' EXIT

ready=false
for attempt in $(seq 1 15); do
  if curl -fsS "$url/healthz" >/dev/null; then
    ready=true
    break
  fi
  sleep 1
done
if [[ "$ready" != true ]]; then
  cat /tmp/devops-demo-port-forward.log
  echo "App port-forward did not become ready."
  exit 1
fi

echo "App is healthy; generating bounded CPU load for about 7 minutes."
workers=()
for worker in 1; do
  (
    for request in $(seq 1 84); do
      curl -fsS --max-time 15 "$url/work?seconds=5" >/dev/null
    done
  ) &
  workers+=("$!")
done

failed=0
for pid in "${workers[@]}"; do
  wait "$pid" || failed=1
done
if [[ "$failed" -ne 0 ]]; then
  echo "One or more load workers failed."
  exit 1
fi

echo "CPU load finished."
