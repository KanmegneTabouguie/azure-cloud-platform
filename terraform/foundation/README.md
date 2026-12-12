# terraform/foundation — the PERMANENT layer (own tfstate, survives every destroy)

Creates everything that must outlive the daily cluster rebuild. **Never** destroyed by the session
lifecycle.

| Resource | Role |
|---|---|
| RG `rg-platform-foundation` | holds the permanent resources |
| VNet + nodes subnet + NSG | the network ephemeral clusters attach to |
| **ACR Basic** | image registry (the main ~5 €/mo permanent cost) |
| **Key Vault** (RBAC auth) | secrets; read by ESO/app via Workload Identity |
| **Azure DNS zone** | external-dns writes records to the ephemeral IP each morning |
| Entra group `lab-admins` | granted cluster-admin via Azure RBAC in `modules/aks` |
| **GitHub-Actions OIDC** (app + SP + fed-creds main/PR + Contributor + User Access Admin) | zero-secret CI |
| Token RG `rg-ai-tokens` | isolates Azure OpenAI → clean 20 € token budget |
| Budgets | infra ≤30 € (tag-scoped, alerts 20/25/30) · tokens ≤20 € (RG-scoped) |

**Explicitly NOT created:** Container Insights, Log Analytics workspace, Microsoft Defender for
Containers — log ingestion silently eats the budget (ADR-0004). Observability is in-cluster.

```bash
cd terraform/foundation
# terraform.tfvars (gitignored): subscription_id, acr_name, key_vault_name (globally-unique)
terraform init \
  -backend-config="resource_group_name=rg-platform-state" \
  -backend-config="storage_account_name=<bootstrap SA>" \
  -backend-config="container_name=tfstate" \
  -backend-config="key=foundation.tfstate" \
  -backend-config="use_azuread_auth=true"
terraform plan        # review — this is permanent
terraform apply
```

After apply: set the GitHub repo variable `AZURE_CLIENT_ID` = `terraform output github_oidc_client_id`
(+ `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`) and add yourself to the `lab-admins` Entra group.
**DNS delegation:** point `azlab.kanmegne.com` NS records (at your registrar/Cloudflare) to the zone's
name servers (`terraform output` → the zone, then `az network dns zone show ... -o json`).
