# Correos normales y de prueba en cola compartida

Fecha: 2026-10-16. Estado: caso correlacionado en BD y corrección preparada en Back; despliegue y comprobación en producción pendientes.

## Evidencia

El intercambio de dos grupos indicado por el usuario corresponde a una operación con `Pruebas=1`, `Enviar=1`, `FINALIZADA`, `EstadoNotificacion=ENCOLADA`, 48 avisos y ninguno marcado como enviado. La consulta fue de solo lectura. Se omiten identificadores reales, UUID y datos de destinatarios en este documento.

La correlación posterior confirmó que `MIN(Generado)` y `MAX(Generado)` de esos 48 avisos coinciden exactamente con la fecha y hora proporcionadas por el usuario. Los 48 conservan `CorreoEnviado=-1`.

`Pruebas` se guarda al reservar la operación, según `correosEnPruebas()` del proceso que la crea. El request del editor no contiene ese campo. `autorizaEnvio` combinaba el modo actual con el modo persistido mediante OR: un emisor normal podía recoger una operación de prueba y redirigirla; uno de pruebas también podía recoger operaciones normales. Las pruebas no marcan el aviso como enviado y pueden repetirse.

La configuración local consultada tiene modo de pruebas activo y envío automático apagado. No se inspeccionó el entorno efectivo del proceso de producción ni la versión que ejecutó el intercambio. La ausencia de una variable en un archivo actual no determina su valor en el proceso que creó la operación; no se atribuye el registro a un servidor concreto sin esa evidencia.

## Corrección preparada

En `C:\SIPLE\siple-backTS`:

- `src/correos/correoGeneral.ts`: filtra avisos durables por `O.Pruebas=@pruebas` y registra el modo del ciclo.
- `src/clases/NotificacionesEspacios.ts`: vuelve a comprobar la igualdad de modos inmediatamente antes de enviar. Una discrepancia omite el aviso sin excluirlo ni modificar su modo. La reserva registra UUID, modo efectivo y PID para identificar al productor en los logs.
- `src/procesos/demonios.ts`: registra el modo efectivo al comenzar cada ciclo.

Los avisos legacy sin `OperacionEspaciosId` conservan sus reglas. El modo global de pruebas sigue impidiendo envíos reales desde ese emisor. No cambian GraphQL ni tablas; se conservan la elegibilidad de periodo y su revalidación.

No se modificaron operaciones o avisos existentes ni se ejecutaron envíos. Los 48 avisos del caso conservan `Pruebas=1`; esta corrección no los convierte en correo real.

## Comprobaciones

Comandos en `C:\SIPLE\siple-backTS`, salida 0:

```powershell
node node_modules/typescript/bin/tsc --noEmit
git -c safe.directory=C:/SIPLE/siple-backTS diff --check -- src/clases/NotificacionesEspacios.ts src/correos/correoGeneral.ts src/procesos/demonios.ts
node C:/SIPLE/siple-orquestador/.work/correos-produccion/diagnostico.cjs
node C:/SIPLE/siple-orquestador/.work/correos-produccion/correlacion.cjs
```

Los dos últimos comandos solo leen configuración no secreta y metadatos de operaciones. Se comprobó UTF-8 y `git diff --check` no reportó errores en las líneas modificadas. `demonios.ts` conserva espacios al final de líneas preexistentes fuera del ajuste. No se añadieron ni ejecutaron suites automatizadas ni SMTP. Las pruebas anteriores no cubren esta separación.

## Pendiente

1. Desplegar Back y comprobar `modo=normal` tanto al reservar una operación nueva como al ejecutar el emisor de producción. Revisar el entorno efectivo del proceso si difiere del `.env` esperado.
2. Con SMTP interceptado o en un entorno autorizado, comprobar una cola mixta: el modo normal omite operaciones `Pruebas=1` y el de pruebas omite operaciones `Pruebas=0`, sin cambios en los registros ni entregas para las omisiones.
3. Revisar por separado los 48 avisos antes de decidir un envío real. No cambiar su bandera ni reencolar o repetir correos automáticamente.

Reglas actualizadas: [envío de correos](./envio-correos.md).
