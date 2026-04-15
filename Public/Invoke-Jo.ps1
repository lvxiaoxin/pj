function Invoke-Jo {
    [CmdletBinding()]
    param(
        [Parameter(ValueFromRemainingArguments)]
        [string[]]$Query
    )

    $entries = Get-JDatabase
    if (-not $entries) {
        Write-Warning "jo: no history yet. Navigate some directories first."
        return
    }

    $entries = Prune-JDatabase -Entries $entries

    if (-not $Query) {
        $best = $entries | ForEach-Object {
            [PSCustomObject]@{
                Entry = $_
                Score = Get-FrecencyScore -Count ([long]$_.Count) -LastAccessed ([long]$_.LastAccessed)
            }
        } | Sort-Object Score -Descending | Select-Object -First 1

        if ($best) {
            Invoke-Item $best.Entry.Path
        }
        return
    }

    $target = Select-BestMatch -Entries $entries -QueryWords $Query -CurrentPath $PWD.ProviderPath

    if (-not $target) {
        Write-Warning "jo: no match for '$($Query -join ' ')'"
        return
    }

    Invoke-Item $target.Path
}

Set-Alias -Name jo -Value Invoke-Jo -Scope Global
