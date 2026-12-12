# clusters/secondary — on-demand multi-cluster / DR cluster (EPHEMERAL)

Created only on multi-cluster / DR days (roadmap **S11**). Free control-plane tier, 2× small
on-demand nodes, **no workload pool**. Own tfstate. Adds ~1.5 €/day → use sparingly.

Built in **step 3** (`terraform/modules/aks`). Lifecycle: `./scripts/up.sh secondary <profile>` /
`./scripts/down.sh secondary`.
