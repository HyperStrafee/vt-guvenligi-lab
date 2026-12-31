# === 06 — B5: Hesap yonetimi (en az yetki) ===
$D   = 'Ubuntu-22.04'
$SQL = '/mnt/c/Users/Sait/Documents/bilisim-kulubu/vt-guvenligi-odev/calistir/sql'

Write-Host "==> SQL Server baslatiliyor..." -ForegroundColor Cyan
wsl -d $D -u root bash -lc "systemctl start mssql-server; sleep 5" | Out-Null

Write-Host "==> app_user (en az yetki), ayrilan_personel (devre disi), sa (guclendir)..." -ForegroundColor Green
wsl -d $D -u root bash -lc "q -i '$SQL/hesap_yonetimi.sql'"
Write-Host "Bitti." -ForegroundColor Green
