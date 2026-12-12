#!/usr/bin/env bash
# up.sh <cluster> <profile> — start a session: terraform apply an ephemeral cluster.
#   ./scripts/up.sh primary plateforme
#   clusters: primary | secondary   ·   profiles: briques | plateforme | ai
#   defaults: cluster=primary, profile=plateforme
set -euo pipefail
CLUSTER="${1:-primary}"
PROFILE="${2:-plateforme}"
DIR="$(dirname "$0")/../terraform/clusters/${CLUSTER}"

test -d "$DIR" || { echo "❌ cluster inconnu: terraform/clusters/${CLUSTER}"; exit 1; }
cd "$DIR"
test -f terraform.tfvars || { echo "❌ terraform.tfvars manquant (subscription_id) dans $DIR"; exit 1; }
test -f "profiles/${PROFILE}.tfvars" || { echo "❌ profil inconnu: profiles/${PROFILE}.tfvars"; exit 1; }

terraform init -input=false
terraform apply -input=false -auto-approve -var-file="profiles/${PROFILE}.tfvars"

echo "✅ cluster UP (${CLUSTER}/${PROFILE}). Kubeconfig (Entra-gated) :"
terraform output -raw get_credentials 2>/dev/null; echo
echo "⏳ pense à ./scripts/down.sh ${CLUSTER} en fin de session (ou nightly-destroy à 21h)."
