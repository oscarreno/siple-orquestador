# Correos de acceso a SIPLE · 19 de diciembre de 2026

El 19 de diciembre de 2026 se aprobaron los diseños de confirmación de registro y actualización de contraseña. El Back ya incluye ambos diseños. Las muestras usan nombres y códigos ficticios.

| Correo | Escritorio | Móvil |
| --- | --- | --- |
| Confirmación de registro | [Vista de registro](./registro-escritorio.png) | [Registro en móvil](./registro-movil.png) |
| Solicitud de cambio de contraseña | [Vista de contraseña](./contrasena-escritorio.png) | [Contraseña en móvil](./contrasena-movil.png) |

## Flujo verificado

- Ambos correos se envían antes de la confirmación. La persona captura los cuatro dígitos en «Código de confirmación» en la pantalla de acceso y selecciona «Entrar». Los enlaces con token de los machotes anteriores estaban comentados y se retiraron.
- El registro conserva la bienvenida según el género disponible, el nombre preferido y el enlace al Aviso de Privacidad. El cambio de contraseña recuerda usar la nueva contraseña elegida y explica qué ocurre si se ignora el mensaje.
- El código se conserva como texto, incluso si empieza en cero. Se retiró del asunto del cambio de contraseña y se excluyó del texto de vista previa definido por la plantilla. El asunto se registra en la bitácora del emisor.
- El texto indica 15 minutos desde la solicitud, en concordancia con la vigencia efectiva observada en este entorno. La duración indicada en el machote es fija. La validación existente usa `MINUTOS_JWT` y no cambió en esta entrega.

## Integración

`src/correos/plantillaInstitucional.ts` y `src/correos/machotes/marco-iteso.html` comparten encabezado, pie e imágenes CID con los [avisos académicos](../edicion-espacios/handoff-avisos-academicos.md). Los cuerpos de registro y contraseña están en `confirmacionRegistro.html` y `reseteoPassword.html`. `src/correos/avisoAcceso.ts` prepara el asunto, el mensaje HTML y el texto plano. `npm.cmd run dist` incluye los machotes y los dos recursos gráficos. Los machotes completos personalizados de avisos académicos se conservan.

## Verificación

Pasaron los siguientes comandos del Back el 19 de diciembre de 2026.

```powershell
node pruebas/validate-aviso-acceso.cjs --guardar ../siple-orquestador/.work/correos-vista
node pruebas/validate-aviso-academico.cjs --guardar ../siple-orquestador/.work/correos-vista
node pruebas/validate-correo-cierre.cjs
node -r ts-node/register/transpile-only pruebas/validate-configuracion-correo.ts
node node_modules/typescript/bin/tsc --noEmit --incremental false
npm.cmd run dist
node pruebas/validate-aviso-acceso.cjs --dist
git diff --check
```

En el orquestador, `node .work/correos-vista/validar-html.cjs` verificó 72 vistas en Chrome, incluidas las dos nuevas plantillas a seis anchos de pantalla. Se revisaron las capturas y el texto plano.

Desde el Back se ejecutaron `node ../siple-orquestador/.work/correos-vista/muestras-acceso-20261219.cjs validar` y, con autorización del usuario, `node ../siple-orquestador/.work/correos-vista/muestras-acceso-20261219.cjs entregar`. El emisor de SIPLE usó el paquete compilado con datos ficticios. SMTP aceptó dos mensajes con código `250` e identificadores distintos, dirigidos exclusivamente al buzón de pruebas sin copias. No se solicitaron registros ni cambios de contraseña, no se modificó la cola y no se desplegó a producción. Queda pendiente revisar la recepción y presentación en el cliente de correo.
