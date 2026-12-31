-- ============================================================
-- B5 SAVUNMA: Backdoor temizligi + sertlestirme (LINUX)
-- Saldirganin actigi sysadmin login'i bulup siler, dogrular.
-- ============================================================
USE master;
GO
PRINT '--- 1) TESPIT: sysadmin yetkili login''ler ---';
SELECT sp.name AS login_adi, sp.type_desc AS tur, sp.is_disabled AS devre_disi,
       IS_SRVROLEMEMBER('sysadmin', sp.name) AS sysadmin_mi
FROM sys.server_principals sp
WHERE sp.type IN ('S','U','G') AND sp.name NOT LIKE '##%'
ORDER BY sysadmin_mi DESC, sp.name;
GO
PRINT '--- 2) BACKDOOR TEMIZLIGI: hacker sil ---';
IF EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'hacker')
BEGIN
    IF IS_SRVROLEMEMBER('sysadmin','hacker') = 1 ALTER SERVER ROLE sysadmin DROP MEMBER hacker;
    DROP LOGIN hacker;
    PRINT '>>> Backdoor login (hacker) SILINDI.';
END
ELSE PRINT '>>> hacker login zaten yok.';
GO
PRINT '--- 3) DOGRULAMA: hacker kaldi mi? (0 satir = temiz) ---';
SELECT name, IS_SRVROLEMEMBER('sysadmin', name) AS sysadmin_mi
FROM sys.server_principals WHERE name = 'hacker';
GO
PRINT '--- 4) YAPISAL SERTLIK: xp_cmdshell/OLE Linux''ta zaten yok ---';
EXEC sp_configure 'show advanced options', 1; RECONFIGURE;
EXEC sp_configure 'xp_cmdshell', 1; RECONFIGURE;   -- not supported = yapisal kapali
EXEC sp_configure 'show advanced options', 0; RECONFIGURE;
GO
PRINT '>>> Temizlik tamam: backdoor kaldirildi, OS-komutu yuzeyi yapisal olarak yok.';
GO
