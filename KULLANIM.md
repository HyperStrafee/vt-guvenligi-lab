# Sistemi Kullanma Kılavuzu (Runbook)

Bu dosya, labda kurduğumuz **izole WSL + SQL Server 2022** ortamını nasıl açıp kullanacağını adım adım anlatır. Tüm komutlar **Windows PowerShell**'de çalışır; her biri arka planda izole `Ubuntu-22.04` WSL dağıtımına gider. Gerçek bilgisayarına dokunmaz.

> Hızlı özet: `Ubuntu-22.04` dağıtımında SQL Server kurulu ve hazır. Tek yapman gereken servisi başlatıp bağlanmak.

---

## 0. 30 Saniyede Başlat

```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "systemctl start mssql-server; sleep 8; systemctl is-active mssql-server"
```

Çıktı `active` ise sistem hazır. (Servis **yeni başladıktan sonra** ilk birkaç saniye veritabanları "ısınırken" `cannot be autostarted` / `cannot open database` hatası verebilir — 10 sn bekleyip komutu tekrarla.) Bağlanıp kontrol et:

```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "q -Q 'SELECT name FROM sys.databases'"
```

---

## 1. Sistem Haritası (ne nerede)

| Şey | Yer | Not |
|---|---|---|
| WSL dağıtımı | `Ubuntu-22.04` | İzole; diğer dağıtımlara dokunulmaz |
| SQL Server | WSL içinde, `localhost:1433` | 2022 Developer Edition (Linux) |
| `sqlcmd` aracı | `/opt/mssql-tools18/bin/sqlcmd` | `-C` bayrağı sertifikaya güvenir |
| **`q` kısayolu** | `/usr/local/bin/q` | sa ile otomatik bağlanan yardımcı |
| Lab scriptleri | `/root/lab/` | Tüm `.sql` ve `.cmd` dosyaları |
| Python sunucular | `/root/lab/host/` | `ftp_server.py`, `mail_server.py` |
| Sızdırma/mail kutuları | `/root/lab/host/EXFIL_DROP`, `.../MAIL_DROP` | Saldırı çıktıları buraya düşer |
| Çıktı transkriptleri | `/root/lab/out/` | Çalıştırılan adımların kaydı |

Windows'tan bu klasörlere dosya gezgini ile de ulaşabilirsin:
`\\wsl$\Ubuntu-22.04\root\lab`

---

## 2. SQL Server'ı Yönetme

**Başlat:**
```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "systemctl start mssql-server"
```

**Durum:**
```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "systemctl status mssql-server --no-pager | head -3"
```

**Durdur:**
```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "systemctl stop mssql-server"
```

**Tüm WSL dağıtımını kapat (işin bitince, RAM'i boşaltır):**
```powershell
wsl --shutdown
```

---

## 3. Bağlanma (3 yol)

**a) Windows'tan tek satır sorgu** — en pratik:
```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "q -Q 'SELECT @@VERSION'"
```

**b) WSL kabuğuna girip interaktif** — çok sorgu çalıştıracaksan:
```powershell
wsl -d Ubuntu-22.04 -u root
```
Sonra WSL içinde:
```bash
q                      # interaktif sqlcmd açar (çıkmak için :quit ya da Ctrl+C)
q -Q "SELECT name FROM sys.databases"
q -d HR -Q "SELECT TOP 5 * FROM dbo.MUSTERI"
```

**c) Windows'taki SSMS / Azure Data Studio ile:**
- Sunucu: `localhost,1433` &nbsp;·&nbsp; Kimlik: **SQL Login**
- Kullanıcı: `sa` &nbsp;·&nbsp; Parola: `Sa!CokGuclu#Parola2026`
- "Trust server certificate" / sertifikaya güven seçeneğini işaretle.

---

## 4. Bir SQL Scriptini Çalıştırma

Her script kendi veritabanı bağlamını (`USE ...`) içinde ayarlar, bu yüzden sadece dosyayı vermen yeter:

```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "q -i /root/lab/0_AUDIT_db_olustur.sql"
```

Başka bir script için dosya adını değiştir (`/root/lab/` içindekiler):

| Dosya | Ne yapar |
|---|---|
| `0_AUDIT_db_olustur.sql` | AUDIT veritabanı + brute-force tablosu |
| `B3_detection_proc.sql` | Brute-force tespit yordamını oluşturur |
| `3_Teshis.sql` | Son 2 dk hatalı giriş sayısını gösterir |
| `4_SQLi_HR_kurulum.sql` | HR veritabanı + zafiyetli SUGGESTION tablosu |
| `5_xpcmdshell_linux.sql` | xp_cmdshell'in Linux'ta reddini gösterir |
| `6_ftp_sizdirma.sql` | HR veritabanının yedeğini alır (HR.bak) |
| `7_zararli_yukle.sql` | Zararsız payload'ı DB'ye gömüp geri çözer |
| `8_hesap_guvenligi.sql` | Backdoor tespiti + temizlik (sertleştirme) |
| `9_denetim_trigger.sql` | Audit trigger + UPDATE/DELETE simülasyonu |
| `10_database_mail_linux.sql` | Database Mail ile saldırı uyarısı |
| `11_hesap_yonetimi_linux.sql` | En az yetki: app_user, devre dışı hesap, sa parola |

> `_linux` ekli dosyalar, Linux SQL Server için uyarlanmış sürümlerdir; Windows'ta `_linux`'suz orijinalleri kullanılır.

---

## 5. Labı Baştan Sona Tekrar Oynatma

Saldırı → savunma zincirini sırayla çalıştırmak için:

```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "
set -e
q -i /root/lab/0_AUDIT_db_olustur.sql
q -i /root/lab/B3_detection_proc.sql
q -i /root/lab/4_SQLi_HR_kurulum.sql
q -i /root/lab/5_xpcmdshell_linux.sql
q -i /root/lab/6_ftp_sizdirma.sql
q -i /root/lab/7_zararli_yukle.sql
q -i /root/lab/8_hesap_guvenligi.sql
q -i /root/lab/9_denetim_trigger.sql
q -i /root/lab/11_hesap_yonetimi_linux.sql
echo 'Zincir bitti.'
"
```

**Brute-force saldırısını (B3) yeniden üretmek** — sa'ya 250 hatalı giriş:
```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "for i in \$(seq 1 250); do /opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'YANLIS_SIFRE' -C -l 1 -Q 'SELECT 1' >/dev/null 2>&1; done; echo '250 hatali giris gonderildi'"
```

Sonra tespiti gör (yordam `master` içindedir):
```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "q -Q 'EXEC dbo.BRUTE_FORCE_DETECTION'"
```
Saldırı varsa `Your system is under attack! ... 250 wrong passwords ...`, yoksa `Saldiri yok` döner. Sayısal dökümü için: `q -i /root/lab/3_Teshis.sql`.

---

## 6. Python Sunucularını Çalıştırma (FTP sızdırma + mail yakalama)

Bu sunucular uzun süre açık kalır, bu yüzden **ayrı bir WSL penceresinde** çalıştırmak en temizi.

**FTP sunucusu** (sızdırılan yedeği yakalar):
```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "cd /root/lab/host && python3 ftp_server.py"
```
- Kullanıcı: `hacker` · Parola: `Parola123!` · Gelen dosyalar → `EXFIL_DROP/`
- Durdurmak için pencerede **Ctrl+C**.

**SMTP (mail) sunucusu** (Database Mail uyarısını yakalar):
```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "cd /root/lab/host && python3 mail_server.py"
```
- Yakalanan mailler → `MAIL_DROP/` · Durdurmak için **Ctrl+C**.

Yakalananları görmek:
```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "ls -la /root/lab/host/EXFIL_DROP /root/lab/host/MAIL_DROP"
```

---

## 7. Veritabanları ve Hesaplar

| Veritabanı | İçerik |
|---|---|
| `AUDIT` | Brute-force tablosu + tespit yordamı |
| `HR` | Zafiyetli `SUGGESTION`, `MUSTERI`/`MUSTERI_AUDIT`, `FILES` |
| `master` | Database Mail yapılandırması |

| Login | Parola | Yetki |
|---|---|---|
| `sa` | `Sa!CokGuclu#Parola2026` | sysadmin (güçlendirildi) |
| `app_user` | (8_/11_ scriptinde) | Sadece okuma/yazma — **sysadmin değil** |
| `ayrilan_personel` | — | **Devre dışı** (is_disabled=1) |

> sa parolasını demo için eski haline almak istersen:
> ```powershell
> wsl -d Ubuntu-22.04 -u root bash -lc "q -Q \"ALTER LOGIN sa WITH PASSWORD='Password1'\""
> ```
> (Bunu yaparsan `q` kısayolu çalışmaz; `q` içindeki parolayı da güncellemen gerekir: `/usr/local/bin/q`.)

---

## 8. Temizlik / Sıfırlama

**Sadece lab veritabanlarını sil** (baştan kurmak için):
```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "q -Q 'DROP DATABASE IF EXISTS HR; DROP DATABASE IF EXISTS AUDIT'"
```
Ardından Bölüm 5'teki zinciri yeniden çalıştırabilirsin.

**Sızdırma/mail kutularını boşalt:**
```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "rm -f /root/lab/host/EXFIL_DROP/* /root/lab/host/MAIL_DROP/*"
```

---

## 9. Sorun Giderme

| Belirti | Çözüm |
|---|---|
| `Login failed for user 'sa'` | Parolayı kontrol et: `Sa!CokGuclu#Parola2026`. B5'i çalıştırdıysan parola değişmiştir. |
| `q: command not found` | Önce WSL kabuğuna gir (`wsl -d Ubuntu-22.04 -u root`); `q` sadece WSL içinde vardır. |
| Bağlanamıyor / `TCP Provider` hatası | Servis durmuş olabilir: Bölüm 2'deki **Başlat** komutunu çalıştır. |
| Sertifika hatası | Komutta `-C` bayrağının olduğundan emin ol (`q` zaten içeriyor). |
| `xp_cmdshell ... not supported by this edition` | **Hata değil** — Linux SQL Server bunu desteklemez; lab bunu bilerek gösteriyor. |
| `Database N cannot be autostarted...` / `cannot open database` | Servis yeni başladı, DB'ler ısınıyor. ~10 sn bekleyip komutu tekrar çalıştır. |
| WSL yavaş/takılı | `wsl --shutdown` ile kapat, komutu tekrar çalıştır (otomatik açılır). |

---

## 10. (İleri) Başka Makinede Sıfırdan Kurulum

Bu ortamı hiç yoktan kurman gerekirse:

```powershell
wsl --install -d Ubuntu-22.04 --no-launch
```
Sonra WSL içinde (root):
1. `/etc/wsl.conf` dosyasına systemd'yi ekle:
   ```
   [boot]
   systemd=true
   ```
   ve `wsl --shutdown` ile yeniden başlat.
2. Microsoft deposunu ekleyip kur:
   ```bash
   apt-get update && apt-get install -y mssql-server mssql-tools18
   ```
3. Kurulumu yapılandır:
   ```bash
   ACCEPT_EULA=Y MSSQL_PID=Developer MSSQL_SA_PASSWORD='Password1' /opt/mssql/bin/mssql-conf setup
   systemctl start mssql-server
   ```
4. `scriptler/` içindeki `.sql` ve `.py` dosyalarını `/root/lab/`'a kopyala ve Bölüm 5'i çalıştır.

---

*Tüm adımlar izole lab ortamında, eğitim amaçlıdır. Saldırı teknikleri yalnızca savunmayı öğrenmek içindir; yetkisiz sistemlerde kullanımı suçtur.*
