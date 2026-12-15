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
if (-not $compiler -and -not ($VCToolsInstallDir -and $WindowsSdkDir -and $WindowsSdkVersion)) {
    $programFilesX86 = [Environment]::GetEnvironmentVariable('ProgramFiles(x86)')
    if (-not $programFilesX86) { $programFilesX86 = 'C:\Program Files (x86)' }
    $vswhere = Join-Path $programFilesX86 'Microsoft Visual Studio/Installer/vswhere.exe'
    if (-not (Test-Path -LiteralPath $vswhere)) { throw 'cl.exe was not found and vswhere.exe is unavailable.' }
    $installation = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath | Select-Object -First 1
    if ($LASTEXITCODE -ne 0 -or -not $installation) { throw 'Visual Studio x64 C++ tools were not found by vswhere.' }
    $devCmd = Join-Path $installation 'Common7/Tools/VsDevCmd.bat'
    if (-not (Test-Path -LiteralPath $devCmd)) { throw 'VsDevCmd.bat is missing from the Visual Studio installation.' }
    $bootstrap = Join-Path $env:TEMP ('cabbird-vsdev-' + [guid]::NewGuid().ToString('N') + '.cmd')
    try {
        $lines = @('@echo off', ('call "' + $devCmd + '" -no_logo -arch=x64 -host_arch=x64 >nul'), 'if errorlevel 1 exit /b %ERRORLEVEL%', 'set')
        [IO.File]::WriteAllText($bootstrap, ($lines -join [Environment]::NewLine) + [Environment]::NewLine, [Text.Encoding]::ASCII)
        Push-Location -LiteralPath $PSScriptRoot
        try { $environment = & $env:ComSpec /d /c $bootstrap } finally { Pop-Location }
        if ($LASTEXITCODE -ne 0) { throw 'VsDevCmd.bat failed to initialize the x64 C++ environment.' }
    } finally { Remove-Item -LiteralPath $bootstrap -Force -ErrorAction SilentlyContinue }
    foreach ($line in $environment) {
        if ($line -match '^([^=]+)=(.*)$') { [Environment]::SetEnvironmentVariable($matches[1], $matches[2], 'Process') }
    }
    if (-not $VCToolsInstallDir) { $VCToolsInstallDir = $env:VCToolsInstallDir }
    if (-not $WindowsSdkDir) { $WindowsSdkDir = $env:WindowsSdkDir }
    if (-not $WindowsSdkVersion) { $WindowsSdkVersion = $env:WindowsSDKVersion }
    $compiler = Get-Command cl.exe -ErrorAction SilentlyContinue
    if (-not $compiler) { throw 'VsDevCmd.bat completed without exposing x64 cl.exe.' }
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
