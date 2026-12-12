# platform/ — the GitOps-managed platform layer

Installed onto a cluster by the **Argo CD app-of-apps** (not by Terraform). **Self-hosted by
default**; managed Azure equivalents are run only as *variant* sessions with a cost note
([ADR-0004](../docs/adr/0004-cost-and-budget-model.md)).

| Dir | Component | Role |
|---|---|---|
| `argocd/` | Argo CD | GitOps engine + app-of-apps root |
| `ingress/` | Traefik (Gateway API) | one gateway, no per-app LoadBalancer |
| `cert-manager/` | cert-manager | DNS-01 **wildcard** cert, restored from Key Vault **before** start |
| `external-dns/` | external-dns | reconciles records into the permanent Azure DNS zone each morning |
| `external-secrets/` | ESO | Azure Key Vault → k8s secrets via Workload Identity |
| `kyverno/` | Kyverno | policy (default-deny, image provenance) |
| `observability/` | Prometheus + Grafana (**default**); Loki/Tempo = **stretch** | in-cluster metrics/dashboards (no Log Analytics) |
| `backstage/` | Backstage | optional IDP |

The daily-rebuild seams (external-dns, cert restore-before-start, ESO→Key Vault) are what make the
platform come up clean every morning — see ADR-0003 §Daily-rebuild realities.
