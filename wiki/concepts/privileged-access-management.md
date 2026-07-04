---
title: "Privileged Access Management"
type: concept
tags: [domain-a]
created: 2026-01-15
updated: 2026-01-15
related: [wiki/entities/acme-pam-suite, wiki/entities/globex-mfa-connector, wiki/concepts/zero-standing-privilege]
---

## Definition
Privileged Access Management (PAM) is the set of controls, tools, and processes used to secure, monitor, and audit accounts with elevated system access.

## Why It Matters
Privileged accounts are the highest-value target for attackers because they bypass normal access restrictions. Weak PAM controls are a recurring root cause in breach post-mortems.

## Key Components or Subtypes
- Credential vaulting and rotation
- Session recording and monitoring
- Just-in-time elevation
- [[wiki/concepts/zero-standing-privilege|Zero standing privilege]] models

## Regulatory Context
See fictional [[wiki/regulations/xyz-framework-2024|XYZ Framework 2024]] §2-1 through §2-3 (fictional, format demonstration only).

## Connected Pages
- [[wiki/entities/acme-pam-suite|Acme PAM Suite]] — example vendor implementation.
- [[wiki/entities/globex-mfa-connector|Globex MFA Connector]] — supporting MFA integration.
- [[wiki/concepts/zero-standing-privilege|Zero Standing Privilege]] — related architectural pattern.
