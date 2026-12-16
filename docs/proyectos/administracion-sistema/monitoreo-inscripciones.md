# Monitoreo de inscripciones por período

## Contrato del 15 de diciembre de 2026

En [Configuración por período](./configuracion-por-periodo.md), **Incluir en el monitoreo de inscripciones** sigue al interruptor de caché. GraphQL expone `monitorearInscripciones` en la consulta y en los cambios del período. La mutación administrativa guarda únicamente el campo enviado y recarga la selección tras confirmar la escritura. Las altas nacen desmarcadas.

En **Procesos automáticos**, **Monitorear inscripciones** controla `ConfiguracionSiple.MONITOREAR_INSCRIPCIONES`. El intervalo global conserva `MONITOREAR_INSCRIPCION_CADA_SEGUNDOS` (1 a 86400 segundos). Correo queda debajo del mismo panel.

El Back consulta Oracle solo si `DEMONIOS_FUNCIONANDO` y `MONITOREAR_INSCRIPCIONES` valen `SI` y hay períodos seleccionados. La selección se conserva al pausar el proceso. La selección procede exclusivamente de `dbo.Configuracion.MonitorearInscripciones`. La lista anterior ya no se expone en GraphQL ni se acepta desde el entorno. Se conserva la prioridad del entorno para el interruptor general y los segundos.

## Bitácora de MSSQL compartido

El 15 de diciembre de 2026 a las 20:39:38 de Ciudad de México (16 de diciembre, 02:39:38 UTC), con autorización del usuario, se ejecutó `scripts/sql/monitoreo-inscripciones.sql` del Back mediante `mssql` en conexión dedicada con autocommit y `LOCK_TIMEOUT 0`. SHA-256 del script `1d1c38e4ba74c25d166522388cf0cbb3c23562f3630ac0a8f5af5ef6d8e7d90a`.

| Objeto | Antes | Después |
| --- | --- | --- |
| `dbo.Configuracion.MonitorearInscripciones` | Ausente | `bit NOT NULL DEFAULT (0)` |
| Selección inicial | Lista anterior con P2027 | P2027, Id 32, pasó de 0 a 1. Los otros 17 quedaron en 0 |
| `MONITOREAR_INSCRIPCIONES` | Ausente | SI |
| `MONITOREAR_INSCRIPCION_CADA_SEGUNDOS` | 30 | 30 |
| `MONITOREAR_INSCRIPCION_PERIODO` en tabla | P2027 | P2027 al migrar. Retirada posteriormente |
| `DEMONIOS_FUNCIONANDO` | SI | SI |

La huella de los siete campos anteriores de Configuracion y los campos comprobados de los 136 períodos coincidió antes y después con la [línea base](./migracion-estatus-periodo.md). El Back actualizado confirmó por lectura que P2027 es el único período efectivo, con intervalo de 30 segundos. No se ejecutaron consultas operativas de inscripción en Oracle durante la comprobación.

## Retirada de la lista anterior

El 15 de diciembre de 2026 a las 21:06:20 de Ciudad de México (16 de diciembre, 03:06:20.650 UTC) se retiró exclusivamente la fila `MONITOREAR_INSCRIPCION_PERIODO` de MSSQL compartido. Se verificó el respaldo local privado `.work/retiro-monitor/respaldo.json`. El DELETE parametrizado con `LOCK_TIMEOUT 0` comprobó la clave, el valor, la fecha de modificación, P2027 como único período seleccionado, el interruptor y los segundos. OUTPUT confirmó una fila. Se verificó que las demás opciones del monitor y los indicadores por período no cambiaron.

El inicializador y el antiguo script de alta ya no generan la lista. El script de migración se adaptó después de la ejecución inicial para admitir instalaciones sin lista y conservar la importación de instalaciones antiguas. La huella anterior corresponde a la versión ejecutada originalmente.

Después de la limpieza pasaron de nuevo las comprobaciones de TypeScript y Angular sin emisión, los siete validadores de configuración y monitoreo, las diez pruebas de Chrome y `node pruebas/validate-migracion-monitoreo-local.cjs`. También pasó `node --check scripts/inicializar-configuracion-siple.cjs`. Con `node -r ts-node/register/transpile-only` por entrada estándar se probó la lectura con un valor de entorno anterior simulado y sin él. El Back actualizado detectó solo P2027 con intervalo de 30 segundos en ambas comprobaciones.

## Publicación y reversión

El usuario publica Back y después Front. La base compartida ya tiene la migración aplicada. En otro ambiente aplicar el script antes de iniciar el Back actualizado. La clave global evita volver a importar la lista al repetirlo. Comprobar el entorno del servidor y la selección efectiva. Evitar ediciones desde el cliente anterior durante el corte.

Para una pausa inmediata en la versión nueva, desactivar **Monitorear inscripciones**. Para volver a una versión que requiere la lista, respaldar la selección actual y restaurar la clave retirada antes de arrancar ese Back. Conciliar el respaldo con las ediciones posteriores. La lista no se sincroniza después del corte. Si debe seguir pausado el monitor anterior, dejar vacía su lista efectiva, pues esa versión no respeta el interruptor general. Conservar la columna y la clave nuevas sin uso. Revisar también la [compatibilidad de los permisos de Enlaces](./permisos-creacion-edicion-grupos.md).

## Validación del 15 de diciembre de 2026

- En SQL Express local, `node .work/monitoreo-periodos/nuevo/siple-backTS/pruebas/validate-migracion-monitoreo-local.cjs` desde el orquestador pasó con cero, uno y varios períodos, clave desconocida y repetición. Se incluyó la prueba en Back.
- En Back pasaron `node -r ts-node/register/transpile-only pruebas/validate-estatus-periodo-local.cjs --anterior` y el mismo comando sin `--anterior` con tablas temporales. Ambos esquemas incluyen el indicador del monitor.
- Pasaron `node -r ts-node/register/transpile-only pruebas/validate-monitoreo-inscripciones.ts` y `node -r ts-node/register/transpile-only pruebas/validate-configuracion-<caso>.ts` para autorización, correo, entorno, GraphQL, procesos y sistema (`autorizacion`, `correo`, `entorno`, `graphql-entorno`, `procesos`, `sistema`). Se comprobaron pausa, reactivación, selección múltiple, cambios de intervalo, aislamiento de caché y permisos con dependencias simuladas.
- Back pasó `node node_modules/typescript/bin/tsc --noEmit -p tsconfig.json` y la compilación aislada con `node node_modules/typescript/bin/tsc -p tsconfig.json --outDir "C:/SIPLE/siple-orquestador/.work/monitoreo-periodos/build/back/dist" --sourceMap false` y `node node_modules/copyfiles/copyfiles --up 1 "src/graphql/schema/*" "src/public/*.html" "C:/SIPLE/siple-orquestador/.work/monitoreo-periodos/build/back/dist"`.
- Front pasó `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` y `npm.cmd run build -- --output-path "C:/SIPLE/siple-orquestador/.work/monitoreo-periodos/build/front"` con advertencias de navegadores y ExcelJS.
- En la copia aislada del Front, `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/configuracion-autoguardado-verificacion.spec.ts --progress=false` pasó 10 de 10 pruebas en Chrome con servicios simulados. Pendiente verificar el servicio publicado con sesión administrativa real.
