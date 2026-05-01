# Azure Bicep Module Repository

A library of reusable, tested Azure Bicep modules with individual GitHub Actions CI/CD pipelines.

---

## Modules

| Module | Description | Workflow |
|---|---|---|
| [virtual-network](modules/virtual-network/) | VNet with configurable subnets, NSG association, DDoS option | [![Module — Virtual Network](https://github.com/devkantin/Bicep-module-repo/actions/workflows/module-virtual-network.yml/badge.svg)](../../actions/workflows/module-virtual-network.yml) |
| [network-security-group](modules/network-security-group/) | NSG with fully configurable security rules | [![Module — NSG](https://github.com/devkantin/Bicep-module-repo/actions/workflows/module-network-security-group.yml/badge.svg)](../../actions/workflows/module-network-security-group.yml) |
| [storage-account](modules/storage-account/) | Secure storage — enforces TLS 1.2, HTTPS, no public blob access | [![Module — Storage Account](https://github.com/devkantin/Bicep-module-repo/actions/workflows/module-storage-account.yml/badge.svg)](../../actions/workflows/module-storage-account.yml) |
| [key-vault](modules/key-vault/) | Key Vault with RBAC or access policies, soft delete, purge protection | [![Module — Key Vault](https://github.com/devkantin/Bicep-module-repo/actions/workflows/module-key-vault.yml/badge.svg)](../../actions/workflows/module-key-vault.yml) |
| [linux-vm](modules/linux-vm/) | Ubuntu 22.04 Gen2 VM — SSH-only, managed identity, cloud-init support | [![Module — Linux VM](https://github.com/devkantin/Bicep-module-repo/actions/workflows/module-linux-vm.yml/badge.svg)](../../actions/workflows/module-linux-vm.yml) |
| [windows-vm](modules/windows-vm/) | Windows Server 2022 Gen2 VM — managed identity, auto-updates | [![Module — Windows VM](https://github.com/devkantin/Bicep-module-repo/actions/workflows/module-windows-vm.yml/badge.svg)](../../actions/workflows/module-windows-vm.yml) |
| [app-service](modules/app-service/) | Linux App Service Plan + Web App — HTTPS-only, TLS 1.2, HTTP/2 | [![Module — App Service](https://github.com/devkantin/Bicep-module-repo/actions/workflows/module-app-service.yml/badge.svg)](../../actions/workflows/module-app-service.yml) |
| [log-analytics](modules/log-analytics/) | Log Analytics Workspace — retention, quota, network access controls | [![Module — Log Analytics](https://github.com/devkantin/Bicep-module-repo/actions/workflows/module-log-analytics.yml/badge.svg)](../../actions/workflows/module-log-analytics.yml) |

---

## Repository Structure

```
modules/
└── <module-name>/
    ├── main.bicep                  # The reusable module
    └── tests/
        ├── deploy.test.bicep       # Test deployment wrapper
        └── validate.tests.ps1      # Pester 5 post-deployment assertions

.github/workflows/
├── _test-module.yml                # Reusable workflow (lint → security → deploy → test → cleanup)
├── validate-all.yml                # PR: lint + Checkov all modules + what-if summary
└── module-<name>.yml               # Per-module trigger → calls _test-module.yml
```

---

## Pipeline Flow

### On Pull Request (`validate-all.yml`)
```
Lint all modules (parallel)
  └─► Checkov security scan (matrix — all 8 modules)
  └─► What-If preview → posted as PR comment
```

### On Push to main / module changed (`module-<name>.yml`)
```
_test-module.yml
  ├─[1]─► Lint module + test wrapper
  ├─[2]─► Checkov security scan
  ├─[3]─► Create isolated test resource group  rg-btest-<module>-<run-id>
  ├─[4]─► Deploy test wrapper bicep
  ├─[5]─► Run Pester tests
  ├─[6]─► Upload + publish test results
  └─[7]─► Delete test resource group (always — even on failure)
```

Each module workflow is triggered **only** when its own files change, keeping CI fast.

---

## Using a Module

Reference directly from this repo:

```bicep
module vnet 'br/public:avm/res/network/virtual-network:0.1.0' = { ... }

// Or reference this repo directly via GitHub:
module vnet 'https://raw.githubusercontent.com/devkantin/Bicep-module-repo/main/modules/virtual-network/main.bicep' = {
  name: 'my-vnet'
  params: {
    name: 'vnet-prod'
    location: 'eastus'
    addressPrefixes: ['10.0.0.0/16']
    subnets: [
      { name: 'web',  addressPrefix: '10.0.1.0/24' }
      { name: 'data', addressPrefix: '10.0.2.0/24' }
    ]
  }
}
```

---

## GitHub Secrets Required

### Repository-level (or `dev` environment)

| Secret | Description |
|---|---|
| `AZURE_TENANT_ID` | Azure AD tenant ID |
| `AZURE_CLIENT_ID` | OIDC app registration client ID |
| `AZURE_SUBSCRIPTION_ID` | Azure subscription ID |

### Module-specific

| Secret | Module | Description |
|---|---|---|
| `TEST_SSH_PUBLIC_KEY` | linux-vm | SSH public key for test VM (`cat ~/.ssh/id_rsa.pub`) |
| `TEST_VM_PASSWORD` | windows-vm | Admin password for test VM (min 12 chars, upper+lower+number+symbol) |

### Configure OIDC

```bash
APP_ID=$(az ad app create --display-name "sp-bicep-modules-github" --query appId -o tsv)
az ad sp create --id $APP_ID
az role assignment create --assignee $APP_ID --role Contributor \
  --scope /subscriptions/<your-subscription-id>

az ad app federated-credential create --id $APP_ID --parameters '{
  "name": "github-bicep-modules-dev",
  "issuer": "https://token.actions.githubusercontent.com",
  "subject": "repo:devkantin/Bicep-module-repo:environment:dev",
  "audiences": ["api://AzureADTokenExchange"]
}'
```

---

## Module Parameters Reference

### virtual-network

| Parameter | Type | Default | Description |
|---|---|---|---|
| `name` | string | — | VNet name |
| `location` | string | RG location | Azure region |
| `tags` | object | `{}` | Resource tags |
| `addressPrefixes` | array | `['10.0.0.0/16']` | VNet address space |
| `subnets` | array | `[{name:'default', addressPrefix:'10.0.0.0/24'}]` | Subnet definitions |
| `enableDdosProtection` | bool | `false` | Enable DDoS protection plan |

### storage-account

| Parameter | Type | Default | Description |
|---|---|---|---|
| `name` | string | — | Storage account name (3–24 chars) |
| `skuName` | string | `Standard_LRS` | SKU |
| `kind` | string | `StorageV2` | Account kind |
| `accessTier` | string | `Hot` | Hot or Cool |
| `allowBlobPublicAccess` | bool | `false` | Public blob access |
| `minimumTlsVersion` | string | `TLS1_2` | Minimum TLS (locked to 1.2) |

### key-vault

| Parameter | Type | Default | Description |
|---|---|---|---|
| `name` | string | — | KV name (3–24 chars) |
| `enableRbacAuthorization` | bool | `true` | RBAC vs access policies |
| `softDeleteRetentionInDays` | int | `7` | 7–90 days |
| `enablePurgeProtection` | bool | `false` | Irreversible once enabled |

### linux-vm

| Parameter | Type | Default | Description |
|---|---|---|---|
| `name` | string | — | VM name |
| `adminUsername` | string | — | Admin username |
| `sshPublicKey` | string | — | SSH public key |
| `subnetId` | string | — | Subnet resource ID |
| `vmSize` | string | `Standard_B2s` | VM size |
| `enableManagedIdentity` | bool | `false` | System-assigned identity |

### app-service

| Parameter | Type | Default | Description |
|---|---|---|---|
| `planName` | string | — | App Service Plan name |
| `appName` | string | — | Web App name (globally unique) |
| `planSku` | string | `B1` | F1, B1–B3, S1–S3, P1v3–P3v3 |
| `linuxFxVersion` | string | `DOTNET|8.0` | Runtime stack |
| `httpsOnly` | bool | `true` | HTTPS enforcement |
| `enableManagedIdentity` | bool | `false` | System-assigned identity |
