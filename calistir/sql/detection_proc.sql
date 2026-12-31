USE master;
GO
IF OBJECT_ID('dbo.BRUTE_FORCE_DETECTION') IS NOT NULL DROP PROCEDURE dbo.BRUTE_FORCE_DETECTION;
GO
CREATE PROCEDURE dbo.BRUTE_FORCE_DETECTION
AS
BEGIN
  SET NOCOUNT ON;
  IF OBJECT_ID('tempdb..#L') IS NOT NULL DROP TABLE #L;
  CREATE TABLE #L(LOGDATE datetime, PROCESSINFO varchar(100), TEXT varchar(max));
  INSERT #L EXEC xp_readerrorlog;
  DECLARE @cnt INT, @beg datetime, @end datetime;
  SELECT @cnt = COUNT(*), @beg = MIN(LOGDATE), @end = MAX(LOGDATE)
  FROM #L
  WHERE TEXT LIKE 'Login failed%' AND LOGDATE >= DATEADD(MINUTE,-1,GETDATE());
  IF @cnt > 100
      SELECT 'Your system is under attack! A machine (local/remote) tried '
             + CAST(@cnt AS varchar) + ' wrong passwords between '
             + CONVERT(varchar,@beg,120) + ' and ' + CONVERT(varchar,@end,120) + '.' AS ALARM;
  ELSE
      SELECT 'Saldiri yok. Son 1 dk hatali giris: ' + CAST(@cnt AS varchar) AS ALARM;
  DROP TABLE #L;
END
GO
