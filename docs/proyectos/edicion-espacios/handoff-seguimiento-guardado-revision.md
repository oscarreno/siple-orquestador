# Revisión del seguimiento automático del guardado

## Búsqueda automática de ocupación en destinos virtuales (2026-11-23)

En la edición de grupos, la búsqueda automática de espacios libres e intercambios usa la misma regla de reserva exclusiva que la asignación manual y el guardado. Reconoce las claves VIDEOCONFERENCIA, EN LINEA y ASESORIA, así como los espacios de tipo virtual en el catálogo. Si todos los destinos son virtuales, omite la consulta de ocupación. En una selección mixta, consulta únicamente los espacios físicos. En SQL Server se acotó la lectura a las claves solicitadas dentro del periodo.

En Back pasaron `node node_modules/typescript/bin/tsc --noEmit -p tsconfig.json` y `git diff --check -- src/clases/EdicionEspacios.ts pruebas/validate-asignacion-manual-sesiones.ts`. Con `node -r ts-node/register/transpile-only pruebas/validate-asignacion-manual-sesiones.ts` pasaron 30 escenarios sintéticos. Las pruebas comprueban los destinos enviados a la consulta y la ausencia de llamadas cuando se buscan intercambios con un catálogo virtual. Validación local, pendiente de despliegue.

## Demora al preparar un cambio a espacio virtual (2026-11-23)

La captura mostraba la consulta de disponibilidad que el editor ejecuta antes de enviar una asignación manual. En el periodo reportado, una lectura de Oracle a las 17:04 (hora de Ciudad de México) devolvió las dos sesiones originales. El último registro confirmado de ese grupo y periodo correspondía al horario anterior. En la consulta de reservas para el destino virtual y el intervalo propuesto aparecieron 235 grupos distintos. El buscador cargaba los grupos ocupantes en serie y después descartaba sus ocupaciones porque el destino admite sesiones simultáneas.

El Back ahora excluye los destinos sin reserva exclusiva antes de consultar ocupaciones durante la búsqueda manual, la revalidación y la comprobación final. En propuestas mixtas consulta los salones físicos. Los empalmes de alumnos y docentes se consultan por separado. El pie del editor identifica la consulta de disponibilidad y la preparación de notificaciones antes de pasar al guardado.

Validación local en Back:

- `node node_modules/typescript/bin/tsc --noEmit -p tsconfig.json` pasó.
- `node -r ts-node/register/transpile-only pruebas/validate-asignacion-manual-sesiones.ts` pasó los 28 escenarios, incluidos un destino virtual sin lecturas de reservas y una selección mixta que solo consulta el salón físico.
- `git diff --check -- src/clases/EdicionEspacios.ts pruebas/validate-asignacion-manual-sesiones.ts` pasó.

Validación en la copia de Front:

- `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` pasó.
- `node node_modules/eslint/bin/eslint.js src/app/components/editar-grupo/editar-grupo.component.ts src/app/components/editar-grupo/editar-grupo.component.html` pasó.
- `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts --progress=false` pasó las 64 pruebas.
- En el repositorio de Front pasó `git diff --check -- src/app/components/editar-grupo/editar-grupo.component.ts src/app/components/editar-grupo/editar-grupo.component.html`.

Las consultas operativas fueron de solo lectura. Queda pendiente comprobar el flujo en la versión desplegada.

## Aviso sobre modificadores al guardar un grupo (2026-11-23)

El editor reconstruía los modificadores al guardar desde cualquier pestaña. El orden del catálogo y las claves históricas ausentes podían generar un cambio sin intervención del usuario. Ahora conserva la selección original y aplica solo las altas o bajas explícitas. Además, al confirmar un cambio de modificadores, compara la respuesta con el valor solicitado. La ruta V1 podía compararla con una copia anterior del grupo.

Comprobaciones en la copia local de Front:

- `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` completó la compilación.
- `node node_modules/eslint/bin/eslint.js src/app/components/editar-grupo/editar-grupo.component.ts src/app/components/editar-grupo/editar-generales/editar-generales.component.ts src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts` pasó.
- `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts --progress=false` pasó las 64 pruebas. Cubren el catálogo en carga, las claves históricas, la edición explícita y las respuestas de V1 tanto si se guardó el valor solicitado como si se conservó el anterior.

Se comprobó la aplicación del parche en el repositorio de Front y pasó `git diff --check`. Queda pendiente la validación en la interfaz desplegada. La captura por sí sola no permite determinar qué se persistió en esa operación.

## Pérdida de campos al consultar el resultado con Apollo (2026-11-23)

Se reprodujo el error de lectura de `find` con la respuesta de una operación finalizada. Al procesar una consulta `network-only`, la caché sin `possibleTypes` devolvía solo `__typename` para el fragmento de la unión `AplicarCambioEspaciosGrupoResultado`. El editor intentaba localizar el grupo en `gruposAfectados`. Se registraron los cuatro tipos del esquema en la caché de Front.

Se reprodujo la consulta sobre el resultado persistido, con el documento GraphQL del servicio y la biblioteca Apollo del proyecto. Con la configuración corregida llegaron los dos grupos afectados. Desde Back se ejecutó `node C:/SIPLE/siple-orquestador/.work/cambio-horario/comprobar-respuesta.cjs <clave-del-grupo>` en modo de lectura. No se reenvió la operación.

En la copia de Front, `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` y `node node_modules/eslint/bin/eslint.js src/app/graphql.module.ts src/app/services/edicion-espacios-seguimiento.component.spec.ts` pasaron. Con `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/services/edicion-espacios-seguimiento.component.spec.ts --progress=false` pasaron 61 pruebas, incluidas cuatro que verifican la lectura de cada variante mediante la caché configurada por la aplicación.

## Flujo vigente en Front local, 2026-11-23

El usuario aclaró que la confirmación del último caso ocurrió después de pulsar el botón de reintento. La lectura de la operación y del horario confirmó la persistencia, pero no permitió determinar cuál de las solicitudes inició la escritura.

El editor de espacios y horarios recupera automáticamente la solicitud original mientras esté abierto. La primera respuesta definitiva termina el seguimiento. Tras seis minutos se reduce la frecuencia de consulta a una vez cada 30 segundos más el tiempo de respuesta. Después de tres consultas fallidas o sin registro, se reenvía la solicitud con idéntico contenido, clave y decisión de correo. Un registro pendiente se sigue consultando. Un error definitivo muestra su causa y un resultado parcial conserva el detalle de los grupos que requieren revisión. Cerrar el editor o cambiar de grupo detiene el seguimiento local.

En copia aislada se ejecutaron el comando de compilación y el comando Karma completos de la sección «Actualización del 2026-11-23» y `node node_modules/eslint/bin/eslint.js src/app/components/editar-grupo/editar-grupo.component.ts src/app/services/edicion-espacios.service.ts src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts src/app/services/edicion-espacios-seguimiento.component.spec.ts`. Compilación y ESLint correctos, 47 pruebas aprobadas. La prueba del editor simula una respuesta perdida y comprueba el reenvío automático y el aviso final. Otra prueba verifica la recuperación después de seis minutos. Falta la validación en el ambiente donde se sirve la interfaz.

## Nuevo aviso observado el 2026-11-23

En otro cambio de horario y espacio la interfaz mostró «Guardado no confirmado». El registro durable devolvió operación finalizada y grupo confirmado, con 26 segundos entre creación y actualización. Una lectura independiente de Oracle comprobó el horario y el espacio propuestos para el periodo afectado. No se obtuvo la respuesta de red ni la excepción del navegador, por lo que la causa concreta del aviso sigue pendiente de identificar. Los cambios de seguimiento descritos abajo permanecen locales y no se ha comprobado qué versión cargó esa pestaña.

## Confirmación tardía verificada el 2026-11-23

Una segunda lectura del registro encontró la operación finalizada y el grupo confirmado 39 segundos después de crear la operación. La lectura independiente de Oracle para P2027 devolvió el horario y espacio propuestos. Se desconoce qué respuesta recibió la pestaña original.

El Front conserva la respuesta de la mutación inicial mientras consulta el estado. La primera respuesta definitiva resuelve el guardado y detiene el seguimiento. La recarga de espacios y el registro de uso se ejecutan después de la confirmación sin prolongar el indicador.

En la copia aislada se ejecutó `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` y el mismo comando Karma de la sección siguiente. La compilación pasó y las 47 pruebas pasaron, incluida una confirmación inicial a los 39 segundos mientras la consulta de estado permanece pendiente.

## Actualización del 2026-11-23: respuesta sin límite de espera

Se observó un guardado que permanecía en «Guardando y verificando los cambios». La consulta de solo lectura del registro durable no encontró una operación para el grupo reportado. Los horarios de los periodos más recientes consultados conservaban el día, horario y espacio anteriores. Estos datos no demuestran si la solicitud sigue activa antes de registrarse ni identifican su ambiente; no se repitió la operación.

En Front se encontró que la mutación inicial y las consultas posteriores podían esperar indefinidamente una respuesta: el límite de seguimiento solo se verificaba después de que respondieran. Cada respuesta tiene ahora un límite de 30 segundos; si vence la inicial, comienza el seguimiento existente. Las consultas y reenvíos también quedan limitados por el tiempo restante de seguimiento. Se conserva la captura original y su clave de idempotencia. El límite no cancela ni revierte por sí mismo una solicitud que el servidor ya esté procesando, y no modifica una sesión del navegador cargada antes de este cambio.

Validación: en la copia aislada de Front, `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` y `node node_modules/eslint/bin/eslint.js src/app/services/edicion-espacios.service.ts src/app/services/edicion-espacios-seguimiento.component.spec.ts` pasaron. `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-espacios/editar-espacios.component.spec.ts --include=src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts --include=src/app/services/edicion-espacios-seguimiento.component.spec.ts --progress=false` pasó 46 pruebas, incluidas espera inicial, consulta sin respuesta, cancelación y agotamiento del seguimiento con la misma clave. Pendiente identificar el periodo y ambiente del intento reportado y verificarlo de extremo a extremo.

Fecha: 2026-10-16.

## Evidencia

El usuario volvió a recibir «Guardado no confirmado» después de la espera y necesitó utilizar la recuperación manual dos veces. En el caso reportado se encontró una operación `FINALIZADA`, resultado `CambioEspaciosAplicado`, dos grupos `CONFIRMADO`, sin reservas activas y correo `ENCOLADA`. Los metadatos registran 37 segundos entre creación y última actualización. El aviso `PLAN_COMPARTIDO_NO_GUARDADO` está en el resultado confirmado: es una advertencia real de persistencia de plan y no un fallo total de espacios.

La introspección de producción respondió HTTP 200 y confirmó que `consultarCambioEspaciosGrupo` está publicada. No se obtuvo la traza de red del intento del usuario; no se atribuye su excepción concreta a un código HTTP determinado.

La revisión identificó limitaciones del código anterior:

- La decisión de continuar automáticamente dependía de una expresión regular sobre el mensaje del error; `DbService` descartaba estado HTTP y códigos GraphQL al convertirlo a `Error`.
- Una respuesta de consulta con raíz `null` y errores GraphQL podía tratarse como ausencia de operación y esperar sin presentar ese error correctamente.
- El seguimiento solo consultaba; no automatizaba la ruta de recuperación manual cuando las lecturas no conseguían resultado.
- La publicación local, recarga de la vista y presentación final compartían el manejo de error de la escritura, aunque el Back ya hubiese confirmado el guardado.

## Corrección

Solo cambia Front; reutiliza el contrato de consulta ya publicado:

- `src/app/models/graphql-request-error.ts`: error tipado con estado HTTP y códigos GraphQL.
- `src/app/services/db.service.ts`: conserva esos datos de Apollo, incluso cuando vienen en `cause`, `networkError` o `ServerError.statusCode`. Una raíz nula con errores se distingue de un `null` legítimo de consulta. No se cambia el comportamiento de datos parciales con raíz válida.
- `src/app/services/edicion-espacios.service.ts`: ante un fallo no definitivo después de enviar, sigue consultando sin depender del texto del error. Tras tres lecturas sin resultado o fallidas, utiliza automáticamente la misma mutación que la recuperación manual, con la solicitud congelada y la misma clave de idempotencia. No genera otra clave, modifica confirmaciones ni vuelve a preguntar por el correo. Una respuesta pendiente válida sigue por consultas; no activa ese reenvío.
- `src/app/components/editar-grupo/editar-grupo.component.ts`: aísla fallos de publicación/recarga y conserva la confirmación del Back si falla una etapa posterior de presentación. Registra el error y distingue si ya existía confirmación. No convierte un resultado parcial real en aplicado.

Se conservan los cinco segundos entre consultas, el límite de seguimiento de cinco minutos, la cancelación al abandonar el editor y el bloqueo de cambios durante el guardado. Se detiene ante errores definitivos de autenticación, autorización, petición o reutilización de clave con contenido distinto.

El reenvío conserva el control existente del Back: consulta el registro durable antes de validar/escribir; la reserva transaccional por actor/clave y las reservas activas por grupo impiden dos escritores. Si la solicitud inicial nunca llegó a registrarse, el reenvío puede iniciar el mismo guardado autorizado con sus validaciones vigentes. No es una repetición de las escrituras de una operación ya registrada ni una reconciliación de resultados parciales.

La advertencia de plan compartido se conserva. No se modificaron procedimientos Oracle ni se suprimieron errores de persistencia. La respuesta de espacios conserva su selección de campos, incluidas fotos; la lectura de metadatos no indicó fotos pendientes en este caso.

## Comprobaciones ejecutadas

En `C:\SIPLE\siple-backTS`:

```powershell
node C:\SIPLE\siple-orquestador\.work\guardado-seguimiento-revision\diagnostico.cjs
```

Correcto: solo `SELECT` de metadatos, con salida resumida y sin cambios de estado ni envío de correo.

En `C:\SIPLE\siple-orquestador`:

```powershell
node .work\guardado-seguimiento-revision\esquema-produccion.cjs
node .work\guardado-seguimiento-revision\revisar-estatico.cjs
```

Correctos: introspección sin datos de grupos; cuatro archivos modificados sin marcas de mojibake; reutilización de la revisión estática del SDL y los dos documentos GraphQL. No se ejecutaron resolvers en esa revisión estática.

En `C:\SIPLE\siple-front`:

```powershell
node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit
node node_modules/eslint/bin/eslint.js src/app/models/graphql-request-error.ts src/app/services/db.service.ts src/app/services/edicion-espacios.service.ts src/app/components/editar-grupo/editar-grupo.component.ts
git -c safe.directory=C:/SIPLE/siple-front -C C:/SIPLE/siple-front diff --check -- src/app/models/graphql-request-error.ts src/app/services/db.service.ts src/app/services/edicion-espacios.service.ts src/app/components/editar-grupo/editar-grupo.component.ts
```

Correctos en la versión final. El primer intento de compilación señaló `flatMap` fuera de la biblioteca configurada; se sustituyó por `reduce` y se repitió correctamente. Git solo emitió avisos de normalización LF/CRLF.

No se añadieron ni ejecutaron suites de pruebas. No se ejecutaron mutaciones, guardados ni envíos de correo en producción durante esta revisión.

## Entrega y límites

Cambios locales de Front; no se desplegaron. La consulta necesaria del Back ya existe en producción. Queda pendiente comprobar desde la interfaz un guardado prolongado y los caminos de lectura fallida/ausente, reenvío idempotente, pérdida de respuesta, error de refresco, cancelación y rechazo definitivo. Las comprobaciones estáticas no acreditan ese recorrido ni identifican la excepción original del navegador.

Esta revisión sustituye la restricción anterior de «solo consultas» del [handoff inicial](./handoff-guardado-multiple-transparente.md); no cambia la atomicidad ni la recuperación manual de un resultado genuinamente parcial.
