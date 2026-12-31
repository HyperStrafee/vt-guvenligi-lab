USE master;
GO
-- 5.1 EN AZ YETKI: app_user (sysadmin DEGIL, sadece okuma/yazma)
IF SUSER_ID('app_user') IS NOT NULL DROP LOGIN app_user;
GO
CREATE LOGIN app_user WITH PASSWORD = 'App!Secure#2026', CHECK_POLICY = ON;
GO
USE HR;
GO
IF USER_ID('app_user') IS NOT NULL DROP USER app_user;
GO
CREATE USER app_user FOR LOGIN app_user;
ALTER ROLE db_datareader ADD MEMBER app_user;
ALTER ROLE db_datawriter ADD MEMBER app_user;
GO
PRINT '5.1 OK: app_user olusturuldu (en az yetki).';
USE master;
SELECT 'app_user' AS login_adi, IS_SRVROLEMEMBER('sysadmin','app_user') AS sysadmin_mi,
       (SELECT is_policy_checked FROM sys.sql_logins WHERE name='app_user') AS parola_politikasi;
GO
-- 5.3 HESAP ENGELLEME: ayrilan personel (silmeden devre disi)
IF SUSER_ID('ayrilan_personel') IS NOT NULL DROP LOGIN ayrilan_personel;
GO
CREATE LOGIN ayrilan_personel WITH PASSWORD = 'Gecici#2026', CHECK_POLICY = ON;
GO
ALTER LOGIN ayrilan_personel DISABLE;
GO
PRINT '5.3 OK: ayrilan_personel ENGELLENDI.';
SELECT name, is_disabled FROM sys.server_principals WHERE name IN ('app_user','ayrilan_personel');
GO
-- 5.4 SA SUPHE + KORUMA
SELECT name, is_disabled, is_policy_checked AS parola_politikasi,
       LOGINPROPERTY(name,'BadPasswordCount') AS hatali_giris,
       LOGINPROPERTY(name,'PasswordLastSetTime') AS parola_son_degisim
FROM sys.sql_logins WHERE name='sa';
GO
SELECT sp.name AS sysadmin_uyeleri
FROM sys.server_role_members rm
JOIN sys.server_principals r ON r.principal_id=rm.role_principal_id AND r.name='sysadmin'
JOIN sys.server_principals sp ON sp.principal_id=rm.member_principal_id;
GO
ALTER LOGIN sa WITH PASSWORD = 'Sa!CokGuclu#Parola2026', CHECK_POLICY = ON;
GO
PRINT '5.4 OK: sa sifresi guclendirildi.';
GO
