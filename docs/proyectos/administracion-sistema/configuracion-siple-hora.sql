-- Consolidar hora y minutos existentes sin cambiar el horario; ejecutar antes del Back nuevo.
SET XACT_ABORT ON;
BEGIN TRY
  BEGIN TRANSACTION;
  DECLARE @hora nvarchar(250), @minuto nvarchar(250), @horaNumero int, @minutoNumero int;
  SELECT @hora = Valor FROM dbo.ConfiguracionSiple WITH (UPDLOCK, HOLDLOCK) WHERE Campo = 'HORA_REGENERAR_CACHE';
  SELECT @minuto = Valor FROM dbo.ConfiguracionSiple WITH (UPDLOCK, HOLDLOCK) WHERE Campo = 'MINUTOS_REGENERAR_CACHE';
  IF @hora IS NULL THROW 51000, 'Falta HORA_REGENERAR_CACHE.', 1;
  IF @hora LIKE '[0-2][0-9]:[0-5][0-9]' AND TRY_CONVERT(int, LEFT(@hora, 2)) <= 23
  BEGIN
    IF @minuto IS NOT NULL AND (TRY_CONVERT(int, @minuto) IS NULL OR TRY_CONVERT(int, @minuto) <> TRY_CONVERT(int, RIGHT(@hora, 2)))
      THROW 51001, 'Los minutos existentes no coinciden con la hora consolidada.', 1;
  END
  ELSE
  BEGIN
    SET @horaNumero = TRY_CONVERT(int, @hora);
    SET @minutoNumero = TRY_CONVERT(int, @minuto);
    IF @horaNumero IS NULL OR @horaNumero < 0 OR @horaNumero > 23 OR @minutoNumero IS NULL OR @minutoNumero < 0 OR @minutoNumero > 59
      THROW 51002, 'Hora o minutos existentes inválidos; no se modificó la configuración.', 1;
    UPDATE dbo.ConfiguracionSiple
      SET Valor = RIGHT('0' + CONVERT(varchar(2), @horaNumero), 2) + ':' + RIGHT('0' + CONVERT(varchar(2), @minutoNumero), 2),
          ActualizadoEn = SYSUTCDATETIME(), ActualizadoPor = 'MIGRACION_HORA'
      WHERE Campo = 'HORA_REGENERAR_CACHE';
  END;
  DELETE FROM dbo.ConfiguracionSiple WHERE Campo = 'MINUTOS_REGENERAR_CACHE';
  COMMIT TRANSACTION;
END TRY
BEGIN CATCH
  IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
  THROW;
END CATCH;
