#!/usr/bin/env bash
# cost-report.sh — month-to-date Azure spend + budgets + a sessions reminder.
# Local: run after `az login`. CI: cost-report.yml logs in via OIDC first.
# Best-effort: needs Cost Management Reader on the subscription for the cost query.
set -euo pipefail
SUB="${AZURE_SUBSCRIPTION_ID:-$(az account show --query id -o tsv 2>/dev/null || true)}"
START="$(date -u +%Y-%m-01)"
END="$(date -u +%Y-%m-%d)"

echo "== Azure Cost Report =="
echo "subscription: ${SUB:-<unknown>}   window: ${START}..${END}"

echo "-- month-to-date (pretax) --"
az consumption usage list --start-date "$START" --end-date "$END" \
  --query "sum([].to_number(pretaxCost))" -o tsv 2>/dev/null \
  | awk 'NF{printf "  %.2f (account currency)\n",$1} !NF{print "  (no usage data / Cost API unavailable)"}' \
  || echo "  (cost API unavailable — needs Cost Management Reader)"

echo "-- budgets --"
az consumption budget list \
  --query "[].{name:name, amount:amount, spent:currentSpend.amount}" -o table 2>/dev/null \
  || echo "  (no budgets visible)"

echo "-- sessions --"
echo "  Track sessions completed this month here (roadmap slips visibly, not silently)."
echo "  Tip: count ephemeral RG creations: az monitor activity-log list --offset 30d \\"
echo "       --query \"[?contains(resourceGroupName,'rg-aks-lab')&&operationName.value=='Microsoft.Resources/subscriptions/resourceGroups/write'] | length(@)\""
