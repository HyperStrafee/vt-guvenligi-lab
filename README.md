# Veritabanı Güvenliği Labı

BTK Akademi **"VT Güvenliği Tam Yapma Kılavuzu"** uygulamalı labının, **izole bir WSL2 + SQL Server 2022 (Linux)** ortamında uçtan uca uygulanması. Bir SQL Server, **önce saldırgan sonra savunmacı** gözünden işlenir; her adım gerçek bir motora karşı **gerçekten çalıştırılmış** ve çıktıları kanıt olarak saklanmıştır.

> Tüm adımlar izole bir lab ortamında, **eğitim amacıyla** yapılmıştır. Saldırı teknikleri yalnızca savunmayı öğrenmek içindir; yetkisiz sistemlerde kullanımı suçtur.

## Ortam

| Katman | Değer |
|---|---|
| İzolasyon | WSL2 — izole `Ubuntu-22.04` dağıtımı (VMware yok) |
| İşletim sistemi | Ubuntu 22.04.5 LTS |
| Veritabanı | SQL Server 2022 (16.0.4335.5) Developer Edition, `sqlcmd` |

Kılavuz VMware + Windows Server + SQL Server 2017 bekliyordu; ortam, mevcut sistemlere dokunmadan WSL'ye taşındı. DBMS seviyesindeki tüm kavramlar birebir çalıştırıldı; yalnızca işletim sistemiyle etkileşen birkaç adım, Linux sürümü SQL Server'ın `xp_cmdshell`/OLE Automation'ı **desteklememesi** nedeniyle kabuk eşdeğeriyle gösterildi.

## Lab Zinciri

**Saldırı:** Brute force → SQL Injection → sysadmin backdoor → OS'e geçiş denemesi → veri sızdırma → zararlı dosya
**Savunma:** Tespit → sertleştirme → en az yetki → Database Mail uyarısı → denetim (audit) trigger

| Bölüm | Konu | Sonuç |
|---|---|---|
| B3 | Brute force tespiti | 250 hatalı giriş yakalandı |
| B4 | SQL Injection (31337 / tablo silme / backdoor) | Keyfi komut çalıştı, sysadmin backdoor açıldı |
| B4 | xp_cmdshell / OLE | Linux'ta **yapısal olarak yok** ("not supported") |
| B4 | FTP ile veri sızdırma | HR.bak gerçekten sızdırıldı |
| B5 | Backdoor temizliği + sertleştirme | Backdoor silindi (doğrulandı) |
| B5 | Hesap yönetimi (en az yetki) | app_user, devre dışı hesap, sa güçlendirme |
| B5 | Database Mail uyarısı | Uyarı maili gönderildi ve yakalandı |
| B6 | Denetim (audit) trigger | UPDATE/DELETE kim/ne zaman loglandı |

## Hızlı Başlangıç

Her senaryo tek tıkla çalışır (Windows PowerShell, `calistir/` klasöründe):

```powershell
powershell -ExecutionPolicy Bypass -File .\01_baslat.ps1        # SQL Server'i baslat
powershell -ExecutionPolicy Bypass -File .\02_brute_force.ps1   # saldiri + tespit
powershell -ExecutionPolicy Bypass -File .\05_savunma.ps1       # savunma
powershell -ExecutionPolicy Bypass -File .\11_temizle.ps1       # sifirla
```

Tüm zinciri bir arada çalıştırmak için: `10_tum_lab.ps1`. Ayrıntılı kullanım: **[KULLANIM.md](KULLANIM.md)**.

## Klasör Yapısı

```
.
├── README.md                 ← bu dosya
├── RAPOR.md                  ← tam uygulama raporu (Windows↔Linux fark haritası dahil)
├── KULLANIM.md               ← sistemi açma/kullanma kılavuzu (runbook)
├── calistir/                 ← tek tıkla PowerShell başlatıcılar + Linux .sql + yardımcı .sh
├── VT_Guvenligi_Sunum.pptx   ← 19 slaytlık sunum (konuşma notlarıyla)
├── VT_Guvenligi_Sunum.pdf    ← sunumun PDF'i
├── gorseller/                ← gerçek çıktılardan üretilen terminal ekran görüntüleri
├── transkriptler/            ← her adımın gerçek komut çıktıları
├── kanitlar/                 ← sızdırılan yedek, yakalanan mail, sunucu logları
└── scriptler/                ← orijinal + Linux'a uyarlanmış .sql ve .py sunucular
```

## Savunma Dersleri

1. **Güçlü parola + tespit** — brute force'u hem zorlaştır hem yakala
2. **Parametreli sorgu** — SQL Injection'ın tek gerçek çözümü
3. **Gereksiz özellikleri kapat** — xp_cmdshell, OLE kapalı kalsın
4. **En az yetki** — hiçbir hesap gereğinden fazla yetki almasın
5. **Denetim + uyarı** — önleyemediğini kaydet ve haber al
6. **Yedek + izolasyon** — veri sızsa/silinse bile zararı sınırla

---
*Dosyalardaki tüm parolalar izole eğitim ortamına ait tek kullanımlık lab parolalarıdır.*
