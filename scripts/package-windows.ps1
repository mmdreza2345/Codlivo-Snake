[CmdletBinding()]
param(
    [Parameter(Mandatory)] [string] $BundleDirectory,
    [Parameter(Mandatory)] [string] $OutputDirectory
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$root = Split-Path -Parent $PSScriptRoot
$bundle = (Resolve-Path -LiteralPath $BundleDirectory).ProviderPath
foreach ($required in @(
    'codlivo-snake.exe', 'flutter_windows.dll', 'msvcp140.dll',
    'vcruntime140.dll', 'vcruntime140_1.dll', 'data/app.so',
    'data/icudtl.dat', 'data/flutter_assets/AssetManifest.bin'
)) {
    $path = Join-Path $bundle $required
    if (-not (Test-Path -LiteralPath $path -PathType Leaf) -or
        (Get-Item -LiteralPath $path).Length -eq 0) {
        throw "Incomplete Windows release bundle. Required file: $required"
    }
}

$metadata = Get-Content -Raw -LiteralPath (Join-Path $root 'pubspec.yaml')
$version = [regex]::Match($metadata, '(?m)^version:\s*([0-9]+\.[0-9]+\.[0-9]+)').Groups[1].Value
if (-not $version) { throw 'Could not read the release version from pubspec.yaml.' }

$command = Get-Command ISCC.exe -CommandType Application -ErrorAction SilentlyContinue
$compiler = if ($command) { $command.Source } else {
    @(${env:ProgramFiles(x86)}, $env:ProgramFiles, "$env:LOCALAPPDATA\Programs") |
        Where-Object { $_ } |
        ForEach-Object { Join-Path $_ 'Inno Setup 6\ISCC.exe' } |
        Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } |
        Select-Object -First 1
}
if (-not $compiler) { throw 'Inno Setup 6 is required. Install it or put ISCC.exe on PATH.' }

$null = New-Item -ItemType Directory -Path $OutputDirectory -Force
$output = (Resolve-Path -LiteralPath $OutputDirectory).ProviderPath
$temp = Join-Path ([IO.Path]::GetTempPath()) "codlivo-snake-$([Guid]::NewGuid().ToString('N'))"
$stage = Join-Path $temp 'application'

try {
    $null = New-Item -ItemType Directory -Path $stage -Force
    Copy-Item -LiteralPath (Join-Path $bundle 'codlivo-snake.exe') -Destination $stage
    Get-ChildItem -LiteralPath $bundle -Filter '*.dll' -File |
        Copy-Item -Destination $stage
    Copy-Item -LiteralPath (Join-Path $bundle 'data') -Destination $stage -Recurse
    foreach ($document in @('LICENSE', 'NOTICE', 'docs/third-party.md', 'assets/fonts/OFL-Vazirmatn.txt')) {
        Copy-Item -LiteralPath (Join-Path $root $document) -Destination $stage
    }

    $archive = Join-Path $temp 'codlivo-snake-windows-x64.zip'
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::CreateFromDirectory($stage, $archive)

    $installerScript = Join-Path $PSScriptRoot 'windows-installer.iss'
    & $compiler "/O$temp" "/DPackageVersion=$version" "/DBundlePath=$stage" $installerScript
    if ($LASTEXITCODE -ne 0) { throw "Inno Setup compilation failed (exit $LASTEXITCODE)." }
    $installer = Join-Path $temp 'codlivo-snake-windows-x64-setup.exe'
    if ((Get-Item -LiteralPath $installer).Length -eq 0) { throw 'Inno Setup produced an empty installer.' }

    Move-Item -LiteralPath $archive, $installer -Destination $output -Force
} finally {
    if (Test-Path -LiteralPath $temp) { Remove-Item -LiteralPath $temp -Recurse -Force }
}
