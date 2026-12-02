# Cambio de horario en la edición de espacios

**Fecha:** 2026-11-20. **Estado:** propuesta para revisión. Esta ampliación se diseña sobre la [especificación funcional](./especificacion-funcional.md), el [contrato vigente](./contrato-tecnico-propuesto.md) y la [edición manual de sesiones](./plan-asignacion-manual-sesiones.md). Las reglas de esta página se clasifican como requisitos solicitados, decisiones propuestas y pendientes.

## Contexto funcional para cambios futuros

**Aclaración del usuario, 2026-11-20:** la edición habitual de un grupo parte de sus sesiones existentes y, en la mayoría de los casos, conserva sus días y horarios. Por eso suele existir una correspondencia entre las sesiones originales y las propuestas.

En ocasiones es necesario cambiar horarios o agregar y quitar sesiones. Esta capacidad atiende esos casos menos frecuentes: la correspondencia puede ser distinta o no existir. Por ejemplo, una sesión nueva no tiene sesión ni espacio actuales; una sesión eliminada puede no tener una contraparte propuesta.

Al diseñar o modificar el código, no asumir que siempre existe una relación uno a uno entre sesiones originales y propuestas. Presentar los datos originales y los propuestos según corresponda y conservar la posibilidad de realizar cambios de horario, altas y bajas sin imponer equivalencias artificiales. La coincidencia exacta sigue siendo necesaria para las operaciones de intercambio descritas en CH-03.

## Requisitos solicitados

| ID | Requisito |
| --- | --- |
| CH-01 | Solo administradores pueden cambiar el día, la hora de inicio o la hora de fin de una sesión de un grupo existente. El cambio de espacio a horario fijo sigue disponible según los permisos vigentes. |
| CH-02 | Un administrador puede mover una sesión a un espacio libre en el nuevo horario. |
| CH-03 | Un intercambio mueve únicamente los salones de sesiones que coinciden exactamente en día, hora de inicio y hora de fin. Cada grupo conserva su horario. |
| CH-04 | En **Otros**, debajo de **Asignación manual**, se agrega la casilla **Cambio de horario**. Encendida, agrega la columna **Horario propuesto** en la posición marcada con “H”, entre **Espacio propuesto** y **Disponibilidad y ocupación**. Se reduce el ancho de **Espacio propuesto** para dar cabida al nuevo control. |
| CH-05 | El selector ofrece una cuadrícula semanal de lunes a sábado basada en la plantilla institucional. Si están marcadas dos sesiones que forman una pareja inequívoca, abrir cualquiera muestra ambos bloques actuales y elegir una pareja nueva selecciona ambos destinos. Si solo se marca una sesión, solo se cambia esa sesión. `S1` y `S2` son independientes. |
| CH-06 | El selector ofrece **Captura libre** para sesiones con inicio, fin o duración fuera de plantilla, incluidas las que abarcan varios bloques. En una sola acción se pueden elegir varios días y un intervalo común, por ejemplo **Lunes y martes de 09:00 a 12:00**. |
| CH-07 | Los horarios nuevos no pueden empalmarse con sesiones que se conservan en el grupo. Al detectar un empalme, el administrador puede **Dividir la sesión nueva**, **Sobrescribir la sesión existente** o **Cancelar la sesión nueva**. |
| CH-08 | El editor muestra el horario **actual** y el **propuesto** como vistas previas emergentes sobre dos iconos de ojo. Se reutiliza `PlantillaComponent` para presentar ambos horarios. |
| CH-09 | Un administrador puede guardar el grupo editado en un salón ocupado por otro grupo durante parte o todo el intervalo, previa advertencia y confirmación explícita. El otro grupo conserva su horario y salón. La resolución posterior del empalme queda a cargo de Administración. |
| CH-10 | Si el horario propuesto se empalma con otra clase de docentes o alumnos del grupo, se advierte a Administración antes de guardar. El empalme de personas por sí solo permite continuar con el guardado. |
| CH-11 | Se reporta por el flujo vigente de correo todo cambio confirmado de espacio, de horario o de ambos. El aviso muestra los datos anteriores y nuevos, de modo que se distinga qué cambió. |

## Flujo y selector propuestos

1. **Activar el modo.** La casilla inicia apagada y solo aparece para Administración. Se propone que funcione de forma independiente de **Asignación manual**. Así, un administrador puede buscar espacios por catálogo o capturar un espacio concreto y comprobar su ocupación. Al activar el modo, cada fila muestra su horario actual como punto de partida. Las filas sin edición conservan ese horario.
2. **Elegir nuevo horario.** La celda muestra día, inicio y fin y abre un selector con dos opciones, **Plantilla** y **Captura libre**. En **Plantilla**, las columnas son días y las filas son tramos de hora. Cada botón de bloque muestra su clave vigente. En **Captura libre**, se muestran casillas de día y un solo par de campos **Hora inicial** y **Hora final**. La etiqueta accesible de cada bloque incluye clave, día, inicio y fin. Se distinguen horario actual, propuesta, sugerencia y disponibilidad con texto o icono además de color. Se puede operar con teclado, cancelar sin editar y volver al control que abrió el selector.
3. **Seleccionar la pareja.** Si están marcadas `A1/A2`, abrir cualquiera enciende ambos bloques; elegir `B1` o `B2` enciende la pareja `B1/B2` y apaga la anterior. La correspondencia debe ser inequívoca en el catálogo. Si solo está marcada una sesión, se selecciona y modifica solo un bloque. `S1` y `S2` son independientes. La captura libre y los bloques sin contraparte cambian la sesión abierta, sin exigir desmarcar la otra. Las demás filas conservan su valor; esta pareja no identifica a un grupo ocupante.
4. **Buscar y revisar.** El editor pide resolver cualquier empalme interno antes de buscar disponibilidad. Una vez resuelto, la disponibilidad se calcula con el salón y el intervalo resultantes por fila. En **Cambio de horario**, la consulta distingue **Libre**, **Empalme con otro grupo** y los impedimentos de las demás reglas. El modo **Espacios libres** sigue mostrando solo destinos libres. Al elegir explícitamente un salón ocupado, su estado y la advertencia quedan visibles. Si cambia un horario, salón o selección que afecta la propuesta, se invalidan sus resultados y confirmaciones. Si se apaga el modo con horarios pendientes, se propone avisar y pedir confirmación para descartarlos.
5. **Guardar.** Se muestra un resumen del espacio y horario anteriores y propuestos. Si docentes o alumnos tienen otra clase en el nuevo tramo, el resumen advierte de la coincidencia y su posible efecto, como tener dos clases al mismo tiempo. Si el salón quedará compartido, se identifican los grupos, el salón y el intervalo de coincidencia y se ofrece **Guardar con empalme**. El resultado informa si el cambio quedó guardado con un empalme de salón pendiente de resolver.

Ejemplo de captura con dos sesiones, antes de consultar ocupaciones:

| Sesión actual | Espacio propuesto | Horario propuesto | Disponibilidad y ocupación |
| --- | --- | --- | --- |
| `A1` · Lu 07:00–09:00 | A-302 | `B1` · Ma 07:00–09:00 | Por verificar |
| `A2` · Ju 07:00–09:00 | A-302 | `B2` · Vi 07:00–09:00 · sugerido | Por verificar |

### Captura libre de uno o varios días

1. Abrir la captura para una sesión marcada. El selector muestra la sesión que se va a sustituir y ofrece los días de lunes a sábado; las demás sesiones conservan sus propuestas.
2. Marcar los días y capturar las horas una sola vez. Se requiere al menos un día y un fin posterior al inicio dentro del mismo día. Se respetan los minutos elegidos y se permite que el intervalo atraviese varios bloques institucionales.
3. Pulsar **Aplicar horario** para preparar la propuesta. Sin empalmes internos, **Lunes**, **Martes**, **09:00** y **12:00** producen dos sesiones continuas de tres horas, una por día. Cada sesión resultante conserva su propio **Espacio propuesto** editable. La disponibilidad empieza en **Por verificar** hasta consultar cada día y todo su intervalo.
4. Revisar las sesiones anteriores y propuestas juntas. Si cambia el número de días, la vista previa identifica expresamente las sesiones que se agregan o retiran del conjunto seleccionado. Las demás filas se conservan. Se aplica el conjunto en una sola acción del selector y no se persiste hasta **Guardar**. La sugerencia de la sesión compañera solo se usa en **Plantilla**.

**Fuente de bloques:** reutilizar el catálogo institucional que consulta `Plantillas` en Back. La cuadrícula `getCuadricula()` de Front sirve como referencia de presentación. Verificar que claves, familias, días y minutos coincidan antes de usar el catálogo como fuente del selector. `identificarPlantilla` cuenta con heurísticas por aproximación y actualmente reduce las horas a enteros. Para esta ampliación, una sesión solo se asocia a una plantilla cuando existe coincidencia exacta y única. La captura libre siempre conserva los días y las horas introducidos. En pantallas estrechas el espacio y el horario propuestos deben seguir accesibles, aunque se apilen.

### Resolución de empalmes dentro del grupo

Al aplicar un horario, el editor compara cada sesión propuesta con el borrador del grupo para ese día, incluso si sus salones son distintos. Excluye únicamente las sesiones que la captura sustituirá de forma explícita. Las demás sesiones, incluidas las propuestas que siguen en el borrador, ocupan su tramo. Dos intervalos que solo coinciden en el límite son compatibles.

El editor muestra la sesión nueva y todas las sesiones que se empalman con ella, con día, horas y salón. Para cada sesión nueva en conflicto muestra qué quedaría al elegir una de estas opciones:

| Acción | Resultado propuesto |
| --- | --- |
| **Dividir la sesión nueva** | Resta del intervalo nuevo todos los tramos ya ocupados y conserva solo los fragmentos libres, con sus minutos exactos y el espacio propuesto. Las sesiones existentes se conservan completas. Si queda un único fragmento, se recorta a ese tramo. Si no queda ninguno, la opción aparece deshabilitada con el motivo. |
| **Sobrescribir la sesión existente** | Reemplaza íntegramente las sesiones en conflicto que el administrador confirme en la vista previa. Si hay varias, se identifican todas y se indica cuáles se retirarían. La sesión nueva conserva su intervalo completo. |
| **Cancelar la sesión nueva** | Descarta únicamente esa sesión nueva y conserva el estado anterior de las filas afectadas por ese intento, incluidas las sesiones que esa fila pretendía sustituir. En una captura de varios días, las propuestas de los otros días siguen disponibles. |

Por ejemplo, si el lunes ya existe `10:00–11:00` en `A-101` y se propone `09:00–12:00` en `B-201`, **Dividir** conserva `10:00–11:00` en `A-101` y agrega `09:00–10:00` y `11:00–12:00` en `B-201`. **Sobrescribir** deja `09:00–12:00` en `B-201` y retira la sesión de `A-101`. **Cancelar** deja únicamente la sesión existente. Si se solicitan lunes y martes, resolver el lunes no modifica el martes.

Tras cada decisión se recalcula el borrador, se vuelve a comprobar que no haya empalmes internos y se invalida la disponibilidad anterior de las filas afectadas. Estas acciones resuelven solo empalmes entre sesiones del grupo editado. La disponibilidad del salón frente a otros grupos y reservas se comprueba después. Los empalmes internos pendientes impiden **Buscar** y **Guardar**.

### Vistas previas del horario

Con **Cambio de horario** activo, colocar los dos ojos arriba a la derecha de la franja **Sesiones y opciones de cambio de espacio**, juntos y en orden **Horario actual**, **Horario propuesto**. Ambos muestran el horario semanal completo, por lo que no se repiten por renglón. Usar etiquetas breves junto a los iconos y permitir que pasen a una segunda línea en pantallas estrechas.

- **Horario actual** abre el horario guardado con el que se inició la edición. Conserva sus horas y espacios mientras se modifica el borrador.
- **Horario propuesto** muestra el resultado completo del borrador, incluidas las sesiones conservadas y los fragmentos resultantes de una división. Si la resolución está pendiente, muestra el tramo en conflicto como provisional. La vista previa indica si falta verificar disponibilidad.
- Cada botón muestra su cuadrícula en un tooltip al pasar el puntero o recibir foco. El clic o toque permite fijarla y volver a cerrarla. `Esc` cierra la vista y deja el foco en su botón. Solo se muestra una a la vez. Las cuadrículas son de solo lectura.

Reutilizar `src/app/components/table/plantilla/plantilla.component.ts` de Front, correspondiente al [componente de referencia](../../../.work/configuracion-copiar/verificacion/src/app/components/table/plantilla/plantilla.component.ts). Hoy `PlantillaComponent` recibe un `Grupo` y abre `PlantillaDetalleComponent`, que ya renderiza `plantilla-horarios`. Agregar una presentación opcional de ojo con vista emergente que reutilice esa cuadrícula y mantenga el disparador actual por letra para los demás usos. Para el horario propuesto, pasar una copia del grupo con sus sesiones resultantes. Verificar que la cuadrícula muestre intervalos con minutos, tramos largos y todos los días admitidos por la captura.

## Cambio de horario e intercambio de salones

| Caso | Regla para la primera entrega |
| --- | --- |
| Espacio libre | Sustituir las sesiones seleccionadas por las propuestas. La captura libre puede producir un número distinto de sesiones, visible antes de guardar. Se puede conservar el mismo salón cuando esté libre en el horario nuevo. La validación considera la agenda final del grupo, sus sesiones fijas y terceros. |
| Empalme entre grupos al cambiar horario | Administración puede guardar en un salón ocupado tras confirmar la advertencia. El grupo editado recibe su nuevo horario y salón. El grupo ocupante no se mueve. El resultado señala el empalme que queda pendiente para resolver en otra edición. |
| Intercambio de salones a horario fijo | Emparejar sesiones solo cuando coinciden exactamente el día, inicio y fin. Cada sesión conserva su horario y recibe el salón de su contraparte. Se mantienen las reglas vigentes de selección completa o parcial para opciones elegibles. Una coincidencia parcial de las horas se presenta como ocupación y no permite trasladar al grupo ocupante mediante un intercambio. |

Si `G1` y `G2` tienen clase el lunes de `09:00` a `10:00`, pueden intercambiar salones si cumplen las demás reglas. Si `G2` termina a `10:30`, esa opción ya no califica como intercambio. Por ejemplo, si `G1` se mueve al salón de `G2` el lunes de `09:00` a `10:00` y `G2` lo ocupa de `09:30` a `10:30`, la advertencia muestra el empalme de `09:30` a `10:00`. Si Administración confirma, `G2` sigue en su sesión original y ambos grupos ocupan el salón durante ese tramo.

Al implementar esta revisión, la regla de coincidencia exacta también se aplicará a la asignación manual. El [plan anterior](./plan-asignacion-manual-sesiones.md) documenta que hoy una coincidencia incompatible confirmada puede trasladar una sesión ocupante. Con la regla nueva, ese caso queda como ocupación confirmable por Administración y la sesión ocupante conserva su salón.

La confirmación administrativa cubre la ocupación concreta del salón por otros grupos. Los empalmes de docentes y alumnos son advertencias informativas. Se indica el día, el tramo y si afecta a docentes, alumnos o ambos, con el grupo en conflicto cuando se conozca. El Back sigue comprobando duplicados, empalmes internos, permisos, revisiones, PB y capacidad. Para el ajuste de cupos se consideran todos los espacios finales del grupo que cambia de salón.

## Contrato de trabajo propuesto

| Parte | Responsabilidad |
| --- | --- |
| Catálogo | Entregar las plantillas seleccionables con clave, familia o relación explícita, día y horas de inicio y fin. Normalizar a `HH:mm` para el contrato. Si el catálogo no tiene una relación verificable, omitir la sugerencia automática para ese caso. |
| Búsqueda | Ampliar `EdicionSesionesEspaciosInput` con `cambiosHorario: [CambioHorarioSesionesInput!]` opcional. Cada entrada identifica las `asignacionesOrigen: [ID!]!` afectadas, la `asignacionBase: ID!` de donde proviene el espacio y las `sesionesPropuestas: [HorarioPropuestoSesionInput!]!`. La `asignacionConservada: ID` o `asignacionesConservadas: [ID!]` opcionales permiten conservar sesiones cuando se cancelan días y se mantienen propuestas para otros días; todas deben pertenecer a las asignaciones originales. Cada sesión propuesta lleva `sesionPropuestaId: ID!` temporal y único en la solicitud, `numDiaSemana: Int!`, `horaInicio: String!` y `horaFin: String!` en `HH:mm`. Si se captura el salón, `destinos` lo vincula al ID temporal. Front convierte una captura de varios días en una sesión propuesta por día. Back valida cada intervalo y el conjunto completo, incluidas listas vacías, IDs repetidos y días fuera de alcance. Omitir `cambiosHorario` o enviarlo como `null` o `[]` conserva el horario fijo. |
| Plantilla y persistencia de horas libres | Back conserva los intervalos exactos del borrador resuelto. Solo asigna una plantilla institucional por coincidencia exacta y única. Para el resto, propone reutilizar el indicador `99` del flujo actual, sujeto a comprobar en Oracle y MSSQL que se conserven día, minutos y duración al guardar y releer. Una sesión larga solo se divide cuando el usuario elige **Dividir la sesión nueva** por un empalme. Cada fragmento se guarda con su intervalo real. |
| Empalmes internos | Las divisiones se representan como varios intervalos propuestos. Las sobrescrituras incluyen las identidades de las sesiones existentes que se retiran de forma explícita. Las cancelaciones se resuelven en el borrador. Back valida los intervalos resultantes y comprueba revisiones e identidades de las sesiones afectadas al buscar y guardar. Si detecta un empalme, devuelve día, horas y las sesiones en conflicto. Si la sesión existente cambió, devuelve conflicto de revisión y exige volver a resolver sobre el estado actualizado. |
| Empalmes de docentes y alumnos | Consultar sus otras clases para el horario final propuesto y presentar las coincidencias antes de guardar. Back devuelve el tipo, el día, el intervalo, el otro grupo y, para alumnos, su expediente cuando esté disponible. Front agrupa los días del mismo alumno, grupo e intervalo y enlaza la ficha del alumno y la búsqueda del grupo. Estas advertencias son informativas para Administración y no requieren una confirmación adicional. |
| Resultado de búsqueda | Extender las opciones con el horario efectivo y el detalle de ocupación por día, salón e intervalo. Definir el aviso confirmable de empalme entre grupos con las referencias de todos los ocupantes y el tramo exacto de cada coincidencia. Reservar las propuestas de intercambio para pares de sesiones con día, inicio y fin idénticos. Conservar la identidad opaca, la vigencia y la paginación existentes. |
| Guardado | Reutilizar `aplicarCambioEspaciosGrupo`, la propuesta vigente y la clave de idempotencia. Back comprueba rol, permisos, revisiones, ocupaciones y reglas de horario. Vincular la confirmación a la sesión, salón e intervalos propuestos y a las ocupaciones observadas. Si cambia un ocupante o la coincidencia, volver a mostrar la advertencia observada y exigir confirmación vigente para los empalmes que permanezcan. Una mutación directa de `grupoOrigen.horarios` no puede ampliar la propuesta. |
| Persistencia | Para un cambio de horario con empalme, guardar y releer únicamente el grupo editado. Registrar el horario anterior, el nuevo y la confirmación de ocupación en la bitácora de la operación. Verificar en Oracle y MSSQL que se pueda conservar la ocupación simultánea de ambos grupos sin desplazar al ocupante. Para los intercambios a horario fijo se conservan los snapshots de los grupos afectados y la respuesta parcial del flujo legacy. |
| Correo | Reutilizar el [flujo vigente de notificaciones](./envio-correos.md), incluida su elegibilidad, destinatarios, motivo y decisión de envío. Detectar cualquier diferencia confirmada en salón, día, inicio, fin o conjunto de sesiones. El correo muestra salón y horario anteriores y nuevos. Si cambian el salón y el horario juntos, se reportan en el mismo aviso. Encolar solo para grupos con un cambio confirmado y conservar la deduplicación por operación. |
| Vista | Invalidar o actualizar cachés y vistas con los horarios devueltos, incluidos **Grupos por profesor** y **Horario del alumno**. |

El campo opcional mantiene compatibles a los clientes que solo cambian espacio. Los nombres del SDL y códigos de error se acuerdan al cerrar el contrato y se verifican juntos en Back y Front. El contrato propuesto no requiere exponer datos individuales de inscritos para decidir un intercambio.

## Criterios de aceptación

| ID | Dado y cuando | Entonces |
| --- | --- | --- |
| A01 | Enlace u otro perfil sin rol administrativo abre el editor o envía una búsqueda o guardado con horas nuevas. | No ve el control. El Back rechaza el intento de horario y no escribe. El flujo autorizado a horario fijo sigue funcionando. |
| A02 | Administración activa la casilla y elige `B1` para una sesión con compañera `A2` inequívoca. | Aparece **Horario propuesto**. Se sugiere `B2` sin sobrescribir una captura previa. Con pareja ausente o ambigua, el administrador elige explícitamente. |
| A03 | Una sesión se mueve a un tramo libre, incluso conservando el salón. | La búsqueda usa la nueva franja, Guardar persiste día y horas, el horario original queda libre y las sesiones no seleccionadas se conservan. |
| A04 | Dos sesiones coinciden en día, inicio y fin y los grupos cumplen las demás reglas de intercambio. | El resumen muestra los cambios de salón de ambos grupos. Sus horarios se conservan y las vistas se refrescan al confirmar. Una diferencia de día, inicio o fin impide el intercambio. |
| A05 | Hay un empalme interno sin resolver, una sesión repetida o un pareo ambiguo para un intercambio. | La opción no se ofrece como válida o Back la rechaza con un motivo accionable. No se escribe. Probar además intervalos contiguos y horas con minutos. |
| A06 | Cambia la ocupación, la revisión de un grupo o un horario elegido después de buscar. | La propuesta anterior deja de ser aplicable, se conservan los datos que se puedan reutilizar y se pide verificar de nuevo antes de guardar. |
| A07 | El primer grupo se confirma y el segundo falla, o se pierde la respuesta. | Se muestra el estado verificable de cada grupo. La consulta o el reenvío con la misma clave no duplica escrituras, bitácora ni correos. |
| A08 | Se usa el selector con teclado y pantalla estrecha y se alterna el modo. | Se identifican día, tramo, sugerencia y estado de ocupación; el foco vuelve a la celda; al desactivar no quedan horarios ocultos en el guardado. |
| A09 | Se usa el flujo actual de espacios a horario fijo, altas/bajas o intercambio manual de salones. | Las altas y bajas conservan su flujo. Los intercambios manuales solo mueven sesiones que coinciden en día, inicio y fin, también al seleccionar un subconjunto permitido de sesiones. Una ocupación incompatible no mueve por sí sola al otro grupo. |
| A10 | Administración marca lunes y martes, captura de `09:00` a `12:00` y aplica el horario una sola vez. | La vista previa muestra exactamente `Lu 09:00–12:00` y `Ma 09:00–12:00`; la disponibilidad se evalúa por día y las sesiones se guardan con esos intervalos cuando ambos destinos son libres. |
| A11 | Se captura de `09:15` a `12:40` y existe ocupación únicamente de `12:15` a `12:30` en uno de los días. | La consulta identifica ese día y conflicto, aunque aparezca en el último bloque. No se redondean las horas ni se recorta la duración. Si los espacios están libres, las horas se conservan al guardar y releer. |
| A12 | No se seleccionan días, el fin es igual o anterior al inicio, o se cancela la captura. | No se aplica la selección. Los valores inválidos tienen un mensaje junto al control correspondiente. Cancelar conserva la propuesta anterior. |
| A13 | Se aplica una captura de dos días a una sola sesión, o de un día a dos sesiones, en el flujo de espacio libre. | La vista previa muestra los cambios de cantidad y las filas originales que se sustituyen. Guardar aplica el conjunto validado y conserva las sesiones ajenas a la selección. |
| A14 | El lunes existe `10:00–11:00` y se agrega `09:00–12:00` en otro salón. El administrador elige **Dividir la sesión nueva**. | Se conserva la sesión existente y se proponen `09:00–10:00` y `11:00–12:00`. Con varios empalmes se descuentan todos. Con ocupación total, dividir no está disponible. |
| A15 | En el mismo conflicto el administrador elige **Sobrescribir la sesión existente** o **Cancelar la sesión nueva**. | Sobrescribir muestra y retira las sesiones confirmadas del borrador. Cancelar conserva el estado previo de la sesión afectada. En ambos casos, las filas ajenas al conflicto se conservan y no hay escritura hasta Guardar. |
| A16 | Se intenta guardar un borrador con empalme interno o una sobrescritura cuya sesión existente cambió desde la búsqueda. | Back rechaza el intento antes de escribir. El editor muestra las sesiones en conflicto o solicita revisar el horario actualizado, según corresponda. |
| A17 | Con **Cambio de horario** activo, se abren los ojos usando puntero, teclado o toque antes y después de resolver un empalme. | El ojo actual conserva el horario guardado y el propuesto refleja el borrador completo, con cambios de salón, minutos y fragmentos. Las vistas se distinguen por etiqueta, se cierran con `Esc` y siguen accesibles en pantallas estrechas. Los usos existentes de `PlantillaComponent` siguen abriendo el detalle por letra. |
| A18 | Administración elige un salón ocupado por otro grupo y confirma **Guardar con empalme**. | La advertencia muestra salón, grupos, día e intervalo de coincidencia. Solo se guarda el grupo editado y queda visible el empalme pendiente. Si se cancela la advertencia, no se escribe. |
| A19 | Se intenta guardar un empalme entre grupos sin confirmación vigente, con un ocupante distinto al que se confirmó o desde un perfil no administrativo. | Back no escribe. Pide confirmar las ocupaciones actualizadas cuando corresponda y deniega la excepción a perfiles no administrativos. |
| A20 | El horario propuesto coincide con otra clase de un docente, de uno o varios alumnos, o de ambos. | Administración ve la advertencia y el tramo de coincidencia antes de guardar. Si las otras reglas permiten el guardado, puede continuar. Probar cada tipo de coincidencia por separado y junto con un empalme de salón. |
| A21 | Una operación elegible con correo solicitado confirma un cambio solo de espacio, solo de horario o de ambos. | En los tres casos se genera el aviso vigente con los datos anteriores y nuevos. Un cambio combinado queda en un solo aviso por grupo y destinatario. Un grupo sin cambios efectivos o sin resultado confirmado no genera correo. |

## Secuencia de implementación

1. **Cerrar el contrato.** Revisar el catálogo real y la fuente de horarios de docentes y alumnos. Cerrar el SDL, la matriz de errores y ejemplos de solicitud y respuesta para cambio libre, empalme confirmado e intercambio a horario fijo.
2. **Back y Front, cambio de horario.** Incorporar autorización, normalización exacta, resolución de empalmes internos, consulta de disponibilidad, advertencias de docentes y alumnos y confirmación administrativa de ocupación por otros grupos. Construir la casilla, la columna, las vistas de ojo y el selector de plantilla y captura libre. Extender el correo para cubrir cambios de horario y verificar que el guardado con empalme solo afecte al grupo editado.
3. **Back y Front, intercambio a horario fijo.** Exigir coincidencia exacta en la búsqueda, las propuestas manuales y el guardado. Comprobar que una ocupación incompatible se muestre sin generar traslados del ocupante. Probar el intercambio válido y su recuperación legacy.
4. **Verificación por origen.** Ejecutar compilación y pruebas focalizadas de ambos repositorios. En ambiente de prueba ejecutar guardados y relecturas en Oracle y MSSQL para espacio libre, empalme confirmado, rechazo por ocupación modificada e intercambio a horario fijo. Comprobar que ambos grupos permanezcan en el salón en el caso de empalme y simular una falla entre escrituras en el intercambio. Medir búsqueda, escritura y confirmación por separado. Publicar primero Back, después Front, y documentar resultados y límites por origen.

No se ejecutaron cambios de aplicación ni pruebas de guardado en esta etapa de planeación.
