# === 00 — Sunuculari ve SQL Server'i durdur ===
$D = 'Ubuntu-22.04'
Write-Host "==> Python sunuculari + SQL Server durduruluyor..." -ForegroundColor Yellow
wsl -d $D -u root bash -lc "pkill -f ftp_server.py 2>/dev/null; pkill -f mail_server.py 2>/dev/null; systemctl stop mssql-server; echo durduruldu"
Write-Host "Not: tum WSL'i kapatip RAM'i bosaltmak icin:  wsl --shutdown" -ForegroundColor DarkGray
