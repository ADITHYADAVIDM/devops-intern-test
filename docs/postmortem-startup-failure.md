# Controlled incident: startup failure

**Date:** 2026-12-24  
**Environment:** Single-node k3s in WSL 2

## Summary
Set `startupFail=true` with Helm to simulate an application startup failure. The new pod stayed unready and restarted. Grafana showed `DevopsDemoPodNotReady` in red after its two-minute alert period.

## Impact
The new pod was unavailable during the test. An older pod remained ready, so this was a controlled degraded rollout rather than a confirmed full service outage.

## Cause
The test deliberately enabled the app's startup-failure setting.

## Recovery
Set `startupFail=false` and upgraded the Helm release. Helm completed successfully at revision 9.

## Follow-up
Keep the readiness alert and startup-failure procedure documented. Use the runbook to restore the default setting after this test.
