# Load private functions
. $PSScriptRoot\Private\Database.ps1
. $PSScriptRoot\Private\Scoring.ps1

# Load public functions
. $PSScriptRoot\Public\Add-JLocation.ps1
. $PSScriptRoot\Public\Invoke-J.ps1
. $PSScriptRoot\Public\Invoke-Jc.ps1
. $PSScriptRoot\Public\Invoke-Jo.ps1
. $PSScriptRoot\Public\Invoke-Jco.ps1

# Module state
$script:LastLocation = $null

# Prune database on module load
$entries = Get-JDatabase
if ($entries) {
    $pruned = Prune-JDatabase -Entries $entries
    if ($pruned.Count -lt $entries.Count) {
        Save-JDatabase -Entries $pruned
    }
}

# Install prompt hook — wraps existing prompt, tracks directory changes
$script:OriginalPrompt = Get-Item Function:\prompt -ErrorAction SilentlyContinue

function global:prompt {
    Add-JLocation
    if ($script:OriginalPrompt) {
        & $script:OriginalPrompt
    } else {
        "PS $($PWD.ProviderPath)> "
    }
}
