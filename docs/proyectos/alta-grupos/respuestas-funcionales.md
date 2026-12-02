# Alta de grupos: respuestas funcionales

Fecha: 2026-12-01. Respuestas del usuario a las preguntas conservadas en [contexto y preguntas](contexto-y-preguntas.md). Las aclaraciones al final no sustituyen sus palabras.

1. La restricción de fechas de los enlaces es la misma que su permiso para editar espacios.
2. El enlace solo puede crear grupos de materias de su departamento.
3. CSI no puede crear grupos.
4. Los administradores siempre pueden hacer todo.
5. Es indiferente cuándo se seleccione la materia, mientras no se permita guardar sin ella.
6. Al cambiar de materia se conservan planes, cupos, horarios y espacios; cambia la nomenclatura del grupo.
7. Valores iniciales: idioma español, tipo reingreso y liberable sí.
8. Planes: todos los del mismo nivel educativo. Mensajes: ninguno.
9. Se puede asignar más de una materia; la primera que se agrega es la principal.
10. La capacidad del espacio menor se asigna al cupo de grupo general y al reingreso; primer ingreso y complementarios son cero. Para un grupo de tipo complementaria, cupo de grupo, reingreso y área complementaria tendrán el cupo del espacio.
11. Entre espacios de distinta capacidad se usa la menor.
12. Para espacios virtuales o sin capacidad física, por defecto 24.
13. Los administradores parten de las mismas reglas iniciales y pueden modificar los cupos a voluntad. Para ambos perfiles se aplican las validaciones de la sección Cupos de la edición de grupos, incluyendo las relaciones entre cupo de grupo, reingreso y complementarios.
14. Los cupos se recalculan al momento de cambiar el espacio.
15. La clave se genera automáticamente y se verifica al guardar; solo un administrador puede modificarla.
16. Si la base está vacía o termina en letra, se notifica porque constituye un error.
17. El usuario solicita un ejemplo antes de responder.
18. El usuario indicó: «Según el código SIPLE 1, se calcula la plantilla completa, la primera plantilla completa en salón para definir la letra. Esto es dos sesiones en salón en una sola plantilla».
19. Se conserva `LN` para grupos totalmente en línea. Los grupos combinados definen su nomenclatura con la sesión presencial.
20. Si la clave ya se ocupó, se usa la siguiente disponible.
21. Sí puede haber espacios distintos y combinar sesiones presenciales y virtuales.
22. Intercambio no, porque el grupo no tiene espacio previo. El usuario añadió «Solo administradores»; falta confirmar si se refiere tanto a asignación manual como a empalme.
23. `BLOQUEO` sí cuenta como espacio; `POR ASIGNAR` no. También pueden usar `EN LINEA` y `VIDEOCONFERENCIA`. Los administradores pueden todo, siempre.
24. Si un espacio deja de estar disponible antes de guardar, mostrar un aviso y requerir confirmación de lectura antes de continuar. Tras la confirmación, permitir guardar de todos modos. Confirmado por Oscar el 2026-12-02.
25. No enviar notificación ni correo; ante la pregunta conjunta sobre motivo, el usuario respondió «No, nada».
26. Después de guardar, cerrar la pantalla.

## Precisiones aún abiertas

- La respuesta 10 no menciona explícitamente el campo separado `cupo máximo`; confirmar su valor sin inferirlo de cupo general.
- Aclarar el alcance de «Solo administradores» en la respuesta 22.
- Precisar «primera plantilla completa» de la respuesta 18 y resolver el ejemplo de la pregunta 17. No convertir la explicación de la sesión anterior en regla aprobada.
- La función `getGrupoHorarioBaseGrupo()` de SIPLE 1 inspeccionada cuenta las letras de las plantillas y usa el día menor como preferencia; no encontramos en esa función una comprobación explícita de dos sesiones presenciales. La regla funcional expresada por el usuario debe respetarse; se requiere examinar si otra parte de SIPLE 1 realiza esa selección antes de llamar a la función.
- La respuesta 2 confirma el departamento, pero no resuelve de forma explícita otras restricciones por materia, período u origen incluidas en la pregunta original. Tampoco se han aprobado automáticamente las propuestas adicionales del borrador.
