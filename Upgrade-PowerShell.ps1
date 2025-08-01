# Requires Admin

$ErrorActionPreference = "Stop"

# Step 1: Check current version
$currentVersion = $PSVersionTable.PSVersion.ToString()
Write-Host "`n[INFO] Current PowerShell Version: $currentVersion" -ForegroundColor Cyan

# Step 2: Get latest stable release from GitHub
Write-Host "[INFO] Fetching latest version info from GitHub..." -ForegroundColor Cyan
$release = Invoke-RestMethod https://api.github.com/repos/PowerShell/PowerShell/releases/latest

$latestVersion = $release.tag_name.TrimStart("v")
$installer = $release.assets | Where-Object { $_.name -like "*win-x64.msi" } | Select-Object -First 1
$installerUrl = $installer.browser_download_url
$installerPath = "$env:TEMP\PowerShell-$latestVersion.msi"

Write-Host "[INFO] Latest Version: $latestVersion" -ForegroundColor Green
Write-Host "[INFO] Downloading MSI installer..." -ForegroundColor Cyan
Invoke-WebRequest -Uri $installerUrl -OutFile $installerPath

# Step 3: Install silently
Write-Host "[INFO] Installing PowerShell $latestVersion..." -ForegroundColor Cyan
Start-Process msiexec.exe -Wait -ArgumentList "/i `"$installerPath`" /qn /norestart"

# Step 4: Cleanup
Remove-Item $installerPath -Force
Write-Host "[SUCCESS] PowerShell $latestVersion installed." -ForegroundColor Green

# Optional: Add new version to PATH if needed (for manual launch from 'pwsh')
Write-Host "`n[NOTE] You may need to log off or restart to use the new version as default." -ForegroundColor Yellow
