# Plan: asignación manual y edición de sesiones

**Estado:** alcance aprobado e implementado en Front/Back el 2026-10-15. Compilaciones, lint, 20 escenarios nuevos del Back y 21 pruebas del Front correctos; recorrido con bases de datos pendiente.

## Objetivo

Permitir que administradores capturen espacios manualmente, consulten su ocupación y preparen altas o bajas de sesiones dentro del editor de espacios. Los cambios permanecen pendientes hasta presionar **Guardar**.

## Comportamiento acordado

### Asignación manual

- Agregar la casilla **Asignación manual**, apagada por defecto, en “Otros”, debajo de **Asignar PB a este grupo**.
- Al activarla, presentar como campos de texto los destinos de las sesiones seleccionadas, en lugar de “No se moverá”. Se sugiere un componente tipo dropdown de captura con el catálogo de espacios precargados.
- Al capturar un espacio, copiarlo a los campos que estén vacíos; conservar los campos que ya tengan valor. Los valores serán convertidos a upper-case.
- Al buscar, consultar y mostrar la ocupación del espacio propuesto para cada sesión.
- Marcar **Parcial** en amarillo cuando el grupo que ocupa el destino tenga más sesiones que las seleccionadas para el movimiento. Este caso permite un intercambio parcial (“chimbirineado”). Hay que mostrar la ocupación completa del grupo destino.
- Marcar **Incompatible** en rojo cuando la sesión ocupante no coincida en hora de inicio o fin. De igual manera hay que mostrar la ocupación completa.
- Desactivar el clic sobre el renglón de resultados para que no cambie la selección de la propuesta.
- Informar cuando la clave capturada no exista.

### Empalmes y permisos

- El mensaje de empalme debe explicar claramente que el espacio está ocupado e identificar el espacio y los datos del conflicto disponibles (grupo, día y horario). No repetir el nombre del espacio como en el mensaje actual.
- El empalme se presenta como advertencia confirmable; no debe impedir que un administrador continúe con el guardado.
- **Incompatible** también se presenta como advertencia confirmable que el administrador puede aceptar.
- Back vuelve a consultar y validar la ocupación al guardar. La búsqueda no garantiza que la disponibilidad siga igual.
- Tomar en cuenta cuando una sesión del origen abarca dos o más sesiones en el destino.

### Alta y baja de sesiones

- Agregar un botón flotante **“+”** en la tabla para capturar una sesión nueva. Solo administradores pueden agregar sesiones.
- La clave inicial del espacio de una sesión nueva es `POR ASIGNAR`.
- `POR ASIGNAR` es un destino provisional. La sesión nueva se puede marcar o desmarcar y admite asignación manual del catálogo o búsqueda automática, con espacio común o distinto según la configuración. No genera advertencias de mezcla de tipos por carecer de un espacio físico. Desmarcarla excluye su búsqueda de espacio; el alta permanece pendiente y se guardará con `POR ASIGNAR`.
- Capturar día, hora de inicio y hora de fin. La plantilla se deduce y no se captura.
- Solo administradores pueden marcar sesiones para baja. El bote alterna la marca y el renglón permanece visible hasta confirmar el guardado.
- La baja no se persiste al pulsar el bote: solo se hace efectiva al presionar **Guardar**. No hace falta una acción de deshacer antes de ese guardado.

## Plan de trabajo

1. **Cerrar el modelo funcional:** definir los datos obligatorios para una sesión nueva y el alcance por rol para altas y bajas. Confirmado: día y horas; solo administradores.
2. **Diseñar el contrato de búsqueda:** incluir destinos escritos, estado de ocupación y detalle suficiente para distinguir disponibilidad, empalme, parcial e incompatible.
3. **Diseñar el contrato de guardado:** representar altas, cambios de espacio y sesiones omitidas por baja; validar espacios y revalidar conflictos antes de persistir.
4. **Implementar Front y Back:** controles, estados visuales y mensajes en Front; consulta, autorización, validación, materialización del grupo y guardado en Back.
5. **Validar y documentar:** cubrir altas, bajas confirmadas, cancelación de confirmación, claves inexistentes, cada estado de ocupación, empalmes administrativos, conflictos entre búsqueda y guardado, y resultado parcial de escrituras legacy.

## Impacto en el contrato existente

El contrato actual identifica sesiones existentes y modela los intercambios como completos y recíprocos. La propuesta incorpora sesiones nuevas/eliminadas y permite intercambios parciales. Por tanto, no basta con cambiar la presentación: hay que ampliar identidad, búsqueda, snapshots de guardado, validación, auditoría y notificación de grupos afectados.

El guardado actual usa snapshots completos y la ruta legacy puede producir resultados parciales entre grupos. Antes de implementar el intercambio parcial se debe especificar cómo construir y verificar los snapshots de ambos grupos, y cómo informar una falla después de guardar solo una parte.

## Contrato de trabajo acordado

- La búsqueda acepta destinos manuales por sesión y altas con ID temporal, día y horas. `POR ASIGNAR` es el espacio inicial; Back deduce la plantilla.
- Los estados de ocupación distinguen `LIBRE`, `INTERCAMBIO`, `PARCIAL`, `INCOMPATIBLE` y `EMPALME`; el resultado incluye espacio, grupo, día y horario del conflicto cuando estén disponibles.
- El guardado acepta los mismos destinos y altas, además de los IDs canónicos de sesiones existentes que sigan marcadas para baja. Una sesión nueva marcada queda fuera de las altas.
- Back verifica permisos de administrador, existencia del espacio y ocupación/revisión actuales al guardar. `INCOMPATIBLE` y `EMPALME` son advertencias confirmables; el administrador puede continuar.
- Un intercambio parcial actualiza solo las sesiones emparejadas de la contraparte y conserva las demás. Capacidad, cupos, notificación y bitácora siguen aplicando a cada grupo afectado.

La plantilla para día y horas fuera del catálogo deducible, y el manejo de fallos parciales al guardar altas/bajas junto con intercambios, requieren tratamiento explícito durante la implementación.

## Resoluciones de implementacion (2026-10-15)

- Se usa `AutoComplete` de PrimeNG con catalogo precargado, filtro por clave y captura libre, conversion a mayusculas y copia a campos vacios al seleccionar o terminar la captura. Los campos con valor se conservan. El dia de una nueva sesion se elige con `Select` de PrimeNG.
- Se reutiliza la deduccion existente de plantillas del Back. Si devuelve `99`, se conservan dia y horas y se requiere confirmacion administrativa antes de persistir.
- Cada sesion ocupante se traslada completa al espacio anterior del origen, conservando su dia y horario; una sesion origen puede emparejar varias sesiones destino. Las demas sesiones de cada contraparte se conservan.
- Si una sesion contraparte abarca varias sesiones origen con espacios anteriores distintos, se usa el primer traslado de la propuesta. Se marca como incompatible y la confirmacion describe el destino concreto de esa sesion completa.
- Las reservas que no corresponden a un grupo se conservan y su empalme es confirmable por administrador.
- Guardar puede preparar las altas/bajas aunque no se haya pulsado Buscar: conserva las sesiones existentes y usa `POR ASIGNAR` en las nuevas, o los destinos ya elegidos. Las capturas manuales se consultan antes de permitir el guardado.
- Se mantienen snapshots completos por grupo, auditoria de altas/bajas/movimientos, control durable, revision y respuesta parcial. No hay compensacion automatica de escrituras legacy.

Evidencia y limites: [handoff de implementacion](./handoff-asignacion-manual-sesiones.md).
