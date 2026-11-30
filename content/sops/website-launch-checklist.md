---
title: "SOP-02: Website Launch Checklist"
tags:
  - sop
  - launch
  - qa
---

**Owner:** Lead Developer  
**When to Run:** 24 hours before pointing the production domain  

## Pre-Launch Checks
- [ ] All placeholder text and dummy images removed
- [ ] Forms tested end-to-end with verified recipient email delivery
- [ ] Mobile, tablet, and desktop layouts checked across major browsers
- [ ] Page titles, meta descriptions, and clean URL slugs verified
- [ ] Search engine indexing enabled (confirm no `noindex` tags remain)
- [ ] Full backup taken immediately prior to DNS switch

## Go-Live Steps
1. Update DNS records as outlined in [[dns-and-ssl-basics]].
2. Force HTTPS and verify SSL certificate issuance.
3. Re-test critical user flows on the live domain.

> [!tip] Post-Launch Handover
> Once live, schedule the site into [[monthly-maintenance]].