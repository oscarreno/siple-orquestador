# Correo de materias inscritas · 19 de diciembre de 2026

Se implementó en el Back el diseño institucional de los [correos de acceso](./handoff-correos-acceso.md) y los [avisos académicos](../edicion-espacios/handoff-avisos-academicos.md). La muestra ficticia de tres materias y veinte créditos está disponible para [escritorio](./materias-inscritas-escritorio.png) y [móvil](./materias-inscritas-movil.png). Queda pendiente la revisión en el buzón de pruebas.

## Presentación y alcance

- Los nombres de materias se muestran en mayúsculas en HTML y en texto plano. Se conservan los acentos que tenga el catálogo, sin agregar los que falten. Se pospone el catálogo complementario.
- El resumen muestra el periodo, la cantidad de materias y el total de créditos. Cada materia incluye grupo, créditos, área, idioma, tipo de asistencia, horarios y espacios. Las sesiones asíncronas se indican sin inventar horas.
- Se conserva el saludo para alumna y alumno. Si falta el dato se usa «Buen día» sin modificar el género del registro. El mensaje conserva la fecha de generación y dirige a Servicios ITESO para consultar la inscripción actualizada.
- El Centro de Soporte de Inscripciones, el chat y los teléfonos figuran primero. Fuera de las fechas del Calendario Escolar se indican la coordinación y la Dirección de Servicios Escolares.
- `src/correos/correoMateriasInscritas.ts` conserva el asunto configurado en `NotificacionesMachote` con los prefijos de periodo y expediente. El cuerpo ahora se mantiene en `src/correos/machotes/materiasInscritas.html`. El bloque opcional de documentos conserva la condición de solo licenciatura y requiere el marcador activo `{primeringreso}` en el machote de la base. La muestra se generó sin ese bloque.
- `src/correos/avisoMateriasInscritas.ts` prepara HTML y texto plano y comparte las imágenes CID y el formato de días y horas. Se mantuvieron las reglas de envío y registro. El asunto de la muestra usa un expediente y una descripción de ejemplo.

## Validación del 19 de diciembre de 2026

Pasaron estos comandos en el Back.

```powershell
node pruebas/validate-materias-inscritas.cjs --guardar ../siple-orquestador/.work/correos-vista
node pruebas/validate-aviso-acceso.cjs --guardar ../siple-orquestador/.work/correos-vista
node pruebas/validate-aviso-academico.cjs --guardar ../siple-orquestador/.work/correos-vista
node pruebas/validate-correo-cierre.cjs
node -r ts-node/register/transpile-only pruebas/validate-configuracion-correo.ts
node node_modules/typescript/bin/tsc --noEmit --incremental false
git diff --check
npm.cmd run dist
node pruebas/validate-materias-inscritas.cjs --dist
node ../siple-orquestador/.work/correos-vista/muestras-materias-20261219.cjs validar
node ../siple-orquestador/.work/correos-vista/muestras-materias-20261219.cjs entregar
```

En el orquestador, `node .work/correos-vista/validar-html.cjs` comprobó 78 vistas en Chrome, incluidas las de materias inscritas a 320, 360, 390, 430, 580 y 780 píxeles. Se revisaron las capturas y la versión de texto plano.

El emisor compilado de SIPLE pasó la simulación y SMTP aceptó un mensaje de prueba con código `250`, dirigido exclusivamente al buzón autorizado sin copias. Se usaron datos ficticios. No se invocó la ruta masiva, no se consultaron expedientes ni se modificaron la base de datos, la cola o la configuración. Quedan pendientes la verificación con datos de operación y el despliegue.

## Ajustes tipográficos del 19 de diciembre de 2026

Los nombres de materias se mantienen en mayúsculas y negrita. Se redujo su tamaño de 19 a 17 px y el interlineado de 25 a 23 px. Se revisaron las vistas de escritorio y móvil.

Las capturas reflejan el ajuste posterior al envío de la muestra. No se enviaron más correos. Pasaron nuevamente en el Back `node pruebas/validate-materias-inscritas.cjs --guardar ../siple-orquestador/.work/correos-vista`, `npm.cmd run dist`, `node pruebas/validate-materias-inscritas.cjs --dist` y `git diff --check`. En el orquestador, `node .work/correos-vista/validar-html.cjs` validó las 78 vistas.
