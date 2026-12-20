# Procesos de materias inscritas

## CONTRATO ACTUALIZADO

19 de diciembre de 2026 · Configuración → Procesos · GraphQL

El Front usa la ruta `/administracion/procesos`. El menú y el guard exigen el rol `Administrador`. El Back valida ese rol con los encabezados de sesión en cada operación, incluida la consulta de avance. No se aceptan credenciales por argumentos.

La consulta existente `configuracionPeriodos { periodo nombre periodoCorriendo }` alimenta el selector. Se elige un solo periodo, inicialmente el marcado como corriente. Si falta, el administrador debe seleccionar uno. El inicio requiere una clave del catálogo y una decisión explícita de envío.

```graphql
type EstadoEnvioMateriasInscritas {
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
  estadoEnvioMateriasInscritas: EstadoEnvioMateriasInscritas
}

extend type Mutation {
  iniciarEnvioMateriasInscritas(periodo: String!, pruebas: Boolean!): EstadoEnvioMateriasInscritas!
  cancelarEnvioMateriasInscritas(id: ID!): EstadoEnvioMateriasInscritas!
}
```

- La consulta devuelve `null` si todavía no ha habido envíos en esta instancia. El resto de campos de la respuesta es obligatorio. No hay fechas ni paginación.
- Se devuelve el estado actual o el último resultado. No se exponen expedientes ni direcciones de correo. El identificador corresponde a una sola ejecución. La cancelación de un identificador anterior se rechaza.
- Los estados activos son `PREPARANDO`, `ENVIANDO` y `CANCELANDO`. Los estados terminales son `FINALIZADO`, `CANCELADO` y `ERROR`. El total se conoce después de obtener los pendientes. `procesados` es la suma de `enviados`, `fallidos` y `omitidos`. Un proceso cancelado puede terminar con menos procesados que el total.
- Errores de GraphQL. Se rechazan el acceso sin sesión, el rol distinto de administrador, un periodo inválido (`PERIODO_INVALIDO`), el inicio simultáneo (`ENVIO_ACTIVO`) y la cancelación de un trabajo inactivo o distinto (`ENVIO_NO_ACTIVO`). Los errores posteriores al inicio se muestran en el estado.

## Destino y alcance

| Envío a pruebas | Modo del Panel de control | Destino | Registro de envío real |
| --- | --- | --- | --- |
| Activado | Cualquiera | Solo buzón de pruebas, sin copias, hasta 20 pendientes distintos | Ninguno |
| Desactivado | Cualquiera | Alumnos pendientes del periodo, con la copia institucional habitual | Tras aceptación SMTP |

El check inicia activado. Al desactivarlo aparece la advertencia de envío real y, al iniciar, una confirmación con foco en Cancelar. El servidor fija la elección para todo el lote. La acción manual no modifica la configuración global ni depende de que estén activos los envíos automáticos.

Cada ejecución obtiene una lista única de expedientes de Oracle y excluye los ya registrados en `MateriasInscritasPeriodoVerificacion`. Las pruebas conservan el máximo histórico de 20. Una cancelación evita iniciar el siguiente envío o reintento. Una entrega SMTP en curso puede terminar. Si se acepta, se registra antes de salir. Un fallo al guardar una entrega real detiene el lote y requiere revisar la bitácora antes de volver a iniciarlo.

La ruta histórica `GET /correoMateriasInscritas` está comentada en `index.routes.ts`. El inicio manual se realiza desde Procesos por GraphQL.

El estado y la exclusión residen en memoria de una instancia del Back. Si el servicio se reinicia se pierde el avance. Los registros de envíos reales confirmados permanecen en la base. Una instalación con varias instancias requeriría coordinación compartida para aplicar la exclusión entre ellas.
