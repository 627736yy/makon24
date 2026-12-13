# Makon24 - telefon (hotspot / lokal Wi-Fi) backendga ulanishi uchun 8080 portni ochish.
# Faqat lokal tarmoqdan (LocalSubnet) ruxsat beriladi; internetdan kirish ochilmaydi.
# ADMINISTRATOR sifatida ishga tushiring:
#   powershell -ExecutionPolicy Bypass -File scripts\local\firewall-allow-8080.ps1
# Qoidani olib tashlash:
#   Remove-NetFirewallRule -DisplayName 'Makon24 backend 8080 (lokal)'
$name = 'Makon24 backend 8080 (lokal)'
$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host 'Bu skript Administrator huquqi bilan ishga tushirilishi kerak.' -ForegroundColor Red
    exit 1
}
if (Get-NetFirewallRule -DisplayName $name -ErrorAction SilentlyContinue) {
    Write-Host "Qoida allaqachon mavjud: $name" -ForegroundColor Green
    exit 0
}
New-NetFirewallRule -DisplayName $name -Direction Inbound -Action Allow -Protocol TCP -LocalPort 8080 `
    -RemoteAddress LocalSubnet -Profile Any | Out-Null
Write-Host "Qoida yaratildi: $name (TCP 8080, faqat lokal tarmoq)" -ForegroundColor Green
