# Configuración → Procesos

19 de diciembre de 2026 · Implementación local de Front y Back

La pantalla incluye también [reconstrucción de caché y catálogos](./handoff-reconstrucciones.md). Las rutas HTTP anteriores quedaron comentadas por el usuario. Las acciones de la pantalla usan GraphQL.

Se incorporó el envío manual del [correo de materias inscritas](../notificaciones/handoff-materias-inscritas.md). El [contrato GraphQL y las reglas del proceso](../../contratos/procesos-materias-inscritas.md) documentan la prioridad del modo elegido y el alcance de la cancelación. La segunda acción, [aviso de aulas en planta baja](../notificaciones/handoff-planta-baja.md), comparte el componente de envío y el seguimiento en `src/procesos/envioCorreos.ts`. Cada acción gestiona su propio periodo y avance. El resto de este documento corresponde a la entrega inicial de materias inscritas.

## Flujo

1. Un administrador entra en Configuración → Procesos. SIPLE selecciona el periodo corriente y activa «Envío a pruebas».
2. Puede seleccionar otro periodo. En pruebas se toman hasta 20 pendientes distintos y se redirigen al buzón de pruebas sin copias. Desmarcar la casilla muestra una advertencia y el inicio real requiere confirmación, incluso con el Panel de control en modo de pruebas.
3. El avance se consulta cada dos segundos durante el envío. Al volver a abrir la pantalla se recupera la ejecución de la instancia. Cancelar detiene los siguientes correos. El que ya esté en curso puede completarse. Al preparar otro lote se vuelve al modo de pruebas.

Vistas con datos simulados · [Inicio](./procesos-inicio.png) · [Advertencia en móvil](./procesos-advertencia-movil.png) · [Confirmación](./procesos-confirmacion.png) · [Avance](./procesos-avance.png)

## Integración

- El Front agrega el menú, la ruta protegida `administracion/procesos`, el modelo `src/app/models/procesos.ts` y el componente bajo `src/app/modules/admin/pages/procesos/`. Usa el cliente GraphQL existente con variables, controles PrimeNG y confirmación con foco inicial en Cancelar. Al cerrar el diálogo se conserva la captura.
- El Back extiende `configuracion-sistema.schema.graphql` y `queryConfiguracionSistema.ts`. `src/procesos/envioMateriasInscritas.ts` mantiene un único lote en memoria por instancia. `src/correos/correoMateriasInscritas.ts` filtra los pendientes y registra las entregas reales con sus materias en una transacción. El registro anterior usaba un recorrido asíncrono que podía terminar después de ejecutar el SQL.
- En `src/system/correo.ts` la decisión del proceso manual llega al transporte sin cambiar el Panel de control. Se detienen también los reintentos pendientes al cancelar. Un fallo de escritura en la bitácora CSV después de la aceptación SMTP ya no provoca otro envío.
- La ruta histórica de materias inscritas quedó deshabilitada. El acceso administrativo se realiza desde Procesos.

## Evidencia del 19 de diciembre de 2026

En el Back pasaron los siguientes comandos. La prueba del proceso usó sustitutos locales para el directorio de usuarios, Oracle, SQL Server y SMTP.

```powershell
node node_modules/typescript/bin/tsc --noEmit --incremental false
node pruebas/validate-materias-inscritas.cjs
node pruebas/validate-correo-cierre.cjs
node -r ts-node/register/transpile-only pruebas/validate-configuracion-correo.ts
node pruebas/validate-aviso-acceso.cjs
node -r ts-node/register/transpile-only pruebas/validate-envio-correos-espacios.ts
node pruebas/validate-proceso-materias-inscritas.cjs
npm.cmd run dist
node pruebas/validate-proceso-materias-inscritas.cjs --dist
node ../siple-orquestador/.work/validar-contrato-procesos.cjs
git diff --check
git status --short
```

Se verificaron las cuatro operaciones del Front contra el esquema compilado, el rechazo por rol, los modos opuestos al Panel de control, el límite de pruebas, la exclusión de duplicados, la cancelación antes y durante SMTP y los fallos simulados de correo y registro.

En el Front pasaron la compilación, ESLint y las nueve pruebas de Chrome Headless. La compilación conservó advertencias de Browserslist y ExcelJS. El arranque de Karma y los scripts de captura se usaron temporalmente para aislar las pruebas del componente.

```powershell
npm.cmd run build
node node_modules/eslint/bin/eslint.js src/app/app.menu.component.ts src/app/app-routing.module.ts src/app/models/procesos.ts src/app/modules/admin/pages/procesos/procesos.component.ts src/app/modules/admin/pages/procesos/procesos.component.html src/app/modules/admin/pages/procesos/procesos.component.spec.ts
node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadless --main=src/app/testing/procesos-test-main.ts --ts-config=C:/SIPLE/siple-orquestador/.work/procesos-front/tsconfig.spec.json --include=src/app/modules/admin/pages/procesos/procesos.component.spec.ts --progress=false
node ../siple-orquestador/.work/procesos-front/preparar.cjs
git diff --check
git status --short
```

En el orquestador, `node .work/procesos-front/validar.cjs` comprobó la interfaz a 360 y 1080 píxeles con datos simulados y el foco inicial de la confirmación. Los comandos que dependen de `.work/` corresponden a herramientas temporales de esta sesión.

## Pendiente de ambiente

No se desplegó ni se inició un envío a través del servidor real. Queda por validar en un ambiente de pruebas la sesión administrativa, la consulta de expedientes y la recepción en el buzón de pruebas. El estado de pantalla se pierde al reiniciar el Back. Los registros confirmados permiten excluir los envíos reales ya completados al iniciar el siguiente lote.
