# Build only from committed files. Use a fresh directory to protect previous builds.
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[0-9]+\.[0-9]+\.[0-9]+(-[a-z0-9.-]+)?$')]
    [string]$Version,
    [Parameter(Mandatory)]
    [string]$OutputDirectory
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$name = "mkvtoolnix-windows-scripts-$Version"
$directory = New-Item -ItemType Directory -Path $OutputDirectory
$zip = Join-Path $directory.FullName "$name.zip"
& git -C $root archive --format=zip "--prefix=$name/" "--output=$zip" HEAD -- README.md LICENSE CHANGELOG.md scripts/ALLtoMKV.bat scripts/mkvAddCover.bat scripts/toMKV.bat
if ($LASTEXITCODE -ne 0) { throw 'Could not archive the committed portable files.' }

$hash = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
"$hash  $name.zip" | Set-Content -LiteralPath "$zip.sha256" -Encoding ascii
