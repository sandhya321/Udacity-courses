#!/usr/bin/env bash

set -euo pipefail

PORT=443
echo "Port: $PORT"

if [[ -z "${APP_URL:-}" ]]; then
    echo "Set APP_URL to the deployed App Service URL, for example https://my-app.azurewebsites.net" >&2
    exit 1
fi

curl --fail-with-body --silent --show-error \
     -d '{
   "CHAS":{
      "0":0
   },
   "RM":{
      "0":6.575
   },
   "TAX":{
      "0":296.0
   },
   "PTRATIO":{
      "0":15.3
   },
   "B":{
      "0":396.9
   },
   "LSTAT":{
      "0":4.98
   }
}'\
     -H "Content-Type: application/json" \
     -X POST "${APP_URL%/}/predict"