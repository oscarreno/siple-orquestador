# Rendimiento de validación previa del guardado

Fecha: 2026-11-19. Estado: cambio local de Back; pendiente de despliegue y validación integral en ambiente.

## Evidencia y alcance

El usuario reportó repetidamente «Guardado no confirmado» al cambiar espacios. El aviso no identifica por sí solo la causa. Una consulta de solo lectura de metadatos encontró 13 operaciones en los últimos siete días, todas finalizadas, con 12 a 43 segundos entre creación y última actualización. Esa medición no incluye la preparación anterior al registro ni demuestra qué error recibió el navegador.

La versión publicada de Front contiene referencias a la consulta de seguimiento. La presencia de esos símbolos no acredita el comportamiento completo del navegador ni identifica la versión exacta utilizada por el usuario.

En una muestra de dos grupos de una operación reciente, la lectura canónica individual de ambos tomó 22 375 ms y la lectura agrupada tomó 6 397 ms. Las revisiones calculadas coincidieron. Se midió primero la lectura individual y después la agrupada; la medición es puntual y puede estar afectada por caché y carga. No se ejecutó ningún guardado ni envío de correo.

## Cambio

En `siple-backTS/src/clases/EdicionEspacios.ts`, la comprobación de revisiones anterior a la reserva usa la lectura canónica agrupada existente, separada por origen y periodo. Se mantiene la comparación individual de revisiones y la relectura inmediatamente antes de escribir cada grupo. Una lectura fallida o un grupo ausente sigue impidiendo el inicio del guardado. No cambia el contrato ni la decisión de correo.

La optimización reduce una etapa concreta; no demuestra que fuera la causa del aviso ni garantiza que desaparezca ante errores de transporte u otras demoras.

## Comprobaciones

- Back: `node node_modules/typescript/bin/tsc --noEmit` — correcto.
- Back: `git diff --check -- src/clases/EdicionEspacios.ts` — correcto, con aviso de normalización LF/CRLF.
- Orquestador: `node .work/guardado-automatico/probar-validacion.cjs` — correcto; ejercita el bloque de validación extraído con respuestas simuladas: lectura agrupada, conflicto, grupo ausente y fallo de lectura.
- Orquestador: `node .work/guardado-automatico/perfil-lecturas.cjs` — medición de solo lectura descrita arriba; no prueba el guardado completo.
- Archivo modificado comprobado sin caracteres de reemplazo Unicode.

Pendiente: desplegar Back, comparar tiempos completos de preparación, guardado y respuesta, y verificar en navegador un intercambio real. Si continúa el aviso, capturar el error de red y su duración para localizar la etapa responsable. No se ha modificado Front ni se ha desplegado la corrección.
