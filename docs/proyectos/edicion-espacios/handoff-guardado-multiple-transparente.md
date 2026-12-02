# Handoff: espera automática del guardado múltiple

Fecha: 2026-10-16.

Actualización posterior del mismo día: la recuperación también automatiza el reenvío idempotente tras tres lecturas sin resultado y conserva los datos estructurados de error. Ver [revisión del seguimiento](./handoff-seguimiento-guardado-revision.md), que sustituye la restricción de solo consultas descrita en esta entrega inicial.

## Caso observado

Un intercambio manual entre cuatro grupos, con movimientos de sesiones parciales y completos, mostró «Guardado no confirmado». Después de pulsar la consulta/reintento, el usuario vio el resultado final.

La lectura de metadatos encontró una sola operación para los cuatro grupos reportados: `FINALIZADA`, resultado `CambioEspaciosAplicado`, cuatro hijos `CONFIRMADO` y ninguna reserva activa. Entre `CreadaEn` y `ActualizadaEn` transcurrieron 83 segundos; el estado del correo era `ENCOLADA`, que no acredita entrega SMTP.

La mutación existente consulta primero la operación por actor, clave de idempotencia y huella. Si ya existe, devuelve su resultado sin repetir escrituras. Front mostraba inmediatamente la recuperación manual ante un fallo HTTP o un resultado pendiente. La duración observada es compatible con agotar la espera HTTP; no se capturó el error de red de ese intento ni se midió su preparación anterior al registro durable.

## Cambios implementados

### Back

- `src/graphql/schema/edicion-espacios.schema.graphql`: agrega `consultarCambioEspaciosGrupo(request: AplicarCambioEspaciosGrupoRequest!): AplicarCambioEspaciosGrupoResultado`, nullable.
- `src/graphql/resolvers/queryEdicionEspacios.ts`: requiere autenticación por headers y permiso `editarEspacios`, igual que la mutación.
- `src/clases/EdicionEspacios.ts`: consulta exclusivamente la operación del actor autenticado, con la clave y huella de la solicitud original. Reutiliza `NotificacionesEspacios.consultar`.

La nueva consulta solo lee. No crea operaciones, valida propuestas efímeras, ejecuta guardados, reconcilia estados ni encola correos. `null` significa que todavía no existe un registro durable para ese actor/clave; no demuestra que la solicitud original haya sido cancelada. Una huella diferente sigue provocando `IDEMPOTENCIA_CLAVE_REUTILIZADA`.

### Front

- `src/app/services/edicion-espacios.service.ts`: captura la solicitud completa y envía la mutación una sola vez. Ante `OPERACION_ESPACIOS_PENDIENTE` o un error transitorio de red/HTTP, consulta automáticamente el resultado cada cinco segundos durante hasta cinco minutos adicionales. Reutiliza los mismos fragmentos GraphQL y no reenvía la escritura en ese ciclo.
- `src/app/components/editar-grupo/editar-grupo.component.ts`: mantiene el guardado bloqueado durante esa espera. Cancela consultas posteriores al destruir el editor o cambiar de grupo e ignora resultados de un grupo que ya no esté activo. Conserva solicitud, confirmaciones y decisión de correo.
- `src/app/components/editar-grupo/editar-grupo.component.html`: muestra «Guardando y verificando los cambios…» con anuncio accesible de estado.

Un resultado confirmado continúa por el flujo normal de éxito. Un resultado parcial real, un conflicto definitivo o una imposibilidad persistente de consultar conserva el manejo de revisión existente. No se convierte un resultado parcial en éxito ni se cambia la persistencia legacy.

## Comprobaciones ejecutadas

Todos los comandos siguientes terminaron con salida 0 el 2026-10-16.

En `C:\SIPLE\siple-backTS`:

```powershell
node C:\SIPLE\siple-orquestador\.work\guardado-multiple-transparente\diagnostico.cjs
node node_modules/typescript/bin/tsc --noEmit
git -c safe.directory=C:/SIPLE/siple-backTS -C C:/SIPLE/siple-backTS diff --check -- src/clases/EdicionEspacios.ts src/graphql/resolvers/queryEdicionEspacios.ts src/graphql/schema/edicion-espacios.schema.graphql
```

El diagnóstico fue exclusivamente `SELECT` sobre metadatos. Su primera versión intentó utilizar `JSON_VALUE`, no disponible en esta compatibilidad SQL; se corrigió a lectura y parseo en Node antes de obtener la evidencia anterior.

En `C:\SIPLE\siple-front`:

```powershell
node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit
node node_modules/eslint/bin/eslint.js src/app/services/edicion-espacios.service.ts src/app/components/editar-grupo/editar-grupo.component.ts src/app/components/editar-grupo/editar-grupo.component.html
git -c safe.directory=C:/SIPLE/siple-front -C C:/SIPLE/siple-front diff --check -- src/app/services/edicion-espacios.service.ts src/app/components/editar-grupo/editar-grupo.component.ts src/app/components/editar-grupo/editar-grupo.component.html
```

En `C:\SIPLE\siple-orquestador`:

```powershell
node .work\guardado-multiple-transparente\revisar-estatico.cjs
```

La revisión estática construyó el SDL y validó los dos documentos GraphQL de guardado/consulta, sin ejecutar resolvers. Revisó los seis archivos de código sin encontrar marcas de mojibake. Los comandos de Git solo emitieron avisos de normalización LF/CRLF.

No se añadieron ni ejecutaron suites de pruebas, guardados ni envíos de correo. Las comprobaciones estáticas no acreditan el ciclo de espera en navegador.

## Entrega y pendientes

Cambios locales; no se desplegó ni se reinició producción. Desplegar **Back antes de Front**, porque la consulta de seguimiento es nueva. No requiere migración de base de datos.

Pendientes en ambiente: guardado largo con respuesta HTTP perdida, respuesta pendiente que luego finaliza, consulta temporalmente `null`, cierre/cambio de grupo durante la espera, errores de autorización o huella, conservación de advertencias y decisión de correo, y resultado parcial real. Confirmar que la recuperación automática solo emite consultas y que el resultado normal no exige pulsar el botón de recuperación.

Esta entrega automatiza la consulta del resultado; no reduce por sí misma los 83 segundos observados ni amplía la atomicidad entre grupos.
