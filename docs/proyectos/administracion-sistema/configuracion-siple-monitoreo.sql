-- Agrega la opción desactivada sin modificar configuraciones existentes.
SET XACT_ABORT ON;
BEGIN TRANSACTION;
IF NOT EXISTS (SELECT 1 FROM dbo.ConfiguracionSiple WITH (UPDLOCK, HOLDLOCK) WHERE Campo = 'MONITOREAR_INSCRIPCION_PERIODO')
  INSERT INTO dbo.ConfiguracionSiple (Campo, Valor, ActualizadoPor)
  VALUES ('MONITOREAR_INSCRIPCION_PERIODO', '', 'MIGRACION_MONITOREO');
COMMIT TRANSACTION;
