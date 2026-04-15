function Add-JLocation {
    $current = $PWD.ProviderPath
    if (-not $current) { return }
    if ($current -eq $script:LastLocation) { return }

    $script:LastLocation = $current

    $entries = Get-JDatabase
    $entries = Update-JEntry -Entries $entries -Path $current
    Save-JDatabase -Entries $entries
}
