# Aviso de aulas en planta baja

## CONTRATO ACTUALIZADO

19 de diciembre de 2026 · Configuración → Procesos · GraphQL

Solo el rol `Administrador` puede consultar, iniciar y cancelar. El Front reutiliza `configuracionPeriodos` y selecciona el periodo corriente. Cada tarjeta mantiene sus propios controles y solicita confirmación para el envío real.

```graphql
type EstadoEnvioPlantaBaja {
  id: ID!
  periodo: String!
  pruebas: Boolean!
  estado: String!
  total: Int!
  procesados: Int!
  enviados: Int!
  fallidos: Int!
  omitidos: Int!
  mensaje: String!
}

extend type Query {
  estadoEnvioPlantaBaja: EstadoEnvioPlantaBaja
}

extend type Mutation {
  iniciarEnvioPlantaBaja(periodo: String!, pruebas: Boolean!): EstadoEnvioPlantaBaja!
  cancelarEnvioPlantaBaja(id: ID!): EstadoEnvioPlantaBaja!
}
```

La consulta devuelve `null` hasta el primer inicio de este proceso en la instancia. No hay fechas ni paginación. Se usan los mismos estados, contadores y errores que en [materias inscritas](./procesos-materias-inscritas.md). Cada proceso mantiene su propia ejecución y rechaza nuevos inicios mientras está activo. El identificador de cancelación debe coincidir con la ejecución activa del proceso solicitado.

## Reglas del aviso

- El periodo se recibe sin el sufijo de la réplica. Se buscan docentes distintos en `Grupo` y `GrupoHorario` del periodo con sufijo `R`, con `Profesor <> '0'`, `Discapacidad = 0` y al menos un espacio de tipo `SALON` en `Planta baja`. Se excluyen los expedientes de `VerificacionCorreoPlantaBaja` del periodo base.
- Se consulta la cuenta institucional y el género en Oracle. Las cuentas ausentes o inválidas se cuentan como omitidas. Cada correo es individual. Los saludos disponibles son «Estimada maestra», «Estimado maestro» y «Buen día» cuando falta el dato.
- El modo se fija al iniciar. En pruebas se toman hasta 20 docentes pendientes y se redirigen todos los mensajes al buzón de pruebas sin copias ni registros de entrega real. Con la casilla desactivada se envía al docente y se conserva la copia institucional habitual. En ambos casos la casilla prevalece sobre el Panel de control.
- Tras la aceptación SMTP de una entrega real se registra el periodo base y el expediente. La cancelación permite concluir la entrega en curso. Ante un fallo de registro se detiene el proceso para revisar la bitácora y evitar duplicados.
- La ruta anterior `GET /correoPlantaBajaInicioPeriodo` está comentada en `index.routes.ts`. El inicio manual por GraphQL desde Procesos aplica el filtro de salones y no admite seleccionar un expediente individual.
- La exclusión es por proceso e instancia del Back. El estado en memoria se pierde si se reinicia el servidor. Las verificaciones de entregas reales quedan en SQL Server.
