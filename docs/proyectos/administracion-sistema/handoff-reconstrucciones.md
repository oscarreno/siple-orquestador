# Reconstruir caché y catálogos desde Procesos

21 de diciembre de 2026 · Implementación local en Front y Back

## Avance por grupos

La barra de caché muestra el total de grupos de todos los periodos seleccionados. Se consultan las claves una vez por periodo antes del vaciado opcional y se reutilizan para reconstruir. La oferta y la demanda permanecen en el mensaje de etapa. El conteo de catálogos permanece en siete lecturas. Desplegar Front y Back juntos para que las unidades coincidan. La captura anterior del avance es histórica.

Verificación del 21 de diciembre de 2026. En Back, `node pruebas/validate-reconstrucciones.cjs` pasó con SQL, Oracle y sockets simulados. Dos periodos con dos y un grupo sumaron tres. Se comprobó el contador antes de cada lectura y al finalizar, además de cancelación, errores, roles y ejecución automática. `node node_modules/typescript/bin/tsc --noEmit --pretty false` pasó. En Front, `npm.cmd run build` pasó con advertencias de Browserslist y CommonJS de exceljs. Pendiente observar la barra durante la siguiente ejecución real autorizada. No se inició una reconstrucción real.

La pantalla de administradores en Configuración → Procesos incorpora dos acciones junto a los envíos de correo. El [contrato GraphQL](../../contratos/procesos-reconstrucciones.md) detalla los estados, permisos y límites. Las rutas HTTP que comentó el usuario en `src/routes/index.routes.ts` siguen inactivas.

[Vista de Procesos](./reconstrucciones-inicio.png) · [Avance de caché](./reconstrucciones-cache.png) · [Catálogos en móvil](./reconstrucciones-catalogos-movil.png) · [Confirmación de vaciado](./reconstrucciones-confirmacion.png)

## Funcionamiento

- **Reconstruir caché** actualiza grupos, oferta y demanda de los [periodos seleccionados](./configuracion-por-periodo.md). La casilla de vaciado inicia desactivada. Al activarla, la confirmación de PrimeNG explica que se vacía toda la caché y da foco a Cancelar. Si no hay periodos marcados, no se vacía.
- **Reconstruir catálogos** usa las siete lecturas del arranque del Back. Incluye asistentes administrativos, tipos de asistencia, niveles de exigencia, tipos de profesor, departamentos, periodos y nombres. Conserva la precarga paralela al iniciar el servidor. La recarga manual lee en secuencia y publica los siete resultados juntos. Si falla o se cancela, se mantienen los anteriores. Se actualizan las opciones de periodo de la pantalla sin descartar selecciones que siguen vigentes.
- `src/procesos/reconstrucciones.ts` coordina el inicio, el avance y la cancelación con `demonios.ts`, `Grupos.ts` y `Catalogos.ts`. Solo hay una reconstrucción activa por instancia. Un segundo inicio manual ya no interrumpe el primero. Se conservan los avisos del encabezado. La cancelación de caché conserva los cambios ya aplicados.
- En Front, `reconstrucciones.component` se integra con `procesos.component`, las tarjetas comparten `proceso-comun.css` y se precisa la ayuda en la configuración por periodo. El inicio, la consulta y la cancelación usan GraphQL con variables y sesión administrativa.

## Verificación del 19 de diciembre de 2026

En el Back pasaron estos comandos. La prueba de reconstrucciones emplea datos locales y simula conexiones y eventos.

```powershell
node node_modules/typescript/bin/tsc --noEmit --incremental false
node pruebas/validate-proceso-materias-inscritas.cjs
node pruebas/validate-proceso-planta-baja.cjs
git diff --check
node pruebas/validate-reconstrucciones.cjs
node -r ts-node/register/transpile-only pruebas/validate-configuracion-procesos.ts
node -r ts-node/register/transpile-only pruebas/validate-configuracion-autorizacion.ts
node -r ts-node/register/transpile-only pruebas/validate-configuracion-sistema.ts
npm.cmd run dist
node pruebas/validate-reconstrucciones.cjs --dist
node ../siple-orquestador/.work/validar-contrato-procesos.cjs
git status --short
```

Se comprobaron los once documentos GraphQL del Front contra el esquema compilado. Se simularon falta de permisos, cancelación antes del vaciado y durante una lectura, periodos sin seleccionar, error de base, solapamiento del programador y recuperación de los catálogos anteriores.

En el Front pasaron la compilación, ESLint y las 18 pruebas de Chrome Headless. Persisten las advertencias de Browserslist y ExcelJS.

```powershell
npm.cmd run build
node node_modules/eslint/bin/eslint.js src/app/models/procesos.ts src/app/modules/admin/pages/procesos/procesos.component.ts src/app/modules/admin/pages/procesos/procesos.component.html src/app/modules/admin/pages/procesos/procesos.component.spec.ts src/app/modules/admin/pages/procesos/envio-proceso.component.ts src/app/modules/admin/pages/procesos/reconstrucciones.component.ts src/app/modules/admin/pages/procesos/reconstrucciones.component.html src/app/modules/admin/pages/configuracion-sistema/configuracion-periodos.component.ts
node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadless --main=src/app/testing/procesos-test-main.ts --ts-config=C:/SIPLE/siple-orquestador/.work/procesos-front/tsconfig.spec.json --include=src/app/modules/admin/pages/procesos/procesos.component.spec.ts --progress=false
node ../siple-orquestador/.work/procesos-front/preparar-rec.cjs
git diff --check
git status --short -uall
```

En el orquestador se usó `node .work/procesos-front/validar-rec.cjs` para comprobar nueve vistas con datos simulados, a 360 y 1080 píxeles. Se comprobó el foco en Cancelar y que cerrar la confirmación conserva la casilla. Los scripts de `.work/` y la entrada de Karma son temporales.

## Pendiente de ambiente

No se ejecutaron reconstrucciones sobre datos reales ni se desplegó. Queda verificar en un ambiente de pruebas la selección de periodos de SQL Server, la lectura de grupos de Oracle y la recepción de los eventos en una sesión conectada. El avance en memoria se pierde si se reinicia el Back.
