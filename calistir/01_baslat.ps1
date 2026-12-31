# === 01 — SQL Server'i baslat ve dogrula ===
$D = 'Ubuntu-22.04'
Write-Host "==> SQL Server baslatiliyor (WSL: $D)..." -ForegroundColor Cyan
wsl -d $D -u root bash -lc "systemctl start mssql-server; sleep 6; printf 'durum: '; systemctl is-active mssql-server"
Write-Host "==> Surum:" -ForegroundColor Cyan
wsl -d $D -u root bash -lc "q -Q 'SELECT @@VERSION' -h -1"
Write-Host "==> Veritabanlari:" -ForegroundColor Cyan
wsl -d $D -u root bash -lc "q -Q 'SELECT name FROM sys.databases'"
Write-Host "Hazir." -ForegroundColor Green
