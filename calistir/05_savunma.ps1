# === 05 — B5: Savunma (backdoor temizligi + sertlestirme) ===
$D   = 'Ubuntu-22.04'
$SQL = '/mnt/c/Users/Sait/Documents/bilisim-kulubu/vt-guvenligi-odev/calistir/sql'

Write-Host "==> SQL Server baslatiliyor..." -ForegroundColor Cyan
wsl -d $D -u root bash -lc "systemctl start mssql-server; sleep 5" | Out-Null

Write-Host "==> SAVUNMA: backdoor tespit + silme + dogrulama..." -ForegroundColor Green
wsl -d $D -u root bash -lc "q -i '$SQL/savunma_temizlik.sql'"
Write-Host "Bitti. (hacker 0 satir = temizlendi.)" -ForegroundColor Green
