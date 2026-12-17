# Borrado de grupos por origen

El [flujo de correo del 17 de diciembre de 2026](./handoff-correo-cierre-grupos.md) actualiza el cierre Oracle. La preparación de avisos queda separada de la autorización de envío. El borrado local de Planeación se conserva.

Fecha: 2026-11-25. Estado: implementación local de MSSQL y del flujo Oracle de SIPLE 1; validación integrada pendiente.

El usuario indicó que el botón de Generales debe actuar sobre el origen del grupo. En MSSQL corresponde al borrado local de SIPLE 1. En Oracle corresponde al cierre institucional, con la preparación de notificaciones de alumnos y profesor del flujo anterior. La confirmación del botón debe tener Cancelar como opción predeterminada.

En lectura de metadatos de Oracle se comprobó que `ORACLEDBA.SIPF1_BORRARGRUPO3` recibe `PGRUPOID` numérico y devuelve `VARCHAR2`. Su código elimina inscripciones y otras relaciones antes de eliminar el grupo. Cuando existen calificaciones, rechaza el borrado. En su manejador genérico de excepciones registra el error, ejecuta `COMMIT` y devuelve el mensaje acumulado, de modo que puede persistir una operación parcial. El texto devuelto por sí solo no permite considerar que todos los pasos se aplicaron correctamente.

El usuario estableció que el borrado debe ser completo o no aplicarse. `SIPF1_BORRARGRUPO3` no satisface ese requisito porque confirma cambios dentro de la función, incluso en una excepción. Envolverla con `withTransaction` o comprobar después el resultado no revierte los cambios confirmados. Para Oracle se requiere una operación de borrado transaccional que replique las validaciones y los pasos necesarios sin confirmar internamente, permita revertir cualquier fallo y confirme solo cuando todo el borrado haya terminado. Debe comprobarse en un ambiente de prueba, incluida una falla posterior a la eliminación de inscripciones. La lectura realizada fue de metadatos y código de la función, sin invocarla ni borrar grupos.

La sesión Oracle disponible no mostró privilegios directos o mediante roles activos sobre las tablas de borrado, ni privilegios `DELETE ANY TABLE`, `INSERT ANY TABLE`, `CREATE PROCEDURE` o `CREATE ANY PROCEDURE`. El usuario confirmó que solo puede utilizar los recursos proporcionados por TI que ya están en SIPLE 1. La propuesta de una función nueva queda descartada bajo esa condición.

SIPLE 1 invoca `SIPF1_BORRARGRUPO3` y conserva una referencia comentada a `SIPF1_BORRARGRUPO`. La lectura de `ALL_SOURCE` encontró dos sentencias `COMMIT` en la primera y una en la segunda. Por tanto, la primera no garantiza la reversión exigida ante excepciones y la segunda requiere examinar su comportamiento completo antes de considerarla una alternativa. Las consultas fueron de solo lectura.

La revisión posterior de `SIPF1_BORRARGRUPO` muestra que confirma al terminar y propaga las excepciones. Sin embargo, sus condiciones de estado de inscripción difieren de la función usada por SIPLE 1 y omite varias eliminaciones y el registro histórico que realiza `SIPF1_BORRARGRUPO3`. No se ha comprobado su equivalencia ni se ha ejecutado ninguna de las dos.

La búsqueda de código visible en Oracle encontró también `SIPF1_BORRARGRUPO2`. Su manejador genérico de errores registra la falla y ejecuta `COMMIT`, por lo que tampoco permite garantizar la reversión completa. La inspección de estos objetos fue exclusivamente de lectura.

Se buscó además código visible que borre las relaciones auxiliares o inserte el histórico de cierre. La consulta devolvió `SIPF1_BORRARGRUPO3` y `SIPF1_ALTAGRUPO2`. Este último es el procedimiento de alta o actualización, elimina algunas relaciones durante su proceso y contiene confirmaciones internas. La revisión no identificó en esos resultados una operación equivalente al cierre completo que pueda revertirse desde el llamador.

Una búsqueda adicional en `ALL_SOURCE` de sentencias que eliminan directamente registros de `S_GRUPO` devolvió las tres rutinas `SIPF1_BORRARGRUPO`, `SIPF1_BORRARGRUPO2` y `SIPF1_BORRARGRUPO3`. No se invocaron. La búsqueda no demuestra que no existan llamadas dinámicas u otros mecanismos no visibles para esta cuenta.

Las notificaciones del flujo anterior se almacenan en SQL Server, mientras el cierre institucional se realiza en Oracle. Debe diseñarse su coordinación y recuperación para que reflejen un cierre confirmado, sin presentar como atómica una transacción entre las dos bases que no comparte un mecanismo de transacción distribuida. Una respuesta de red perdida también requiere consulta del estado del mismo intento.

En MSSQL, el flujo anterior retira las relaciones y el grupo, repone las disponibilidades que correspondan, registra bitácora y recalcula espacios cuando se usa plantilla 99. Los cambios persistentes necesarios deben confirmarse o revertirse como una unidad. Se debe conservar la protección de grupos y verificar el comportamiento transaccional y las actualizaciones de caché del sistema actual.

## Avance local de MSSQL

El Back incorpora la mutación autenticada `borrarGrupoSiple` y una transacción que comprueba la protección, elimina el grupo y sus relaciones, restituye las disponibilidades, registra la bitácora y recalcula los espacios para plantilla 99. La interfaz incorpora en Generales un botón de eliminación con Cancelar enfocado por defecto, y solicita actualización de las vistas tras la confirmación. El botón está deshabilitado para Oracle mientras no exista una solución que cumpla la reversión completa.

Validación del 2026-11-25:

- En Back, `node node_modules/typescript/bin/tsc --noEmit -p tsconfig.json` pasó. `node -r ts-node/register/transpile-only pruebas/validate-borrado-mssql.ts` pasó con servicios simulados, sin comprobar SQL contra una base.
- En la copia aislada de Front, `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` pasó. `node node_modules/eslint/bin/eslint.js src/app/components/editar-grupo/editar-grupo.component.ts src/app/components/editar-grupo/editar-grupo.component.html src/app/components/editar-grupo/editar-grupo-dialog.component.ts src/app/components/barra-acciones/barra-acciones.component.ts` pasó.
- En esa copia, `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts --progress=false` pasó 65 pruebas, incluidas confirmación y aplicación con servicios simulados.
- `git diff --check` pasó en Front y Back.

Quedan pendientes la prueba de la transacción y su reversión sobre un grupo sintético en un ambiente MSSQL de prueba, la validación de todos los puntos de entrada y el cierre institucional Oracle. La consulta de definición del procedimiento `CalcularEspaciosLibres` en el ambiente conectado no encontró sentencias de transacción propias; debe verificarse también en el ambiente de prueba.

Se ejecutó `node pruebas/validate-borrado-mssql-sql.cjs` en la conexión MSSQL disponible. Pasaron siete escenarios con tablas temporales de sesión y datos sintéticos: borrado y bitácora, falla intermedia con reversión, falla de auditoría con reversión, espacio ocupado por otro grupo, grupo protegido, normalización de plantilla 99 limitada al periodo y falla simulada del recálculo con reversión. La prueba ejecuta el SQL del servicio adaptando sus tablas a temporales. En los escenarios 99 se simula la llamada de recálculo; el procedimiento real no se ejecutó.

Una ampliación de la misma prueba pasó nueve escenarios. Los dos adicionales toman la definición del procedimiento de recálculo disponible, comprueban su huella y adaptan sus referencias a tablas temporales. Verifican que se libere el espacio del grupo eliminado, se conserven como ocupados los espacios de otro grupo y una reserva, y una falla posterior revierta borrado, bitácora y recálculo. No se invocó el procedimiento sobre tablas reales. Si cambia la definición del procedimiento, la prueba exige revisar la adaptación antes de ejecutarla.

También pasó `node -r ts-node/register/transpile-only pruebas/validate-borrado-autorizacion.ts` con servicios simulados. Comprueba rechazo sin autenticación, sin permiso y fuera del departamento, además de confirmar que una falla al publicar el aviso de actualización no convierte el borrado ya confirmado en error. Volvió a pasar `node node_modules/typescript/bin/tsc --noEmit -p tsconfig.json`.

SIPLE 1 normaliza las horas de todos los periodos cuando se utiliza la plantilla 99. La revisión automática rechazó aplicar esa actualización global por afectar a grupos ajenos. Como alternativa, la implementación local normaliza únicamente el periodo del grupo y las filas que requieren ajuste. Una lectura de solo conteo encontró 449509 filas de horarios y ninguna requería normalización en el ambiente consultado. Queda pendiente decidir expresamente cualquier normalización de otros periodos.

## Actualización en tiempo real (2026-11-25)

El evento `GrupoActualizado` identifica ahora la eliminación confirmada. Las vistas de horarios por espacio y profesor retiran el grupo y limpian el detalle seleccionado. El sincronizador elimina su entrada de la caché y descarta el resultado de una lectura de grupo iniciada antes de recibir la eliminación. La vista por semestre vuelve a cargar sus grupos.

En la copia aislada de Front, `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` y ESLint sobre los servicios y componentes modificados pasaron. La suite ejecutada mediante `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts --progress=false` pasó 69 pruebas, incluyendo la entrega tardía de una lectura después del evento de borrado. Para esta ejecución, el archivo de entrada de pruebas de la copia aislada incluyó los dos archivos de prueba de sincronización.

En Back volvió a pasar `node node_modules/typescript/bin/tsc --noEmit -p tsconfig.json`. En ambos repositorios pasó `git diff --check`. Sigue pendiente comprobar las actualizaciones entre clientes en un ambiente integrado.

## Respuesta perdida y eventos simultáneos (2026-11-25)

El editor espera hasta 30 segundos la respuesta del borrado. Si se pierde o se agota la espera, relee el grupo con un límite de 15 segundos. Si el grupo ya no existe, comunica su eliminación. En caso contrario mantiene el editor y muestra que el resultado no pudo confirmarse. No reenvía automáticamente una operación de borrado.

El sincronizador procesa en paralelo las actualizaciones de grupos distintos y descarta lecturas anteriores cuando llega otro evento del mismo grupo. La suite de Front ejecutada en la copia aislada pasó 72 pruebas mediante `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts --progress=false`. La entrada de prueba de esa copia incluyó las pruebas de los servicios de actualizaciones. Pasaron también `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` y `node node_modules/eslint/bin/eslint.js src/app/components/editar-grupo/editar-grupo.component.ts src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts`.

## Programa en revisión en la bitácora (2026-11-25)

Cuando el editor se abre desde Gestión de Oferta con un programa seleccionado, el borrado envía esa clave y la registra en `Bitacora.PlanEnRevision`, como el flujo anterior. El campo es opcional cuando el editor se abre sin contexto de programa. Back valida la clave antes de ejecutar la transacción.

En Back pasaron `node pruebas/validate-borrado-mssql-sql.cjs` con diez escenarios sobre tablas temporales, `node -r ts-node/register/transpile-only pruebas/validate-borrado-mssql.ts`, `node -r ts-node/register/transpile-only pruebas/validate-borrado-autorizacion.ts` y `node node_modules/typescript/bin/tsc --noEmit -p tsconfig.json`. La prueba SQL comprueba el valor persistido en la bitácora temporal y la prueba de autorización rechaza una clave de programa inválida.

En la copia aislada de Front pasaron la compilación Angular, ESLint sobre los archivos modificados y la suite de 72 pruebas indicada en la sección anterior. La prueba del editor comprueba que el programa llega a la mutación.

## Grupos protegidos y contrato GraphQL (2026-11-25)

Si SQL Server rechaza un grupo protegido, Back devuelve el código `GRUPO_PROTEGIDO` y el editor muestra el motivo sin presentar el resultado como incierto. Ante errores de transporte se conserva la consulta del estado descrita anteriormente.

En Back pasaron `node -r ts-node/register/transpile-only pruebas/validate-borrado-mssql.ts`, `node -r ts-node/register/transpile-only pruebas/validate-borrado-graphql.cjs` y `node node_modules/typescript/bin/tsc --noEmit`. La prueba GraphQL usa el esquema y la mutación reales con servicios simulados; cubre autorización, programa inválido, grupo protegido y publicación del evento.

En la copia aislada de Front pasaron la suite indicada anteriormente con 73 pruebas, `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json` y ESLint sobre el componente y su prueba. La nueva prueba comprueba el mensaje de grupo protegido. No se ha probado la operación completa sobre un grupo real ni se ha habilitado el borrado institucional en Oracle.

## Decisión posterior: implementar el flujo Oracle de SIPLE 1 (2026-11-25)

Después de conocer la limitación transaccional, el usuario solicitó implementar Oracle como está en SIPLE 1. El editor habilita la confirmación para Oracle y Back prepara los avisos de cierre de alumnos y profesor antes de invocar `ORACLEDBA.SIPF1_BORRARGRUPO3`. Reconoce como éxito únicamente la respuesta usada por SIPLE 1 y publica la eliminación confirmada a las vistas. La implementación usa el origen Oracle, sin borrar el grupo local MSSQL.

Se mantiene la limitación observada: la función institucional puede confirmar cambios parciales al fallar y los avisos se guardan en otra base antes de la llamada, como en SIPLE 1. No existe una garantía de atomicidad entre esas operaciones. No se ha ejecutado la función contra un grupo real.

En Back pasaron `node node_modules/typescript/bin/tsc --noEmit`, `node pruebas/validate-borrado-oracle.cjs` y `node -r ts-node/register/transpile-only pruebas/validate-borrado-graphql.cjs`. La prueba Oracle simula las bases y comprueba avisos, función invocada, respuesta exitosa y respuesta no confirmada. En la copia aislada de Front pasaron `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json`, ESLint sobre el componente y su prueba, y la suite de la sección anterior con 75 pruebas. Falta validar el flujo completo en un ambiente integrado de prueba.

## Aviso de cierre (2026-11-26)

Tras confirmar el borrado, el editor muestra un diálogo que informa que el grupo se cerró. Al pulsar Aceptar cierra el editor con el resultado de eliminación para actualizar las vistas. El aviso también se presenta cuando se confirma la ausencia del grupo tras perder la respuesta.

En la copia aislada de Front pasaron `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json`, `node node_modules/eslint/bin/eslint.js src/app/components/editar-grupo/editar-grupo-dialog.component.ts src/app/components/editar-grupo/editar-grupo-dialog.component.spec.ts` y `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts --progress=false`, con 76 pruebas. La entrada de pruebas de la copia incluye el nuevo archivo de prueba del diálogo.

## Refresco y cierre con inscritos (2026-11-26)

Al aceptar el aviso de cierre, las vistas de listas y horarios reciben la eliminación, muestran un desvanecimiento de dos segundos y retiran el grupo. La actualización local también funciona si no llega el evento de socket. La selección del grupo se limpia y los resultados tardíos de listas no lo reincorporan durante la sesión. Los eventos remotos utilizan el mismo mecanismo.

Para grupos con alumnos inscritos, la interfaz solo permite continuar a administradores y solicita una confirmación adicional con Cancelar por defecto. Back obtiene el rol del usuario autenticado y exige la confirmación explícita; MSSQL verifica los inscritos dentro de su transacción, mientras Oracle consulta los inscritos antes de preparar avisos y llamar a la función institucional. Si la inscripción cambia entre la lectura de Oracle y la llamada, la función legacy no ofrece una operación que combine esa comprobación con el borrado; sigue pendiente una prueba integrada y esta comprobación no garantiza atomicidad frente a inscripciones concurrentes.

En Front pasaron la compilación `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json`, ESLint sobre los componentes y servicios modificados, y la suite de la sección anterior con 79 pruebas en la copia aislada. En Back pasaron `node node_modules/typescript/bin/tsc --noEmit`, `node pruebas/validate-borrado-mssql-sql.cjs`, `node pruebas/validate-borrado-oracle.cjs`, `node -r ts-node/register/transpile-only pruebas/validate-borrado-mssql.ts`, `node -r ts-node/register/transpile-only pruebas/validate-borrado-autorizacion.ts` y `node -r ts-node/register/transpile-only pruebas/validate-borrado-graphql.cjs`. Las pruebas de Oracle usan servicios simulados; las de SQL Server usan tablas temporales y datos sintéticos. No se borraron grupos reales.

## Bitácora de cierre Oracle (2026-11-26)

Al confirmar el cierre institucional, Back registra `Borrar grupo` en `BitacoraSIPLE` con origen Oracle, periodo, clave y usuario autenticado. Si Oracle rechaza el cierre, no registra una eliminación confirmada. La escritura de la bitácora está en SQL Server y ocurre después del cierre Oracle: no es una transacción compartida; si falla, queda una advertencia en el registro del servidor y se comunica la eliminación ya confirmada sin volver a ejecutar el cierre.

En Back pasaron `node pruebas/validate-bitacora-borrado-oracle.cjs`, `node pruebas/validate-borrado-oracle.cjs` y `node node_modules/typescript/bin/tsc --noEmit`. Las pruebas usan servicios simulados y cubren éxito, rechazo de Oracle y fallo de bitácora posterior al cierre. Falta validar la escritura y consulta de extremo a extremo en un ambiente de prueba; no se borró ningún grupo real.

## Desvanecimiento del horario (2026-11-26)

La animación de entrada de las celdas del horario tenía prioridad sobre el desvanecimiento de borrado. Se ajustó la regla de la plantilla para que las sesiones eliminadas se desvanezcan durante dos segundos antes de retirarse.

El 15 de diciembre de 2026 se corrigió Ocupación de espacios para aplicar cada cambio de grupo que llegue por socket. La vista comparte la lectura del grupo con el servicio de sincronización. Si el aviso llega durante una lectura del horario, se aplica al terminar esa lectura. Un cambio de espacio incorpora el grupo al salón de destino o lo retira del salón anterior.

Pasó `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` en Front. En la copia de integración pasaron 10 casos con `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/modules/grupos/pages/grupos-espacio/grupos-espacio-alta.spec.ts --include=src/app/services/grupos-realtime-sync.service.spec.ts --include=src/app/components/plantilla-horarios/plantilla-horarios.component.spec.ts`. Las pruebas simularon avisos consecutivos, entrada a B-109 y salida del salón.

En la copia aislada de Front pasaron `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json`, `node node_modules/eslint/bin/eslint.js src/app/components/plantilla-horarios/plantilla-horarios.component.spec.ts` y `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts --progress=false`: 83 pruebas. La entrada de esa copia incluyó la prueba del horario, que comprueba la duración CSS y la permanencia de dos sesiones hasta completar el tiempo. Queda pendiente la validación integrada con usuarios conectados.

## Horarios con inscritos en edición de espacios (2026-11-26)

La captura de cambios de sesión ya estaba reservada a administradores. Cuando un usuario sin ese rol intenta activar el cambio de horario para un grupo con inscritos, la interfaz explica la restricción y cancela la intención. La búsqueda de espacios mantiene la validación del rol y proporciona el mismo motivo específico para cambios de horario de grupos con inscritos.

Las rutas de guardado agregado también comparan contra la lectura actual del servidor los días y horas de las sesiones para impedir que un usuario no administrador cambie el horario de un grupo con inscritos mediante una solicitud directa. La comparación conserva duplicados y no trata un cambio exclusivo de espacio como cambio de horario. La comprobación se efectúa antes de guardar; no establece una transacción compartida con posibles inscripciones concurrentes en Oracle.

En Back pasaron `node pruebas/validate-horario-inscritos.cjs`, `node -r ts-node/register/transpile-only pruebas/validate-asignacion-manual-sesiones.ts` (31 escenarios simulados) y `node node_modules/typescript/bin/tsc --noEmit`. En la copia aislada de Front pasaron `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json`, `node node_modules/eslint/bin/eslint.js src/app/components/editar-grupo/editar-espacios/editar-espacios.component.ts src/app/components/editar-grupo/editar-espacios/editar-espacios.component.spec.ts` y la suite indicada anteriormente (84 pruebas). Falta probar el flujo con perfiles reales en un ambiente integrado.
