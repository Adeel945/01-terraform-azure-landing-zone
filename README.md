  # Enterprise Azure Landing Zone with Terraform

![Terraform](https://img.shields.io/badge/Terraform-IaC-844FBA)
![Azure](https://img.shields.io/badge/Microsoft-Azure-0078D4)
![GitHub Actions](https://img.shields.io/badge/GitHub-Actions-2088FF)
![CI](https://github.com/Adeel945/01-terraform-azure-landing-zone/actions/workflows/terraform-ci.yml/badge.svg)

## Overview

This project demonstrates the design and deployment of an enterprise-style Microsoft Azure landing zone using Terraform.

The solution uses reusable Terraform modules and incorporates:

- Azure networking
- Network segmentation
- Network Security Groups
- Route tables
- Azure Key Vault
- Managed Identity
- Azure RBAC
- Azure Policy
- Log Analytics
- Azure Monitor
- Remote Terraform state
- Git version control
- GitHub Actions CI
- Passwordless Azure authentication using OpenID Connect

The goal of the project is to demonstrate practical Infrastructure as Code, cloud security, governance, monitoring and CI/CD engineering practices.

---

## Business Scenario

An organisation requires a repeatable Azure platform foundation that can support development, test and production workloads.

The platform should provide:

- Standardised Azure resource naming
- Environment separation
- Network segmentation
- Security controls
- Centralised Terraform state
- Azure RBAC
- Secure identity management
- Governance policies
- Monitoring and alerting
- Automated Terraform validation
- Passwordless CI authentication
- Version-controlled infrastructure

Terraform is used to make the platform declarative, repeatable and auditable.

---

## Architecture

The current development environment implements the following architecture:

```text
GitHub Repository
        |
        v
GitHub Actions
        |
        | OIDC Authentication
        v
Microsoft Entra ID
        |
        v
Azure Subscription
        |
        +--------------------------------+
        |                                |
        v                                v
Terraform State RG                  Platform RG
rg-tfstate-portfolio-uks           rg-portfolio-platform-dev-uks
        |                                |
        v                                |
Azure Storage Account                   |
        |                                |
        v                                |
tfstate Container                       |
        |                                |
        v                                |
dev.terraform.tfstate                   |
                                         |
                                         v
                               vnet-portfolio-dev-uks
                                         |
                        +----------------+----------------+
                        |                |                |
                        v                v                v
                    Web Subnet       App Subnet       Data Subnet
                   10.20.10.0/24    10.20.20.0/24   10.20.30.0/24
                        |                |                |
                       NSG              NSG              NSG
                        |                |                |
                   Route Table      Route Table      Route Table
                        |                |                |
                        +----------------+----------------+
                                         |
                         +---------------+---------------+
                         |               |               |
                         v               v               v
                     Key Vault     Managed Identity  Log Analytics
                         |               |               |
                         +---- RBAC -----+               |
                                                         v
                                                   Azure Monitor
                                                         |
                                                         v
                                                   Action Group
                                                         |
                                                         v
                                                   Email Alert
```

## Architecture Diagram

The following diagram illustrates the deployed Azure landing zone architecture.

![Azure Landing Zone Architecture](docs/architecture.png)

---

## Terraform Repository Structure

```text
01-terraform-azure-landing-zone/
|
├── .github/
│   └── workflows/
│       └── terraform-ci.yml
|
├── docs/
│   └── screenshots/
|
├── environments/
│   ├── dev/
│   ├── test/
│   └── prod/
|
├── modules/
│   ├── monitoring/
│   ├── network/
│   ├── resource-group/
│   └── security/
|
├── .gitignore
└── README.md
```

---

## Requirements

### Local Software

The following tools are required for local development:

- Terraform CLI
- Azure CLI
- Git
- GitHub CLI
- Visual Studio Code
- PowerShell 7

Optional but recommended:

- HashiCorp Terraform VS Code extension
- Azure VS Code extensions
- TFLint
- Checkov
- Trivy

---

## Azure Requirements

An Azure subscription is required.

The user performing the initial deployment requires sufficient permissions to create:

- Resource Groups
- Virtual Networks
- Subnets
- Network Security Groups
- Route Tables
- Storage Accounts
- Key Vault
- Managed Identities
- Azure Policy assignments
- Log Analytics workspaces
- Azure Monitor resources
- Azure RBAC assignments

Terraform backend access requires:

```text
Storage Blob Data Contributor
```

on the Terraform state storage account.

---

## GitHub Requirements

The repository uses GitHub Actions.

The following repository variables are configured:

```text
AZURE_CLIENT_ID
AZURE_TENANT_ID
AZURE_SUBSCRIPTION_ID

TFSTATE_RESOURCE_GROUP
TFSTATE_STORAGE_ACCOUNT
TFSTATE_CONTAINER
```

The following GitHub Secret is configured:

```text
TF_ALERT_EMAIL
```

Sensitive values are not stored directly in the repository.

---

## Terraform Modules

### Resource Group Module

Location:

```text
modules/resource-group
```

Creates the Azure Resource Group used by the platform.

Outputs include:

- Resource Group name
- Resource Group ID
- Azure location

---

## Network Module

Location:

```text
modules/network
```

Creates the core Azure networking architecture.

Resources include:

- Virtual Network
- Three application subnets
- Network Security Groups
- NSG associations
- NSG security rules
- Route tables
- Route table associations
- Service endpoints

### Addressing

| Network | CIDR |
|---|---|
| VNet | `10.20.0.0/16` |
| Web subnet | `10.20.10.0/24` |
| Application subnet | `10.20.20.0/24` |
| Data subnet | `10.20.30.0/24` |

---

## Three-Tier Network Design

The landing zone uses separate network tiers for web, application and data workloads.

### Web Tier

Inbound HTTPS is permitted to the web tier:

```text
Internet
   |
TCP 443
   |
Web Subnet
10.20.10.0/24
```

### Application Tier

Application traffic is restricted to traffic originating from the web subnet:

```text
Web Subnet
10.20.10.0/24
      |
   TCP 8080
      |
Application Subnet
10.20.20.0/24
```

### Data Tier

SQL traffic is restricted to traffic originating from the application subnet:

```text
Application Subnet
10.20.20.0/24
      |
   TCP 1433
      |
Data Subnet
10.20.30.0/24
```

This demonstrates network segmentation between application tiers.

---

## Network Security Groups

Each subnet has its own Network Security Group.

Implemented rules include:

| Tier | Source | Destination | Port |
|---|---|---|---|
| Web | Internet | Web subnet | TCP 443 |
| App | Web subnet | App subnet | TCP 8080 |
| Data | App subnet | Data subnet | TCP 1433 |

NSGs are associated with their corresponding subnet through Terraform.

---

## Route Tables

Each subnet has a dedicated Azure Route Table.

Current route tables provide the foundation for future:

- Hub-and-spoke routing
- Azure Firewall integration
- Forced tunnelling
- Network Virtual Appliances
- Custom user-defined routes

---

## Service Endpoints

Subnets are configured with Azure service endpoints for:

```text
Microsoft.Storage
Microsoft.KeyVault
```

This provides a foundation for restricting Azure PaaS access through approved virtual networks.

---

## Terraform Remote State

Terraform state was migrated from local storage into Azure Blob Storage.

Architecture:

```text
rg-tfstate-portfolio-uks
        |
        v
Azure Storage Account
        |
        v
tfstate Container
        |
        v
dev.terraform.tfstate
```

The backend uses Azure AD authentication rather than storage account keys.

Terraform state files are excluded from Git.

---

## Remote State Security

The Terraform backend was configured with:

- Azure Blob Storage
- HTTPS-only communication
- TLS 1.2 minimum
- Blob public access disabled
- Azure AD authentication
- Azure RBAC

The Terraform identity is assigned:

```text
Storage Blob Data Contributor
```

This enables Terraform to read and modify the state blob without requiring storage account keys.

Azure Blob Storage also provides Terraform backend locking through blob leases to help prevent concurrent state modifications.

---

## Security Module

Location:

```text
modules/security
```

The security module deploys:

- Azure Key Vault
- User Assigned Managed Identity
- RBAC assignment

---

## Azure Key Vault

The landing zone includes an Azure Key Vault configured to use Azure RBAC authorization.

Key Vault provides the foundation for centrally managing:

- Application secrets
- Credentials
- Certificates
- Secure configuration

Sensitive values are not stored directly in Terraform source code.

---

## Managed Identity

A User Assigned Managed Identity is provisioned:

```text
id-portfolio-dev-uks
```

The identity is assigned:

```text
Key Vault Secrets User
```

against the project Key Vault.

This allows workloads using the identity to retrieve secrets without requiring application passwords or embedded credentials.

---

## Azure RBAC

Role-Based Access Control is used throughout the project.

RBAC controls include:

- Terraform backend access
- Managed Identity access to Key Vault
- GitHub Actions access to Azure
- Azure deployment permissions

This demonstrates least-privilege identity design.

---

## Azure Policy

A subscription-level Azure Policy assignment is deployed using Terraform.

The policy requires the following tag:

```text
Environment
```

with the value:

```text
dev
```

This demonstrates governance enforcement using Infrastructure as Code.

---

## Resource Tagging Strategy

Resources use a common tagging strategy.

Example:

```text
Environment = dev
Project     = Azure Landing Zone
ManagedBy   = Terraform
Owner       = Adeel
CostCentre  = Portfolio
Repository  = 01-terraform-azure-landing-zone
```

Tags provide:

- Environment identification
- Ownership
- Cost allocation
- Resource organisation
- Infrastructure management information

---

## Monitoring Module

Location:

```text
modules/monitoring
```

The monitoring module deploys:

- Log Analytics Workspace
- Azure Monitor Action Group
- Azure Service Health Activity Log Alert

---

## Log Analytics

Workspace:

```text
law-portfolio-dev-uks
```

Retention:

```text
30 days
```

The workspace provides a central location for Azure monitoring and logging capabilities.

---

## Azure Monitor Action Group

Action Group:

```text
ag-portfolio-dev-uks
```

The Action Group contains an email receiver.

The actual email address is provided through a sensitive Terraform variable and GitHub Secret.

It is not committed to the repository.

---

## Service Health Alert

An Azure Activity Log Alert monitors:

```text
ServiceHealth
```

events affecting the Azure subscription.

The alert is connected to the Azure Monitor Action Group.

This provides notification of Azure platform incidents that could affect deployed workloads.

---

## CI/CD

Terraform validation is automated through GitHub Actions.

Workflow:

```text
.github/workflows/terraform-ci.yml
```

The CI process runs when:

- Code is pushed to `main`
- A Pull Request targets `main`

Pipeline flow:

```text
Git Push / Pull Request
          |
          v
Checkout Repository
          |
          v
Setup Terraform
          |
          v
Azure Login using OIDC
          |
          v
terraform fmt -check
          |
          v
terraform init
          |
          v
terraform validate
          |
          v
terraform plan
          |
          v
Pass / Fail
```

Automatic `terraform apply` is deliberately not enabled.

Infrastructure changes require a separate controlled deployment step after the Terraform plan has been reviewed.

---

## Passwordless GitHub Authentication

GitHub Actions authenticates to Azure using OpenID Connect.

Authentication flow:

```text
GitHub Actions
      |
      | OIDC Token
      v
Microsoft Entra ID
      |
      v
Federated Credential
      |
      v
Service Principal
      |
      v
Azure RBAC
```

This removes the requirement to store a long-lived Azure client secret in GitHub.

Federated credentials are configured for:

- Main branch CI
- Pull Request validation

---

## GitHub Actions Security

The workflow requests:

```yaml
permissions:
  contents: read
  id-token: write
```

`contents: read` allows the workflow to checkout the repository.

`id-token: write` allows GitHub Actions to request an OIDC token for authentication to Microsoft Entra ID.

No Azure service principal password is stored in GitHub.

---

## Local Deployment Workflow

Local development follows this process:

```text
Write Terraform
      |
      v
terraform fmt
      |
      v
terraform validate
      |
      v
terraform plan
      |
      v
Review Plan
      |
      v
terraform apply
      |
      v
Azure CLI Verification
      |
      v
terraform plan
      |
      v
Zero Drift Confirmation
```

---

## Terraform Commands

From the repository root:

```powershell
terraform fmt -recursive .
```

Move into the development environment:

```powershell
cd .\environments\dev
```

Initialise:

```powershell
terraform init
```

Validate:

```powershell
terraform validate
```

Plan:

```powershell
terraform plan
```

Apply:

```powershell
terraform apply
```

---

## Backend Initialisation

The development backend uses:

```text
Resource Group:
rg-tfstate-portfolio-uks

Storage Account:
Environment-specific storage account

Container:
tfstate

State Key:
dev.terraform.tfstate
```

Backend values can be supplied during:

```powershell
terraform init
```

using `-backend-config` arguments.

---

## Environment Configuration

The repository separates reusable modules from environment configuration.

```text
environments/
├── dev/
├── test/
└── prod/
```

The Development environment is currently implemented.

The Test and Production directories provide the intended structure for future environment deployments.

---

## Sensitive Configuration

The real:

```text
terraform.tfvars
```

file is excluded from Git.

The repository instead contains:

```text
terraform.tfvars.example
```

to document required values.

Sensitive configuration includes:

- Subscription configuration
- Tenant configuration
- Monitoring notification email

---

## Validation

Terraform was validated using:

```powershell
terraform validate
```

Deployment plans were reviewed using:

```powershell
terraform plan
```

After deployment, Terraform was run again and returned:

```text
No changes. Your infrastructure matches the configuration.
```

This confirmed that the Terraform state matched the deployed Azure infrastructure.

---

## Azure CLI Verification

Azure CLI was independently used to verify:

- Resource Groups
- Virtual Network
- Subnets
- Network Security Groups
- NSG security rules
- NSG associations
- Route tables
- Route table associations
- Service endpoints
- Key Vault
- Managed Identity
- RBAC assignments
- Azure Policy
- Log Analytics Workspace
- Action Groups
- Service Health alert
- Terraform backend storage
- Remote state blob

---

## CI Validation

The GitHub Actions workflow successfully completed:

```text
Checkout Repository
Setup Terraform
Azure Login
Terraform Format Check
Terraform Init
Terraform Validate
Terraform Plan
```

The successful pipeline demonstrates automated infrastructure validation using GitHub Actions and Azure OIDC authentication.

---

## Security Controls

The project implements the following security controls:

- Terraform state excluded from Git
- `.tfvars` excluded from Git
- Terraform plan files excluded from Git
- `.terraform` working directory excluded from Git
- Remote Terraform state
- HTTPS-only backend storage
- TLS 1.2 minimum
- Blob public access disabled
- Azure AD backend authentication
- Azure RBAC
- Managed Identity
- Azure Key Vault
- Network Security Groups
- Three-tier subnet segmentation
- Azure Policy
- Sensitive Terraform variables
- GitHub Secrets
- GitHub OIDC authentication
- No long-lived Azure client secret in GitHub

---

## Cost Considerations

This project was deliberately designed to minimise Azure costs.

The landing zone does not currently deploy expensive always-on services such as:

- Azure Virtual Machines
- Azure Firewall
- Azure Bastion
- NAT Gateway
- Application Gateway
- Azure Kubernetes Service

Those services are better demonstrated in dedicated workload projects where their functionality can be properly exercised.

Log Analytics can generate charges based on data ingestion.

The project therefore avoids sending unnecessary high-volume diagnostic data into the workspace.

---

## Destroying Infrastructure

Before destroying resources, always review:

```powershell
terraform plan -destroy
```

Then:

```powershell
terraform destroy
```

The Terraform backend should be treated separately because it contains the remote state required to manage the environment.

The backend should not be deleted before the workload infrastructure has been safely destroyed or migrated.

---

## Git Strategy

The repository uses incremental commits to provide traceability.

Examples include:

```text
Build initial Azure landing zone foundation

Add enterprise network segmentation and routing

Move Terraform state to Azure remote backend

Add Azure security and governance controls

Add Azure monitoring and service health alerting

Move monitoring email to sensitive variable

Add Terraform GitHub Actions CI pipeline

Add comprehensive project documentation
```

This creates a clear history of how the platform evolved.

---

## Key Engineering Decisions

### Why Terraform?

Terraform provides declarative Infrastructure as Code, repeatable deployments and version-controlled Azure infrastructure.

### Why Modules?

Modules separate reusable infrastructure components from individual environments.

This makes the same components reusable for Dev, Test and Production.

### Why Remote State?

Remote state provides a centralised source of truth and supports collaboration between engineers.

### Why Azure RBAC?

RBAC allows identities to receive only the permissions required for their role.

### Why Managed Identity?

Managed Identity allows Azure workloads to authenticate without storing application credentials.

### Why Key Vault?

Key Vault provides centralised and controlled storage for sensitive configuration.

### Why OIDC?

OIDC removes long-lived Azure credentials from GitHub Actions.

### Why Network Segmentation?

Separating web, application and data tiers reduces unnecessary east-west connectivity.

### Why CI Validation?

Automated formatting, validation and planning detect infrastructure problems before deployment.

### Why No Automatic Apply?

Automatic apply was deliberately excluded so infrastructure changes can be reviewed before deployment.

This provides a safer separation between CI validation and controlled infrastructure changes.

---

## Troubleshooting Experience

During implementation, several realistic engineering issues were encountered and resolved.

These included:

- Terraform module output mismatches
- Duplicate Terraform resources
- Azure Storage data-plane permissions
- RBAC propagation delays
- Terraform remote-state migration
- Azure Policy parameter requirements
- Terraform provider deprecation warnings
- Terraform module integration
- Git configuration and `.gitignore`
- GitHub Actions configuration
- OIDC federated identity subject matching
- CI authentication to Azure
- Configuration drift verification

These troubleshooting scenarios provided practical experience across Terraform, Azure, Microsoft Entra ID and GitHub Actions.

---

## Lessons Learned

This project reinforced several Infrastructure as Code principles:

- Infrastructure should be version controlled.
- Terraform plans should be reviewed before deployment.
- State should not be stored in Git.
- Remote state should be used for team environments.
- Sensitive values should not be hard-coded.
- Managed identities should be preferred over stored credentials.
- OIDC should be preferred over long-lived CI credentials.
- RBAC should follow least-privilege principles.
- Cloud governance should be deployed through code.
- Monitoring should be part of the platform design.
- Deployments should be independently verified.
- Git commits should be small and meaningful.
- CI should validate infrastructure before deployment.

---

## Current Project Scope

Implemented:

- Development environment
- Resource Group module
- Networking module
- Security module
- Monitoring module
- Terraform remote state
- Azure RBAC
- Azure Policy
- GitHub Actions CI
- Azure OIDC authentication

Designed for future extension:

- Test environment
- Production environment

---

## Future Improvements

Potential future enhancements include:

- Hub-and-spoke networking
- Azure Firewall
- Private Endpoints
- Private DNS Zones
- Azure Bastion
- NAT Gateway
- Defender for Cloud
- Azure Policy initiatives
- Management Groups
- TFLint
- Checkov
- Trivy
- Infracost
- Dev/Test/Prod pipelines
- GitHub Environment approvals
- Controlled Terraform Apply workflow
- Automated testing
- Private connectivity to PaaS services
- Centralised diagnostic settings

These are intentionally left as future enhancements rather than adding unnecessary complexity or cost to this portfolio environment.

---

## Skills Demonstrated

This project demonstrates practical experience with:

- Microsoft Azure
- Terraform
- Infrastructure as Code
- Terraform modules
- Terraform remote state
- Azure Networking
- VNets
- Subnets
- Network Security Groups
- Route Tables
- Azure Storage
- Azure RBAC
- Microsoft Entra ID
- Managed Identity
- Azure Key Vault
- Azure Policy
- Azure Monitor
- Log Analytics
- Activity Log Alerts
- Git
- GitHub
- GitHub Actions
- OpenID Connect
- CI/CD
- Cloud Security
- Cloud Governance
- Infrastructure troubleshooting

---

# Deployment Evidence

The screenshots below demonstrate successful deployment, validation and verification of the Azure landing zone.

## GitHub Actions CI

Successful Terraform validation pipeline using GitHub Actions and Azure OIDC authentication.

![GitHub Actions](docs/screenshots/01-github-actions-success.png)

---

## Terraform Validation

Terraform confirms the deployed infrastructure matches the configuration with no drift.

![Terraform Plan](docs/screenshots/02-terraform-no-drift.png)

---

## Azure Resource Group

Resource group containing all platform resources.

![Resource Group](docs/screenshots/03-resource-group.png)

---

## Virtual Network

Three-tier virtual network with Web, Application and Data subnets.

![Virtual Network](docs/screenshots/04-vnet-subnets.png)

---

## Azure Key Vault

Azure Key Vault configured with Azure RBAC.

![Key Vault](docs/screenshots/05-key-vault.png)

---

## Managed Identity

User Assigned Managed Identity used for secure authentication.

![Managed Identity](docs/screenshots/06-managed-identity.png)

---

## Log Analytics Workspace

Centralised monitoring workspace used by Azure Monitor.

![Log Analytics](docs/screenshots/07-log-analytics.png)

---

## Azure Monitoring

Azure Service Health Activity Log Alert connected to an Action Group.

![Monitoring](docs/screenshots/08-monitoring.png)

---

## Terraform Remote State

Terraform backend stored securely in Azure Blob Storage.

![Remote State](docs/screenshots/09-remote-state.png)

---

## Author

**Adeel**

Azure / Cloud Infrastructure Engineering Portfolio                                                 