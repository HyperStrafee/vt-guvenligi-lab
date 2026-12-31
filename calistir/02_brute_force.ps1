# === 02 — B3: Brute Force saldirisi + tespiti ===
# Kullanim:  .\02_brute_force.ps1            (250 deneme)
#            .\02_brute_force.ps1 -Deneme 150
param([int]$Deneme = 250)
$D   = 'Ubuntu-22.04'
$SQL = '/mnt/c/Users/Sait/Documents/bilisim-kulubu/vt-guvenligi-odev/calistir/sql'

Write-Host "==> SQL Server baslatiliyor..." -ForegroundColor Cyan
wsl -d $D -u root bash -lc "systemctl start mssql-server; sleep 5" | Out-Null

Write-Host "==> SALDIRI: sa hesabina $Deneme hatali giris..." -ForegroundColor Red
wsl -d $D -u root --exec /usr/bin/bash /root/lab/host/run_bruteforce.sh $Deneme

Write-Host "==> TESPIT yordami kuruluyor..." -ForegroundColor Cyan
wsl -d $D -u root bash -lc "q -i '$SQL/detection_proc.sql'" | Out-Null

Write-Host "==> ALARM:" -ForegroundColor Green
wsl -d $D -u root bash -lc "q -Q 'EXEC dbo.BRUTE_FORCE_DETECTION'"

Write-Host "==> TESHIS (sayisal dokum):" -ForegroundColor Cyan
wsl -d $D -u root bash -lc "q -i '$SQL/teshis.sql'"
Write-Host "Bitti." -ForegroundColor Green
