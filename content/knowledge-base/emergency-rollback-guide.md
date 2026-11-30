---
title: Emergency Rollback Guide
tags:
  - kb
  - troubleshooting
---

Use this guide if a deployment or update during [[monthly-maintenance]] causes a critical outage.

## Immediate Triage
1. **Identify Scope:** Check whether the issue affects the entire site (500 error / DNS failure) or a single page/plugin.
2. **Restore Last Known Good Backup:** Trigger the hosting snapshot or pre-update backup restore.
3. **Clear Caches:** Purge CDN, server, and browser caches after restoration.
4. **Log Incident:** Document the root cause and fix before re-attempting the update on staging.