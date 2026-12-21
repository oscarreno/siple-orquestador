# Reconstrucciones de caché y catálogos

## CONTRATO ACTUALIZADO

21 de diciembre de 2026 · Configuración → Procesos · GraphQL

La ruta de pantalla es `/administracion/procesos`. Solo el rol `Administrador` puede iniciar, consultar el detalle o cancelar. Las cuatro operaciones usan la autenticación por encabezados. Las rutas HTTP comentadas en `src/routes/index.routes.ts` siguen inactivas.

```graphql
type EstadoReconstruccion {
  id: ID!
  estado: String!
  total: Int!
  procesados: Int!
  mensaje: String!
  borrarCache: Boolean!
  automatica: Boolean!
}

type EstadoReconstrucciones {
  cache: EstadoReconstruccion
  catalogos: EstadoReconstruccion
}

extend type Query {
  estadoReconstrucciones: EstadoReconstrucciones!
}

extend type Mutation {
  iniciarReconstruccionCache(borrarCache: Boolean!): EstadoReconstruccion!
  iniciarReconstruccionCatalogos: EstadoReconstruccion!
  cancelarReconstruccion(id: ID!): EstadoReconstruccion!
}
```

La consulta devuelve el último trabajo de cada tipo o `null` si no se ha iniciado ninguno en esta instancia. No hay fechas ni paginación. Los estados activos son `PREPARANDO`, `EN_EJECUCION` y `CANCELANDO`. Los terminales son `FINALIZADO`, `CANCELADO` y `ERROR`. Cada inicio devuelve el estado inicial. El Front consulta cada dos segundos durante la ejecución y puede recuperar el avance al volver a la pantalla.

## Reglas

- Hay una sola reconstrucción activa por instancia del Back, independiente de los envíos. Si ya hay una, el inicio manual devuelve `RECONSTRUCCION_ACTIVA`. Al solicitar la cancelación de un identificador ajeno o terminado se devuelve `RECONSTRUCCION_NO_ACTIVA`.
- **Caché.** En la ejecución manual y automática se obtienen una vez las claves de grupo de los [periodos marcados en Configuración](../proyectos/administracion-sistema/configuracion-por-periodo.md). `total` suma los grupos de todos los periodos. `procesados` se incrementa tras cada lectura completada sin reiniciarse al pasar al siguiente periodo. La barra es indeterminada mientras se prepara el total. Oferta y demanda conservan su etapa en `mensaje` y no suman grupos. El 100 % de grupos puede preceder al final de esas etapas. La finalización de la tarea la indica `estado`.
- El inicio manual exige indicar `borrarCache`. La casilla inicia desmarcada. Al marcarla, el Front explica que se vaciará toda la caché y solicita confirmación con foco en Cancelar. Si no hay periodos marcados se conservan los datos. Cancelar después del vaciado detiene las siguientes operaciones y conserva lo ya procesado.
- El programador mantiene su horario y su vaciado inicial. Si coincide con la reconstrucción de catálogos espera. Si encuentra una reconstrucción de caché en curso se integra a esa ejecución. Se mantienen la consulta general `reconstruyendoCache` y los eventos `CacheBuildON` y `CacheBuildOFF` para el encabezado.
- **Catálogos.** Se leen los mismos siete catálogos del arranque. Se cuenta cada lectura completada. Se reemplaza el conjunto en memoria al terminar todas las consultas y se invalida la lista de periodos consultados. Un error o cancelación conserva el conjunto anterior.
- La cancelación es cooperativa. Las consultas en curso pueden terminar. Al reiniciar el Back se pierden los estados de seguimiento en memoria.
