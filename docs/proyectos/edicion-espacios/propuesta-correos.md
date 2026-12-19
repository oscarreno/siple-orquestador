# Propuesta de avisos académicos por correo

Propuesta visual del 17 de diciembre de 2026, aprobada para implementación y pruebas el 18 de diciembre. Ver la [entrega del Back](./handoff-avisos-academicos.md).

## Diseño aprobado del horario semanal · 19 de diciembre de 2026

Se aprobó la vista semanal para los avisos de cambio de horario, de aula o de ambos. Los avisos de cierre conservan su formato. Queda pendiente revisar la cuadrícula en un cliente de correo.

[Ver en escritorio](./horario-semanal.png) · [Ver en móvil](./horario-semanal-movil.png) · [Cambio de horario y aula](./ejemplo-aviso-academico.png)

Cada columna representa un día y cada fila indica la hora de inicio y fin de una sesión. El miércoles de 07:00 a 09:00 y el viernes de 09:00 a 11:00 se destacan en verde con el cambio de W-203 a W-105. El miércoles de 09:00 a 11:00 se conserva T-205 con la etiqueta «Sin cambios». Al cambiar el horario se distinguen las franjas «Antes» y «Ahora».

## Diseño anterior

[Abrir el prototipo interactivo anterior](./propuesta-correos.html) · [Horario y espacio](./propuesta-correo-horario-espacio.png) · [Solo horario](./propuesta-correo-horario.png)

La vista permite elegir horario y espacio, solo horario, solo aula o cierre, cambiar de destinatario y revisar el asunto y el texto de vista previa. El selector ofrece alumna, alumno, maestra y maestro, además de las versiones para estudiantes y docentes sin género registrado. Usa datos de ejemplo. El botón de cada mensaje abre el portal de Servicios ITESO.

## Lectura del aviso

- El asunto anticipa el cambio concreto. En la bandeja se leería «Microbiología · Los viernes la clase termina a las 13:00».
- El saludo recupera el tratamiento de los machotes originales. En cierres, el mensaje al estudiante conserva la concordancia de «estabas inscrita» o «estabas inscrito». Si falta el dato se usan «Buen día» y «te inscribiste».
- Todos los avisos académicos usan el tuteo. Se mantiene también en las notas para docentes, en la ayuda y en la vista previa. Por ejemplo, «La clase que impartes tuvo un cambio. La sesión de los viernes ahora será de 11:00 a 13:00 en W-206».
- La materia, el grupo y el período identifican la clase. El bloque destacado compara el valor anterior y el nuevo con etiquetas de texto. Los datos que permanecen iguales se muestran una sola vez.
- Si cambia una sesión, la introducción identifica ese día. Si se mueve de día, menciona el anterior y el nuevo. En el [ejemplo para docentes](./ejemplo-cambio-docente.png), la sesión del viernes pasa de 09:00 a 11:00 en CULTEL a una sesión de 11:00 a 13:00 en W-206.
- El día se escribe completo, por ejemplo «Viernes», y todas las horas siguen el formato de 24 horas. La sesión del miércoles permanece visible con la leyenda «Sin cambios».
- Cuando cambian varias aulas y se conservan los horarios, cada sesión muestra el aula anterior y la nueva. El aviso de movilidad a docentes y enlaces distingue al [grupo que recibe el espacio en planta baja](./movilidad-recibe.png) del [grupo que lo cede](./movilidad-cede.png). Las capturas muestran ambos lados de un intercambio ficticio.
- En los cierres, el motivo para alumnos es «Cierre de grupos por proceso». El texto detallado se reserva para docentes y enlaces, de acuerdo con el [flujo de cierre](./handoff-correo-cierre-grupos.md).
- La acción principal conduce a Servicios ITESO. El aviso de mensaje automático va al pie, después de las opciones de ayuda.

## Alcance y validación

La ilustración de campus es conceptual. El emblema procede del recurso institucional de SIPLE Old. Para la palabra «ITESO» se usó Degular Bold, disponible en el [catálogo del ITESO](https://oci02.img.iteso.mx/Identidades-De-Instancia/Fuentes/Degular/) y en su [hoja de estilos](https://derecho.iteso.mx/o/ITESO/css/fonts.css). Esta composición para correo tiene letras sin serifa. El [logotipo principal publicado](https://oci02.img.iteso.mx/Identidades-De-Instancia/ITESO/Logos%20ITESO/Logo-ITESO-Principal-SinFondo.png) tiene serifas. El prototipo es un archivo HTML autónomo para navegador. Los selectores son herramientas de revisión externas al mensaje.

El 17 de diciembre de 2026, `node .work/correos-vista/verificar.cjs` comprobó en Chrome sin interfaz 42 combinaciones de aviso, destinatario y ancho de pantalla, de 320 a 1250 píxeles. Pasaron los controles de desbordamiento horizontal, visualización del emblema, días y motivo de cierre. Se inspeccionaron las vistas de escritorio y móvil.

El 18 de diciembre de 2026 se añadió la variante de horario y espacio. Al repetir `node .work/correos-vista/verificar.cjs` pasaron las 56 combinaciones, incluidas las comprobaciones de que cada horario conserva su aula en las columnas «Antes» y «Ahora». Se revisó el resultado en escritorio y móvil.

El 18 de diciembre de 2026 se adaptó la propuesta a HTML para correo con tablas, estilos en línea, imágenes incrustadas y alternativa de texto plano. El prototipo permanece como referencia visual. Queda pendiente comprobar el resultado en los clientes de correo.

Ese mismo día se actualizó el encabezado y se incluyeron ejemplos del motivo detallado para docentes y enlaces en las cuatro variantes. Se regeneraron las capturas con `node .work/correos-vista/verificar.cjs` y `node .work/correos-vista/verificar.cjs horario`. Ambas ejecuciones pasaron las 56 combinaciones.
