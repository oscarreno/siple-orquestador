-- Ejecutar en la base MSSQL de SIPLE después de verificar el ambiente.
-- Esquema extensible: un registro por clave; no sustituye configuraciones existentes.
IF OBJECT_ID(N'dbo.ConfiguracionSiple', N'U') IS NULL
BEGIN
  CREATE TABLE dbo.ConfiguracionSiple (
    Campo nvarchar(100) NOT NULL CONSTRAINT PK_ConfiguracionSiple PRIMARY KEY,
    Valor nvarchar(250) NOT NULL,
    ActualizadoEn datetime2 NOT NULL CONSTRAINT DF_ConfiguracionSiple_ActualizadoEn DEFAULT SYSUTCDATETIME(),
    ActualizadoPor nvarchar(100) NOT NULL
  );
END;
