---
title: DNS & SSL Configuration Basics
tags:
  - kb
  - dns
  - ssl
---

Quick reference for pointing domains and subdomains during launches (see [[website-launch-checklist]]).

## Common DNS Records

| Record Type | Purpose | Example |
| :--- | :--- | :--- |
| **A** | Points root domain or subdomain to an IPv4 address | `@ -> 192.0.2.1` |
| **CNAME** | Points a subdomain to another hostname | `sop -> example.pages.dev` |
| **TXT** | Domain verification, SPF, DKIM, and security policies | `v=spf1 include:...` |

## SSL / HTTPS Verification
- Always enable **Full (Strict)** SSL mode when using a CDN/proxy in front of an origin with a valid certificate.
- Confirm both `http://` and `www` variants redirect cleanly to the canonical `https://` URL.