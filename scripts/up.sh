#!/usr/bin/env bash
# up.sh <cluster> <profile> — start a session: terraform apply an ephemeral cluster.
#   ./scripts/up.sh primary plateforme
#   clusters: primary | secondary   ·   profiles: briques | plateforme | ai
#   defaults: cluster=primary, profile=plateforme
#
# Credentials/state:
#   - LOCAL: a gitignored terraform.tfvars (subscription_id + foundation_state_storage_account),
#            and the dir initialised once with -backend-config (see runbooks/one-time-setup).
#   - CI:    pass TF_VAR_subscription_id + TFSTATE_STORAGE_ACCOUNT (+ TFSTATE_RESOURCE_GROUP/
#            TFSTATE_CONTAINER) as env; init backend-config is built below.
set -euo pipefail
CLUSTER="${1:-primary}"
PROFILE="${2:-plateforme}"
DIR="$(dirname "$0")/../terraform/clusters/${CLUSTER}"

test -d "$DIR" || { echo "❌ cluster inconnu: terraform/clusters/${CLUSTER}"; exit 1; }
cd "$DIR"
if [ ! -f terraform.tfvars ] && [ -z "${TF_VAR_subscription_id:-}" ]; then
  echo "❌ subscription_id manquant (terraform.tfvars en local, ou TF_VAR_subscription_id en CI)"; exit 1
fi
test -f "profiles/${PROFILE}.tfvars" || { echo "❌ profil inconnu: profiles/${PROFILE}.tfvars"; exit 1; }

# Partial azurerm backend: supply config from env (CI / first init). Reused from .terraform after.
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
terraform apply -input=false -auto-approve -var-file="profiles/${PROFILE}.tfvars"

echo "✅ cluster UP (${CLUSTER}/${PROFILE}). Kubeconfig (Entra-gated) :"
terraform output -raw get_credentials 2>/dev/null; echo
echo "⏳ pense à ./scripts/down.sh ${CLUSTER} en fin de session (ou nightly-destroy à 21h)."
