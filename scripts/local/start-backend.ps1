# Makon24 backendni lokal ishga tushirish (lokal MySQL bilan, 8080 port, barcha tarmoq interfeyslarida).
# Ishlatish:  powershell -ExecutionPolicy Bypass -File scripts\local\start-backend.ps1
# Sozlamalar: backend\makon24-backend\src\main\resources\application-local.properties (gitga kirmaydi).
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$backend = Join-Path $root 'backend\makon24-backend'

# JDK 17 (Adoptium) - Windows Firewall'da unga allaqachon kiruvchi ruxsat bor, shuning uchun telefon ulana oladi.
$jdk = Get-ChildItem 'C:\Program Files\Eclipse Adoptium' -Directory -Filter 'jdk-17*' -ErrorAction SilentlyContinue |
    Sort-Object Name -Descending | Select-Object -First 1
if ($jdk) { $env:JAVA_HOME = $jdk.FullName } elseif (-not $env:JAVA_HOME) {
    Write-Host 'JDK 17 topilmadi. JAVA_HOME ni JDK 17+ ga sozlang.' -ForegroundColor Red; exit 1
}
Write-Host "JAVA_HOME = $env:JAVA_HOME"

if (-not (Test-Path (Join-Path $backend 'src\main\resources\application-local.properties')) -and -not $env:DB_PASSWORD) {
    Write-Host 'application-local.properties topilmadi. Namuna: backend\makon24-backend\application-local.properties.example' -ForegroundColor Red
    exit 1
}
$busy = Get-NetTCPConnection -LocalPort 8080 -State Listen -ErrorAction SilentlyContinue | Select-Object -First 1
if ($busy) {
    Write-Host "8080 port band (PID $($busy.OwningProcess)) - backend allaqachon ishlayotgan bo'lishi mumkin (masalan, VS Code'da)." -ForegroundColor Yellow
    Write-Host 'Avval uni to''xtating yoki shu backenddan foydalaning.' -ForegroundColor Yellow
    exit 1
}
Set-Location $backend
& .\mvnw.cmd spring-boot:run
