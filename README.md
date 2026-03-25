# azure-secure-devops-pipeline

Production-grade secure DevOps pipeline on Azure, deployed as infrastructure-as-code with Terraform. Zero stored credentials — all authentication uses OIDC federation and managed identities.

## Architecture

![Architecture Diagram](docs/architecture.svg)

**Pipeline flow:** GitHub Actions → SAST/SCA scan (tfsec + Checkov) → Terraform plan → manual approval gate → Terraform apply → Docker build → Trivy container scan → push to ACR → AKS deployment.

**Identity model:** No secrets stored anywhere. GitHub Actions authenticates to Azure via OIDC workload identity federation. AKS pulls images from ACR via managed identity. AKS reads secrets from Key Vault via CSI driver with managed identity. Zero service principal passwords.

## What's deployed

| Resource | Name | Purpose |
|---|---|---|
| Resource Group | `rg-iam-cloud-engineer-prod` | All resources scoped here |
| Virtual Network | `vnet-iam-cloud-engineer` | 10.0.0.0/16 with AKS + PE subnets |
| NSG | `nsg-aks-iam-cloud-engineer` | Default-deny inbound, VNet + LB allow |
| Key Vault | `kv-iamce-*` | RBAC-only, private endpoint, purge-protected |
| Container Registry | `acriamce*` | Premium, private endpoint, content trust |
| AKS | `aks-iam-cloud-engineer` | Private cluster, Calico, Defender, RBAC |
| Log Analytics | `law-iam-cloud-engineer-*` | Container Insights + Defender logs |
| Alerts | CPU + memory | 85% threshold, 15-min window |
| GitHub OIDC | `sp-github-iam-cloud-engineer` | Federated creds for main + PR |

## Security controls

- **Private cluster** — AKS API server not exposed to internet
- **Private endpoints** — ACR and Key Vault accessible only via VNet
- **No admin accounts** — AKS local accounts disabled, Azure RBAC only
- **Network policy** — Calico enforces pod-to-pod traffic rules
- **Image scanning** — Trivy blocks CRITICAL/HIGH CVEs in pipeline
- **IaC scanning** — tfsec + Checkov fail the build on misconfigurations
- **Content trust** — ACR requires signed images
- **Key Vault CSI** — Secrets injected as volumes, never env vars
- **Microsoft Defender** — Runtime threat detection on AKS nodes
- **Ephemeral OS disks** — Node data doesn't persist across reboots

## Prerequisites

- Azure CLI (`az login`)
- Terraform >= 1.6.0
- GitHub repo with Actions enabled

## Deploy

```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values

terraform init
terraform plan
terraform apply
```

After apply, set these GitHub Actions secrets from the Terraform output:

```bash
AZURE_CLIENT_ID       # terraform output github_oidc_client_id
AZURE_TENANT_ID       # terraform output tenant_id
AZURE_SUBSCRIPTION_ID # terraform output subscription_id
ACR_NAME              # terraform output acr_login_server (without .azurecr.io)
```

## Pipeline stages

1. **Security scan** — tfsec + Checkov against Terraform code
2. **Terraform plan** — authenticated via OIDC, plan uploaded as artifact
3. **Terraform apply** — main branch only, requires `production` environment approval
4. **Build + scan + push** — Docker build → Trivy scan → ACR push

## Cost estimate

Running costs with default settings (2x Standard_D2s_v5 nodes):

| Resource | ~Monthly |
|---|---|
| AKS nodes (2x D2s_v5) | ~$140 |
| ACR Premium | ~$50 |
| Key Vault | ~$1 |
| Log Analytics (5GB) | ~$12 |
| **Total** | **~$203/mo** |

Scale to 1 node or use B-series VMs for dev/testing to cut costs.

## Tear down

```bash
terraform destroy
```
