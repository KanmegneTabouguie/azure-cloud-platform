# terraform/ — Infrastructure as Code

Four areas, separated by **lifecycle + state** (see [ADR-0003](../docs/adr/0003-hybrid-aks-architecture.md)):

| Dir | Lifecycle | tfstate | What |
|---|---|---|---|
| `bootstrap/` | once (by hand) | local | the remote-state storage account + container. Run once to create the backend the others use. |
| `foundation/` | **permanent** | remote (own key) | RG, VNet/subnets/NSG, ACR Basic, Key Vault, Azure DNS zone, Entra group `lab-admins`, **GitHub-Actions OIDC federation only**, budgets. **Survives every destroy.** |
| `modules/` | n/a | — | reusable modules: `aks`, `aks-nodepool`, `network`, `identity` (**per-cluster** fed-creds + AcrPull), `observability`, `security` |
| `clusters/primary/` | **EPHEMERAL** | remote (own key) | the daily work cluster — `apply` at session start, `destroy` at end. `profiles/*.tfvars` = sizing (`briques`/`plateforme`/`ai`). |
| `clusters/secondary/` | **EPHEMERAL** | remote (own key) | on-demand multi-cluster / DR cluster (roadmap S11). |

**Invariants**
- `foundation/` is **never** destroyed by the session lifecycle.
- Each cluster has its **own tfstate**, so `destroy` on one cluster cannot touch foundation or the
  other cluster.
- **Per-cluster identity** (OIDC issuer, federated credentials for ESO/app/cert-manager/external-dns,
  AcrPull) is recreated on **every** `apply` → it lives in `modules/identity`, **not** `foundation`
  (each apply mints a new OIDC issuer URL; see ADR-0003).
- `subscription_id` is read from a gitignored `terraform.tfvars` in each cluster dir.
