# Hazır Scriptler (tek tıkla senaryolar)

Her senaryoyu tek komutla çalıştıran PowerShell başlatıcıları. Hepsi arka planda izole
`Ubuntu-22.04` WSL dağıtımındaki SQL Server'a gider; gerçek bilgisayarına dokunmaz.
Komutların tamamı canlı ortamda test edildi.

## Çalıştırma

Windows PowerShell'i bu klasörde aç ve scripti çağır. PowerShell `.ps1` çalıştırmayı
engellerse başına şunu ekle:

```powershell
powershell -ExecutionPolicy Bypass -File .\02_brute_force.ps1
```

Ya da bu oturum için kısıtlamayı kaldır:
```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

## Scriptler

| Script | Ne yapar |
|---|---|
| `01_baslat.ps1` | SQL Server'ı başlatır, sürümü ve veritabanlarını gösterir |
| `02_brute_force.ps1` | **B3** — sa'ya brute force saldırısı + tespiti (varsayılan 250 deneme; `-Deneme 150` ile değişir) |
| `03_sqli.ps1` | **B4** — SQL Injection: 31337 kanıtı + sysadmin backdoor |
| `04_xpcmdshell.ps1` | **B4** — xp_cmdshell/OLE açma denemesi (Linux'ta "not supported") |
| `09_exfil_ftp.ps1` | **B4** — HR yedeğini alır, FTP ile sızdırır, EXFIL_DROP'u gösterir |
| `05_savunma.ps1` | **B5** — backdoor tespit + silme + doğrulama (sertleştirme) |
| `06_hesap_yonetimi.ps1` | **B5** — app_user (en az yetki), devre dışı hesap, sa güçlendirme |
| `08_database_mail.ps1` | **B5** — saldırı uyarı maili gönderir, yakalanan maili gösterir |
| `07_audit.ps1` | **B6** — audit trigger + UPDATE/DELETE kaydı |
| `10_tum_lab.ps1` | Yukarıdaki zincirin **tamamını** sırayla çalıştırır |
| `11_temizle.ps1` | Lab veritabanlarını/login'leri siler, kutuları boşaltır (başa dön) |
| `00_durdur.ps1` | Sunucuları + SQL Server'ı durdurur |

## Örnek akış

```powershell
.\01_baslat.ps1          # ortamı aç
.\02_brute_force.ps1     # saldırıyı yap, tespiti gör
.\05_savunma.ps1         # savun
.\11_temizle.ps1         # baştan almak istersen sıfırla
```

## İçerik

- `sql/` — başlatıcıların çağırdığı Linux-uyumlu T-SQL dosyaları (WSL `/mnt/c` üzerinden okur).
- `sunucu/` — WSL içindeki yardımcı kabuk scriptleri (`run_ftp.sh`, `run_mail.sh`, `run_bruteforce.sh`).
  Bunlar `/root/lab/host/` altına kopyalıdır; WSL'i sıfırdan kurarsan oraya tekrar kopyala.

> Not: sa parolası `Sa!CokGuclu#Parola2026`. `03_sqli` sa parolasını **değiştirmez**
> (demodaki Windows .NET uygulaması kullanılmadığı için). Ayrıntılı kullanım: `../KULLANIM.md`.

---
*İzole lab ortamı, eğitim amaçlıdır. Saldırı teknikleri yalnızca savunmayı öğrenmek içindir.*
