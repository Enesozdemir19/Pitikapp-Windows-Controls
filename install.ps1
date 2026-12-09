$ErrorActionPreference = "Stop"

trap {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    Read-Host "Press Enter to close"
    exit 1
}

$candidates = @(
    (Join-Path $PSScriptRoot "plugin.dll"),
    (Join-Path $PSScriptRoot "build\pitikapp_windows_controls\plugin.dll")
)
$pluginDll = $candidates | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
$pluginDirectory = Join-Path $env:LOCALAPPDATA "Pitikapp Remote Dashboard\plugins\windows_controls"

if (-not $pluginDll) {
    throw "plugin.dll was not found next to install.ps1. Extract the zip first, then run install.bat."
}

New-Item -ItemType Directory -Force -Path $pluginDirectory | Out-Null
Copy-Item -LiteralPath $pluginDll -Destination (Join-Path $pluginDirectory "plugin.dll") -Force
Write-Output "Installed Pitikapp Windows Controls to $pluginDirectory"
Write-Output "Restart Pitikapp to load the plugin."
Read-Host "Press Enter to close"