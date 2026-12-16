# Permisos de creación y edición de grupos

## Carga semanal en el alta, 16 de diciembre de 2026

En **Permisos de grupos para Enlaces**, el interruptor **Obligar captura de horas según catálogo de materias** aplica a todos los períodos y a ambos orígenes. Es independiente de las casillas Crear y Editar. En Verano la carga semanal esperada es el doble de la del catálogo.

- Encendido por defecto (`SI`), impide guardar si las horas difieren.
- Apagado (`NO`), muestra la diferencia. El Enlace puede volver a la captura sin perder el borrador o guardar de todos modos.

El guardado automático usa `dbo.ConfiguracionSiple`, campo `OBLIGAR_HORAS_CATALOGO_ENLACES`. Si falta la fila, el Back aplica `SI` y la crea al primer cambio. La variable de entorno homónima conserva la prioridad habitual. Consultar el [contrato de alta y las pruebas](../alta-grupos/handoff-implementacion.md#carga-semanal-del-16-de-diciembre-de-2026).

## Permisos independientes por origen, 15 de diciembre de 2026

En la primera columna de Administración, debajo de [Configuración por período](./configuracion-por-periodo.md), cada período tiene dos acciones en Planeación (MSSQL) y dos en Producción (Oracle). Crear y Editar son independientes. Editar cubre espacios y horarios. Se conservan las validaciones por departamento y las reglas de otros perfiles. El estatus del período no concede permisos.

| Período de ejemplo | Planeación · Crear | Planeación · Editar | Producción · Crear | Producción · Editar |
| --- | --- | --- | --- | --- |
| PTEST | Sí | No | No | Sí |
| OTEST | Sí | Sí | Sí | No |

El nuevo formato de `PERMISOS_GRUPOS_ENLACES` en `dbo.ConfiguracionSiple` y en el valor opcional del entorno admite las 16 combinaciones. Cada período aparece una sola vez. Un período nuevo empieza con las cuatro casillas apagadas. Un período ausente queda cerrado. El entorno conserva prioridad sobre la lista completa.

```json
[{"periodo":"PTEST","planeacion":{"creacion":true,"edicion":false},"produccion":{"creacion":false,"edicion":true}}]
```

El Back acepta ambos formatos al leer. Para cada casilla anterior calcula la conjunción de acción y origen. Leer la lista no reescribe la base. Se rechazan períodos repetidos, valores no booleanos y filas incompletas o ambiguas.

### Despliegue y reversión

1. Se respaldó el valor plano de las dos reglas el 16 de diciembre a las 01:29:38 UTC (15 de diciembre a las 19:29 en Ciudad de México) en el archivo local excluido de Git `.work/permisos-clic/respaldo.json`. En ese momento solo existía la clave original. A las 01:30:14.581 UTC quedó registrada en MSSQL la clave `PERMISOS_GRUPOS_ENLACES_V2` contemplada por una versión local intermedia. La verificación posterior de solo lectura confirmó permisos equivalentes en ambas claves. La clave original permaneció intacta. La limpieza posterior se registra abajo.
2. Usar el Front y Back actualizados. Se retiró el bloqueo de edición y la variable de activación. La lectura convierte en memoria las reglas anteriores. El código final ignora V2 y guarda la lista completa en formato anidado con la clave `PERMISOS_GRUPOS_ENLACES`. Verificar que no siga ejecutándose la versión intermedia antes de editar.
3. Antes de reanudar producción tras una edición, usar el Back actualizado en todas las instancias o restaurar un valor compatible. El Back anterior rechaza el formato anidado al cargar la configuración. Comprobar los permisos efectivos tras recargar y con una sesión de Enlace. La validación integral con sesión real está pendiente.
4. Para volver al Back previo, suspender la edición, respaldar el valor actual, revisar las diferencias y recuperar la lista plana aprobada en la misma clave. Seis combinaciones carecen de representación plana. Si existe una configuración de entorno, revisar también su compatibilidad.

### Limpieza del 15 de diciembre de 2026

- **Se conserva** `PERMISOS_GRUPOS_ENLACES`. A las 01:31:54 UTC del 16 de diciembre ya contenía la matriz por origen. Antes de volver a un Back que solo admite reglas planas, conciliar el valor vigente con el respaldo original `.work/permisos-clic/respaldo.json`.
- **Se retiró** `PERMISOS_GRUPOS_ENLACES_V2` a las 01:34:17.438 UTC (19:34 en Ciudad de México). No se encontraron referencias en Front, Back ni módulos SQL visibles. La comparación con `leerPermisosGrupos` confirmó permisos equivalentes. Se verificó la copia privada `.work/permisos-clic/respaldo-v2.json` antes del borrado. Este respaldo corresponde únicamente a la fila temporal.
- Desde Back, `node -r ts-node/register/transpile-only` por entrada estándar ejecutó un DELETE parametrizado con `LOCK_TIMEOUT 0`, condicionado a los valores y fechas de ambas filas. OUTPUT devolvió exclusivamente la clave temporal. La relectura confirmó que quedó solo la original con los mismos datos y metadatos. No hubo cambios de esquema.

### Validación del 15 de diciembre de 2026

- Back pasó `node node_modules/typescript/bin/tsc --noEmit -p tsconfig.json`, `node -r ts-node/register/transpile-only pruebas/validate-configuracion-sistema.ts` y `node -r ts-node/register/transpile-only pruebas/validate-busqueda-espacios-oracle.ts`. Se verificaron las 16 combinaciones nuevas, las 16 entradas booleanas anteriores, la prioridad del entorno, el guardado en la clave original y los rechazos de datos inválidos.
- Front pasó `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` y `npm.cmd run preflight:css-vars`.
- En una copia aislada de Front con respuestas simuladas, `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/configuracion-autoguardado-verificacion.spec.ts --progress=false` pasó 9 de 9 casos. Se recorrieron las 16 combinaciones y se verificó el primer clic sobre el formato anterior, con lectura sin mutaciones y escritura al editar.
- En Back, `node -r ts-node/register/transpile-only` con un ensayo por entrada estándar ejecutó mediante `sqlcmd` el UPDATE generado sobre una tabla temporal en SQL Express local. Pasaron el guardado de permisos cruzados y el guardado de una lista vacía.
- `git diff --check` pasó en Front y Back con advertencias de fin de línea.

## Antecedentes del 14 de diciembre de 2026

- Separar la habilitación de enlaces para crear y editar grupos.
- Intercambiar «Correo» y «Monitoreo de inscripciones» en Configuración de SIPLE2. Debajo de «Monitoreo de inscripciones», agregar «Creación y edición de grupos» con una fila por período, casillas para creación, edición, planeación y producción, y acciones para agregar y quitar períodos.
- Persistir la configuración en `dbo.ConfiguracionSiple` con prioridad para el valor de entorno cuando esté definido.

### Comportamiento anterior

- Las casillas abren y cierran manualmente cada operación por período. «Edición» aplica a cambios de espacios y horarios. Los cambios de otros datos del grupo conservan sus permisos vigentes.
- Una operación requiere su propia casilla activa y la casilla del origen correspondiente. «Planeación» corresponde a MSSQL y «Producción» a Oracle. Un período ausente queda cerrado para enlaces.
- La ventana aplica a enlaces. Los administradores conservan su acceso y CSI conserva su regla de edición vigente. Continúan aplicándose las comprobaciones por departamento.
- «Correo» se muestra debajo de «Procesos y caché». «Creación y edición de grupos para Enlaces» abre la columna derecha, encima de «Monitoreo de inscripciones». La configuración requiere rol de administrador.

### Persistencia y activación anteriores

`PERMISOS_GRUPOS_ENLACES` guarda una lista JSON en `dbo.ConfiguracionSiple`. El mismo nombre en `.env` tiene prioridad sobre la lista completa. La pantalla muestra el origen efectivo y permite consultar las reglas activas cuando difieren de las guardadas. Un arreglo vacío como valor de entorno cierra ambas operaciones para enlaces.

```dotenv
PERMISOS_GRUPOS_ENLACES='[{"periodo":"P2027","creacion":true,"edicion":false,"planeacion":true,"produccion":false}]'
```

Este ejemplo abre el alta en Planeación para P2027. Para habilitar el guardado desde la pantalla, aplicar `scripts/sql/configuracion-siple-permisos-grupos.sql` en el repositorio Back. El script amplía `Valor` a `nvarchar(max)` e inicializa la nueva clave con los períodos cuyas ventanas estaban abiertas, habilitando ambas operaciones para ambos orígenes. Las ejecuciones sucesivas conservan la configuración guardada. Mientras falte la fila de la migración, el Back arranca con la configuración anterior y sigue respetando `.env`.

## Validación del 14 de diciembre de 2026

- Una consulta MSSQL de solo lectura reconstruyó y validó la configuración inicial para el período abierto detectado. El MSSQL institucional rechazó `FOR JSON`, por lo que el script usa `FOR XML PATH` para concatenar las filas.
- `ngc -p tsconfig.permisos-grupos.json --noEmit` compiló en integración ambos componentes de configuración. La prueba de Chrome con Karma verificó la posición de las tarjetas, la activación independiente, la incorporación y eliminación de un período y la vista de permisos efectivos de `.env`. Se ejecutó con `ng test --watch=false --browsers=ChromeHeadlessSinGpu --karma-config=karma.alta.conf.js --main=src/app/testing/permisos-grupos-main.ts --ts-config=tsconfig.permisos-grupos-spec.json --include=src/app/testing/permisos-grupos-visual.spec.ts --progress=false` en la copia de integración.
- `npm.cmd run build` compiló el Front oficial. En el Back oficial pasaron `.\node_modules\.bin\tsc.cmd --noEmit` y `node -r ts-node/register/transpile-only pruebas/<prueba>.ts` para `validate-configuracion-sistema`, `validate-configuracion-autorizacion`, `validate-configuracion-entorno`, `validate-busqueda-espacios-oracle`, `validate-alta-grupo` y `validate-flujo-alta`. Las pruebas simuladas cubrieron la prioridad de entorno, el cierre al retirar un período, el alcance administrativo, el alta por origen y el cierre de la búsqueda de espacios con alta todavía abierta. También cubrieron el rechazo de cambios de espacio por las rutas de guardado existentes y el paso de una edición de notas.
- Tras el reporte de arranque, una consulta de solo lectura confirmó que `PERMISOS_GRUPOS_ENLACES` era la única fila ausente. La inicialización corregida leyó 11 configuraciones y conservó el período habilitado anteriormente. Pasaron `tsc --noEmit`, `validate-configuracion-sistema`, `validate-configuracion-entorno`, `validate-configuracion-autorizacion` y `validate-flujo-alta` en el Back oficial.
- Tras el reporte al marcar una casilla, se aplicó `scripts/sql/configuracion-siple-permisos-grupos.sql` al MSSQL configurado por el Back. La verificación confirmó que `Valor` quedó como `nvarchar(max)` y que la fila nueva conserva el período habilitado. Se probó el `UPDATE` con una transacción que se revirtió al terminar la prueba.
- Se retiró la confirmación del guardado normal en Configuración. Se mantienen los errores y el aviso de prioridad de `.env`. Pasó `ngc -p tsconfig.permisos-grupos.json --noEmit` en la copia de integración con el archivo del Front oficial.
- Se movió «Creación y edición de grupos para Enlaces» encima de «Monitoreo de inscripciones». Se volvió a ejecutar la prueba de Chrome en la copia de integración y se verificó el nuevo orden.
