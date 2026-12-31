/* ============================================================
   B5  HESAP YONETIMI (5.1 + 5.3 + 5.4)  — SAVUNMA
   5.1 Yeni Kullanici Ekleme (en az yetki)
   5.3 Yeni Kullanici Engelleme (login devre disi)
   5.4 SA Sifresinin Ele Gecirilmesinden Suphelenme + koruma
   SSMS'te Windows Authentication ile ac, tumunu sec, F5.
   ============================================================ */
USE master;
GO

/* ====================================================================
   5.1 — YENI KULLANICI EKLEME (EN AZ YETKI ILKESI)
   Uygulamalar 'sa' (sysadmin) ile DEGIL, sadece gerekli yetkisi olan
   bir hesapla baglanmali. Guclu parola politikasi zorunlu tutulur.
   ==================================================================== */
IF SUSER_ID('app_user') IS NOT NULL DROP LOGIN app_user;
GO
CREATE LOGIN app_user
   WITH PASSWORD = 'App!Secure#2026',
        CHECK_POLICY = ON,          -- Windows parola politikasina uy (guclu sifre)
        CHECK_EXPIRATION = ON;      -- parola suresi dolabilir
GO
USE HR;
GO
IF USER_ID('app_user') IS NOT NULL DROP USER app_user;
GO
CREATE USER app_user FOR LOGIN app_user;
-- SADECE okuma/yazma yetkisi ver (sysadmin DEGIL, DDL/komut yetkisi YOK)
ALTER ROLE db_datareader ADD MEMBER app_user;
ALTER ROLE db_datawriter ADD MEMBER app_user;
GO
PRINT '5.1 OK: app_user olusturuldu (en az yetki, guclu parola).';
GO
-- Dogrulama: app_user sysadmin DEGIL
USE master;
SELECT 'app_user' AS login_adi,
       IS_SRVROLEMEMBER('sysadmin','app_user') AS sysadmin_mi,  -- 0 olmali
       (SELECT is_policy_checked FROM sys.sql_logins WHERE name='app_user') AS parola_politikasi;
GO

/* ====================================================================
   5.3 — YENI KULLANICI ENGELLEME (LOGIN DEVRE DISI BIRAKMA)
   Ornek: isten ayrilan bir personelin hesabini silmeden ENGELLE.
   ==================================================================== */
IF SUSER_ID('ayrilan_personel') IS NOT NULL DROP LOGIN ayrilan_personel;
GO
CREATE LOGIN ayrilan_personel WITH PASSWORD = 'Gecici#2026', CHECK_POLICY = ON;
GO
-- ENGELLE: artik bu hesapla giris yapilamaz (hesap durur ama silinmez)
ALTER LOGIN ayrilan_personel DISABLE;
GO
PRINT '5.3 OK: ayrilan_personel ENGELLENDI (devre disi).';
-- Dogrulama: is_disabled = 1
SELECT name, is_disabled FROM sys.server_principals WHERE name IN ('app_user','ayrilan_personel');
GO
-- (Geri acmak gerekirse:  ALTER LOGIN ayrilan_personel ENABLE; )

/* ====================================================================
   5.4 — SA SIFRESININ ELE GECIRILMESINDEN SUPHELENME + KORUMA
   Once supheli belirtileri incele, sonra sa'yi sertlestir.
   ==================================================================== */
-- (a) SUPHE: sa durumu, hatali giris sayisi, parola en son ne zaman degisti?
SELECT name,
       is_disabled,
       is_policy_checked                                   AS parola_politikasi,
       LOGINPROPERTY(name,'BadPasswordCount')              AS hatali_giris_sayisi,
       LOGINPROPERTY(name,'BadPasswordTime')               AS son_hatali_giris,
       LOGINPROPERTY(name,'PasswordLastSetTime')           AS parola_son_degisim,
       modify_date                                         AS hesap_son_degisiklik
FROM sys.sql_logins
WHERE name = 'sa';
GO

-- (b) sysadmin yetkisi olan TUM hesaplar (sa disinda beklenmedik biri var mi?)
SELECT sp.name AS sysadmin_uyeleri
FROM sys.server_role_members rm
JOIN sys.server_principals r ON r.principal_id = rm.role_principal_id AND r.name='sysadmin'
JOIN sys.server_principals sp ON sp.principal_id = rm.member_principal_id;
GO

-- (c) KORUMA: sa sifresini GUCLU bir sifreyle degistir + politikayi ac
ALTER LOGIN sa WITH PASSWORD = 'Sa!CokGuclu#Parola2026', CHECK_POLICY = ON;
GO
PRINT '5.4 OK: sa sifresi guclu bir parolayla degistirildi, politika acildi.';
PRINT 'NOT: Demo uygulamasi (DBSecurity.exe) tekrar gerekirse sa''yi Password1 yapman gerekir.';
PRINT 'Ek koruma (opsiyonel): ALTER LOGIN sa DISABLE;  veya  ALTER LOGIN sa WITH NAME = yonetici;';
GO
