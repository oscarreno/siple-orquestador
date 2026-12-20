# Aviso de aulas en planta baja · 19 de diciembre de 2026

Se renovó el recordatorio de inicio de periodo para docentes y se incorporó como segunda acción de [Configuración → Procesos](../administracion-sistema/handoff-procesos.md). El [contrato](../../contratos/procesos-planta-baja.md) documenta los filtros, el modo de pruebas, los permisos y la cancelación.

## Mensaje y operación

El aviso recuerda la prioridad de las necesidades de movilidad durante el periodo. Explica en qué caso se notificaría un traslado a una planta alta y cómo solicitar permanecer en planta baja. Los cambios concretos de aula siguen usando los [avisos académicos](../edicion-espacios/handoff-avisos-academicos.md).

- [Muestra para maestra en escritorio](./planta-baja-maestra.png) · [Muestra para maestro en móvil](./planta-baja-maestro-movil.png)
- [Pantalla de Procesos](./procesos-planta-baja.png) · [Confirmación de envío real](./procesos-planta-baja-confirmacion.png) · [Avance en móvil](./procesos-planta-baja-avance.png)

En el Back, `avisoPlantaBaja.ts` y `machotes/plantasBajas.html` usan el marco institucional, dos imágenes CID y texto plano. Se conserva el asunto de `NotificacionesMachote` con el prefijo del periodo. Las muestras usan un asunto de ejemplo. `correoPlantaBajaIniciopPeriodo.ts` reemplaza los lotes de hasta 100 docentes en copia oculta por un envío individual por expediente. Así se puede adaptar el saludo y cancelar entre mensajes. Esta decisión aumenta el número de mensajes y la duración del envío real.

El Front mantiene un catálogo de periodos compartido en `procesos.component.ts` y un componente `envio-proceso` por acción. Se reutiliza el control de avance del Back en `src/procesos/envioCorreos.ts`. El periodo, modo, confirmación, identificador y contadores de cada acción son independientes.

## Comprobaciones del 19 de diciembre de 2026

Pasaron los siguientes comandos en el Back. Se usaron datos simulados para Oracle, SQL Server y el transporte de las pruebas del proceso.

```powershell
node pruebas/validate-aviso-planta-baja.cjs --guardar ../siple-orquestador/.work/correos-vista
node pruebas/validate-proceso-materias-inscritas.cjs
node node_modules/typescript/bin/tsc --noEmit --incremental false
npm.cmd run dist
node pruebas/validate-aviso-planta-baja.cjs --dist
node pruebas/validate-proceso-planta-baja.cjs
node pruebas/validate-proceso-planta-baja.cjs --dist
node pruebas/validate-proceso-materias-inscritas.cjs --dist
node pruebas/validate-materias-inscritas.cjs --dist
node -r ts-node/register/transpile-only pruebas/validate-configuracion-correo.ts
node pruebas/validate-correo-cierre.cjs
node ../siple-orquestador/.work/validar-contrato-procesos.cjs
node ../siple-orquestador/.work/correos-vista/muestras-planta-baja-20261219.cjs validar
node ../siple-orquestador/.work/correos-vista/muestras-planta-baja-20261219.cjs entregar
git diff --check
git status --short
```

Las siete operaciones del Front se validaron contra el esquema compilado. La prueba de integración cubre el rol, los filtros de la consulta, los modos opuestos al Panel de control, la muestra de 20, la exclusión de duplicados, la cancelación, la reanudación y los fallos de entrega o registro. La simulación de las dos muestras comprobó el destino antes del envío autorizado. El emisor de SIPLE recibió dos respuestas SMTP `250`, una por saludo, con un único buzón de pruebas y sin copias.

Pasaron la compilación del Front, ESLint y 12 pruebas en Chrome Headless. Se mantienen los avisos de Browserslist y ExcelJS.

```powershell
npm.cmd run build
node node_modules/eslint/bin/eslint.js src/app/models/procesos.ts src/app/modules/admin/pages/procesos/procesos.component.ts src/app/modules/admin/pages/procesos/procesos.component.html src/app/modules/admin/pages/procesos/procesos.component.spec.ts src/app/modules/admin/pages/procesos/envio-proceso.component.ts src/app/modules/admin/pages/procesos/envio-proceso.component.html
node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadless --main=src/app/testing/procesos-test-main.ts --ts-config=C:/SIPLE/siple-orquestador/.work/procesos-front/tsconfig.spec.json --include=src/app/modules/admin/pages/procesos/procesos.component.spec.ts --progress=false
node ../siple-orquestador/.work/procesos-front/preparar-planta.cjs
git diff --check
git status --short
```

En el orquestador, `node .work/correos-vista/validar-html.cjs` verificó 96 vistas, incluidas las tres variantes del saludo a seis anchos. `node .work/procesos-front/validar-planta.cjs` comprobó las pantallas a 360 y 1080 píxeles y el foco inicial en Cancelar. La entrada de Karma y los scripts de `.work/` son herramientas temporales de esta sesión.

## Advertencia de reasignación · 19 de diciembre de 2026

Después de las muestras se agregó al recuadro de Coordinación Docente la advertencia de que, sin aviso, el grupo podría recibir un aula en planta alta. Las capturas reflejan este ajuste. No se enviaron nuevos correos.

En el Back pasaron `node pruebas/validate-aviso-planta-baja.cjs --guardar ../siple-orquestador/.work/correos-vista`, `npm.cmd run dist`, `node pruebas/validate-aviso-planta-baja.cjs --dist` y `git diff --check`. La prueba comprueba el texto en HTML y texto plano para los tres saludos. En el orquestador, `node .work/correos-vista/validar-html.cjs` validó las 96 vistas.

## Pendiente de ambiente

No se desplegó ni se ejecutó el proceso masivo. Antes de usarlo en producción queda verificar la selección de destinatarios contra la réplica real y la recepción de las muestras en el cliente de correo. Revisar los consumidores de la ruta histórica porque ahora requiere sesión de administrador.
