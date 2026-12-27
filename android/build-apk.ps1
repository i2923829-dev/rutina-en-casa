param(
  [string]$JdkHome = $env:JAVA_HOME,
  [string]$AndroidSdk = $env:ANDROID_HOME,
  [string]$Keystore = '',
  [string]$KeystorePassword = '',
  [string]$KeyAlias = 'rutina',
  [string]$KeyPassword = '',
  [string]$VersionName = '1.1.0',
  [int]$VersionCode = 2,
  [string]$ApkBaseName = 'RutinaParaMiAmor'
)

$ErrorActionPreference = 'Stop'
$scriptDir = $PSScriptRoot
$projectRoot = Split-Path $scriptDir -Parent

if (-not $AndroidSdk -and $env:ANDROID_SDK_ROOT) { $AndroidSdk = $env:ANDROID_SDK_ROOT }
if (-not $JdkHome) { throw 'Indica -JdkHome o define JAVA_HOME con un JDK 17.' }
if (-not $AndroidSdk) { throw 'Indica -AndroidSdk o define ANDROID_HOME con el SDK de Android.' }

$buildTools = Join-Path $AndroidSdk 'build-tools\34.0.0'
$androidJar = Join-Path $AndroidSdk 'platforms\android-34\android.jar'
$aapt2 = Join-Path $buildTools 'aapt2.exe'
$zipalign = Join-Path $buildTools 'zipalign.exe'
$d8 = Join-Path $buildTools 'd8.bat'
$apksigner = Join-Path $buildTools 'apksigner.bat'
$javac = Join-Path $JdkHome 'bin\javac.exe'

foreach ($required in @($androidJar, $aapt2, $zipalign, $d8, $apksigner, $javac)) {
  if (-not (Test-Path $required)) { throw ("Falta una herramienta necesaria: " + $required) }
}

if (-not $Keystore) { $Keystore = Join-Path $projectRoot '.signing\rutina-en-casa-release.jks' }
if (-not (Test-Path $Keystore)) { throw ("No existe el keystore: " + $Keystore) }
if (-not $KeystorePassword) {
  $pwFile = Join-Path (Split-Path $Keystore -Parent) 'keystore-password.txt'
  if (Test-Path $pwFile) { $KeystorePassword = (Get-Content $pwFile -Raw).Trim() }
  else { throw 'Indica -KeystorePassword o crea .signing/keystore-password.txt.' }
}
if (-not $KeyPassword) { $KeyPassword = $KeystorePassword }

$env:JAVA_HOME = $JdkHome
$env:ANDROID_HOME = $AndroidSdk
$env:ANDROID_SDK_ROOT = $AndroidSdk
$env:Path = (Join-Path $JdkHome 'bin') + ';' + $buildTools + ';' + $env:Path

function Invoke-Native {
  param(
    [Parameter(Mandatory = $true)][string]$File,
    [Parameter(Mandatory = $true)][string[]]$Arguments
  )
  $old = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  $output = & $File @Arguments 2>&1
  $code = $LASTEXITCODE
  $ErrorActionPreference = $old
  if ($code -ne 0) {
    $output | ForEach-Object { Write-Output $_ }
    throw ("Fallo " + (Split-Path $File -Leaf) + " (exit " + $code + ")")
  }
  return $output
}

$buildDir = Join-Path $scriptDir '.build'
if (Test-Path $buildDir) { Remove-Item -Recurse -Force $buildDir }
$assetsDir = Join-Path $buildDir 'assets'
$genDir = Join-Path $buildDir 'gen'
$classesDir = Join-Path $buildDir 'classes'
$dexDir = Join-Path $buildDir 'dex'
$distDir = Join-Path $projectRoot 'dist'
foreach ($dir in @($assetsDir, $genDir, $classesDir, $dexDir, $distDir)) {
  New-Item -ItemType Directory -Path $dir -Force | Out-Null
}

$htmlSource = Join-Path $projectRoot 'rutina_en_casa.html'
if (-not (Test-Path $htmlSource)) { throw ("No existe " + $htmlSource) }
Copy-Item -LiteralPath $htmlSource -Destination (Join-Path $assetsDir 'rutina_en_casa.html') -Force
Write-Output '1/7 HTML copiado a assets'

$compiledRes = Join-Path $buildDir 'compiled-res.zip'
$resDir = Join-Path $scriptDir 'res'
Invoke-Native $aapt2 @('compile', '--dir', $resDir, '-o', $compiledRes) | Out-Null
Write-Output '2/7 Recursos compilados'

$baseApk = Join-Path $buildDir 'base.apk'
$manifest = Join-Path $scriptDir 'AndroidManifest.xml'
Invoke-Native $aapt2 @(
  'link', '-o', $baseApk, '-I', $androidJar,
  '--manifest', $manifest,
  '-A', $assetsDir,
  '--java', $genDir,
  '--auto-add-overlay',
  '--min-sdk-version', '23',
  '--target-sdk-version', '34',
  '--version-code', [string]$VersionCode,
  '--version-name', $VersionName,
  $compiledRes
) | Out-Null
Write-Output '3/7 APK base enlazado'

$rJava = Join-Path $genDir 'com\ismail\rutinaencasa\R.java'
$mainJava = Join-Path $scriptDir 'java\com\ismail\rutinaencasa\MainActivity.java'
Invoke-Native $javac @(
  '-encoding', 'UTF-8', '-source', '8', '-target', '8',
  '-bootclasspath', $androidJar, '-classpath', $androidJar,
  '-d', $classesDir, $rJava, $mainJava
) | Out-Null
Write-Output '4/7 Java compilado'

$classFiles = @(Get-ChildItem -Path $classesDir -Recurse -Filter '*.class' | Select-Object -ExpandProperty FullName)
$d8Args = @('--release', '--lib', $androidJar, '--min-api', '23', '--output', $dexDir) + $classFiles
Invoke-Native $d8 $d8Args | Out-Null
$dexFile = Join-Path $dexDir 'classes.dex'
if (-not (Test-Path $dexFile)) { throw 'D8 no genero classes.dex' }
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::Open($baseApk, [System.IO.Compression.ZipArchiveMode]::Update)
try {
  $existing = $zip.GetEntry('classes.dex')
  if ($existing) { $existing.Delete() }
  $entry = $zip.CreateEntry('classes.dex', [System.IO.Compression.CompressionLevel]::Optimal)
  $outStream = $entry.Open()
  try {
    $dexBytes = [System.IO.File]::ReadAllBytes($dexFile)
    $outStream.Write($dexBytes, 0, $dexBytes.Length)
  } finally {
    $outStream.Dispose()
    $zip.Dispose()
  }
} catch {
  try { $zip.Dispose() } catch {}
  throw
}
Write-Output '5/7 classes.dex incorporado'

$alignedApk = Join-Path $buildDir 'aligned.apk'
Invoke-Native $zipalign @('-f', '4', $baseApk, $alignedApk) | Out-Null
$finalApk = Join-Path $distDir ($ApkBaseName + '-v' + $VersionName + '.apk')
if (Test-Path $finalApk) { Remove-Item -Force $finalApk }
Invoke-Native $apksigner @(
  'sign', '--ks', $Keystore, '--ks-key-alias', $KeyAlias,
  '--ks-pass', ('pass:' + $KeystorePassword),
  '--key-pass', ('pass:' + $KeyPassword),
  '--out', $finalApk, $alignedApk
) | Out-Null
Write-Output '6/7 APK firmado'

$verifyOut = Invoke-Native $apksigner @('verify', '--verbose', '--print-certs', $finalApk)
Write-Output '7/7 Firma verificada'
$verifyOut | Where-Object { $_ -match 'Verifies|Verified using|Signer #1 certificate DN|Signer #1 certificate SHA-256' } | ForEach-Object { Write-Output ('  ' + $_) }

$hash = (Get-FileHash -Path $finalApk -Algorithm SHA256).Hash
$size = (Get-Item $finalApk).Length
Write-Output ('APK: ' + $finalApk)
Write-Output ('SIZE: ' + $size)
Write-Output ('SHA256: ' + $hash)
