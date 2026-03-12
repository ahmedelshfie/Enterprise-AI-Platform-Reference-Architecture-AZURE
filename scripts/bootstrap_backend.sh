#!/usr/bin/env bash
set -euo pipefail

if [[ $# -lt 4 ]]; then
  echo "Usage: $0 <resource_group> <location> <storage_account> <container>"
  exit 1
fi

RG="$1"
LOC="$2"
SA="$3"
CONTAINER="$4"

az group create --name "$RG" --location "$LOC"
az storage account create \
  --name "$SA" \
  --resource-group "$RG" \
  --location "$LOC" \
  --sku Standard_LRS \
  --kind StorageV2

KEY=$(az storage account keys list --resource-group "$RG" --account-name "$SA" --query '[0].value' -o tsv)
az storage container create --name "$CONTAINER" --account-name "$SA" --account-key "$KEY"

echo "Backend bootstrap complete."
