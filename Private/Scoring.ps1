function Get-FrecencyScore {
    param(
        [long]$Count,
        [long]$LastAccessed
    )

    $now     = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $ageSecs = $now - $LastAccessed

    $weight = switch ($ageSecs) {
        { $_ -lt 3600   } { 4.0;   break }
        { $_ -lt 86400  } { 2.0;   break }
        { $_ -lt 604800 } { 1.0;   break }
        { $_ -lt 2592000} { 0.5;   break }
        default            { 0.25 }
    }

    return $Count * $weight
}

function Select-BestMatch {
    param(
        [object[]]$Entries,
        [string[]]$QueryWords,
        [string]$CurrentPath
    )

    # Filter: all query words must appear in path (case-insensitive)
    $matches = $Entries | Where-Object {
        $path = $_.Path
        $allMatch = $true
        foreach ($word in $QueryWords) {
            if ($path -notmatch [regex]::Escape($word)) {
                $allMatch = $false
                break
            }
        }
        $allMatch
    }

    if (-not $matches) { return $null }

    # Score and sort
    $scored = $matches | ForEach-Object {
        [PSCustomObject]@{
            Entry = $_
            Score = Get-FrecencyScore -Count ([long]$_.Count) -LastAccessed ([long]$_.LastAccessed)
        }
    } | Sort-Object Score -Descending

    # Skip current directory if possible
    $best = $scored | Where-Object { $_.Entry.Path -ne $CurrentPath } | Select-Object -First 1
    if (-not $best) {
        $best = $scored | Select-Object -First 1
    }

    return $best.Entry
}
