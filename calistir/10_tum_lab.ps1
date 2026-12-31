# === 10 — TAM LAB: saldiri -> savunma zincirini bastan sona calistir ===
$ErrorActionPreference = 'Continue'
$here = $PSScriptRoot
Write-Host "============================================" -ForegroundColor Magenta
Write-Host "   TAM LAB  -  saldiri + savunma zinciri"      -ForegroundColor Magenta
Write-Host "============================================" -ForegroundColor Magenta

& "$here\01_baslat.ps1"
& "$here\02_brute_force.ps1" -Deneme 250
& "$here\03_sqli.ps1"
& "$here\04_xpcmdshell.ps1"
& "$here\09_exfil_ftp.ps1"
& "$here\05_savunma.ps1"
& "$here\06_hesap_yonetimi.ps1"
& "$here\08_database_mail.ps1"
& "$here\07_audit.ps1"

Write-Host "============================================" -ForegroundColor Magenta
Write-Host "   TAM LAB BITTI"                              -ForegroundColor Green
Write-Host "   (Baslangica donmek icin: .\11_temizle.ps1)" -ForegroundColor DarkGray
Write-Host "============================================" -ForegroundColor Magenta
