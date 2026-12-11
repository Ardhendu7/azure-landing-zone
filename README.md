# Azure Landing Zone (Bicep)

A development landing-zone scaffold deployed to an existing Azure resource group using Bicep and GitHub Actions. The current deployment provisions a virtual network with management, workload, and identity subnets, network security groups, and an Azure Key Vault.

> **Scope:** This repository is currently configured for a `dev` deployment to `francecentral`. It is a learning and development baseline, not a complete production-ready Azure landing zone. Review the security and networking limitations below before using it for workloads.

## What is deployed

The entrypoint is [`infra/main.bicep`](infra/main.bicep), which calls:

- [`infra/modules/networking.bicep`](infra/modules/networking.bicep): one virtual network (`10.20.0.0/16` by default), with management (`10.20.1.0/24`), workload (`10.20.2.0/24`), and identity (`10.20.3.0/24`) subnets. Each subnet is associated with its own NSG.
- [`infra/modules/key-vault.bicep`](infra/modules/key-vault.bicep): a Standard Key Vault with Azure RBAC authorization, purge protection, and 90-day soft delete retention.

Resources receive common tags: `Environment`, `Project`, `ManagedBy`, and `CostCentre`.

The repository also contains [`infra/modules/policy-assignments.bicep`](infra/modules/policy-assignments.bicep), which defines resource-group policies for the allowed location and required environment tag. **This module is not currently called by `infra/main.bicep`, so those policies are not deployed by the workflows.**

## Repository layout

```text
.
├── .github/workflows/
│   ├── deploy-dev.yml       # Manual, main-branch deployment with What-If preview
│   └── pr-validation.yml    # Bicep compilation and parameter validation
└── infra/
    ├── main.bicep           # Resource-group deployment entrypoint
    ├── main.bicepparam      # Dev parameter values
    └── modules/
        ├── key-vault.bicep
        ├── networking.bicep
        └── policy-assignments.bicep
```

Generated ARM JSON files may appear after local Bicep builds; they are ignored by Git.

## Prerequisites

- An Azure subscription and an existing resource group named `rg-alz-dev-network-weu-001`.
- Azure CLI with Bicep support (`az bicep install`).
- A GitHub repository with a `main` branch.
- An Entra application or user-assigned managed identity configured for GitHub Actions OIDC federation.

The deployment uses resource-group-scope operations and does not create the resource group. Create the resource group in `francecentral` before running the workflow.

## GitHub Actions and OIDC setup

The `Deploy Dev` workflow is manually triggered with `workflow_dispatch`. It only runs from `main`, uses the GitHub environment named `azure-dev`, authenticates to Azure through `azure/login` and GitHub's OIDC token, validates and previews changes, then deploys the Bicep template.

1. In GitHub, create the `azure-dev` environment. Configure deployment branch restrictions to `main`; consider requiring reviewer approval before deployments.
2. Add these environment secrets to `azure-dev`:

   | Secret | Value |
   | --- | --- |
   | `AZURE_CLIENT_ID` | Client ID of the federated Entra application or managed identity |
   | `AZURE_TENANT_ID` | Entra tenant ID |
   | `AZURE_SUBSCRIPTION_ID` | Target subscription ID |

   The workflow currently reads these identifiers from GitHub `secrets`. It does not need a client secret.
3. Add a federated identity credential to the Entra identity:

   - Issuer: `https://token.actions.githubusercontent.com`
   - Audience: `api://AzureADTokenExchange`
   - Subject: `repo:<OWNER>/<REPOSITORY>:environment:azure-dev`

   Replace `<OWNER>` and `<REPOSITORY>` with the GitHub organization/user and repository names.
4. Grant the identity only the Azure permissions required for the deployment. The current entrypoint creates network resources and a Key Vault in the existing resource group. If you connect the policy module to the entrypoint, grant the additional permissions needed to create policy assignments at that scope.
5. Protect `main` with pull-request reviews and require the `Azure Landing Zone - PR Validation` status check.
6. From the repository's `main` branch, go to **Actions → Azure Landing Zone - Dev Deployment → Run workflow**. Review the What-If output before approving or allowing the deployment.

Pull-request validation does not request an Azure OIDC token and does not deploy infrastructure.

## Run locally

From the repository root, install/verify Bicep and compile the templates:

```sh
az bicep install
az bicep build --file infra/main.bicep
az bicep build --file infra/modules/networking.bicep
az bicep build --file infra/modules/policy-assignments.bicep
az bicep build-params --file infra/main.bicepparam
```

After signing in with `az login` and selecting the intended subscription, validate and preview against the existing development resource group:

```sh
az deployment group validate \
  --resource-group rg-alz-dev-network-weu-001 \
  --template-file infra/main.bicep \
  --parameters infra/main.bicepparam

az deployment group what-if \
  --resource-group rg-alz-dev-network-weu-001 \
  --template-file infra/main.bicep \
  --parameters infra/main.bicepparam
```

Deploy only after reviewing the preview:

```sh
az deployment group create \
  --name alz-dev-network-deployment \
  --resource-group rg-alz-dev-network-weu-001 \
  --template-file infra/main.bicep \
  --parameters infra/main.bicepparam \
  --output table
```

## Configuration

Update [`infra/main.bicepparam`](infra/main.bicepparam) to change the environment, Azure region, network address space/subnets, or Key Vault name. The Key Vault name must be globally unique and 3–24 characters. Keep the subnet ranges inside the virtual network address space and ensure they do not overlap with connected networks.

The current Bicep entrypoint allows only the `dev` environment. To add another environment, update the allowed values in `infra/main.bicep` and create an appropriately reviewed parameter file and GitHub environment/workflow configuration.

## Security notes and next steps

- The NSGs deny Internet-sourced inbound traffic and Internet-destined outbound traffic. They do not define application-specific allow rules, and the repository does not include a firewall, NAT gateway, routing, VPN, or ExpressRoute. Validate the resulting connectivity before deploying workloads.
- The Key Vault has `publicNetworkAccess` enabled with its network ACL default action set to `Deny` and the `AzureServices` bypass enabled. Private Endpoint connectivity is not yet configured. Treat this as a constrained initial configuration, not as private-only access.
- The policy assignment module is currently unused. Add it to the main entrypoint if you intend to enforce allowed locations and required environment tags, then validate the effects at the resource-group scope.
- The deployment workflow uses a fixed resource-group name, and the parameter file contains a sample Key Vault name. Review both for your subscription and naming conventions before deployment.
- Use GitHub environment protection and branch protections to reduce the chance of an unreviewed deployment. Do not commit credentials or tokens; the Azure login flow is intended to use OIDC federation.
