#!/usr/bin/env bash
# down.sh [cluster] [profile] — end a session: dump data, then terraform destroy → back to ~0 €.
#   ./scripts/down.sh primary
# Safety: refuses unless the RG is tagged layer=ephemeral (never nukes the permanent foundation).
set -euo pipefail
CLUSTER="${1:-primary}"
PROFILE="${2:-plateforme}"
DIR="$(dirname "$0")/../terraform/clusters/${CLUSTER}"
test -d "$DIR" || { echo "❌ cluster inconnu: terraform/clusters/${CLUSTER}"; exit 1; }
cd "$DIR"

RG="$(terraform output -raw resource_group 2>/dev/null || true)"
if [ -n "${RG:-}" ]; then
  LAYER="$(az group show -n "$RG" --query 'tags.layer' -o tsv 2>/dev/null || true)"
  if [ "${LAYER:-}" != "ephemeral" ]; then
    echo "❌ REFUS: le RG '$RG' n'est pas tagué layer=ephemeral — sécurité anti-destruction."; exit 1
  fi
fi

# Teardown order (ADR-0003): dump data to its own Blob container BEFORE destroy, so a forced
# 21h nightly-destroy never wipes it. Non-fatal if the dump fails.
SEED="$(dirname "$0")/seed-restore.sh"
if [ -x "$SEED" ]; then
  echo "💾 dump des données avant destruction…"
  "$SEED" dump "$CLUSTER" || echo "⚠️ dump a échoué — poursuite de la destruction"
fi

echo "🧨 destruction de '${RG:-$CLUSTER}' (layer=ephemeral) …"
terraform destroy -input=false -auto-approve -var-file="profiles/${PROFILE}.tfvars"
echo "✅ cluster DÉTRUIT → retour à ~0 €. Vérifie les orphelins : ./scripts/check-orphans.sh"
