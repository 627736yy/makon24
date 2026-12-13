# Makon24 - lokal muhit tekshiruvi (hech narsani o'zgartirmaydi).
# Ishlatish:  powershell -ExecutionPolicy Bypass -File scripts\local\check-local.ps1
$ErrorActionPreference = 'Continue'
$port = 8080

function Write-Ok($t)   { Write-Host "[OK]   $t" -ForegroundColor Green }
function Write-Warn($t) { Write-Host "[DIQQAT] $t" -ForegroundColor Yellow }
function Write-Bad($t)  { Write-Host "[XATO] $t" -ForegroundColor Red }

Write-Host "`n=== 1. MySQL (3306) ==="
if (Get-NetTCPConnection -LocalPort 3306 -State Listen -ErrorAction SilentlyContinue) { Write-Ok 'MySQL 3306 portda ishlayapti' }
else { Write-Bad 'MySQL ishlamayapti - MySQL80 xizmatini ishga tushiring (services.msc)' }

Write-Host "`n=== 2. Backend ($port) ==="
$listen = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue | Select-Object -First 1
$javaPath = $null
if (-not $listen) {
    Write-Bad "Backend $port portda ishlamayapti - scripts\local\start-backend.ps1 ni ishga tushiring"
} else {
    $proc = Get-CimInstance Win32_Process -Filter "ProcessId=$($listen.OwningProcess)"
    $javaPath = $proc.ExecutablePath
    Write-Ok "Port $port band: PID $($listen.OwningProcess) ($javaPath), manzil $($listen.LocalAddress)"
    if ($listen.LocalAddress -in @('127.0.0.1', '::1')) { Write-Bad 'Backend faqat localhost''da tinglayapti - telefon ulana olmaydi' }
    try {
        $r = Invoke-RestMethod -TimeoutSec 5 "http://localhost:$port/api/test"
        Write-Ok "GET /api/test: $($r.message)"
    } catch { Write-Bad "Backend javob bermadi: $($_.Exception.Message)" }
}

Write-Host "`n=== 3. Tarmoq manzillari (telefon uchun API_BASE_URL) ==="
$ips = Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' }
$hotspot = $ips | Where-Object { $_.IPAddress -like '192.168.137.*' } | Select-Object -First 1
foreach ($ip in $ips) { Write-Host ("  {0,-30} {1}" -f $ip.InterfaceAlias, $ip.IPAddress) }
if ($hotspot) { Write-Ok "Mobile Hotspot yoqilgan: telefon uchun http://$($hotspot.IPAddress):$port/api" }
else { Write-Warn 'Mobile Hotspot yoqilmagan (192.168.137.x topilmadi). Sozlamalar > Tarmoq > Mobil hotspot.' }
foreach ($ip in $ips) {
    try { $null = Invoke-RestMethod -TimeoutSec 5 "http://$($ip.IPAddress):$port/api/test"; Write-Ok "http://$($ip.IPAddress):$port/api/test javob berdi" }
    catch { Write-Warn "http://$($ip.IPAddress):$port/api/test javob bermadi" }
}

Write-Host "`n=== 4. Windows Firewall ==="
$portRule = Get-NetFirewallRule -DisplayName 'Makon24 backend 8080 (lokal)' -ErrorAction SilentlyContinue | Where-Object { $_.Enabled -eq 'True' }
$appRule = $false
if ($javaPath) {
    $appRule = [bool](Get-NetFirewallApplicationFilter | Where-Object { $_.Program -ieq $javaPath } |
        Get-NetFirewallRule | Where-Object { $_.Enabled -eq 'True' -and $_.Direction -eq 'Inbound' -and $_.Action -eq 'Allow' })
}
if ($portRule) { Write-Ok "Port qoidasi bor: 'Makon24 backend 8080 (lokal)'" }
elseif ($appRule) { Write-Ok "Backend Java dasturi uchun kiruvchi ruxsat bor ($javaPath)" }
else {
    Write-Bad 'Telefondan ulanish Firewall tomonidan bloklanadi.'
    Write-Host '       Yechim A: backendni scripts\local\start-backend.ps1 bilan (JDK 17, ruxsati bor) ishga tushiring.'
    Write-Host '       Yechim B: Administrator PowerShell''da scripts\local\firewall-allow-8080.ps1 ni bir marta ishga tushiring.'
}
Write-Host ''
