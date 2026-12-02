# Motivos y notificaciones para cambios de espacio

## Resumen

Reutilizar `NotificacionesMotivos`, `Notificaciones` y las plantillas actuales. Incorporar confirmación previa al guardado y recuperación durable del encolado, sin repetir cambios de espacio.

Implementado en Front/Back el 2026-10-13; migración MSSQL aplicada en la conexión actual del Back y consultas compatibles con SQL 110. Pruebas integradas de editor/SMTP pendientes. Ver [handoff](./handoff-envio-correos.md) y [plan de pruebas](./plan-pruebas-envio-correos.md).

El correo solo aplica a grupos de **origen Oracle y periodo corriente**, obtenido mediante `Catalogos.getPeriodoCorriente()`. La terminación `R` no será una condición de autorización. MSSQL y los periodos anteriores o futuros podrán guardar espacios sin generar correo. Como excepción temporal para pruebas, se permitirá enviar correos de prueba para el periodo `O2023` del origen Oracle. Esta excepción se eliminará cuando las pruebas se den por buenas.

## Comportamiento acordado

- Para operaciones elegibles, mostrar antes del guardado un diálogo con envío activado por defecto, selección o captura de motivo y acciones **Guardar**, **Guardar sin correo** y **Cancelar**.
- Mostrar exclusivamente motivos con `Notificacion = 'Cambio de Salón'`.
- Presentar los tres motivos más recientes primero y el resto alfabéticamente, sin duplicados. Separar el texto del motivo de los indicadores visuales y del ID.
- Exigir un motivo no vacío si se solicita correo.
- Permitir texto libre a cualquier usuario autorizado. Conservarlo en la notificación; añadirlo al catálogo solo si Administrador/DSE marca **Guardar motivo en catálogo**.
- Usar una misma decisión y motivo para todos los grupos efectivamente cambiados. En un intercambio parcial, notificar únicamente grupos cuyo cambio esté confirmado.
- Conservar alumnos inscritos, profesores, plantillas y copia a la asistente administrativa del envío actual.
- Si una notificación permanece pendiente cuando su periodo deja de ser corriente, excluirla de recuperación y envío, conservando la causa. Durante la excepción temporal, `O2023` del origen Oracle solo podrá enviarse en modo de prueba.

### Envíos de prueba y excepción temporal

- Configurar `ENVIAR_CORREOS_PRUEBAS=SI` desde Administración del sistema, con el valor persistido en `dbo.ConfiguracionSiple`. `enviarCorreos` y los demás emisores activos usan `correosEnPruebas()` para forzar `pruebas = true`; un request no puede desactivar esta configuración. Para la migración de otros ambientes, ver [administración del sistema](../administracion-sistema/plan-inicial.md).
- La bandera de prueba se aplica a todos los correos: el emisor los identifica como prueba, los redirige al destinatario de pruebas definido en el emisor, omite CC/CCO y no marca las notificaciones como enviadas. El ciclo general limita a 20 las notificaciones de prueba. La operación durable conserva su modo de pruebas, aunque cambie posteriormente la configuración.
- Corrección del 2026-10-16: las notificaciones durables se seleccionan únicamente cuando el modo del emisor coincide con `CambioEspaciosOperacion.Pruebas`. Se vuelve a comprobar antes de enviar. Un emisor normal omite operaciones de prueba y uno de pruebas omite operaciones normales; la omisión no cambia su estado ni su modo. Así se evita que procesos de entornos distintos consuman los mismos avisos con destinos diferentes. Ver [caso y despliegue pendiente](./handoff-correos-modos-separados.md).
- En modo de prueba, permitir temporalmente el procesamiento y envío para `O2023` del origen Oracle aunque no sea el periodo corriente. La excepción se limita a envíos de prueba y no cambia la elegibilidad normal de cambios de espacio.
- Una vez que las pruebas se den por buenas, retirar la excepción temporal para `O2023`; conservar la regla de periodo corriente. Registrar esa limpieza como criterio de cierre de las pruebas.

## Implementación

### Catálogo y recencia

- Consultar el catálogo desde Back y devolver `id`, `texto`, `orden` y `destacado`. Entregar también elegibilidad del grupo para correo y permiso del actor para agregar motivos.
- Resolver los motivos seleccionados desde BD; no confiar en un texto enviado por Front junto a un ID.
- Actualizar `Orden` una sola vez por operación con correo solicitado y al menos un cambio confirmado, independientemente del número de grupos o destinatarios.
- Para un motivo existente, asignar el máximo global más uno cuando no sea ya el más reciente. Para uno nuevo guardado, insertarlo directamente con ese valor y recuperar su ID.
- Ejecutar altas y actualización de recencia bajo una transacción serializada para evitar carreras. Evitar duplicados del mismo texto y movimiento.
- Como `Orden` es `smallint`, compactar sus valores antes de desbordarlo, conservando el orden relativo y los empates.
- Limitar texto libre a 200 caracteres, sin truncamiento silencioso. Usar consultas parametrizadas e inspeccionar la generación actual de `Id` antes de preparar la migración.

### Contrato y Front

- Añadir a `AplicarCambioEspaciosGrupoRequest` el campo `notificacion` con `enviar`, `motivoId`, `motivoTexto` y `guardarEnCatalogo`.
- Exigir exactamente una fuente de motivo cuando `enviar = true`; validar permisos y elegibilidad nuevamente en Back antes de escribir.
- Mantener el campo opcional durante el despliegue, pero interpretar su ausencia como **sin notificación**. El Front actualizado enviará una decisión explícita.
- Rechazar antes de escribir una solicitud explícita de correo para MSSQL o un periodo no corriente, con mensaje accionable, salvo la excepción temporal de `O2023` Oracle en modo de prueba.
- Conservar la decisión del diálogo mientras se confirman advertencias de PB o cupos. Si cambia el contenido del request, generar otra clave de idempotencia.
- Mostrar `ENCOLADA` como correo pendiente de envío, sin afirmar que ya fue entregado.

### Registro durable y encolado

- Crear en MSSQL un registro auxiliar de operación con actor, clave de idempotencia, huella del request, motivo resuelto, decisión de envío, estados anteriores/propuestos por grupo y resultado.
- Registrar la operación después de las validaciones y confirmaciones, antes de iniciar escrituras legacy. Si falla este registro, no iniciar el cambio.
- Consultar operaciones existentes antes de validar la propuesta temporal: un reintento idéntico devuelve su resultado; la misma clave con otro contenido se rechaza. Impedir ejecución simultánea duplicada.
- Conservar el guardado legacy y registrar qué grupos quedaron confirmados. Tras un reinicio, reconciliar mediante lectura canónica; estados ambiguos quedan para atención manual sin correo automático.
- Extraer el encolado actual a un servicio que utilice el motivo y los estados originales de la operación. Deduplicar destinatarios por grupo y movimiento y limitar a cinco las lecturas concurrentes.
- Añadir una referencia nullable de operación a `Notificaciones` y un índice único filtrado por operación, grupo, expediente y movimiento.
- Insertar notificaciones y marcar el encolado en una misma transacción MSSQL. Registrar destinatarios omitidos por falta de correo.
- Recuperar periódicamente el encolado fallido, sin volver a guardar espacios. Revalidar el periodo corriente antes de recuperar y antes de cada envío, salvo la excepción temporal de `O2023` Oracle en modo de prueba.
- El recuperador corre cada minuto con `DEMONIOS_FUNCIONANDO=SI`, incluso con el envío automático apagado. Una operación en ejecución renueva cada minuto su reserva de quince minutos; un reinicio permite reclamar reservas vencidas sin volver a escribir grupos.
- Al cambiar de periodo, cerrar estos avisos pendientes con causa explícita y excluirlos del emisor. Mantener las reglas de otros avisos legacy.
- Escapar el motivo como texto al incorporarlo al HTML. Mantener las plantillas y la espera actual del emisor.

## Validación y entrega

- Probar Oracle corriente frente a Oracle anterior/futuro y MSSQL; incluir `O2023` Oracle en modo de prueba, confirmar que se rechaza en modo normal y verificar la retirada de la excepción al aprobar las pruebas. Incluir cambio de periodo entre confirmación, encolado y envío.
- Verificar recencia, altas nuevas, empates, concurrencia, desbordamiento de `Orden` y reintentos que no vuelvan a actualizarlo.
- Probar permisos, motivo vacío/inexistente/largo, apóstrofes y HTML.
- Validar guardar sin correo, cancelar, confirmaciones administrativas, intercambio completo y parcial.
- Simular reinicios y fallas de lectura, encolado y SMTP; comprobar que no se repiten cambios ni filas de notificación.
- Ejecutar `tsc --noEmit`, validaciones pertinentes del Back, `npm.cmd run build` en Front y `git diff --check`. Los resultados locales y la prueba SQL con rollback del 2026-10-13 están en el [handoff](./handoff-envio-correos.md). El recorrido integrado y el correo real aún no se han verificado.

Actualizar contrato, especificación técnica y handoff en el orquestador. Desplegar migraciones aditivas, Back y después Front.

Se conserva el riesgo legacy de intercambio parcial. La recuperación evita duplicar el encolado; no garantiza entrega SMTP exactamente una vez.
