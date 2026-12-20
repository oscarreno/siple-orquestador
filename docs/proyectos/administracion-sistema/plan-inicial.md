# Administración del sistema: alcance inicial

**Fecha:** 2026-11-06. **Estado:** configuración implementada en Front y Back; tabla creada e inicializada en la conexión MSSQL local del Back. Pendiente recorrido integrado con sesión administrativa y validación de ambiente.

## Objetivo

Crear en SIPLE nuevo una sección visible únicamente para usuarios administradores, que reúna las configuraciones del sistema y las funcionalidades propias de administración en distintas pantallas. La primera pantalla administra opciones de correo, procesos, caché, fotografías y monitoreo de inscripciones persistidas en MSSQL.

## Hallazgos iniciales

- Front ya contiene `admin/configuracion`, que corresponde a preferencias personales y a la que acceden usuarios durante su configuración inicial. La nueva configuración de sistema debe distinguirse de ese flujo.
- Se agregó al menú la sección Administración y la ruta `administracion/configuracion-sistema`, con guard para el rol `Administrador`. Las rutas preexistentes de usuarios y notificaciones son independientes y no se han cambiado.
- Esta sección está limitada al rol `Administrador`; por indicación expresa del usuario, `DSE` no se incluye como rol autorizado.
- El catálogo de opciones admitidas está definido en Back; los valores se guardan en MSSQL y se presentan para su edición en Front. Si existe la variable de entorno correspondiente, su valor tiene prioridad. Para agregar otra opción se incorpora al catálogo y a la interfaz, sin cambiar las columnas de la tabla.
- A solicitud del usuario, se retiraron de la pantalla las categorías Conexión Oracle, Conexión SQL Server, Sesión y servicios, Servidor y Grupos y espacios. Correo muestra únicamente `ENVIAR_CORREOS_AUTOMATICAMENTE` y `ENVIAR_CORREOS_PRUEBAS`. Estas decisiones no cambian los archivos de entorno.
- Desde el 19 de diciembre de 2026, [Procesos](./handoff-procesos.md) fija el modo de cada envío manual de materias inscritas y [planta baja](../notificaciones/handoff-planta-baja.md) según su propia casilla. Los demás emisores conservan la configuración global. Véanse [envío de correos](../edicion-espacios/envio-correos.md) y [plan de pruebas](../edicion-espacios/plan-pruebas-envio-correos.md) para la configuración anterior en `.env`.

## Validaciones pendientes

1. Verificar lectura, edición y rechazo por acceso directo con cuentas reales de administrador y otros roles.
2. Probar cambios reversibles de configuración, reinicio, programación y recuperación en el ambiente correspondiente, sin enviar correos reales.
3. Comprobar la coordinación cuando haya varias instancias del Back; cada instancia consulta la tabla cada dos segundos.

## Implementación funcional solicitada

**Decisión del usuario, 2026-11-06:** dar funcionalidad a las ocho opciones que permanecen visibles y aplicar los cambios inmediatamente. Esto incluye los dos controles de correo y los seis de procesos y caché. La pantalla debe reflejar valores reales y distinguir las tareas que ya están ejecutándose de la nueva programación.

**Consolidación posterior, 2026-11-06:** por decisión del usuario, la hora y los minutos se combinan en un único registro `HORA_REGENERAR_CACHE` con formato `HH:mm` de 24 horas. La pantalla presenta un único selector de hora y el programador reprograma la ejecución al cambiarlo. El registro `MINUTOS_REGENERAR_CACHE` se elimina tras conservar su valor en la hora consolidada. Quedan siete opciones.

La tabla `dbo.ConfiguracionSiple` guarda `Campo`, `Valor`, `ActualizadoEn` y `ActualizadoPor`. La primera importación se hizo desde el `.env` del Back local sin sobrescribir registros; después se retiraron esas ocho claves de ese archivo. También se retiraron cinco entradas históricas sin uso del `.env` del Front. Posteriormente se incorporó la prioridad opcional del entorno descrita abajo. Credenciales y otras opciones de infraestructura permanecen fuera de esta migración.

La consulta `configuracionSistema` y la mutación `guardarConfiguracionSistema(campo, valor)` requieren el rol `Administrador` en Back. Los valores se validan antes de guardarse. El cambio se aplica en el proceso que lo recibe; las demás instancias consultan MSSQL cada dos segundos. Una ejecución ya iniciada no se cancela. La opción de reconstrucción **al inicio** determina el próximo arranque; apagarla cancela su inicio pendiente.

### Monitoreo de inscripciones — 2026-12-15

La [selección por período y el control general](./monitoreo-inscripciones.md) sustituyen la captura de una lista por comas. El monitor requiere procesos activos. Se retiró la clave anterior de MSSQL, del contrato y del soporte de variables de entorno.

### Antecedente del 6 de noviembre de 2026

`MONITOREAR_INSCRIPCION_PERIODO` almacena cero o más períodos separados por comas; por ejemplo, `O2026,P2027`. Se eliminan espacios y duplicados y se normaliza a mayúsculas. Un valor vacío desactiva el monitor; un valor no vacío inicia o reconfigura las consultas. El intervalo se controla con `MONITOREAR_INSCRIPCION_CADA_SEGUNDOS`. El monitoreo funciona independientemente del interruptor de los demás procesos automáticos y consulta los períodos secuencialmente; si una consulta sigue en curso, no se inicia otra ronda simultánea. Una consulta ya enviada a Oracle puede terminar tras detener o cambiar el monitor, pero sus resultados obsoletos se descartan.

Los conteos se mantienen por período y grupo, por lo que una clave de grupo repetida en dos períodos no mezcla resultados. El endpoint anterior `/monitorearAlumnosInscritos` no puede iniciar una configuración distinta de la vigente; el intervalo solicitado por el endpoint no reemplaza el configurado en Administración. Si Oracle o los catálogos no estaban disponibles al iniciar Back, los procesos no se inician y debe recuperarse el ambiente y reiniciar el Back. Los períodos se validan sintácticamente, pero no se comprueba su existencia en el catálogo al guardarlos.

La variable de entorno `MONITOREAR_INSCRIPCION_PERIODO` tiene prioridad sobre la tabla también cuando existe con valor vacío, lo que fuerza el apagado. El período y el intervalo pueden configurarse desde Administración; el Front advierte si existe un valor de entorno distinto y su tooltip copia el valor efectivo. Para agregar el registro en tablas existentes de otros ambientes, ejecutar [configuracion-siple-monitoreo.sql](./configuracion-siple-monitoreo.sql) antes de iniciar el Back nuevo; inserta un valor vacío solo si la clave no existe. Para instalaciones nuevas el importador crea también este registro. No se modifica el `.env` automáticamente.

**CONTRATO ACTUALIZADO:** `configuracionSistema` y `guardarConfiguracionSistema` incorporan el campo `MONITOREAR_INSCRIPCION_PERIODO`, con `tipo: periodos` y valores `String` normalizados; `""` es un valor válido que desactiva el monitor. Los campos de origen, valor efectivo y conflicto conservan la semántica existente. No hay fechas ni paginación. El Back actualizado y la inserción del registro son prerrequisitos para el Front actualizado.

### Prioridad del entorno — 2026-11-06

Para cada opción administrada, una variable definida en el entorno del proceso Back (incluido su `.env`) prevalece sobre `dbo.ConfiguracionSiple`; si no existe, se usa el valor de la tabla. Una variable inválida se rechaza indicando la clave, sin mostrar su valor. Un valor vacío es válido solo para `MONITOREAR_INSCRIPCION_PERIODO` y desactiva el monitoreo. El `.env` se carga al iniciar el Back: cambiar el archivo requiere reiniciarlo. Variables del sistema previamente definidas también forman parte del entorno del proceso. Cada instancia puede tener valores distintos y muestra la información de la instancia que responde.

### Generación programada de fotografías — 2026-11-06

La sección Procesos y caché incorpora `DEMONIO_GENERAR_FOTOGRAFIAS` y `HORA_GENERAR_FOTOGRAFIAS`. La opción se crea con `NO` y hora inicial `02:00`; se necesita también `DEMONIOS_FUNCIONANDO=SI`. La hora usa `HH:mm` y la zona horaria del servidor. Al llegar la hora se intentan iniciar en paralelo los mismos trabajos que usan `/fotografiasAlumnos` y `/fotografiasProfesores`: alumnos activos y profesores del período escolar corriente. El Back valida que exista ese período antes de reservar la ejecución. Cambiar la hora reprograma la siguiente ejecución; desactivar cancela la programación futura sin interrumpir trabajos iniciados.

Como en las demás opciones, un valor presente en el entorno prevalece sobre la tabla. En el Back local de pruebas ya existía `DEMONIO_GENERAR_FOTOGRAFIAS=NO` y se conservó; aunque la tabla indique `SI`, ese ambiente permanece desactivado. No se cambió el `.env`. En cada ambiente, aplicar [configuracion-siple-fotografias.sql](./configuracion-siple-fotografias.sql) antes de iniciar el Back nuevo; crea las dos opciones sin sobrescribir valores y el registro de coordinación `dbo.FotografiasProgramadasEjecucion`.

La reserva MSSQL evita que dos instancias con la misma base lancen automáticamente el mismo día; si pruebas y producción comparten esa base y ambas están habilitadas, solo la primera reserva ejecuta el ciclo diario. Para no interferir con producción, mantener `DEMONIO_GENERAR_FOTOGRAFIAS=NO` en el entorno de pruebas. La reserva registra si se aceptó iniciar cada worker, no confirma su terminación; los estados de las API siguen siendo la referencia de cada trabajo. Una falla o caída después de reservar no se reintenta automáticamente ese mismo día. Los disparos manuales de las API en distintas instancias no comparten este control.

**CONTRATO ACTUALIZADO:** `configuracionSistema` y `guardarConfiguracionSistema` incorporan `DEMONIO_GENERAR_FOTOGRAFIAS` (`booleano`, `SI`/`NO`) y `HORA_GENERAR_FOTOGRAFIAS` (`hora`, `HH:mm`). No cambian los campos GraphQL, su nulabilidad, autorización, fechas o paginación. Crear las filas y el control MSSQL antes de desplegar el Back y el Front actualizados.

La pantalla edita siempre el valor de la tabla. Si el entorno difiere, presenta una advertencia con el valor activo y el guardado; si coincide, identifica que el valor está controlado por el entorno. Guardar la tabla mientras existe un override no cambia el valor activo ni reprograma procesos si este no cambia. En producción se pueden omitir las variables para usar MSSQL; en pruebas se pueden definir las excepciones deseadas. Para nuevas configuraciones de hora usar `HORA_REGENERAR_CACHE=HH:mm`.

Los títulos muestran en su tooltip la clave y el valor efectivo como `CLAVE=VALOR`; al pulsarlos se copia ese texto al portapapeles sin mostrar un mensaje. El valor efectivo respeta la prioridad del entorno.

La sección Procesos y caché aparece antes de Correo. Cuando el valor efectivo de `DEMONIOS_FUNCIONANDO` es `NO`, la pantalla deshabilita el envío automático, la reconstrucción inicial y diaria de caché y su hora, y explica que requieren procesos automáticos. El modo de pruebas de correo sigue disponible. El monitoreo se pausa junto con los procesos sin perder la selección de períodos. La deshabilitación solo afecta los controles: no altera los valores guardados.

Compatibilidad del 2026-11-06: el Back acepta también el formato anterior con hora entera y `MINUTOS_REGENERAR_CACHE` opcional; si faltan los minutos usa `00`. Los convierte a `HH:mm` antes de compararlos con MSSQL. Cuando la hora ya incluye minutos, ignora la variable antigua; si no hay hora de entorno, una variable de minutos aislada no desplaza el valor de la tabla. Los valores inválidos siguen rechazándose. Esta compatibilidad no cambia MSSQL ni el `.env` y debe desplegarse en cada ambiente.

**CONTRATO ACTUALIZADO** — `configuracionSistema` y `guardarConfiguracionSistema` conservan `campo`, `valor` (tabla) y `tipo`, y agregan `valorEfectivo: String!`, `valorEntorno: String` (nulo cuando no existe), `origen: String!` (`MSSQL` o `ENTORNO`) y `conflicto: Boolean!`. Acceso exclusivo a `Administrador`; sin fechas ni paginación. Front debe usar los campos nuevos y Back debe desplegarse antes o junto con Front. No se modificaron valores de MSSQL ni archivos `.env` para activar overrides.

Para otros ambientes nuevos: revisar y ejecutar [configuracion-siple.sql](./configuracion-siple.sql), y ejecutar una sola vez desde Back `node -r ts-node/register/transpile-only scripts/inicializar-configuracion-siple.cjs` con el `.env` de ese ambiente presente. El importador combina la antigua hora y minutos, inserta solo las claves faltantes y no imprime valores; verificar la inicialización antes de retirar las claves de ese `.env`. Para una tabla existente con hora y minutos separados, ejecutar [configuracion-siple-hora.sql](./configuracion-siple-hora.sql) antes de iniciar el Back actualizado. La migración conserva el horario, es repetible y rechaza valores inconsistentes. Arrancar el nuevo Back después de crear e inicializar la tabla y aplicar la consolidación cuando corresponda. La ausencia de registros o valores inválidos impide cargar la configuración.

## Validación del 2026-11-06

- Front: `npm.cmd run build` terminó correctamente; el preflight CSS no encontró variables indefinidas. La compilación informó advertencias de compatibilidad de navegadores y de la dependencia CommonJS `exceljs`.
- Antes de la selección posterior del usuario, se comparó el catálogo inicial con los archivos locales revisados: 38 claves únicas, ninguna faltante. No se leyeron valores para el inventario.
- `git diff --check` en Front y en el orquestador: sin errores de espacios; Git informó avisos de finales de línea.
- Pendiente: recorrido visual y pruebas de acceso con cuentas de administrador y de otros roles en un ambiente ejecutándose. El inventario refleja el corte indicado, no futuras modificaciones a archivos de entorno.

### Integración MSSQL — 2026-11-06

- Creada `dbo.ConfiguracionSiple` en la conexión local del Back e inicializados ocho registros; la lectura real desde el servicio devolvió ocho registros. Se retiraron las ocho claves del `.env` del Back tras comparar valores con MSSQL, sin imprimirlos.
- Se ejecutó una actualización de prueba de un registro dentro de una transacción MSSQL con `ROLLBACK`; devolvió el registro esperado sin cambiar su valor.
- Back: `node .\node_modules\typescript\bin\tsc --noEmit`; Front: `node .\node_modules\@angular\compiler-cli\bundles\src\bin\ngc.js -p tsconfig.app.json --noEmit` y `npm.cmd run build`. Finalizaron correctamente; el build informó advertencias de navegadores y CommonJS `exceljs`.
- Back: `node -r ts-node/register/transpile-only pruebas/validate-configuracion-sistema.ts`, `pruebas/validate-configuracion-procesos.ts`, `pruebas/validate-configuracion-autorizacion.ts` y `pruebas/validate-configuracion-correo.ts`: correctas con almacenamiento, autorización y relojes simulados; no se enviaron correos ni se escribieron configuraciones reales en estas pruebas.
- `pruebas/validate-envio-correos-espacios.ts` falló en el caso de recuperación (`ENCOLADA` frente a `EXCLUIDA`); la misma falla se reprodujo con la política y prueba originales en una copia aislada. No se considera aprobada.
- Se comprobó que el Back local reconoce la consulta y rechaza la petición sin credenciales. Pendiente: pruebas con usuarios reales de administrador y otros roles, cambios reversibles desde pantalla, persistencia tras reinicio y comprobación en ambiente de SMTP y procesos reales.
- La consulta GraphQL del esquema real devolvió los ocho registros desde MSSQL; la denegación de roles se probó con autorización simulada, no con sesiones reales.

### Consolidación de hora — 2026-11-06

- La migración se probó con rollback antes de aplicarse en la conexión local. Tras aplicarse, se confirmó que hay siete configuraciones, la hora cumple `HH:mm` y no existe el registro separado de minutos; la repetición se probó con rollback.
- En copia aislada y en Back se ejecutaron `node .\node_modules\typescript\bin\tsc --noEmit` y las cuatro pruebas `validate-configuracion-*`; en Front se ejecutó `node .\node_modules\@angular\compiler-cli\bundles\src\bin\ngc.js -p tsconfig.app.json --noEmit`. El recorrido visual con sesión real sigue pendiente.

### Precedencia del entorno — 2026-11-06

- En copias aisladas y en los repositorios de trabajo: compilación TypeScript de Back y Angular `ngc`; pruebas `validate-configuracion-sistema.ts`, `validate-configuracion-procesos.ts`, `validate-configuracion-autorizacion.ts`, `validate-configuracion-correo.ts`, `validate-configuracion-entorno.ts` y `validate-configuracion-graphql-entorno.ts`. Se cubren prioridad, igualdad y diferencias, cambios en tabla sin afectar el override, eliminación del override, validación de valores y esquema GraphQL; autorización, almacenamiento y relojes son simulados.
- La consulta GraphQL real de lectura a MSSQL se verificó con autorización simulada. Pendiente el recorrido visual con una sesión real y la validación de despliegue en cada ambiente, incluidos distintos overrides por instancia.
- Se comprobó además la prioridad de un valor de entorno opuesto sobre los datos reales de MSSQL en un proceso de prueba, sin modificar la tabla ni enviar correos.

### Incidencia de hora en producción — 2026-11-06

- Se reportó `CONFIGURACION_ENTORNO_INVALIDA` para `HORA_REGENERAR_CACHE` durante el arranque. La validación del override exigía `HH:mm` y rechazaba la hora entera admitida anteriormente; el valor real de producción no se inspeccionó, por lo que se trata de una causa probable.
- Corrección implementada en el Back de desarrollo y validada con `node .\node_modules\typescript\bin\tsc --noEmit`, `node -r ts-node/register/transpile-only pruebas/validate-configuracion-entorno.ts` y una lectura real MSSQL con un entorno antiguo simulado, sin escrituras. En una copia aislada también pasaron las otras cinco pruebas `validate-configuracion-*`. Producción no fue modificada ni se verificó su arranque.
- Si producción debe usar MSSQL, retirar o comentar las variables de hora y minutos del `.env` de producción, comprobar que no estén definidas también en el entorno del proceso y reiniciar. Si se desea conservar un override, usar `HH:mm` o desplegar el Back corregido para admitir el formato anterior.

### Validación del monitoreo — 2026-11-06

- La inserción de la nueva clave se verificó con rollback y luego se aplicó en la conexión MSSQL del Back local. Un proceso de lectura comprobó que un override vacío tiene prioridad sin escribir en MSSQL ni consultar Oracle.
- Back: `node .\node_modules\typescript\bin\tsc --noEmit` y las pruebas `validate-configuracion-sistema.ts`, `validate-configuracion-procesos.ts`, `validate-configuracion-autorizacion.ts`, `validate-configuracion-correo.ts`, `validate-configuracion-entorno.ts`, `validate-configuracion-graphql-entorno.ts` y `validate-monitoreo-inscripciones.ts`. Front: `node .\node_modules\@angular\compiler-cli\bundles\src\bin\ngc.js -p tsconfig.app.json --noEmit`. Se usaron dobles de Oracle, almacenamiento, autorización y relojes; no se probaron consultas reales de inscripciones ni el recorrido visual con sesión real.
- Las pruebas cubren múltiples períodos, detención, cambio con consulta pendiente, modificación del intervalo, caché por período, override vacío y serialización con parámetros de Oracle. Queda pendiente probar el recorrido con períodos de prueba y observar eventos reales en el ambiente antes de habilitarlo para usuarios.

### Ajuste visual de temas — 2026-11-06

- Las tarjetas, textos, controles y avisos de la pantalla usan los tokens del tema de SIPLE para adaptarse a los modos claro y oscuro; el campo de períodos se distribuye con espacio suficiente.
- Front: `npm.cmd run preflight:css-vars` pasó con cero variables indefinidas y `git diff --check` sin errores de espacios. Se revisaron capturas de una maqueta local con los estilos y tokens reales en ambos temas; queda pendiente comprobar la pantalla con una sesión real de la aplicación.

### Dependencias de procesos — 2026-11-06

- El componente y la plantilla compilaron con `node .\node_modules\@angular\compiler-cli\bundles\src\bin\ngc.js -p tsconfig.app.json --noEmit` en Front y en una copia aislada; `npm.cmd run preflight:css-vars` pasó con cero variables indefinidas.
- `node .work/configuracion-dependencias/probar-controles.cjs` verificó el orden, los controles dependientes, la prioridad del valor efectivo y los controles independientes con servicios simulados. Pendiente el recorrido visual con una sesión real.

### Validación de fotografías programadas — 2026-11-06

- Se aplicó la migración en la conexión MSSQL del Back local con la opción inicialmente desactivada; antes se probó con rollback. La reserva inicial y el rechazo de una segunda reserva se comprobaron en MSSQL con transacciones revertidas.
- Back: `node .\node_modules\typescript\bin\tsc --noEmit` y pruebas `validate-configuracion-sistema.ts`, `validate-configuracion-procesos.ts`, `validate-configuracion-autorizacion.ts`, `validate-configuracion-correo.ts`, `validate-configuracion-entorno.ts`, `validate-configuracion-graphql-entorno.ts` y `validate-programador-fotografias.ts`. Front: `node .\node_modules\@angular\compiler-cli\bundles\src\bin\ngc.js -p tsconfig.app.json --noEmit`. Las pruebas de programación usaron relojes, reservas y workers simulados; no ejecutaron fotografías reales.
- Se verificó con lectura MSSQL que un entorno con `DEMONIO_GENERAR_FOTOGRAFIAS=NO` tiene prioridad. Pendiente: recorrido visual y ejecución programada controlada en un ambiente de pruebas con Oracle y rutas de fotografías apropiadas; también falta probar concurrencia real entre instancias.
- Regresión: `node -r ts-node/register/transpile-only pruebas/validate-monitoreo-inscripciones.ts` pasó; `npm.cmd run preflight:css-vars` pasó con cero variables indefinidas. La política Front de deshabilitar controles bajo el interruptor general se comprobó con `.work/configuracion-dependencias/probar-controles.cjs`.

## Revisión de Grupos y espacios — 2026-11-06

- `ORACLE_CONTROL_GUARDADO`: habilita el control durable de guardados Oracle, incluida la coordinación e idempotencia. Requiere infraestructura de control en MSSQL; las escrituras v1 de Oracle dependen de él. Conserva utilidad como control técnico durante despliegue y recuperación.
- `GRUPOS_V1_CUPOS_ESCRITURA`, `GRUPOS_V1_MENSAJES_ESCRITURA`, `GRUPOS_V1_GENERALES_ESCRITURA`, `GRUPOS_V1_MODIFICADORES_ESCRITURA` y `GRUPOS_V1_PLANES_ESCRITURA`: son interruptores de habilitación para dominios específicos de la API v1 Oracle. `SI` permite su disponibilidad cuando se cumplen sus demás requisitos, incluido el control Oracle; ausente o diferente de `SI` mantiene el dominio v1 deshabilitado. No implica apagar todas las rutas legacy. El usuario decidió retirarlos de la pantalla y eliminar el mecanismo configurable a futuro; el trabajo técnico queda pendiente.
- En el editor actual, si la capacidad v1 no está disponible, ciertos cambios pueden ir por el guardado habitual; un rechazo v1 específico de operación no disponible también puede activar esa vía. Si está disponible, solo se usa v1 cuando se satisfacen las condiciones del editor y el cambio es compatible. Esto permite cambiar la vía de persistencia sin que necesariamente se bloquee la función; no confundir el interruptor con un permiso de usuario. Las capacidades se consultan al abrir el editor y podrían quedar desactualizadas durante cambios del Backend.
- Estos interruptores corresponden al despliegue gradual por dominio de un contrato con control de revisión e idempotencia, no a opciones de negocio solicitadas por el administrador. Su eliminación requiere validar cada dominio, sus consumidores y el plan de reversión.
- `ORACLE_GUARDADO_SELECTIVO`: documentación histórica describe un interruptor para limitar escrituras Oracle a cambios efectivos. En la revisión del código `src` actual no se encontró una lectura de esa variable; no se puede atribuir un efecto actual sin investigación adicional.
- `EDICION_ESPACIOS_VERIFICACION`: no se encontró lectura de ese nombre en `src`. La opción implementada tiene otro nombre, `EDICION_ESPACIOS_VERIFICAR_RESULTADO`: `SI` agrega una relectura y registros de diagnóstico, sin revertir cambios; supone consultas adicionales. Sería más apropiada como opción técnica de diagnóstico que como ajuste funcional habitual.

No se cambiaron valores ni lógica de Backend. Una búsqueda de referencias en el código fuente no demuestra que no existan consumidores externos o scripts de despliegue; validar antes de retirar variables del entorno.

## Pendiente: eliminar la configuración del método de guardado

**Decisión del usuario, 2026-11-06:** SIPLE no debe ofrecer a futuro un método de guardado configurable mediante los cinco interruptores `GRUPOS_V1_*_ESCRITURA` ni `ORACLE_CONTROL_GUARDADO`. Ya no se muestran en la pantalla; todavía existen en el código y pueden estar en archivos de entorno.

Antes de retirar los interruptores, identificar los flujos y consumidores afectados, definir el comportamiento de guardado que permanecerá y validar sus requisitos de autorización, integridad, concurrencia, idempotencia y recuperación. Para `ORACLE_CONTROL_GUARDADO`, definir cómo mantener de forma fija la coordinación y recuperación de guardados Oracle, incluidos sus requisitos de infraestructura, sin exponer una opción de desactivación. Implementar y probar la ruta acordada en Front y Back, incluidas regresiones, y documentar el plan de despliegue y reversión. Después retirar las lecturas, las variables de los `.env` correspondientes, ejemplos, scripts y documentación activa donde aplique, sin registrar valores ni credenciales. No se ha ejecutado ninguna de estas acciones.

## Acceso a Mi Perfil del 15 de diciembre de 2026

Configuración abre directamente Mi Perfil cuando es la única opción del usuario. Los administradores ven Mi Perfil y SIPLE2. El perfil omite del formulario las suscripciones `inscripciones`, `reporteAcomp` y `nuevos`. La consulta del catálogo fue de solo lectura.

En el Front oficial pasó `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit`. En integración pasaron cuatro casos con `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/mi-perfil-verificacion.spec.ts`. La prueba temporal comprobó el acceso para Enlaces, profesores y administradores, además de las opciones que carga el perfil.

## Preferencias de Oferta y Grupos por materia del 15 de diciembre de 2026

Ambos reportes aplican Cupo, Profesor y UAB a las columnas de grupos. UAB controla también Coordinador Docente. Origen controla el selector de la barra superior. La columna de origen y acciones sigue disponible en ambas tablas. Demanda controla su columna en Oferta y el indicador del listado superior de materias en Grupos por materia. Los usuarios sin valores guardados ven el selector de origen y la demanda por defecto.

El esquema GraphQL incorpora `coordinacionUAB` y `coordinadorDocente` en `Materia` para que Grupos por materia utilice los datos que ya calcula el Back. Pasaron `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` en Front y `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts` en Back.

En integración pasaron 15 casos con `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/columnas-reportes-verificacion.spec.ts --include=src/app/services/materias-indicadores.spec.ts --include=src/app/modules/grupos/pages/grupos-materia/grupos-materia-alta.spec.ts`. Los cuatro casos nuevos usaron las plantillas reales y preferencias simuladas activadas y desactivadas.

## Configuración por período del 15 de diciembre de 2026

El selector se guarda en `Configuracion.EnProduccion`. La [bitácora de migración y reversión](./migracion-estatus-periodo.md) registra la eliminación de la columna temporal. Se canceló la copia de datos. El contrato GraphQL, los consumidores de cada campo, el origen de `PeriodoOracle` en SIPLE 1 y las validaciones se registran en [Configuración por período](./configuracion-por-periodo.md).
