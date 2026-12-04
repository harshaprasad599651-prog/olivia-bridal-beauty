#!/usr/bin/env bash
# Builds both images in Azure Container Registry and deploys them.
# Usage (from the infra/ folder):  ./scripts/deploy.sh dev|prod
#
# Needs: az CLI (logged in), terraform, infra/backend.hcl, and secrets via
# infra/secrets.tfvars or TF_VAR_mongodb_uri / TF_VAR_jwt_secret.
set -euo pipefail

ENV="${1:?usage: deploy.sh dev|prod}"
INFRA_DIR="$(cd "$(dirname "$0")/.." && pwd)"
REPO_DIR="$(cd "$INFRA_DIR/.." && pwd)"
cd "$INFRA_DIR"

export ARM_SUBSCRIPTION_ID="${ARM_SUBSCRIPTION_ID:-$(az account show --query id -o tsv)}"
TAG="$(git -C "$REPO_DIR" rev-parse --short HEAD)$(git -C "$REPO_DIR" diff --quiet || echo "-dirty")"

VAR_ARGS=(-var-file="envs/$ENV.tfvars" -var="image_tag=$TAG")
[[ -f secrets.tfvars ]] && VAR_ARGS+=(-var-file=secrets.tfvars)

terraform init -reconfigure -backend-config=backend.hcl -backend-config="key=olivia-$ENV.tfstate"

# 1. Registry + pull identity first, so the images have somewhere to go.
terraform apply "${VAR_ARGS[@]}" \
  -target=azurerm_container_registry.main \
  -target=azurerm_role_assignment.acr_pull

ACR="$(az acr list --resource-group "rg-olivia-$ENV" --query '[0].name' -o tsv)"

# 2. Build images in the cloud (no local Docker needed).
az acr build --registry "$ACR" --image "olivia-backend:$TAG"  "$REPO_DIR/backend"
az acr build --registry "$ACR" --image "olivia-frontend:$TAG" "$REPO_DIR/frontend"

# 3. Everything else, pointing at the new images.
terraform apply "${VAR_ARGS[@]}"

echo
echo "Site: $(terraform output -raw frontend_url)"
