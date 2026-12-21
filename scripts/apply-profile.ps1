param(
    [Parameter(Mandatory)]
    [ValidateSet('stable', 'mission-survival', 'quality-push')]
    [string]$Name,

    [string]$Target = "$env:LOCALAPPDATA\VIctoryBogdy\data\7952987A\settings.ini"
)

$source = Join-Path $PSScriptRoot "..\profiles\bogdy\$Name\settings.ini"
if (-not (Test-Path $source)) { throw "Profile not found: $source" }
if (-not (Test-Path (Split-Path $Target))) { throw "Bogdy data folder not found: $(Split-Path $Target)" }

if (Test-Path $Target) {
    $stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
    Copy-Item $Target "$Target.$stamp.bak"
    Write-Host "Backed up current settings to $Target.$stamp.bak"
}

Copy-Item $source $Target -Force
Write-Host "Applied '$Name'. Restart the game for restart-only settings to take effect."
