# Alta de grupos: contexto recuperado

Fecha de recuperación: 2026-12-01. Fuente: sesión de trabajo del repositorio Back. El usuario pidió continuar aquí, en el orquestador, mediante desarrollo guiado por especificación y **sin asumir reglas**.

El usuario respondió las preguntas el 2026-12-01. Las respuestas y precisiones restantes están en [respuestas funcionales](respuestas-funcionales.md); la numeración de abajo conserva las preguntas originales, no indica que todas sigan pendientes.

La síntesis para preparar después el plan está en [hallazgos, peticiones y avances](hallazgos-peticiones-y-avances.md).

## Objetivo y decisiones expresas

- Ofrecer una pantalla integrada de alta que reutilice las capacidades de SIPLE Web y se base en la pantalla y el funcionamiento de SIPLE 1.
- Permitir abrirla desde Grupos por materia con la materia seleccionada precargada o, si no hay selección, sin materia preseleccionada. Preparar un contexto reutilizable para una invocación futura desde plantillas de horario, sin implementar aún ese punto de entrada.
- La materia es obligatoria para guardar. Administradores y enlaces podrán crear; el enlace solo para su departamento y bajo la misma restricción de fechas de edición de espacios. CSI no puede crear.
- No se asigna profesor en el alta. Los administradores pueden modificar cupos y los enlaces tienen cupos fijos según el espacio; los valores iniciales se documentan en las respuestas funcionales.
- La base de grupo de la materia y la letra de horario conforman la clave: por ejemplo, una base seguida de `D`; ante colisión, `D2`, `D3` y así sucesivamente.
- No se puede crear un grupo sin espacio.

El [borrador recuperado](especificacion-borrador.md) contiene el análisis y propuestas, **no una especificación aprobada**. El agente anterior no implementó el alta. Identificó que los editores y la búsqueda actuales dependen de un grupo persistido y que hará falta adaptar capacidades compartidas para un borrador. En SIPLE 1 localizó la lógica de nomenclatura en `C:/SIPLE/Siple2/Clases/Grupos.cs`; sus equivalencias y casos de empate requieren revisión y confirmación antes de trasladarlos como reglas.

Las dos imágenes aportadas por el usuario se recuperaron como material local temporal en `.work/alta-grupos/referencia-1.png` (ubicación del botón) y `.work/alta-grupos/referencia-2.png` (pantalla de SIPLE 1). No son parte de documentación versionada.

## Preguntas originales, conservando la numeración

### Permisos y fechas

1. ¿Dónde se configuran las fechas durante las cuales un enlace puede crear grupos? ¿Son las mismas fechas que ya se usan para alguna otra operación de SIPLE?
2. ¿El enlace solo puede crear grupos de materias de su departamento? ¿Hay otras restricciones por materia, período u origen?
3. ¿El perfil CSI también puede crear grupos? ¿Con qué reglas?
4. ¿Los administradores pueden crear grupos fuera de esas fechas y en cualquier período?

### Materia y datos iniciales

5. Al abrir sin materia seleccionada, ¿la materia debe elegirse antes de mostrar el resto de la pantalla, o se puede capturar lo demás y elegirla después?
6. Si se cambia la materia durante la captura, ¿qué debe suceder con los planes, cupos, horarios y espacios ya seleccionados?
7. Además de idioma, tipo y liberable, ¿qué otros campos generales deben aparecer y cuáles son sus valores iniciales?
8. ¿Qué planes y mensajes deben aparecer inicialmente: vacíos, copiados de la materia, o determinados de otra manera?
9. ¿Puede asignarse más de una materia al crear el grupo? Si es así, ¿cómo se determina la principal?

### Cupos

10. Para un enlace, cuando el espacio tiene capacidad de 30, ¿qué valores deben tomar exactamente cupo general, máximo, primer ingreso, reingreso y complementario?
11. Si las sesiones usan espacios con capacidades diferentes, ¿cuál determina los cupos?
12. ¿Cómo se calculan los cupos para espacios virtuales o sin capacidad física?
13. Para un administrador, ¿los cupos empiezan con el cupo sugerido de la materia, con los del espacio, en cero o de otra forma? ¿Puede modificarlos sin límite o deben cumplir relaciones entre sí?
14. Si cambia un espacio después de capturar cupos, ¿cuándo deben recalcularse y qué ocurre con los valores ya editados?

### Horarios y nomenclatura

15. ¿La clave debe generarse automáticamente mientras se capturan las sesiones, o solo al guardar? ¿El usuario puede modificarla?
16. ¿Siempre debe utilizarse la base registrada en la materia? ¿Qué debe ocurrir si está vacía o termina en letra?
17. Cuando hay varias letras con la misma frecuencia y el primer día tampoco resuelve el empate, ¿cómo elegimos la letra?
18. Para horarios especiales que no correspondan a una plantilla conocida, SIPLE 1 devuelve `S`. ¿Deseas conservar esa regla?
19. SIPLE 1 usa `LN` para grupos totalmente en línea. ¿Debe conservarse? ¿Cómo se nombran grupos con sesiones presenciales y virtuales?
20. Si una clave se ocupa mientras otra persona está capturando, ¿el sistema debe asignar automáticamente el siguiente número disponible o pedir que se confirme la nueva clave?

### Espacios y guardado

21. ¿El nuevo grupo puede tener sesiones en espacios distintos? ¿Puede combinar sesiones presenciales y virtuales?
22. ¿Deben estar disponibles asignación manual, intercambio y empalme durante el alta? Si sí, ¿para qué perfiles y bajo qué condiciones?
23. ¿`POR ASIGNAR`, `BLOQUEO` u otros espacios especiales cuentan como espacio válido para cumplir el requisito de no crear un grupo sin espacio?
24. Si un espacio deja de estar disponible antes de guardar, ¿qué opciones debe ofrecer el sistema?
25. ¿El alta debe enviar alguna notificación o correo? ¿Debe registrarse algún motivo?
26. Después de guardar, ¿debe cerrarse la pantalla, mostrar el grupo creado o quedar lista para capturar otro?

## Otros cambios de la sesión

El agente anterior implementó cambios sin commit en Front y Back para colocar Cambio de horario antes de Asignación manual e incorporar la selección Intercambio/Empalme. Informó que pasaron la compilación Angular y TypeScript y 32 escenarios de Back; estas verificaciones se atribuyen a esa sesión y no se repitieron durante el traslado. Los cambios permanecen en sus repositorios y no forman parte de la especificación aprobada para alta de grupos.
