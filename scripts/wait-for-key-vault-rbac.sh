#!/usr/bin/env bash
set -euo pipefail

: "${KEY_VAULT_NAME:?KEY_VAULT_NAME must be set}"

# Probe the data plane using the same Azure CLI login as the Terraform deployment.
# This command only lists key metadata and suppresses its output.
for attempt in {1..61}; do
  if result=$(az keyvault key list \
    --vault-name "$KEY_VAULT_NAME" \
    --maxresults 1 \
    --only-show-errors \
    --output none 2>&1); then
    printf 'Key Vault key permissions are ready.\n'
    exit 0
  fi

  # Configuration, authentication, and firewall errors need immediate attention.
  if [[ "$result" != *ForbiddenByRbac* ]]; then
    printf '%s\n' "$result" >&2
    exit 1
  fi

  if (( attempt == 61 )); then
    printf 'Timed out after 10 minutes waiting for Key Vault Crypto Officer permissions.\n%s\n' "$result" >&2
    exit 1
  fi

  printf 'Waiting for Key Vault RBAC propagation (attempt %s/61).\n' "$attempt"
  sleep 10
done
