# Alta de grupos: hallazgos, peticiones y avances

Fecha: 2026-12-02. Estado: **descubrimiento funcional y técnico**. Este documento reúne el contexto para elaborar posteriormente un plan; no es el plan de implementación ni autoriza a convertir propuestas en decisiones. El usuario pidió expresamente no asumir reglas.

Fuentes de esta síntesis: [contexto recuperado](contexto-y-preguntas.md), [respuestas funcionales](respuestas-funcionales.md), [borrador de especificación](especificacion-borrador.md), análisis previo de la sesión de Back y revisión puntual del código. Las respuestas del usuario prevalecen sobre propuestas anteriores. La captura de la pantalla de alta de SIPLE 1 está versionada en `referencias/`; la referencia de ubicación del botón sigue siendo material temporal.

## 1. Petición y alcance

Se busca crear grupos nuevos desde una pantalla integrada, tomando como referencia la captura de SIPLE 1 y reutilizando las capacidades y reglas de SIPLE Web. La intención es concentrar la información necesaria para que el proceso sea ágil una vez dominado, evitando duplicar funcionalidades.

El primer punto de entrada será un botón flotante en **Grupos por materia**, en la ubicación señalada por el usuario. Si hay una materia seleccionada, se precarga. Si el alta se abre sin materia, se reutiliza el selector de materias de «Edición de grupos»; no se crea uno nuevo. La materia es obligatoria antes de guardar, pero no es obligatorio elegirla antes de capturar los demás datos. Debe quedar preparado un mecanismo reutilizable para invocarlo posteriormente desde pantallas de plantillas de horario; ese segundo punto de entrada no se implementará en la etapa inicial.

[Captura de referencia: Agregar Grupos en SIPLE 1](referencias/agregar-grupos-siple-1.png).

La pantalla de referencia concentra en una sola vista la clave, los datos generales, los cupos, la búsqueda de horarios por plantilla, la cuadrícula de ocupación y la tabla de horarios y espacios seleccionados, con accesos directos a materia (incluida la opción de agregar otras), planes y notas. Se quiere la misma agilidad aprovechando lo que ya existe en Web. Aunque la pantalla de referencia también permite editar, el alcance actual es únicamente crear grupos nuevos. No se asigna profesor durante esta alta.

## 2. Reglas funcionales confirmadas

### Acceso

- El período y el origen activos en «Grupos por materia» se precargan al abrir el alta. Para enlaces quedan fijos; los administradores pueden cambiar ambos.
- Si un enlace intenta abrir el alta fuera de las fechas permitidas, no se abre el formulario y se muestra «No hay fechas abiertas para la creación de grupos».

- Administradores y enlaces pueden crear grupos. La restricción de fechas para enlaces es la misma que para editar espacios. El enlace puede elegir o cambiar la materia principal y agregar materias secundarias, siempre dentro de su departamento. El administrador puede elegir, cambiar y agregar materias sin esa restricción departamental.
- CSI no puede crear grupos. El administrador puede actuar fuera de la ventana de enlace y realizar todas las operaciones.
- El código de edición de espacios consulta `Configuracion` con `PeriodoCorriendo=1` y `EnlaceEditarEspacios=1`. Es evidencia de la implementación existente de ese permiso; el diseño del alta deberá reutilizar la regla confirmada y verificar su integración.

### Materias, datos iniciales y planes

- Puede haber más de una materia. Por defecto, la primera materia de la lista es la principal. Tanto el administrador como el enlace pueden designar otra materia de la lista como principal; para enlaces sigue aplicando la restricción de departamento.
- Al cambiar la materia se conservan planes, cupos, horarios y espacios, y cambia la nomenclatura del grupo.
- Valores iniciales confirmados: idioma español, tipo reingreso y liberable sí.
- Todas las materias comparten una sola lista inicial de planes del nivel educativo. Se reutilizan las reglas de relación materia–plan de Edición de grupos. Si una secundaria es `SP` para un plan, esa secundaria es la materia asociada con ese plan. Mensajes iniciales: ninguno.

### Planes, notas y estado Revisado

- Todos los planes de la lista inicial del mismo nivel académico aparecen seleccionados por defecto, sin selección manual. Se conservan las reglas de Edición de grupos: secundaria `SP` como materia relacionada para el plan que corresponda y valor `-1` cuando el plan no esté definido.
- El acceso directo a Notas abre el editor que ya existe en Edición de grupos. Las notas empiezan vacías y permanecen en el borrador hasta guardar el grupo.
- El control Revisado corresponde solo a grupos de origen MSSQL. En el alta se conserva el estado en el borrador, sin intentar escribirlo sobre un grupo que aún no existe. En Oracle no existe ese campo y no se muestra.

### Buscar, agregar y quitar horarios y espacios

1. Primero se preselecciona el horario en el componente de búsqueda por plantillas. Con «Par» activo, al marcar el lunes de 09:00 a 11:00 de la plantilla D se marca también el miércoles de 09:00 a 11:00.
2. Al pulsar «Filtrar» aparecen los espacios disponibles. La cuadrícula de ocupación empieza vacía y solo muestra la ocupación cuando se selecciona un espacio en la lista. Se reutiliza `plantilla-horarios` para visualizarla, sin agregarle funcionalidad nueva por ahora.
3. «Agregar espacio seleccionado» o un doble clic sobre el espacio de la lista agrega al borrador las sesiones preseleccionadas. En el ejemplo de D, agrega lunes y miércoles de 09:00 a 11:00 en ese mismo espacio. Un clic sencillo solo selecciona el espacio y muestra su ocupación.
4. Con «Par» desactivado se puede buscar y agregar cada sesión por separado, incluso en espacios distintos. Para un enlace, cada sesión debe corresponder a los días y horas de su plantilla: en D, lunes en salón y miércoles en videoconferencia, ambos de 09:00 a 11:00, es válido; sustituir miércoles por jueves no lo es. El administrador no está limitado a las plantillas.
5. El enlace puede consultar la ocupación de un espacio ya ocupado para el horario que busca, pero no agregarlo. Es distinto de una ocupación sobrevenida después de elegirlo: se avisa con confirmación de lectura y el aviso no detiene el guardado.
6. «Borrar renglón» quita solo esa sesión, aunque se haya agregado en par. «Limpiar tabla» quita todos los horarios y espacios seleccionados, pero conserva la materia, los planes y las notas del borrador.

### Cupos y espacios

- Las restricciones siguientes son para **enlaces**. Los administradores pueden pasar por alto estas restricciones del alta; por ejemplo, pueden crear con `POR ASIGNAR`.
- Para enlaces hace falta un espacio válido. `BLOQUEO` sí cuenta y `POR ASIGNAR` no. Se permiten `EN LINEA` y `VIDEOCONFERENCIA`.
- Los enlaces pueden combinar distintos espacios, incluidas sesiones presenciales y virtuales, si el horario corresponde a las plantillas del catálogo. Lunes y jueves a las 09:00 no forman una plantilla válida. No pueden editar la clave ni el sufijo.
- Para enlaces, el total debe coincidir con las horas semanales de la materia. `BLOQUEO` aporta cero horas. `VIDEOCONFERENCIA` es síncrona y computa sus horas exactas. `EN LINEA` es asíncrona, no tiene una duración computable fija y puede cubrir por sí sola todas las horas necesarias. Véanse las [respuestas funcionales](respuestas-funcionales.md).
- Para enlaces, el campo `cupo máximo` tiene tope de 24 y baja si la capacidad menor es inferior. Ejemplos: un salón de 30 da máximo 24; salones de 24 y 18 dan máximo 18.
- El cupo de reingreso nunca excede el cupo máximo. Solo puede ser menor que el máximo si reingreso más primer ingreso es igual o mayor al cupo general del grupo. El cupo de área complementaria nunca excede el cupo de reingreso. El cupo de primer ingreso nunca excede el cupo general del grupo.
- El cupo general abre en 24 y se ajusta conforme se definen o cambian los espacios. Para enlaces, un salón de 30 deja el general en 24; con salones de 24 y 18 se ajusta a 18. El cupo de reingreso parte de ese mismo cálculo. Por defecto, primer ingreso y complementarios son cero. Si el grupo es de tipo complementaria, cupo de grupo, reingreso y área complementaria toman el cupo del espacio.
- Para espacios virtuales o sin capacidad física se indicó un valor predeterminado de 24. El cambio de espacio da lugar al recálculo de cupos. Se conserva «Ajustar cupos al espacio»; su estado inicial y el efecto exacto al desactivarla siguen por confirmar.
- Los administradores parten de esas mismas reglas iniciales y pueden modificar los valores; los cupos de los enlaces son fijos según el espacio. Para ambos se aplican las validaciones existentes de la sección Cupos de edición, incluidas las relaciones entre cupos.
- Durante el alta no se ofrece intercambio, ya que el grupo no tiene espacio anterior. La frase «Solo administradores» asociada a la pregunta sobre asignación manual y empalme requiere precisión sobre su alcance.
- Si el espacio se ocupó antes de guardar, SIPLE muestra un aviso con confirmación de lectura. El aviso no detiene ni cancela el guardado por ocupación del espacio. Aclarado por Oscar el 2026-12-02.

### Clave, modalidad y finalización

- La clave se genera automáticamente a partir de la base de grupo de la materia y la letra del horario, y se verifica al guardar. Solo el administrador puede modificarla. Si ya está ocupada, se utiliza la siguiente clave disponible.
- Una base vacía constituye un error y se notifica. Una base terminada en letra es válida: se conserva tal cual y se añade el sufijo sin aviso ni error. Ejemplo: `RRR` + `E` = `RRRE`.
- Se evalúa el horario final: el orden de captura no importa. La plantilla puede estar completa aunque el grupo tenga sesiones adicionales o un tramo continuo cubra dos bloques. Primero se busca una plantilla completa en salón (`VIDEOCONFERENCIA` cuenta como salón para esta regla). Si no hay, se busca una completa en otro tipo de espacio, como laboratorio. Entre las plantillas completas de la misma prioridad discutidas, manda la primera que ocurre en el horario. Los ejemplos H, D, E frente a G e I frente a H quedan en [respuestas funcionales](respuestas-funcionales.md). En grupos combinados se usa la parte presencial; en grupos totalmente en línea se conserva `LN`.
- Si no se completa ninguna plantilla, se usa la letra de la primera sesión que ocurre en la semana, sin dar prioridad al tipo de espacio. Ejemplo: lunes `D1` en laboratorio y jueves `E2` en salón, de 09:00 a 11:00, dan `D`.
- Si el grupo tiene una sola sesión y es el sábado, la clave del grupo termina en `S`. Si es totalmente `EN LINEA` (asíncrono), conserva `LN`, aunque figure en sábado.
- Mientras se captura, el grupo es un borrador y la clave es una propuesta. No se crea ningún registro hasta pulsar «Guardar».
- Después de guardar se cierra la pantalla. La respuesta a la pregunta sobre correo, notificación y motivo fue «No, nada».

## 3. Comparación y hallazgos del código

| Capacidad | Hallazgo | Consecuencia para el trabajo posterior |
| --- | --- | --- |
| Captura de SIPLE 1 | `Siple2/Controles/AgregaGrupos.cs` reúne selección de espacios, sesiones y validación de cupos; `Siple2/FAgregarGrupos.cs` incorpora el flujo externo. | Usar la pantalla y el código como referencia funcional, diferenciando sus comportamientos de las reglas ya confirmadas para Web. |
| Datos generales, cupos y mensajes | En Front existen `editar-generales`, `editar-cupos` y `editar-mensajes`. | Evaluar cómo reutilizar sus controles y validaciones con un borrador, sin exigir un grupo ya guardado. |
| Materias y planes | Existe `editar-planes` y un editor de borrador de materias y planes. Su lectura actual parte de un grupo existente. | Separar lo reutilizable de lo que depende de lecturas y revisiones del grupo persistido. La composición inicial de los planes debe respetar la regla confirmada. |
| Horarios y espacios | Existen `editar-espacios` y `plantilla-horarios`; la búsqueda actual de edición parte de un grupo existente. | Analizar la adaptación de la búsqueda, las sesiones y la validación para un grupo nuevo, reutilizando el comportamiento común. |
| Nomenclatura | `Siple2/Clases/Grupos.cs`, `getGrupoHorarioBaseGrupo()`, identifica letras a partir de plantillas, cuenta sus apariciones y usa el primer día como preferencia. Devuelve `LN` para el tipo totalmente en línea. | La función inspeccionada no contiene una comprobación explícita de dos sesiones presenciales. Investigar si otra parte de SIPLE 1 selecciona previamente la plantilla completa. No sustituir con esta función la prioridad y el orden cronológico ya confirmados por Oscar. La tabla de equivalencias observada está en el [borrador](especificacion-borrador.md). |
| Persistencia MSSQL | La ruta agregada existente puede insertar o actualizar según la clave. | El diseño del alta debe evitar tratar una colisión como autorización para modificar un grupo existente. El mecanismo concreto aún no está definido. |
| Estado Revisado | El componente `revisado` de Front opera con el período y la clave de un grupo existente. | En el alta MSSQL, mantener el estado en el borrador y no invocar la actualización de edición para un grupo aún inexistente. No aplica a Oracle. |
| Persistencia Oracle | La ruta moderna de edición presupone un grupo existente. En SIPLE 1 se observó un camino de alta: obtiene el identificador Oracle al crear el grupo y después registra los horarios y las relaciones materia–plan mediante llamadas separadas. La lectura fue únicamente de código. | Verificar vigencia, relectura, manejo de fallas y qué se conserva si falla una llamada posterior. No se ejecutó Oracle ni se comprobó atomicidad. |
| Vista y editor de planes | La vista inicial y el editor de grupos existentes pueden construir listas distintas. | Para el alta usar una sola lista inicial del nivel y las reglas de relación materia–plan de Edición de grupos; verificar qué componentes reutilizar. |

## 4. Trabajo avanzado y estado

- Se comparó la pantalla de SIPLE 1 con componentes, servicios y reglas de SIPLE Web. El resultado detallado y los requisitos aún no confirmados se conservaron en el [borrador de especificación](especificacion-borrador.md).
- Se recuperaron las respuestas del usuario en [respuestas funcionales](respuestas-funcionales.md), manteniendo la numeración original. La lista de [preguntas originales](contexto-y-preguntas.md) permanece disponible para trazabilidad.
- Se localizaron la lógica de nomenclatura en SIPLE 1 y la configuración utilizada por el permiso de edición de espacios en Web. La equivalencia exacta entre selección de plantilla completa y cálculo de letra sigue bajo investigación.
- **El alta de grupos no está implementada.** No se ha aprobado un contrato ni un plan de ejecución para ella.
- En una tarea separada, el agente de Back implementó cambios de Intercambio/Empalme en Front y Back. Siguen sin commit. El agente informó compilaciones correctas y 32 escenarios de Back; esa evidencia no se volvió a ejecutar al preparar este documento. Su existencia no define por sí sola las reglas de esas opciones durante el alta.

## 5. Precisiones pendientes antes del plan

1. **Manual y empalme.** Confirmar si «Solo administradores» aplica a ambas opciones durante el alta y precisar las condiciones operativas correspondientes.
2. **Casos de nomenclatura.** Aclarar el comportamiento de plantillas que mezclan tipos de espacio y empates no resueltos y cualquier excepción adicional. La regla de la primera plantilla completa expresada por el usuario es la referencia funcional; no reemplazarla con una interpretación de la función antigua.
3. **Horas con varias materias.** Si las materias de un grupo tienen distintas horas semanales, mantener abiertas las dos alternativas: tomar solo las horas de la principal o considerar también las secundarias. No se ha definido cómo combinar las horas ni se ha aprobado una alternativa.
4. **Reglas y datos adicionales.** Precisar los campos generales no mencionados, restricciones por materia/período/origen no contestadas expresamente, capacidad predeterminada cuando se mezclan espacios físicos y virtuales, y significado de los espacios especiales para cada perfil.
5. **Contrato, permisos y persistencia.** Analizar por origen las operaciones realmente disponibles, las validaciones y la recuperación ante fallas antes de proponer un diseño; acordar cualquier regla funcional que no haya sido confirmada.

6. **Controles del borrador.** Se conserva «Ajustar cupos al espacio». El siguiente punto del recorrido es confirmar su estado inicial y el efecto al desactivarla. Para MSSQL todavía queda precisar el estado inicial de Revisado y si se alterna antes de guardar.

Las preguntas son temas de descubrimiento, no decisiones ni tareas de implementación ya aprobadas. Recorrer el flujo en orden, un punto a la vez. Al terminar cada punto, preguntar «¿Okey?» y esperar el sí explícito de Oscar antes de avanzar. Registrar cada respuesta y su alcance en [respuestas funcionales](respuestas-funcionales.md), y actualizar esta síntesis para que Jensen y el Orquestador retomen desde la misma versión. Agrupar varios acuerdos relacionados en un solo commit documental por bloque, únicamente cuando Oscar lo solicite explícitamente. No dar por cerrada la especificación ni preparar el plan hasta resolver todas las decisiones y verificaciones necesarias.
