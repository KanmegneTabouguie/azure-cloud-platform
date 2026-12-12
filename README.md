# azure-cloud-platform — ephemeral AKS lab (Enterprise + Startup)

> A **hybrid, ephemeral Azure Kubernetes Service platform** — destroyed after every ~8h session and
> recreated on demand by Terraform, so infra costs ≈ €0 when idle (**≤30 € infra + ≤20 € tokens/mo**).
> *"Détruire plutôt qu'arrêter : ce qui n'existe pas ne coûte rien."* The cloud-native / GitOps /
> SRE / FinOps mastery lab for a **Software Engineer — Cloud & AI Platform Engineering** profile.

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

> **Status: scaffolding.** Docs + skeleton + lifecycle scripts done. Next: Terraform
> bootstrap/foundation + `modules/aks`, then CI (OIDC · terraform-plan · nightly-destroy · cost-report).
> **Nothing is applied — current cost = €0.**
