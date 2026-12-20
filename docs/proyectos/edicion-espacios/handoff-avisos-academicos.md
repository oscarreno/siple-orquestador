# Avisos académicos de SIPLE · 18 de diciembre de 2026

Se implementó en el Back la [propuesta visual](./propuesta-correos.md) para cambios de horario, aula, ambos y [cierres de grupo](./handoff-correo-cierre-grupos.md). La entrega incluye una [vista del HTML generado](./ejemplo-aviso-academico.png) con datos ficticios. El diseño en escritorio y móvil depende del cliente de correo.

## Integración

### Diseño aprobado del horario semanal · 19 de diciembre de 2026

El Back genera el horario semanal de los avisos de cambio con `src/correos/semanaAviso.ts`. La [vista de escritorio](./horario-semanal.png) muestra lunes a sábado y añade domingo si hay sesiones ese día. Se incluyen las franjas que aparecen en el horario anterior o el actual. La [vista móvil](./horario-semanal-movil.png) oculta los días vacíos. Si hay más de tres días con actividad, en pantallas estrechas se utiliza el desglose anterior por sesión. Los horarios incompletos o con varias sesiones en una misma celda conservan la comparación anterior. Los cierres y el texto plano se mantienen.

Pasaron en el Back `node pruebas/validate-aviso-academico.cjs --guardar ../siple-orquestador/.work/correos-vista`, `node pruebas/validate-correo-cierre.cjs`, `node -r ts-node/register/transpile-only pruebas/validate-envio-correos-espacios.ts`, `node node_modules/typescript/bin/tsc --noEmit --incremental false`, `npm.cmd run dist` y `git diff --check`. En el orquestador, `node .work/correos-vista/validar-html.cjs` comprobó 60 vistas en Chrome. Se revisaron las dos sesiones que cambian de aula, la sesión sin cambios y la visualización en móvil. Queda pendiente verificar la cuadrícula en un cliente de correo. No se enviaron mensajes ni se desplegó esta versión.

### Envío de prueba del horario semanal · 19 de diciembre de 2026

Después de la aprobación visual se ejecutaron desde el Back `node ../siple-orquestador/.work/correos-vista/lote-semana-20261219.cjs validar` y `node ../siple-orquestador/.work/correos-vista/lote-semana-20261219.cjs entregar`. Pasó la simulación y SMTP aceptó los 18 mensajes autorizados con código `250` y 18 identificadores distintos. Se utilizó un solo buzón de pruebas, sin copias, con datos ficticios y sin tocar la cola.

Los asuntos «Semanal» se agruparon por horario (01–06), aula (07–12) y cambio combinado (13–18). El caso 09 recibe el aula y el 10 la cede. Solo el 10 incluye el recordatorio. Queda pendiente la confirmación de recepción y de la presentación en el cliente de correo.

### Componentes del aviso

- `src/correos/horarioAviso.ts` normaliza días numéricos del 1 al 7, abreviaturas y horas. El viernes se muestra como «Viernes». También procesa horarios anteriores que ya están en cola. Al comparar, separa las sesiones que permanecen iguales y presenta las otras en dos conjuntos si la correspondencia es ambigua.
- `src/correos/avisoAcademico.ts` prepara asunto, HTML, texto plano e imágenes. Los alumnos reciben «Logística escolar» en cambios y «Cierre de grupos por proceso» en cierres. Docentes y enlaces reciben el motivo detallado. Se conservan los controles de período, autorización, copias, pruebas y confirmación SMTP del emisor habitual.
- `src/correos/machotes/aviso-academico.html` contiene el cuerpo del mensaje. Desde el 19 de diciembre de 2026 se integra en `marco-iteso.html`, compartido con los [correos de acceso](../notificaciones/handoff-correos-acceso.md). Cada movimiento puede usar su propia versión completa en `dbo.NotificacionesMachote` si contiene los marcadores `{{introduccion}}`, `{{detalle}}` y `{{motivo}}`, además de `{{avisoProfesor}}` cuando hay nota docente. Los machotes anteriores siguen en la base sin modificaciones. Los textos variables se escapan antes de generar el HTML.
- `src/system/correo.ts` entrega los dos recursos como adjuntos en línea referenciados por CID. La imagen del encabezado y la ilustración del campus suman 112 067 bytes. La versión de texto conserva horario, aula, motivo y acceso al portal. `npm.cmd run dist` copia los recursos a `dist/correos/machotes`.
- El motivo detallado proviene de `Notificaciones.Motivo`. El contacto registrado como asistente administrativo del departamento recibe copia del aviso al docente. El perfil de enlace por sí solo no determina el envío. En pruebas se omiten las copias.

## Verificaciones del 18 de diciembre de 2026

Pasaron los siguientes comandos en el Back. En PowerShell, la política de ejecución bloqueó el lanzador `npm.ps1`. Se utilizó `npm.cmd` para compilar.

```powershell
node node_modules/typescript/bin/tsc --noEmit --incremental false
node pruebas/validate-borrado-oracle.cjs
node pruebas/validate-bitacora-borrado-oracle.cjs
node pruebas/validate-correo-cierre.cjs
node -r ts-node/register/transpile-only pruebas/validate-envio-correos-espacios.ts
node pruebas/validate-aviso-academico.cjs --guardar ../siple-orquestador/.work/correos-vista
npm.cmd run dist
git diff --check
```

La validación de avisos genera un MIME local mediante el transporte en memoria de Nodemailer. Se verificaron las dos imágenes en línea, el texto plano, las variantes de cambio, sesiones reordenadas, motivos por destinatario y caracteres especiales. En el orquestador, `node .work/correos-vista/validar-html.cjs` validó 30 vistas en Chrome, entre 320 y 780 píxeles, con las imágenes de los CID resueltas localmente.

Se realizó un único envío de prueba autorizado con los módulos compilados de SIPLE y datos ficticios, dirigido al buzón de pruebas sin copias. SMTP respondió `250` para un destinatario. La prueba no consultó la cola ni alteró la configuración de envío automático. No se hizo un despliegue en producción.

El 18 de diciembre de 2026, después del envío de prueba, se integró «ITESO» sin serifa en la imagen del encabezado. Se repitieron los comandos anteriores y pasaron las pruebas del Back y las 30 vistas locales, incluida la [vista móvil del cierre para alumnos](./ejemplo-cierre-alumno.png). Se comprobó que el detalle y la indicación por equipo defectuoso se reservan al aviso docente y que la indicación se omite en cierres. Falta revisar el nuevo encabezado en un cliente de correo. No se realizó otro envío.

## Texto del cierre para alumnos · 18 de diciembre de 2026

Se recuperó el orden de `CorreoAlumnoCierreGrupo.html` de SIPLE Old. Primero se informa de la actualización del horario y se ofrece consultar la inscripción en Servicios ITESO. Después aparecen el chat y los teléfonos del Centro de Soporte de Inscripciones. La coordinación y Servicios Escolares quedan como opciones adicionales. El mensaje recuerda el plazo del [calendario escolar](https://serviciosescolares.iteso.mx/web/general/detalle?group_id=189410). Los canales se cotejaron con la [guía de reinscripción del ITESO](https://serviciosescolares.iteso.mx/documents/d/servicios-escolares/resumen_guia_reinscripcion_primavera_2027_optimizado#page=1).

En el Back pasaron `node pruebas/validate-aviso-academico.cjs --guardar ../siple-orquestador/.work/correos-vista`, `node pruebas/validate-correo-cierre.cjs`, `npm.cmd run dist` y `git diff --check`. Se verificó el orden en HTML y texto plano. En el orquestador pasaron `node .work/correos-vista/verificar.cjs` (56 combinaciones) y `node .work/correos-vista/validar-html.cjs` (30 vistas). Se revisó la presentación a 320, 390 y 780 píxeles. No se enviaron mensajes.

## Saludos por destinatario · 18 de diciembre de 2026

Los cambios de horario, aula, ambos y cierres usan el género del destinatario principal en HTML y texto plano. Con `F` y `M` se recuperan los saludos a alumna, alumno, maestra o maestro de SIPLE Old. El cierre concuerda con el género del estudiante. Si el dato falta o se desconoce se usa «Buen día». La copia al enlace conserva el saludo a la persona docente.

En el Back pasaron los siguientes comandos con datos ficticios y transporte simulado.

```powershell
node pruebas/validate-aviso-academico.cjs --guardar ../siple-orquestador/.work/correos-vista
node pruebas/validate-correo-cierre.cjs
node -r ts-node/register/transpile-only pruebas/validate-envio-correos-espacios.ts
npm.cmd run dist
git diff --check
```

En el orquestador pasaron `node .work/correos-vista/validar-html.cjs` (30 vistas), `node .work/correos-vista/verificar.cjs` y `node .work/correos-vista/verificar.cjs horario` (168 combinaciones por ejecución). Se actualizaron las capturas y el [selector de destinatario](./propuesta-correos.html).

## Prueba de envío de las 24 variantes · 18 de diciembre de 2026

Desde el Back se ejecutó `node ../siple-orquestador/.work/correos-vista/lote-saludos-20261218.cjs validar` con datos ficticios. Se verificaron 24 mensajes distintos, cada uno con el saludo, el motivo y las dos imágenes correspondientes. El lote autorizado se envió una vez con el mismo script temporal en modo `entregar`, mediante el emisor de pruebas de SIPLE. El servidor SMTP aceptó los 24 mensajes con código `250` e identificadores únicos, todos para el mismo buzón de pruebas y sin copias. No se usó la cola ni se modificó la configuración.

Los asuntos 01–06 corresponden a horario, 07–12 a aula, 13–18 a ambos y 19–24 a cierre. Cada bloque sigue el orden alumna, alumno, maestra, maestro, estudiante sin género registrado y docente sin género registrado. Queda pendiente confirmar la recepción y revisar la presentación en el cliente de correo.

## Identificación de la sesión modificada · 18 de diciembre de 2026

Tras la revisión del lote se precisó la introducción de los cambios en HTML, texto plano y vista previa. El [aviso al docente](./ejemplo-cambio-docente.png) identifica la sesión afectada y, si cambió de día, indica el día anterior y el nuevo. Se conserva el bloque «Sin cambios». Los cierres mantienen su redacción.

En el Back pasaron `node pruebas/validate-aviso-academico.cjs --guardar ../siple-orquestador/.work/correos-vista`, `node pruebas/validate-correo-cierre.cjs`, `node -r ts-node/register/transpile-only pruebas/validate-envio-correos-espacios.ts`, `npm.cmd run dist` y `git diff --check`. En el orquestador pasaron `node .work/correos-vista/validar-html.cjs` (30 vistas), `node .work/correos-vista/verificar.cjs` y `node .work/correos-vista/verificar.cjs horario` (168 combinaciones en cada ejecución). Se revisaron las capturas del docente y de la alumna. No hubo otro envío.

## Tuteo y segundo lote · 18 de diciembre de 2026

Se aplica el tuteo a todos los avisos académicos, incluidas las indicaciones especiales y la ayuda. La introducción conserva la distinción entre sesiones modificadas y sesiones sin cambios. Se actualizaron la vista previa y la captura docente.

En el Back pasaron `node pruebas/validate-aviso-academico.cjs --guardar ../siple-orquestador/.work/correos-vista`, `node pruebas/validate-correo-cierre.cjs`, `node -r ts-node/register/transpile-only pruebas/validate-envio-correos-espacios.ts`, `npm.cmd run dist` y `git diff --check`. En el orquestador pasaron `node .work/correos-vista/verificar.cjs` (168 combinaciones) y `node .work/correos-vista/validar-html.cjs` (30 vistas).

Desde el Back se comprobó el paquete compilado con `node ../siple-orquestador/.work/correos-vista/lote-tuteo-20261218.cjs validar` y se realizó el reenvío autorizado con `node ../siple-orquestador/.work/correos-vista/lote-tuteo-20261218.cjs entregar`. SMTP aceptó 24 de 24 mensajes con código `250`. Los asuntos incluyen «Tuteo» y conservan la numeración del primer lote. Se usaron datos ficticios, un solo buzón de pruebas y ninguna copia. La cola y la configuración se conservaron. La recepción en el buzón está pendiente de confirmación.

## Movilidad y comparación por sesión · 19 de diciembre de 2026

En la primera prueba de movilidad, el motivo ficticio daba por hecho que ambas sesiones se trasladaban a planta baja. La presentación agrupaba las sesiones anteriores y actuales en dos listas. Tras la revisión se corrigieron ambos puntos.

- Los avisos a docentes y enlaces distinguen al [grupo que recibe el espacio](./movilidad-recibe.png) y al [grupo que lo cede](./movilidad-cede.png). Se conserva el motivo registrado en la operación, compartido entre grupos. El ejemplo usa «Necesidades de movilidad». La explicación propia de cada grupo va en la nota docente.
- Para motivos de movilidad, discapacidad o accesibilidad, el emisor lee los grupos confirmados de la operación. La preferencia `PB` y las nuevas sesiones identifican al grupo que recibe el espacio. El grupo que lo cede debe dejar libre una sesión que el primero ocupa en el mismo día, horario y aula. Si faltan datos para determinar el papel del grupo, la nota explica ambas posibilidades. El alumnado conserva «Logística escolar».
- Cuando cambian las aulas, cada franja única conserva su día y hora y muestra «Antes → Ahora» aunque el orden de los registros sea distinto. Se mantienen las sesiones sin cambios. Si no hay correspondencia inequívoca entre varias sesiones, se conserva el resumen.

Pasaron los siguientes comandos en el Back con datos ficticios y servicios simulados en las pruebas.

```powershell
node pruebas/validate-aviso-academico.cjs --guardar ../siple-orquestador/.work/correos-vista
node pruebas/validate-correo-cierre.cjs
node -r ts-node/register/transpile-only pruebas/validate-envio-correos-espacios.ts
node node_modules/typescript/bin/tsc --noEmit --incremental false
npm.cmd run dist
git diff --check
```

En el orquestador, `node .work/correos-vista/validar-html.cjs` pasó 42 vistas en Chrome a seis anchos de pantalla. Se revisaron las capturas del HTML generado. No se enviaron correos tras la corrección ni se modificó la base de datos. No se verificó la nueva versión en un buzón real.

El 19 de diciembre de 2026, tras revisar el ejemplo de ambas sesiones con la misma aula de origen y destino, se reservó el recordatorio sobre la posible reasignación de aulas en planta baja para el grupo que cede el espacio. El grupo que lo recibe y los casos sin contexto confirmado conservan el agradecimiento sin el recordatorio. Pasaron de nuevo los comandos del Back indicados arriba salvo `node node_modules/typescript/bin/tsc --noEmit --incremental false`, que no se repitió. La compilación con `npm.cmd run dist` y las 42 vistas de `node .work/correos-vista/validar-html.cjs` pasaron. Se verificaron las tres variantes en HTML y texto plano sin realizar otro envío.
