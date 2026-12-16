# Run from the repository root. Optional arguments select files or directories.
param(
    [Parameter(Position = 0, ValueFromRemainingArguments = $true)]
    [string[]] $Paths = @('src')
)

$ErrorActionPreference = 'Stop'
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    foreach ($path in $Paths) {
        if (-not (Test-Path -LiteralPath $path)) {
            throw "Luau input not found: $path"
        }
    }

    $version = '1.69.0'
    $expected = '7DB9CD4FE55A4D26F3F7D5A39B6279A376F95A6C055C71D5591C26A1D525AAF2'
    $definitions = 'build/globalTypes.d.luau'
    $map = 'build/eye-sourcemap.json'
    New-Item -ItemType Directory -Force -Path build | Out-Null
    if (-not (Test-Path -LiteralPath $definitions)) {
        $url = "https://raw.githubusercontent.com/JohnnyMorganz/luau-lsp/$version/scripts/globalTypes.d.luau"
        Invoke-WebRequest -UseBasicParsing -Uri $url -OutFile $definitions
    }
    if ((Get-FileHash -Algorithm SHA256 -LiteralPath $definitions).Hash -ne $expected) {
        throw "Invalid Roblox definitions at $definitions. Check the file and download it again."
    }

    rojo sourcemap default.project.json --output $map
    if ($LASTEXITCODE -ne 0) { throw 'Rojo sourcemap failed.' }

    luau-lsp analyze --flag:LuauSolverV2=true --platform roblox --definitions=$definitions --sourcemap=$map @Paths
    $result = $LASTEXITCODE
} finally {
    Pop-Location
}
exit $result
