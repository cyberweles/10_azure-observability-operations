# 10_azure-observability-operations

## Goal
Add a **minimal but correct observability layer** to the Azure Landing Zone built in Projects 07–09.

This project focuses on **operational visibility**, not advanced monitoring or SIEM.
The question answered here is:

> *“Can I see and operate what I deploy?”*

---

## Relationship to Projects 07–09
This repository completes a structured Cloud Engineer learning path:

- **Project 07 – Azure Landing Zone (IaC, Bicep)**  
  Infrastructure fundamentals (RG, VNet, NSG, Policy)

- **Project 08 – CI/CD for IaC (GitHub Actions + OIDC)**  
  Automated validation and deployment without secrets

- **Project 09 – Identity & RBAC (Managed Identity)**  
  Least-privilege access and identity-first design

- **Project 10 – Observability & Operations (this repo)**  
  Centralized logs and operational visibility

Together, Projects **07 → 10** represent a complete:
**build → deploy → secure → observe** lifecycle.

---

## What this project proves
- I can deploy a **Log Analytics Workspace via IaC**
- I understand **platform logs vs metrics**
- I can configure **Diagnostic Settings** correctly per resource type
- I know which resources **support logs only** vs **logs + metrics**
- I validate observability using **Azure CLI**, not the portal
- I avoid common pitfalls (unsupported metric export, wrong categories)

---

## Implemented scope (intentional minimum)

### Log Analytics
- Single **Log Analytics Workspace**
- Deployed into the same Resource Group
- 30-day retention
- Tagged according to governance policy

### Diagnostic Settings
Configured via Bicep for:

- **Network Security Group (NSG)**
  - Logs only:
    - `NetworkSecurityGroupEvent`
    - `NetworkSecurityGroupRuleCounter`
  - No metrics (not supported → avoids deployment failure)

- **Virtual Network (VNet)**
  - Logs:
    - `VMProtectionAlerts`
  - Metrics:
    - `AllMetrics`

All logs and metrics are sent to the centralized Log Analytics Workspace.

---

## What is intentionally NOT included
- Azure Monitor Alerts
- Dashboards / Workbooks
- Azure Sentinel / SIEM
- Application Insights
- VM-level telemetry

These are **extensions**, not baseline Cloud Engineer requirements.

---

## Repository structure
```
10_azure-observability-operations/
├── 00_docs/
├── 01_iac/
│   ├── bicep/
│   │   ├── main.bicep
│   │   └── modules/
│   │       └── observability.bicep
│   └── params/
│       └── dev.bicepparam
├── 02_ops/
│   └── scripts/
│       └── deploy.sh
├── README.md
└── project_structure.txt
```

---

## How to deploy
CLI-first, no portal interaction required.

```bash
bash 02_ops/scripts/deploy.sh dev
```

Deployment is executed at **subscription scope** and applies all observability resources via Bicep.

---

## Operational verification (CLI)
Examples used during validation:

```bash
# List Log Analytics workspaces
az monitor log-analytics workspace list -g rg-alz-dev-we-01 -o table

# Check diagnostic settings on NSG
az monitor diagnostic-settings list --resource <NSG_ID> -o table

# Check diagnostic settings on VNet
az monitor diagnostic-settings list --resource <VNET_ID> -o table

# List supported diagnostic categories
az monitor diagnostic-settings categories list --resource <RESOURCE_ID> -o jsonc
```

---

## Key takeaways
- Observability must respect **resource capabilities**
- Not all Azure resources support metric export
- Diagnostic Settings should be **explicit and minimal**
- CLI-based verification is essential for real operations
- Observability is part of infrastructure design, not an afterthought

---

## Final note
This project intentionally stops at **platform observability**.

Advanced log analytics and KQL exploration are handled separately.
Here, the focus is on **correct setup, correctness, and operability**.

---

**End of the 07 → 10 Cloud Engineering baseline path.**
