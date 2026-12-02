# Handoff: correos de cambios de espacio

Seguimiento del 2026-10-16: [separación de modos de correo en cola compartida](./handoff-correos-modos-separados.md). Hay una corrección posterior compilada, pendiente de despliegue, que evita consumir operaciones de otro modo.

Fecha: 2026-10-13. Requisitos: [envío de correos](./envio-correos.md). Casos de habilitación: [plan de pruebas](./plan-pruebas-envio-correos.md).

## Estado de entrega

Implementación en Front y Back terminada en el workspace. Migración MSSQL aplicada el 2026-10-13 en la base configurada del Back y reaplicación idempotente verificada. Validaciones locales y prueba SQL de reserva/encolado/replay aprobadas; el fixture SQL se revirtió. El recorrido integrado, las carreras entre procesos y la recepción SMTP se mantienen pendientes.

Se confirmó mediante lectura de metadatos MSSQL que `NotificacionesMotivos.Id` es `IDENTITY(int)`, `Orden` es `smallint` nullable y `Motivo` tiene longitud 200. La consulta no modificó datos. En el corte original de 2026-10-13 el modo de pruebas estaba en el `.env` local; desde 2026-11-06 las opciones migradas se leen de `dbo.ConfiguracionSiple`, como documenta el [plan de administración](../administracion-sistema/plan-inicial.md).

## Comportamiento implementado

Corrección del 2026-10-13 ante `Invalid object name 'dbo.CambioEspaciosOperacion'`: faltaban ambas tablas y la referencia de `Notificaciones`. Se aplicó la migración y se comprobaron FK e índices. La base usa compatibilidad 110, por lo que las tablas de parámetros usan XML en lugar de `OPENJSON`; el estado público de notificación se obtiene de `EstadoNotificacion`, sin depender de `JSON_MODIFY`. No se cambió la compatibilidad global de la base.

- Diálogo previo al guardado con correo activado, catálogo reciente, motivo libre, permisos de catálogo, guardar sin correo y cancelar. La decisión se conserva durante confirmaciones PB/cupos.
- Elegibilidad de correo Oracle/periodo corriente validada en Back; excepción temporal `O2023` Oracle únicamente en pruebas. La terminación `R` no autoriza.
- Consulta durable antes de validar la búsqueda efímera. Un replay idéntico devuelve el resultado guardado; otra huella con la misma clave se rechaza. El Front ofrece reintento con request congelado tras respuesta perdida.
- Reserva de operación y grupos en MSSQL antes de escrituras legacy. Los grupos activos tienen exclusión mutua mediante índice único. Se conserva el guardado secuencial legacy y su riesgo parcial.
- Recuperación cada minuto, independiente de la bandera de envío automático y subordinada a `DEMONIOS_FUNCIONANDO`. Reserva de quince minutos renovada cada minuto durante ejecución; el recuperador reclama reservas vencidas y solo relee/encola. Estados ambiguos quedan en `REVISION_MANUAL` y mantienen bloqueado el grupo.
- Encolado de grupos confirmados, deduplicación por operación/grupo/expediente/movimiento, registro de omitidos y cinco lecturas concurrentes compartidas por proceso. Motivo, recencia, avisos y estado de encolado se escriben juntos en transacción MSSQL.
- Recencia una vez por operación, altas con `SCOPE_IDENTITY()`, compactación de `smallint` y prevención de duplicados de texto/movimiento. Los motivos se escapan al incorporarlos al HTML.
- La configuración global fuerza la bandera de pruebas en todos los emisores activos y sus actualizaciones de estado. Las operaciones conservan su modo de pruebas para impedir conversión posterior a envío real. El ciclo extra de `O2023` automático solo selecciona avisos de edición de espacios del origen Oracle.
- Antes de recuperar y de cada envío se revalida periodo. Avisos excluidos conservan causa; la respuesta pública muestra `SIN_NOTIFICACION`. La ruta manual finaliza un ciclo, evitando recursión infinita sobre pruebas que permanecen pendientes.

## Contrato Back–Front

`motivosCambioEspacios(objetivo: GrupoRefInput!): CatalogoMotivosCambioEspacios!` devuelve `motivos { id, texto, orden, destacado }`, `elegible`, `puedeGuardarEnCatalogo`, `pruebas` y `causa: String` nullable. Sin fechas ni paginación.

`AplicarCambioEspaciosGrupoRequest.notificacion` es nullable. Su input contiene `enviar: Boolean!`, `motivoId: ID` nullable, `motivoTexto: String` nullable y `guardarEnCatalogo: Boolean = false`. Ausencia significa sin correo; cuando se envía debe existir exactamente una fuente de motivo. No cambian los tipos de resultado existentes.

Códigos añadidos al flujo: `CORREO_PERIODO_NO_ELEGIBLE`, `MOTIVO_INVALIDO`, `MOTIVO_NO_ENCONTRADO`, `IDEMPOTENCIA_CLAVE_REUTILIZADA`, `OPERACION_ESPACIOS_PENDIENTE`, `OPERACION_ESPACIOS_EN_CURSO` y `REGISTRO_OPERACION_NO_DISPONIBLE`. La falta de registro durable impide iniciar escrituras.

## Archivos de implementación

Back, relativo a `siple-backTS`:

- `scripts/sql/notificaciones-espacios.sql`: migración aditiva e idempotente del registro/índices/FK.
- `src/clases/NotificacionesEspacios.ts` y `PoliticaCorreosEspacios.ts`: catálogo, política, operación, recuperación y encolado.
- `src/clases/EdicionEspacios.ts`, `src/graphql/schema/edicion-espacios.schema.graphql` y `src/graphql/resolvers/queryEdicionEspacios.ts`: integración del contrato y del guardado.
- `src/procesos/demonios.ts`, `src/system/correo.ts`, `src/correos/correoGeneral.ts` y `correoCierreCambioGrupo.ts`: ciclos, prueba efectiva, revalidación y HTML.
- `src/correos/correoEmpalmes.ts`, `correoConfirmacionRegistro.ts`, `correoLineaEgreso.ts`, `correoMateriasInscritas.ts`, `correoPlantaBajaIniciopPeriodo.ts`, `unaOcasion/correoCovidRegreso1.ts` y `src/clases/Usuarios.ts`: propagación de configuración de pruebas y coherencia de marcas de envío.
- `pruebas/validate-envio-correos-espacios.ts`, `package.json`: validación nueva. El fixture de búsqueda `pruebas/validate-busqueda-espacios-oracle.ts` usa `Salón` en el intercambio, conforme a la regla que ya existía en Back.
- `src/system/parametrosXml.ts`: serialización parametrizada compatible con SQL 110; conserva acentos, apóstrofes, HTML literal y campos vacíos.
- `pruebas/validate-envio-correos-sql.cjs`: prueba SQL real con fixture sintético, transacción revertida y emisor interceptado; no guarda grupos ni ejecuta SMTP.

Front, relativo a `siple-front`:

- `src/app/models/edicion-espacios.ts` y `src/app/services/edicion-espacios.service.ts`: modelos y consulta de catálogo.
- `src/app/components/editar-grupo/editar-grupo.component.ts`, `.html` y `.css`: diálogo, decisión, confirmaciones y reintento.
- `src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts`, `src/app/testing/edicion-espacios-test-main.ts` y `tsconfig.edicion-espacios-spec.json`: suite focalizada.

No se amplió `GruposService`; se reutilizaron los modelos/servicios especializados. La referencia `siple-front/docs/modelos-estructura.md` indicada por su `AGENTS.md` no existe en este checkout.

## Validación ejecutada el 2026-10-13

| Repositorio | Comando | Resultado |
| --- | --- | --- |
| Back | `node node_modules/typescript/bin/tsc --noEmit` | Aprobado, exit 0. |
| Back | `npm.cmd run dist` | Aprobado, exit 0; compilación y copia de esquemas a `dist` tras la corrección SQL 110. |
| Back | `npm.cmd run validar:envio-correos-espacios` | Aprobado, exit 0; dobles de BD/SMTP y log de correo, sin conexiones ni envíos reales. |
| Back | `npm.cmd run validar:envio-correos-sql` | Aprobado, exit 0; reserva, snapshots XML, confirmación, encolado, replay, dedupe y SELECT del emisor ejecutados en SQL 110. Fixture revertido y ausencia de operación persistida comprobada. |
| Back | `npm.cmd run validar:todas` | Aprobado, exit 0; siete validadores existentes. |
| Back | `node -r ts-node/register/transpile-only pruebas/validate-busqueda-espacios-oracle.ts` | Aprobado, exit 0; sin `--oracle`, datos sintéticos. |
| Front | `npm.cmd run build` | Aprobado, exit 0; preflight CSS sin variables indefinidas. |
| Front | `npx.cmd ng test --watch=false --browsers=ChromeHeadless --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts` | Aprobado, 11/11, exit 0. |
| Front/Back/orquestador | `git diff --check` | Aprobado; avisos de conversión LF/CRLF sin errores de espacios. |

El validador de búsqueda fallaba inicialmente en el intercambio con fixture `AULA`. Se reprodujo el mismo fallo cargando `EdicionEspacios.ts` de `HEAD`, antes de estos cambios. Ajustar únicamente el fixture a `Salón` resolvió el fallo. La suite general de Front sigue teniendo errores previos de fixture `campoExtra` y tipos de temporizador en websockets; por eso se ejecutó la suite focalizada.

## Despliegue y siguiente paso

1. Migración aplicada en la conexión actual del Back. En otros ambientes, aplicarla antes del despliegue: las tablas se requieren incluso al guardar sin correo. Reiniciar Back para cargar la adaptación SQL si el proceso no se recarga automáticamente.
2. Desplegar Back y luego Front. Verificar catálogo, un guardado con correo y un rechazo mediante API/UI antes de continuar la matriz.
3. Ejecutar el [plan de pruebas](./plan-pruebas-envio-correos.md) y adjuntar evidencia sanitizada. Mantener pendiente la aceptación hasta completar los casos de ambiente.
4. Tras aprobación de las pruebas, retirar las ramas temporales `PERIODO_PRUEBAS_ESPACIOS`/`O2023`, actualizar su prueba y registrar versión/fecha. Conservar la configuración global de pruebas.

Para rollback de aplicación, conservar tablas/columnas aditivas y registros. Revisar las operaciones pendientes antes de reactivar un emisor anterior, porque esa versión no aplica la política durable ni el modo de pruebas de cada operación. No eliminar avisos ni operaciones para ocultar estados inciertos.

La deduplicación de encolado no garantiza entrega SMTP exactamente una vez. Las transacciones Oracle legacy tampoco garantizan intercambio atómico. La prueba SQL simple de reserva/encolado/rollback está aprobada; bloqueo concurrente y compactación de `smallint` siguen pendientes en ambiente.
