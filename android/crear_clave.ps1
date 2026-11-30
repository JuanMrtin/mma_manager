# Crea la clave de firma (android/bestar-release.jks) y android/key.properties.
# La contraseña la escribes tú y no se enseña. Ninguno de los dos archivos se
# sube a git: guarda una copia fuera del ordenador.
$ErrorActionPreference = 'Stop'
$android = $PSScriptRoot
$jks = Join-Path $android 'bestar-release.jks'
$props = Join-Path $android 'key.properties'
if ((Test-Path $jks) -or (Test-Path $props)) {
    Write-Host 'Ya hay una clave o un key.properties en android/. No se toca nada.' -ForegroundColor Yellow
    exit 1
}
$keytool = Join-Path $env:ProgramFiles 'Android\Android Studio\jbr\bin\keytool.exe'
if (-not (Test-Path $keytool)) { $keytool = 'keytool' }

function Read-Clave([string]$texto) {
    $s = Read-Host $texto -AsSecureString
    $p = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($s)
    try { [Runtime.InteropServices.Marshal]::PtrToStringBSTR($p) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($p) }
}
$a = Read-Clave 'Contrasena nueva (minimo 6, solo letras y numeros)'
$b = Read-Clave 'Repitela'
if ($a -cne $b) { Write-Host 'No coinciden.' -ForegroundColor Red; exit 1 }
if ($a -notmatch '^[A-Za-z0-9]{6,}$') { Write-Host 'Minimo 6, solo letras y numeros.' -ForegroundColor Red; exit 1 }

# Por el entorno y no por la linea de ordenes: asi no se ve en la lista de procesos.
$env:CLAVE_BESTAR = $a
& $keytool -genkeypair -keystore $jks -storetype PKCS12 -keyalg RSA -keysize 2048 -validity 10000 -alias bestar `
    -dname 'CN=BeStar MMA' -storepass:env CLAVE_BESTAR -keypass:env CLAVE_BESTAR
$codigo = $LASTEXITCODE
Remove-Item Env:CLAVE_BESTAR
if ($codigo -ne 0) { Write-Host 'keytool ha fallado.' -ForegroundColor Red; exit 1 }
[IO.File]::WriteAllText($props, "storePassword=$a`nkeyPassword=$a`nkeyAlias=bestar`nstoreFile=bestar-release.jks`n")
Write-Host "Hecho. Guarda una copia de $jks y de la contrasena fuera de este ordenador." -ForegroundColor Green
