# ☁️ azure-cloud-platform — ephemeral AKS lab (Enterprise + Startup)

[![Docs](https://img.shields.io/badge/docs-docs.kanmegne.com-2e7d32?logo=readthedocs&logoColor=white)](https://docs.kanmegne.com)
[![Terraform Plan](https://github.com/cloudkanmegnelab/azure-cloud-platform/actions/workflows/terraform-plan.yml/badge.svg)](https://github.com/cloudkanmegnelab/azure-cloud-platform/actions/workflows/terraform-plan.yml)
[![Deploy Docs](https://github.com/cloudkanmegnelab/azure-cloud-platform/actions/workflows/deploy-docs.yml/badge.svg)](https://github.com/cloudkanmegnelab/azure-cloud-platform/actions/workflows/deploy-docs.yml)
[![IaC: Terraform](https://img.shields.io/badge/IaC-Terraform-7B42BC?logo=terraform&logoColor=white)](https://www.terraform.io/)
[![Azure AKS](https://img.shields.io/badge/Azure-AKS-0078D4?logo=microsoftazure&logoColor=white)](https://azure.microsoft.com/products/kubernetes-service)
[![idle cost](https://img.shields.io/badge/idle%20cost-~%E2%82%AC5%2Fmo-success)](docs/adr/0004-cost-and-budget-model.md)

> A **hybrid, ephemeral Azure Kubernetes Service platform** — destroyed after every ~8h session and
> recreated on demand by Terraform, so infra costs ≈ €0 when idle (**≤30 € infra + ≤20 € tokens/mo**).
> *"Détruire plutôt qu'arrêter : ce qui n'existe pas ne coûte rien."* The cloud-native / GitOps /
> SRE / FinOps mastery lab for a **Software Engineer — Cloud & AI Platform Engineering** profile.

📘 **Live docs → [docs.kanmegne.com](https://docs.kanmegne.com)** · 🏢 **Org → [cloudkanmegnelab](https://github.com/cloudkanmegnelab)**

**Start here:** [`docs/00-master-plan.md`](docs/00-master-plan.md) — the canonical overview.
Roadmap: [`docs/learning-roadmap.md`](docs/learning-roadmap.md) · role coverage:
[`docs/role-competency-matrix.md`](docs/role-competency-matrix.md) · operate/debug:
[`docs/operator-notes.md`](docs/operator-notes.md).

## Three layers (ADR-0002)
- **Contabo VPS** (`shared-infra/`, Docker Compose) — always-on **showcase**, identity = Authentik.
- **Azure AKS** (this repo) — ephemeral **lab**, identity = **Microsoft Entra ID**, maximize
  Azure-native where free/cheap, self-host obs + ingress by default.
- **App source repos** (`retrieva-app`, `ktayl-core`, `ktayl-*`) — code built + CI-imaged, deployed
  here via GitOps. This repo holds **deployment config only**, never app source.

## Workloads
- **Startup → `retrieva-app`** (cloud-native + RAG + LiteLLM gateway).
- **Enterprise → ktayl (Entra ID)** — `ktayl-core` monolith first; polyglot services extracted only
  when a **forcing function** justifies it, each with an ADR.

## Repo layout
```
terraform/   bootstrap · foundation(permanent) · modules · clusters/{primary,secondary}(ephemeral)
platform/    argocd · ingress(Traefik) · cert-manager · external-secrets · external-dns · kyverno · observability · backstage
workloads/   enterprise(ktayl/Entra) · startup(retrieva/RAG+LiteLLM)
gitops/      Argo CD Application/ApplicationSet + cluster registrations
.github/workflows/  oidc-login · terraform-plan · lab-up · lab-down · nightly-destroy · cost-report
scripts/     up · down · check-orphans · cost-report · bootstrap · validate · seed-restore
docs/        adr/ · runbooks/ · 00-master-plan · learning-roadmap · role-competency-matrix
```

## Lifecycle
```bash
./scripts/up.sh primary plateforme     # terraform apply the ephemeral cluster (a session)
#   ... work: GitOps deploy, labs, incident drill, a demo ...
./scripts/down.sh primary              # dump data → terraform destroy (verifies layer=ephemeral) → €0
./scripts/check-orphans.sh             # disks / public IPs / MC_* RGs left behind
```
Sizing profiles (`briques`/`plateforme`/`ai`) are a Terraform concern, **orthogonal** to the
enterprise/startup **workload** profile.

## Cost guardrails (ADR-0004)
Two separate budgets (infra ≤30 €, tokens ≤20 €) with alerts 20/25/30; **Container Insights /
Log Analytics / Defender OFF**; Spot workload pool + on-demand platform pool; 30–64 GB Standard SSD
disks. The real guard is **`down.sh` + `nightly-destroy@21h` + `check-orphans`** — alerts only warn.

> **Status:** foundation **applied** (landing zone — ACR · Key Vault · DNS delegated `azlab.kanmegne.com` ·
> Entra OIDC · budgets) · CI live · docs at [docs.kanmegne.com](https://docs.kanmegne.com).
> **~€5/mo permanent, €0 nodes** (no cluster running). Next: **S3** — first ephemeral cluster.
> Session logs: [`docs/sessions/`](docs/sessions/).
