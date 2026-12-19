#!/bin/bash
# Monitors who accessed AI models (who listed the account keys)
set -euo pipefail

az monitor activity-log list \
  --resource-group "${RESOURCE_GROUP:-ai-resources}" \
  --query "[?operationName.value=='Microsoft.CognitiveServices/accounts/listKeys/action'].{Time:eventTimestamp,User:claims.\"http://schemas.xmlsoap.org/ws/2005/05/identity/claims/name\"}" \
  --output table
