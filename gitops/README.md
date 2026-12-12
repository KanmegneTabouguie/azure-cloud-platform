# gitops/ — Argo CD Application / ApplicationSet definitions

| Dir | What |
|---|---|
| `applications/` | Argo CD `Application` / `ApplicationSet` manifests (point at `platform/` then `workloads/`) |
| `clusters/` | cluster registrations (`primary`, `secondary`) for multi-cluster Argo CD (roadmap S11) |

The **app-of-apps root** lives here; it installs `platform/` first, then `workloads/`. This is the
single entry point a freshly-applied cluster syncs from each morning.
