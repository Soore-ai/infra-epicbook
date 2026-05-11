# infra-epicbook

> Two-tier Azure infrastructure for the EpicBook application — provisioned with Terraform and deployed via Azure DevOps CI/CD pipeline.

---

## Overview

This repo contains the Infrastructure as Code (IaC) and CI/CD pipeline configuration for deploying the EpicBook application on Microsoft Azure. The architecture separates the frontend and backend onto dedicated Linux VMs within a shared virtual network, with all resources provisioned and version-controlled through Terraform.

A key architectural decision made during this project: **migrated from Azure Database for MySQL (PaaS) to a VM-hosted MySQL instance** on the backend VM, eliminating PaaS cost overhead and removing managed service constraints during deployment.

---

## Architecture

```
Azure Resource Group: rg-epicbook
│
├── Virtual Network: vnet-epicbook (10.0.0.0/16)
│   └── Subnet: subnet-epicbook (10.0.1.0/24)
│
├── Network Security Group: nsg-epicbook
│   ├── Inbound Allow: SSH  (port 22,  priority 100)
│   └── Inbound Allow: HTTP (port 80,  priority 110)
│
├── FRONTEND TIER
│   ├── Public IP (Static, Standard SKU): pip-epicbook-frontend
│   ├── NIC: nic-epicbook-frontend  ──► NSG association
│   └── Linux VM: vm-epicbook-frontend
│       ├── Size: Standard_B1s
│       ├── OS: Ubuntu 22.04 LTS
│       └── Auth: SSH key (no password login)
│
└── BACKEND TIER
    ├── Public IP (Static, Standard SKU): pip-epicbook-backend
    ├── NIC: nic-epicbook-backend  ──► NSG association
    └── Linux VM: vm-epicbook-backend
        ├── Size: Standard_B1s
        ├── OS: Ubuntu 22.04 LTS
        ├── Auth: SSH key (no password login)
        └── MySQL (VM-hosted, replacing Azure DB PaaS)
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| Cloud Provider | Microsoft Azure |
| Infrastructure as Code | Terraform (HCL) |
| CI/CD | Azure Pipelines (`azure-pipelines.yml`) |
| Compute | Azure Linux VMs — Ubuntu 22.04 LTS (Standard_B1s) |
| Networking | VNet, Subnet, NSG, Static Public IPs, NICs |
| Database | MySQL (VM-hosted on backend) |
| Auth | SSH key authentication (password login disabled) |

---

## Repository Structure

```
infra-epicbook/
├── main.tf                  # All Azure resources — VNet, NSG, frontend VM, backend VM
├── variables.tf             # Input variables (location, admin_username, ssh_public_key_path)
├── outputs.tf               # Outputs (frontend/backend public IPs, VM names)
├── provider.tf              # AzureRM provider and backend configuration
├── .terraform.lock.hcl      # Dependency lock file for reproducible builds
├── azure-pipelines.yml      # CI/CD pipeline — automates terraform plan/apply on push
└── .gitignore               # Excludes .tfstate, .tfvars, and sensitive files
```

---

## What This Project Demonstrates

- **Two-tier IaC architecture** — frontend and backend separated into dedicated VMs with independent NICs and static public IPs, all defined in Terraform
- **Security hardening** — SSH key authentication enforced (`admin_ssh_key` block); password login disabled at VM level; NSG rules limit inbound access to SSH and HTTP only
- **Architectural decision-making** — identified cost and complexity issues with Azure DB PaaS mid-project, switched to VM-hosted MySQL, and restructured Terraform resources accordingly
- **CI/CD automation** — Azure Pipelines YAML pipeline automates infrastructure provisioning on every push to main
- **Production naming conventions** — consistent resource naming (`rg-`, `vnet-`, `subnet-`, `nsg-`, `pip-`, `nic-`, `vm-` prefixes) across all resources

---

## Infrastructure Provisioning

### Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.0
- [Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli) authenticated to an active subscription
- SSH key pair generated locally (path referenced by `var.ssh_public_key_path`)

### Deploy Manually

```bash
# Authenticate with Azure
az login

# Initialise Terraform and download provider plugins
terraform init

# Preview all resources to be created
terraform plan

# Provision infrastructure
terraform apply

# Retrieve public IPs after apply
terraform output
```

### Deploy via CI/CD

Push to the `main` branch triggers the Azure Pipelines pipeline defined in `azure-pipelines.yml`. The pipeline runs `terraform init`, `terraform plan`, and `terraform apply` using Azure service principal credentials stored as pipeline secret variables.

---

## Key Decision: VM-Hosted MySQL vs Azure PaaS

The original design used **Azure Database for MySQL (Flexible Server)** as a managed PaaS database. During the project this was replaced with **MySQL installed directly on the backend VM** for two reasons:

1. **Cost** — Azure Database for MySQL Flexible Server carries significant cost even at minimum SKU. Running MySQL on the already-provisioned `Standard_B1s` backend VM adds no additional Azure spend.
2. **Control** — Removing the PaaS dependency eliminated configuration constraints and provisioning delays that were blocking the deployment in the internship environment.

This required removing the `azurerm_mysql_flexible_server` and related resource blocks from `main.tf` and updating `variables.tf` to remove PaaS-specific inputs.

---

## Security Notes

- SSH is the only remote access method — password authentication is disabled at the VM level via the `admin_ssh_key` block
- NSG rules use explicit priority ordering (100, 110) — no wildcard allow-all rules
- No credentials, `.tfvars`, or `.tfstate` files are committed — covered by `.gitignore`

---

## Author

**Ed Eguaikhide**
DevOps Engineer | AWS & Azure | Terraform | CI/CD
[LinkedIn](https://linkedin.com/in/ed-eguaikhide) · [Portfolio](https://sites.google.com/view/edeguaikhide) · [GitHub](https://github.com/Soore-ai)

---

*Built as part of the DMI DevOps Micro-Internship Cohort 2 (2026)*
