# Alta de períodos desde Oracle

## Funcionamiento aprobado el 15 de diciembre de 2026

En [Configuración por período](./configuracion-por-periodo.md), el administrador selecciona una clave, revisa las fechas y el identificador y pulsa **Agregar**. Al terminar queda seleccionado el período nuevo. También queda disponible para asignar permisos de Enlaces, sin otorgarlos automáticamente.

- `periodosDisponiblesOracle` cruza `ORACLEDBA.V_SIPF1_PERIODOS` con `S_PERIODOESCOLAR` por `PeriodoEscolar_ID`. Ofrece Primavera, Verano y Otoño ordinarios (ciclos 1, 2 y 3, tipo de evaluación 1). Excluye claves ambiguas, fechas inválidas, claves ya configuradas y claves o identificadores registrados en MSSQL. Presenta primero los próximos períodos y después los históricos.
- `importarPeriodoOracle(seleccion: SeleccionPeriodoOracle!)` vuelve a consultar Oracle antes de abrir la transacción en MSSQL. Si cambiaron el identificador o las fechas, se debe actualizar la lista y revisar la selección. Ambas operaciones exigen administrador.
- Back comprueba duplicados con `UPDLOCK, HOLDLOCK, NOWAIT`. Inserta en `dbo.Periodo` la clave, nombre, año, tipo, fechas, `PeriodoOracle` y `Estatus = 1` por compatibilidad histórica. Omite `EstatusSIPLE2`. En `dbo.Configuracion` inicializa en cero `EnProduccion`, `EnPruebas`, `PeriodoCorriendo`, `SeReconstruyeCacheAutomatico`, `MonitorearInscripciones` y `EnlaceEditarEspacios`.
- Si falla una inserción se revierte el alta completa. Tras confirmar se actualiza el catálogo reciente. Un fallo al refrescar la caché se registra sin repetir las inserciones.

## Verificación del 15 de diciembre de 2026

La consulta de solo lectura devolvió 165 candidatos. Para O2027 eligió 474 y excluyó 4508 (evaluación 5). P2027 ya existía en MSSQL. Las escrituras se probaron en tablas temporales de SQL Express local. Se comprobaron fechas, nombre Otoño, valores iniciales, duplicados por clave e identificador y reversión al fallar la segunda inserción. También se verificaron autorización, ambigüedad y cambios en la selección con datos simulados.

Comandos satisfactorios en Back

```powershell
node node_modules/typescript/bin/tsc --noEmit -p tsconfig.json
node -r ts-node/register/transpile-only pruebas/validate-alta-periodo-oracle.cjs
node -r ts-node/register/transpile-only pruebas/validate-estatus-periodo-local.cjs --anterior
node -r ts-node/register/transpile-only pruebas/validate-estatus-periodo-local.cjs
foreach($test in (Get-ChildItem pruebas/validate-configuracion-*.ts), (Get-Item pruebas/validate-monitoreo-inscripciones.ts)) {foreach($file in $test){ Write-Output $file.Name; node -r ts-node/register/transpile-only $file.FullName; if ($LASTEXITCODE -ne 0) {exit 1} }}
node node_modules/typescript/bin/tsc -p tsconfig.json --outDir "C:/SIPLE/siple-orquestador/.work/alta-oracle/build/back/dist" --sourceMap false
if ($LASTEXITCODE -ne 0) { exit 1 }
node node_modules/copyfiles/copyfiles --up 1 "src/graphql/schema/*" "src/public/*.html" "C:/SIPLE/siple-orquestador/.work/alta-oracle/build/back/dist"
git diff --check
```

Front compiló con avisos de navegadores y CommonJS de ExcelJS. Pasaron los siguientes comandos

```powershell
node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit
npm.cmd run build -- --output-path "C:/SIPLE/siple-orquestador/.work/alta-oracle/build/front"
git diff --check
```

En la copia aislada de Front en `.work/configuracion-periodos/verificacion-front` pasaron 11 de 11 casos con respuestas simuladas, incluidos selección, envío, estado inicial y configuración de una clave existente.

```powershell
node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/configuracion-autoguardado-verificacion.spec.ts --progress=false
```

## Publicación pendiente

Publicar Back antes de Front. No se requiere migración. No se importó ningún período en la base compartida. Para verificar el despliegue, consultar el selector y revisar una vista previa. Reservar la prueba de escritura para el primer período que se quiera incorporar. Volver a la versión anterior del código conserva las altas ya confirmadas.
