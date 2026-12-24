# Controlled incident: sustained CPU load

**Date:** 2026-12-24  
**Environment:** Single-node k3s in WSL 2

## Summary
Ran the bounded `/work?seconds=5` endpoint with one worker for about seven minutes. Grafana showed `DevopsDemoHighCPU` firing; `DevopsDemoPodNotReady` remained normal.

## Impact
CPU was intentionally raised on the demo app during the test. The app remained ready in the observed alert state.

## Cause
The test generated sustained CPU work above the configured 0.3-core alert threshold. The alert uses a five-minute rate window and a two-minute firing period.

## Recovery
The load script completed and stopped sending requests. No Helm setting needed changing; the alert should clear as CPU usage falls out of the rate window.

## Follow-up
Keep the load bounded and use one worker so readiness probes can still respond. The first four-worker attempt caused failed requests and probe timeouts.
