#!/bin/bash
# Rotates keys for Azure AI services every 90 days
#
# Each Azure AI account has two keys so you can rotate without downtime:
#   1. point your applications at the other key (for example key1),
#   2. run this script to regenerate the key nobody uses any more (key2),
#   3. next time, swap the roles.
# Keys are never printed: build logs are not a safe place for secrets.
set -euo pipefail

SERVICE_NAME="${SERVICE_NAME:-my-ai-service}"
RESOURCE_GROUP="${RESOURCE_GROUP:-ai-resources}"
KEY_NAME="${1:-key2}"

case "$KEY_NAME" in
  key1|key2) ;;
  *) echo "usage: $0 [key1|key2]   (the key your applications are NOT using)" >&2; exit 2 ;;
esac

# --output none: by default 'regenerate' prints both new keys to stdout.
az cognitiveservices account keys regenerate \
  --name "$SERVICE_NAME" \
  --resource-group "$RESOURCE_GROUP" \
  --key-name "$KEY_NAME" \
  --output none

echo "🔑 Regenerated $KEY_NAME for $SERVICE_NAME; its previous value no longer works."

# Optionally store the new key in Key Vault so applications can pick it up.
if [[ -n "${KEY_VAULT_NAME:-}" ]]; then
  key_file="$(mktemp)"
  trap 'rm -f "$key_file"' EXIT
  chmod 600 "$key_file"
  az cognitiveservices account keys list \
    --name "$SERVICE_NAME" \
    --resource-group "$RESOURCE_GROUP" \
    --query "$KEY_NAME" -o tsv > "$key_file"
  az keyvault secret set \
    --vault-name "$KEY_VAULT_NAME" \
    --name "${SERVICE_NAME}-${KEY_NAME}" \
    --file "$key_file" \
    --output none
  echo "🔐 Stored the new $KEY_NAME in Key Vault $KEY_VAULT_NAME as secret ${SERVICE_NAME}-${KEY_NAME}."
else
  echo "🆕 Read the new key from Key Vault or the Azure Portal (Your AI Service -> Keys); it is not printed here."
fi
