# === 03 — B4: SQL Injection (31337 + backdoor) ===
$D   = 'Ubuntu-22.04'
$SQL = '/mnt/c/Users/Sait/Documents/bilisim-kulubu/vt-guvenligi-odev/calistir/sql'

Write-Host "==> SQL Server baslatiliyor..." -ForegroundColor Cyan
wsl -d $D -u root bash -lc "systemctl start mssql-server; sleep 5" | Out-Null

Write-Host "==> Zafiyetli ortam kuruluyor (HR + SUGGESTION)..." -ForegroundColor Cyan
wsl -d $D -u root bash -lc "q -i '$SQL/sqli_kurulum.sql'"

Write-Host "==> SALDIRI: injection (31337) + sysadmin backdoor..." -ForegroundColor Red
wsl -d $D -u root bash -lc "q -i '$SQL/sqli_saldiri.sql'"
Write-Host "Bitti. (sysadmin_mi=1 gorduysen backdoor acildi.)" -ForegroundColor Green
