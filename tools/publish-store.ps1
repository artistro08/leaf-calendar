# Builds the Microsoft Store package of Leaf Calendar: the unsigned Release (Native AOT) MSIX with the Store's package
# name, copied to the path given. The Store signs the package itself. The manifest keeps the sideload name
# (LeafCalendar) so GitHub installs and their data stay where they are; only this build swaps in the Store's name, and
# the manifest is put back afterward. Used by the release workflow to submit each version to the Store.
param([Parameter(Mandatory)][string]$OutFile)

$ErrorActionPreference = 'Stop'
$root     = Split-Path $PSScriptRoot -Parent
$manifest = Join-Path $root 'src/LeafCalendar.App/Package.appxmanifest'

# Store Identity (Partner Center › Leaf Calendar › Product identity; the publisher already matches)
$StoreName = 'artistro08.LeafCalendar'

$original = [IO.File]::ReadAllBytes($manifest)
try {
    $text = [Text.Encoding]::UTF8.GetString($original)
    $patched = $text -replace '<Identity Name="LeafCalendar"', "<Identity Name=`"$StoreName`""
    if ($patched -eq $text) { throw 'The manifest has no <Identity Name="LeafCalendar"> to replace.' }
    [IO.File]::WriteAllText($manifest, $patched, [Text.UTF8Encoding]::new($false))

    & (Join-Path $PSScriptRoot 'publish-aot.ps1')
    if ($LASTEXITCODE) { exit $LASTEXITCODE }
}
finally {
    [IO.File]::WriteAllBytes($manifest, $original)
}

$msix = Get-ChildItem (Join-Path $root 'src/LeafCalendar.App/AppPackages') -Recurse -Filter '*.msix' | Select-Object -First 1
Copy-Item $msix.FullName $OutFile
Write-Host "Store package: $OutFile"
