# === 04 — B4: xp_cmdshell / OLE (Linux'ta yapisal olarak yok) ===
$D   = 'Ubuntu-22.04'
$SQL = '/mnt/c/Users/Sait/Documents/bilisim-kulubu/vt-guvenligi-odev/calistir/sql'

Write-Host "==> SQL Server baslatiliyor..." -ForegroundColor Cyan
wsl -d $D -u root bash -lc "systemctl start mssql-server; sleep 5" | Out-Null

Write-Host "==> xp_cmdshell / OLE acma denemesi (beklenen: 'not supported')..." -ForegroundColor Yellow
wsl -d $D -u root bash -lc "q -i '$SQL/xpcmdshell_dene.sql'"
Write-Host "Bitti. 'not supported by this edition' = OS-komutu saldiri yuzeyi yapisal olarak yok." -ForegroundColor Green
