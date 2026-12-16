# SIPLE Web | Alta de grupos

## Especificación funcional y traspaso para un agente de implementación

**Corte funcional del 3 de diciembre de 2026.** Los identificadores señalan acuerdos funcionales. Consulta el [seguimiento de implementación](../handoff-implementacion.md) para ver el estado y las pruebas ejecutadas.

### Instrucción para el agente

Cuando Oscar autorice la implementación, agrega el alta de grupos nuevos de extremo a extremo en Front y Back, para MSSQL y Oracle, con los comportamientos de este archivo y criterios de aceptación trazables. Primero contrasta las rutas con las ramas activas del entorno, identifica qué se reutiliza y señala diferencias entre el código y los acuerdos. Si hay una discrepancia funcional, sigue el acuerdo explícito más reciente; si la decisión sigue abierta, consúltala antes de codificar esa rama. No vuelvas a preguntar lo ya confirmado ni paralices partes independientes por una decisión localizada. No habilites un flujo incompleto que incumpla una regla obligatoria.

### Límites, contexto y fuentes

- Repositorios oficiales: `oscarreno/siple-front`, `oscarreno/siple-backTS`, `oscarreno/siple-orquestador`. `oscarreno/siple-old` (C#) solo como referencia histórica de lectura autorizada, nunca como destino de cambios.
- En Orquestador, parte de [Respuestas funcionales](./../respuestas-funcionales.md) y [Síntesis](./../hallazgos-peticiones-y-avances.md). Este archivo recoge aclaraciones posteriores. No conviertas las propuestas del borrador antiguo ni de su copia en Back en requisitos. También lee los archivos contexto-y-preguntas.md y especificacion-borrador.md en ese mismo directorio para mayor contexto.

- Usa la [captura de Agregar Grupos de SIPLE 1](./..//referencias/agregar-grupos-siple-1.png) como referencia de la vista integral, no de sus datos ni de sus valores de muestra.
- Alcance: alta desde «Grupos por materia». No hacer commits, pushes ni despliegues sin autorización explícita.

## 1. Entrada y borrador

- **ENT-01**: El alta se inicia con el botón flotante en «Grupos por materia». Si ya hay una materia seleccionada, se precarga. La pantalla toma también el período y el origen activos.
- **ENT-02**: Pueden crear grupos administradores y enlaces habilitados; CSI no puede. Para enlaces rige la misma ventana de fechas que en Edición de espacios. Si no está abierta, no se abre el formulario y se muestra «No hay fechas abiertas para la creación de grupos». El administrador no está sujeto a esa ventana.
- **ENT-03**: Una sola pantalla reúne materia, clave, cupos, búsqueda por plantillas, ocupación y sesiones asignadas, con accesos a materias adicionales, planes y notas. La referencia visual es «Agregar Grupos» de SIPLE 1; se reutilizan controles y funcionalidad de SIPLE Web.
- **ENT-04**: El formulario abre como borrador, sin registro guardado. Valores iniciales: idioma español, tipo reingreso y liberable sí. No se asigna profesor durante el alta. Las notas empiezan vacías, usan el editor existente y permanecen en el borrador. Cupo general y reingreso 24. Cupo primer ingreso y area complementaria cero.
- **ENT-05**: En MSSQL, «Sin revisar» es el estado inicial. Se puede marcar «Revisado» antes de guardar; el cambio queda en el borrador. Oracle no muestra ese campo.

## 2. Materias y planes

- **MAT-01**: Se puede empezar a capturar sin materia. Para elegirla se reutiliza el selector de Edición de grupos. La primera materia de la lista es la principal por defecto; tanto el enlace como el administrador pueden designar otra de la lista. El enlace solo elige, cambia o agrega materias de su departamento; el administrador no tiene esa restricción.
- **MAT-02**: Si cambia la materia principal, se conservan los planes, cupos, horarios y espacios del borrador, y se recalcula la clave del grupo.
- **MAT-03**: Todas las materias comparten una lista inicial de planes del mismo nivel académico, todos seleccionados por defecto. Se reutilizan las reglas de Edición de grupos: si una secundaria es SP para un plan, queda relacionada con él; si el plan no está definido, se usa -1.
- **MAT-04**: Si las cargas semanales de las materias difieren, el enlace elige libremente la cantidad de horas. Si todas coinciden, rige ESP-05.

## 3. Búsqueda y asignación de horarios y espacios

- **ESP-01**: Se eligen primero los bloques de búsqueda. Con «Par» activo, marcar el lunes de 09:00 a 11:00 de la plantilla D preselecciona el miércoles de 09:00 a 11:00. «Filtrar» muestra los espacios disponibles.
- **ESP-02**: La cuadrícula de ocupación abre vacía. Un clic en un espacio de la lista muestra su ocupación. «Agregar espacio seleccionado» o un doble clic agrega al borrador las sesiones preseleccionadas. Se reutiliza el componente Plantilla de horarios sin añadirle, por ahora, funcionalidad de captura. Si se selecciona un nuevo espacio la cuadrícula sustituye las sesiones.
- **ESP-03**: Con «Par» desactivado, cada sesión se puede buscar y agregar por separado en espacios distintos. En modo plantilla, el enlace debe respetar la pareja cuando agrega dos bloques de plantilla. En modo «Asignación manual», los enlaces y administradores pueden buscar y agregar sesiones con día y horas de inicio y fin propios. Para los enlaces siguen aplicando la carga semanal, la disponibilidad del espacio y las reglas de cupo y accesibilidad.
- **ESP-04**: El enlace puede consultar un espacio ya ocupado, pero no agregarlo. El administrador sí puede asignarlo. Si la ocupación aparece después de elegirlo y antes de guardar, SIPLE avisa y pide confirmar la lectura; el aviso no detiene el guardado.
- **ESP-05**. La carga semanal aplicable es la del catálogo, multiplicada por dos en Verano. Por defecto, las sesiones del Enlace deben cubrirla exactamente. Con [la obligación desactivada](../../administracion-sistema/permisos-creacion-edicion-grupos.md), el Enlace puede confirmar la diferencia y continuar. «Bloqueo» cuenta como espacio válido, pero aporta cero horas. «Videoconferencia» es síncrona y cuenta sus horas exactas. «En línea» es asíncrona y una sola sesión puede cubrir toda la carga. Solo el administrador puede dar de alta con «Por asignar».
- **ESP-06**: «Borrar renglón» elimina solo la sesión elegida, aunque se haya agregado en par. «Limpiar tabla» elimina todos los horarios y espacios seleccionados, sin borrar materia, planes ni notas. No hay intercambio durante el alta porque el grupo todavía no tiene una asignación previa.

## 4. Cupos

- **CUP-01**. Para enlaces, los cupos general y de reingreso se calculan con el menor valor entre 24 y la capacidad de los espacios físicos. Un salón de 30 deja el general en 24 y agregar otro de 18 lo reduce a 18. Con espacios virtuales se parte de 24. Primer ingreso queda en cero. El único cupo editable para enlaces es Complementaria. Su valor se conserva al cambiar las sesiones y se valida contra reingreso. El campo interno de cupo máximo vale 999 y se omite del formulario.
- **CUP-02**: En un grupo de reingreso, primer ingreso y área complementaria abren en cero. En uno de área complementaria, cupo general, reingreso y área complementaria parten del cupo del espacio conforme a las reglas del alta.
- **CUP-03**. Para enlaces y administradores, reingreso y primer ingreso no pueden superar el cupo general. Juntos deben cubrirlo. Área complementaria no puede superar reingreso. El cupo general queda sujeto al máximo.
- **CUP-04**: «Ajustar cupos al espacio» abre marcada y solo el administrador puede desmarcarla. Si está marcada, corrige un cupo que no coincide con la capacidad menor. Si el administrador la desmarca, se conserva el cupo capturado y se informa de la diferencia, sin bloquear el guardado. Ejemplo: cambiar a un salón de 18 conserva el 24 y muestra el aviso.

## 5. Clave del grupo

- **CLA-01**: SIPLE propone la clave a partir de la base de la materia y la letra del horario semanal. Si la clave ya existe, busca el siguiente consecutivo, por ejemplo `EAM0124A2`. Si la materia carece de base, el sistema informa que la propuesta automática no está disponible. El administrador puede editar la clave final en cualquier nivel. El Enlace puede editarla cuando la materia principal es de un nivel distinto a Licenciatura. Al cambiar el horario, SIPLE recalcula la propuesta tanto en MSSQL como en Oracle.
- **CLA-01a**. Si la base de grupo comienza con `ITE`, la generación automática sustituye ese prefijo por la clave del departamento de la materia principal antes de asignar el sufijo y comprobar el consecutivo. Por ejemplo, `ITE3550` se convierte en `ESI3550` para una materia de ESI.
- **CLA-02**: Para determinar el sufijo: Se da prioridad a la primer plantilla de salón cuando la plantilla está completa (A1+A2) para grupos de 2 sesiones o más. Para grupos de una sola sesión se determina la plantilla única que tiene. Para esta regla, "videoconferencia" cuenta como salón. En los demás casos se usa la letra de la plantilla completa, aunque no esté en salón. Sin una plantilla completa, manda la primera sesión de la semana.
- **CLA-03**: Ejemplos acordados: lunes y miércoles de 09:00 a 11:00 completan D, aun con una sesión adicional el viernes. Martes y jueves de 09:00 a 13:00 cubren E y G; corresponde E. Si H está completa en laboratorio e I está completa en salón y las demás sesiones están fuera de salón, corresponde I. Una plantilla puede completarse combinando salón y laboratorio/taller/etc.
- **CLA-04**: Si el grupo tiene una sola sesión y es el sábado, corresponde S. Si es totalmente "en línea" (asíncrono), corresponde LN, aunque figure en sábado de 16 a 20.

## 6. Cancelar, guardar y comprobar

- **GUA-01**: «Cancelar» pide confirmación antes de descartar un borrador con datos capturados.
- **GUA-02**: Todo grupo debe tener materia y horario. Si falta un dato obligatorio, SIPLE indica qué falta, conserva lo capturado y no crea el grupo. Al guardar se verifica que la clave esté libre; si ya está ocupada, se utiliza la siguiente disponible. La clave se consulta junto con el período, dentro del origen correspondiente; en Oracle, clave y período ya van implícitos en el ID del grupo.
- **GUA-03**: Si no se creó el grupo, se muestra el error y el borrador queda disponible para reintentar. Si Oracle creó el grupo, pero falló un horario, se informa el fallo sin revertir el alta. Después del aviso se cierra el formulario y se muestra el grupo creado.
- **GUA-04**: Si se pierde la respuesta, SIPLE comprueba el resultado antes de permitir otro intento. Si encuentra el grupo, lo muestra sin repetir el alta; si confirma que no se creó, permite reintentar con el mismo borrador. Mientras no pueda confirmarlo, mantiene el borrador abierto, ofrece «Volver a comprobar» y no habilita «Guardar».

## 7. Cierre y refresco de otras sesiones

- **REA-01**: Cuando se crea el grupo, la pantalla se cierra y «Grupos por materia» muestra la materia principal del grupo creado y actualiza la lista. La vista adopta también el período y el origen elegidos por el administrador durante el alta.
- **REA-02**: Se refrescan también las vistas afectadas de otros usuarios. Por ejemplo, alguien que ya está consultando la ocupación del salón ve el grupo nuevo sin recargar.
- **REA-03**: Edición de grupos ya publica el aviso GrupoActualizado con origen, período y clave. La vista «Grupos por espacio» relee el grupo y lo incorpora a la cuadrícula cuando corresponde; «Grupos por semestre» vuelve a consultar. En las listas que solo actualizan filas existentes, como «Grupos por materia», hay que volver a consultar o incorporar la fila nueva. Este hallazgo se verificó leyendo el código, no ejecutando la prueba.

### Complementos de las reglas anteriores

- **MAT-04, cambio en el borrador:** después de elegir otra principal, no borrar indiscriminadamente la selección de planes ni reasignar espacios. Relacionar materia y plan mediante las reglas de Edición cuando corresponda. Se conserva la edición explícita de notas en el borrador.
- **ESP-07, disponibilidad:** separar el estado de búsqueda del estado de la sesión ya elegida. La selección ordinaria del enlace no acepta un espacio ocupado de entrada; un cambio posterior de ocupación no convierte el aviso en una barrera para guardar. Confirmar lectura del aviso no es un botón de autorización de la escritura.
- **CLA-04, ejemplos adicionales confirmados:** una plantilla D con lunes en salón y miércoles en laboratorio queda completa; si también se completa E martes y jueves en salón, la clave queda D. Si D ocurre primero con ambos bloques en laboratorio y E tiene salón y laboratorio, también queda D. Implementar la regla general de CLA-02, no ramas dedicadas a los ejemplos. Aplicar S y LN como casos separados; LN corresponde al grupo totalmente en línea, no a videoconferencia.
- **GUA-05, contrato de creación:** una colisión no autoriza modificar un grupo existente. El flujo agregado de MSSQL puede hacer inserción o actualización: revisar cómo proteger un alta antes de reutilizarlo. No cambiar ni copiar automáticamente el contrato de edición. Los nombres y la forma definitiva de operaciones GraphQL se acuerdan tras revisar los contratos activos.

### Estados funcionales mínimos del flujo

Estos nombres describen el comportamiento que debe poder representar la aplicación; no prescriben enums, mutaciones o componentes.

| Estado o transición                          | Resultado observable                                                                                                                              |
| -------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------- |
| Entrada no autorizada para enlace por fechas | No se abre borrador; se informa que no hay fechas abiertas para la creación de grupos.                                                            |
| Borrador activo                              | La vista permite capturar los datos y no guarda en base por cambiar un control. «Cancelar» puede volver a la captura si no se confirma descartar. |
| Guardado con validación fallida              | Mostrar el dato o regla que falta. No crear registro, cerrar formulario ni perder la captura.                                                     |
| Guardado en curso                            | Evitar repetir inadvertidamente la misma alta mientras no exista resultado.                                                                       |
| Creación confirmada                          | Cerrar y actualizar datos de las vistas afectadas. Mostrar el nuevo grupo en la materia principal correspondiente.                                |
| Oracle confirma creación, falla un horario   | Informar qué horario falló. No deshacer el grupo ni repetir el alta. Cerrar y actualizar la vista con lo que realmente existe.                    |
| Error con creación descartada                | Informar y volver al borrador intacto con opción de reintentar.                                                                                   |
| Resultado desconocido                        | Mantener el borrador, no habilitar «Guardar», ofrecer «Volver a comprobar». Resolver a creado, no creado o resultado aún desconocido.             |

### Mapa técnico para comenzar, no contrato aprobado

- **Front, entrada:** `src/app/modules/grupos/pages/grupos-materia/grupos-materia.component.ts`. Localizar el contexto de período, origen y materia, y el punto de apertura. El borrador de alta no debe depender de un grupo persistido ni invocar operaciones que lo exijan.
- **Front, reutilización:** revisar `src/app/components/editar-grupo/` (`editar-generales`, `editar-cupos`, `editar-planes`, `editar-espacios` y el editor de notas existente), `src/app/components/table/revisado/revisado.component.ts` y `src/app/components/plantilla-horarios/`. Reusar el catálogo de `src/app/models/plantillas-canonicas.ts` y las reglas vigentes de selección de materia–plan.
- **Back, autorización y persistencia:** revisar `src/graphql/resolvers/queryGrupos.ts`, el esquema GraphQL activo y la capa de persistencia de ambos orígenes. Reutiliza las comprobaciones de permisos y alcance por departamento/ventana donde corresponda; verifica que no dependan solo de controles de pantalla. El flujo moderno de edición en Oracle presupone un grupo existente. La referencia histórica de alta en C# (`FAgregarGrupos.cs` y `Clases/Grupos.cs`) crea el grupo y después registra horarios y materia–plan mediante llamadas separadas. No se comprobó su ejecución ni su vigencia para Web. No supongas una transacción integral.
- **Refresco después de persistir:** `queryGrupos.ts` emite `GrupoActualizado` con origen, período y clave mediante `src/system/sockets.ts`; reutilizar el aviso cuando exista un grupo confirmado. En Front, `grupos-espacio.component.ts` vuelve a leer el grupo pertinente y `plantilla-horarios.component.ts` lo incorpora redibujando las columnas afectadas. `grupos-semestre.component.ts` vuelve a consultar; `grupos-live-updates.service.ts` solo reconcilia filas presentes. Verificar inserción o nueva lectura para listas afectadas, incluyendo «Grupos por materia», «Oferta» y «Grupos por plan». No reemplazar por una recarga global ni anunciar un grupo no creado.
- **Compatibilidad:** los cambios de Intercambio/Empalme para grupos existentes están en Back `c13ac18` y Front `480f3ef`; son trabajos distintos. En ese Front, el CI registrado falló en `npm ci` antes de lint y compilación. Diferenciar un bloqueo preexistente del ambiente de una regresión del alta; no adivinar que una prueba pasó.

### Criterios de aceptación para ejecutar después de implementar

Usar períodos, materias, salas y grupos de prueba. Para un caso de escritura, comprobar tanto el resultado en la interfaz como el estado al volver a consultar.

| Caso                          | Preparación y acción                                                                                                                          | Resultado esperado                                                                                                                                    |
| ----------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| A01 · Entrada                 | Enlace abre desde una materia con ventana cerrada. Repetir con ventana abierta.                                                               | Cerrada: mensaje, sin formulario. Abierta: materia, período y origen precargados; no puede cambiar período u origen.                                  |
| A02 · Materias                | Abrir sin materia. Como enlace, buscar propias y ajenas; agregar dos propias y cambiar la principal. Repetir como administrador.              | Selector existente. Enlace limitado al departamento, administrador no. Principal inicial es la primera; el cambio es explícito y conserva captura.    |
| A03 · Planes y notas          | Elegir materia de nivel conocido con secundaria SP; incluir caso de plan no definido. Agregar una nota.                                       | Lista única del nivel, planes ya seleccionados, secundaria asociada cuando procede y valor -1 en el caso indicado. Nota en el borrador hasta guardar. |
| A04 · Revisado                | Abrir un alta MSSQL y marcar Revisado; abrir un alta Oracle.                                                                                  | MSSQL parte de Sin revisar y cambia en borrador. En Oracle no existe el control.                                                                      |
| A05 · Par                     | Seleccionar lunes 09–11 de D, filtrar y elegir un espacio. Probar botón y doble clic en casos separados.                                      | Se preselecciona miércoles; la ocupación aparece al elegir el espacio; agregar incorpora ambos horarios al borrador.                                  |
| A06 · Sesiones                | Desactivar Par. Agregar lunes en salón y miércoles en videoconferencia. Borrar miércoles; luego limpiar todo.                                 | Lunes no se borra con miércoles; limpiar no borra materia, planes ni notas. Enlace no sustituye miércoles por jueves.                                 |
| A07 · Espacios especiales     | Materia de cuatro horas: probar bloqueo más horas insuficientes, videoconferencia con horas exactas y una única sesión en línea.              | Bloqueo aporta cero; videoconferencia suma horas exactas; en línea puede cubrir toda la carga. «Por asignar» no basta para un enlace.                 |
| A08 · Ocupación               | Probar un salón ya ocupado y luego un salón ocupado por otra sesión después de seleccionarlo.                                                 | Enlace no agrega el ya ocupado y sí ve su ocupación. Administrador sí puede asignarlo. Ocupación sobrevenida informa sin bloquear.                    |
| A09 · Cupo                    | Elegir un salón de 30 y luego agregar uno de 18. Como administrador, probar casilla desmarcada con un 24 previo.                              | Enlace: 24 y luego 18; relaciones entre cupos respetadas. Administrador con casilla desmarcada mantiene 24 y ve aviso.                                |
| A10 · Nomenclatura            | Probar ejemplos D, E frente a G, I frente a H, los dos casos mixtos, ninguna plantilla completa, sábado único y totalmente en línea.          | Letras según CLA-02 a CLA-04, y para los casos especiales S o LN. Base RRR y E dan RRRE sin aviso.                                                    |
| A11 · Recalcular clave        | Administrador edita la clave en el borrador y luego cambia el horario por otra plantilla, en cada origen.                                     | SIPLE recalcula la clave para el nuevo horario tanto en MSSQL como en Oracle.                                                                         |
| A12 · Obligatorios y cancelar | Omitir materia o horario e intentar guardar; luego cancelar un borrador con cambios.                                                          | No crea sin ambos. Indica la falta y conserva datos. Cancelar requiere confirmación para descartar.                                                   |
| A13 · Colisión                | Intentar crear con una clave que ya existe en el período, en un entorno de prueba.                                                            | Selecciona la siguiente disponible; el grupo previo queda intacto.                                                                                    |
| A14 · Fallos                  | Simular error confirmado sin alta; simular Oracle con creación confirmada y fallo al guardar uno de los horarios.                             | El primero conserva el borrador; el segundo informa, no revierte, cierra y muestra el grupo creado.                                                   |
| A15 · Respuesta perdida       | Simular sin respuesta y después cada resultado de la comprobación: grupo encontrado, ausencia confirmada, resultado todavía desconocido.      | Muestra el grupo sin repetir; reintenta solo ante ausencia confirmada; si es desconocido, ofrece solo comprobar.                                      |
| A16 · Dos sesiones            | Sesión B consulta ocupación. Sesión A, en el mismo origen y período, crea el grupo en ese salón. Repetir con una lista afectada abierta en B. | A ve el nuevo grupo bajo la materia principal; B ve el cambio y la nueva fila cuando corresponde, sin recargar la página.                             |

### Decisiones abiertas y cierre del trabajo

- **D01 y D02.** Resueltas el 3 de diciembre de 2026 e incorporadas a MAT-04 y REA-01, respectivamente.
- **D03.** Si la implementación necesita definir un desempate de nomenclatura fuera de los casos y de la regla que Oscar dio, documentar el caso real y consultarlo solo si se presenta. No crear una colección de excepciones por anticipado.
- **V01.** Verificar procedimientos vigentes en Oracle, contratos reales y permisos efectivos en el entorno de pruebas. No presentar la lectura del código como una prueba ejecutada.
- Al entregar implementación autorizada, devolver SHAs o archivos revisados, ruta funcional probada, resultado por caso, y qué no se pudo comprobar. No marcar un requisito como completo si solo se verificó por lectura o con una simulación que no cubre el flujo real.

### Aclaraciones del 3 de diciembre de 2026

- **D01**. Cuando las materias del grupo tienen cargas semanales distintas, el Enlace puede capturar cualquier cantidad de horas. Si coinciden, se aplica ESP-05.
- **D02:** al concluir el alta, la vista muestra el período y origen del grupo creado, incluso si el administrador los cambió durante la captura.
- **CLA-02:** si D está completa combinando salón y laboratorio y E está completa en salón, corresponde D, por ser la primera plantilla completa.

### Ajustes de captura del 7 de diciembre de 2026

- El enlace de período resume el origen y el período vigentes. Al expandirlo se conservan los permisos de edición del contexto.
- Se ofrecen Español, Inglés, Alemán, Chino y Francés, en ese orden. Los tipos son Reingreso, Primer Ingreso, Área Complementaria, Currículum Universitario, PAP, Posgrado, Prepa, Inglés, Idiomas y Otro.
- Las etiquetas quedan junto al control. Los cuatro cupos se capturan en un renglón cuando hay ancho suficiente. Las materias adicionales muestran su clave y ofrecen su nombre en el tooltip.
- «Captura de Notas» abre el editor de mensajes. Si hay notas, el enlace muestra la cantidad y su tooltip permite leerlas antes de abrir el editor.
- La plantilla y la asignación manual son modos de búsqueda excluyentes. La búsqueda manual admite varios días y franjas. El control «Par» ocupa el sábado a las 20 h. Ctrl permite elegir un bloque individual durante ese clic.
- Durante la consulta aparece un indicador circular junto a «Filtrar». La tabla se puede ordenar y filtrar, incluye el tipo y abre con los filtros «Libre» y «Salón». Al seleccionar otra fila, la cuadrícula de Grupos por espacio muestra la ocupación del nuevo espacio.
- Las confirmaciones del alta usan PrimeNG. Al cancelar un descarte se conserva el borrador.
