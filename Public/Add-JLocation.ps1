function Add-JLocation {
    $current = $PWD.ProviderPath
    if (-not $current) { return }
    if ($current -eq $script:LastLocation) { return }

    $script:LastLocation = $current
    $script:Entries = Update-JEntry -Entries $script:Entries -Path $current
    Save-JDatabase -Entries $script:Entries
}
