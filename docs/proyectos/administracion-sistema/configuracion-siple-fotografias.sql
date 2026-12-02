-- Programación desactivada hasta que un administrador la habilite.
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF NOT EXISTS (SELECT 1 FROM dbo.ConfiguracionSiple WITH (UPDLOCK, HOLDLOCK) WHERE Campo = 'DEMONIO_GENERAR_FOTOGRAFIAS')
  INSERT dbo.ConfiguracionSiple (Campo, Valor, ActualizadoPor) VALUES ('DEMONIO_GENERAR_FOTOGRAFIAS', 'NO', 'MIGRACION_FOTOGRAFIAS');
IF NOT EXISTS (SELECT 1 FROM dbo.ConfiguracionSiple WITH (UPDLOCK, HOLDLOCK) WHERE Campo = 'HORA_GENERAR_FOTOGRAFIAS')
  INSERT dbo.ConfiguracionSiple (Campo, Valor, ActualizadoPor) VALUES ('HORA_GENERAR_FOTOGRAFIAS', '02:00', 'MIGRACION_FOTOGRAFIAS');
IF OBJECT_ID(N'dbo.FotografiasProgramadasEjecucion', N'U') IS NULL
  CREATE TABLE dbo.FotografiasProgramadasEjecucion (
    Fecha date NOT NULL CONSTRAINT PK_FotografiasProgramadasEjecucion PRIMARY KEY,
    IniciadoEn datetime2 NOT NULL CONSTRAINT DF_FotografiasProgramadasEjecucion_IniciadoEn DEFAULT SYSUTCDATETIME(),
    Resultado nvarchar(500) NULL
  );
COMMIT TRANSACTION;
