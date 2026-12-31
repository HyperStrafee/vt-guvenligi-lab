# Sunum Demo Komutları (sırayla)

Veritabanı Güvenliği Labı — hocaya canlı gösterim için adım adım komutlar.
Her komutun altında **ne yaptığı**, **ekranda neyi göstereceğin** ve **ne diyeceğin** var.
Hepsi izole WSL içindeki gerçek SQL Server'a gider; gerçek bilgisayara dokunmaz.

---

## 0) Hazırlık (bir kez)

PowerShell'i bu klasörde aç ve script engelini bu oturum için kaldır:

```powershell
cd "$HOME\Documents\bilisim-kulubu\vt-guvenligi-odev\calistir"
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass -Force
```

> Takılırsan her komutu şu uzun biçimde de çalıştırabilirsin:
> `powershell -ExecutionPolicy Bypass -File .\01_baslat.ps1`
> (Yeni bir PowerShell penceresi açarsan yukarıdaki `Set-ExecutionPolicy` satırını tekrar çalıştır.)

---

## 1) Ortamı başlat

```powershell
.\01_baslat.ps1
```

- **Ne yapar:** İzole WSL'deki SQL Server 2022'yi başlatır, sürümü ve veritabanlarını listeler.
- **Göster:** `durum: active` ve `... Developer Edition on Linux (Ubuntu 22.04.5 LTS)`.
- **De ki:** "Ortamı VMware yerine izole bir WSL dağıtımında kurdum; içeride gerçek bir SQL Server çalışıyor ve gerçek makineme hiç dokunulmuyor."

---

## 2) Brute Force saldırısı + tespiti  (B3 — Savunma)

```powershell
.\02_brute_force.ps1
```

- **Ne yapar:** `sa` hesabına 250 hatalı giriş yapar (saldırı), sonra kurulu tespit yordamını çalıştırır.
- **Göster:** `Your system is under attack! ... tried 250 wrong passwords` ve `Son2DkHataliGiris = 250`.
- **De ki:** "sa'ya 250 kez yanlış şifre denedim; tespit sistemi bunu anında yakalayıp alarm üretti."

---

## 3) SQL Injection + backdoor  (B4 — Saldırı)

```powershell
.\03_sqli.ps1
```

- **Ne yapar:** Parametresiz (zafiyetli) sorguya komut enjekte eder; ardından gizli sysadmin hesabı açar.
- **Göster:** Ekrana dönen **`31337`** (enjekte edilen komut çalıştı) ve `hacker ... sysadmin_mi 1`.
- **De ki:** "Uygulama girdiyi doğrudan SQL'e yapıştırdığı için yazdığım komut çalıştı; hatta kendime kalıcı tam yetkili bir hesap açtım. Tek çözüm parametreli sorgu."

---

## 4) xp_cmdshell denemesi  (B4 — Yapısal güvenlik)

```powershell
.\04_xpcmdshell.ps1
```

- **Ne yapar:** SQL'den işletim sistemi komutu çalıştırmayı (xp_cmdshell / OLE) açmayı dener.
- **Göster:** `The specified option 'xp_cmdshell' is not supported by this edition`.
- **De ki:** "Windows'ta en tehlikeli sayılan 'SQL'den işletim sistemine geçiş' Linux SQL Server'da yapısal olarak yok — bu saldırı yüzeyi baştan kapalı."

---

## 5) Veri sızdırma (FTP)  (B4 — Saldırı)

```powershell
.\09_exfil_ftp.ps1
```

- **Ne yapar:** HR veritabanının yedeğini alır, saldırganın FTP sunucusuna sızdırır.
- **Göster:** `>>> yuklendi` ve `EXFIL_DROP` içinde **`HR.bak`** dosyası.
- **De ki:** "Tek bir yedek dosyası bile dışarı sızarsa aslında tüm veri gitmiş demektir."

---

## 6) Savunma: backdoor temizliği  (B5 — Savunma)

```powershell
.\05_savunma.ps1
```

- **Ne yapar:** Saldırganın açtığı `hacker` hesabını bulur, sysadmin yetkisini alıp siler, doğrular.
- **Göster:** `>>> Backdoor login (hacker) SILINDI.` ve doğrulamada `(0 rows affected)`.
- **De ki:** "Saldırganın bıraktığı kalıcı arka kapıyı bulup kapattım; artık o hesap yok."

---

## 7) En az yetki: hesap yönetimi  (B5 — Savunma)

```powershell
.\06_hesap_yonetimi.ps1
```

- **Ne yapar:** `app_user` (sadece okuma/yazma), ayrılan personel hesabını devre dışı, sa parolasını güçlendirir.
- **Göster:** `app_user ... sysadmin_mi 0` ve `ayrilan_personel ... is_disabled 1`.
- **De ki:** "Hiçbir hesap gereğinden fazla yetki almasın; uygulama sysadmin ile bağlanırsa tek açık tüm sunucuyu götürür."

---

## 8) Database Mail uyarısı  (B5 — Savunma)

```powershell
.\08_database_mail.ps1
```

- **Ne yapar:** Saldırı uyarı mailini gönderir, yerel SMTP sunucusu maili yakalar.
- **Göster:** `sent_status = sent` ve yakalanan mailin `Subject: SALDIRI UYARISI - Brute Force Tespit Edildi` satırı.
- **De ki:** "Saldırı gece olsa bile otomatik uyarı maili geliyor."

---

## 9) Denetim (audit) trigger  (B6 — Savunma)

```powershell
.\07_audit.ps1
```

- **Ne yapar:** MÜŞTERİ tablosuna trigger kurar; bir UPDATE + bir DELETE yapıp loglar.
- **Göster:** Denetim logunda `UPDATE 1 Ali 1000 -> 999999 sa` ve `DELETE 3 Mehmet ... sa`.
- **De ki:** "Önleyemediğini en azından kaydet: kim, ne zaman, neyi değiştirdi hepsi iz bırakıyor."

---

## 10) Bitiş / sıfırlama

Tekrar göstermek istersen her şeyi sıfırla:

```powershell
.\11_temizle.ps1
```

İşin bitince SQL Server'ı durdur (isteğe bağlı):

```powershell
.\00_durdur.ps1
```

---

## Kısa yol (tek seferde hepsi)

Zincirin tamamını otomatik, sırayla çalıştırmak için:

```powershell
.\10_tum_lab.ps1
```

---

### Özet akış (ezber için)
`01 başlat` → `02 brute force` → `03 sqli` → `04 xpcmdshell` → `09 exfil` → `05 savunma` → `06 hesap` → `08 mail` → `07 audit` → (`11 temizle`)

**Ana mesaj:** Her saldırı adımının karşısında bir savunma katmanı var; güç tek bir önlemde değil, katmanların üst üste gelmesinde (derinlemesine savunma).

---
*İzole lab ortamı, eğitim amaçlıdır. Tüm parolalar tek kullanımlık lab parolalarıdır.*
