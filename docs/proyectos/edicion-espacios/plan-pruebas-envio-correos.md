# Plan de pruebas: correos de cambios de espacio

Fecha: 2026-10-13. Requisitos: [envío de correos](./envio-correos.md). Implementación y resultados: [handoff](./handoff-envio-correos.md).

## Objetivo y alcance

Comprobar que la decisión y el motivo llegan a los avisos correctos, que los reintentos no repiten cambios ni notificaciones, y que los avisos solo salen para Oracle del periodo corriente. La excepción temporal admite `O2023` Oracle exclusivamente en pruebas.

Las validaciones locales usan dobles de BD y SMTP. El 2026-10-13 se aplicó la migración en la conexión actual del Back y pasó una prueba SQL con rollback de reserva/encolado/replay. Concurrencia entre procesos, compactación real, recorrido visual y recepción de correo siguen pendientes. `ENCOLADA` significa pendiente de envío; no confirma entrega SMTP.

## Preparar el ambiente

1. Usar instancias de Front/Back y bases de pruebas. Preparar grupos propios de Oracle corriente, Oracle `O2023`, Oracle de otro periodo anterior/futuro y MSSQL; dos grupos Oracle con intercambio completo de sesiones tipo `Salón`. Conservar sus estados iniciales y la bitácora para comparar y restaurar los fixtures.
2. Preparar usuarios de Administrador, DSE, Enlace/CSI del departamento y otro actor sin alcance. Usar alumnos/profesores sintéticos, incluidos destinatarios repetidos y otros sin correo. Identificadores de ejemplo: `TEST_A`, `TEST_B`, `AL_TEST1`, `PR_TEST1`; respetar los tamaños del esquema legacy.
3. Aplicar en MSSQL `siple-backTS/scripts/sql/notificaciones-espacios.sql` antes de iniciar el Back nuevo. Comprobar `CambioEspaciosOperacion`, `CambioEspaciosOperacionGrupo`, `Notificaciones.OperacionEspaciosId`, la FK y los índices únicos. Reaplicar el script: debe ser idempotente.
4. Crear e inicializar `dbo.ConfiguracionSiple` según el [plan de administración](../administracion-sistema/plan-inicial.md). Desde la pantalla de administración del ambiente de pruebas, configurar:

   ```text
   ENVIAR_CORREOS_PRUEBAS=SI
   ENVIAR_CORREOS_AUTOMATICAMENTE=NO
   DEMONIOS_FUNCIONANDO=NO
   ```

5. Iniciar Back y Front; confirmar acceso al buzón de pruebas definido en `src/system/correo.ts`. El modo de prueba hace envíos SMTP al buzón de pruebas, omite CC/CCO y conserva `CorreoEnviado=-1`. No se trata de una simulación de SMTP.
6. Para recuperación automática, habilitar `DEMONIOS_FUNCIONANDO=SI` en el Back de pruebas. El recuperador corre cada minuto, incluso con envío automático apagado. Para probar el envío automático, habilitar también `ENVIAR_CORREOS_AUTOMATICAMENTE=SI`; el cambio se aplica en el proceso que lo recibe. El envío corre al activarse y cada diez minutos; conserva la gracia legacy de diez minutos de `Generado`.
7. Para verificar modo normal y rechazo de `O2023`, usar `ENVIAR_CORREOS_PRUEBAS=NO` con SMTP interceptado o un relay de pruebas. Los avisos creados en prueba conservan `Pruebas=1` en la operación y no deben convertirse en envíos reales al cambiar la configuración.

Registrar para cada caso fecha, versión de ambos repositorios, actor/rol, origen/periodo, clave de idempotencia de prueba, `OperacionId`, resultado API y evidencia de BD/buzón. Mantener datos personales y credenciales fuera de la evidencia compartida.

## Validaciones locales reproducibles

En `C:\SIPLE\siple-backTS`:

```powershell
node node_modules/typescript/bin/tsc --noEmit
npm.cmd run validar:envio-correos-espacios
npm.cmd run validar:todas
node -r ts-node/register/transpile-only pruebas/validate-busqueda-espacios-oracle.ts
git diff --check
```

La validación nueva cubre política de periodos/pruebas, motivos, catálogo sin duplicados, escape HTML, replay anterior a una propuesta vencida, fallos de reserva/encolado, deduplicación, destinatarios omitidos, límite de lecturas, recuperación sin escrituras legacy, resultado parcial, flujo de guardado y redirección SMTP simulada. Los errores de reserva y encolado que muestra el log son fallos provocados por el script.

Prueba SQL real opcional, usando la base del `.env` del ambiente elegido:

```powershell
npm.cmd run validar:envio-correos-sql
```

Usa un fixture sintético en una transacción que revierte al terminar, comprueba que no queda la operación y evita SMTP/guardado de grupos. Se ejecutó satisfactoriamente en SQL 110 el 2026-10-13. Verifica además que no haya triggers activos en `Notificaciones` antes de insertar el fixture. El transporte tabular usa XML y el JSON durable se procesa en TypeScript, sin requerir `OPENJSON` ni `JSON_MODIFY` en SQL.

En `C:\SIPLE\siple-front`:

```powershell
npm.cmd run build
npx.cmd ng test --watch=false --browsers=ChromeHeadless --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-grupo-notificacion.component.spec.ts
git diff --check
```

La suite focalizada evita errores previos de la suite general. Sus 11 casos usan mocks y plantilla vacía; el build comprueba la plantilla real. Por eso el recorrido visual siguiente sigue siendo necesario.

## Elegibilidad y decisión de usuario

| ID | Preparación y acción | Resultado esperado | Estado |
| --- | --- | --- | --- |
| E01 | Oracle corriente; elegir un espacio y guardar con motivo existente. | Diálogo con correo activado. Una operación durable; solo grupos confirmados generan avisos con el texto de BD. | Pendiente en ambiente |
| E02 | Oracle `O2023`, configuración `SI`; repetir E01. | Elegible exclusivamente como prueba; operación `Pruebas=1`, destino de pruebas y ningún CC/CCO. | Pendiente en ambiente |
| E03 | Oracle `O2023`, configuración `NO`; solicitar correo manipulando el request. | Rechazo antes de escribir grupo, catálogo u operación; mensaje de periodo no elegible. Guardar sin correo sigue disponible. | Pendiente en ambiente |
| E04 | Oracle de otro periodo anterior/futuro, con `SI` y con `NO`. | Sin correo; solicitud explícita rechazada. No extender la excepción más allá de `O2023`. | Pendiente en ambiente |
| E05 | MSSQL corriente y MSSQL `O2023`, con `SI` y con `NO`. | Sin correo; solicitud explícita rechazada. Guardado sin correo conserva el flujo de espacios. | Pendiente en ambiente |
| E06 | Periodo corriente cuyo nombre no termina en `R`. | La terminación no interviene: la elegibilidad depende de origen y periodo corriente exacto. | Pendiente en ambiente |
| E07 | Elegible; usar **Guardar sin correo**. | Cambios confirmados, `SIN_NOTIFICACION`, sin filas de correo ni movimiento de recencia. | Pendiente en ambiente |
| E08 | Elegible; usar **Cancelar** o cerrar el diálogo. | Ninguna escritura. Propuesta y edición se conservan. | Pendiente en ambiente |
| E09 | Enviar request anterior sin `notificacion`. | Se guarda sin correo; ninguna notificación implícita. | Cubierto localmente; pendiente integrado |
| E10 | Provocar advertencia PB/cupos y confirmarla. | La decisión/motivo se conservan; nuevo payload/confirmaciones usan nueva clave. Sin operación ni recencia antes de confirmar. | Cubierto Front con mocks; pendiente integrado |
| E11 | Error al consultar catálogo. | Se informa el fallo, se conserva la edición y no se guarda automáticamente. | Cubierto Front con mocks; pendiente integrado |

## Catálogo, permisos y contenido

| ID | Preparación y acción | Resultado esperado | Estado |
| --- | --- | --- | --- |
| M01 | Motivos de varios movimientos, duplicados por texto y valores `Orden` con empates/nulos. | Solo `Cambio de Salón`; tres recientes primero, resto alfabético, sin duplicados; ID, texto y destacado separados. | Orden cubierto localmente; pendiente BD/UI |
| M02 | Enlace/CSI escribe motivo libre y guarda con correo. | Texto guardado en aviso; ninguna alta en catálogo. | Pendiente en ambiente |
| M03 | Administrador y DSE escriben motivo y marcan **Guardar motivo en catálogo**. | Una alta con ID generado por MSSQL y máximo global más uno; una recencia por operación. | Pendiente en ambiente |
| M04 | Enlace intenta `guardarEnCatalogo=true` mediante API; actor de otro departamento consulta/aplica. | Rechazo autorizado por Back antes de cualquier escritura. | Validación de decisión cubierta localmente; pendiente auth integrado |
| M05 | ID de otro movimiento, ID inexistente, sin motivo, dos fuentes, espacios en blanco o 201 caracteres. | Rechazo accionable; cero cambios/avisos/recencia. Exactamente 200 caracteres es válido. | Cubierto localmente; pendiente BD |
| M06 | Motivo `Cambio de O'Brien <b>prueba</b> & revisión`. | Apóstrofe persistido por parámetros; el HTML se muestra como texto, sin ejecutar etiquetas; texto de BD prevalece si se elige un ID. | Escape y parámetros cubiertos localmente; pendiente buzón |
| M07 | Motivo ya más reciente; guardar en grupo con varios profesores/alumnos. | Su orden no cambia; una decisión para todos, sin incrementos por destinatario. | Pendiente en ambiente |
| M08 | Preparar `Orden=32767` en fixtures con empates. Guardar con otro motivo y con uno nuevo. | Compactación antes de desbordar, orden relativo/empates conservados; sin truncamiento ni error de conversión. | Pendiente MSSQL |
| M09 | Dos procesos crean simultáneamente el mismo texto libre con permiso de catálogo. | Una sola alta por movimiento/texto; transacciones serializadas y recencias coherentes. | Pendiente MSSQL |
| M10 | Destinatarios repetidos y sin correo; horario u otro campo que exceda longitud legacy. | Un aviso por operación/grupo/expediente/movimiento; omitidos en `OmitidosJson`. Tamaños inválidos quedan pendientes sin truncar. | Dedupe/omitidos cubiertos localmente; pendiente MSSQL |

## Durabilidad, fallas e intercambios

Para reinicios, usar puntos de interrupción o fallos controlados de la instancia de pruebas. No añadir fallos de inyección a código desplegado. La reserva expira después de quince minutos sin renovación; durante ejecución se renueva cada minuto. El recuperador solo relee estados y encola; no llama a `guardarGrupo`.

| ID | Preparación y acción | Resultado esperado | Estado |
| --- | --- | --- | --- |
| D01 | Perder respuesta después de terminar el guardado; reintentar exactamente payload y clave. | Se devuelve el resultado durable incluso después de vencer la búsqueda; ningún segundo guardado ni aviso. | Cubierto localmente y Front; pendiente integrado |
| D02 | Reusar clave con motivo/decisión/payload distinto. | `IDEMPOTENCIA_CLAVE_REUTILIZADA`; sin escrituras adicionales. | Cubierto localmente |
| D03 | Dos requests simultáneos con la misma clave; otro actor/claves sobre grupo reservado. | Una ejecución. El resto obtiene resultado/pendiente o conflicto de reserva; sin duplicación multiinstancia. | Simulado localmente; pendiente MSSQL |
| D04 | Fallar MSSQL al consultar/reservar la operación. | No inicia ningún guardado legacy. | Cubierto localmente |
| D05 | Fallar lectura de destinatarios o transacción de encolado tras guardar. | Cambio conservado y resultado `PENDIENTE`; recuperador encola más tarde con snapshots originales. | Cubierto localmente; pendiente MSSQL |
| D06 | Reiniciar después de reservar y antes de `ESCRIBIENDO`. | Grupo no aplicado, sin correo; no se intenta completar el guardado automáticamente. | Pendiente en ambiente |
| D07 | Reiniciar después del guardado legacy y antes de registrar confirmación. | Si lectura canónica coincide exactamente con estado propuesto, se confirma y encola; si coincide con anterior, no se notifica. Ninguna reescritura. | Recuperación aplicada cubierta localmente; pendiente Oracle |
| D08 | Lectura distinta de anterior/propuesto o ilegible tras reinicio. | `REVISION_MANUAL`, grupo activo bloqueado y sin correo para ese grupo. Conservar causa/evidencia para soporte. | Cubierto localmente; pendiente Oracle |
| D09 | Intercambio completo. | Misma decisión/motivo para ambos grupos; dos grupos confirmados, avisos de cada uno, recencia una sola vez. | Pendiente en ambiente |
| D10 | Fallar segundo grupo de intercambio; primero confirmado. | `CambioEspaciosParcial`, avisos únicamente del primero; segundo no confirmado/ambiguo queda excluido. No repetir el primero. | Encolado parcial cubierto localmente; pendiente Oracle |
| D11 | Cambiar periodo entre confirmación, reserva, preparación de destinatarios, recuperación y envío. | Solicitud inválida antes de reservar, o avisos pendientes cerrados con `EXCLUIDA`/causa. API refleja `SIN_NOTIFICACION`; sin envío del periodo anterior. | Exclusión cubierta localmente; pendiente carreras reales |
| D12 | Provocar falla de SMTP antes de entrega y ACK incierto tras aceptación. | Avisos normales conservan estado pendiente ante fallo; reintento posterior no repite cambio/encolado. ACK incierto puede duplicar entrega SMTP: no se promete exactamente una vez. | Pendiente relay de pruebas |
| D13 | Encolar simultáneamente operaciones con muchos inscritos. | Máximo cinco lecturas activas compartidas del encolador en un proceso; dedupe dentro de cada operación. | Límite cubierto localmente; pendiente medición en ambiente |

## Emisión y presentación

| ID | Preparación y acción | Resultado esperado | Estado |
| --- | --- | --- | --- |
| S01 | Configuración `SI`, caller con `pruebas=false`; probar automático, ruta manual y confirmación de registro. | La configuración fuerza prueba en todos los emisores activos: destino de pruebas, cuenta de pruebas, asunto identificado y sin CC/CCO. | Emisor común cubierto con SMTP simulado; pendiente caminos integrados |
| S02 | Más de 20 avisos de prueba pendientes. | Hasta 20 por ciclo, conservando `CorreoEnviado=-1`; ciclos posteriores pueden repetir pruebas. | Pendiente en ambiente |
| S03 | Cambiar `.env` a `NO` después de encolar operación con `Pruebas=1`. | El emisor normal omite esa operación sin convertirla ni enviar a la cuenta de pruebas. Permanece disponible para un emisor de pruebas. | Corrección del 2026-10-16 compilada; pendiente comprobar separación en ambiente |
| S04 | Aviso normal de profesor con SMTP interceptado. | Plantilla actual, copia administrativa y estado enviado después de éxito. | Estado de emisión cubierto localmente; pendiente plantilla/CC |
| S05 | Revisar diálogo en tema claro/oscuro, teclado y pantalla estrecha. | Motivos legibles, foco y etiquetas accesibles, acciones distinguibles y ningún control editable durante el guardado. | Pendiente visual |
| S06 | Cancelar ciclo y simular error del emisor. | Se libera `ENVIANDO_CORREOS`; siguiente ciclo puede operar. La ruta manual termina un ciclo y no recurre indefinidamente sobre avisos de prueba. | Pendiente integrado |
| S07 | Compartir cola entre emisores normales y de pruebas, con operaciones de ambos modos. | Cada emisor selecciona únicamente su modo y lo revalida antes de enviar. No modifica ni redirige las operaciones del otro modo. | Corrección del 2026-10-16 compilada; pendiente validar con SMTP interceptado |

## Evidencia de BD

Ejecutar únicamente lecturas en la base del ambiente elegido; sustituir el GUID por el `OperacionId` de un fixture. No exportar `ResultadoJson` ni destinatarios reales al handoff.

```sql
DECLARE @Operacion uniqueidentifier = '<guid-del-fixture>';
SELECT OperacionId, Estado, EstadoNotificacion, Enviar, Pruebas, RecenciaAplicada, Causa
FROM dbo.CambioEspaciosOperacion WHERE OperacionId=@Operacion;
SELECT Origen, Periodo, Grupo, Estado, Activa
FROM dbo.CambioEspaciosOperacionGrupo WHERE OperacionId=@Operacion;
SELECT Grupo, Movimiento, COUNT(*) AS Avisos
FROM dbo.Notificaciones WHERE OperacionEspaciosId=@Operacion
GROUP BY Grupo, Movimiento;
SELECT Grupo, Expediente, Movimiento, COUNT(*) AS Duplicados
FROM dbo.Notificaciones WHERE OperacionEspaciosId=@Operacion
GROUP BY Grupo, Expediente, Movimiento HAVING COUNT(*)>1;
```

La última consulta debe devolver cero filas. Comparar también el historial de cambios del grupo antes/después del reintento; contar avisos por sí solo no demuestra que no se repitió el guardado.

## Criterios de aceptación y retirada de la excepción

- Todos los casos en ambiente ejecutados con evidencia, incluido intercambio parcial, cambio de periodo y concurrencia MSSQL. Fallos con estado ambiguo tratados por soporte antes de desbloquear el grupo.
- Ningún correo de prueba llega a profesores/alumnos originales o a copias administrativas. En modo normal, Oracle anterior/futuro y MSSQL siguen excluidos para estos avisos.
- Reintentos/reinicios no agregan movimientos ni filas de aviso; motivos y recencia coinciden entre Front, API y BD.
- Cuando las pruebas se den por buenas, eliminar `PERIODO_PRUEBAS_ESPACIOS`, su rama en `correoEspaciosElegible` y el ciclo adicional de `enviarCorreos`. Buscar referencias con `rg -n 'PERIODO_PRUEBAS_ESPACIOS|O2023' src pruebas` en Back y ajustar el test para que `O2023` de pruebas también sea rechazado cuando no sea corriente.
- Repetir compilación, validaciones focalizadas y E03/E04 tras retirar la excepción; documentar aprobación, versión y fecha en el handoff. La bandera global de pruebas se conserva.
