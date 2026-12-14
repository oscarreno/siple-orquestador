# Permisos de creación y edición de grupos

## Solicitud del 14 de diciembre de 2026

- Separar la habilitación de enlaces para crear y editar grupos.
- Intercambiar «Correo» y «Monitoreo de inscripciones» en Configuración de SIPLE2. Debajo de «Monitoreo de inscripciones», agregar «Creación y edición de grupos» con una fila por período, casillas para creación, edición, planeación y producción, y acciones para agregar y quitar períodos.
- Persistir la configuración en `dbo.ConfiguracionSiple` con prioridad para el valor de entorno cuando esté definido.

## Comportamiento acordado

- Las casillas abren y cierran manualmente cada operación por período. «Edición» aplica a cambios de espacios y horarios. Los cambios de otros datos del grupo conservan sus permisos vigentes.
- Una operación requiere su propia casilla activa y la casilla del origen correspondiente. «Planeación» corresponde a MSSQL y «Producción» a Oracle. Un período ausente queda cerrado para enlaces.
- La ventana aplica a enlaces. Los administradores conservan su acceso y CSI conserva su regla de edición vigente. Continúan aplicándose las comprobaciones por departamento.
- «Correo» se muestra debajo de «Procesos y caché». «Creación y edición de grupos para Enlaces» abre la columna derecha, encima de «Monitoreo de inscripciones». La configuración requiere rol de administrador.

## Persistencia y activación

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
