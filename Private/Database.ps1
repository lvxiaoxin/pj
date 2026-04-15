$script:DbDir  = Join-Path $env:APPDATA 'j'
$script:DbPath = Join-Path $script:DbDir 'db.csv'

function Get-JDatabase {
    if (-not (Test-Path $script:DbPath)) {
        return @()
    }
    Import-Csv -Path $script:DbPath
}

function Save-JDatabase {
    param([object[]]$Entries)

    if (-not (Test-Path $script:DbDir)) {
        New-Item -ItemType Directory -Path $script:DbDir | Out-Null
    }

    $Entries | Export-Csv -Path $script:DbPath -NoTypeInformation
}

function Prune-JDatabase {
    param([object[]]$Entries)

    $cutoff = [DateTimeOffset]::UtcNow.AddDays(-90).ToUnixTimeSeconds()
    $pruned = $Entries | Where-Object { [long]$_.LastAccessed -ge $cutoff }

    # Cap at 1000 entries — drop lowest scoring
    if ($pruned.Count -gt 1000) {
        $pruned = $pruned |
            Sort-Object { [long]$_.Count } -Descending |
            Select-Object -First 1000
    }

    return $pruned
}

function Update-JEntry {
    param(
        [object[]]$Entries,
        [string]$Path
    )

    $now = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()
    $existing = $Entries | Where-Object { $_.Path -eq $Path }

    if ($existing) {
        $existing.Count        = [string]([long]$existing.Count + 1)
        $existing.LastAccessed = [string]$now
        return $Entries
    }

    $new = [PSCustomObject]@{
        Path         = $Path
        Count        = '1'
        LastAccessed = [string]$now
    }
    return @($Entries) + $new
}
