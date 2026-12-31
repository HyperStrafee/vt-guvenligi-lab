# === 11 — Temizlik / sifirlama ===
$D   = 'Ubuntu-22.04'
$SQL = '/mnt/c/Users/Sait/Documents/bilisim-kulubu/vt-guvenligi-odev/calistir/sql'

Write-Host "==> Sunucular durduruluyor..." -ForegroundColor Yellow
wsl -d $D -u root bash -lc "pkill -f ftp_server.py 2>/dev/null; pkill -f mail_server.py 2>/dev/null; true" | Out-Null

Write-Host "==> Lab login'leri + HR/AUDIT veritabanlari siliniyor..." -ForegroundColor Yellow
wsl -d $D -u root bash -lc "q -i '$SQL/temizle.sql'"

Write-Host "==> Sizdirma/mail kutulari ve artik yedek temizleniyor..." -ForegroundColor Yellow
wsl -d $D -u root bash -lc "rm -f /root/lab/host/EXFIL_DROP/* /root/lab/host/MAIL_DROP/* /var/opt/mssql/data/HR_exfil.bak 2>/dev/null; echo temizlendi"
Write-Host "Temizlendi. Yeniden kurmak icin 03_sqli / 02_brute_force vb. calistir." -ForegroundColor Green
