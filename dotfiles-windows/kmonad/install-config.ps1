param(
    [string] $SecretDirectory = (Join-Path $env:USERPROFILE 'dotfiles-secret'),
    [string] $DestinationDirectory = (Join-Path $env:LOCALAPPDATA 'kmonad')
)

$ErrorActionPreference = 'Stop'
$SourceConfig = Join-Path $SecretDirectory 'kmonad\windows.kbd'
$Executable = Join-Path $DestinationDirectory 'kmonad.exe'
$DestinationConfig = Join-Path $DestinationDirectory 'config.kbd'

if (-not (Test-Path -LiteralPath $SourceConfig -PathType Leaf)) {
    throw 'Private KMonad configuration not found in dotfiles-secret\kmonad\windows.kbd.'
}
if (-not (Test-Path -LiteralPath $Executable -PathType Leaf)) {
    throw 'KMonad is not installed. Run main.ps1 first.'
}

# Parser errors can contain macro values. Do not print them in terminal logs.
& $Executable $SourceConfig --dry-run *> $null
if ($LASTEXITCODE -ne 0) {
    throw 'Private KMonad configuration validation failed.'
}

Copy-Item -LiteralPath $SourceConfig -Destination $DestinationConfig -Force
Write-Host 'Private KMonad configuration installed.'
