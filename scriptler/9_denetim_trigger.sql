/* ============================================================
   B6  DENETIM (AUDIT) - DB TRIGGER ile degisiklik yakalama
   Amac: Bir tabloda yapilan UPDATE/DELETE islemlerini KIM, NE ZAMAN,
   NEYI (eski->yeni deger) yapti diye otomatik bir log tablosuna yazmak.
   Boylece saldirgan/kullanici veriyi degistirse bile iz birakir.
   SSMS'te Windows Authentication ile ac, tumunu sec, F5.
   ============================================================ */
USE HR;
GO

-- 1) Ornek veri tablosu (musteri bakiyeleri)
IF OBJECT_ID('dbo.MUSTERI') IS NOT NULL DROP TABLE dbo.MUSTERI;
CREATE TABLE dbo.MUSTERI (ID INT PRIMARY KEY, AD VARCHAR(50), BAKIYE MONEY);
INSERT INTO dbo.MUSTERI VALUES (1,'Ali',1000), (2,'Ayse',2500), (3,'Mehmet',500);
GO

-- 2) Denetim (audit) log tablosu: degisiklikler buraya yazilacak
IF OBJECT_ID('dbo.MUSTERI_AUDIT') IS NOT NULL DROP TABLE dbo.MUSTERI_AUDIT;
CREATE TABLE dbo.MUSTERI_AUDIT (
    AuditID     INT IDENTITY(1,1) PRIMARY KEY,
    Islem       VARCHAR(10),
    Kayit_ID    INT,
    Eski_AD     VARCHAR(50), Yeni_AD     VARCHAR(50),
    Eski_BAKIYE MONEY,       Yeni_BAKIYE MONEY,
    Yapan       SYSNAME   DEFAULT SUSER_SNAME(),   -- islemi yapan login
    Zaman       DATETIME  DEFAULT GETDATE()        -- ne zaman
);
GO

-- 3) TRIGGER: MUSTERI tablosunda UPDATE/DELETE olursa logla
CREATE TRIGGER trg_MUSTERI_Audit ON dbo.MUSTERI
AFTER UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.MUSTERI_AUDIT (Islem, Kayit_ID, Eski_AD, Yeni_AD, Eski_BAKIYE, Yeni_BAKIYE)
    SELECT
        CASE WHEN EXISTS(SELECT 1 FROM inserted) THEN 'UPDATE' ELSE 'DELETE' END,
        d.ID, d.AD, i.AD, d.BAKIYE, i.BAKIYE
    FROM deleted d
    LEFT JOIN inserted i ON d.ID = i.ID;
END
GO

-- 4) SIMULASYON: biri veriyi degistirir ve siler
UPDATE dbo.MUSTERI SET BAKIYE = 999999 WHERE ID = 1;   -- Ali'nin bakiyesi degistirildi
DELETE FROM dbo.MUSTERI WHERE ID = 3;                   -- Mehmet'in kaydi silindi
GO

-- 5) SONUC: denetim logu her degisikligi yakaladi mi?
PRINT '--- DENETIM LOGU (kim, ne zaman, neyi degistirdi) ---';
SELECT AuditID, Islem, Kayit_ID, Eski_AD, Eski_BAKIYE, Yeni_BAKIYE, Yapan, Zaman
FROM dbo.MUSTERI_AUDIT ORDER BY AuditID;

PRINT '--- TABLONUN SON HALI ---';
SELECT * FROM dbo.MUSTERI ORDER BY ID;
GO
