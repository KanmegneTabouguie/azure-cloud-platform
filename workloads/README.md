# workloads/ — the apps deployed onto the lab (deployment config ONLY)

App **source** lives in its own repo (`retrieva-app`, `ktayl-core`, `ktayl-*`). Here = Helm overlays /
Argo `Application` values that deploy the **CI-built images**. (Deployment-vs-code separation.)

| Dir | Workload | Identity | Notes |
|---|---|---|---|
| `enterprise/` | **ktayl** — `ktayl-core` monolith first; Go/Python/C# services only per **forcing-function** (ADR per extraction) | **Entra ID** OIDC | multi-tenant enterprise IS |
| `startup/` | **retrieva-app** (+ backend) | cloud-native | **RAG path + LiteLLM gateway**; HPA/KEDA; Argo Rollouts canary |

**Orthogonality:** enterprise vs startup is a **workload** concern; it is independent of the
Terraform **sizing** profile (`briques`/`plateforme`/`ai`). One cheap cluster runs either.
