# Alta de grupos: seguimiento de implementación

Actualizado el 16 de diciembre de 2026. Los repositorios oficiales de Front y Back contienen el formulario, las operaciones de creación y los ajustes de captura de [la especificación](referencias/implementacion-alta.md). La aceptación con escritura institucional en ambos orígenes sigue pendiente.

## Planes repetidos al copiar un grupo, 16 de diciembre de 2026

Antes de abrir el editor, `crearEditorCopiaAlta` conserva una sola fila por combinación de plan, materia y cupo. La comparación ignora espacios exteriores y diferencias de mayúsculas en el plan. Una clave de materia numérica equivale a la misma clave recibida como texto. El área se sigue obteniendo del catálogo. Si un plan tiene distintas materias o cupos, la captura sigue pidiendo una elección. El grupo base y la edición de grupos existentes quedan intactos.

En Front pasaron la compilación de Angular, ESLint, `git diff --check` con avisos de fin de línea y 44 pruebas en Chrome Headless. Se verificaron el cupo MAX, el envío de una sola fila al guardar una copia y la detección de diferencias reales. Se usaron servicios simulados y una entrada temporal de Karma con `zone.js/testing` y las tres suites indicadas. Se retiró la entrada al terminar. Queda pendiente copiar y guardar en un entorno de prueba un grupo que devuelva filas idénticas.

```powershell
node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit
node node_modules/eslint/bin/eslint.js src/app/components/alta-grupo/alta-grupo-materias.ts src/app/components/alta-grupo/alta-grupo-materias.spec.ts src/app/components/alta-grupo/alta-grupo.component.spec.ts
git diff --check -- src/app/components/alta-grupo/alta-grupo-materias.ts src/app/components/alta-grupo/alta-grupo-materias.spec.ts src/app/components/alta-grupo/alta-grupo.component.spec.ts
$env:CHROME_BIN = 'C:/Program Files/Google/Chrome/Application/chrome.exe'
node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadless --main=src/app/testing/copia-planes-test-main.ts --ts-config=C:/SIPLE/siple-orquestador/.work/copia-planes/tsconfig.spec.json --include=src/app/components/alta-grupo/alta-grupo-materias.spec.ts --include=src/app/components/editar-grupo/editar-planes/materias-planes-borrador.spec.ts --include=src/app/components/alta-grupo/alta-grupo.component.spec.ts --progress=false
```

## Carga semanal del 16 de diciembre de 2026

El Back calcula la carga semanal en altas nuevas y por copia. Multiplica `horasSemanales` por dos si la clave del período comienza con `V`. Una materia de 4 h admite 8 h en Verano. El [interruptor global para Enlaces](../administracion-sistema/permisos-creacion-edicion-grupos.md) solo modifica el tratamiento de diferencias medibles. Se conservan las reglas de materias con cargas distintas, datos insuficientes, sesiones en línea, administradores, empalmes y cupos.

### CONTRATO ACTUALIZADO

- Módulo de alta de grupos y configuración, GraphQL. Desplegar el Back antes del Front. Sin fechas ni paginación nuevas.
- `configuracionSistema` y `guardarConfiguracionSistema(campo: String!, valor: String!)` admiten `OBLIGAR_HORAS_CATALOGO_ENLACES` de tipo `booleano`, con `SI` o `NO`. Solo el administrador puede modificarlo.
- `altaGrupo` incorpora `AltaGrupoInput.confirmarDiferenciaHoras: Boolean` opcional. Omitirlo, enviar `null` o `false` equivale a no confirmar. El servidor vuelve a evaluar la configuración al reintentar.
- Con diferencia y obligación activa, devuelve `NO_CREADO` con la corrección en `advertencias`. Con obligación inactiva devuelve `NO_CREADO` con el aviso en `advertencias` y `ResultadoAltaGrupo.advertenciaHoras: String`. Este último campo es nulo en los demás casos.
- «Volver a la captura» conserva el borrador. «Guardar de todos modos» reintenta con una clave de solicitud nueva y `confirmarDiferenciaHoras: true`. Las confirmaciones de ocupación permanecen independientes.

### Verificación local del 16 de diciembre

- En Back pasaron `node ./node_modules/typescript/bin/tsc --noEmit --incremental false`, `node --check scripts/inicializar-configuracion-siple.cjs` y `node -r ts-node/register/transpile-only pruebas/<prueba>.ts` para `validate-alta-grupo`, `validate-flujo-alta`, `validate-configuracion-sistema`, `validate-configuracion-autorizacion` y `validate-configuracion-graphql-entorno`. La mutación simulada aceptó 8 h en Verano, rechazó 4 h en modo obligatorio incluso con confirmación y permitió 4 h en modo aviso tras confirmar.
- Pasaron también `node -r ts-node/register/transpile-only pruebas/<prueba>.ts` para `validate-configuracion-entorno`, `validate-materias-nombre-directo`, `validate-comprobante-alta` y `validate-alta-oracle`. En Back, `node` por entrada estándar validó con `graphql.validate` las seis operaciones de `AltaGrupoGateway` contra el esquema integrado.
- En el orquestador, `powershell -ExecutionPolicy Bypass -File .work/verificar-horas-local.ps1` probó la sentencia de guardado en una tabla temporal de SQL Express local. Pasaron la inserción, la actualización y la conservación de los permisos existentes.
- En Front pasaron `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` y `npm.cmd run preflight:css-vars`. ESLint pasó con `node ./node_modules/eslint/bin/eslint.js src/app/components/alta-grupo/alta-grupo-borrador.ts src/app/components/alta-grupo/alta-grupo-borrador.spec.ts src/app/modules/admin/pages/configuracion-sistema/configuracion-sistema.component.html src/app/components/alta-grupo/alta-grupo-gateway.ts src/app/modules/admin/pages/configuracion-sistema/configuracion-sistema.component.ts src/app/components/alta-grupo/alta-grupo.component.spec.ts src/app/components/alta-grupo/alta-grupo.component.ts src/app/modules/admin/pages/configuracion-sistema/configuracion-sistema.component.spec.ts`.
- En la copia aislada `.work/front/integracion`, con datos simulados, pasaron 41 de 41 pruebas en Chrome. Se verificaron el interruptor en ambos sentidos, el bloqueo, la cancelación sin perder sesiones, el reintento confirmado y la captura de 8 h en Verano. Comando ejecutado en la copia de Front

  ```powershell
  node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --progress=false --include=src/app/components/alta-grupo/alta-grupo.component.spec.ts --include=src/app/components/alta-grupo/alta-grupo-borrador.spec.ts --include=src/app/components/alta-grupo/alta-grupo-seguimiento.spec.ts --include=src/app/modules/admin/pages/configuracion-sistema/configuracion-sistema.component.spec.ts
  ```

- Los ocho archivos de Front probados coinciden por SHA-256 con los oficiales. Pasó `npm.cmd run build -- --output-path=C:/SIPLE/siple-orquestador/.work/front/produccion-horas --progress=false` con avisos de Browserslist y CommonJS de `exceljs`. En los tres repositorios pasó `git diff --check` con avisos de fin de línea.
- Pendiente en un entorno institucional de prueba con sesiones de administrador y Enlace. Alternar la opción, recargar la configuración y repetir el alta de Verano en Planeación y Producción con 8 h y 4 h, incluyendo la cancelación.

## Contratos en integración

- El catálogo de alta utiliza `catalogoAltaMateriasPlanes` para obtener materias, programas y áreas sin exigir un grupo persistido. El contrato completo se está coordinando entre Front y Back.
- `GrupoActualizado` podrá incluir `creado: true` y `departamento` opcional para identificar un grupo recién creado. Para Oracle, el departamento corresponde al área de trabajo real del grupo, no necesariamente a la materia.

## Refresco de vistas

Front consume el aviso de creación después de releer el grupo, e incorpora o vuelve a consultar las listas pertinentes. Si no se conoce el departamento, el reporte afectado se consulta de nuevo. Las modificaciones en otras vistas existentes y el comportamiento con dos sesiones reales siguen pendientes de prueba integrada.

El 2026-12-03 se ejecutó en la copia aislada del Front la suite `npx.cmd ng test --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/services/grupos-realtime-sync.service.spec.ts --progress=false`: 255 pruebas aprobadas, incluidos el anuncio tras la lectura, las respuestas fuera de orden y la reutilización de una clave eliminada. La compilación `npx.cmd ng build --configuration production --progress=false` fue correcta para una revisión previa; registró una advertencia existente de CommonJS por `exceljs`. Es necesario repetir las verificaciones al integrar todos los cambios.

## Oracle: evidencia preliminar

`SIPF1_ALTAGRUPO2` busca por período y clave truncada a nueve caracteres. La línea 71 elige entre inserción y actualización. La 121 obtiene el identificador insertado y la 177 confirma el encabezado y los cambios en sus dependencias. Hay otra confirmación en la línea 205.

El Back contiene una ruta interna en `src/clases/AltaGrupoOracle.ts`. Abre una transacción `SERIALIZABLE` en una conexión dedicada, consulta la clave y solo invoca la función si estaba libre en esa instantánea. Registra el intento antes de la llamada. Ante un error, recupera un punto de guardado para distinguir un rechazo anterior al primer `COMMIT` de un resultado desconocido. Si detecta contención de clave y pudo revertir al punto de guardado, relee la clave desde una nueva transacción. El procedimiento y la comprobación inicial comparten la instantánea hasta el primer `COMMIT`. [Aislamiento de transacciones en Oracle](https://docs.oracle.com/en/database/oracle/oracle-database/21/cncpt/data-concurrency-and-consistency.html)

El 3 de diciembre, la prueba temporal `node -r ts-node/register/transpile-only pruebas/comprobar-colision-lectura.ts` detectó una clave existente en la base de pruebas usando la ruta real. El adaptador de la prueba solo permitía la instrucción de aislamiento y la lectura de clave. La consulta de versiones de fila devolvió `ORA-01031`. Falta probar con dos escritores y con pérdida real de respuesta. La recuperación debe basarse en el registro de la operación y mantener el resultado incierto cuando no se pueda atribuir la escritura.

## Formulario y validación del 3 de diciembre de 2026

El formulario standalone de Front incluye la selección de materias y planes, las notas, la captura de cupos y horarios y la cuadrícula de ocupación. La búsqueda invalida respuestas pendientes al cambiar los bloques o el espacio. La cuadrícula filtra las sesiones por el salón elegido, incluso para grupos con varios salones. Se puede reemplazar la principal, quitar la anterior y seguir agregando materias.

El Back expone `permisoAltaGrupo`, `catalogoAltaMateriasPlanes` y `espaciosAlta`. El validador recibe las horas semanales de catálogo y los intervalos de plantilla. Para el enlace verifica el departamento, la ventana, el bloque y las reglas de cupo. El origen de la carga semanal común sigue pendiente de definición.

| Entorno | Comando | Resultado |
| --- | --- | --- |
| Front, copia de integración | `.\node_modules\.bin\ng.cmd test --watch=false --browsers=ChromeHeadlessSinGpu --karma-config=karma.alta.conf.js --main=src/app/testing/alta-grupos-test-main.ts --ts-config=tsconfig.alta-grupos-spec.json --include=src/app/components/alta-grupo/alta-grupo.component.spec.ts --progress=false` | 12 pruebas aprobadas. Tres interactúan con el formulario renderizado, incluyendo selección en par, descarte de una búsqueda tardía y ocupación de un salón. |
| Front, copia de integración | `.\node_modules\.bin\ng.cmd build --configuration production --progress=false` | Compilación correcta. Advertencias de navegadores, CommonJS de `exceljs` y hoja de estilo `layout-light.css` ausente en la copia de compilación. La revisión visual manual sigue pendiente. |
| Back, copia de integración | `.\node_modules\.bin\tsc.cmd --noEmit` | Correcto, incluida la ruta interna de Oracle. |
| Back, copia de integración | `node -r ts-node/register/transpile-only pruebas/validate-alta-grupo.ts` | Pasaron las comprobaciones de rol, departamento, cupo, carga y horario de plantilla. |
| Back, copia de integración | `node -r ts-node/register/transpile-only pruebas/validate-alta-mssql-control.ts` | Comprobó el orden de la protección de clave y las escrituras en el SQL generado. La conexión fue simulada. |
| Back, copia de integración | `node -r ts-node/register/transpile-only pruebas/validate-alta-oracle.ts` | Comprobó colisión, rechazo anterior al primer commit, pérdida de respuesta y orden de las operaciones con conexión simulada. |

Queda pendiente integrar la propuesta de clave, la entrada desde Grupos por materia y el guardado completo del borrador para ambos orígenes. La aceptación de la creación, la persistencia de los detalles y el refresco entre usuarios requiere pruebas de extremo a extremo.

## Avance del 4 de diciembre de 2026

El formulario avisa de la diferencia de cupo cuando el administrador desactiva el ajuste al espacio. Al cancelar, distingue un formulario vacío de uno con datos capturados. La suite del Front indicada arriba pasó con 13 pruebas tras incorporar el caso de descarte.

El Back calcula el primer consecutivo libre dentro del período y origen. La clave sin número corresponde al primer grupo y la primera alternativa termina en `2`, según el ejemplo de CLA-01. La columna de MSSQL admite diez caracteres y la rutina de Oracle recibe nueve efectivos. En P2025 se comprobó mediante lecturas de ambos orígenes que, partiendo de una clave existente, la alternativa propuesta estaba libre. Comandos ejecutados en la copia del Back: `node -r ts-node/register/transpile-only pruebas/consultar-consecutivo-lectura.ts` y `node -r ts-node/register/transpile-only pruebas/validate-clave-alta.ts`. El primero es un diagnóstico temporal de solo lectura.

El guardado interno MSSQL reintenta con otro consecutivo solo si la transacción identifica una colisión. Conserva la identidad del borrador aunque cambie la candidata y recupera la clave que se confirmó. La comprobación activa utiliza la misma clave de operación. Si el envío todavía no ha alcanzado la base, registra el intento como descartado para impedir una escritura tardía después de autorizar otro intento. Se ejecutaron `node -r ts-node/register/transpile-only pruebas/validate-alta-mssql-control.ts`, `npm.cmd run validar:guardar-grupo` y `.\node_modules\.bin\tsc.cmd --noEmit`. Las pruebas de escritura usan una conexión simulada.

La UI aún requiere conectar el cálculo de la letra por horario, el acceso desde Grupos por materia, las operaciones GraphQL de creación y comprobación y la navegación posterior. Sigue pendiente verificar el alta completa con escritura real en cada origen.

## Integración del 7 de diciembre de 2026

Desde «Grupos por materia», el botón de alta consulta el permiso y abre el borrador con el contexto seleccionado. El Front llama a `propuestaClaveAlta`, `ocupacionSesionesAlta`, `altaGrupo` y `comprobarAltaGrupo`. La respuesta identifica el origen, el período y la clave que se asignó. Si se pierde la respuesta se consulta el mismo intento. La UI conserva el borrador mientras el resultado es incierto.

En MSSQL, la inserción y el registro del intento comparten transacción. En Oracle, el encabezado devuelve el identificador que se usa para las materias, los planes y las sesiones. Se conserva el resultado de creación si falla un horario y se identifica el día, las horas y el espacio afectados. La protección de espacios para enlaces vincula la selección libre a usuario, origen, período y horario. Los dos orígenes verifican la ocupación otra vez al guardar y permiten confirmar una ocupación sobrevenida.

| Entorno y comando | Evidencia obtenida |
| --- | --- |
| Back oficial · `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts` | Ejecución por GraphQL con conexiones simuladas. En MSSQL hubo aviso de ocupación, elección del siguiente consecutivo y una sola escritura al repetir el intento. En Oracle se conservó el alta y el aviso de la sesión rechazada tras comprobar y repetir el intento. |
| Back oficial · `.\node_modules\.bin\tsc.cmd --noEmit` | Compilación correcta. |
| Back oficial · `node -r ts-node/register/transpile-only pruebas/validate-alta-grupo.ts` y `node -r ts-node/register/transpile-only pruebas/validate-comprobante-alta.ts` | Pasaron los casos de roles, horarios, cupos y comprobación de la selección de espacio. |
| Back de integración · `node -r ts-node/register/transpile-only pruebas/contrato-alta-front.ts` | Los siete documentos GraphQL del formulario y sus variables pasaron la validación contra el esquema. |
| Back de integración · `node -r ts-node/register/transpile-only pruebas/validate-busqueda-espacios-oracle.ts --oracle` con la configuración del entorno cargada | Oracle ejecutó SELECT con datos sintéticos. Para las búsquedas MSSQL se incluye una actividad y un grupo de otro período y se excluye el grupo Oracle del período seleccionado. Pasaron también los escenarios previos de ocupación. |
| Front de integración · comando de Karma de la sección del 3 de diciembre | Pasaron 16 pruebas del borrador, materiales curriculares, formulario y comprobación, antes de los ajustes de captura del 7 de diciembre. |
| Front de integración · `.\node_modules\.bin\ng.cmd build --configuration production --progress=false` | Compilación correcta. Persisten las advertencias de Browserslist, CommonJS de `exceljs` y la ruta de `layout-light.css` en la copia de compilación. |

Las consultas de catálogo de solo lectura devolvieron `HorasTeoricas`, `HorasLaboratorio`, `HorasBCD` y `HorasTIE` en las dos fuentes. Falta confirmar qué campo o suma representa la carga semanal. La regla funcional ya está acordada: si las materias tienen cargas distintas el enlace elige libremente. Hasta disponer del cálculo, el Back devuelve un aviso a los enlaces si no puede validar una carga síncrona. Los administradores y la sesión asíncrona en línea se validan por sus reglas propias.

Para el cierre queda ejecutar el alta con datos de prueba autorizados, releer grupo, principal, planes y horarios en cada origen y observar el aviso en otra sesión. Los ejemplos de grupos autorizados para probar la edición no identifican materias y espacios de prueba para una nueva alta.

## Captura y búsqueda de espacios del 11 de diciembre de 2026

El formulario reutiliza la cuadrícula de Grupos por espacio para mostrar los grupos y las reservas del salón seleccionado. La tabla abre con los filtros «Salón» y «Libre». La asignación manual permite buscar varios horarios juntos. Al cambiar de modo o modificar los horarios se descartan los resultados anteriores.

Desde el 14 de diciembre de 2026, los Enlaces también pueden buscar y agregar sesiones en modo «Asignación manual». Cada sesión conserva su modo de captura hasta el guardado. El Back admite horarios fuera de plantilla en ese modo, comprueba que las sesiones manuales no se empalmen y sigue verificando la carga semanal y el comprobante de disponibilidad del espacio. La regla de pareja sigue aplicando cuando ambas sesiones se tomaron de la plantilla.

- El Back compiló con `node ./node_modules/typescript/bin/tsc --noEmit --incremental false`. Pasaron `node -r ts-node/register/transpile-only pruebas/validate-alta-grupo.ts` y `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts`.
- El Front compiló con `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit`. En una copia temporal con el arranque de Karma aislado, `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/components/alta-grupo/alta-grupo.component.spec.ts --include=src/app/components/alta-grupo/alta-grupo-borrador.spec.ts` aprobó 28 pruebas, incluida la búsqueda y el envío a guardado de una sesión manual de tres horas como Enlace, con persistencia simulada.

El 14 de diciembre de 2026 se habilitó el campo **Clave** para Enlaces cuando la materia principal del grupo nuevo pertenece a un nivel distinto a Licenciatura. El Back aplica la regla usando el catálogo curricular y calcula la letra del horario incluso cuando la clave se capturó manualmente. Las comprobaciones de disponibilidad de la clave se ejecutan en el guardado de cada origen.

Para la clave manual se repitieron las compilaciones anteriores y `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts`. Pasaron los casos de Maestría y Licenciatura en ambos orígenes con persistencia simulada y las 29 pruebas del formulario con el comando de Chrome anterior en la copia temporal.

## Alta a partir de un grupo existente

El botón **Agregar grupo** está a la derecha de **Eliminar grupo**, en Generales. Comprueba el permiso de alta en el período y origen del grupo actual y abre **Nuevo grupo** como borrador con los datos guardados del original. Copia las materias, relaciones con planes vigentes, cupos, tipo, idioma, liberación, notas, modificadores y horarios. La clave del grupo nuevo sigue el flujo normal de propuesta de clave y la asignación docente queda a cargo del flujo correspondiente.

Al abrir el borrador se ejecuta **Filtrar** para todos los horarios. Cada sesión física recibe un espacio activo y libre del mismo tipo cuando hay una opción. Se prefiere una capacidad que cubra el cupo y se reutiliza el mismo espacio para los bloques de un espacio original cuando es posible. Los espacios virtuales conservan su modalidad. El alta verifica los comprobantes, la capacidad y las demás reglas correspondientes al rol. Si alguna sesión queda pendiente, se conserva en la tabla con una acción para buscarle espacio y la captura informa el requisito antes de guardar.

El 14 de diciembre de 2026 el Front compiló con `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit`. El comando de Chrome de esta sección aprobó 31 pruebas en la copia temporal. Los escenarios nuevos cubren la copia con salón y laboratorio, el envío explícito al guardar y el bloqueo cuando falta un espacio del tipo requerido. Se usó persistencia simulada.

## Menú de ocupación y transición de los reportes

La vista **Ocupación** de **Nuevo grupo** muestra el menú de la plantilla a los administradores. Si un Enlace intenta crear un grupo con una materia de otro departamento, el aviso aparece en Grupos por materia o dentro del selector de materias del alta, según dónde ocurrió la selección.

En los reportes de materia y oferta, el renglón eliminado se desvanece durante dos segundos. Al retirarlo, los renglones que ocupan su espacio se deslizan hacia arriba durante 300 ms. El desplazamiento respeta la preferencia de movimiento reducido del navegador.

El 14 de diciembre de 2026 el Front compiló con `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit`. En la copia temporal del Front pasaron 39 pruebas con `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/components/alta-grupo/alta-grupo.component.spec.ts --include=src/app/components/alta-grupo/alta-grupo-borrador.spec.ts --include=src/app/modules/grupos/pages/animar-filas-al-borrar.directive.spec.ts --include=src/app/modules/grupos/pages/grupos-materia/grupos-materia-alta.spec.ts`.

Al abrir el alta desde **Agregar grupo**, la ventana se monta directamente en el documento. Los estilos del divisor ahora se anclan al contenido de **Nuevo grupo**, que conserva el fondo oscuro y el contraste aunque la ventana cambie de ubicación en el DOM. El mismo comando de Chrome aprobó 40 pruebas en la copia temporal, incluida la comprobación de los colores efectivos del alta en modo oscuro.

## Validación de clave y salida del alta

La captura admite hasta 10 caracteres en MSSQL y 9 en Oracle. El Back aplica el mismo límite antes de consultar el registro de la operación. Los rechazos de validación de cupos devuelven a la captura. Cuando el resultado es incierto, el usuario puede comprobar el mismo intento o cerrar con una confirmación. El cierre conserva la incertidumbre del resultado y no inicia otra escritura. En Generales, los botones de eliminar y agregar grupo tienen una separación de 14 px con el tamaño de fuente base del navegador.

El 14 de diciembre de 2026 pasaron `node ./node_modules/typescript/bin/tsc --noEmit --incremental false`, `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts` y `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit`. En la copia temporal pasaron 30 pruebas con `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/components/alta-grupo/alta-grupo.component.spec.ts --include=src/app/components/alta-grupo/alta-grupo-seguimiento.spec.ts`. Se midió la separación en Chrome con el CSS del editor y dos botones en un documento temporal.

## Actualización del reporte tras el alta

El aviso de creación podía llegar sin departamento y activar una recarga completa del reporte de Oferta. El Front usa el departamento de la materia principal del grupo recién leído cuando el aviso omite ese dato. Grupos por materia también inserta la fila en el reporte compatible sin recargar la lista. Si el alta corresponde a otro contexto, abre el período, origen y materia confirmados y consulta su reporte.

El 14 de diciembre de 2026 pasó `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit`. En la copia temporal pasaron 11 pruebas con `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/services/grupos-realtime-sync.service.spec.ts --include=src/app/modules/grupos/pages/grupos-materia/grupos-materia-alta.spec.ts`.

El período y las notas se expanden desde sus enlaces. El editor de mensajes conserva las notas al contraerlo y el contador desaparece al borrar la última. Los cuatro cupos de captura se muestran juntos y el alta envía 999 como cupo máximo. La confirmación de descarte usa PrimeNG y «Volver» conserva el borrador. La convención está en [las instrucciones del repositorio](../../../AGENTS.md) y en [la descripción del proyecto](../../../README.md).

| Entorno | Comando | Resultado |
| --- | --- | --- |
| Front de integración | Comando de Karma de la sección del 3 de diciembre | 21 pruebas aprobadas, incluidas la ocupación al cambiar de salón, la selección individual con Ctrl, tres sesiones manuales en una búsqueda, los filtros y el orden de la tabla, el descarte y las notas. |
| Front de integración | `.\node_modules\.bin\ng.cmd test --watch=false --browsers=ChromeHeadlessSinGpu --karma-config=karma.entrada.conf.js --main=src/app/testing/entrada-alta-test-main.ts --ts-config=tsconfig.entrada-alta-spec.json --include=src/app/modules/grupos/pages/grupos-materia/grupos-materia-alta.spec.ts --progress=false` | Pasaron las cinco pruebas de entrada desde Grupos por materia. |
| Front oficial | `npm.cmd run build` | Compilación de producción correcta. Angular informó advertencias de compatibilidad de navegadores y de la dependencia CommonJS de `exceljs`. |
| Front de integración | `node capturar-alta.cjs` con la prueba visual de Karma activa | Se inspeccionó el formulario renderizado en Chrome en tema claro y oscuro con una materia de ejemplo. |
| Back oficial | `.\node_modules\.bin\tsc.cmd --noEmit` | Compilación correcta. |
| Back oficial | `node -r ts-node/register/transpile-only pruebas/validate-datos-alta.ts` | Tipos, idiomas, cupo máximo y notas verificados con los dos orígenes simulados. |
| Back oficial | `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts` y `node -r ts-node/register/transpile-only pruebas/validate-alta-mssql-control.ts` | Pasaron los escenarios de persistencia simulada, incluidas las notas y la repetición de la misma operación. |

Para la aceptación integral siguen pendientes la fórmula institucional de horas semanales, una alta real de prueba por origen con relectura y la comprobación con dos usuarios simultáneos.

## Guardado y avisos de alta del 12 de diciembre de 2026

El Back acepta los idiomas tal como los envía el formulario y los guarda con la grafía del catálogo. `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts` verificó en el Back oficial el envío de «ESPAÑOL» para MSSQL y «FRANCÉS» para Oracle con conexiones simuladas. También pasó `.\node_modules\.bin\tsc.cmd --noEmit`.

«Grupos por espacio» procesa cada alta del salón abierto aunque coincidan varios avisos. El formulario también incorpora el grupo a la cuadrícula de ocupación y evita duplicarlo si recibe el aviso repetido. El comando de Karma de la sección del 3 de diciembre pasó 22 pruebas, incluidas ambas comprobaciones con avisos simulados. A16 sigue pendiente con dos sesiones reales.

`npm.cmd run build` compiló el Front oficial con los cambios de ocupación. La comprobación de CSS no encontró variables indefinidas. Angular mantuvo las advertencias de navegadores y de `exceljs`.

El Back oficial pasó las comprobaciones `validate-alta-grupo`, `validate-nomenclatura-alta`, `validate-comprobante-alta`, `validate-control-alta-oracle`, `validate-alta-oracle` y `validate-clave-alta`. Se ejecutaron con `node -r ts-node/register/transpile-only pruebas/<comprobación>.ts`.

Para ESP-03 y A06, el servidor valida la familia del catálogo cuando un enlace elige dos bloques síncronos de plantillas con pareja. `node -r ts-node/register/transpile-only pruebas/validate-alta-grupo.ts` comprobó el caso de lunes en salón y miércoles en videoconferencia, el rechazo de lunes con jueves y la excepción de administrador. La prueba suministra la carga semanal y los bloques mediante datos de ejemplo. El caso completo sigue pendiente con el catálogo institucional. También pasó `.\node_modules\.bin\tsc.cmd --noEmit` en el Back oficial.

Para CUP-03, el formulario y el servidor rechazan un cupo de reingreso mayor al general, igual que en Edición de grupos. Se probó con cupo general de 18, reingreso de 24 y máximo de 999. Pasaron las 22 pruebas del Front, `node -r ts-node/register/transpile-only pruebas/validate-alta-grupo.ts` para ambos roles y `.\node_modules\.bin\tsc.cmd --noEmit` en la copia de integración. Los archivos probados se incorporaron a los dos repositorios oficiales.

Después de guardar en Oracle, el alta relee la materia principal y las relaciones activas de materia, programa y cupo. Si Oracle devuelve una asignación distinta, el resultado avisa que se deben revisar los planes del grupo creado. `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts` pasó con un procedimiento simulado que respondió correctamente y una relectura que devolvió el plan faltante como ausente. El aviso se conservó al comprobar y repetir la operación. También pasó `.\node_modules\.bin\tsc.cmd --noEmit` en la copia de integración. Sigue pendiente la relectura con datos institucionales autorizados.

Una consulta Oracle de solo lectura reprodujo el rechazo al encontrar dos registros con la misma clave de período. El alta ahora usa el ID configurado en el catálogo de SIPLE y comprueba que Oracle lo reconozca para esa clave. La consulta corregida devolvió una sola área de trabajo para el caso reportado. El formulario conserva el motivo que devuelve GraphQL cuando la comprobación confirma que el grupo no se creó. Pasaron las 23 pruebas de alta del Front en la copia de integración y `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts` y `.\node_modules\.bin\tsc.cmd --noEmit` en el Back oficial. La consulta a Oracle se limitó a lectura.

Los errores de guardado se muestran en un diálogo de PrimeNG que permite volver a la captura. Cuando Oracle rechaza el encabezado, el Back registra la excepción original y devuelve su código Oracle al formulario cuando está disponible. Al comprobar el mismo intento se recupera el aviso registrado. Pasaron 23 pruebas del Front en Karma, `validate-alta-oracle.ts`, `validate-control-alta-oracle.ts`, `validate-flujo-alta.ts` con `node -r ts-node/register/transpile-only` y `.\node_modules\.bin\tsc.cmd --noEmit` en la copia de integración. Queda pendiente capturar el código de la excepción de un nuevo intento real.

El diálogo de alta se puede maximizar. «Datos del grupo» y la búsqueda ocupan la columna izquierda. Las sesiones y la ocupación ocupan la derecha. Los cupos aparecen en texto y el lápiz abre los campos de edición. «Agregar sesión EN LÍNEA» agrega el sábado de 16:00 a 20:00 al borrador y usa el filtro opcional `espacio` de `espaciosAlta` para validar solo ese espacio del catálogo. La prueba del Back oficial `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts` confirmó que el atajo virtual evita la consulta de ocupación. También pasó `.\node_modules\.bin\tsc.cmd --noEmit`.

El separador guarda el ancho de las columnas en el navegador. La tabla de resultados reserva espacio para aproximadamente nueve filas y permite leer con un tooltip las claves largas que aparecen truncadas. «Agregar espacio seleccionado» queda debajo de los resultados, a la derecha. «Asignación manual» comparte el encabezado de búsqueda. En los datos generales, «Liberable» va después de «Tipo» y el lápiz verde queda a la derecha de los cupos. El selector de tipo abre un panel que se ajusta al texto de las opciones.

El comando de Karma de la sección del 3 de diciembre pasó 25 pruebas en la copia de integración, incluida la restauración del ancho guardado. Se revisaron en Chrome el formulario, la cuadrícula de selección y la tabla con 15 espacios de ejemplo en tema claro y oscuro.

El diálogo de empalmes muestra el espacio, el día y el horario propuesto junto con los grupos, reservas o actividades que coinciden. Al pulsar «Continuar», la mutación recibe únicamente los campos de `SesionAltaInput` para cada confirmación. `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts` reprodujo el rechazo por `__typename` y pasó al enviar los datos sin ese campo. Las 26 pruebas del Front incluyeron aceptar el empalme inicial, confirmar otro detectado al guardar y finalizar el alta simulada. Se revisó el diálogo en tema claro y oscuro. «Cupos» comparte el tamaño y peso de «Datos del grupo».

«Administrar materias» usa el mismo botón de lápiz que los cupos. «Captura de Notas» conserva su texto y contador con un lápiz. Frente a `ORA-08177` durante el alta Oracle, el Back reintenta hasta dos veces con una transacción nueva cuando el rollback queda confirmado y la clave sigue libre. Se mantiene el mismo intento registrado. Si el conflicto persiste, el formulario conserva la captura. `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts` y `node -r ts-node/register/transpile-only pruebas/validate-alta-oracle.ts` pasaron con conexiones simuladas, igual que `.\node_modules\.bin\tsc.cmd --noEmit` y las 26 pruebas de Karma. Falta verificar la recuperación en un alta institucional real.

El 12 de diciembre de 2026 el alta incorporó el selector de modificadores de Edición de grupos junto a «Captura de Notas». El botón azul de planta baja aplica ese filtro al buscar espacios como enlace. Los administradores conservan acceso a cualquier espacio. El alta registra `Grupo.Discapacidad` en MSSQL y `|PB|` en el mensaje del grupo en Oracle. Los atajos virtuales siguen disponibles con planta baja activada. «VIDEOCONFERENCIA» usa la selección de plantilla o de captura manual y «EN LÍNEA» agrega el sábado de 16:00 a 20:00.

MSSQL rechazaba la consulta del catálogo de espacios porque pedía columnas con nombres de Oracle. Tras corregirla, la consulta de solo lectura en P2027 para lunes y miércoles de 09:00 a 11:00 devolvió 34 salones libres y uno al filtrar planta baja. La consulta puntual de VIDEOCONFERENCIA devolvió el espacio libre. No se guardaron grupos institucionales.

Se revisaron los controles en Chrome en tema claro y oscuro. El comando de Karma de la sección del 3 de diciembre pasó 28 pruebas en la copia de integración y `npm.cmd run build` compiló el Front oficial. En el Back oficial pasaron `.\node_modules\.bin\tsc.cmd --noEmit` y las comprobaciones `validate-alta-grupo`, `validate-flujo-alta`, `validate-datos-alta`, `validate-alta-mssql-control` y `validate-alta-oracle` con `node -r ts-node/register/transpile-only pruebas/<comprobación>.ts`. El guardado de modificadores y planta baja se comprobó con ambos orígenes simulados.

El 13 de diciembre de 2026 se dejó solo el icono en el botón de planta baja, con su estado visual y accesible. El comando de Karma de la sección del 3 de diciembre pasó las 28 pruebas de alta.

El 14 de diciembre de 2026 se limitó la edición de cupos del alta para enlaces a Complementaria. El Front conserva ese valor al cambiar sesiones y el Back valida los otros cupos contra la capacidad calculada. También se corrigió el prefijo `ITE` en la generación automática. Una consulta de solo lectura para la materia de la captura en O2026 comprobó que la base `ITE3550` pertenece a ESI y propone `ESI3550P` para el bloque P.

Pasaron 29 pruebas de Karma con el comando de la sección del 3 de diciembre en la copia de integración. El nuevo caso cubre la edición exclusiva de Complementaria y su envío al guardar después de agregar otra sesión. En el Back oficial pasaron `.\node_modules\.bin\tsc.cmd --noEmit` y `node -r ts-node/register/transpile-only pruebas/<prueba>.ts` para `validate-alta-grupo`, `validate-nomenclatura-alta`, `validate-clave-alta` y `validate-flujo-alta`.

El alta ahora recibe `horasSemanales` del catálogo. Cuando el catálogo confirma cero horas de laboratorio, usa la carga teórica semanal registrada. Para materias con laboratorio o datos incompletos sigue pendiente confirmar una fórmula institucional única. En esos casos, si no hay una regla aplicable que permita continuar, el aviso identifica las materias y dirige al enlace a un administrador. Cuando la carga está definida, el aviso compara el horario capturado con la carga esperada e indica cuánto agregar o quitar.

Con el catálogo Oracle de solo lectura, la prueba de `24577` obtuvo 4 h y verificó la aceptación de dos bloques de 2 h y el aviso de agregar 2 h al capturar solo uno. Pasaron 31 pruebas de Karma en la copia de integración con el comando de la sección del 3 de diciembre y con `alta-grupo-borrador.spec.ts` como inclusión adicional. En el Back oficial pasaron `.\node_modules\.bin\tsc.cmd --noEmit` y `node -r ts-node/register/transpile-only pruebas/<prueba>.ts` para `validate-materias-nombre-directo`, `validate-alta-grupo` y `validate-flujo-alta`.

«Horarios y espacios seleccionados» usa un borde y un fondo acentuados para distinguirlo de «Ocupación». El botón de planta baja activo usa fondo azul e icono blanco de mayor tamaño. El interruptor entre «Filtrar» y planta baja inicia en «Y». En «O», `espaciosAlta` incluye salones libres en al menos un bloque, distingue los parciales y permite agregar únicamente los bloques libres de esos resultados. Para enlaces, el comprobante autoriza exclusivamente esos bloques.

Se revisaron ambos temas en Chrome y se verificaron el color y la escala del icono activo. Pasaron 32 pruebas de Karma con el comando de la sección del 3 de diciembre y con `alta-grupo-borrador.spec.ts` como inclusión adicional. En el Back oficial pasaron `.\node_modules\.bin\tsc.cmd --noEmit` y `node -r ts-node/register/transpile-only pruebas/<prueba>.ts` para `validate-flujo-alta`, `validate-comprobante-alta` y `validate-alta-grupo`. La búsqueda de solo lectura en MSSQL P2027, lunes y miércoles de 09:00 a 11:00, devolvió 34 salones libres en ambos bloques y 4 parciales.

El selector Y/O quedó junto a «Filtrar», con el color activo en la posición izquierda «Y». En Chrome se comprobaron la separación y el color en las dos posiciones mediante la vista de integración. `npm.cmd run preflight:css-vars` pasó en el Front oficial.

## Alta en línea e historial de materias del 14 de diciembre de 2026

- «Materias compartidas anteriormente» se habilitó en «Nuevo grupo». `historialMateriasCompartidasAlta` comprueba el permiso de alta y el alcance sobre la materia principal, y consulta los antecedentes en Oracle sin pedir una clave de grupo. Se conservan las exclusiones `REVALI`, `VIEJO` e `INTERC`. Una consulta Oracle de solo lectura encontró cinco materias históricas para `27331`.
- El registro del intento en MSSQL se completa antes de abrir la instantánea `SERIALIZABLE` de Oracle. Esto quita la espera de MSSQL de la transacción de alta y preserva la comprobación de clave libre antes de llamar al procedimiento. La bitácora técnica de `PRUEBA` en `P2027` mostró dos rechazos `ORA-08177` y dos altas confirmadas posteriores. Esos registros no indican si se usó «Filtrar». Queda pendiente comprobar la recuperación del error mediante un alta autorizada de prueba en Oracle.
- `.\node_modules\.bin\tsc.cmd --noEmit` y `node -r ts-node/register/transpile-only pruebas/<prueba>.ts` pasaron en integración para `validate-flujo-alta`, `validate-alta-oracle` y `validate-alta-grupo`. En el Front pasaron 33 pruebas de alta mediante el comando de Karma del 3 de diciembre con `alta-grupo-borrador.spec.ts` como inclusión adicional. El nuevo caso usa únicamente «Agregar EN LÍNEA» antes de guardar.
- Pasaron 33 pruebas del editor de materias en Chrome con `ng test --watch=false --browsers=ChromeHeadlessSinGpu --karma-config=karma.alta.conf.js --main=src/app/testing/historial-alta-test-main.ts --ts-config=tsconfig.historial-alta-spec.json --include=src/app/components/editar-grupo/editar-planes/materias-planes-borrador.component.spec.ts --progress=false`. Se comprobó que la consulta y la acción de agregar funcionan con un borrador sin clave.

El historial excluye también `TRANSITO` y `DIPLOMADO` en alta y edición. Tras excluir `TRANSITO`, la consulta de solo lectura pasó de 303 a 29 antecedentes para la materia 5680, todos de Licenciatura. La revisión por clave detectó `DIPLOMADO` con hasta 118 materias en un mismo grupo, repetido en 111 registros atípicos. Pasaron `node pruebas/validate-historial-materias.cjs` y `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts` con ambas exclusiones.

## Copia de materias y horario del 14 de diciembre de 2026

«Agregar grupo» convierte las claves numéricas de `grupoPlanesCompartidos` al formato del editor antes de cargar los planes. La búsqueda de espacios se ejecuta aunque falle la carga de materias. Los horarios del grupo fuente quedan seleccionados en la plantilla cuando esta puede representarlos completos. La captura manual se precarga con los horarios fuera de plantilla.

Si una materia adicional incumple las reglas de Enlaces, la copia carga la principal y las adicionales permitidas. Muestra las materias excluidas con su motivo y pide confirmación antes de guardar. Si falla la consulta de materias o planes, se puede reintentar conservando el horario. La consulta de solo lectura confirmó que `17537` está vigente y que `11724` está inactiva y carece del historial de compartición requerido para Enlaces.

- En el Front oficial pasó `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit`.
- En la copia de integración pasaron 29 pruebas en Chrome con `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/components/alta-grupo/alta-grupo.component.spec.ts`. Se verificaron el envío simulado con planes, la plantilla precargada, la exclusión confirmada y el reintento independiente de materias.

En Oferta y Grupos por materia, el orden habitual coloca el alta por copia debajo del grupo fuente en la sesión que realizó el alta. La posición se ajusta aunque la notificación en vivo haya incorporado el grupo antes de que el diálogo confirme el alta. Se conserva la actualización incremental.

- En el Front oficial pasó `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit`.
- En integración pasaron 43 pruebas con `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/services/grupos-live-updates.service.spec.ts --include=src/app/components/alta-grupo/alta-grupo.component.spec.ts --include=src/app/modules/grupos/pages/grupos-materia/grupos-materia-alta.spec.ts`.

El paginador en modo oscuro aplica el estilo de página activa a la clase vigente `p-paginator-page-selected` de PrimeNG. Pasaron `git diff --check` y la compilación con `node node_modules/sass/sass.js --no-source-map src/styles/_primeng-overrides.scss`. Chrome headless midió 7.06:1 de contraste entre el número activo y su fondo en la prueba aislada.

## Actualización de oferta y demanda del 14 de diciembre de 2026

El Back invalida los indicadores por origen, período y materia antes de emitir `GrupoActualizado` con `materiasAfectadas`. Las altas, bajas y ediciones toman las claves de las materias principales y adicionales. Las ediciones de materias incluyen las claves anteriores y las nuevas. La estimación de demanda sigue usando los datos académicos del período y el balance usa la oferta recalculada.

El Front invalida los indicadores al recibir el aviso por socket y comparte las lecturas simultáneas de una misma materia. Oferta, Gestión de Oferta, Grupos por Semestre, el selector de materias y el detalle de demanda reaccionan al aviso sin que el usuario recargue la pantalla. Las respuestas en vuelo con cifras anteriores al aviso quedan fuera del caché.

- Front oficial: `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit`.
- Back oficial: `node ./node_modules/typescript/bin/tsc --noEmit --incremental false` y `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts`. Una simulación adicional verificó la invalidación selectiva y la protección frente a respuestas que llegan tarde.
- Integración: 39 pruebas en Chrome con `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/services/materias-indicadores.spec.ts --include=src/app/components/alta-grupo/alta-grupo.component.spec.ts --include=src/app/modules/grupos/pages/grupos-materia/grupos-materia-alta.spec.ts`. Se verificó el cambio del indicador visible tras eventos simulados de alta, edición y borrado. La prueba de extremo a extremo con dos sesiones conectadas y escrituras reales queda pendiente.

El 15 de diciembre de 2026 se corrigió el origen del indicador en el selector de Grupos por materia y Nuevo grupo. El selector mostraba el total de grupos del origen elegido y consultaba siempre la demanda y oferta de Planeación. Ahora el indicador usa el origen elegido para la oferta y responde al aviso de socket correspondiente. Las rutas antiguas de mensajes en Oracle y de revisión en Planeación también publican las materias afectadas.

Volvieron a pasar los dos comandos de compilación y el comando de integración de esta sección. En Chrome pasaron 40 pruebas. El caso nuevo renderiza el selector con ADG, comprueba que ignora un cambio de Planeación y que actualiza su indicador al recibir el de ADG.
