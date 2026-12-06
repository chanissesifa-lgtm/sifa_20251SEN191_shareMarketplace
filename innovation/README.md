# Phase VII Innovation: Interactive Marketplace Web Console

## Overview
This application provides a live web interface connected directly to the `GRP_20251SEN191_SIFA_MKT_DB` pluggable database (`SIFA_ADMIN` schema). It displays share offerings and recent `AUDIT_LOG` entries, and invokes PL/SQL procedures (`PRC_TOP_UP_INVESTOR_WALLET`) using parameterized calls.

## Tools & Versions
* **Python:** 3.x
* **Web Framework:** Flask
* **Oracle Driver:** `oracledb` (thin mode against Oracle Database 21c)

## Connection Setup (No Secrets Committed)
Set environment variables in PowerShell before starting the app (never hardcode passwords):

```powershell
$env:ORACLE_USER = "SIFA_ADMIN"
$env:ORACLE_PASSWORD = "<your_password>"
$env:ORACLE_DSN = "localhost:1521/GRP_20251SEN191_SIFA_MKT_DB"
python innovation\app.py

