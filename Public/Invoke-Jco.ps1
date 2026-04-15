function Invoke-Jco {
    [CmdletBinding()]
    param(
        [Parameter(ValueFromRemainingArguments)]
        [string[]]$Query
    )

    $current = $PWD.ProviderPath

    try {
        $children = Get-ChildItem -Path $current -Directory -Recurse -ErrorAction SilentlyContinue |
            Select-Object -ExpandProperty FullName
    } catch {
        Write-Warning "jco: could not enumerate children of '$current'"
        return
    }

    if (-not $children) {
        Write-Warning "jco: no subdirectories found under '$current'"
        return
    }

    if (-not $Query) {
        Invoke-Item $children[0]
        return
    }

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
        Write-Warning "jco: no child directory matching '$($Query -join ' ')' under '$current'"
        return
    }

    $entries = Get-JDatabase
    $scored  = @()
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

    Invoke-Item $best.Path
}

Set-Alias -Name jco -Value Invoke-Jco -Scope Global
