-- === SQL Injection demosu kurulumu ===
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
-- Uygulama kod icinde sa/Password1 kullaniyor; sa sifresini buna hizala
ALTER LOGIN [sa] WITH PASSWORD = N'Password1';
GO
PRINT 'Hazir: HR veritabani + SUGGESTION tablosu olusturuldu. sa sifresi artik: Password1';
