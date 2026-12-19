# Requires Azure Powershell module: Install-Module Az

# Login to Azure 
Connect-AzAccount

# Enable Azure Defender for Cloud 
Set-AzSecurityPricing -Name "VirtualMachines" -PricingTier "Standard"
Set-AzSecurityPricing -Name "ContainerRegistry" -PricingTier "Standard"

# Enable Diagnostic Logging for AI Services 
$workspace = Get-AzOperationalInsightsWorkspace -ResourceGroupName "Your-RG"
Set-AzDiagnosticSetting -ResourceId (Get-AzCognitiveServicesAccount -ResourceGroupName "Your-RG" -Name "Your-AI-Service").Id `
     -WorkspaceId $workspace.ResourceId -Enabled $true

# Key rotation: Azure AI Services has no built-in auto-rotation switch
# (Update-AzCognitiveServicesAccount has no -AutoRotateKey parameter).
# Schedule "AI Key Rotation Script/rotate-keys.sh" instead, or move apps to
# Microsoft Entra ID authentication and disable local keys:
# Set-AzCognitiveServicesAccount -ResourceGroupName "Your-RG" -Name "Your-AI-Service" -DisableLocalAuth $true

# Set Network Restrictions 
Add-AzCognitiveServicesAccountNetworkRule -ResourceGroupName "Your-RG" -Name "Your-AI-Service" `
    -IPAddressOrRange "192.168.1.0/24"

# Enable Private Endpoints 
New-AzPrivateEndpoint -Name "AI-Service-PrivateEndpoint" -ResourceGroupName "Your-RG" `
    -Location "westus" -Subnet $subnet -PrivateLinkServiceConnection $connection
    
