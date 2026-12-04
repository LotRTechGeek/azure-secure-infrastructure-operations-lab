# Azure Secure Infrastructure & Operations Lab

> **Status: ✅ Completed**

A hands-on Microsoft Azure infrastructure and operations project focused on identity, networking, storage security, governance, monitoring, troubleshooting and Infrastructure as Code.

The lab was initially built and tested manually to develop a practical understanding of Azure administration. Existing resources were then adopted into Terraform using a brownfield import workflow, with each Terraform plan reviewed before changes were applied.

As the project has developed, new resources and monitoring capabilities have also been provisioned directly through Terraform.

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
- Azure Monitor Action Groups
- Log Analytics
- Kusto Query Language (KQL)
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
│   ├── Container soft delete: 7 days
│   └── Blob diagnostic settings
│       ├── StorageRead
│       ├── StorageWrite
│       ├── StorageDelete
│       └── Transaction metrics
│
├── Azure RBAC
│   └── Group-based Reader assignment
│
├── Azure Policy governance
│   └── Require Environment tag
│
└── Azure Monitor
    ├── Activity Log alert
    │   └── Failed administrative operations
    │
    ├── Action Group
    │   └── Email notification
    │
    └── Log Analytics
        └── law-azure-ops-lab
            └── StorageBlobLogs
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

Existing resources were never imported blindly. Terraform plans were reviewed first and configuration differences were reconciled before the import was applied.

## Resources Currently Managed by Terraform

Terraform now manages:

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
- Azure RBAC Reader role assignment
- Azure Policy assignment
- Azure Monitor Action Group
- Azure Activity Log alert
- Log Analytics workspace
- Blob Storage diagnostic settings

This combines brownfield adoption of existing Azure resources with new resources subsequently provisioned directly through Terraform.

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

The same reconciliation-first approach was later used when importing RBAC, Azure Policy, the Azure Monitor Action Group and the Activity Log alert.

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

## Azure RBAC

Group-based least-privilege access was implemented using Azure RBAC.

The existing Reader role assignment was subsequently brought under Terraform management rather than recreated.

Terraform was used to reconcile the live Azure configuration with the Infrastructure as Code representation, followed by a clean plan confirming that no unintended changes were required.

This provided practical experience with:

- Group-based Azure authorization
- Role assignments
- Resource-group scope
- Least-privilege access
- Brownfield RBAC adoption through Terraform

## Azure Policy Governance

Azure Policy was used to enforce the presence of an `Environment` tag within the lab.

A deliberately non-compliant Network Security Group deployment was attempted without the required tag.

Azure correctly prevented the deployment with:

```text
RequestDisallowedByPolicy
```

This provided a controlled test showing that the governance policy was operating as intended.

The existing Policy assignment was later imported into Terraform.

During reconciliation, the Policy configuration was adjusted to preserve the existing non-compliance message before import. The final import completed with:

```text
1 to import
0 to add
0 to change
0 to destroy
```

A subsequent Terraform plan returned:

```text
No changes. Your infrastructure matches the configuration.
```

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

The existing Action Group and Activity Log alert were subsequently brought under Terraform management using the same brownfield import and drift-reconciliation workflow used elsewhere in the lab.

## Log Analytics

A Log Analytics workspace named:

```text
law-azure-ops-lab
```

was provisioned directly through Terraform using the `PerGB2018` pricing tier with 30-day retention.

The first deployment attempt failed because the Azure subscription was not registered for:

```text
Microsoft.OperationalInsights
```

Azure CLI was used to inspect the provider state:

```text
NotRegistered
```

The required resource provider was then registered and verified:

```text
Registered
```

After registration, the same Terraform deployment completed successfully:

```text
1 added
0 changed
0 destroyed
```

A subsequent Terraform plan confirmed:

```text
No changes. Your infrastructure matches the configuration.
```

This demonstrated that valid Terraform configuration alone does not guarantee that an Azure subscription is ready to deploy a particular service.

## Blob Storage Diagnostics

Blob Storage diagnostics were configured through Terraform and sent to the Log Analytics workspace.

The available Blob service diagnostic categories were inspected directly through the Azure Resource Manager API and included:

```text
StorageRead
StorageWrite
StorageDelete
Capacity
Transaction
```

The lab deliberately enabled:

```text
StorageRead
StorageWrite
StorageDelete
Transaction
```

The diagnostic setting targets the Blob service:

```text
stazureopslab26/blobServices/default
```

and sends telemetry to:

```text
law-azure-ops-lab
```

### End-to-End Monitoring Validation

Real Blob operations were then generated using Azure CLI with Microsoft Entra authentication.

These included:

```text
ListContainers
ListBlobs
GetBlob
```

An existing test Blob was downloaded:

```text
lab-data/azure-lab-test.txt.txt
```

The resulting telemetry was queried from Log Analytics using KQL through Azure CLI.

The `StorageBlobLogs` table successfully showed:

```text
AuthenticationType    OperationName     StatusCode
OAuth                 GetBlob           206
OAuth                 ListBlobs         200
OAuth                 ListContainers    200
```

The `GetBlob` record also contained the URI of the exact test Blob that had been downloaded.

This validated the complete monitoring path:

```text
Azure CLI
    ↓
Microsoft Entra / OAuth authentication
    ↓
Azure Blob Storage
    ↓
Diagnostic Setting
    ↓
Log Analytics Workspace
    ↓
StorageBlobLogs
    ↓
KQL Query
```

A final Terraform plan again confirmed zero configuration drift:

```text
No changes. Your infrastructure matches the configuration.
```

## Troubleshooting Highlights

The project has included troubleshooting and resolving:

- Azure resource-provider registration
- `Microsoft.OperationalInsights` provider registration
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
- RBAC import and reconciliation
- Azure Policy import and reconciliation
- Azure Monitor Action Group import
- Activity Log alert import and reconciliation
- Storage diagnostic-category discovery
- Log Analytics query tooling and Azure CLI extension usage
- End-to-end validation of Blob diagnostic telemetry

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

```text
terraform.tfvars.example
```

is included so that the project configuration can be understood without publishing environment-specific values.

## Key Learning

This project is deliberately focused on operating and troubleshooting Azure rather than simply deploying resources.

One of the strongest lessons has been learning how to transition manually created infrastructure into Infrastructure as Code safely, while also using Terraform to extend the environment once the existing configuration is understood.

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

The monitoring work has added another useful principle:

> **Deploying monitoring is not enough. Generate real activity, query the resulting telemetry and prove the monitoring path works end to end.**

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
CloudWatch Logs             Log Analytics
SNS                         Action Groups
Terraform AWS Provider      Terraform AzureRM Provider
```

These are conceptual comparisons rather than exact feature-for-feature equivalents.

One particularly noticeable Azure difference encountered during the project has been resource-provider registration. Services may require their associated Azure resource provider to be registered at subscription level before Terraform can deploy them.

## Project Status

**✅ Project 4 is complete.**

The Azure Secure Infrastructure & Operations Lab now provides a practical environment covering identity, networking, storage security, governance, monitoring, Infrastructure as Code and operational troubleshooting.

Completed milestones include:

- Implemented and tested group-based least-privilege Azure RBAC
- Built segmented Azure networking using subnets and Network Security Groups
- Secured Azure Blob Storage using Entra authorization, network restrictions and scoped data-plane permissions
- Validated Blob soft-delete protection through deletion and recovery testing
- Enforced resource governance using Azure Policy and deliberately tested a non-compliant deployment
- Built and validated Azure Activity Log monitoring with email notifications through Azure Monitor and Action Groups
- Expanded Terraform coverage across networking, Storage, RBAC, Policy and monitoring using brownfield imports and configuration reconciliation
- Provisioned Log Analytics through Terraform
- Configured Blob Storage diagnostic logging through Terraform
- Validated real Blob telemetry in `StorageBlobLogs`
- Used KQL to analyse operation types, authentication methods and HTTP status codes
- Created a controlled `BlobNotFound` failure and identified the resulting `404` operation in Log Analytics
- Diagnosed a KQL type mismatch where `StatusCode` required conversion from string to integer using `toint()`
- Maintained a clean zero-drift Terraform state after final deployment

### Controlled Failure Investigation

A deliberate request was made for a Blob that did not exist:

```text
definitely-does-not-exist.txt
```

Azure Storage returned:

```text
ErrorCode: BlobNotFound
```

The failed request was subsequently identified in Log Analytics:

```text
OperationName        GetBlob
StatusCode           404
StatusText           BlobNotFound
AuthenticationType   OAuth
```

The initial KQL filter attempted to compare `StatusCode` directly with a numeric value and returned a semantic type error because the field was represented as a string.

The query was corrected by explicitly converting the value:

```kusto
StorageBlobLogs
| extend StatusCodeNumber = toint(StatusCode)
| where StatusCodeNumber >= 400
| project TimeGenerated, OperationName, StatusCode, StatusText, AuthenticationType, Uri
| order by TimeGenerated desc
```

The corrected query successfully isolated the controlled `404 BlobNotFound` event.

This completed a practical troubleshooting workflow:

```text
Create controlled failure
        ↓
Observe client-side error
        ↓
Capture diagnostic telemetry
        ↓
Query Log Analytics
        ↓
Troubleshoot KQL data type
        ↓
Identify failed operation
        ↓
Correlate telemetry with the original incident
```

## Future Extension

The Azure environment will be retained as a learning foundation rather than dismantled at project completion.

A future multi-cloud container project may reuse selected Project 4 capabilities, including Microsoft Entra identity, Azure Blob Storage and monitoring, while running the application workload on AWS.

This allows Project 4 to remain complete while providing a foundation for later projects rather than continually expanding its original scope.