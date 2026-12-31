# === 08 — B5: Database Mail ile saldiri uyarisi ===
# Sahte SMTP sunucusunu baslatir, uyari mailini gonderir, yakalanan maili gosterir.
$D   = 'Ubuntu-22.04'
$SQL = '/mnt/c/Users/Sait/Documents/bilisim-kulubu/vt-guvenligi-odev/calistir/sql'

Write-Host "==> SQL Server baslatiliyor..." -ForegroundColor Cyan
wsl -d $D -u root bash -lc "systemctl start mssql-server; sleep 5; rm -f /root/lab/host/MAIL_DROP/*.eml" | Out-Null

Write-Host "==> Sahte SMTP sunucusu baslatiliyor (127.0.0.1:25)..." -ForegroundColor Cyan
Start-Process -FilePath wsl -ArgumentList "-d $D -u root --exec /usr/bin/bash /root/lab/host/run_mail.sh" -WindowStyle Hidden
Start-Sleep 3

Write-Host "==> Database Mail ile saldiri uyarisi gonderiliyor..." -ForegroundColor Green
wsl -d $D -u root bash -lc "q -i '$SQL/dbmail.sql'"
Start-Sleep 2

Write-Host "==> YAKALANAN MAIL (MAIL_DROP):" -ForegroundColor Green
wsl -d $D -u root bash -lc "cat /root/lab/host/MAIL_DROP/*.eml 2>/dev/null | head -14"
wsl -d $D -u root bash -lc "pkill -f mail_server.py 2>/dev/null; echo '(SMTP sunucusu durduruldu)'"
