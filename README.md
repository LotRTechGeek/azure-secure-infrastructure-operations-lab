# Azure Secure Infrastructure & Operations Lab

> **Status: 🚧 In Progress**

A hands-on Microsoft Azure infrastructure and operations project focused on identity, networking, storage security, governance, monitoring, troubleshooting and Infrastructure as Code.

The lab was initially built and tested manually to develop a practical understanding of Azure administration. Existing resources were then adopted into Terraform using a brownfield import workflow, with each Terraform plan reviewed before changes were applied.

## Key Technologies

- Microsoft Azure
- Microsoft Entra ID
- Azure RBAC
- Azure Virtual Networks
- Network Security Groups
- Azure Blob Storage
- Azure Policy
- Azure Monitor
- Azure Activity Log
- Action Groups
- Azure CLI
- Terraform

## Current Architecture

```text
rg-azure-ops-lab
│
├── vnet-azure-ops-lab
│   ├── snet-management
│   │   └── nsg-management
│   │       └── SSH restricted to approved /32 source
│   │
│   └── snet-workload
│       └── nsg-workload
│
├── Azure Storage Account
│   ├── HTTPS only / TLS 1.2
│   ├── Public Blob access disabled
│   ├── Network default: Deny
│   ├── Approved management IP
│   ├── snet-management allowed
│   ├── Blob soft delete: 7 days
│   └── Container soft delete: 7 days
│
├── Azure Policy governance
│
└── Azure Monitor / Activity Log
    └── Action Group
        └── Email notification
```

## Terraform Brownfield Adoption

Rather than immediately rebuilding the lab with Terraform, the existing manually created Azure infrastructure was brought under Terraform management in controlled stages.

### Workflow

```text
Inspect live Azure configuration
        ↓
Write matching Terraform configuration
        ↓
terraform fmt
        ↓
terraform validate
        ↓
Define import blocks
        ↓
terraform plan
        ↓
Review imports and configuration drift
        ↓
Reconcile Terraform configuration
        ↓
terraform apply
        ↓
terraform plan
        ↓
No changes
```

### Resources Currently Managed by Terraform

- Resource Group
- Virtual Network
- Management subnet
- Workload subnet
- Management Network Security Group
- Workload Network Security Group
- Management subnet-to-NSG association
- Workload subnet-to-NSG association
- Azure Storage Account
- Storage Account network rules

## Terraform Drift Detection

During the initial subnet import, Terraform detected that applying the configuration would change:

```text
default_outbound_access_enabled
false → true
```

on both existing subnets.

Rather than applying the change, the Terraform configuration was corrected to explicitly preserve the existing setting:

```hcl
default_outbound_access_enabled = false
```

The subsequent plan showed:

```text
4 to import
0 to add
0 to change
0 to destroy
```

The resources were then safely imported without modifying the live Azure infrastructure.

A final:

```bash
terraform plan
```

returned:

```text
No changes. Your infrastructure matches the configuration.
```

This demonstrated the importance of reviewing Terraform plans carefully before applying changes to existing infrastructure.

## Terraform-Managed Governance Improvement

After importing `nsg-workload`, Terraform was used to apply the lab's standard governance tags:

```text
Project      = Azure Infrastructure Operations Lab
Environment  = Lab
Purpose      = AZ-104 Practical Learning
```

Terraform proposed only a single in-place update:

```text
0 to add
1 to change
0 to destroy
```

After applying the tags, another `terraform plan` confirmed:

```text
No changes. Your infrastructure matches the configuration.
```

This represented the first intentional change to the manually created environment after bringing it under Terraform management.

## Storage Security

The Azure Storage Account is configured with:

- Standard locally redundant storage (LRS)
- Hot access tier
- HTTPS-only access
- Minimum TLS 1.2
- Public Blob access disabled
- OAuth authentication preferred by default
- Storage firewall default action set to `Deny`
- An explicitly permitted management IP
- `snet-management` permitted through the Storage firewall
- Azure Services network bypass
- Seven-day Blob soft-delete retention
- Seven-day container soft-delete retention
- Standard project governance tags

The existing Storage Account and its network rules were imported into Terraform with:

```text
2 to import
0 to add
0 to change
0 to destroy
```

After import, the final Terraform plan returned:

```text
No changes. Your infrastructure matches the configuration.
```

## Azure Policy Governance

Azure Policy was used to enforce the presence of an `Environment` tag within the lab.

A deliberately non-compliant Network Security Group deployment was attempted without the required tag.

Azure correctly prevented the deployment with:

```text
RequestDisallowedByPolicy
```

This provided a controlled test showing that the governance policy was operating as intended.

## Monitoring & Alerting

Azure Monitor was configured to detect failed administrative operations within the lab environment.

```text
Failed Administrative Operation
        ↓
Azure Activity Log
        ↓
Azure Monitor Alert
        ↓
Action Group
        ↓
Email Notification
```

The deliberate Azure Policy violation generated a failed administrative event.

The configured Azure Monitor alert fired and the associated Action Group successfully delivered an email notification.

This validated the complete:

```text
Logging → Detection → Alerting → Notification
```

workflow.

## Troubleshooting Highlights

The project has included troubleshooting and resolving:

- Azure resource-provider registration
- Azure Policy parameter configuration
- Policy-denied resource deployments
- Azure management-plane vs Blob data-plane permissions
- Terraform provider schema differences
- Deprecated AzureRM provider arguments
- Brownfield Terraform configuration drift
- Azure CLI installation and authentication
- Terraform working-directory mistakes
- Existing Azure resource imports
- Storage network-rule reconciliation
- NSG and subnet association imports

## Repository Structure

```text
azure-secure-infrastructure-operations-lab/
├── README.md
└── terraform/
    ├── .gitignore
    ├── .terraform.lock.hcl
    ├── imports.tf
    ├── main.tf
    ├── outputs.tf
    ├── providers.tf
    ├── terraform.tfvars.example
    └── variables.tf
```

The following local Terraform files are excluded from version control:

```text
.terraform/
*.tfstate
*.tfstate.*
*.tfvars
```

The sanitised:

```te*t
terraform.tfvars.example
```

is*included so that the project configuration can be understood without publishing environment-specific values.

## Key Learning

This project is deliberately focused on operating and troubleshooting Azure rather than simply deploying resources.

One of the strongest lessons has been learning how to transition manually created infrastructure into Infrastructure as Code safely.

The workflow has become:

> **Build it. Test it. Break it safely. Understand it. Fix it. Automate it. Verify it.**

Terraform is treated as an engineering tool rather than simply a deployment mechanism:

```text
terraform fmt
        ↓
terraform validate
        ↓
terraform plan
        ↓
READ THE PLAN
        ↓
terraform apply
        ↓
Verify
```

## AWS and Azure

Working across both AWS and Azure is helping develop an understanding of how the two platforms approach similar infrastructure, security and operational requirements.

Examples include:

```text
AWS                         Azure

IAM                         Entra ID / Azure RBAC
VPC                         Virtual Network
Security Groups             Network Security Groups
S3                          Blob Storage
CloudTrail                  Activity Log
CloudWatch                  Azure Monitor
SNS                         Action Groups
Terraform AWS Provider      Terraform AzureRM Provider
```

These are conceptual comparisons rather than exact feature-for-feature equivalents.

## Status / Next Steps

**🚧 Project 4 remains in progress.**

Planned next steps include:

- Expanding Terraform coverage to additional Azure resources
- Bringing additional governance and monitoring configuration under Infrastructure as Code
- Expanding RBAC automation
- Improving architecture and troubleshooting documentation
- Continuing AWS-to-Azure operational comparisons
- Adding further controlled validation and recovery testing