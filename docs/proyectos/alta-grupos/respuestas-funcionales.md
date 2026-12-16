# Alta de grupos: respuestas funcionales

Fecha: 2026-12-01. Respuestas del usuario a las preguntas conservadas en [contexto y preguntas](contexto-y-preguntas.md). Las aclaraciones al final no sustituyen sus palabras.

1. La restricción de fechas de los enlaces es la misma que su permiso para editar espacios.
2. El enlace puede elegir o cambiar la materia principal y agregar materias secundarias, siempre dentro de su departamento. El administrador puede elegir, cambiar y agregar materias sin esa restricción departamental.
3. CSI no puede crear grupos.
4. Los administradores siempre pueden hacer todo.
5. Es indiferente cuándo se seleccione la materia, mientras no se permita guardar sin ella.
6. Al cambiar de materia se conservan planes, cupos, horarios y espacios; cambia la nomenclatura del grupo.
7. Valores iniciales: idioma español, tipo reingreso y liberable sí.
8. Todas las materias comparten una sola lista inicial de planes del nivel educativo. Se reutilizan las reglas de relación materia–plan de Edición de grupos. Si una secundaria es `SP` para un plan, esa secundaria es la materia asociada con ese plan. Mensajes iniciales: ninguno.
9. Se puede asignar más de una materia. Por defecto, la primera materia de la lista es la principal. Tanto el administrador como el enlace pueden designar otra materia de la lista como principal; para enlaces sigue aplicando la restricción de departamento.
10. La capacidad del espacio menor, bajo el tope indicado en la aclaración de cupos, se usa para el cupo general y el valor inicial de reingreso; primer ingreso y complementarios son cero. Para un grupo de tipo complementaria, cupo de grupo, reingreso y área complementaria tendrán el cupo del espacio.
11. Entre espacios de distinta capacidad se usa la menor.
12. Para espacios virtuales o sin capacidad física, por defecto 24.
13. Los administradores parten de las mismas reglas iniciales y pueden modificar los cupos a voluntad. Para ambos perfiles se aplican las validaciones de la sección Cupos de la edición de grupos, incluyendo las relaciones entre cupo de grupo, reingreso y complementarios.
14. Los cupos se recalculan al momento de cambiar el espacio, con la casilla «Ajustar cupos al espacio» conservada; sus detalles están en las aclaraciones de captura.
15. La clave del grupo se propone automáticamente y se verifica al guardar; solo un administrador puede modificarla. Hasta pulsar «Guardar», el grupo es un borrador y no se crea ningún registro.
16. Una base vacía se notifica como error. Si la base termina en letra, se conserva tal cual y se añade el sufijo de horario, sin aviso ni error. Por ejemplo, base `RRR` y letra `E` dan `RRRE`. Oscar corrigió la regla para bases terminadas en letra el 2026-12-02.
17. El usuario solicita un ejemplo antes de responder.
18. El usuario indicó: «Según el código SIPLE 1, se calcula la plantilla completa, la primera plantilla completa en salón para definir la letra. Esto es dos sesiones en salón en una sola plantilla».
19. Se conserva `LN` para grupos totalmente en línea. Los grupos combinados definen su nomenclatura con la sesión presencial.
20. Si la clave ya se ocupó, se usa la siguiente disponible.
21. Sí puede haber espacios distintos y combinar sesiones presenciales y virtuales.
22. Intercambio no, porque el grupo no tiene espacio previo. El usuario añadió «Solo administradores»; falta confirmar si se refiere tanto a asignación manual como a empalme.
23. Para enlaces, `BLOQUEO` sí cuenta como espacio; `POR ASIGNAR` no. Se permiten `EN LINEA` y `VIDEOCONFERENCIA`. Un administrador sí puede dar de alta con `POR ASIGNAR`.
24. Si el espacio se ocupó antes de guardar, mostrar un aviso con confirmación de lectura. El aviso es informativo: no detiene ni cancela el guardado por ocupación del espacio. Aclarado por Oscar el 2026-12-02.
25. No enviar notificación ni correo; ante la pregunta conjunta sobre motivo, el usuario respondió «No, nada».
26. Después de guardar, cerrar la pantalla.

## Nomenclatura: aclaraciones del 2026-12-02

- Se evalúa el horario final, no el orden de captura. Una plantilla está completa si sus dos bloques están cubiertos, aunque el grupo tenga sesiones adicionales o una sesión continua cubra más de un bloque.
- Primera prioridad: plantilla completa en salón; para esta regla, `VIDEOCONFERENCIA` cuenta como salón. Segunda prioridad: plantilla completa en un espacio distinto al salón, por ejemplo laboratorio. Entre plantillas completas del mismo tipo de espacio en el ejemplo discutido, manda la que ocurre primero en el horario.
- Lunes, miércoles y jueves de 13:00 a 15:00: lunes y jueves completan H; el miércoles no altera la letra. Lunes, miércoles y viernes de 09:00 a 11:00: lunes y miércoles completan D; el viernes es C2 y no completa C. Martes y jueves de 09:00 a 13:00: se completan E y G; manda E por ocurrir primero.
- Martes y viernes de 13:00 a 15:00 en salón completan I. Una sesión adicional en laboratorio no cambia la letra. Aunque lunes y jueves de 13:00 a 15:00 completen H en laboratorio, manda I por estar completa en salón.

- Si no se completa ninguna plantilla, se usa la letra de la primera sesión que ocurre en la semana, sin dar prioridad al tipo de espacio. Ejemplo: lunes `D1` en laboratorio y jueves `E2` en salón, de 09:00 a 11:00, dan `D`.
- Si el grupo tiene una sola sesión y es el sábado, la clave del grupo termina en `S`. Si es totalmente `EN LINEA` (asíncrono), conserva `LN`, aunque figure en sábado.

## Espacios y horas: aclaraciones del 2026-12-02

Las siguientes restricciones operativas son para **enlaces**. Los administradores pueden pasar por alto estas restricciones del alta; no se repite la excepción para cada caso.

- El enlace no puede cambiar la clave ni el sufijo de horario. Puede combinar tipos de espacio, como salón y videoconferencia, si las sesiones seleccionadas corresponden a las plantillas del catálogo. Lunes y jueves a las 09:00 no son una misma plantilla válida.
- **Actualización del 16 de diciembre de 2026.** Una materia de 4 h semanales requiere 8 h en Verano y 4 h en Primavera u Otoño. Por defecto el total debe coincidir. Al apagar [Obligar captura de horas según catálogo de materias](../administracion-sistema/permisos-creacion-edicion-grupos.md), el Enlace puede confirmar la diferencia y guardar.
- `BLOQUEO` cuenta como espacio válido, pero aporta cero horas. `VIDEOCONFERENCIA` es síncrona y computa las horas exactas del horario asignado. `EN LINEA` es asíncrona y no tiene una duración computable fija: una sola sesión en línea puede cubrir la totalidad de horas requeridas por la materia (por ejemplo, una, cinco u ocho horas).

## Cupo máximo: aclaración del 2026-12-02

Para enlaces, el campo `cupo máximo` tiene tope de 24 y baja si la capacidad menor es inferior. Ejemplos: un salón de 30 da máximo 24; salones de 24 y 18 dan máximo 18.

El cupo general abre en 24 y se ajusta conforme se definen o cambian los espacios. Para enlaces, un salón de 30 deja el general en 24; con salones de 24 y 18 se ajusta a 18.

El cupo de reingreso nunca excede el cupo máximo. Solo puede ser menor que el máximo si reingreso más primer ingreso es igual o mayor al cupo general del grupo. El cupo de área complementaria nunca excede el cupo de reingreso. El cupo de primer ingreso nunca excede el cupo general del grupo.

## Apertura y selección de materias: aclaraciones del 2026-12-02

- El período y el origen activos en «Grupos por materia» se precargan al abrir el alta. Para enlaces quedan fijos; los administradores pueden cambiar ambos.
- Si un enlace intenta abrir el alta fuera de las fechas permitidas, no se abre el formulario y se muestra «No hay fechas abiertas para la creación de grupos».
- Si el alta se abre sin materia, se reutiliza el selector de materias de «Edición de grupos»; no se crea uno nuevo.

## Aclaraciones de captura del 2026-12-02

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

### Ajustar cupos al espacio

- Se conserva la casilla «Ajustar cupos al espacio» en el alta. Se discutió como control para que el administrador pueda decidir sobre el recálculo; no se confirma todavía su estado inicial ni el comportamiento exacto al desactivarla.

## Precisiones aún abiertas

- Si las materias de un grupo tienen distintas horas semanales, mantener abiertas las dos alternativas: tomar solo las horas de la principal o considerar también las secundarias. No se ha definido cómo combinar las horas ni se ha aprobado una alternativa.

- Confirmar el estado inicial de «Ajustar cupos al espacio» y el comportamiento al desactivarla. Confirmar también el valor inicial de Revisado en MSSQL y si se permite alternarlo en el borrador.
- Aclarar el alcance de «Solo administradores» en la respuesta 22.
- Precisar cómo clasificar una plantilla que mezcla salón y otro tipo de espacio y cualquier empate no resuelto. La regla de `LN` para el grupo totalmente en línea se conserva.
- La función `getGrupoHorarioBaseGrupo()` de SIPLE 1 inspeccionada cuenta las letras de las plantillas y usa el día menor como preferencia; no encontramos en esa función una comprobación explícita de dos sesiones presenciales. La regla funcional expresada por el usuario debe respetarse; se requiere examinar si otra parte de SIPLE 1 realiza esa selección antes de llamar a la función.
- Las reglas de departamento, período y origen en la apertura ya están aclaradas. No se han dado por aprobadas otras restricciones no discutidas. Tampoco se han aprobado automáticamente las propuestas adicionales del borrador.
