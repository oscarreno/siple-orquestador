# Reserva por sesión duplicada

Fecha: 2026-10-16. Estado: causa verificada en las bases de datos, reserva anterior reconciliada y prevención implementada. Recorrido de guardado desde la aplicación pendiente.

## Causa comprobada

La consulta acotada al grupo reportado mostró un intento en `REVISION_MANUAL`, con registro de grupo `AMBIGUO`, `Activa=1` y lease vencido. Su snapshot anterior contenía dos sesiones; el propuesto contenía esas dos y **dos altas idénticas** de lunes, `07:00–09:00`, en `POR ASIGNAR`. Oracle devolvía las dos sesiones anteriores y una sola reserva para las altas repetidas. Esto explica la diferencia de multiplicidad en la confirmación y la reserva que bloqueaba el guardado posterior.

La evidencia demuestra la duplicación en la propuesta; no establece si se originó por dos pulsaciones u otra repetición del flujo de captura.

La comparación del objeto completo normalizando horarios también difirió en campos de encabezado y objetos relacionados. Por ello la intervención no declaró aplicada íntegramente la propuesta: registró un **parcial revisado**. Se omiten identificadores reales del grupo, UUID de operación y datos de usuarios en este documento.

## Reconciliación operativa

Antes de escribir metadatos se verificó:

- Una sola operación y un solo grupo dentro del alcance, en revisión manual y sin lease vigente.
- `Enviar=0`, `EstadoNotificacion=SIN_NOTIFICACION`, cero notificaciones relacionadas y cero controles Oracle activos.
- El snapshot solicitado tenía exactamente una repetición adicional, correspondiente a `POR ASIGNAR`.
- Los horarios de Oracle coincidían con el conjunto solicitado sin esa repetición. Se volvió a leer y comparar antes de reconciliar.

En una transacción MSSQL con comprobaciones de estado, contenido y alcance, se cambió el grupo a `PARCIAL_REVISADO`, `Activa=0`, y la operación a `FINALIZADA`. Se conservaron los snapshots anterior/propuesto y el resultado parcial; se añadió la revisión, el motivo y los horarios observados. No se ejecutaron escrituras de horarios ni envíos de correo.

Una consulta posterior confirmó el cierre y los mismos tres horarios observados antes de la intervención. El grupo permanece con una sesión `POR ASIGNAR`; su eliminación corresponde al siguiente guardado del usuario.

Material temporal utilizado, desde `C:\SIPLE\siple-backTS`; comandos con salida 0:

```powershell
node C:/SIPLE/siple-orquestador/.work/reserva-espacios/diagnostico.cjs
node C:/SIPLE/siple-orquestador/.work/reserva-espacios/reconciliar.cjs
node C:/SIPLE/siple-orquestador/.work/reserva-espacios/reconciliar.cjs --aplicar
node C:/SIPLE/siple-orquestador/.work/reserva-espacios/diagnostico.cjs
```

Estos scripts son material operativo temporal y contienen el alcance del caso real; no son un mecanismo general para liberar reservas ambiguas.

## Prevención implementada

- Front, `editar-espacios.component.ts`: no agrega otra sesión inicial `POR ASIGNAR` con el mismo día y horas si ya existe una propuesta equivalente. Considera el destino ya elegido para permitir sesiones simultáneas en espacios distintos.
- Back, `SesionesEdicionEspacios.ts`: `duplicadosAgregados` compara los conjuntos anterior y final por día, horas normalizadas y clave de espacio. Detecta un aumento de multiplicidad por encima de uno; conserva registros repetidos preexistentes que no aumentan.
- Back, `EdicionEspacios.ts`: revisa los snapshots de todos los grupos afectados y devuelve `SESION_DUPLICADA` antes de reservar la operación o escribir grupos. El mensaje identifica la sesión y pide conservar una sola o cambiar su horario/espacio.

El esquema GraphQL no cambia. El nuevo código usa la estructura existente de `CambioEspaciosRechazado.errores` y el Front conserva la captura para corregirla.

## Comprobaciones de código

Todos los comandos terminaron con salida 0 el 2026-10-16.

Front:

```powershell
node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit
node node_modules/eslint/bin/eslint.js src/app/components/editar-grupo/editar-espacios/editar-espacios.component.ts
git -c safe.directory=C:/SIPLE/siple-front diff --check -- src/app/components/editar-grupo/editar-espacios/editar-espacios.component.ts
```

Back:

```powershell
node node_modules/typescript/bin/tsc --noEmit
git -c safe.directory=C:/SIPLE/siple-backTS diff --check -- src/clases/EdicionEspacios.ts src/clases/SesionesEdicionEspacios.ts
```

Se comprobó UTF-8 y espacios al final de línea. No se añadieron ni ejecutaron suites automatizadas. Pendiente: reabrir el grupo, eliminar la sesión provisional, guardar y releer; comprobar además el rechazo de una captura duplicada y el alta válida en otro día, horario o espacio.

Antecedente: [reapertura del editor y guardado no confirmado](./handoff-reapertura-editor.md).
