# Makon24 ilovasini USB orqali ulangan Android telefonda ishga tushirish (debug, lokal HTTP).
# Backend manzili avtomatik aniqlanadi: avval Mobile Hotspot (192.168.137.x), bo'lmasa Wi-Fi IP.
# Ishlatish:  powershell -ExecutionPolicy Bypass -File scripts\local\run-phone.ps1 [-Ip 192.168.137.1] [-Apk]
#   -Apk : flutter run o'rniga APK yig'adi (telefonga qo'lda o'rnatish uchun).
param([string]$Ip, [switch]$Apk)
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
Set-Location $root

if (-not $Ip) {
    $ips = Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' }
    $hotspot = $ips | Where-Object { $_.IPAddress -like '192.168.137.*' } | Select-Object -First 1
    $wifi = $ips | Where-Object { $_.InterfaceAlias -like 'Wi-Fi*' } | Select-Object -First 1
    if ($hotspot) { $Ip = $hotspot.IPAddress } elseif ($wifi) { $Ip = $wifi.IPAddress } else {
        Write-Host 'Lokal IP topilmadi. Mobile Hotspot''ni yoqing yoki -Ip bilan bering.' -ForegroundColor Red; exit 1
    }
}
$url = "http://${Ip}:8080/api"
Write-Host "API_BASE_URL = $url"
try { $null = Invoke-RestMethod -TimeoutSec 5 "$url/test"; Write-Host 'Backend shu manzilda javob berdi.' -ForegroundColor Green }
catch { Write-Host 'Ogohlantirish: backend shu manzilda javob bermadi (scripts\local\check-local.ps1).' -ForegroundColor Yellow }

if ($Apk) {
    flutter build apk --debug "--dart-define=API_BASE_URL=$url"
    Write-Host 'APK: build\app\outputs\flutter-apk\app-debug.apk' -ForegroundColor Green
} else {
    flutter run --debug "--dart-define=API_BASE_URL=$url"
}
