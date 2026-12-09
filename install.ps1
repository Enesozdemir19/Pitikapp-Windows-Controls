$ErrorActionPreference = "Stop"

$pluginDll = Join-Path $PSScriptRoot "build\pitikapp_windows_controls\plugin.dll"
$pluginDirectory = Join-Path $env:LOCALAPPDATA "Pitikapp Remote Dashboard\plugins\windows_controls"

if (-not (Test-Path -LiteralPath $pluginDll)) {
    throw "Build the plugin first; plugin.dll was not found at $pluginDll"
}

New-Item -ItemType Directory -Force -Path $pluginDirectory | Out-Null
Copy-Item -LiteralPath $pluginDll -Destination (Join-Path $pluginDirectory "plugin.dll") -Force
Write-Output "Installed Pitikapp Windows Controls to $pluginDirectory"
Write-Output "Restart Pitikapp to load the plugin."
