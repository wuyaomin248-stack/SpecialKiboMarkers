param(
    [string]$VCToolsInstallDir = $env:VCToolsInstallDir,
    [string]$WindowsSdkDir = $env:WindowsSdkDir,
    [string]$WindowsSdkVersion = $env:WindowsSDKVersion,
    [switch]$Test
)
$ErrorActionPreference = 'Stop'

if ($VCToolsInstallDir -and $WindowsSdkDir -and $WindowsSdkVersion) {
    $WindowsSdkVersion = $WindowsSdkVersion.TrimEnd('\', '/')
    $env:PATH = "$(Join-Path $VCToolsInstallDir 'bin/Hostx64/x64');$env:PATH"
    $env:INCLUDE = @(
        (Join-Path $VCToolsInstallDir 'include'),
        (Join-Path $WindowsSdkDir "Include/$WindowsSdkVersion/ucrt"),
        (Join-Path $WindowsSdkDir "Include/$WindowsSdkVersion/shared"),
        (Join-Path $WindowsSdkDir "Include/$WindowsSdkVersion/um")
    ) -join ';'
    $env:LIB = @(
        (Join-Path $VCToolsInstallDir 'lib/x64'),
        (Join-Path $WindowsSdkDir "Lib/$WindowsSdkVersion/ucrt/x64"),
        (Join-Path $WindowsSdkDir "Lib/$WindowsSdkVersion/um/x64")
    ) -join ';'
}
$compiler = Get-Command cl.exe -ErrorAction SilentlyContinue
if (-not $compiler) {
    throw 'Use Developer PowerShell for VS 2022 (x64), or supply the three toolchain directory/version parameters.'
}
$source = Join-Path $PSScriptRoot 'SpecialKiboMarkers'
$output = Join-Path $PSScriptRoot 'out/SpecialKiboMarkers'
$objects = Join-Path $PSScriptRoot 'out/obj'
New-Item -ItemType Directory -Path $output, $objects -Force | Out-Null
$arguments = @(
    '/nologo', '/std:c++20', '/EHsc', '/O2', '/MD', '/W4', '/WX', '/utf-8',
    '/Zc:threadSafeInit-', '/permissive-', '/Brepro',
    '/I', (Join-Path $PSScriptRoot 'sdk/include'), '/I', $source,
    '/LD', (Join-Path $source 'plugin.cpp'), (Join-Path $source 'map_scan.cpp'),
    ('/Fo' + $objects + '/'), ('/Fe' + (Join-Path $output 'plugin.dll')),
    '/link', '/INCREMENTAL:NO', '/Brepro', ('/IMPLIB:' + (Join-Path $objects 'plugin.lib'))
)
Push-Location -LiteralPath $objects
try {
    & $compiler.Source @arguments
    if ($LASTEXITCODE -ne 0) { throw "C++ build failed with exit code $LASTEXITCODE" }
} finally {
    Pop-Location
}
Copy-Item -LiteralPath (Join-Path $source 'manifest.json') -Destination $output -Force
foreach ($resource in @('locales', 'profile')) {
    $destination = Join-Path $output $resource
    if (Test-Path -LiteralPath $destination) { Remove-Item -LiteralPath $destination -Recurse -Force }
    Copy-Item -LiteralPath (Join-Path $source $resource) -Destination $output -Recurse
}
Get-FileHash -LiteralPath (Join-Path $output 'plugin.dll') -Algorithm SHA256
if ($Test) {
    $testExe = Join-Path $objects 'scan-recovery.exe'
    & $compiler.Source /nologo /std:c++20 /EHsc /O2 /MD /W4 /WX /utf-8 /Zc:threadSafeInit- /permissive- `
        /I (Join-Path $PSScriptRoot 'sdk/include') /I $source `
        (Join-Path $PSScriptRoot 'tests/scan_recovery.cpp') ('/Fo' + $objects + '/') ('/Fe' + $testExe) `
        /link /INCREMENTAL:NO ('/IMPLIB:' + (Join-Path $objects 'scan-recovery.lib'))
    if ($LASTEXITCODE -ne 0) { throw "Recovery test build failed with exit code $LASTEXITCODE" }
    & $testExe
    if ($LASTEXITCODE -ne 0) { throw "Recovery test failed with exit code $LASTEXITCODE" }
}
