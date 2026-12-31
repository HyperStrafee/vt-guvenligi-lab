# === 07 — B6: Denetim (audit) trigger ===
$D   = 'Ubuntu-22.04'
$SQL = '/mnt/c/Users/Sait/Documents/bilisim-kulubu/vt-guvenligi-odev/calistir/sql'

Write-Host "==> SQL Server baslatiliyor..." -ForegroundColor Cyan
wsl -d $D -u root bash -lc "systemctl start mssql-server; sleep 5" | Out-Null

Write-Host "==> MUSTERI tablosu + audit trigger + UPDATE/DELETE simulasyonu..." -ForegroundColor Green
wsl -d $D -u root bash -lc "q -i '$SQL/audit.sql'"
Write-Host "Bitti. (Denetim logu kim/ne zaman/neyi degistirdi bilgisini tutar.)" -ForegroundColor Green
