# CD
${function:~} = { Set-Location $Env:USERPROFILE }
${function:Set-ParentLocation} = { Set-Location .. }; Set-Alias ".." Set-ParentLocation
${function:...} = { Set-Location ..\.. }
${function:....} = { Set-Location ..\..\.. }
${function:.....} = { Set-Location ..\..\..\.. }
${function:......} = { Set-Location ..\..\..\..\.. }

${function:dev} = { & "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\Common7\Tools\Launch-VsDevShell.ps1" @args }
${function:dev64} = { dev -Arch amd64 }
${function:vcvarsall} = { & "C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\VC\Auxiliary\Build\vcvarsall.bat" @args }

# Git dotfiles
${function:base} = { git.exe --git-dir="$env:USERPROFILE\dotfiles.git\" --work-tree=$env:USERPROFILE @args }
${function:bases} = { base status -s --untracked-files=no}
${function:basec} = { Invoke-DotfilesCommit base Base dotfiles }

${function:win} = { git.exe --git-dir="$env:USERPROFILE\dotfiles-windows.git\" --work-tree=$env:USERPROFILE @args }
${function:wins} = { win status -s --untracked-files=no }
${function:winc} = { Invoke-DotfilesCommit win Win dotfiles-windows }

${function:secret} = { git.exe --git-dir="$env:USERPROFILE\dotfiles-secret.git\" --work-tree=$env:USERPROFILE @args }
${function:secrets} = { secret status -s --untracked-files=no }
${function:secretc} = { Invoke-DotfilesCommit secret Secret dotfiles-secret }

${function:dot} = { base @args; win @args; secret @args;}
${function:dots} = { Write-Host 'Base:'; bases; Write-Host 'Win:'; wins; Write-Host 'Secret:'; secrets }
${function:dotc} = { basec; winc; secretc}
${function:dotp} = { dot push}

function Invoke-DotfilesCommit($Repository, $Label, $Directory) {
    Write-Host "${Label}:"
    $mergeHead = Join-Path $env:USERPROFILE "$Directory.git\MERGE_HEAD"
    if (Test-Path -LiteralPath $mergeHead) {
        throw "$Label has an unfinished merge. Resolve or abort it before running dotu."
    }

    & $Repository add -- (Join-Path $env:USERPROFILE $Directory)
    if ($LASTEXITCODE -ne 0) { throw "$Label add failed." }

    $status = & $Repository status --short --untracked-files=no
    if ($LASTEXITCODE -ne 0) { throw "$Label status failed." }
    if ($status) {
        $status
        & $Repository commit --untracked-files=no -a -m "Automatic update"
        if ($LASTEXITCODE -ne 0) { throw "$Label commit failed." }
    }
}

${function:dotu} = {
    dotc
    foreach ($action in 'pull', 'push') {
        foreach ($repository in 'base', 'win', 'secret') {
            & $repository $action
            if ($LASTEXITCODE -ne 0) { throw "$repository $action failed." }
        }
    }
}

# Cli
${function:dl} = {Remove-ItemSafely @args}
${function:ex} = {explorer.exe .}
${function:touch} = { "" | Out-File $file -Encoding ASCII }
${function:which} = { Get-Command @args -ErrorAction SilentlyContinue | Select-Object Definition }

# Vim
${function:v} = { C:\Users\BartSteensma\scoop\shims\nvim.exe }
${function:vims} = { 
    if (Test-Path Session.vim)
    {
        C:\tools\neovim\nvim-win64\bin\nvim.exe -S Session.vim @args 
    } else
    {
        Write-Host "No sesson found."
    }
}

# Python virtualenv
function act
{
    $folder = $(Split-Path -Path (Get-Location) -Leaf)
    $venv =  "$PWD\.venv"

    if (Test-Path $venv)
    {
        & $(Join-Path -Path $venv -Child "Scripts\Activate.ps1")
    } else
    {
        Write-Host "No python virtualenvironmet found for: $folder"
    }
}

function deact
{
    $folder = $(Split-Path -Path (Get-Location) -Leaf)
    $venv =  "$PWD\.venv"        

    if (Test-Path $venv)
    {
        & $(Join-Path -Path $venv -Child "Scripts\Deactivate.ps1")
    } else
    {
        Write-Host "No python virtualenvironmet found for: $folder"
    }
}


# Correct PowerShell Aliases if tools are available (aliases win if set)
# WGet: Use `wget.exe` if available
if (Get-Command wget.exe -ErrorAction SilentlyContinue | Test-Path)
{
    Remove-Item alias:wget -ErrorAction SilentlyContinue
}

# Directory Listing: Use `ls.exe` if available
if (Get-Command ls.exe -ErrorAction SilentlyContinue | Test-Path)
{
    Remove-Item alias:ls -ErrorAction SilentlyContinue
    # Set `ls` to call `ls.exe` and always use --color
    ${function:ls} = { ls.exe --color @args }
    # List all files in long format
    ${function:l} = { ls -lF @args }
    # List all files in long format, including hidden files
    ${function:la} = { ls -laF @args }
    # List only directories
    ${function:ld} = { Get-ChildItem -Directory -Force @args }
} else
{
    # List all files, including hidden files
    ${function:la} = { ls -Force @args }
    # List only directories
    ${function:ld} = { Get-ChildItem -Directory -Force @args }
}

# curl: Use `curl.exe` if available
if (Get-Command curl.exe -ErrorAction SilentlyContinue | Test-Path)
{
    Remove-Item alias:curl -ErrorAction SilentlyContinue
    # Set `ls` to call `ls.exe` and always use --color
    ${function:curl} = { curl.exe @args }
    # Gzip-enabled `curl`
    ${function:gurl} = { curl --compressed @args }
} else
{
    # Gzip-enabled `curl`
    ${function:gurl} = { curl -TransferEncoding GZip }
}
