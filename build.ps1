param(
    [string]$QtDir = $env:PITIKAPP_QT_DIR,
    [string]$CMakeExe = ""
)

$ErrorActionPreference = "Stop"

$project = $PSScriptRoot
if (-not $CMakeExe) {
    $cmakeCommand = Get-Command cmake -ErrorAction SilentlyContinue
    if ($cmakeCommand) { $CMakeExe = $cmakeCommand.Source }
}
if (-not $CMakeExe -or -not (Test-Path -LiteralPath $CMakeExe)) {
    throw "CMake was not found. Install CMake and add it to PATH, or pass -CMakeExe."
}
if (-not $QtDir -or -not (Test-Path -LiteralPath $QtDir)) {
    throw "Set PITIKAPP_QT_DIR or pass -QtDir with the path to a compatible Qt 6.7.3 MSVC x64 kit."
}

& $CMakeExe -S $project -B (Join-Path $project "build") -G "Visual Studio 17 2022" -A x64 "-DCMAKE_PREFIX_PATH=$QtDir"
if ($LASTEXITCODE -ne 0) { throw "CMake configure failed with exit code $LASTEXITCODE" }

& $CMakeExe --build (Join-Path $project "build") --config Release
if ($LASTEXITCODE -ne 0) { throw "Plugin build failed with exit code $LASTEXITCODE" }
