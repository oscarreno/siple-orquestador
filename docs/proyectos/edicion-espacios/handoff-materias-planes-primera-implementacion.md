# Primera implementación: materias y planes

Fecha: 2026-11-25.

Estado al 2026-11-30: la pestaña y el guardado conjunto están integrados en Front y Back. Se verificaron altas y bajas reales de materias y planes en Oracle con los grupos autorizados, y se ejecutaron pruebas de transacciones MSSQL sobre tablas temporales. La implementación aún no satisface todo el alcance ni está lista para darse por terminada: en Oracle falta resolver el cambio de principal conservando ambas materias y la persistencia de una materia sin programas; tampoco se ha probado el guardado institucional completo sin riesgo para los datos del grupo. Quedan pendientes la validación visual integrada y el recorrido completo con permisos y red reales. La cronología siguiente conserva los estados y resultados tal como se registraron en cada fecha.

La [evaluación de aceptación](./materias-planes-evaluacion-aceptacion.md) relaciona cada criterio del spec con su evidencia y sus límites actuales.

## Alcance realizado

En `.work/materias-planes/borrador.ts` hay funciones puras para construir el borrador a partir de relaciones persistidas y programas vigentes, añadir y retirar materias, proponer asignaciones SP/CU y resolver un conflicto de selección. Conservan las relaciones históricas y duplicadas, identifican filas derivadas con cupo `-1`, y rechazan retirar la única materia o una materia con inscritos cuando así lo indique el llamador. El cupo máximo y las relaciones obligatorias se reciben como datos, sin asumir que `999` sea válido en todos los orígenes.

La prueba aislada usa el ejemplo acordado y cubre CU, duplicados, conflicto, cambio de principal, preservación del borrador original y rechazo por inscritos. No prueba la interfaz, GraphQL ni la base de datos. Los archivos de `.work/` son temporales y deben adaptarse a los modelos y pruebas del repositorio de destino antes de integrarlos.

## Validación ejecutada

- `node C:/SIPLE/siple-front/node_modules/typescript/bin/tsc .work/materias-planes/borrador.ts --target ES2020 --module commonjs --strict --skipLibCheck --outDir .work/materias-planes/dist` — compilación correcta.
- `node .work/materias-planes/borrador.test.cjs` — pruebas correctas.

## Pendientes identificados al inicio (2026-11-25)

- Integrar las reglas con modelos reales, edición de cupos, selección explícita de conflictos y resolución sin pérdida de relaciones duplicadas. La lista de áreas obligatorias suministrada al prototipo debe corresponder a programas vigentes del nivel; la comprobación de inscritos recibida por el prototipo no reemplaza la validación del servidor.
- Separar relaciones persistidas de relleno en la lectura, verificar el catálogo y definir PAP y la semántica de exclusión. La lectura actual puede generar filas `999` y usar la primera relación por programa.
- Definir e implementar el contrato real y la ruta de guardado, con control de concurrencia y comprobación posterior. La ruta Oracle V1 observada no demuestra altas, bajas ni sustituciones; deben investigarse sus procedimientos y posibles resultados parciales. Confirmar también transacciones y validación de inscritos en MSSQL y Oracle.
- Integrar Front y Back en sus repositorios y ejecutar sus pruebas y un caso feliz y uno de error. No se ejecutaron pruebas con datos o bases de datos reales.

Referencias: [especificación funcional](./materias-planes-spec.md) y [contrato propuesto](./materias-planes-contrato-propuesto.md).

## Avance de lectura y borrador (2026-11-27)

Back incorpora `materiasPlanesGrupo`, con autorización de edición y alcance por departamento. Lee por separado las relaciones persistidas sin `JOIN` que las duplique ni relleno, los programas obtenidos con el mismo parámetro predeterminado de `programas`, las áreas académicas, las relaciones SP/CU de programas incluidos y los inscritos agregados por materia y por relación programa–materia. Entrega además una revisión del grupo y sus relaciones originales. Acepta materias adicionales para consultar sus áreas al preparar una propuesta; sus identificadores se validan y se enlazan como parámetros.

Front incorpora el cliente de esa lectura y reglas puras de borrador: completar programas ausentes con `-1`, conservar relaciones históricas y duplicadas hasta su resolución explícita, proponer asignaciones SP/CU, detectar conflictos, impedir bajas con inscritos y seleccionar la materia restante de mayor ID al quitar la principal. Todavía no se conectan a la pestaña ni se escribe mediante estas reglas.

La lectura de solo prueba contra las bases conectadas verificó las consultas de ambos orígenes y el caso académico de referencia: las relaciones SP de PCP2018/23858 y LGC2016/14853 aparecen en la vista Oracle. Se utilizaron referencias de grupo sintéticas sin coincidencia y no se escribieron datos. El catálogo de licenciatura devolvió 83 programas con el parámetro `minimoAlumnos=1`, frente a 271 con `0`, de los que 188 no tienen alumnos activos. Esto demuestra que el parámetro predeterminado filtra por alumnos y todavía no demuestra que cubra todos los programas vigentes; es necesario resolver la definición de vigencia antes de dar por cumplido ese requisito.

La inspección de código visible en Oracle encontró que `SIPF1_ALTAGMAP22` con cupo negativo elimina la relación indicada solo si no tiene inscripción; no conserva una fila con `-1`. Para cupo no negativo actualiza relaciones por grupo y programa sin filtrar por materia; por tanto, una sustitución requiere tratar explícitamente la baja y comprobar la lectura posterior. El parámetro de autocommit solo confirma con `S`. Por su parte, `SIPF1_ALTAGRUPO2` borra relaciones sin inscritos y confirma internamente junto con otras modificaciones. La vista que identifica la materia principal llama a `ESC_F_NOMBREGRUPO`; el cuerpo de esa función no fue visible para la cuenta consultada. No se invocaron procedimientos ni se modificaron grupos en estas comprobaciones.

Validación ejecutada: `node pruebas/validate-lectura-materias-planes.cjs` y `node node_modules/typescript/bin/tsc --noEmit` en Back; `node .work/materias-planes/lectura/verificar-consultas.cjs`, `node .work/materias-planes/lectura/verificar-servicio.cjs`, `node .work/materias-planes/lectura/verificar-catalogo.cjs`, `node .work/materias-planes/lectura/verificar-vigencia.cjs` y `node .work/materias-planes/lectura/verificar-contrato.cjs` en el orquestador. En la copia aislada de Front pasó la suite Angular de edición con 90 pruebas y ESLint sobre las reglas y el cliente nuevos. La consulta Front se validó contra el esquema GraphQL Back.

Pendiente: acordar o comprobar vigencia y PAP; conectar el borrador a la pestaña, conservar las ediciones de cupos y comunicar conflictos; implementar en ambos orígenes el comando con revisión, validaciones de inscritos, identidad de intento, recuperación y relectura; verificar en un ambiente de prueba autorizado las operaciones reales y los resultados parciales. No se ha demostrado aún que pueda cambiarse la materia principal en Oracle con los recursos disponibles.

### Validación previa sin escrituras (2026-11-27)

Back también incorpora `prepararMateriasPlanes`: relee el grupo, comprueba la revisión y valida una propuesta sin guardar. El planificador exige resolver los duplicados de origen y los conflictos de materias obligatorias; conserva los programas históricos, verifica inscritos por materia y relación, y ordena las bajas antes de las altas o cambios de cupo. Para Oracle trata `-1` como retiro de la relación, conforme al procedimiento observado; en MSSQL conserva una exclusión persistida. Una fila faltante con `-1` sigue siendo derivada y no genera una escritura. Esta planificación todavía no ejecuta los pasos ni constituye el comando de guardado.

Pasaron `node pruebas/validate-plan-materias-planes.cjs`, `node pruebas/validate-lectura-materias-planes.cjs` y `node node_modules/typescript/bin/tsc --noEmit` en Back. Las pruebas usan servicios y datos simulados. El cliente Front incluye la consulta de validación; ambas consultas se validaron con `node .work/materias-planes/lectura/verificar-contrato.cjs` contra el esquema GraphQL de Back. No se realizaron escrituras en bases reales.

La vista `V_SIPF1_ALUMNOHISTORIA` expone el programa del alumno, que no demuestra por sí solo la identidad de la relación `GRUPOMATEAREAPLAN` que protege el procedimiento. La lectura Oracle se ajustó para contar inscripciones por la relación real del grupo y su materia. `node .work/materias-planes/lectura/verificar-inscritos-relacion.cjs` comprobó esa consulta con una referencia sintética sin coincidencias y permisos de solo lectura; no comprueba los resultados con un grupo inscrito. Volvieron a pasar la prueba simulada de lectura y `node .work/materias-planes/lectura/verificar-servicio.cjs` para ambos orígenes. La suite Angular de la copia aislada pasó 91 pruebas después de añadir el cliente de validación.

El editor existente ya conserva la clave numérica de una materia añadida al construir y preparar los planes, en vez de sustituirla por la clave principal. La prueba del componente ejercita una materia adicional con cupo `-1`; la suite de la copia aislada pasó 92 pruebas y ESLint pasó para el componente y su prueba. Esta corrección no habilita todavía el alta o la baja de materias.

La lectura de metadatos de SQL Server confirmó la existencia de las dos tablas y el índice del control de intentos Oracle, y la configuración consultada lo tiene habilitado (`node .work/materias-planes/lectura/verificar-control.cjs`). Una consulta agregada de solo lectura al periodo de referencia devolvió 973 combinaciones distintas de grupo y materia principal para grupos con más de una materia; en distintas ejecuciones la materia principal coincidió con el ID mayor en 661 y 679 casos. La muestra indica que no se debe inferir siempre la principal como el ID mayor y que hace falta investigar la variación observada. La función de la vista que determina la principal no fue visible en `ALL_OBJECTS`, `ALL_SYNONYMS` ni `ALL_SOURCE` para la cuenta disponible. La regla acordada del ID mayor se aplica cuando se retira la principal, y su persistencia efectiva en Oracle sigue sin demostrarse.

### Adaptación de lectura a borrador (2026-11-27)

Front incorpora un adaptador que construye el borrador a partir de la lectura del servidor, conserva las filas persistidas y las distingue de los programas rellenados con `-1`. Los programas con relaciones duplicadas o con una materia que ya no figura en el grupo quedan señalados para resolución explícita. Este adaptador aún no está conectado a la pestaña ni habilita el guardado.

En la copia aislada de Front se ejecutaron `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts --progress=false` (94 pruebas correctas), `node node_modules/eslint/bin/eslint.js src/app/components/editar-grupo/editar-planes/materias-planes-borrador.ts src/app/components/editar-grupo/editar-planes/materias-planes-adaptador.ts src/app/components/editar-grupo/editar-planes/materias-planes-adaptador.spec.ts` y `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json` (ambos correctos). No se realizaron escrituras en bases de datos.

La prueba de regresión para una relación histórica ajena a las materias del grupo confirmó que el conflicto continúa visible al retirar otra materia. Tras el ajuste, la misma suite Angular pasó 95 pruebas y ESLint pasó para el borrador y su prueba de adaptación.

### Estado de edición y validación (2026-11-27)

Front incorpora `EditorMateriasPlanes`, que mantiene el borrador, consulta las áreas al agregar una materia, permite elegir la principal y editar cupos, registra las decisiones explícitas y envía la propuesta a la validación previa. Si cambia la revisión de origen o el borrador durante una consulta, descarta la respuesta sin perder las ediciones. La carga identifica también conflictos SP/CU que ya existían. La pestaña y el guardado todavía no utilizan este estado.

En la copia aislada de Front, la misma suite Angular indicada arriba pasó 103 pruebas; ESLint pasó para `materias-planes-borrador.ts`, `materias-planes-editor.ts` y `materias-planes-editor.spec.ts`; `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json` terminó correctamente. Las pruebas de estado usan servicios simulados y no prueban la persistencia real.

### Comprobación de materias nuevas (2026-11-27)

La preparación en Back comprueba que cada materia añadida exista en el catálogo antes de planificar operaciones. Consulta Oracle con parámetros y, para grupos MSSQL, admite también materias presentes en el catálogo MSSQL. Conserva las materias ya relacionadas sin exigir que una relación histórica vuelva a existir en el catálogo. La validación debe volver a ejecutarse al implementar el comando de escritura; esta consulta previa no guarda cambios.

Pasaron en Back `node pruebas/validate-materias-nuevas.cjs`, `node pruebas/validate-lectura-materias-planes.cjs` y `node node_modules/typescript/bin/tsc --noEmit`. Con `node .work/materias-planes/lectura/verificar-materias-nuevas.cjs` se comprobó en lectura la consulta del catálogo y el rechazo de una clave sintética inexistente en ambos orígenes; no se realizaron escrituras. La prueba MSSQL usa una materia que también existe en Oracle, por lo que la aceptación de una materia exclusiva del catálogo MSSQL se cubre únicamente con datos simulados.

### Controles de edición preparados (2026-11-27)

Front incluye un componente independiente para buscar materias del catálogo, agregar o quitar materias, elegir la principal, editar la materia y el cupo por programa y resolver conflictos sin ocultar las relaciones originales. Usa variables del tema y conserva el borrador mientras se consulta; descarta resultados tardíos si cambia la búsqueda o el editor. Todavía no está incorporado a la pestaña ni al guardado general, por lo que no se presenta como funcionalidad terminada.

En la copia aislada de Front, la suite Angular descrita arriba pasó 107 pruebas y ESLint pasó para el componente y su prueba. Las pruebas montaron el componente y simularon la búsqueda, el agregado, la resolución de duplicados y respuestas tardías. No se ha realizado una revisión visual en los temas claro y oscuro ni una prueba de guardado de extremo a extremo.

### Integración de pantalla en copia aislada (2026-11-27)

En `.work/materias-planes/integracion/front/` se preparó la conexión del componente de borrador a la pestaña existente. La copia abre el editor desde la lectura nueva y conserva un bloqueo temporal que impide enviar el borrador por el guardado anterior. **No aplicar esa integración a Front como entrega**: primero hay que sustituir ese bloqueo por el comando de persistencia verificado, integrar el guardado conjunto y manejar rechazo o resultado parcial sin perder la propuesta.

La copia de validación compiló con `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json`; ESLint pasó para `editar-planes.component.ts`; la suite Angular indicada arriba pasó 108 pruebas, incluida la protección temporal. No se realizó revisión visual ni guardado real. La consulta agregada de solo lectura `node .work/materias-planes/lectura/verificar-grupos-padre.cjs` identificó 3298 grupos raíz y ningún grupo hijo en el periodo consultado; no establece el comportamiento para otros periodos. `V_SIPF1_GRUPO` calcula la materia principal mediante la función institucional aplicada al grupo padre cuando existe, mientras que `Grupos.build.ts` obtiene las adicionales desde relaciones de planes. Esto debe considerarse al verificar una modificación de materia principal en Oracle.

La revisión de SIPLE1 encontró que su acción «Definir materia principal» llama a `setMateria` y después a `Grupo.guardar`, que escribe `Grupo.Materia` y la bandera `GrupoMateria.Principal` en MSSQL. Ese código no demuestra un mecanismo equivalente para fijar la principal en Oracle; la exportación de relaciones utiliza `SIPF1_ALTAGMAP22`. Por tanto no debe trasladarse la garantía de MSSQL a Oracle sin comprobar el resultado de la vista institucional.

### Escritura MSSQL en desarrollo (2026-11-27)

Back incorpora `guardarMateriasPlanesMSSQL`, aún sin exponer en GraphQL ni integrar al guardado de grupo. La operación planifica las bajas y altas, compara dentro de una transacción la materia principal, las materias adicionales y las relaciones originales, verifica nuevamente las inscripciones que impiden bajas, conserva las relaciones no modificadas, registra la bitácora y compara el estado resultante antes de confirmar. Usa parámetros y XML compatible con el nivel de compatibilidad 110 observado; no usa `OPENJSON`. El esquema consultado incluye `EsCupoMaximo` y `Area` en las relaciones, por lo que los cambios de cupo conservan el área y las altas reciben el área calculada.

Pasaron en Back `node pruebas/validate-guardar-materias-planes-mssql.cjs`, `node pruebas/validate-plan-materias-planes.cjs` y `node node_modules/typescript/bin/tsc --noEmit`. `node .work/materias-planes/lectura/verificar-guardado-mssql-sintetico.cjs` ejecutó el lote contra una referencia sintética inexistente; el control de revisión lo rechazó antes de modificar filas. Esa comprobación no ejercita altas, bajas, bitácora, confirmación posterior ni reversión tras una falla de escritura. También se consultaron metadatos con `node .work/materias-planes/lectura/verificar-esquema-mssql.cjs` y `node .work/materias-planes/lectura/verificar-relaciones-mssql.cjs`.

Pendiente antes de exponerla: integrar autorización, revisión completa e idempotencia; coordinarla con cambios de otras pestañas y la lectura posterior; validar en un ambiente de prueba los casos exitosos y los fallos transaccionales. Oracle sigue pendiente. La operación todavía no demuestra el objetivo completo.

### Transacción e identidad del intento MSSQL (2026-11-27)

La operación MSSQL usa una clave de solicitud y el hash de la revisión y la propuesta. Dentro de la misma transacción registra el intento con `Origen=MSSQL` en la tabla existente `GrupoOperacionOracle`; un reintento idéntico confirmado devuelve `REPETIDA` sin repetir escrituras, y la misma clave con otra propuesta se rechaza. `consultarIntentoMateriasPlanesMSSQL` permite consultar el intento antes de volver a leer o validar el grupo; el futuro comando debe llamarlo primero para recuperar una respuesta tardía. Esta implementación depende de que el ledger y sus índices estén instalados en el ambiente de despliegue, y todavía no está conectada a GraphQL ni al editor.

`node .work/materias-planes/lectura/verificar-transaccion-temporal-mssql.cjs` ejecutó el lote en SQL Server contra tablas temporales y datos sintéticos: sustitución con área CU, preservación de una relación PAP, relleno `-1` sin escritura, conflicto de revisión, inscrito aparecido después de la lectura, falla de bitácora con rollback, reintento idéntico y reutilización de clave con otra propuesta. Las tablas temporales no alteran grupos reales. Pasaron además `node pruebas/validate-guardar-materias-planes-mssql.cjs` y `node node_modules/typescript/bin/tsc --noEmit` en Back. Estas pruebas no sustituyen una prueba de integración del comando completo ni verifican contención concurrente real entre conexiones. Los metadatos del ledger se consultaron con `verificar-ledger-esquema.cjs` y `verificar-ledger-indices.cjs` dentro de `.work/materias-planes/lectura/`.

### Comando GraphQL MSSQL (2026-11-27)

Back expone `aplicarMateriasPlanesMSSQL` con permiso de edición y alcance por departamento. Consulta primero el intento, valida la revisión y las materias nuevas, ejecuta la transacción y relee el grupo; devuelve una advertencia con estado confirmado si falla únicamente la lectura posterior. Evita repetir la notificación de actualización en un reintento confirmado. Front incorpora el cliente de esta mutación con la clave estable del intento. La pestaña todavía no usa este comando y el guardado conjunto con las demás secciones sigue pendiente; la operación Oracle aún no está implementada.

Pasaron en Back `node pruebas/validate-comando-materias-planes-mssql.cjs`, `node pruebas/validate-lectura-materias-planes.cjs` y `node node_modules/typescript/bin/tsc --noEmit`; el comando se probó con dependencias simuladas, incluidos rechazo de permiso, reintentos y falla de lectura posterior. `node .work/materias-planes/comando-mssql/verificar-contrato.cjs` validó la mutación Front contra el esquema Back. La suite de la copia aislada de Front pasó 109 pruebas y ESLint pasó para el cliente y su prueba. Falta ejecutar el flujo completo con un grupo de prueba y comprobar concurrencia real.

### Comando Oracle en desarrollo (2026-11-27)

Back incorpora `guardarMateriasPlanesOracle`: bloquea el grupo, compara la materia principal y las relaciones leídas, vuelve a consultar inscritos, ejecuta las bajas y altas con `SIPF1_ALTAGMAP22` y `pautocommit=N`, y contrasta la materia principal, las materias y las relaciones antes de confirmar. La mutación `aplicarMateriasPlanesOracle` valida acceso y revisión, utiliza el control de intentos Oracle existente y relee después de guardar. Si un intento fallido inició y el estado del grupo sigue igual, intenta conciliarlo como no aplicado; si no puede comprobarlo conserva el intento para recuperación. Front incluye el cliente Oracle.

Pasaron `node pruebas/validate-guardar-materias-planes-oracle.cjs`, `node pruebas/validate-comando-materias-planes-oracle.cjs`, `node pruebas/validate-comando-materias-planes-mssql.cjs` y `node node_modules/typescript/bin/tsc --noEmit` en Back. Las pruebas de escritura y comando usan conexiones simuladas. `node .work/materias-planes/lectura/verificar-bloqueo-oracle.cjs` y `node .work/materias-planes/lectura/verificar-guardado-oracle-sintetico.cjs` comprobaron el bloqueo y rechazo de una referencia inexistente sin invocar el procedimiento. `node .work/materias-planes/comando-oracle/verificar-contrato.cjs` validó ambos clientes contra el esquema; la suite de Front en copia aislada pasó 110 pruebas y ESLint pasó para el cliente. Aún no se ha ejecutado un alta o baja Oracle real ni se ha demostrado que la función institucional acepte todos los cambios de principal; si el resultado observado no coincide, la operación informa el fallo. Las mutaciones todavía no están conectadas a la pestaña ni al guardado conjunto.

### Guardado desde el estado de edición (2026-11-27)

`EditorMateriasPlanes.guardar` envía la propuesta al comando del origen correspondiente, conserva la identidad de una solicitud para sus reintentos y señala si el borrador cambió mientras se procesaba. Una clave ya usada no puede enviarse con otro contenido desde ese editor. La suite aislada de Front pasó 112 pruebas, ESLint pasó para el estado de edición y su prueba, y `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json` terminó correctamente. La conexión con la pestaña y el guardado conjunto siguen pendientes.

### Actualización de revisión y bitácora (2026-11-27)

El borrador puede adoptar una nueva revisión cuando las materias, relaciones, programas y áreas de origen permanecen iguales; si cambiaron, rechaza la actualización y conserva la propuesta. Una clave de solicitud no se reutiliza con otra revisión. En la copia aislada de Front pasaron 115 pruebas, ESLint para el estado de edición y su prueba, y `ngc -p tsconfig.app.json`.

El comando Oracle registra los cambios de materias y planes en bitácora después del commit institucional; si el registro falla devuelve una advertencia sin presentar el guardado como fallido. La advertencia se conserva en la respuesta del intento para un reintento confirmado. Pasaron `node pruebas/validate-comando-materias-planes-oracle.cjs` y `node node_modules/typescript/bin/tsc --noEmit` en Back. El registro Oracle y la transacción institucional cruzan bases de datos y no son atómicos.

La suite existente `npm.cmd run validar:todas` pasó en Back el 2026-11-27, incluidas las pruebas simuladas de guardado, auditoría, transacciones y control Oracle. La invocación `npm run validar:todas` no pudo iniciarse por la política de ejecución de PowerShell; se utilizó `npm.cmd` para ejecutar la suite. Se repitió la prueba de tablas temporales MSSQL y se verificó también el resultado `APLICADA` devuelto por el lote real. La consulta de dependencias `node .work/materias-planes/lectura/investigar-dependencias-oracle.cjs` confirmó que la vista usa `ORACLEDBA.ESC_F_NOMBREGRUPO` y reveló el sinónimo público `S_ESC_F_NOMBREGRUPO`; el cuerpo de la función sigue sin ser visible para la cuenta disponible.

Al actualizar la revisión del borrador también se vuelven a comparar las áreas y obligaciones consultadas para las materias añadidas; si cambió el catálogo, la propuesta se conserva y no se revalida silenciosamente con datos diferentes. La suite aislada de Front pasó 116 pruebas y ESLint pasó para el editor y su prueba.

La investigación adicional del catálogo (`node .work/materias-planes/lectura/investigar-vigencia-columnas.cjs` y `node .work/materias-planes/lectura/investigar-vigencia-distribucion.cjs`) encontró `PLANESTU.FECHAVIGENCIA`, pero la distribución agregada no permite usarla como indicador de plan vigente: hay 182 planes sin alumnos con fecha pasada y 46 con alumnos sin fecha. Se mantiene pendiente verificar la fuente institucional de vigencia; no se asumió que una fecha pasada o tener alumnos sea equivalente a esa condición.

### Recuperación del borrador (2026-11-27)

El editor conserva la propuesta y la revisión originales de cada intento. Si se pierde la respuesta y después se modifica el borrador, `reintentar` consulta la solicitud original con la misma clave y señala que existen ediciones posteriores, sin reemplazarlas. La suite aislada de Front pasó 117 pruebas y ESLint pasó para el editor y sus pruebas. Este mecanismo aún debe conectarse al guardado general de la pantalla.

### Coordinación del guardado (2026-11-27)

Front incluye `GuardadoConjuntoMateriasPlanes`, que valida primero la propuesta, espera la confirmación de los demás cambios, vuelve a leer materias y catálogo antes de aplicar el borrador y conserva la fase para reintentar sin repetir pasos confirmados. Si ya se envió el cambio de materias, el reintento conserva la solicitud original incluso si hubo ediciones posteriores. El adaptador de las otras secciones debe proporcionar recuperación idempotente para su propia clave; todavía no está conectado al botón general de guardar.

En la copia aislada de Front pasaron 121 pruebas, ESLint para el coordinador y el editor y `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json`. El usuario indicó P2025 como periodo de prueba; una consulta agregada de solo lectura observó 3216 grupos, 51 con cero inscritos reportados. La clave concreta de un grupo de prueba está pendiente; no se modificó ningún grupo.

### Pruebas Oracle en grupos autorizados (2026-11-27)

El usuario autorizó dos grupos de prueba en P2025. Antes de operar se verificó que ambos tenían una sola materia y ninguna inscripción en sus relaciones. `node .work/materias-planes/lectura/probar-sustitucion-oracle-rollback.cjs` ejecutó una sustitución y verificó el resultado dentro de una transacción revertida; se confirmó después que las relaciones y la materia principal volvieron al estado previo y que no se agregó una relación curricular. `node .work/materias-planes/lectura/probar-sustitucion-oracle-confirmada.cjs` confirmó y releyó la sustitución en uno de los grupos, restauró la asignación anterior y verificó las relaciones, la principal y el conteo curricular. No se registraron datos de alumnos.

`node .work/materias-planes/lectura/probar-principal-oracle-rollback.cjs` mostró que pedir otra principal mientras se conserva la original no cambió la principal expuesta por la vista institucional; la verificación rechazó la propuesta y se revirtió la transacción. `node .work/materias-planes/lectura/probar-retiro-principal-oracle-rollback.cjs` verificó en el segundo grupo que, al retirar la principal y dejar una relación de la materia restante, la vista sí mostró la materia restante; la transacción se revirtió y se confirmó el estado previo. Esta última prueba usó exclusiones `-1` en las demás relaciones para evitar crear registros curriculares: no demuestra todavía la reasignación completa con cupo máximo para todos los planes.

Se amplió la prueba revertida con `node .work/materias-planes/lectura/probar-principal-mayor-oracle-rollback.cjs`: tampoco se observó el cambio de principal al mantener ambas materias y elegir una con ID mayor; el grupo quedó sin cambios. En cambio, `node .work/materias-planes/lectura/probar-retiro-completo-oracle-rollback.cjs` retiró la principal y reasignó todas las relaciones a la restante con cupo máximo dentro de una transacción; la vista mostró la principal solicitada y el resultado esperado. Tras el rollback se verificaron las relaciones originales y el conteo de registros curriculares. La reasignación completa no se confirmó de forma permanente, porque el procedimiento puede crear relaciones curriculares compartidas fuera del grupo de prueba.

La prueba revertida `node .work/materias-planes/lectura/probar-area-oracle-rollback.cjs` inspeccionó además el área elegida por el procedimiento en la sustitución de ejemplo: quedó asociada a una materia propia del plan (`propiaplan=S`) en su eje académico. Después del rollback se verificó el estado original del grupo. Esta observación corresponde al caso probado y no demuestra la selección de área de todos los planes.

Al no confirmar Oracle una principal distinta mientras ambas materias permanecen, el comando devuelve ahora el código `MATERIA_PRINCIPAL_NO_CONFIRMADA` con un mensaje específico. Pasaron `node pruebas/validate-guardar-materias-planes-oracle.cjs`, `node node_modules/typescript/bin/tsc --noEmit` y la repetición de `node .work/materias-planes/lectura/probar-principal-oracle-rollback.cjs`; en esta última se verificó nuevamente el rollback y el estado original.

En la integración aislada se probó además la transición de la tabla anterior al borrador: un cupo editado antes de abrir el nuevo editor se conserva en la propuesta y las relaciones originales se entregan por separado al guardado de las otras secciones. La suite aislada pasó 122 pruebas y ESLint pasó para el componente y su prueba. El código de esa integración sigue en `.work/`; no debe activarse hasta conectar el coordinador y comprobar la recuperación idempotente de los cambios de las otras secciones.

En la recuperación del comando Oracle se corrigió una distinción: si el intento inició y no se puede comprobar y conciliar el estado anterior, el servidor responde `ORACLE_RESULTADO_INCIERTO` en lugar de presentar la falla original como un rechazo confirmado. Si se verifica el estado anterior y la conciliación concluye como rechazada, conserva el error concreto. Pasaron `node pruebas/validate-comando-materias-planes-oracle.cjs` y `node node_modules/typescript/bin/tsc --noEmit`; la prueba incluye fallo de lectura durante la conciliación con dependencias simuladas.

### Reintento del guardado MSSQL de otras secciones (2026-11-27)

El guardado de grupo MSSQL acepta una clave opcional y, cuando se proporciona, registra el intento en el ledger y ejecuta el grupo y la bitácora en la misma transacción. Una repetición idéntica no ejecuta las sentencias de nuevo. Sin clave conserva la ruta previa. El cliente Front ya transmite la clave para ambos orígenes; el coordinador de materias todavía debe conectarse al botón general. El control requiere las tablas e índices del ledger presentes en el ambiente.

La primera revisión automática rechazó el cambio por su alcance en la ruta central. Se verificó en una copia aislada: `npm.cmd run validar:todas`, `node node_modules/typescript/bin/tsc --noEmit`, `node pruebas/validate-control-grupo-nuevo.cjs` y `node .work/materias-planes/control-grupo-mssql/verificar-transaccion-temporal.cjs`; las pruebas temporales cubren aplicación, replay, clave distinta y rollback. Con esa evidencia se autorizó aplicar la ruta optativa. La suite ampliada de Front encontró inicialmente una expectativa antigua que negaba `horariosIdentificados`; se ajustó al esquema vigente y la repetición pasó 150 pruebas. Se comprobó también que un duplicado de otra tabla no se presenta como conflicto del ledger. No se usaron grupos reales en estas pruebas MSSQL.

### Preservación de materias en el guardado conjunto MSSQL (2026-11-28)

El guardado agregado MSSQL acepta `preservarMateriasPlanes` para conservar la materia principal y las filas existentes de `GrupoMateria` y `GrupoPlanCompartido` mientras se guardan las demás secciones. La opción requiere un grupo existente, toma un bloqueo durante la transacción y calcula la bitácora con los valores existentes. Oracle rechaza esta opción: el procedimiento institucional tiene otra semántica y todavía debe resolverse por separado. La pantalla aún no utiliza esta opción ni está conectado el guardado conjunto.

En una copia aislada pasaron `npm.cmd run validar:todas`, `node pruebas/validate-control-grupo-nuevo.cjs` y `node node_modules/typescript/bin/tsc --noEmit`. Después de aplicar el cambio en Back también pasaron las dos últimas órdenes y `git diff --check`. La prueba específica inspecciona el SQL generado con dependencias simuladas; no demuestra por sí sola el flujo completo ni la concurrencia contra SQL Server.

El cliente Front puede solicitar explícitamente esa preservación tanto para el guardado de grupo como para el comando de espacios; no envía el indicador en el flujo habitual y rechaza solicitarlo para Oracle. En la copia aislada de Front pasaron 151 pruebas con `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts --progress=false` y compiló `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json`. El indicador aún no está conectado a la pantalla.

### Investigación de materia principal Oracle (2026-11-28)

La columna institucional `GRUPOMATEAREAPLAN.MATERIAPRINCIPAL` admite valores observados 0 y 1. En P2025 se observaron 159 relaciones con marca 1 y todas coincidían con la materia principal expuesta por la vista institucional; en ambos grupos autorizados las 88 relaciones originales tenían marca 0. Esta coincidencia es evidencia parcial, no demuestra cómo se debe establecer la principal ni que funcione para todas las configuraciones.

Las consultas `node .work/materias-planes/lectura/investigar-columnas-principal.cjs`, `investigar-campo-principal.cjs`, `investigar-distribucion-principal.cjs` y `comparar-marca-principal.cjs` fueron de solo lectura. `verificar-privilegios-marca.cjs` y `verificar-roles-marca.cjs` encontraron SELECT directo y ningún privilegio por roles activos para la tabla; `investigar-procedimiento-principal.cjs` no encontró argumentos con nombre PRINCIPAL entre los procedimientos institucionales visibles. SIPLE 1 permite elegir principal en su base MSSQL, pero su `Grupo.guardar` rechaza el guardado directo a ADG. No se modificó la marca Oracle ni se ha identificado una operación institucional autorizada para cambiarla.

### Identificación de cambios en el borrador (2026-11-28)

El componente del nuevo editor destaca las relaciones editadas e indica su materia y cupo anteriores; si no existía una relación persistida, lo señala. Si se restaura el valor original, retira el indicador. Cuando hay relaciones históricas duplicadas, enumera los valores anteriores sin descartarlos visualmente. En la copia aislada de Front pasaron 152 pruebas y ESLint del componente y su prueba. El componente todavía no está habilitado en la pestaña.

### Integración de la pestaña y guardado conjunto (2026-11-28)

Front conecta el editor de materias a la pestaña Planes y al botón general. La propuesta se valida antes de guardar otras secciones; tras confirmarlas se releen las materias y se conserva una clave de solicitud por operación. MSSQL solicita preservar las relaciones durante el primer paso. Una respuesta perdida provoca un reintento automático con la misma identidad; si sigue sin resolverse, se conserva el intento para continuarlo. Una advertencia de espacios mantiene el borrador, y la recuperación de un resultado parcial vuelve a comprobar la lectura antes de adoptar el estado consultado. El guardado no aplica materias cuando no se confirma un modificador del otro paso.

En la copia aislada pasaron 160 pruebas con `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts --progress=false`, la compilación `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json` y ESLint de los componentes y la prueba modificados. Las pruebas de integración usan servicios simulados; falta probar el recorrido completo con los grupos autorizados, validar la interfaz en ambos temas y resolver la selección de principal Oracle cuando permanecen ambas materias. `git diff --check` pasó en Front y Back tras aplicar la integración.

### Revisión de metadatos de planes MSSQL (2026-11-28)

La lectura incluye en la revisión el área y la marca `EsCupoMaximo` de cada relación persistida MSSQL. La transacción vuelve a compararlas bajo bloqueo antes de escribir; el editor también comprueba esos valores al adoptar la lectura posterior al guardado de otras secciones. En Oracle esos metadatos se devuelven como nulos: esta prueba no verifica la identidad de la relación curricular Oracle.

Pasaron en Back `node pruebas/validate-lectura-materias-planes.cjs`, `node pruebas/validate-guardar-materias-planes-mssql.cjs` y `git diff --check`; en la copia aislada pasaron `node node_modules/typescript/bin/tsc --noEmit` y `node .work/materias-planes/revision-metadatos/verificar-temporal.cjs`. Esta última ejecutó SQL real con tablas temporales y verificó que un cambio de área o de la marca de cupo máximo produce conflicto y rollback. `node .work/materias-planes/revision-metadatos/verificar-contrato.cjs` validó las cuatro operaciones GraphQL del cliente contra el esquema actualizado. La copia aislada de Front pasó 161 pruebas, compilación Angular y ESLint; `git diff --check` pasó después de aplicar Front. La consulta agregada `verificar-valores-maximo.cjs` observó únicamente valores 0 y 1 en el origen consultado.

### Identidad de relaciones Oracle y bloqueo acotado (2026-11-28)

La lectura Oracle incorpora a la revisión la identidad de la relación del grupo, la relación curricular y la marca institucional de principal. Antes de escribir, la transacción bloquea el grupo y sus relaciones, y compara esas identidades con la lectura anterior. La espera de cada bloqueo está limitada a cinco segundos; si se agota, devuelve `GRUPO_OCUPADO` y revierte. El editor también contrasta esas identidades al adoptar una lectura posterior. Esto detecta cambios de identidad que conservan programa, materia y cupo; no establece una materia principal distinta.

`node .work/materias-planes/lectura/comparar-identidad-relaciones.cjs` comparó la consulta con la vista institucional en los dos grupos autorizados: coincidieron las 88 relaciones de cada grupo. `node .work/materias-planes/identidad-oracle/probar-sustitucion-rollback.cjs` ejecutó una sustitución en transacción y verificó que los datos y las identidades originales se restauraron tras rollback. `node .work/materias-planes/identidad-oracle/probar-concurrencia-rollback.cjs` mantuvo un bloqueo en otra conexión, comprobó el rechazo acotado del guardado y verificó el estado original después de liberar los bloqueos. No se conservaron cambios en los grupos.

Después de aplicar los cambios pasaron en Back `node pruebas/validate-lectura-materias-planes.cjs`, `node pruebas/validate-guardar-materias-planes-oracle.cjs`, `node pruebas/validate-guardar-materias-planes-mssql.cjs` y `git diff --check`; en la copia aislada pasaron además `node pruebas/validate-comando-materias-planes-oracle.cjs`, TypeScript, validación del contrato GraphQL, 162 pruebas de Front, compilación Angular y ESLint. `git diff --check` pasó en Front. Las pruebas no demuestran aislamiento frente a una inserción simultánea de relaciones por otro proceso que no respete el bloqueo del grupo.

### Acciones de cupo en el nuevo editor (2026-11-28)

El editor de materias conserva la alternancia de cupo MAX y cero por programa y el atajo de doble clic con Ctrl para aplicarla a todos. También ofrece botones explícitos para usar MAX o cero en todos los programas y muestra el nombre del programa cuando está disponible. Estos cambios se mantienen en el borrador hasta guardar. En la copia aislada de Front pasaron 164 pruebas, compilación Angular y ESLint; `git diff --check` pasó en Front.

Se intentó inspeccionar la ventana de SIPLE para validar visualmente ambos temas, pero la selección de la ventana agotó el tiempo de espera de acceso. No se cuenta con evidencia visual para declarar aprobada la interfaz en modo claro, oscuro, responsivo o con navegación por teclado.

### Comandos GraphQL con los grupos Oracle autorizados (2026-11-28)

`node .work/materias-planes/lectura/preflight-graphql-real.cjs` validó sin escritura una propuesta de cambio de cupo. `node .work/materias-planes/lectura/probar-comando-graphql-real.cjs` ejecutó la mutación de cupo, verificó la lectura y el reintento con la misma clave, y restauró el cupo original. La prueba comprobó que el reintento no duplicó la bitácora y que las relaciones, sus identidades y el conteo curricular coincidían al terminar. El cambio y su restauración generaron dos entradas de bitácora del grupo de prueba.

`node .work/materias-planes/lectura/probar-altas-bajas-graphql-real.cjs` aplicó el alta de una materia existente y su relación con un programa; releyó el resultado, comprobó el reintento y ejecutó la baja para restaurar la materia y relación originales. Se verificaron las demás identidades, el área curricular original, la marca de principal, el catálogo y que no quedara una operación activa. El alta y la restauración generaron dos entradas de bitácora; la identidad interna de la relación sustituida puede cambiar al darse de baja y volver a crearla. Los grupos se habían comprobado sin inscritos.

`node .work/materias-planes/lectura/probar-rechazo-principal-graphql-real.cjs` intentó designar como principal la materia añadida conservando la original: el comando devolvió `MATERIA_PRINCIPAL_NO_CONFIRMADA`, concilió el intento sin guardarlo, no agregó bitácora y dejó el estado y catálogo anteriores. Esta prueba confirma el rechazo seguro, no el cumplimiento del cambio de principal.

Las pruebas usaron el esquema y resolvers reales, Oracle y el control y bitácora MSSQL reales; simularon la autenticación y el permiso del actor y suprimieron la emisión de sockets. No equivalen a una prueba de inicio de sesión, permisos reales ni recorrido visual desde Front. Las operaciones de prueba quedaron registradas en el control durable y en la bitácora de los grupos de prueba; no se guardaron datos de alumnos en esta documentación.

La comprobación final `node .work/materias-planes/lectura/verificar-estado-final-grupos.cjs` confirmó en ambos grupos autorizados la materia principal, las 88 relaciones, el cupo original del programa usado en la prueba, ausencia de inscritos y ausencia de operaciones activas.

### Identidad del intento ante fallos del control Oracle (2026-11-28)

La mutación de materias distingue ahora el control deshabilitado (`ORACLE_CONTROL_DESHABILITADO`), detectado antes de reservar, de una reserva cuyo resultado no se pudo confirmar (`ORACLE_CONTROL_NO_DISPONIBLE`). El editor conserva la clave y reintenta la segunda situación; la primera permite corregir el borrador. En la copia aislada pasaron `node pruebas/validate-comando-materias-planes-oracle.cjs`, TypeScript, 166 pruebas de Front y ESLint de los archivos modificados. Las pruebas de fallos utilizan servicios simulados.

### Recreación equivalente durante el guardado conjunto Oracle (2026-11-28)

Después de confirmar el guardado de otras secciones, el coordinador puede aceptar que Oracle haya recreado únicamente los identificadores internos de las relaciones. La comprobación sigue exigiendo que coincidan las materias, programas, cupos, relaciones curriculares, marcas de principal, catálogos e inscritos. La excepción solo se habilita para Oracle en el guardado conjunto; una lectura ordinaria o un grupo MSSQL sigue comparando también el identificador. El guardado de materias usa después la nueva revisión y vuelve a verificar el estado bajo bloqueo.

En la copia aislada de Front pasaron 168 pruebas, compilación Angular y ESLint. Las pruebas verifican aceptación de identificadores recreados, rechazo por cambios de relación curricular, marca o inscritos, y conservación del borrador. Son pruebas simuladas: todavía falta comprobar este caso combinado con el procedimiento institucional real. `node pruebas/validate-comando-materias-planes-oracle.cjs` y `git diff --check` pasaron en Back; `git diff --check` pasó en Front. Si cambian los datos académicos durante la actualización, el flujo conserva el borrador pero todavía requiere una forma de revisar y reconciliar el conflicto sin dejar el editor detenido.

### Conflictos al retirar una materia elegida (2026-11-28)

Se corrigió una secuencia con tres materias obligatorias para un programa: si el usuario ya había elegido una y después la elimina, el borrador vuelve a solicitar una elección cuando quedan dos obligatorias e invalida la confirmación anterior. Si la materia elegida permanece, se conserva la decisión. Las dos pruebas nuevas reprodujeron el fallo antes de la corrección; después pasaron 170 pruebas de Front en la copia aislada, compilación Angular y ESLint. `git diff --check` pasó en Front y Back. Esta corrección no resuelve el cambio de materia principal Oracle ni la reconciliación de cambios simultáneos.

### Revisión de cambios simultáneos (2026-11-28)

El editor permite revisar un conflicto de revisión antes o después de guardar otras secciones. Conserva el borrador, presenta la propuesta y el valor actual de cada programa afectado y exige resolverlo antes de guardar; si cambió la lista de materias, solicita confirmarla. Los programas que desaparecieron del origen y del catálogo pueden descartarse explícitamente. Cuando otras secciones ya se confirmaron, no se repiten al guardar la propuesta revisada; si todavía no se habían enviado, sus cambios permanecen pendientes. Dos lecturas del grupo rodean la consulta de planes y se rechaza la revisión si el grupo cambia durante ella.

En Back se corrigió la carrera en la que la revisión cambiaba después de reservar el intento pero antes de invocar el procedimiento Oracle: cuando se comprueba que la escritura no se inició, se cierra el intento como rechazado con la revisión observada. Si no se puede conciliar, el resultado sigue siendo incierto. Pasaron `node pruebas/validate-comando-materias-planes-oracle.cjs`, TypeScript en copia aislada y `node .work/materias-planes/conflicto-reserva/verificar-conciliacion-temporal.cjs`, que ejecutó la conciliación sobre una tabla temporal MSSQL. En Front pasaron 178 pruebas, compilación Angular y ESLint en la copia aislada; incluyen conservar y resolver el conflicto, usar el valor actual, mantener cambios aún no enviados, no repetir otros cambios confirmados y detectar una segunda modificación durante la consulta. Estas pruebas usan servicios simulados para la integración de pantalla y no sustituyen la revisión visual ni un recorrido concurrente completo en la aplicación.

### Áreas de programas históricos (2026-11-28)

La lectura ahora considera las áreas SP y CU de los programas que ya tienen relaciones persistidas, aunque no aparezcan en el catálogo vigente; los programas ausentes sin relación histórica no se incorporan por este cambio. Esto evita tratar automáticamente como AC una materia obligatoria de un programa histórico al reasignarla. Las pruebas de lectura y guardado MSSQL pasaron con datos simulados, incluida una relación histórica CU; la copia aislada de Front pasó 179 pruebas. El preflight GraphQL real de un grupo autorizado volvió a pasar sin escrituras y `git diff --check` pasó en ambos repositorios.

La consulta de solo lectura `node .work/materias-planes/lectura/listar-argumentos-grupo-materia.cjs` buscó operaciones institucionales visibles con argumentos de grupo y materia y encontró únicamente `SIPF1_ALTAGMAP22`. No identifica un mecanismo autorizado para marcar la principal conservando ambas materias.

### Preparación del guardado combinado Oracle (2026-11-28)

`node .work/materias-planes/lectura/probar-recreacion-completa-rollback.cjs` retiró y recreó dentro de una transacción revertida las 88 relaciones de uno de los grupos autorizados mediante `SIPF1_ALTAGMAP22`. Durante la transacción coincidieron programa, materia, cupo, relación curricular y marca de principal, y no aumentó el conteo de relaciones curriculares de la materia. Tras el rollback se verificaron también las identidades originales y el conteo. La prueba utiliza secuencias Oracle, cuyos números pueden avanzar aunque la transacción se revierta.

El guardado completo institucional también elimina y reconstruye reservas, mensajes y características del grupo, y contiene commits internos. El grupo de prueba tiene 33 reservas de origen para dos sesiones; la tabla de características no es visible con la cuenta disponible. Por ello no se ejecutó ese guardado completo de prueba: no se ha podido verificar que sea posible restaurar todos sus efectos. La simulación anterior comprueba las relaciones, no sustituye la prueba combinada completa.

### Verificación del área elegida por Oracle (2026-11-28)

Para una relación nueva o recreada cuya materia es obligatoria para el programa, el guardado Oracle comprueba antes del commit que el área elegida por el procedimiento coincida con una de las áreas obligatorias SP o CU. Identifica el área mediante la vista institucional, programa, materia y ciclo sugerido; si no puede distinguir un área única o no coincide, revierte y devuelve `AREA_OBLIGATORIA_NO_CONFIRMADA`. Un cambio exclusivo de cupo de una relación existente no exige corregir su área anterior.

En los tres identificadores de materia probados, `node .work/materias-planes/lectura/analizar-ambiguedad-areas.cjs` no encontró áreas ambiguas al comparar programa, materia y ciclo; esto no demuestra que no existan en todo el catálogo. `node .work/materias-planes/lectura/probar-area-obligatoria-rollback.cjs` observó SP para la relación de ejemplo y revirtió la transacción. `node .work/materias-planes/validar-area-oracle/probar-area-inconsistente-rollback.cjs` alteró únicamente la expectativa en memoria, observó el rechazo y verificó el estado original. Después de aplicar la validación, `node .work/materias-planes/lectura/probar-altas-bajas-graphql-real.cjs` volvió a pasar con el grupo autorizado, incluido replay y restauración; generó dos entradas adicionales de bitácora del grupo de prueba. Pasaron `node pruebas/validate-guardar-materias-planes-oracle.cjs`, TypeScript y `git diff --check` en Back. La prueba de discrepancia no modificó el catálogo ni conservó cambios en el grupo.

### Rechazos GraphQL con HTTP 200 (2026-11-28)

El editor reconoce como rechazos confirmados los códigos de validación y rollback de materias, incluso cuando GraphQL responde con HTTP 200. Conserva el borrador para corregirlo y no reintenta automáticamente una escritura rechazada. En cambio, si el código indica un resultado incierto, mantiene la misma clave de solicitud. Pasaron 185 pruebas de Front en la copia aislada y ESLint; las pruebas cubren área obligatoria, inscritos, programa omitido, grupo ocupado, operación no aplicada y resultado incierto con HTTP 200.

### Búsqueda de materias por clave (2026-11-28)

La búsqueda usada por el editor acepta la clave de materia en MSSQL, además del nombre y la búsqueda existente por grupo. Las consultas de búsqueda de ambos orígenes utilizan parámetros para el texto, el periodo y la fecha. La condición de vigencia y la búsqueda alternativa por grupo se conservan.

En Back pasaron `node node_modules/ts-node/dist/bin.js pruebas/validate-materias-nombre-directo.ts`, `node node_modules/typescript/bin/tsc --noEmit` y `git diff --check -- src/clases/Materias.ts pruebas/validate-materias-nombre-directo.ts`. La prueba cubre clave en MSSQL, la alternativa por grupo y parámetros con caracteres especiales en Oracle. La consulta de solo lectura `node .work/materias-planes/busqueda/verificar-busqueda-real.cjs` encontró la clave de ejemplo en ambos orígenes. No se realizó ninguna escritura con esta comprobación.

En SIPLE1, `ReporteGrupos.definirMateriaPrincipal` llama a `setMateria` y después a `Grupo.guardar`. Ese guardado actualiza `Grupo.Materia` en MSSQL y rechaza el guardado directo a ADG; por sí solo no identifica un mecanismo Oracle para conservar ambas materias y designar la principal. Se solicitó información sobre un procedimiento institucional o pantalla que permita hacerlo.

### Lectura y preflight MSSQL con datos existentes (2026-11-28)

Las consultas de relaciones e inscritos de MSSQL se ejecutaron sin errores con `node .work/materias-planes/lectura/verificar-consultas-mssql.cjs`. Después, `node .work/materias-planes/lectura/verificar-lectura-mssql-real.cjs` construyó un grupo existente, leyó una relación, 83 programas y los conteos agrupados de inscritos, y ejecutó el preflight GraphQL: sin cambios devolvió cero pasos y con un cupo modificado devolvió uno. Con `--sin-relaciones` se repitió para un grupo sin relaciones persistidas: la lectura devolvió cero relaciones y 83 programas y el preflight no produjo pasos. Ambas pruebas fueron de solo lectura; simularon autenticación y permisos. No verifican escritura ni el renderizado del relleno en la interfaz.

Con `node .work/materias-planes/lectura/verificar-lectura-mssql-real.cjs --con-inscritos` se confirmó que el preflight rechaza retirar la materia principal de un grupo leído con inscritos en esa materia. Es una comprobación de solo lectura del resolver y sus consultas reales, con autenticación y permisos simulados; no verifica la carrera entre el preflight y la escritura.

### Área de relaciones existentes (2026-11-29)

El adaptador del editor muestra el área guardada de una relación MSSQL cuando el origen la proporciona y sus metadatos corresponden a la fila. Si el usuario confirma la misma materia, el área mostrada se conserva. Cuando no hay área disponible en los metadatos, se mantiene el cálculo anterior a partir del catálogo; esto incluye las relaciones Oracle, cuya lectura no entrega el área persistida. Por tanto, el área mostrada para Oracle sigue siendo una inferencia y no demuestra el área exacta guardada.

En la copia aislada de Front pasaron 188 pruebas con `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts --progress=false`; incluyen metadatos desalineados y conservación del área. Pasaron también ESLint sobre adaptador, borrador y sus pruebas, la compilación Angular `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json` y `git diff --check` en Front.

La consulta de investigación de solo lectura `node .work/materias-planes/lectura/investigar-origen-area.cjs` terminó con `ORA-12170` el 2026-11-29, antes de obtener la definición de la vista o las columnas del catálogo. No se pudo confirmar con ella un mapeo exacto del área en Oracle. Debe repetirse cuando la conexión esté disponible; las comprobaciones Oracle documentadas en fechas anteriores no prueban la conectividad actual.

El 2026-11-30 se repitió esa consulta y se obtuvo la definición de `V_SIPF1_RCTMATERIA`: el área procede de `ESC_OBTENERAREA` sobre el identificador de área curricular, salvo PAP. La consulta directa `node .work/materias-planes/lectura/comprobar-area-por-identidad.cjs` devolvió `ORA-00904` para esa función con la cuenta disponible. Como alternativa de lectura, `node .work/materias-planes/lectura/comprobar-area-unica.cjs` comparó programa, materia y ciclo contra la vista: las 88 relaciones de cada grupo de prueba tenían una sola área candidata; las consultas tardaron aproximadamente 4,4 y 3,5 segundos. Este resultado no descarta ambigüedades en otros grupos. Para usarlo en el editor debe mostrarse un área solo cuando la correspondencia sea única y verificar el impacto en el tiempo de lectura.

Se integró esa identificación en la consulta de áreas existente, sin agregar otra consulta a la base: Oracle devuelve `areaIdentificada` cuando todas las filas del mismo programa, materia y ciclo coinciden en un área no vacía. Si hay varias áreas, una vacía o ninguna coincidencia, la interfaz muestra `—`. El campo es informativo y no modifica la revisión ni las validaciones de escritura. En la copia aislada, `node .work/materias-planes/area-identificada/verificar-lectura-real.cjs` identificó las 88 áreas de un grupo autorizado y comprobó la compatibilidad de la revisión; la lectura de materias tardó 519 ms en esa ejecución, sin contar la construcción previa del grupo. No se escribió en Oracle.

Pasaron en Back `node pruebas/validate-lectura-materias-planes.cjs`, TypeScript en copia aislada y la validación de las cuatro operaciones GraphQL con `node .work/materias-planes/revision-metadatos/verificar-contrato.cjs`. En Front pasaron 189 pruebas, compilación Angular y ESLint en copia aislada. `git diff --check` pasó en ambos repositorios. Los tests cubren un área única, candidatos ambiguos y ausencia de datos; sigue pendiente la validación visual.

### Búsqueda ampliada del mecanismo de principal Oracle (2026-11-30)

Las consultas de solo lectura `node .work/materias-planes/lectura/listar-operaciones-relacion.cjs` y `node .work/materias-planes/lectura/listar-nombres-principal.cjs` no encontraron operaciones visibles con argumentos de relación o principal ni con principal en su nombre. `node .work/materias-planes/lectura/investigar-campo-principal.cjs` tampoco encontró referencias visibles a la columna en el código accesible. La visibilidad depende de los permisos de la cuenta y no demuestra que no exista un procedimiento institucional oculto.

`node .work/materias-planes/lectura/analizar-principal-multimateria.cjs` comparó datos agregados de 19 grupos de P2025 con más de una materia y una principal identificable: en 14 la principal tenía el mayor número de relaciones y en 10 tenía el ID mayor. Esta muestra no identifica la regla institucional y descarta tratar cualquiera de esos dos criterios como un mecanismo general comprobado. Sigue pendiente la respuesta sobre el procedimiento o pantalla institucional que cambie la principal conservando ambas materias.

`node .work/materias-planes/lectura/probar-orden-principal-rollback.cjs` probó otra secuencia en un grupo autorizado sin inscritos: sustituyó una relación por una materia con relación curricular ya existente, retiró temporalmente las demás y después las recreó mediante `SIPF1_ALTAGMAP22` con autocommit desactivado. La principal observada fue la original al agregar la materia, la nueva cuando quedó como única y nuevamente la original al recrear las demás. La transacción se revirtió y se comprobaron las identidades de las relaciones originales y el conteo del catálogo. La prueba puede avanzar secuencias Oracle y no demuestra comportamiento para grupos con inscritos; la secuencia ensayada no permite elegir la nueva principal conservando ambas.

### Relaciones duplicadas MSSQL (2026-11-30)

`node .work/materias-planes/lectura/verificar-duplicados-mssql.cjs` localizó mediante una consulta de solo lectura un grupo existente de P2025 con más de una relación para un programa. La lectura conservó las filas duplicadas y `planificaMateriasPlanes` devolvió `PLAN_DUPLICADO_ORIGEN` al intentar preparar una propuesta sin resolverlas. Esta comprobación no escribió datos ni ejercitó la interfaz o la persistencia de la resolución.

### Clasificación de respuestas de guardado (2026-11-30)

El editor reconoce rechazos confirmados de permisos, grupo protegido o inexistente y referencia inválida aunque GraphQL responda con HTTP 200. Las respuestas HTTP 408, 425 y 429 sin un rechazo confirmado conservan el intento y su clave; si llegan códigos contradictorios, un resultado incierto tiene prioridad. Esto evita descartar una identidad de operación cuya aplicación no se pudo determinar.

En la copia aislada de Front pasaron 197 pruebas, ESLint sobre el componente y su prueba, y la compilación Angular. Los casos nuevos simulan las respuestas de GraphQL y HTTP; no sustituyen una prueba de interrupción real de red o de permisos reales.

### Guardado Oracle después de integrar el área (2026-11-30)

`node .work/materias-planes/lectura/probar-comando-graphql-real.cjs` volvió a ejecutar sobre un grupo autorizado la mutación GraphQL real de un cupo, su lectura posterior y el reintento con la misma clave. El reintento no duplicó la bitácora; después se restauró el cupo y se verificaron las relaciones, sus identidades y el catálogo. El cambio y su restauración agregaron dos entradas de bitácora del grupo de prueba. La prueba usó autenticación y permisos simulados y suprimió sockets; no verifica la interfaz ni el guardado combinado con otras pestañas.

También se repitió `node .work/materias-planes/lectura/probar-rechazo-principal-graphql-real.cjs`: Oracle rechazó y reconcilió el intento de cambiar la principal conservando ambas materias, mantuvo el estado y el catálogo originales y no agregó bitácora. Esta prueba confirma el rechazo seguro; el cambio de principal sigue sin estar implementado para ese caso.

### Revisión visual aislada (2026-11-30)

Se renderizó el componente Angular de materias y planes en Chrome Headless con datos simulados y los estilos globales disponibles en la copia de pruebas. Se capturaron vistas claras y oscuras a 1280 px y oscura a 420 px con `node .work/materias-planes/ui/capturar-visual.cjs`. La primera revisión detectó texto con poco contraste en botones secundarios oscuros y tablas demasiado comprimidas. Se ajustaron los colores, los fondos y bordes de las secciones, y el ancho mínimo de las tablas dentro de contenedores con desplazamiento horizontal. La segunda captura muestra el resultado en ambos temas y en móvil; las columnas fuera del ancho móvil requieren desplazamiento horizontal.

La captura se hizo en un componente aislado, con datos simulados y el marco de Jasmine visible; no reemplaza una revisión del diálogo integrado, navegación por teclado ni una prueba con la aplicación conectada. La primera ejecución de la captura terminó por tiempo de espera del arnés; se redujo la espera y la segunda terminó correctamente.

Después del ajuste de estilos, la suite aislada de edición terminó con 197 pruebas aprobadas y `git diff --check` pasó en Front.

### Secuencia conjunta MSSQL sobre tablas temporales (2026-11-30)

`node .work/materias-planes/conjunto/verificar-mssql-temporal.cjs` capturó las sentencias generadas por el guardado agregado del grupo con `preservarMateriasPlanes` y por el guardado de materias; las ejecutó en orden contra tablas temporales MSSQL. Se verificó el cambio de cupo de la otra sección, la nueva materia y relación, la conservación de la relación no modificada y los dos intentos confirmados. Con `--fallo-materias` se forzó un error de bitácora en el segundo paso: el cambio de la primera sección quedó confirmado, mientras se revirtieron la materia y su intento y permanecieron las relaciones originales.

La prueba ejecutó SQL real sobre tablas temporales con datos sintéticos; la generación de sentencias se capturó mediante un sustituto de la conexión. No ejercitó el coordinador de Front, permisos, la red ni un grupo real. Los dos pasos son transacciones separadas, por lo que una falla en el segundo deja el primero confirmado y la interfaz debe conservar y comunicar lo pendiente, como cubren las pruebas simuladas del coordinador.

### Navegación de tablas por teclado (2026-11-30)

Los contenedores desplazables de materias y planes tienen nombre accesible, pueden recibir foco y muestran un indicador de foco. En Chrome Headless con el componente aislado a 420 px, `node .work/materias-planes/ui/capturar-visual.cjs` enfocó la tabla de planes y envió flechas derechas: el desplazamiento horizontal cambió de 0 a 120 px. Pasaron 198 pruebas de edición y ESLint de la prueba del componente. No se verificó un lector de pantalla ni el diálogo completo conectado.

### Materia Oracle sin programa persistible (2026-11-30)

En el mecanismo Oracle disponible, las materias del grupo se obtienen de sus relaciones y el procedimiento elimina una relación al recibir cupo `-1`. Por tanto, no se ha encontrado una forma de conservar una materia que no tenga al menos una relación con cupo cero o mayor. Antes el preflight aceptaba esa propuesta, permitía guardar otras secciones y la operación de materias fallaba después al verificar el resultado. Ahora el preflight devuelve `MATERIA_SIN_PLAN_ORACLE` con la clave de la materia y una indicación para asignarle un programa; el borrador permanece editable. MSSQL sigue admitiendo materias sin relaciones. Esta validación hace explícita una limitación de la implementación Oracle actual, no completa el requisito de poder conservar una materia sin programas.

Pasaron las pruebas de planificación, lectura y guardado de ambos orígenes con dependencias simuladas, TypeScript en copia aislada y 199 pruebas de Front con ESLint. `node .work/materias-planes/sin-plan/verificar-preflight-real.cjs` ejecutó el preflight GraphQL de solo lectura con un grupo autorizado y confirmó el rechazo antes de escribir; simuló autenticación y permisos. `git diff --check` pasó en ambos repositorios.

Se agregó una prueba del botón general con servicios simulados y cambios pendientes de cupo y materias: ante `MATERIA_SIN_PLAN_ORACLE` en preflight no se llama al guardado del grupo ni al de espacios o materias, ambos borradores permanecen y se presenta el mensaje. La suite aislada pasó 200 pruebas y ESLint de la prueba modificada.

El 2026-11-30 se volvió a consultar el código institucional visible con `node .work/materias-planes/lectura/investigar-alta-inicio.cjs` y `node .work/materias-planes/lectura/investigar-procedimientos.cjs`. `SIPF1_ALTAGMAP22` exige grupo, materia, clave de plan y cupo no nulos; un cupo negativo entra en la rama de eliminación de la relación sin inscritos. Esto confirma por inspección que ese procedimiento no ofrece una entrada sin plan para conservar una materia. No descarta otro mecanismo institucional que no sea visible para la cuenta.

### Autorización durante la recuperación (2026-11-30)

Un rechazo de sesión o alcance en un reintento no demuestra si el intento anterior, cuya respuesta se perdió, llegó a aplicarse. El coordinador conserva la fase y la clave de ese intento hasta obtener una respuesta que resuelva su resultado. Para una solicitud inicial sin incertidumbre anterior, los códigos de sesión y alcance sí se presentan como rechazo confirmado, incluso con HTTP 200. La distinción se aplica tanto al paso de otras secciones como al de materias.

En copia aislada pasaron 205 pruebas de Front, compilación Angular y ESLint; las pruebas simularon una pérdida de respuesta seguida de sesión vencida o pérdida de alcance y después recuperaron el mismo intento. `git diff --check` pasó en Front. No se simuló una interrupción real de red ni una expiración real de sesión.

### Captura del cambio de espacios combinado (2026-11-30)

Se corrigió un caso en el que una huella previa de espacios podía hacer que el primer envío combinado usara una clave distinta de la que conservaba el coordinador para reintentar. El coordinador conserva ahora una captura de la solicitud de espacios y su clave durante ese intento; un reintento usa ambos valores originales. Una advertencia confirmada sigue dejando el borrador para iniciar una nueva solicitud revisada.

La prueba del botón general simuló una huella previa, una respuesta perdida y un cambio posterior en el estado de notificación; verificó que los dos envíos tenían el mismo contenido y clave, y que materias se aplicaba una sola vez después. Pasaron 206 pruebas de Front, compilación Angular y ESLint en la copia aislada. La prueba usa servicios simulados y no acredita un reintento de red real ni el guardado combinado Oracle institucional.

### Sesión durante el seguimiento de espacios (2026-11-30)

El servicio de espacios distingue un rechazo de autorización recibido antes del seguimiento de uno recibido al consultar o reenviar una operación cuya respuesta inicial se perdió. En el segundo caso devuelve `OPERACION_ESPACIOS_PENDIENTE`, para que el coordinador conserve la captura y clave. Si llega tardíamente un error de la primera llamada después de iniciado el seguimiento, espera el resultado de este. Se probaron ambas rutas, el reenvío automático y la recuperación desde el botón general con dependencias simuladas: pasaron 211 pruebas de Front, compilación Angular y ESLint en la copia aislada.

La revisión del Back mostró que la reserva durable de espacios se crea después de varias validaciones. Aún debe investigarse la carrera entre dos solicitudes simultáneas con la misma clave cuando una obtiene un rechazo previo a la reserva mientras la otra sigue en curso; estas pruebas no la descartan y no prueban una caída real de red.

### Reserva temprana de espacios (2026-11-30)

Se reprodujo con servicios simulados que dos envíos con la misma clave podían devolver un rechazo previo a la reserva y, después, una aplicación del primer envío. Back ahora registra la identidad y la solicitud en estado `PREPARANDO` antes de las validaciones que pueden rechazarla. Los reintentos consultan ese registro; una preparación válida pasa de forma atómica a `EJECUTANDO` junto con los grupos reservados, mientras un rechazo se registra como resultado durable. Una preparación interrumpida cuyo plazo vence se cierra como no aplicada antes de permitir escrituras. El plazo inicial de preparación es de dos minutos y se renueva mientras el proceso sigue activo; la recuperación depende de la ejecución del proceso de recuperación configurado.

No se agregó una migración: `node .work/materias-planes/reserva-temprana/verificar-esquema-real.cjs` comprobó por lectura la unicidad de actor y clave y que no hubiera restricciones de estado ni triggers activos en la tabla consultada. `node .work/materias-planes/reserva-temprana/verificar-sql-temporal.cjs` ejecutó las sentencias sobre tablas temporales MSSQL y verificó reserva, duplicado, rechazo durable, transición y recuperación de una preparación vencida sin aplicar grupos. `node pruebas/validate-reserva-espacios-temprana.cjs` cubrió reintentos simultáneos con almacenamiento simulado; también pasaron los 31 escenarios de edición manual, la prueba de notificaciones, TypeScript, `npm.cmd run validar:todas` en copia aislada y `git diff --check` en Back. No se escribieron grupos reales ni se enviaron correos. Falta comprobar una caída real de red y el recorrido combinado Oracle institucional.

Las validaciones rechazadas también generan un registro durable en la tabla de operaciones. El despliegue debe incluir el recuperador actualizado para que reconcilie los nuevos registros `PREPARANDO`; una versión anterior los consulta como pendientes, pero no los recupera.

Después de integrar el cambio, `npm.cmd run validar:todas` también terminó correctamente en el repositorio Back.

`node .work/materias-planes/reserva-temprana/verificar-concurrencia-sql.cjs` ejecutó dos solicitudes simultáneas mediante conexiones MSSQL reales contra una tabla temporal compartida. Una sola obtuvo la preparación y terminó con un rechazo durable; la otra recibió estado pendiente y una consulta posterior recuperó el rechazo. Se verificó una sola fila y se eliminó la tabla temporal. La validación de la propuesta estuvo simulada, sin escrituras de grupos ni correos. La colisión normal de la misma clave se dejó de registrar como error y se repitió la prueba con ese ajuste.

### Efectos del guardado institucional en ambos grupos de prueba (2026-11-30)

La consulta de solo lectura `node .work/materias-planes/lectura/comprobar-efectos-grupos.cjs` encontró 33 reservas y tres mensajes en cada uno de los dos grupos autorizados. La cuenta no puede leer la tabla de características y la búsqueda por nombre en objetos accesibles encontró únicamente su sinónimo público. Por ello no se ejecutó el guardado completo con commits internos: sigue sin poder comprobarse la conservación o restauración de todos sus efectos. Esta consulta no modificó los grupos.

### Retiro de principal con dos materias restantes en Oracle (2026-11-30)

`node .work/materias-planes/lectura/probar-principal-dos-restantes.cjs` preparó dos materias adicionales en el grupo autorizado, retiró todas las relaciones de la principal original y consultó la principal con la transacción aún abierta. En este caso Oracle eligió la materia de mayor ID entre las dos restantes, como pide la regla. La prueba forzó un rollback y comprobó que las relaciones, su identidad y metadatos, la principal original y el número de registros curriculares volvieran a coincidir. Es evidencia de un caso concreto, no demuestra que la función institucional siempre aplique esa regla; la implementación comprueba la principal observada antes de confirmar y rechaza la operación si no coincide.

### Protección del borrador ante una carga tardía (2026-11-30)

La carga inicial de la pestaña podía terminar después de abrir el editor de materias y borrar su borrador. Front descarta ahora una respuesta de carga si cambió el grupo, comenzó otra carga, se abrió otro editor o se modificó el borrador durante la espera. Una prueba reproduce la secuencia con una respuesta diferida y verifica que permanece el cupo editado; falló antes de la corrección y pasó después. En la copia aislada pasaron las 212 pruebas de edición con `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-planes/editar-planes.component.spec.ts --progress=false`, la compilación `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json` y ESLint de los dos archivos modificados. No sustituye la prueba visual integrada.

La misma protección se amplió para una reconciliación del borrador y para cambios de cupo en la vista anterior mientras hay una recarga pendiente. Ambas pruebas fallaron antes del ajuste y pasaron después; la suite anterior terminó con 214 pruebas correctas, y volvieron a pasar la compilación Angular y ESLint de los archivos modificados.

### Interacción integrada de la pestaña (2026-11-30)

Una prueba Angular monta la plantilla real de la pestaña junto con el componente real del editor: pulsa «Administrar materias», busca y agrega una materia, comprueba la propuesta del programa obligatorio con cupo máximo y que el componente padre emite el cambio para el guardado. Los servicios del catálogo y de lectura están simulados; los componentes PrimeNG ajenos al recorrido se omiten mediante `NO_ERRORS_SCHEMA`. La suite aislada terminó con 215 pruebas correctas usando el comando anterior, y ESLint pasó para la prueba. No se verificaron inicio de sesión, persistencia real ni apariencia del diálogo completo.

### Materia sin programas en MSSQL (2026-11-30)

`node .work/materias-planes/conjunto/verificar-mssql-temporal.cjs --materia-sin-plan` ejecutó sobre tablas temporales MSSQL las sentencias generadas para guardar otra sección y luego agregar una materia sin relaciones de programa. El resultado confirmó la materia adicional, las relaciones originales y ambos pasos aplicados. La captura de sentencias sustituyó la conexión al generarlas; no se modificó ningún grupo real. La consulta `node .work/materias-planes/lectura/verificar-grupos-prueba-mssql.cjs` no encontró en MSSQL los grupos de P2025 autorizados para Oracle, por lo que sigue pendiente contar con un grupo de prueba de ese origen para una prueba real.

La variante `node .work/materias-planes/conjunto/verificar-mssql-temporal.cjs --cambiar-principal` partió de dos materias existentes con un programa cada una. Tras guardar otra sección y cambiar la principal, verificó en tablas temporales la nueva principal, ambas marcas y la conservación de las dos relaciones y sus cupos. La generación de las sentencias se capturó con una conexión sustituida; no se ejercitó un grupo real ni la interfaz.

### Recarga del grupo confirmado (2026-11-30)

La protección de cargas tardías podía descartar la recarga posterior al guardado: el evento se emite después de actualizar el grupo del padre, pero antes de que Angular actualice la entrada del componente de planes. La recarga usa ahora el grupo confirmado incluido en el evento y acepta la transición entre la referencia anterior y la confirmada, sin aceptar otro grupo ni perder cambios hechos durante la consulta. Una prueba con respuesta diferida verifica el reemplazo del editor y la visualización de la nueva materia principal. La suite aislada pasó 216 pruebas; también pasaron la compilación Angular y ESLint de los archivos modificados. La prueba no sustituye un guardado real de extremo a extremo.

### Identificación del grupo en eventos (2026-11-30)

La pestaña filtraba los eventos solo por clave, por lo que el guardado de otro periodo u origen con la misma clave podía recargarla y descartar su editor. Ahora también compara periodo y origen cuando vienen en el evento. La prueba de ambos casos falló antes de la corrección y pasó después; la suite aislada terminó con 217 pruebas correctas y pasaron compilación Angular y ESLint de los archivos modificados.

La búsqueda de solo lectura `node .work/materias-planes/lectura/listar-candidatos-todos-esquemas.cjs` no encontró operaciones visibles fuera de `ORACLEDBA` con argumentos que identifiquen grupo y materia o materia principal. Esta búsqueda por nombres de argumentos no demuestra que no exista otro mecanismo institucional.

### Programas ausentes al retirar la principal (2026-11-30)

Al quitar la materia principal, el borrador reasignaba también a cupo máximo los programas que solo aparecían por relleno con `-1`, aunque no existiera una relación en el origen. Ahora esos renglones derivados conservan `-1` y adoptan la materia principal restante; las relaciones existentes siguen la regla de reasignación a máximo. La prueba de ambos comportamientos falló antes del ajuste y pasó después. En la copia aislada pasaron 218 pruebas de edición, la compilación Angular y ESLint de los archivos modificados; no se escribieron grupos reales.

`node .work/materias-planes/conjunto/verificar-mssql-temporal.cjs --quitar-principal` comprobó también la persistencia del retiro en tablas temporales MSSQL: con dos materias restantes seleccionó la de ID mayor, reasignó el plan correspondiente en AC con cupo máximo y conservó la otra relación CU y su cupo. La generación de las sentencias se capturó con una conexión sustituida; no se modificó un grupo real ni se ejercitó la interfaz.

### Inscripción posterior a la preparación en MSSQL (2026-11-30)

`node .work/materias-planes/conjunto/verificar-mssql-temporal.cjs --inscrito-durante` preparó una sustitución sin inscritos, confirmó el primer paso de otro cambio e insertó una inscripción sintética antes del segundo paso. La transacción de materias devolvió `51032`, conservó las relaciones anteriores y no confirmó su intento; el primer paso permaneció aplicado. La ejecución usó SQL real sobre tablas temporales y una captura de sentencias con conexión sustituida. No verificó concurrencia entre conexiones ni modificó inscripciones reales.

### Nuevo grupo autorizado en MSSQL (2026-11-30)

Tras recibir nuevas referencias de prueba, `node .work/materias-planes/lectura/verificar-nuevos-grupos.cjs` comprobó que los dos grupos existen en ambos orígenes y que las consultas no reportan inscritos. `node .work/materias-planes/lectura/probar-mssql-grupo-rollback.cjs` ejecutó sobre uno de ellos el SQL de alta de una materia y su relación obligatoria SP dentro de una transacción externa que se revirtió; antes del rollback comprobó ambos registros y después comparó el estado del grupo y sus materias y planes con el inicial. La captura de la sentencia usó una conexión sustituida. No se probó aún la mutación GraphQL completa ni una confirmación real en MSSQL; la bitácora y el control de intento de esta prueba también quedaron revertidos.

`node .work/materias-planes/lectura/probar-altas-bajas-nuevo-grupo.cjs` ejecutó la mutación GraphQL Oracle en uno de los nuevos grupos: agregó una materia, sustituyó un plan obligatorio, releyó el resultado y repitió la solicitud con la misma clave sin duplicar bitácora. Después retiró la materia y restauró la relación; comparó las demás relaciones y sus metadatos, el catálogo y la ausencia de operación activa. Quedaron dos entradas de bitácora de prueba. Se simularon autenticación y permisos y se suprimieron las notificaciones por socket; no se ejercitaron la interfaz ni el guardado conjunto institucional.

`node .work/materias-planes/lectura/probar-mssql-graphql-real.cjs` ejecutó y confirmó la mutación GraphQL MSSQL de alta de materia y relación SP, releyó el grupo y comprobó el reintento idempotente. Luego retiró la materia mediante la mutación y verificó las relaciones originales. Como el guardado creó una marca de materia principal que no existía originalmente, la prueba eliminó únicamente esa fila creada por ella, bajo bloqueo y tras verificar materia, planes e inscritos. Se confirmó la restauración de materias, relaciones y marcas originales; quedaron dos registros de bitácora, los intentos confirmados y una fecha de modificación actualizada. Se simularon autenticación y permisos y se suprimieron sockets; no se probó la interfaz ni el guardado conjunto real.

La variante `node .work/materias-planes/lectura/probar-mssql-sin-plan-real.cjs` confirmó mediante GraphQL MSSQL el alta y la relectura de una materia sin programas, además de su reintento idempotente. La prueba retiró la materia, limpió bajo bloqueo la marca principal creada durante el recorrido y verificó las relaciones y marcas originales. Quedaron dos entradas de bitácora, los intentos y una fecha de modificación actualizada. Se simularon autenticación y permisos y se suprimieron sockets; no se probó la interfaz.

`node .work/materias-planes/lectura/probar-mssql-principal-real.cjs` agregó una segunda materia y cambió la principal mediante GraphQL MSSQL, comprobando en la relectura que ambas permanecían y que sus marcas eran correctas. Luego retiró la nueva principal, verificó que la materia original volviera a ser principal y restauró bajo bloqueo las marcas físicas originales. Quedaron tres entradas de bitácora, los intentos y una fecha de modificación actualizada. Autenticación y permisos fueron simulados, sin sockets ni interfaz.

`node .work/materias-planes/lectura/probar-mssql-respuesta-perdida.cjs` expuso el esquema y resolver reales en un servidor HTTP local, cerró la conexión después de confirmar el alta en MSSQL y reenvió la misma solicitud y clave. El reintento recuperó el resultado sin duplicar la bitácora. La prueba retiró la materia y restauró las relaciones y marcas originales; quedaron dos entradas de bitácora, los intentos y una fecha de modificación actualizada. Se simularon autenticación y permisos y se suprimieron las notificaciones por socket. No se probó el servidor desplegado ni el cliente Angular.

### Relación obligatoria CU en Oracle (2026-11-30)

`node .work/materias-planes/lectura/probar-area-cu-rollback.cjs` comprobó en una transacción revertida que la sustitución de un plan por una materia obligatoria CU seleccionó una relación con área CU única y conservó el estado y catálogo al revertir. Después, `node .work/materias-planes/lectura/probar-cu-graphql-real.cjs` ejecutó la mutación real de alta, relectura y reintento idempotente; el guardado comprobó el área obligatoria antes de confirmar. La baja posterior restauró las relaciones y el catálogo; quedaron dos entradas de bitácora de prueba. La autenticación y los permisos fueron simulados, sin sockets ni interfaz.

### Guardado conjunto sobre grupo MSSQL autorizado (2026-11-30)

`node .work/materias-planes/lectura/probar-conjunto-mssql-grupo-rollback.cjs` ejecutó en las tablas reales de un grupo autorizado las sentencias generadas para guardar otra sección con preservación de materias y luego agregar una materia con un plan SP. Ambas operaciones corrieron dentro de una transacción externa: se verificaron los valores esperados y se forzó un rollback. La comparación posterior confirmó sin cambios las tablas de grupo, materias, planes, horarios, mensajes y revisión. La generación de sentencias se capturó con conexión sustituida; no se ejercitaron Front, autenticación ni confirmaciones independientes de los dos pasos.

Al repetir esa prueba se compararon también los horarios, mensajes y revisiones **dentro** de la transacción, después de ambos pasos y antes del rollback. Coincidieron en el grupo probado; la ausencia de diferencias tras el rollback, por sí sola, no habría demostrado esa conservación durante el guardado. Esta comprobación no cubre todas las combinaciones posibles de datos.

La comprobación `node .work/materias-planes/lectura/comprobar-efectos-nuevos-grupos.cjs` encontró reservas y mensajes en los dos nuevos grupos Oracle; la cuenta sigue sin acceso a sus características. El recorrido institucional completo Oracle permanece sin ejecutar, pues no se ha comprobado la restauración de todos sus efectos.

### Respuesta HTTP perdida en Oracle (2026-11-30)

`node .work/materias-planes/lectura/probar-oracle-respuesta-perdida.cjs` expuso el resolver y esquema reales en un servidor HTTP local, cerró la conexión después de confirmar el alta en Oracle y reenvió la misma solicitud con la misma clave. El reintento recuperó el resultado sin duplicar la bitácora; después se restauraron las relaciones y se verificó el catálogo. Quedaron dos entradas de bitácora de prueba. Se simularon autenticación y permisos y se suprimieron sockets; no se ejercitaron Angular ni el servidor desplegado.
