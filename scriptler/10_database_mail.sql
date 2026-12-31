/* ============================================================
   B5  DATABASE MAIL + SALDIRI UYARI MAILI
   B3'te brute-force tespit edilince mail atilacakti ama "Database Mail XPs
   is turned off" diyordu. Simdi Database Mail'i acip, tespit uyarisini
   host'taki sahte SMTP sunucusuna (192.168.143.1:25) mail olarak gonderiyoruz.
   SSMS'te Windows Authentication ile ac, tumunu sec, F5.
   ============================================================ */
USE master;
GO

-- 1) Database Mail'i AC
EXEC sp_configure 'show advanced options', 1; RECONFIGURE;
EXEC sp_configure 'Database Mail XPs', 1;   RECONFIGURE;
GO

-- 2) Eski lab profili/hesabi varsa temizle (tekrar calistirilabilsin)
IF EXISTS (SELECT 1 FROM msdb.dbo.sysmail_profileaccount pa
           JOIN msdb.dbo.sysmail_profile p ON p.profile_id=pa.profile_id
           WHERE p.name='LabProfil')
   EXEC msdb.dbo.sysmail_delete_profileaccount_sp @profile_name='LabProfil', @account_name='LabHesap';
IF EXISTS (SELECT 1 FROM msdb.dbo.sysmail_profile WHERE name='LabProfil')
   EXEC msdb.dbo.sysmail_delete_profile_sp @profile_name='LabProfil';
IF EXISTS (SELECT 1 FROM msdb.dbo.sysmail_account WHERE name='LabHesap')
   EXEC msdb.dbo.sysmail_delete_account_sp @account_name='LabHesap';
GO

-- 3) Mail HESABI olustur (host'taki sahte SMTP sunucusu, kimlik dogrulamasiz)
EXEC msdb.dbo.sysmail_add_account_sp
     @account_name   = 'LabHesap',
     @description    = 'Lab uyari hesabi',
     @email_address  = 'sqlserver@lab.local',
     @display_name   = 'SQL Server Lab Uyari',
     @mailserver_name= '192.168.143.1',   -- host (VMnet8)
     @port           = 25;
GO

-- 4) Mail PROFILI olustur ve hesabi bagla
EXEC msdb.dbo.sysmail_add_profile_sp @profile_name='LabProfil', @description='Lab uyari profili';
EXEC msdb.dbo.sysmail_add_profileaccount_sp
     @profile_name='LabProfil', @account_name='LabHesap', @sequence_number=1;
GO

-- 5) SALDIRI UYARI MAILINI gonder (brute-force tespit mesaji gibi)
DECLARE @msg NVARCHAR(500) =
   N'Your system is under attack! sa hesabina cok sayida hatali giris (brute force) denendi.' +
   NCHAR(13)+NCHAR(10) + N'Sunucu: ' + @@SERVERNAME +
   NCHAR(13)+NCHAR(10) + N'Zaman : ' + CONVERT(VARCHAR, GETDATE(), 120);

EXEC msdb.dbo.sp_send_dbmail
     @profile_name = 'LabProfil',
     @recipients   = 'admin@lab.local',
     @subject      = 'SALDIRI UYARISI - Brute Force Tespit Edildi',
     @body         = @msg;
GO

-- 6) Mailin gonderim durumunu kontrol et (birkac saniye bekle)
WAITFOR DELAY '00:00:04';
SELECT TOP 5 mailitem_id, recipients, subject, sent_status, sent_date
FROM msdb.dbo.sysmail_allitems ORDER BY mailitem_id DESC;

-- Hata varsa logda gorunur:
SELECT TOP 5 log_id, event_type, description, log_date
FROM msdb.dbo.sysmail_event_log ORDER BY log_id DESC;
GO
