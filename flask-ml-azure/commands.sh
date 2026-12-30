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

az appservice plan create \
    --name "$APP_PLAN" \
    --resource-group "$RESOURCE_GROUP" \
    --location "$LOCATION" \
    --is-linux \
    --sku B1 \
    --tags project=udacity course=azure-devops \
    --output none

az webapp create \
    --name "$APP_NAME" \
    --resource-group "$RESOURCE_GROUP" \
    --plan "$APP_PLAN" \
    --runtime "$RUNTIME" \
    --tags project=udacity course=azure-devops \
    --output none

az webapp config set \
    --name "$APP_NAME" \
    --resource-group "$RESOURCE_GROUP" \
    --startup-file "gunicorn --bind=0.0.0.0 --timeout 600 app:app" \
    --output none

az webapp config appsettings set \
    --name "$APP_NAME" \
    --resource-group "$RESOURCE_GROUP" \
    --settings \
        SCM_DO_BUILD_DURING_DEPLOYMENT=true \
        ENABLE_ORYX_BUILD=true \
        WEBSITES_PORT=8000 \
    --output none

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
