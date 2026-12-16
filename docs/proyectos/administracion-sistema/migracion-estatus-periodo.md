# Estatus de períodos y registro de cambios

## Decisión final del 15 de diciembre de 2026

La versión preparada usa `dbo.Configuracion.EnProduccion` como indicador operativo. La columna temporal `Configuracion.Estatus` se eliminó con autorización del usuario. No ejecutar el ALTER ni copiar datos. Ambos scripts quedaron archivados fuera del Back en `.work/cierre-periodos/`. Se conservan `Periodo.Estatus`, `PeriodoOracle` y el valor histórico `Periodo.EstatusSIPLE2` para las claves sin fila de configuración.

## Bitácora del 15 de diciembre de 2026

| Entorno | Acción | Resultado |
| --- | --- | --- |
| MSSQL compartido | Inspección de solo lectura | 136 períodos, 18 configurados y consistentes en Producción. Sin fila de configuración hay 65 en Producción, 36 en Pruebas y 17 sin estatus. |
| Producción | Alta de columna autorizada en baja actividad | AGREGADA el 15 de diciembre a las 19:02 de Ciudad de México. Sin copia de datos, eliminaciones ni publicación. |
| SQL Express local | Ensayo con tablas temporales y datos sintéticos | Alta de columna, segunda ejecución sin cambios, inventario, copia, reversión y rechazo de reversión tras edición posterior. |

El [contrato de configuración](./configuracion-por-periodo.md) distingue el estatus web de `Periodo.Estatus` numérico y de `PeriodoOracle`, que usa SIPLE OLD. La revisión del código de OLD y de los módulos SQL visibles no mostró dependencia directa de los campos retirados del formulario. Se conservan todas las columnas. `EnlaceEditarEspacios` mantiene consumidores de compatibilidad.

## Ejecución de esquema en producción

El 2026-12-16 a las 01:02:17.222 UTC se ejecutó una vez `scripts/sql/periodo-estatus-columna.sql` de Back en una conexión dedicada con `mssql`, autocommit y `LOCK_TIMEOUT 0`. El resultado fue `AGREGADA`. SHA-256 del script ejecutado `d03eb4228da896b482a97e6ffdf6a93d0ca272e92ea34660e9311e49684de704`.

- Verificación inmediata y desde otra conexión a las 01:02:32.821 UTC. La tabla pasó de siete a ocho columnas. `dbo.Configuracion.Estatus` es `varchar(15) NULL` sin valor predeterminado. Las 18 filas tienen NULL.
- La huella SHA-256 del JSON de las siete columnas originales ordenadas por Id y de Clave, Estatus, EstatusSIPLE2 y PeriodoOracle ordenados por Clave fue idéntica en las tres lecturas, `525d3deb3515667b496b597fe831f8b415e2335adc0bfa2e7fe08a6bc916d68d`. Se conservaron 136 períodos y 18 configuraciones.
- Las lecturas SQL devolvieron 16 períodos de catálogo reciente y 2 para caché automática. Pendiente verificar la aplicación publicada con sesión real. No se ejecutó el script de datos. La columna quedó vacía hasta su retirada.

## Retirada de la columna temporal

El 15 de diciembre de 2026 a las 20:26:06 de Ciudad de México (2026-12-16 02:26:06.571 UTC) se ejecutó `ALTER TABLE dbo.Configuracion DROP COLUMN Estatus` en producción con autorización explícita, autocommit y `LOCK_TIMEOUT 0`. Se verificó que la columna era nullable, estaba vacía y carecía de dependencias detectables. La tabla volvió de ocho a siete columnas. La huella SHA-256 antes y después coincidió con la línea base anterior al alta. Se conservaron las 18 filas de configuración y los 136 períodos. Para revertir la retirada, la definición original era `varchar(15) NULL` sin valor predeterminado. No había datos que restaurar.

## Entrega para publicación

El usuario realiza la publicación. Actualizar primero el Back y después Front. La base ya contiene [permisos por origen](./permisos-creacion-edicion-grupos.md). El lector del commit de referencia `43a7227` rechaza el JSON actual. Comprobar el inicio y las consultas de configuración antes de abrir el acceso. Para volver al lector anterior hay que conciliar los permisos con el respaldo plano, además de revisar los cambios de EnProduccion posteriores al corte.

## Comprobaciones finales del 15 de diciembre de 2026

- En Back, `node -r ts-node/register/transpile-only pruebas/validate-estatus-periodo-local.cjs --anterior` y `node -r ts-node/register/transpile-only pruebas/validate-estatus-periodo-local.cjs` pasaron en SQL Express local con y sin la columna residual. Se comprobó el cambio en ambos sentidos, altas, lecturas históricas y conservación de los demás campos.
- Pasaron `node -r ts-node/register/transpile-only pruebas/validate-configuracion-sistema.ts` y `node -r ts-node/register/transpile-only pruebas/validate-busqueda-espacios-oracle.ts`.
- En Back, `node -r ts-node/register/transpile-only` con verificación por entrada estándar leyó sin editar MSSQL. El servicio de configuración cargó dos reglas y se consultaron 136 períodos, 18 configurados en Producción y 16 de catálogo reciente. Coincidieron las lecturas de administración, catálogo individual y suscripciones en la muestra.
- Compilación aislada de Back correcta con `node node_modules/typescript/bin/tsc -p tsconfig.json --outDir "C:/SIPLE/siple-orquestador/.work/publicacion-20261215-2008/back/dist" --sourceMap false` y `node node_modules/copyfiles/copyfiles --up 1 "src/graphql/schema/*" "src/public/*.html" "C:/SIPLE/siple-orquestador/.work/publicacion-20261215-2008/back/dist"`.
- Front pasó `npm.cmd run build -- --output-path "C:/SIPLE/siple-orquestador/.work/publicacion-20261215-2008/front"` tras permitir la escritura de la caché Angular. Advertencias de compatibilidad de navegadores y optimización de ExcelJS.
- `git diff --check` pasó en Back, Front y orquestador. Pendiente comprobar el servicio desplegado con sesión real. Las pruebas locales no arrancaron el servidor de producción.
