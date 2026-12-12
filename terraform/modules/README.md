# terraform/modules — the reusable module library

Dedicated, versionable modules consumed by the cluster dirs (and reusable in future projects). Keeping
the logic in modules — not inline per cluster — is what lets one definition render `primary`,
`secondary`, and any future cluster with only different inputs.

## Modules

| Module | Status | Purpose |
|---|---|---|
| `aks/` | ✅ built | a full ephemeral AKS cluster: two-pool design (on-demand platform + Spot workload + fallback), Entra RBAC, CNI Overlay + Cilium, OIDC/Workload Identity, **per-cluster** UAMIs + federated credentials (eso/app/cert-manager/external-dns) + AcrPull. See [`aks/README.md`](./aks/README.md). |
| `network/` | 🔜 roadmap | extract VNet/subnet/NSG from `foundation` for reuse across subscriptions |
| `registry/` | 🔜 roadmap | ACR + retention/geo-replication options |
| `keyvault/` | 🔜 roadmap | Key Vault (RBAC) + diagnostic settings |
| `github-oidc/` | 🔜 roadmap | the Entra app + federated credentials + role assignments (portable CI trust) |

> `foundation` is currently flat (resources inline) on purpose — it's applied once and rarely changes.
> The 🔜 modules are the extraction path **when a second project needs the same base** (the
> forcing-function rule applied to IaC: modularize for a real reuse need, not speculatively).

## Conventions for a module here
- `versions.tf` — `required_providers` only (**no** `provider` block — inherit from the caller).
- `variables.tf` — every input **typed**, with a `description` for non-obvious ones; sensible defaults.
- `outputs.tf` — expose what callers need (ids, names, the `get_credentials` hint, client ids).
- `README.md` — what it creates, the inputs that matter, and any Azure-specific gotcha.
- Keep it **env-agnostic**: no hardcoded names/regions; the caller (a cluster dir / a project) supplies them.

## Consuming a module
```hcl
module "aks" {
  source = "../../modules/aks"
  # inputs from foundation remote state + a sizing profile
}
```
See `clusters/primary/main.tf` for the reference wiring (remote-state → module inputs → outputs).
