$ErrorActionPreference = 'Stop'
. $PSScriptRoot\helpers.ps1

New-Item -ItemType Directory -Path "$env:LOCALAPPDATA\kmonad" -Force | Out-Null
download_trayicon "v0.2.2"
download_kmonad "0.4.1"
& "$PSScriptRoot\install-config.ps1"
symlink_to_desktop
