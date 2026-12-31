# Offline packaging. No certificate, password or keystore is copied into the build.
[CmdletBinding()]
param(
    [ValidateSet("Windows","Android","Both")][string]$Platform="Both",
    [string]$Godot="godot",
    [string]$WindowsThumbprint=$env:SANHO_SIGNING_CERT,
    [string]$AndroidFingerprint=$env:SANHO_ANDROID_CERT_SHA256,
    [string]$BuildTools="36.0.0",
    [switch]$Build
)
$ErrorActionPreference="Stop"
$root=(Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..")).Path
$project=Join-Path $root "game"
$blocked=@()
$windowsTarget=$Platform -ne "Android"
$androidTarget=$Platform -ne "Windows"
$engine=Get-Command -Name $Godot -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1
if (!$engine){$blocked+="Godot executable"}
if ($windowsTarget) {
    $thumb=$WindowsThumbprint -replace '\s',''
    $cert=Get-ChildItem -Path Cert:\CurrentUser\My,Cert:\LocalMachine\My -CodeSigningCert |
        Where-Object { $_.Thumbprint -eq $thumb -and $_.HasPrivateKey -and $_.NotAfter -gt (Get-Date) -and $_.NotBefore -le (Get-Date) } |
        Select-Object -First 1
    if (!$cert){$blocked+="Windows code signing certificate and private key (SANHO_SIGNING_CERT)"}
}
if ($androidTarget) {
    $fingerprint=$AndroidFingerprint -replace '[:\s]',''
    if ($fingerprint -notmatch '^[0-9a-fA-F]{64}$'){$blocked+="Android certificate SHA256 (SANHO_ANDROID_CERT_SHA256)"}
    $ks=$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH
    if (!$ks -or !(Test-Path -LiteralPath $ks -PathType Leaf)){$blocked+="GODOT_ANDROID_KEYSTORE_RELEASE_PATH"}
    elseif ((Get-Item -LiteralPath $ks).Name -eq 'debug.keystore'){$blocked+="Release keystore required"}
    if (!$env:GODOT_ANDROID_KEYSTORE_RELEASE_USER){$blocked+="GODOT_ANDROID_KEYSTORE_RELEASE_USER"}
    if (!$env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD){$blocked+="GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD"}
    $signer="$env:ANDROID_HOME\build-tools\$BuildTools\apksigner.bat"
    if (!(Test-Path -LiteralPath $signer)){$blocked+="Android SDK apksigner"}
}
if ($blocked.Count) {
    foreach($item in $blocked){Write-Output "Missing: $item"}
    if($Build){throw "No export performed. Resolve the missing signing inputs for $Platform."}
    return
}
if (!$Build){Write-Output "Inputs present. Use -Build for a signed local export.";return}
$out=Join-Path $root ("build\release-"+(Get-Date -Format "yyyyMMdd-HHmmss"))
New-Item -ItemType Directory -Path $out | Out-Null
function Invoke-ShipExport([string]$Preset,[string]$Destination) {
    & $engine.Source --headless --path $project --export-release $Preset $Destination
    if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $Destination -PathType Leaf)){throw "Export failed for $Preset"}
}
if ($androidTarget) {
    $apk=Join-Path $out "unverified.apk"
    Invoke-ShipExport Android $apk
    $details=& $signer verify --print-certs $apk
    if ($LASTEXITCODE -ne 0 -or !($details -match "^Signer #1 certificate SHA-256 digest: $fingerprint$") -or ($details -match "CN=Android Debug")){throw "Unexpected Android signature. Do not distribute."}
    Rename-Item -LiteralPath $apk -NewName "HaiChienSanHo.apk"
}
if ($windowsTarget) {
    $folder=(New-Item -ItemType Directory -Path (Join-Path $out "Windows")).FullName
    $exe=Join-Path $folder "HaiChienSanHo.exe"
    Invoke-ShipExport Windows $exe
    if (!(Test-Path -LiteralPath (Join-Path $folder "HaiChienSanHo.pck"))){throw "Missing Windows pack"}
    $signed=Set-AuthenticodeSignature -FilePath $exe -Certificate $cert -HashAlgorithm SHA256
    $verify=Get-AuthenticodeSignature -LiteralPath $exe
    if ($signed.Status -ne "Valid" -or $verify.Status -ne "Valid" -or $verify.SignerCertificate.Thumbprint -ne $thumb){throw "Unexpected Windows signature. Do not distribute."}
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot "Thu-Kraken.cmd") -Destination $folder
    Get-ChildItem -Path (Join-Path $project "art") -Filter "*OFL.txt" | Copy-Item -Destination $folder
    Compress-Archive -Path "$folder\*" -DestinationPath (Join-Path $out "HaiChienSanHo-Windows.zip")
}
Write-Output "Verified local output: $out"
