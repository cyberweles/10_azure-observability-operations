#!/usr/bin/env bash
set -euo pipefail

ENV="${1:-dev}"

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
BICEP_FILE="$ROOT_DIR/01_iac/bicep/main.bicep"
PARAM_FILE="$ROOT_DIR/01_iac/params/${ENV}.bicepparam"

if [[ ! -f "$BICEP_FILE" ]]; then
  echo "ERROR: main.bicep not found: $BICEP_FILE" >&2
  exit 1
fi

if [[ ! -f "$PARAM_FILE" ]]; then
  echo "ERROR: params not found: $PARAM_FILE" >&2
  echo "Expected: 01_iac/params/${ENV}.bicepparam" >&2
  exit 1
fi

echo "==> Deploying Project 09 (subscription-scope)"
echo "    env:      $ENV"
echo "    template: $BICEP_FILE"
echo "    params:   $PARAM_FILE"
echo

# Optional: show account context (helps debug)
az account show -o table

# Subscription-scope deployment (creates RG via module)
az deployment sub create \
  --name "dep-09-${ENV}-$(date +%Y%m%d-%H%M%S)" \
  --location "westeurope" \
  --template-file "$BICEP_FILE" \
  --parameters "$PARAM_FILE"

echo
echo "==> Done"
