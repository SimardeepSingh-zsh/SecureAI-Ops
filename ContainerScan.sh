#!/bin/bash
set -euo pipefail

# Usage: ACR_NAME=myregistry bash ContainerScan.sh
ACR_NAME="${ACR_NAME:?set ACR_NAME to your Azure Container Registry name}"

# Scan Docker image for vulnerabilities
az acr build --registry "$ACR_NAME" --image chatbot-scan --file Dockerfile .
az acr task run --registry "$ACR_NAME" --name scan-task --context .

# Check results
echo "Vulnerability Report:"
az acr repository show -n "$ACR_NAME" --repository chatbot-scan --query "lastScanResult"

