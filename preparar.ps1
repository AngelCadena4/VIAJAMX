$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
function Run-Flutter { & flutter @args; if ($LASTEXITCODE -ne 0) { throw "Flutter fallo (codigo $LASTEXITCODE). Revisa el mensaje anterior." } }
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) { throw 'Flutter no esta en PATH. Ejecuta flutter doctor en una terminal.' }
# Genera exclusivamente los archivos nativos si el SDK no estaba disponible al empaquetar.
if (-not (Test-Path 'android/gradlew.bat')) {
    Write-Host 'Preparando la plataforma Android...' -ForegroundColor Cyan
    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ("viajamx_" + [Guid]::NewGuid().ToString('N'))
    Run-Flutter create --platforms=android --org mx.viajamx --project-name viajamx --no-pub $tmp
    Copy-Item (Join-Path $tmp 'android') -Destination . -Recurse -Force
    if (Test-Path (Join-Path $tmp '.metadata')) { Copy-Item (Join-Path $tmp '.metadata') -Destination . -Force }
    Remove-Item $tmp -Recurse -Force
    $manifest='android/app/src/main/AndroidManifest.xml'
    $xml=[IO.File]::ReadAllText((Join-Path $PSScriptRoot $manifest)).Replace('android:label="viajamx"','android:label="VIAJAMX"')
    [IO.File]::WriteAllText((Join-Path $PSScriptRoot $manifest),$xml,[Text.UTF8Encoding]::new($false))
}
Run-Flutter pub get
if (-not (Test-Path 'android/app/src/main/res/drawable-v21/launch_background.xml') -or -not (Test-Path 'android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml')) {
    & dart run flutter_launcher_icons; if ($LASTEXITCODE -ne 0) { throw 'No se pudieron generar los iconos.' }
    & dart run flutter_native_splash:create; if ($LASTEXITCODE -ne 0) { throw 'No se pudo generar el Splash Screen.' }
}
Write-Host 'Proyecto preparado. Abre un emulador Android o conecta tu celular y presiona F5.' -ForegroundColor Green
