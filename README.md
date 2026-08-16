# ☁️ Azure Infrastructure with Terraform 🚀 ✨

[![Terraform Version](https://img.shields.io/badge/Terraform-1.5%2B-purple.svg)](https://www.terraform.io/)
[![Azure Provider](https://img.shields.io/badge/azurerm-4.80.0-blue.svg)](https://registry.terraform.io/providers/hashicorp/azurerm/)
[![Security](https://img.shields.io/badge/Gitleaks-Enabled-brightgreen.svg)](https://github.com/gitleaks/gitleaks)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## 📋 Overview 💡

This repository contains production-ready, modular Infrastructure as Code (IaC) written in **Terraform** to provision and manage Microsoft Azure resources ☁️. It follows a clean **Parent-Child Module Architecture** 🏛️, decoupling reusable resource module definitions (`Child/` 🧱) from environment-specific configurations (`QA/` 🧪).

### 🛠️ Key Infrastructure Components Provisioned 🏗️:
- 📂 **Resource Groups** (`azurerm_resource_group`) - 📦 Logical containers for Azure resources.
- 💾 **Storage Accounts** (`azurerm_storage_account`) - 🗄️ Blob and file storage capabilities.
- 🌐 **Virtual Networks & Subnets** (`azurerm_virtual_network`, `azurerm_subnet`) - 🔀 Isolated private networking layer.
- 🌍 **Public IP Addresses** (`azurerm_public_ip`) - 📍 Dynamic or Static public IPs for VM connectivity.
- 🔌 **Network Interface Cards** (`azurerm_network_interface`) - 🔗 Attached to subnets with dynamic public IP references via data lookups.
- 💻 **Linux Virtual Machines** (`azurerm_linux_virtual_machine`) - 🐧 Ubuntu Linux VMs configured with dynamic NIC references.

---

## 📁 Directory Structure 🗂️

```text
Terraformcode/
├── 📁 Child/                       # 🧱 Reusable child module library
│   ├── 📂 Resource/                # 📦 Azure Resource Group module
│   │   └── 📄 main.tf
│   ├── 📂 Storageaccount/          # 💾 Azure Storage Account module
│   │   └── 📄 main.tf
│   ├── 📂 Virtualnetwork/          # 🌐 Azure Virtual Network module
│   │   └── 📄 main.tf
│   ├── 📂 Subnet/                  # 🌐 Azure Subnet module
│   │   └── 📄 main.tf
│   ├── 📂 PIP/                     # 🌍 Azure Public IP module
│   │   └── 📄 main.tf
│   ├── 📂 NIC/                     # 🔌 Azure Network Interface module (Data lookup for Subnet & PIP)
│   │   └── 📄 main.tf
│   └── 📂 VirtualMachine/          # 💻 Azure Linux Virtual Machine module (Data lookup for NIC)
│       └── 📄 main.tf
│
├── 📁 QA/                          # 🧪 QA Environment deployment root
│   ├── 📄 main.tf                  # ⚡ Main entry point invoking child modules with dependency ordering
│   ├── 📄 provider.tf              # 🔌 AzureRM provider configuration (azurerm ~> 4.80.0)
│   ├── 📄 variable.tf              # 📌 Input variable definitions
│   ├── 🛡️ .gitleaks.toml           # 🔒 Secret detection rule configuration
│   └── 🔍 gitleaks-report.json     # 📊 Security audit scan report
│
├── 📄 .gitignore                   # 🙈 Git ignore rules for state files, credentials, & cache
└── 📄 README.md                    # 📖 Detailed project documentation
```

---

## 🏗️ Architecture & Module Dependencies 📐

The root deployment (`QA/main.tf` ⚡) invokes child modules dynamically using Terraform's `for_each` meta-argument 🔄. Explicit dependency controls (`depends_on` 🔗) and data source lookups ensure resources are created in precise topological order 🎯:

```mermaid
graph TD
    RG["📂 Resource Group Module 📦"] --> STR["💾 Storage Account Module 🗄️"]
    RG --> VNET["🌐 Virtual Network Module 🔀"]
    RG --> PIP["🌍 Public IP Module 📍"]
    VNET --> Subnet["🌐 Subnet Module 🕸️"]
    Subnet --> NIC["🔌 Network Interface Module 🔗"]
    PIP --> NIC
    NIC --> VM["💻 Virtual Machine Module 🐧"]
```

---

## 🧩 Child Module Specifications 📋

Each child module accepts a map object via `for_each` 🔄 to create multiple instances cleanly without code duplication 🎯.

| 🛠️ Module Path | 📦 Resource Type | 🔑 Required Attributes per Map Entry |
| :--- | :--- | :--- |
| `Child/Resource` 📂 | `azurerm_resource_group` | `name`, `location` 📍 |
| `Child/Storageaccount` 💾 | `azurerm_storage_account` | `name`, `resource_group_name`, `location`, `account_tier`, `account_replication_type` ⚙️ |
| `Child/Virtualnetwork` 🌐 | `azurerm_virtual_network` | `name`, `resource_group_name`, `location`, `address_space` 🗺️ |
| `Child/Subnet` 🌐 | `azurerm_subnet` | `name`, `resource_group_name`, `virtual_network_name`, `address_prefixes` 🕸️ |
| `Child/PIP` 🌍 | `azurerm_public_ip` | `name`, `location`, `resource_group_name`, `allocation_method` 📌 |
| `Child/NIC` 🔌 | `azurerm_network_interface` | `name`, `location`, `resource_group_name`, `subnet_name`, `virtual_network_name`, `pip_name` 🔗 |
| `Child/VirtualMachine` 💻 | `azurerm_linux_virtual_machine` | `name`, `location`, `resource_group_name`, `nic_name`, `size`, `admin_username`, `admin_password` 🔑, `disable_password_authentication`, `caching`, `storage_account_type` 💽 |

---

## ⚡ Prerequisites 🛠️

Ensure the following tools are installed and configured on your machine before running 🚀:

- 1️⃣ 🧰 **[Terraform CLI](https://developer.hashicorp.com/terraform/downloads)** `v1.5.0` or higher.
- 2️⃣ ☁️ **[Azure CLI](https://learn.microsoft.com/en-us/cli/azure/install-azure-cli)** `v2.50.0` or higher.
- 3️⃣ 🛡️ **[Gitleaks](https://github.com/gitleaks/gitleaks)** for scanning sensitive data before git commits.
- 4️⃣ 🔑 An active **Azure Subscription** with `Contributor` or `Owner` role assignments.

---

## 🚀 Deployment Guide 📝

### 1️⃣ Authenticate with Azure 🔑 ☁️

Open your terminal 🖥️ and sign in to your Azure account:

```bash
az login
```

If you have multiple subscriptions, set your target subscription ID 🎯:

```bash
az account set --subscription "<YOUR_SUBSCRIPTION_ID>"
```

### 2️⃣ Navigate to the Target Environment 📁 🧪

```bash
cd QA
```

### 3️⃣ Create `terraform.tfvars` 📝 ⚙️

Create a `terraform.tfvars` file inside the `QA/` directory with your infrastructure parameter mappings 🗺️:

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
    admin_password                  = "P@ssw0rd12345!" # ⚠️ Note: Store secrets in Azure Key Vault in production
    disable_password_authentication = false
    caching                         = "ReadWrite"
    storage_account_type            = "Standard_LRS"
  }
}

NAT = {}
```

### 4️⃣ Provision Infrastructure 🛠️ 🎉

**⚙️ Initialize Terraform provider & child modules:**
```bash
terraform init
```

**🔍 Validate configuration syntax:**
```bash
terraform validate
```

**📊 Generate & review execution plan:**
```bash
terraform plan
```

**🚀 Apply and build resources on Azure:**
```bash
terraform apply -auto-approve
```

---

## 🧹 Teardown Infrastructure 💥

To destroy all provisioned Azure resources in the environment 🗑️:

```bash
terraform destroy -auto-approve
```

---

## 🛡️ Security & Governance 🔐

- 🔍 **Secret Protection**: Run Gitleaks before committing code to ensure credentials or connection strings are not exposed:
  ```bash
  gitleaks detect --verbose
  ```
- 🙈 **State File Hygiene**: Ensure `.tfstate` and `.tfstate.backup` files remain git-ignored. Use an **Azure Storage Account Remote Backend** ☁️ with state locking 🔒 for team environments.
- 🔑 **Credential Management**: Avoid committing `terraform.tfvars` containing passwords. Store secrets in **Azure Key Vault** 🔐 or reference them using `TF_VAR_*` environment variables 🌐.

---

## 📄 License 📜

This repository is licensed under the [MIT License](LICENSE). ✨
