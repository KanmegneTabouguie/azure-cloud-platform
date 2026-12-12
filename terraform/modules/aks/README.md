# modules/aks — reusable ephemeral AKS cluster

Renders one cluster per the ADR-0003 design. Consumed by `clusters/primary` and `clusters/secondary`.

**Creates:** an ephemeral RG (tagged `layer=ephemeral`), the AKS cluster (Free tier, CNI Overlay +
Cilium, Entra RBAC, local accounts off, OIDC + Workload Identity), and:

| Node pool | Kind | Scale | Purpose |
|---|---|---|---|
| `platform` (default) | on-demand | fixed (2) | platform stack — stability floor |
| `spot` | Spot | 0→N autoscale | enterprise/startup workloads (tolerate the AKS spot taint) |
| `fallback` | on-demand | 0→1 autoscale | absorbs workloads only when Spot capacity = 0 |

**Per-cluster identity (recreated every apply — new OIDC issuer URL):** UAMIs + federated credentials
for `eso`, `app`, `cert-manager`, `external-dns`, plus role assignments — Key Vault Secrets User (eso,
app), DNS Zone Contributor (cert-manager, external-dns) — and AcrPull on the kubelet identity.
Output `workload_identity_client_ids` → annotate each k8s ServiceAccount.

**Disk:** `os_disk_size_gb` 30-64, `Managed` (D2as_v5 has no temp disk → Ephemeral OS unavailable).
The Standard-vs-Premium disk SKU is not exposed by the AKS resource; the cost lever here is the size.
