#!/usr/bin/env bash
# One-time setup: creates the storage account that holds Terraform state,
# and registers the Azure resource providers the stack needs.
# Usage: ./scripts/bootstrap-state.sh [location]
set -euo pipefail

LOCATION="${1:-centralindia}"
RG="rg-olivia-tfstate"
CONTAINER="tfstate"
SA="stoliviatf$(tr -dc 'a-z0-9' </dev/urandom | head -c 6)"

echo "Registering resource providers (can take a few minutes the first time)..."
for ns in Microsoft.App Microsoft.ContainerRegistry Microsoft.OperationalInsights Microsoft.Storage; do
  az provider register --namespace "$ns" --wait
done

az group create --name "$RG" --location "$LOCATION" --output none

az storage account create \
  --name "$SA" \
  --resource-group "$RG" \
  --location "$LOCATION" \
  --sku Standard_LRS \
  --kind StorageV2 \
  --min-tls-version TLS1_2 \
  --allow-blob-public-access false \
  --output none

# Let the signed-in user read/write state with their Azure AD login (no storage keys).
USER_ID="$(az ad signed-in-user show --query id -o tsv)"
SA_ID="$(az storage account show --name "$SA" --resource-group "$RG" --query id -o tsv)"
az role assignment create \
  --assignee-object-id "$USER_ID" \
  --assignee-principal-type User \
  --role "Storage Blob Data Contributor" \
  --scope "$SA_ID" \
  --output none

az storage container create --name "$CONTAINER" --account-name "$SA" --auth-mode login --output none \
  || { echo "Role assignment may still be propagating; wait a minute and re-run the line above."; }

cat <<EOF

Done. Create infra/backend.hcl with:

resource_group_name  = "$RG"
storage_account_name = "$SA"
container_name       = "$CONTAINER"
use_azuread_auth     = true
EOF
