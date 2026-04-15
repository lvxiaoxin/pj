@{
    ModuleVersion     = '1.0.0'
    GUID              = 'a1b2c3d4-e5f6-7890-abcd-ef1234567890'
    Author            = ''
    Description       = 'Autojump for PowerShell — navigate directories by frecency with `j`'
    PowerShellVersion = '5.1'
    RootModule        = 'j.psm1'
    FunctionsToExport = @('Invoke-J', 'Add-JLocation')
    AliasesToExport   = @('j')
    PrivateData       = @{
        PSData = @{
            Tags       = @('autojump', 'navigation', 'frecency', 'productivity')
            ProjectUri = ''
        }
    }
}
