-- ============================================================
-- SQL Injection demosu kurulumu (LINUX, sa parolasi DEGISTIRILMEZ)
-- HR veritabani + zafiyetli SUGGESTION tablosu olusturur.
-- ============================================================
IF DB_ID('HR') IS NULL CREATE DATABASE HR;
GO
USE HR;
GO
IF OBJECT_ID('dbo.SUGGESTION') IS NULL
CREATE TABLE dbo.SUGGESTION(
  ID INT IDENTITY(1,1) PRIMARY KEY,
  NAMESURNAME VARCHAR(200),
  DATE_ DATETIME,
  SUGGESTIONTEXT VARCHAR(MAX));
GO
PRINT 'Hazir: HR + SUGGESTION olusturuldu (sa parolasi degistirilmedi).';
GO
