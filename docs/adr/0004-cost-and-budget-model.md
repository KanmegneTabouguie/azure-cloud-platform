# ADR 0004 — Cost & budget model (the honest recount)

**Status:** Accepted · **Date:** 2026-12-11 · **Owner:** @KanmegneTabouguie

## Context

The whole lab's reason to exist is cloud mastery *without* a permanent bill. Earlier estimates were
optimistic — they used Spot-only prices, an 8h (not 9h) window, and **omitted managed OS disks, the
load balancer and the public IP**. Counted honestly, the naive design is **over** the cap. This ADR
sets the real numbers and the levers that keep it under budget.

## Decision — two separate budgets

- **Azure infra budget: ≤ 30 €/month** — Azure Budget with alerts at **20 / 25 / 30 €**.
- **AI tokens budget: ≤ 20 €/month** — a separate Azure Budget on an **Azure OpenAI resource in its
  OWN resource group**, so tokens and infra never cross-contaminate.
- Alerts **warn, they do not stop spend.** The real guard is **`down.sh` + `nightly-destroy@21h` +
  `check-orphans.sh`** (ephemeral-by-default).

## The honest per-session recount (9h window, Spot workloads)

| Item | Cost/session |
|---|---|
| Platform pool 2× D2as_v5 (on-demand, 9h) | ~1.7 € |
| Spot workload pool (0→3, bursty) | ~0.3–0.6 € |
| **Load balancer + public IP + managed OS disks** | ~0.5–0.8 € |
| **Per session total** | **~2.6–3 €** |

**Monthly:** ~2.6–3 € × 12 + ACR Basic ~5 € ≈ **~36–41 € — OVER the 30 € cap** if left as-is.

## Levers that bring it back under 30 €

1. **`os_disk_size_gb` = 30–64 GB Standard SSD on *every* pool** (AKS defaults to 128 GB Premium).
   Ephemeral OS disk is **not** available on D2as_v5 (no temp disk), so Standard SSD is the lever.
2. **S1–S2 run NO cluster** (foundation + CI only) → the `briques`/cluster profiles are used only
   from **S3**, cutting ~2 of the 12 cluster-days.
3. If still tight: swap the 2× D2as_v5 platform pool for **1× `B4as_v2`** (cheaper per vCPU), or run
   **1 on-demand platform node + less-critical platform pods on Spot**.
4. **Observability lean-by-default** (Prometheus + Grafana); Loki/Tempo only on dedicated days.
5. **Managed services are variant-only** (App Gateway, Managed Grafana, Azure Monitor, Azure DB bill
   by the hour) — stood up in specific sessions to learn + compare cost, then torn down.
6. **Secondary cluster adds ~1.5 €/day** → used sparingly (multi-cluster/DR days).

With levers 1–2 applied, a typical 12-day month lands **under 30 € infra**; the cost-report surfaces
the real figure each run.

## Permanent (idle) cost

Mostly **ACR Basic ~5 €/mo** + negligible state storage / Key Vault operations / DNS zone. The LB,
public IP and disks are **per-cluster → ephemeral**, not permanent.

## Reporting

`scripts/cost-report.sh` summarizes month-to-date spend **and sessions completed**, so if the
cadence slips the roadmap slips **visibly**, not silently (the budget then simply underspends).
