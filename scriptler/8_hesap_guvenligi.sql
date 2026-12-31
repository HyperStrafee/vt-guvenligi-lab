/* ============================================================
   B5  HESAP GUVENLIGI ve SERTLESTIRME  (SAVUNMA TARAFI)
   Saldiri bitti; simdi saldirganin actigi/biraktigi her seyi kapatiyoruz.
   SSMS'te Windows Authentication ile ac, tumunu sec, F5.
   ============================================================ */
USE master;
GO

/* ---------- 1) TESPIT: sunucudaki login'ler ve sysadmin yetkilileri ----------
   Backdoor 'hacker' hesabi burada sysadmin olarak gorunur = supheli. */
SELECT sp.name              AS login_adi,
       sp.type_desc         AS tur,
       sp.is_disabled       AS devre_disi,
       IS_SRVROLEMEMBER('sysadmin', sp.name) AS sysadmin_mi,
       sp.create_date       AS olusturulma
FROM sys.server_principals sp
WHERE sp.type IN ('S','U','G') AND sp.name NOT LIKE '##%'
ORDER BY sysadmin_mi DESC, sp.create_date DESC;
GO

/* ---------- 2) BACKDOOR'U TEMIZLE: hacker hesabini sil ---------- */
IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'hacker')
BEGIN
    ALTER SERVER ROLE sysadmin DROP MEMBER hacker;   -- once sysadmin yetkisini al
    DROP LOGIN hacker;                               -- sonra hesabi sil
    PRINT '>>> Backdoor login (hacker) SILINDI.';
END
ELSE
    PRINT '>>> hacker login zaten yok.';
GO

/* ---------- 3) DOGRULAMA: hacker gitti mi? (liste tekrar) ---------- */
SELECT sp.name AS login_adi, sp.type_desc AS tur,
       IS_SRVROLEMEMBER('sysadmin', sp.name) AS sysadmin_mi
FROM sys.server_principals sp
WHERE sp.type IN ('S','U','G') AND sp.name NOT LIKE '##%'
ORDER BY sysadmin_mi DESC, sp.name;
GO

/* ---------- 4) SERTLESTIRME: saldirganin actiklarini kapat ----------
   (Once firewall'u geri ac ve C:\temp'i temizle -- bunlar xp_cmdshell gerektirir,
    o yuzden xp_cmdshell'i EN SON kapatiyoruz.) */
EXEC xp_cmdshell 'netsh advfirewall set allprofiles state on';   -- guvenlik duvari GERI ACIK
EXEC xp_cmdshell 'del /q C:\temp\zararli.bat C:\temp\VIRUS_KANITI.txt C:\temp\ftpcmd.txt C:\temp\HR.bak';
GO

IF OBJECT_ID('dbo.FILES') IS NOT NULL DROP TABLE dbo.FILES;   -- gomulu dosya tablosunu sil
GO

-- Tehlikeli ozellikleri KAPAT
EXEC sp_configure 'xp_cmdshell', 0;               RECONFIGURE WITH OVERRIDE;
EXEC sp_configure 'Ole Automation Procedures', 0; RECONFIGURE WITH OVERRIDE;
EXEC sp_configure 'show advanced options', 0;     RECONFIGURE WITH OVERRIDE;
GO
PRINT '>>> SERTLESTIRME TAMAM: firewall acik, xp_cmdshell/OLE kapali, artiklar silindi.';
GO

/* ---------- 5) DOGRULAMA: xp_cmdshell gercekten kapali mi? ---------- */
EXEC sp_configure 'show advanced options', 1; RECONFIGURE;
SELECT name, CAST(value AS INT) AS ayar, CAST(value_in_use AS INT) AS calisan_deger
FROM sys.configurations
WHERE name IN ('xp_cmdshell','Ole Automation Procedures');
EXEC sp_configure 'show advanced options', 0; RECONFIGURE;
GO
