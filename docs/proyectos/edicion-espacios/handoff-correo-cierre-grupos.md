# Avisos por correo al cerrar un grupo

## Decisión del 17 de diciembre de 2026

En Oracle del período corriente, la casilla «Avisar por correo a los alumnos inscritos, enlaces y docentes» inicia marcada. Se puede elegir **Cerrar y notificar**, desmarcar la casilla para **Cerrar sin correo** o **Cancelar**. Cancelar recibe el foco inicial. Con inscritos se conserva la segunda confirmación y se mantiene la decisión aunque el servidor detecte inscritos al intentar cerrar.

- Los alumnos siempre reciben «Cierre de grupos por proceso». El Back guarda ese motivo en cada aviso de alumno y vuelve a aplicarlo al enviar, incluso para registros anteriores que contengan el detalle docente.
- Los docentes y enlaces reciben el texto del campo **Motivo para docentes y enlaces**, que inicia con «Cierre de Grupo por Proceso». El aviso docente incluye en copia al contacto del departamento registrado en `AsistentesAdministrativos`. En pruebas se suprimen las copias.

El [borrado local en MSSQL](./borrado-grupos-investigacion.md) y el cierre de otros períodos quedan sin correo. La pantalla de resultado informa si los avisos quedaron en cola, cuántos destinatarios se omitieron o si hay que revisar la operación.

La casilla decide si se prepara el aviso. El Back determina el destino con el valor efectivo de `ENVIAR_CORREOS_PRUEBAS`. Si la variable está definida en el entorno del proceso, incluido el archivo `.env`, tiene prioridad sobre `dbo.ConfiguracionSiple`. El diálogo muestra la advertencia solo en modo de prueba y cada lote conserva el modo que tenía al cerrar el grupo.

## Evidencia de los flujos anteriores

- En SIPLE Old, `Siple2/Clases/Grupos.cs` llama a `GrupoCierre.cerrarGrupo` en `Controles/Modulos/CierreGrupos.cs`. Consulta inscritos y profesor, inserta avisos en SQL Server y después llama a `ORACLEDBA.SIPF1_BORRARGRUPO3`. El Back web anterior también dejaba avisos pendientes antes de conocer el resultado. Podía anunciar un cierre rechazado y repetir el aviso al profesor.
- Los [cambios de horario y espacio](./envio-correos.md) condicionan el envío a la decisión del usuario, al período corriente, al modo de pruebas y al resultado confirmado. Conservan su catálogo de motivos y su recuperación propia. El cierre usa las plantillas específicas `Cierre de Grupo` y `Cierre de Grupo PROFESOR`, con copia a la asistente para el aviso docente en modo normal.
- La plantilla de alumnos de SIPLE Old tenía una causa fija. Desde el 18 de diciembre, el [diseño de avisos académicos](./handoff-avisos-academicos.md) aplica «Cierre de grupos por proceso» al generar el correo de alumno. Docentes y enlaces conservan el detalle escapado para HTML.

## CONTRATO ACTUALIZADO

Módulo de edición de grupos, GraphQL. Las dos operaciones nuevas exigen sesión, permiso de edición y alcance sobre el grupo Oracle. El cierre mantiene la protección del grupo y los controles de inscritos. No hay fechas ni paginación.

```graphql
opcionesCorreoCierreGrupo(periodo: String!, clave: String!): OpcionesCorreoCierre!
borrarGrupoOracleConAviso(periodo: String!, clave: String!, confirmarInscritos: Boolean!, notificacion: DecisionCorreoCierreInput!): ResultadoCierreOracle!
```

- La consulta devuelve `elegible`, `pruebas` y `motivo`, obligatorios. La mutación recibe `enviar` y `pruebas` obligatorios. `motivo` admite nulo solo al omitir el envío. Si se pide correo, exige de 1 a 200 caracteres y vuelve a comprobar período y modo en Back. La indicación de pruebas del cliente sirve para detectar cambios de configuración.
- La respuesta contiene `estadoCorreo`, `destinatarios`, `omitidos` y `pruebas`, todos obligatorios. Los estados son `SIN_CORREO`, `SIN_DESTINATARIOS`, `ENCOLADA` y `REVISAR`. La mutación anterior `borrarGrupoOracle` conserva la respuesta booleana y el motivo fijo para el período elegible.
- Antes de cerrar, `CIERRE_MOTIVO_INVALIDO`, `CIERRE_CORREO_CAMBIO` y `CIERRE_AVISOS_NO_PREPARADOS` mantienen abierto el editor. `ORACLE_BORRADO_NO_CONFIRMADO` requiere comprobar el resultado institucional.

## Cola y recuperación

1. El Back consulta los inscritos, el profesor principal y los demás docentes asignados antes de que Oracle retire las relaciones. Agrupa por expediente y movimiento, limita a cinco las lecturas simultáneas de alumnos y cuenta las omisiones sin correo. Si la preparación falla, se detiene antes de ejecutar el cierre.
2. La inserción en `dbo.Notificaciones` prepara el lote con `CierreConfirmado=0` y `CorreoEnviado=0`. La activación del lote tras el éxito de Oracle asigna `-1` a los avisos reales y `-2` a las pruebas. El índice único protege el período, grupo, identificador de Oracle, expediente y movimiento confirmados.
3. Tanto en producción como en pruebas, el emisor general dirige los registros con `CorreoEnviado=-2` exclusivamente al buzón de pruebas y vacía CC y CCO. Se conservan los controles de período y de activación del lote. Tras la aceptación SMTP, se guarda `CorreoEnviado=1` y `Enviado=GETDATE()`. Un fallo de envío conserva `-2` para reintentar. El modo original del cierre se puede consultar en `CierrePruebas`. Los cierres reales con `-1` esperan un ciclo de producción.
4. No hay transacción compartida entre Oracle y MSSQL. Si falla la activación tras el cierre, la aplicación conserva el resultado del cierre y muestra `REVISAR`. Consultar la bitácora, el resultado institucional y el lote por `CierreIntento` antes de cualquier intervención. No repetir el cierre para reintentar un aviso. Los intentos sin confirmación quedan inactivos y requieren conciliación manual. El envío SMTP conserva las limitaciones del emisor general ante interrupciones.

## Instalación y pruebas

Aplicar primero `scripts/sql/notificaciones-cierre.sql` del Back en MSSQL. Instalar el Back en todas las instancias y después el Front. La migración agrega cuatro columnas opcionales y dos índices. El emisor conserva la lectura anterior si falta la migración. Para la ejecución automática revisar `DEMONIOS_FUNCIONANDO`, `ENVIAR_CORREOS_AUTOMATICAMENTE` y `ENVIAR_CORREOS_PRUEBAS`. El ciclo de envío corre cada diez minutos y espera al menos diez minutos desde la confirmación, salvo envío inmediato.

El 17 de diciembre pasaron los siguientes comandos de Back con Oracle y SMTP simulados. Se verificaron la consulta y mutación del Front, protección, confirmaciones, rechazo de Oracle, deduplicación, errores de preparación y activación, modo de pruebas, motivo, copias y regresión de espacios.

```powershell
node node_modules/typescript/bin/tsc --noEmit --incremental false
node pruebas/validate-borrado-oracle.cjs
node pruebas/validate-bitacora-borrado-oracle.cjs
node pruebas/validate-correo-cierre.cjs
node -r ts-node/register/transpile-only pruebas/validate-envio-correos-espacios.ts
git diff --check
```

El 17 de diciembre de 2026, tras ajustar el diálogo de PrimeNG, pasaron Angular, ESLint y 66 pruebas en Chrome Headless. Con anchos de 448 y 300 px se comprobó la separación entre la pregunta, la casilla, el aviso, el motivo y los botones al pie, sin desbordamiento horizontal ni recorte del motivo inicial. También se verificó el foco inicial en **Cancelar**. Se utilizó una entrada temporal de Karma con `zone.js/testing` y las dos suites indicadas. Se retiró la entrada al terminar.

```powershell
node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit
node node_modules/eslint/bin/eslint.js src/app/components/editar-grupo/editar-grupo.component.ts src/app/components/editar-grupo/editar-grupo.component.html src/app/components/editar-grupo/editar-grupo-dialog.component.ts src/app/components/editar-grupo/editar-grupo-dialog.component.html src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts
$env:CHROME_BIN = 'C:/Program Files/Google/Chrome/Application/chrome.exe'
node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadless --main=src/app/testing/correos-cierre-test-main.ts --ts-config=C:/SIPLE/siple-orquestador/.work/correos-cierre/tsconfig.spec.json --include=src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts --include=src/app/components/editar-grupo/editar-grupo-dialog.component.spec.ts --progress=false
git diff --check -- src/app/components/editar-grupo/editar-grupo.component.ts src/app/components/editar-grupo/editar-grupo.component.html src/app/components/editar-grupo/editar-grupo-dialog.component.ts src/app/components/editar-grupo/editar-grupo-dialog.component.html src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts src/app/components/editar-grupo/editar-grupo.component.css
```

El 17 de diciembre de 2026 se aplicó `scripts/sql/notificaciones-cierre.sql` mediante `mssql` en la base compartida autorizada. Se verificaron las cuatro columnas y ambos índices activos. Se mantuvo desactivado el envío automático. El comando `sqlcmd -S '.\SQLEXPRESS' -E -C -I -b -l 4 -d tempdb -i .work/correos-cierre/validar-estados.sql` pasó en SQL Express local con una tabla temporal y datos sintéticos. Se comprobaron la migración doble, los filtros en ambos modos, el cambio de período, la fecha de aceptación y la posibilidad de un cierre posterior a la simulación.

## Retiro de la simulación del 17 de diciembre de 2026

Se retiraron la excepción por grupo y período, la opción **Simular cierre** y el campo temporal `simulacion` de GraphQL. Confirmar el cierre vuelve a ejecutar la operación institucional para todos los grupos Oracle. El modo de pruebas solo afecta al correo. Los avisos de la simulación anterior conservan sus registros y el tratamiento de `-2`.

Al repetir los comandos de Back anteriores pasaron la compilación, las verificaciones con Oracle y SMTP simulados y `git diff --check`. Se verificó que el cierre usa el identificador institucional aunque los avisos sean de prueba.

Se repitieron los comandos de Front indicados arriba. Pasaron Angular, ESLint, `git diff --check` y las 67 pruebas de Chrome Headless, incluida la doble confirmación del cierre con inscritos y correo en modo de prueba.

## Validación del motivo por destinatario del 17 de diciembre de 2026

Pasaron los comandos de Back y Front indicados arriba, incluidas las 67 pruebas de Chrome Headless. Con SMTP simulado se verificó el texto fijo en las plantillas de alumno con frase antigua y con marcador, el detalle en el correo docente con copia al enlace y la protección del contenido de avisos pendientes. En SQL Express local, `sqlcmd -S '.\SQLEXPRESS' -E -C -I -b -l 4 -d tempdb -i .work/correos-cierre/validar-motivos.sql` confirmó que la inserción de un mismo lote preserva los dos motivos en una tabla temporal con datos ficticios.
