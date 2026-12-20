# Configuración por período

**Fecha:** 2026-12-15.

La primera columna reúne **Configuración por período** y **Permisos de grupos para Enlaces**. Al seleccionar un período se resalta su fila de permisos si existe. La segunda columna contiene **Procesos automáticos** y **Correo**. El [monitoreo de inscripciones](./monitoreo-inscripciones.md) se configura por período y en Procesos automáticos.

Los administradores pueden editar tres interruptores y el estatus (Planeación o Producción) con guardado automático. **Agregar período al catálogo desde Oracle** permite revisar fechas e identificador antes de pulsar **Agregar**. El [alta desde Oracle](./alta-periodo-oracle.md) crea el período y su configuración en Planeación con todos los interruptores apagados.

**Configurar un período que ya existe en MSSQL** crea únicamente la configuración faltante. Si el catálogo indica Producción, inicializa `EnProduccion` en 1. En los demás casos inicia en Planeación (0).

El código está preparado localmente. El selector usa el indicador existente. La columna temporal `Configuracion.Estatus` se eliminó el 15 de diciembre de 2026. Consultar la [bitácora de migración y reversión](./migracion-estatus-periodo.md).

## Campos y consumidores

| Campo | Comportamiento conservado |
| --- | --- |
| `Configuracion.EnProduccion` | Único campo que guarda el selector. Producción (1) usa Oracle y Planeación (0) usa SQL Server para la reconstrucción de caché y suscripciones por materia, UAB y departamento. Para filas configuradas solo 1 activa Producción. |
| `Configuracion.EnPruebas` | Se conserva sin editar. Las pruebas de correo se administran por separado. |
| `Configuracion.SeReconstruyeCacheAutomatico` | Incluye el período en la reconstrucción automática y en la [reconstrucción manual desde Procesos](./handoff-reconstrucciones.md). El programador continúa usando las opciones de Procesos y caché. |
| `Configuracion.MonitorearInscripciones` | Selecciona el período. Requiere procesos y monitoreo activos para consultar Oracle. |
| `Configuracion.PeriodoCorriendo` | Selecciona el período usado por correo automático, elegibilidad de correos de espacios, fotos programadas y el inicio de la consulta de reservas Oracle. También interviene en la ventana de edición de CSI. El lector legado sigue tomando la primera fila marcada cuando hay varias. |
| `Configuracion.EnlaceEditarEspacios` | Campo histórico conservado en Back. Se usa para inicializar permisos si falta `PERMISOS_GRUPOS_ENLACES` y en la validación heredada de CSI. La pantalla omite el campo al actualizar un período. |
| `Periodo.EstatusSIPLE2` | Los reportes de grupos y los flujos de alumnos reconocen Producción para elegir Oracle o priorizar el período, con las reglas preexistentes por pantalla y perfil. El chat aplica la regla de profesores de asignatura al valor exacto Planeación. Los consumidores reciben el valor efectivo de Configuracion o, si falta, el histórico de Periodo. Pruebas solo se conserva como dato histórico. |

Los interruptores se leen como activos únicamente con valor `1` y se guardan con `0` o `1`. La edición aplica solo los campos enviados y conserva los datos históricos no editados, incluidos los `NULL`. Al configurar una clave existente, Back bloquea su fila de catálogo para evitar altas duplicadas.

El Back consulta el estado actual para suscripciones y chat. Las consultas GraphQL del catálogo devuelven el estatus vigente. Front mantiene la respuesta de períodos hasta 15 segundos y la invalida al guardar un estatus desde esta sección. Las pantallas que ya tienen un período seleccionado lo actualizan al volver a cargar su catálogo.

## Edición de espacios y horarios

En Back, la revisión `5877b2a` usaba `PeriodoCorriendo` y `EnlaceEditarEspacios` para Enlaces y CSI. Desde `ca9b6fe` del 14 de diciembre de 2026, Enlaces requiere **Edición** y el origen correspondiente en `PERMISOS_GRUPOS_ENLACES` (Planeación para MSSQL o Producción para Oracle). Se mantiene la validación de departamento. La tabla de Enlaces es el único control de este permiso en la pantalla.

El 15 de diciembre de 2026 la base consultada tenía dos reglas de Enlaces con orígenes distintos y ningún usuario CSI. La validación residual en Back se conserva por compatibilidad. El interruptor histórico no distingue orígenes.

### Verificación del ajuste del 15 de diciembre de 2026

- Front pasó `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit`, `npm.cmd run preflight:css-vars` y `git diff --check`.
- En una copia aislada de Front con datos simulados, `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/configuracion-autoguardado-verificacion.spec.ts --progress=false` pasó 7 de 7 pruebas, incluidas distribución a 1180 y 360 px, selección y guardado de Edición.
- En Back pasó `node -r ts-node/register/transpile-only pruebas/validate-busqueda-espacios-oracle.ts` con datos sintéticos. Queda pendiente verificar en una sesión administrativa de pruebas la persistencia tras recargar y el acceso de Enlaces para cada origen.

## Dónde se llena `PeriodoOracle`

En SIPLE 1, **Abrir período** inserta la fila de `Periodo` sin `PeriodoOracle`. Cuando un flujo llama a `Grupos.getPeriodoOracle()` y la equivalencia aún no está en memoria, el método consulta `ORACLEDBA.V_SIPF1_PERIODOS` mediante `ClaveSiple`. Si obtiene un identificador numérico, actualiza `Periodo.PeriodoOracle` en SQL Server. El método retira el sufijo `R` antes de buscar y de guardar. [Alta en AbrirPeriodo.cs](https://github.com/oscarreno/siple-old/blob/master/Controles/Modulos/AbrirPeriodo.cs#L48-L65) · [Escritura en Grupos.cs](https://github.com/oscarreno/siple-old/blob/master/Clases/Grupos.cs#L620-L640)

Un recorrido visible es **Importar BD → Reservas**. Si el período no tiene identificador, ese flujo invoca `Grupos.getPeriodoOracle()`. La revisión fue estática y se corroboró en la copia de SIPLE 1 en `C:\SIPLE\Siple2`. [Llamada en ImportarBD.cs](https://github.com/oscarreno/siple-old/blob/master/Controles/Modulos/ImportarBD.cs#L355-L369)

En SIPLE Web, `importarPeriodoOracle` guarda `PeriodoEscolar_ID` en `dbo.Periodo.PeriodoOracle` al insertar la clave. Configurar una clave existente conserva su equivalencia. `Catalogos.construyePeriodos()` lee el identificador almacenado para el catálogo reciente y `Catalogos.getPeriodoOracle()` obtiene `PeriodoEscolar_ID` de Oracle para su respuesta.

## Contrato actualizado

- GraphQL `configuracionPeriodos: [ConfiguracionPeriodo!]!` devuelve el catálogo de administración con el indicador `configurado`. Los campos `nombre` y `estatusSiple2` pueden ser nulos. La clave y los indicadores son obligatorios. No hay fechas ni paginación.
- GraphQL `guardarConfiguracionPeriodo(periodo: String!, nuevo: Boolean!, cambios: CambiosConfiguracionPeriodo!): ConfiguracionPeriodo!` agrega o actualiza y devuelve la fila. Cada campo de `cambios` es opcional. El estatus acepta `PRODUCCION` o `PLANEACION`. El Back rechaza `PRUEBAS` y los tres indicadores retirados del formulario si se envían como cambios. Los nombres anteriores de lectura se conservan en GraphQL. Una clave inexistente o un alta duplicada se rechazan.
- Ambas operaciones requieren sesión con el rol `Administrador`. La migración de monitoreo ya se aplicó en la base compartida. Verificar primero el Back compatible con la matriz de permisos y después Front.

## Validación anterior a la unificación del 15 de diciembre de 2026

- Front pasó `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` y `npm.cmd run preflight:css-vars`, con cero variables CSS indefinidas.
- En una copia aislada de Front, `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/configuracion-periodos-verificacion.spec.ts` pasó tres casos con datos simulados. Verificó el orden de las secciones, los interruptores, la conservación del borrador al cancelar el descarte, el guardado de cambios y el alta desde el catálogo. Se ajustó el arranque de pruebas en esa copia para usar la ruta actual de Zone.js y limitar la compilación al caso seleccionado.
- Back pasó `node ./node_modules/typescript/bin/tsc --noEmit`, `node -r ts-node/register/transpile-only pruebas/validate-configuracion-autorizacion.ts` y `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts`.
- Desde Back, `node -r ts-node/register/transpile-only ../siple-orquestador/.work/configuracion-periodos/validar-periodos.cjs` verificó listado, autorización, edición parcial, conservación de `PeriodoOracle` y de campos nulos, alta, duplicado y período inexistente. Ejecutó las sentencias en tablas temporales de SQL Server con roles simulados.
- Una lectura de la conexión MSSQL del Back local devolvió 136 períodos, 18 de ellos configurados. La cuenta de conexión tiene permiso para insertar y actualizar `dbo.Configuracion` y actualizar `Periodo.EstatusSIPLE2`.
- Pendiente el recorrido de punta a punta con cuentas reales en un ambiente de pruebas. La revisión de las tablas instaladas fue de solo lectura.

## Guardado automático del 15 de diciembre de 2026

Los interruptores, el estatus y los cambios de permisos se aplican al cambiar el control. Agregar un período también se aplica con su propio botón de alta. Una hora, un intervalo o una lista de períodos se valida y se guarda al salir del campo o pulsar Enter. Cada control muestra su estado de guardado.

La pantalla confirma antes de cambiar el período corriente, quitar una fila de permisos de Enlaces o habilitar un flujo que puede enviar correos a destinatarios reales. Esto último incluye reactivar los procesos automáticos cuando el envío automático ya está habilitado y el modo de pruebas está apagado. Cancelar la confirmación deja el cambio pendiente, con opciones para confirmarlo o descartarlo. Si falla la petición, la captura queda disponible para reintentar.

Front usa las mutaciones existentes `guardarConfiguracionPeriodo` y `guardarConfiguracionSistema`. Los valores efectivos de entorno conservan prioridad sobre los valores de SQL Server.

- Front pasó `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` y `npm.cmd run preflight:css-vars`.
- Desde la copia aislada de Front, `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/configuracion-autoguardado-verificacion.spec.ts` pasó seis casos con datos simulados. Se comprobaron los interruptores y permisos, la validación y el guardado al salir o pulsar Enter, el reintento tras un error, la confirmación de correo y del período corriente, y el alta de un período.
- Se repitieron en Back `node -r ts-node/register/transpile-only pruebas/validate-configuracion-autorizacion.ts` y `node -r ts-node/register/transpile-only ../siple-orquestador/.work/configuracion-periodos/validar-periodos.cjs`. Pasaron las verificaciones de autorización y de persistencia con tablas temporales.
