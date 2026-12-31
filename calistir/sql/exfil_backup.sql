-- ============================================================
-- B4 VERI SIZDIRMA - 1. adim: HR veritabaninin yedegini al (LINUX)
-- Yedek /var/opt/mssql/data altina yazilir; sonra kabuktan FTP ile sizdirilir.
-- ============================================================
BACKUP DATABASE HR TO DISK = '/var/opt/mssql/data/HR_exfil.bak' WITH INIT, FORMAT;
GO
