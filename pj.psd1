@{
    ModuleVersion     = '1.1.0'
    GUID              = 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'
    Author            = ''
    Description       = 'Autojump for PowerShell — navigate directories by frecency with `j`'
    PowerShellVersion = '5.1'
    RootModule        = 'pj.psm1'
    FunctionsToExport = @('Invoke-J', 'Invoke-Jc', 'Invoke-Jo', 'Invoke-Jco', 'Add-JLocation')
    AliasesToExport   = @('j', 'jc', 'jo', 'jco')
    PrivateData       = @{
        PSData = @{
            Tags       = @('autojump', 'navigation', 'frecency', 'productivity')
            ProjectUri = ''
        }
    }
}
