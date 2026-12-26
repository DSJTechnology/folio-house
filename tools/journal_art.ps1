# Rebuild the book textures and illustrated catalogue with system drawing primitives.
# In Windows PowerShell or pwsh, run this file from a normal local script context.
$ErrorActionPreference = "Stop"
Push-Location (Join-Path $PSScriptRoot "..")
try {
    $sources = @("./tools/journal_art.cs","./tools/journal_plates.cs")
    if ($PSVersionTable.PSEdition -eq "Core") {
        $drawing = [System.Drawing.Bitmap].Assembly.Location
        $refs = @($drawing,[System.Drawing.Color].Assembly.Location,"System.Runtime","System.Runtime.InteropServices","System.Collections")
        $refs += (Get-ChildItem -LiteralPath (Split-Path $drawing) -Filter "System.Private.Windows*.dll").FullName
        Add-Type -Path $sources -ReferencedAssemblies $refs
    } else {
        Add-Type -Path $sources -ReferencedAssemblies System.Drawing
    }
    [JournalArt]::Draw((Get-Location).Path)
    [FolioPlates]::Draw((Get-Location).Path)
} finally {
    Pop-Location
}
