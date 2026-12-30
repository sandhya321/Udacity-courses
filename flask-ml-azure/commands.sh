#!/usr/bin/env bash

set -euo pipefail

# Udacity rubric command (deprecated by Azure CLI; retained for reference):
# az webapp up -n <your-appservice> --sku B1 --runtime "PYTHON|3.11"

APP_NAME="${1:-}"
RESOURCE_GROUP="${2:-}"
LOCATION="${3:-eastus}"
RUNTIME="${4:-PYTHON|3.11}"

if [[ -z "$APP_NAME" ]]; then
    echo "Usage: ./commands.sh <app-name> [resource-group] [location] [runtime]" >&2
    exit 1
fi

if [[ -z "$RESOURCE_GROUP" ]]; then
    RESOURCE_GROUP="Azuredevops"
fi

APP_PLAN="${APP_NAME}-plan"
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_DIR="$(mktemp -d "${TMPDIR:-/tmp}/${APP_NAME}.XXXXXX")"
PACKAGE="${PACKAGE_DIR}/app.zip"
trap 'rm -rf "$PACKAGE_DIR"' EXIT

if [[ "$(az group exists --name "$RESOURCE_GROUP" --output tsv)" != "true" ]]; then
    az group create \
        --name "$RESOURCE_GROUP" \
        --location "$LOCATION" \
        --tags project=udacity course=azure-devops \
        --output none
fi

az deployment group create \
    --resource-group "$RESOURCE_GROUP" \
    --template-file "$PROJECT_DIR/infra/app-service.bicep" \
    --parameters \
        appName="$APP_NAME" \
        planName="$APP_PLAN" \
        location="$LOCATION" \
        runtimeStack="$RUNTIME" \
    --output none

cd "$PROJECT_DIR"
zip -q -r "$PACKAGE" app.py requirements.txt Housing_price_model

az webapp deploy \
    --name "$APP_NAME" \
    --resource-group "$RESOURCE_GROUP" \
    --src-path "$PACKAGE" \
    --type zip \
    --track-status true \
    --output none

APP_URL="https://${APP_NAME}.azurewebsites.net"
echo "Deployed URL: ${APP_URL}"
