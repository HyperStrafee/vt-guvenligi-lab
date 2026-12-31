# Veritabanı Güvenliği Labı — Uygulama Raporu

**Ödev:** BTK Akademi "VT Güvenliği Tam Yapma Kılavuzu" uygulamalı labı
**Tarih:** 2026-12-31
**Ortam:** Windows 11 host → WSL2 (Ubuntu 22.04) → **SQL Server 2022 Developer Edition (Linux)** — izole, VMware'siz

---

## 1. Özet

Kılavuzdaki lab, bir SQL Server'ı **önce saldırgan, sonra savunmacı** gözünden işleyen 6 bölümlük bir senaryodur. Tüm adımlar **izole bir WSL dağıtımı** içinde, gerçek bir SQL Server motoruna karşı **gerçekten çalıştırıldı**; ekran görüntüleri yerine her adımın **gerçek komut çıktıları** (`transkriptler/` klasöründe) kanıt olarak tutuldu.

Kılavuz VMware + Windows Server 2016 + SQL Server 2017 bekliyordu. Senin tercihinle ortam **WSL**'ye taşındı: mevcut dağıtımlara dokunmadan izole bir **Ubuntu-22.04** WSL dağıtımı kuruldu ve üzerine SQL Server 2022 yerleştirildi. Bu, labın DBMS seviyesindeki tüm güvenlik kavramlarını birebir çalıştırmayı sağladı; sadece **işletim sistemiyle etkileşen** birkaç adım, Linux sürümü SQL Server'ın `xp_cmdshell`/OLE Automation'ı desteklememesi nedeniyle kabuk seviyesinde eşdeğeriyle gösterildi (aşağıda açıkça işaretli).

**Sonuç: Lab tamamlandı.** Saldırı zincirinin her halkası ve her savunma katmanı çalıştırılıp kanıtlandı.

---

## 2. Ortam Kurulumu

| Katman | Kılavuzdaki (Windows) | Bu uygulamada (WSL) |
|---|---|---|
| Hypervisor/izolasyon | VMware Workstation Player 17 | WSL2 (izole Ubuntu-22.04 dağıtımı) |
| İşletim sistemi | Windows Server 2016 | Ubuntu 22.04.5 LTS |
| Veritabanı | SQL Server 2017 + SSMS | SQL Server 2022 (16.0.4335.5) Developer, `sqlcmd` |
| sa parolası (başlangıç) | `Password1` | `Password1` (demo ile hizalı) |
| Host servisler | `ftp_server.py`, `mail_server.py` (host 192.168.143.1) | aynı scriptler, WSL içinde 127.0.0.1 |

**Neden bu yaklaşım güvenli?** Tüm saldırı adımları (backdoor, veri sızdırma, "zararlı" dosya) gerçek makineye değil, yalnızca izole WSL dağıtımının içine etki eder. Kılavuzun "asla gerçek makinede yapma" uyarısına bu sayede uyulur.

**Kurulum adımları (özet):**
1. `wsl --install -d Ubuntu-22.04 --no-launch` (izole dağıtım, mevcutlara dokunulmadı)
2. `/etc/wsl.conf`'a `systemd=true`
3. Microsoft deposu + `apt install mssql-server mssql-tools18`
4. `ACCEPT_EULA=Y MSSQL_PID=Developer MSSQL_SA_PASSWORD=Password1 mssql-conf setup`
5. `systemctl start mssql-server`

Doğrulama: `Microsoft SQL Server 2022 (RTM-CU28-GDR) ... Developer Edition (64-bit) on Linux (Ubuntu 22.04.5 LTS)`

---

## 3. Windows ↔ Linux Fark Haritası

| Adım | Durum | Açıklama |
|---|---|---|
| B3 Brute force tespiti | ✅ Birebir | `xp_readerrorlog` Linux'ta çalışır |
| B4 SQLi (31337, tablo silme, backdoor) | ✅ Birebir | Zafiyetli uygulama sorgusu birebir kurulup payload'lar enjekte edildi |
| B4 `xp_cmdshell` OS komutu | ⚠️ Yapısal olarak yok | **Linux SQL Server `xp_cmdshell`'i desteklemez** → bu saldırı yüzeyi baştan yok |
| B4 FTP ile sızdırma | 🔁 Kabuk analoğu | SQL ile `BACKUP` (gerçek) + FTP yükleme kabuktan; Windows'ta `xp_cmdshell`+`ftp.exe` yapardı |
| B4 Zararlı dosya (OLE) | 🔁 Kabuk analoğu | **OLE Automation (ADODB.Stream) Linux'ta yok**; payload gömme (VARBINARY) gösterildi, disk→çalıştır kabuktan |
| B5 Backdoor temizliği + sertleştirme | ✅ Birebir | `DROP LOGIN` çalışır; `xp_cmdshell`/OLE kapatma = Linux'ta zaten yok |
| B5 Hesap yönetimi | ✅ (küçük uyarlama) | `CHECK_EXPIRATION` Linux'ta desteklenmiyor → çıkarıldı, `CHECK_POLICY` korundu |
| B5 Database Mail uyarısı | ✅ Birebir | Linux'ta `sp_send_dbmail` çalışır; yerel SMTP'ye gönderildi |
| B6 Denetim trigger | ✅ Birebir | Saf T-SQL |

> **Önemli güvenlik dersi:** Linux sürümü SQL Server, `xp_cmdshell` ve OLE Automation'ı **hiç içermez**. Yani Windows'ta en tehlikeli sayılan "SQL'den işletim sistemine geçiş" sınıfı, Linux'ta yapısal olarak bulunmaz — Windows'ta ise bunları açıkça kapalı tutmak (sertleştirme) şarttır.

---

## 4. Bölüm Bölüm Uygulama

### B3 — Brute Force Tespiti (SAVUNMA)
**Amaç:** `sa` hesabına art arda yanlış şifre denemelerini yakalamak.

- `0_AUDIT_db_olustur.sql` ile AUDIT veritabanı + `BRUTE_FORCE_ATTACK` tablosu oluşturuldu.
- Kılavuzda adı geçen ama diskte olmayan `BRUTE_FORCE_DETECTION` yordamı, kılavuzun tarifine göre (`xp_readerrorlog` okuyup son 1 dk'da 100'den fazla "login failed" varsa alarm) yazıldı.
- **Saldırı:** `sa`'ya **250 hatalı giriş** (paralel) yapıldı.
- **Tespit sonucu:**
  ```
  Your system is under attack! A machine (local/remote) tried 250 wrong passwords between 2026-12-31 02:07:42 and 02:07:50.
  Son2DkHataliGiris = 250
  ```

**Kılavuzdaki `.NET Pooling` dersi:** Windows'ta `.NET` bağlantı havuzu (connection pooling) aynı yanlış kimlikli denemeleri önbellekten döndürüp sunucuya hiç göndermediği için 250 denemenin yalnızca 2'si loglanıyor ve tespit NULL kalıyordu; çözüm bağlantı dizesine `Pooling=false` eklemek. Bu uygulamada saldırı `sqlcmd` ile yapıldığından **her deneme ayrı bir süreç = ayrı gerçek bağlantı** oldu; dolayısıyla havuz sorunu hiç yaşanmadan 250'si de loglandı. (Kavram raporda açıklandı.)

### B4 — SQL Injection Zinciri (SALDIRI)
**Amaç:** Parametresiz sorgunun nasıl keyfi komut çalıştırdığını göstermek. Demo uygulaması (`DBSecurity.exe`) Windows .NET olduğu için, uygulamanın kurduğu zafiyetli sorgu birebir yeniden kuruldu:
```
INSERT INTO SUGGESTION (NAMESURNAME,DATE_,SUGGESTIONTEXT) VALUES ('<Ad>',GETDATE(),'<Oneri>');SELECT @@IDENTITY;
```
- **İlk injection** (`test') SELECT 31337; --`) → ekrana `31337` döndü = keyfi SQL çalıştı.
- **P1 — Tablo silme:** `SUGGESTION` tablosu injection ile silindi (doğrulandı: `TABLO SILINDI`).
- **P2 — Backdoor:** `hacker` adlı **sysadmin** yetkili login açıldı (doğrulandı: `sysadmin_mi = 1`).
- **P3/P4 — xp_cmdshell:** Injection `xp_cmdshell`'i açmaya çalıştı; Linux SQL Server **"not supported by this edition"** döndürdü → OS-komutu saldırı yüzeyi Linux'ta yok.

### B4 — Veri Sızdırma (FTP)
- SQL ile `BACKUP DATABASE HR` → `HR.bak` (3.2 MB) üretildi.
- Yeniden yazılan `ftp_server.py` (kullanıcı `hacker`/`Parola123!`) başlatıldı; yedek FTP ile **`EXFIL_DROP` klasörüne sızdırıldı** (FTP logu: `STOR ... HR.bak completed=1 bytes=3234304`). Kanıt: `kanitlar/EXFIL_DROP/HR.bak`.
- Windows'ta bu adım `xp_cmdshell`+`ftp.exe` ile tetiklenir; Linux'ta OS-komutu kısmı kabuktan yapıldı (fark işaretlendi).

### B4 — Sunucuya "Zararlı Yazılım" Atma
- Zararsız payload'ın baytları **VARBINARY** olarak DB'ye gömüldü (gömme ispatlandı).
- Gömülü hex çözülerek içeriğinin **zararsız bir .bat** (yalnızca `VIRUS_KANITI.txt` üreten) olduğu gösterildi.
- "DB → disk → çalıştır" mantığı kabuk analoğuyla gösterildi (`VIRUS_KANITI.txt` üretildi). Not: Orijinal teknik OLE Automation kullanır; **Linux SQL Server'da OLE yoktur**.

### B5 — Hesap Güvenliği ve Sertleştirme (SAVUNMA)
- **Tespit:** Login listesinde `hacker` sysadmin olarak görüldü.
- **Temizlik:** `ALTER SERVER ROLE sysadmin DROP MEMBER hacker; DROP LOGIN hacker;` → doğrulama: hacker artık yok (0 satır).
- **Sertleştirme:** `xp_cmdshell`/OLE kapatma → Linux'ta bu özellikler zaten desteklenmiyor (yapısal sertlik).
- Artık dosyalar (`HR.bak`, kanıt dosyaları) temizlendi.

### B5 — Hesap Yönetimi
- `app_user`: en az yetki (sadece `db_datareader`+`db_datawriter`, **sysadmin değil** → doğrulama `sysadmin_mi=0`).
- `ayrilan_personel`: silinmeden **devre dışı** (`is_disabled=1`).
- `sa`: güçlü parolayla değiştirildi (`Sa!CokGuclu#Parola2026`, `CHECK_POLICY=ON`).

### B5 — Database Mail ile Saldırı Uyarısı
- `Database Mail XPs` açıldı, `LabHesap`/`LabProfil` kuruldu, uyarı maili gönderildi.
- `sent_status = sent`. Yerel SMTP sunucusu (`mail_server.py`) maili yakaladı:
  ```
  Subject: SALDIRI UYARISI - Brute Force Tespit Edildi
  Body: Your system is under attack! sa hesabina cok sayida hatali giris (brute force) denendi.
  ```
  Kanıt: `kanitlar/B5_5_captured_mail.eml`. (Not: Gerçek Gmail'e iletim bilinçli olarak **kapalı** bırakıldı — dışarıya mail göndermek için kişisel uygulama şifresi gerekir; lab amacı yerel yakalamayla karşılanır.)

### B6 — Denetim (Audit) Trigger (SAVUNMA)
- `MUSTERI` + `MUSTERI_AUDIT` tabloları ve `AFTER UPDATE, DELETE` trigger'ı kuruldu.
- Simülasyon (bir UPDATE + bir DELETE) sonrası denetim logu:
  ```
  AuditID Islem  Kayit_ID Eski_AD Eski_BAKIYE Yeni_BAKIYE Yapan Zaman
  1       UPDATE 1        Ali     1000        999999      sa    ...
  2       DELETE 3        Mehmet  500         NULL        sa    ...
  ```
  "Kim, ne zaman, neyi" sorusuna cevap veren iz başarıyla tutuldu.

---

## 5. Savunma Özeti — Alınacak Dersler
1. **Güçlü parola + tespit:** brute force'u hem zorlaştır hem yakala (B3 + Database Mail uyarısı).
2. **Parametreli sorgu:** SQL Injection'ın tek gerçek çözümü — girdiyi asla cümleye yapıştırma (B4).
3. **Gereksiz özellikleri kapat:** `xp_cmdshell`, OLE Automation kapalı kalsın (Linux'ta zaten yok — bu da bir güvenlik avantajı).
4. **En az yetki:** hiçbir uygulama/hesap sysadmin almasın (`app_user` örneği).
5. **Denetim + uyarı:** önleyemediğini en azından kaydet ve haber al (trigger + Database Mail).
6. **Yedek ve izolasyon:** veri sızsa/silinse bile yedek ve ayrı ortam zararı sınırlar.

---

## 6. Ortamı Tekrar Kullanma

SQL Server WSL'de kurulu ve çalışır durumda kaldı.

```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "systemctl status mssql-server --no-pager | head -3"
```

Bağlanmak için (WSL içinde):
```powershell
wsl -d Ubuntu-22.04 -u root bash -lc "/opt/mssql-tools18/bin/sqlcmd -S localhost -U sa -P 'Sa!CokGuclu#Parola2026' -C -Q 'SELECT name FROM sys.databases'"
```

- **sa parolası:** `Sa!CokGuclu#Parola2026` (B5'te güçlendirildi). Demo için geri almak istersen: `ALTER LOGIN sa WITH PASSWORD='Password1';`
- Kısayol: WSL içinde `q "...sorgu..."` (sa ile bağlanan yardımcı).

---

## 7. Teslim Dosyaları

```
vt-guvenligi-odev/
├── RAPOR.md                  ← bu rapor
├── KULLANIM.md               ← sistemi açma/kullanma kılavuzu (runbook)
├── calistir/                 ← tek tıkla çalışan hazır scriptler (.ps1) + Linux .sql'ler (bkz. calistir/README.md)
├── VT_Guvenligi_Sunum.pptx   ← sunum (konuşma notlarıyla, 19 slayt)
├── VT_Guvenligi_Sunum.pdf    ← sunumun PDF'i
├── gorseller/                ← gerçek çıktılardan üretilen terminal ekran görüntüleri (6 png)
├── transkriptler/            ← her adımın gerçek komut çıktıları (21 dosya, ekran görüntüsü yerine)
├── kanitlar/
│   ├── EXFIL_DROP/HR.bak     ← FTP ile sızdırılan gerçek yedek
│   ├── B5_5_captured_mail.eml← yakalanan saldırı uyarı maili
│   ├── ftp.log, mail.log     ← sunucu logları
├── scriptler/                ← orijinal + Linux'a uyarlanmış .sql'ler ve .py sunucular
```

---
*Tüm adımlar izole lab ortamında, eğitim amacıyla yapılmıştır. Saldırı teknikleri yalnızca savunmayı öğrenmek içindir; yetkisiz sistemlerde kullanımı suçtur.*
