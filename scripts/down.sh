#!/usr/bin/env bash
# down.sh [cluster] [profile] — end a session: dump data, then terraform destroy → back to ~0 €.
#   ./scripts/down.sh primary
# Safety: refuses unless the RG is tagged layer=ephemeral (never nukes the permanent foundation).
# Env (CI): same TF_VAR_/TFSTATE_ as up.sh.
set -euo pipefail
CLUSTER="${1:-primary}"
PROFILE="${2:-plateforme}"
DIR="$(dirname "$0")/../terraform/clusters/${CLUSTER}"
test -d "$DIR" || { echo "❌ cluster inconnu: terraform/clusters/${CLUSTER}"; exit 1; }
cd "$DIR"

BACKEND_ARGS=()
if [ -n "${TFSTATE_STORAGE_ACCOUNT:-}" ]; then
  BACKEND_ARGS+=(
    -backend-config="resource_group_name=${TFSTATE_RESOURCE_GROUP:-rg-platform-state}"
    -backend-config="storage_account_name=${TFSTATE_STORAGE_ACCOUNT}"
    -backend-config="container_name=${TFSTATE_CONTAINER:-tfstate}"
    -backend-config="key=${CLUSTER}.tfstate"
    -backend-config="use_azuread_auth=true"
  )
fi
terraform init -input=false ${BACKEND_ARGS[@]+"${BACKEND_ARGS[@]}"}

RG="$(terraform output -raw resource_group 2>/dev/null || true)"
if [ -n "${RG:-}" ]; then
  LAYER="$(az group show -n "$RG" --query 'tags.layer' -o tsv 2>/dev/null || true)"
  if [ "${LAYER:-}" != "ephemeral" ]; then
    echo "❌ REFUS: le RG '$RG' n'est pas tagué layer=ephemeral — sécurité anti-destruction."; exit 1
  fi
fi

# Teardown order (ADR-0003): dump data to its own Blob container BEFORE destroy. Non-fatal.
SEED="$(dirname "$0")/seed-restore.sh"
if [ -x "$SEED" ]; then
  echo "💾 dump des données avant destruction…"
  "$SEED" dump "$CLUSTER" || echo "⚠️ dump a échoué — poursuite de la destruction"
fi

echo "🧨 destruction de '${RG:-$CLUSTER}' (layer=ephemeral) …"
terraform destroy -input=false -auto-approve -var-file="profiles/${PROFILE}.tfvars"
echo "✅ cluster DÉTRUIT → retour à ~0 €. Vérifie les orphelins : ./scripts/check-orphans.sh"
