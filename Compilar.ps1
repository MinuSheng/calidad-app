param([switch]$Offline)
$ErrorActionPreference = 'Stop'
$env:JAVA_HOME = (Get-ChildItem "$PSScriptRoot\.local\jdk\jdk-17*" -Directory | Select-Object -First 1).FullName
$env:ANDROID_HOME = "$PSScriptRoot\.local\sdk"
$env:GRADLE_USER_HOME = "$PSScriptRoot\.local\gradle-home"
$dir = "$env:LOCALAPPDATA\SNDR-Calidad\firma"
$env:CALIDAD_KEYSTORE = "$dir\calidad.keystore"
$project = "$PSScriptRoot\android-bubble-app"
$apk = "$project\app\build\outputs\apk\debug\app-debug.apk"
$options = @('assembleDebug','--no-daemon')
if ($Offline) { $options += '--offline' }
try {
    foreach ($name in 'store','key') {
        $secret = Get-Content "$dir\$name.dpapi" | ConvertTo-SecureString
        Set-Item "Env:CALIDAD_$($name.ToUpper())_PASSWORD" ([Net.NetworkCredential]::new('', $secret).Password)
    }
    & "$PSScriptRoot\.local\gradle\gradle-8.5\bin\gradle.bat" -p $project @options
    if ($LASTEXITCODE) { throw 'Fallo de Gradle' }
} finally {
    $env:CALIDAD_STORE_PASSWORD = $null
    $env:CALIDAD_KEY_PASSWORD = $null
}
$cert = & "$env:ANDROID_HOME\build-tools\34.0.0\apksigner.bat" verify --print-certs $apk
if ($LASTEXITCODE -or $cert -notcontains 'Signer #1 certificate SHA-256 digest: 6caef085af6b1968a57725bf8b8088ce53a5e0a5125db20c3faae4339adbae1b') {
    throw 'Firma incorrecta. No instalar.'
}
Copy-Item $apk "$PSScriptRoot\Calidad.apk" -Force
Write-Host "Firma verificada. APK en $PSScriptRoot\Calidad.apk"
