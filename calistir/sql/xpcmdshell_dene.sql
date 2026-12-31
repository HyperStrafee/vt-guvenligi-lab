-- ============================================================
-- xp_cmdshell / OLE Automation ACMA DENEMESI (LINUX)
-- Beklenen sonuc: "not supported by this edition" (Msg 15392)
-- Yani SQL'den isletim sistemine gecis Linux'ta YAPISAL olarak yok.
-- ============================================================
USE master;
GO
PRINT '--- xp_cmdshell acmayi dene ---';
EXEC sp_configure 'show advanced options', 1; RECONFIGURE;
EXEC sp_configure 'xp_cmdshell', 1; RECONFIGURE;   -- Linux: Msg 15392 not supported
GO
PRINT '--- OLE Automation Procedures acmayi dene ---';
EXEC sp_configure 'Ole Automation Procedures', 1; RECONFIGURE;  -- Linux: not supported
GO
EXEC sp_configure 'show advanced options', 0; RECONFIGURE;
GO
PRINT 'Beklenen: ikisi de "not supported by this edition" hatasi verir = yapisal olarak yok.';
GO
