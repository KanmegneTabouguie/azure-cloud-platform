#!/usr/bin/env bash
# check-orphans.sh — find resources that cost money if left behind after a destroy.
set -euo pipefail
echo "=== Managed disks ==="
az disk list --query "[].{name:name,rg:resourceGroup,gb:diskSizeGb}" -o table 2>/dev/null || true
echo "=== Public IPs (0,005 \$/h each) ==="
az network public-ip list --query "[].{name:name,rg:resourceGroup,ip:ipAddress}" -o table 2>/dev/null || true
echo "=== Lab / node resource groups (MC_* , rg-aks-lab*) ==="
az group list --query "[?starts_with(name,'MC_') || starts_with(name,'rg-aks-lab')].name" -o tsv 2>/dev/null || true
echo "=== Snapshots ==="
az snapshot list --query "[].{name:name,rg:resourceGroup}" -o table 2>/dev/null || true
echo "---"
echo "✅ rien listé ci-dessus = propre (retour à ~0 €)."
