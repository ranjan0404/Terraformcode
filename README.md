# ☁️ Azure Infrastructure with Terraform 🚀

[![Terraform Version](https://img.shields.io/badge/Terraform-1.5%2B-purple.svg)](https://www.terraform.io/)
[![Azure Provider](https://img.shields.io/badge/azurerm-4.80.0-blue.svg)](https://registry.terraform.io/providers/hashicorp/azurerm/)
[![Security](https://img.shields.io/badge/Gitleaks-Enabled-brightgreen.svg)](https://github.com/gitleaks/gitleaks)

---

## 📋 Overview

This repository contains modular Infrastructure as Code (IaC) written in **Terraform** to provision and manage Microsoft Azure infrastructure. It follows a clean **Parent-Child Module Architecture**, decoupling reusable resource definitions (`Child/`) from environment configurations (`QA/`).

### 🛠️ Key Infrastructure Components Provisioned:
- 📂 **Resource Groups** (`azurerm_resource_group`)
- 💾 **Storage Accounts** (`azurerm_storage_account`)
- 🌐 **Virtual Networks & Subnets** (`azurerm_virtual_network`, `azurerm_subnet`)
- 🌍 **Public IP Addresses** (`azurerm_public_ip`)
- 🔌 **Network Interface Cards** (`azurerm_network_interface`)
- 💻 **Linux Virtual Machines** (`azurerm_linux_virtual_machine`)

---

## 📁 Directory Structure

```text
Terraformcode/
├── 📁 Child/                       # 🧱 Reusable child module library
│   ├── 📂 Resource/                # 📦 Azure Resource Group module
│   │   └── main.tf
│   ├── 📂 Storageaccount/          # 💾 Azure Storage Account module
│   │   └── main.tf
│   ├── 📂 Virtualnetwork/          # 🌐 Azure Virtual Network module
│   │   └── main.tf
│   ├── 📂 Subnet/                  # 🌐 Azure Subnet module
│   │   └── main.tf
│   ├── 📂 PIP/                     # 🌍 Azure Public IP module
│   │   └── main.tf
│   ├── 📂 NIC/                     # 🔌 Azure Network Interface module (Subnet & PIP data lookup)
│   │   └── main.tf
│   └── 📂 VirtualMachine/          # 💻 Azure Linux Virtual Machine module (NIC data lookup)
│       └── main.tf
│
├── 📁 QA/                          # 🧪 QA Environment deployment definition
│   ├── main.tf                  # ⚡ Root module invoking child modules with dependency ordering
│   ├── provider.tf              # 🔌 AzureRM provider configuration (v4.80.0)
│   ├── variable.tf              # 📌 Input variable definitions
│   ├── .gitleaks.toml           # 🛡️ Secret detection configuration
│   └── gitleaks-report.json     # 🔍 Security audit scan report
│
├── 📄 .gitignore                   # 🙈 Git ignore rules for state and cache files
└── 📄 README.md                    # 📖 Project documentation
```

---

## 🏗️ Architecture & Module Dependencies

The root deployment (`QA/main.tf`) invokes child modules dynamically using Terraform's `for_each` meta-argument. Explicit dependency controls (`depends_on`) ensure resources are created in proper sequence:

```mermaid
graph TD
    RG["📂 Resource Group Module"] --> STR["💾 Storage Account Module"]
    RG --> VNET["🌐 Virtual Network Module"]
    RG --> PIP["🌍 Public IP Module"]
    VNET --> Subnet["🌐 Subnet Module"]
    Subnet --> NIC["🔌 Network Interface Module"]
    PIP --> NIC
    NIC --> VM["💻 Virtual Machine Module"]
```

---

## 🧩 Module Breakdown

| 🛠️ Module Path | 📦 Resource Type | 📝 Description |
| :--- | :--- | :--- |
| `Child/Resource` | `azurerm_resource_group` | 📂 Manages Azure Resource Groups |
| `Child/Storageaccount` | `azurerm_storage_account` | 💾 Provisions Blob/File Storage accounts |
| `Child/Virtualnetwork` | `azurerm_virtual_network` | 🌐 Creates Virtual Networks (VNet) |
| `Child/Subnet` | `azurerm_subnet` | 🌐 Creates Subnets inside existing VNets |
| `Child/PIP` | `azurerm_public_ip` | 🌍 Allocates Public IP addresses |
| `Child/NIC` | `azurerm_network_interface` | 🔌 Configures Network Interfaces bound to Subnets and PIPs |
| `Child/VirtualMachine` | `azurerm_linux_virtual_machine` | 💻 Deploys Ubuntu Linux Virtual Machines |

---

## ⚡ Prerequisites

Before deploying, make sure you have installed and configured:

- 🧰 **[Terraform CLI](https://developer.hashicorp.com/terraform/downloads)** (v1.5+)
- ☁️ **[Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli)**
- 🛡️ **[Gitleaks](https://github.com/gitleaks/gitleaks)** (optional, for credential leakage scanning)
- 🔑 An active **Azure Subscription** with contributor permissions.

---

## 🚀 Usage & Deployment Guide

### 1️⃣ Authenticate to Azure 🔑

Log in to your Azure account using the Azure CLI:

```bash
az login
az account set --subscription "<YOUR_SUBSCRIPTION_ID>"
```

### 2️⃣ Navigate to Environment Directory 📁

```bash
cd QA
```

### 3️⃣ Prepare Environment Variables (`terraform.tfvars`) 📝

Create a `terraform.tfvars` file inside the `QA/` directory with your infrastructure configuration map:

```hcl
Resources = {
  rg1 = {
    name     = "rg-qa-eastus-001"
    location = "East US"
  }
}

Storages = {
  stg1 = {
    name                     = "stqaeastus001"
    resource_group_name      = "rg-qa-eastus-001"
    location                 = "East US"
    account_tier             = "Standard"
    account_replication_type = "LRS"
  }
}

VNETS = {
  vnet1 = {
    name                = "vnet-qa-eastus-001"
    resource_group_name = "rg-qa-eastus-001"
    location            = "East US"
    address_space       = ["10.0.0.0/16"]
  }
}

Subnets = {
  sub1 = {
    name                 = "snet-qa-app"
    resource_group_name  = "rg-qa-eastus-001"
    virtual_network_name = "vnet-qa-eastus-001"
    address_prefixes     = ["10.0.1.0/24"]
  }
}

PIPS = {
  pip1 = {
    name                = "pip-qa-vm-001"
    location            = "East US"
    resource_group_name = "rg-qa-eastus-001"
    allocation_method   = "Static"
  }
}

NICS = {
  nic1 = {
    name                 = "nic-qa-vm-001"
    location             = "East US"
    resource_group_name  = "rg-qa-eastus-001"
    subnet_name          = "snet-qa-app"
    virtual_network_name = "vnet-qa-eastus-001"
    pip_name             = "pip-qa-vm-001"
  }
}

VMS = {
  vm1 = {
    name                            = "vm-qa-app-001"
    location                        = "East US"
    resource_group_name             = "rg-qa-eastus-001"
    nic_name                        = "nic-qa-vm-001"
    size                            = "Standard_B1s"
    admin_username                  = "azureuser"
    admin_password                  = "P@ssw0rd12345!" # Note: Use Azure Key Vault for secrets in production
    disable_password_authentication = false
    caching                         = "ReadWrite"
    storage_account_type            = "Standard_LRS"
  }
}

NAT = {}
```

### 4️⃣ Initialize & Deploy Infrastructure 🛠️

Initialize providers and modules:
```bash
terraform init
```

Preview infrastructure changes:
```bash
terraform plan
```

Apply and provision infrastructure:
```bash
terraform apply
```

To destroy provisioned resources:
```bash
terraform destroy
```

---

## 🛡️ Security & Best Practices

- 🔍 **Secret Protection**: Run Gitleaks before committing code to ensure credentials or connection strings are not exposed:
  ```bash
  gitleaks detect --verbose
  ```
- 🔒 **State File Security**: Ensure `.tfstate` and `.tfstate.backup` files are ignored in `.gitignore`. Configure remote backend storage (Azure Blob Storage with state locking) for production environments.
- 🔐 **Sensitive Data Management**: Avoid hardcoding plaintext passwords. Use **Azure Key Vault** or environment variables (`TF_VAR_*`).
