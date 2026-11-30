---
date: 2026-11-30
id: 20261130T012235Z
refs: 1954
title: Deploy the nonproduction policy token broker
impact: patch
---

Deploy a persistent signer and HTTPS gateway for scoped policy reads from the
protected demo workflow. The signer uses Infisical custody and reserves one
installation-token grant per verified run and attempt across restarts.
