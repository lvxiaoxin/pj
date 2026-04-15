# Load private functions
. $PSScriptRoot\Private\Database.ps1
. $PSScriptRoot\Private\Scoring.ps1

# Load public functions
. $PSScriptRoot\Public\Add-JLocation.ps1
. $PSScriptRoot\Public\Invoke-J.ps1
. $PSScriptRoot\Public\Invoke-Jc.ps1
. $PSScriptRoot\Public\Invoke-Jo.ps1
. $PSScriptRoot\Public\Invoke-Jco.ps1

# Module state — database loaded once into memory at import
$script:LastLocation = $null
$script:Entries      = @(Get-JDatabase)

# Prune on load (in-memory only, flush if anything was removed)
$pruned = Prune-JDatabase -Entries $script:Entries
if ($pruned.Count -lt $script:Entries.Count) {
    $script:Entries = $pruned
    Save-JDatabase -Entries $script:Entries
}

# Flush to disk on session exit so history is never lost
Register-EngineEvent -SourceIdentifier PowerShell.Exiting -Action {
    Save-JDatabase -Entries $script:Entries
} | Out-Null

# Install prompt hook — capture the ScriptBlock (immutable snapshot), NOT the
# FunctionInfo (live reference whose .ScriptBlock updates when we redefine prompt,
# which would cause infinite recursion).
$global:pjOriginalPrompt = (Get-Item Function:\prompt -ErrorAction SilentlyContinue).ScriptBlock

function global:prompt {
    try { Add-JLocation } catch {}
    if ($global:pjOriginalPrompt) {
        & $global:pjOriginalPrompt
    } else {
        "PS $($PWD.ProviderPath)> "
    }
}
