# Reapertura del editor tras alta de sesión

Fecha: 2026-10-16. Estado: correcciones aplicadas en Front y diagnóstico ampliado en Back; reproducción integrada pendiente.

Seguimiento: se comprobó que la propuesta contenía dos altas idénticas y Oracle conservó una sola. La reserva persistente quedó reconciliada como parcial revisada. Véase [reserva por sesión duplicada](./handoff-reserva-sesion-duplicada.md).

## Evidencia y diagnóstico

- El usuario agregó una sesión con `POR ASIGNAR`; después de guardar, la sesión aparecía en el grupo. Al intentar editar ese u otro grupo, recibió el mensaje genérico de fallo de apertura. Confirmó que recargar la página permite volver a editar.
- Back registró `no se confirmó el estado final` dentro de `EdicionEspacios.aplicarPropuestaNueva`. Ese registro significa que no se confirmó el resultado; ver una sesión en la tabla no demuestra que el snapshot completo coincida.
- Se confirmó en código que `procesaCambioEspaciosParcial` emitía `grupoGuardado` con la sola relectura del grupo. El contenedor con `cerrarAlGuardar` cerraba entonces el editor, aunque el resultado fuera parcial o no confirmado, ocultando su advertencia.
- PrimeNG conserva un registro de componentes de diálogo y devuelve `null` al intentar abrir otro del mismo tipo mientras siga registrado. El servicio de la aplicación no limpiaba referencias cerradas antes de abrir. Es una causa compatible con el bloqueo hasta recargar; falta comprobarla en el navegador del caso reportado.
- El `catch` del badge de edición mostraba el mensaje genérico sin registrar la excepción. El log del Back tampoco incluía los horarios esperados y observados. No hay evidencia suficiente para atribuir la diferencia de horarios a una causa concreta de Oracle.

## Cambios

En `C:\SIPLE\siple-front`:

- `src/app/core/ui/siple-dialog.service.ts`: antes de abrir, elimina referencias con vista destruida o diálogo cerrado. Desvincula y destruye la vista pendiente de cierre y notifica su destrucción; conserva los diálogos visibles y la protección de duplicados.
- `src/app/components/table/origen/origen.component.ts`: distingue un editor ya abierto de un fallo de apertura y registra las excepciones con contexto de grupo.
- `src/app/components/editar-grupo/editar-grupo.component.ts`: un resultado parcial mantiene el editor y el borrador abiertos, activa `guardadoNoConfirmado` y ofrece revisar y adoptar el estado releído. No emite `grupoGuardado` ni cierra automáticamente con ese resultado.

En `C:\SIPLE\siple-backTS`:

- `src/clases/EdicionEspacios.ts`: registra fallos de relectura y añade horarios esperados/observados al error de confirmación. La comparación de claves de espacios ignora espacios exteriores, igual que la normalización de lectura. Mantiene la comparación de todas las sesiones, sus días, horas y multiplicidad; no considera aplicado un snapshot diferente.

No cambia el esquema GraphQL. `CambioEspaciosParcial` mantiene su significado y deja de provocar el evento de éxito del Front.

## Comprobaciones ejecutadas

El 2026-10-16, todos los comandos siguientes terminaron con salida 0.

En Front:

```powershell
node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit
node node_modules/eslint/bin/eslint.js src/app/core/ui/siple-dialog.service.ts src/app/components/table/origen/origen.component.ts src/app/components/editar-grupo/editar-grupo.component.ts
git -c safe.directory=C:/SIPLE/siple-front diff --check -- src/app/core/ui/siple-dialog.service.ts src/app/components/table/origen/origen.component.ts src/app/components/editar-grupo/editar-grupo.component.ts
```

En Back:

```powershell
node node_modules/typescript/bin/tsc --noEmit
git -c safe.directory=C:/SIPLE/siple-backTS diff --check -- src/clases/EdicionEspacios.ts
```

No se añadieron ni ejecutaron pruebas automatizadas, consultas a bases de datos, escrituras de grupos ni envíos de correo en esta intervención.

## Pendiente

1. Cargar las versiones actualizadas de Front y Back. Abrir y cerrar el editor varias veces desde el badge y el chat, incluyendo después de un guardado, para comprobar que no exige recargar la página. Verificar que un editor aún visible sigue impidiendo abrir otro duplicado.
2. Repetir el alta con `POR ASIGNAR` en un grupo de prueba. Si Back responde parcial, comprobar que el editor permanece abierto con su advertencia y sin presentar el resultado como éxito.
3. Si vuelve el error del Back, obtener la línea completa con `esperado=... | observado=...` y comparar con día/horas capturados. Identificar sesiones faltantes, adicionales o modificadas antes de cambiar persistencia o reconciliar un control durable.
4. El usuario recibió una solicitud de captura de las sesiones después de recargar y de los datos capturados para el alta. Esa evidencia aún no estaba disponible al registrar este handoff.

Contexto funcional: [asignación manual y altas/bajas](./handoff-asignacion-manual-sesiones.md).
