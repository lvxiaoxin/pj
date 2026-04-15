function Invoke-Jc {
    [CmdletBinding()]
    param(
        [Parameter(ValueFromRemainingArguments)]
        [string[]]$Query
    )

    $current = $PWD.ProviderPath

    # Get all child directories recursively
    try {
        $children = Get-ChildItem -Path $current -Directory -Recurse -ErrorAction SilentlyContinue |
            Select-Object -ExpandProperty FullName
    } catch {
        Write-Warning "jc: could not enumerate children of '$current'"
        return
    }

    if (-not $children) {
        Write-Warning "jc: no subdirectories found under '$current'"
        return
    }

    if (-not $Query) {
        # No query — jump to first child
        Set-Location $children[0]
        Add-JLocation
        return
    }

    # Filter children by query words (case-insensitive)
    $matches = $children | Where-Object {
        $path = $_
        $allMatch = $true
        foreach ($word in $Query) {
            if ($path -notmatch [regex]::Escape($word)) {
                $allMatch = $false
                break
            }
        }
        $allMatch
    }

    if (-not $matches) {
        Write-Warning "jc: no child directory matching '$($Query -join ' ')' under '$current'"
        return
    }

    # Prefer matches from jump history (frecency), fall back to first alphabetical
    $entries  = Get-JDatabase
    $scored   = @()
    foreach ($m in $matches) {
        $entry = $entries | Where-Object { $_.Path -eq $m } | Select-Object -First 1
        if ($entry) {
            $scored += [PSCustomObject]@{
                Path  = $m
                Score = Get-FrecencyScore -Count ([long]$entry.Count) -LastAccessed ([long]$entry.LastAccessed)
            }
        } else {
            $scored += [PSCustomObject]@{ Path = $m; Score = 0 }
        }
    }

    $best = $scored | Sort-Object Score -Descending | Select-Object -First 1

    Set-Location $best.Path
    Add-JLocation
}

Set-Alias -Name jc -Value Invoke-Jc -Scope Global
