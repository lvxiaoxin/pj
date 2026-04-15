function Invoke-J {
    [CmdletBinding()]
    param(
        [Parameter(ValueFromRemainingArguments)]
        [string[]]$Query
    )

    $entries = Get-JDatabase
    if (-not $entries) {
        Write-Warning "j: no history yet. Navigate some directories first."
        return
    }

    # Prune on access (cheap, keeps db healthy)
    $entries = Prune-JDatabase -Entries $entries

    if (-not $Query) {
        # No query — jump to highest overall score
        $best = $entries | ForEach-Object {
            [PSCustomObject]@{
                Entry = $_
                Score = Get-FrecencyScore -Count ([long]$_.Count) -LastAccessed ([long]$_.LastAccessed)
            }
        } | Sort-Object Score -Descending | Select-Object -First 1

        if ($best) {
            Set-Location $best.Entry.Path
            Add-JLocation
        }
        return
    }

    $target = Select-BestMatch -Entries $entries -QueryWords $Query -CurrentPath $PWD.ProviderPath

    if (-not $target) {
        Write-Warning "j: no match for '$($Query -join ' ')'"
        return
    }

    Set-Location $target.Path
    Add-JLocation
}

Set-Alias -Name j -Value Invoke-J -Scope Global
