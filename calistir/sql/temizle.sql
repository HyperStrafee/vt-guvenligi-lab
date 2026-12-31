-- ============================================================
-- Lab temizligi: eklenen login'leri ve lab veritabanlarini siler.
-- ============================================================
IF SUSER_ID('hacker') IS NOT NULL
BEGIN
  IF IS_SRVROLEMEMBER('sysadmin','hacker') = 1 ALTER SERVER ROLE sysadmin DROP MEMBER hacker;
  DROP LOGIN hacker;
END
GO
IF SUSER_ID('app_user') IS NOT NULL DROP LOGIN app_user;
IF SUSER_ID('ayrilan_personel') IS NOT NULL DROP LOGIN ayrilan_personel;
GO
DROP DATABASE IF EXISTS HR;
DROP DATABASE IF EXISTS AUDIT;
GO
PRINT 'Temizlendi: hacker/app_user/ayrilan_personel login + HR/AUDIT veritabanlari silindi.';
GO
