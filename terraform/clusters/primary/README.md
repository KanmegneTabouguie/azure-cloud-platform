# clusters/primary — the daily EPHEMERAL work cluster

Reads `foundation` outputs via remote state and renders the cluster through `../../modules/aks`.
Own tfstate (`key=primary.tfstate`). `apply` at session start, `destroy` at end → €0.

```bash
# terraform.tfvars (gitignored): subscription_id + foundation_state_storage_account=<bootstrap SA>
./scripts/up.sh primary plateforme      # from repo root (handles init + apply + kubeconfig hint)
./scripts/down.sh primary               # dump data -> destroy (refuses if RG not layer=ephemeral)
```

**Sizing profiles** (`profiles/*.tfvars`) — orthogonal to the enterprise/startup workload:
- `briques` — platform pool only (infra/platform days S3-S6).
- `plateforme` — platform + Spot workload pool 0→3 + fallback (default; workload days S7-S11).
- `ai` — platform + larger Spot pool (D4as_v5, max 4) for AI day (S12).

After `up`: `az aks get-credentials …` (Entra-gated), then annotate each workload ServiceAccount with
its `azure.workload.identity/client-id` from `terraform output workload_identity_client_ids`.
