[CmdletBinding()]
param(
    [ValidateSet('CurrentUser', 'AllUsers')]
    [string]$Scope = 'CurrentUser',

    [string]$Repository = 'lvxiaoxin/PowerShell-AutoJump',

    [string]$Branch = 'main',

    [switch]$NoProfileUpdate
)

$ErrorActionPreference = 'Stop'

function Test-IsAdministrator {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $principal = [Security.Principal.WindowsPrincipal]::new($identity)
    return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

function Get-UserModuleRoot {
    $documents = [Environment]::GetFolderPath('MyDocuments')

    if ($PSVersionTable.PSEdition -eq 'Core') {
        return Join-Path $documents 'PowerShell\Modules'
    }

    return Join-Path $documents 'WindowsPowerShell\Modules'
}

function Get-AllUsersModuleRoot {
    if ($PSVersionTable.PSEdition -eq 'Core') {
        return Join-Path $env:ProgramFiles 'PowerShell\Modules'
    }

    return Join-Path $env:ProgramFiles 'WindowsPowerShell\Modules'
}

if ($Scope -eq 'AllUsers' -and -not (Test-IsAdministrator)) {
    throw 'The AllUsers scope requires an elevated PowerShell session. Run as Administrator or use -Scope CurrentUser.'
}

$moduleRoot = if ($Scope -eq 'AllUsers') { Get-AllUsersModuleRoot } else { Get-UserModuleRoot }
$modulePath = Join-Path $moduleRoot 'pj'
$downloadUrl = "https://github.com/$Repository/archive/refs/heads/$Branch.zip"
$tempRoot = Join-Path ([IO.Path]::GetTempPath()) "pj-install-$([Guid]::NewGuid())"
$zipPath = Join-Path $tempRoot 'source.zip'
$extractPath = Join-Path $tempRoot 'source'

New-Item -ItemType Directory -Path $tempRoot -Force | Out-Null

try {
    Write-Host "Downloading pj from $downloadUrl"
    Invoke-WebRequest -Uri $downloadUrl -OutFile $zipPath -UseBasicParsing

    Expand-Archive -Path $zipPath -DestinationPath $extractPath -Force
    $sourceRoot = Get-ChildItem -Path $extractPath -Directory | Select-Object -First 1

    if (-not $sourceRoot -or -not (Test-Path (Join-Path $sourceRoot.FullName 'pj.psd1'))) {
        throw 'Downloaded archive does not look like the pj module.'
    }

    New-Item -ItemType Directory -Path $moduleRoot -Force | Out-Null

    $stagingPath = Join-Path $moduleRoot "pj.installing.$([Guid]::NewGuid())"
    New-Item -ItemType Directory -Path $stagingPath -Force | Out-Null
    Copy-Item -Path (Join-Path $sourceRoot.FullName '*') -Destination $stagingPath -Recurse -Force

    if (Test-Path $modulePath) {
        Remove-Item -Path $modulePath -Recurse -Force
    }

    Move-Item -Path $stagingPath -Destination $modulePath

    if (Get-Command Unblock-File -ErrorAction SilentlyContinue) {
        Get-ChildItem -Path $modulePath -Recurse -File | Unblock-File -ErrorAction SilentlyContinue
    }

    if (-not $NoProfileUpdate) {
        $profilePath = if ($Scope -eq 'AllUsers') { $PROFILE.AllUsersAllHosts } else { $PROFILE.CurrentUserAllHosts }
        $profileDir = Split-Path -Path $profilePath -Parent

        if ($profileDir) {
            New-Item -ItemType Directory -Path $profileDir -Force | Out-Null
        }

        if (-not (Test-Path $profilePath)) {
            New-Item -ItemType File -Path $profilePath -Force | Out-Null
        }

        $profileContent = Get-Content -Path $profilePath -Raw -ErrorAction SilentlyContinue
        if ($profileContent -notmatch '(?m)^\s*Import-Module\s+[''\"]?pj[''\"]?\s*(#.*)?$') {
            Add-Content -Path $profilePath -Value "`nImport-Module pj"
            Write-Host "Updated profile: $profilePath"
        } else {
            Write-Host "Profile already imports pj: $profilePath"
        }
    }

    Import-Module pj -Force

    Write-Host "Installed pj to: $modulePath"
    Write-Host 'Open a new PowerShell session or run: Import-Module pj'
    Write-Host 'Try: j'
}
finally {
    if (Test-Path $tempRoot) {
        Remove-Item -Path $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}