# Inicio y chat compartido

20 de diciembre de 2026 · Cambios locales sin desplegar

## Decisiones

Se conserva la distribución de Inicio. Se redujeron sombras de contenedores y el relieve de las reacciones de avisos. Se mantienen las acciones, los contadores, la asignación de clases de color, las animaciones y el contenido de Cumpleaños. Se aprobó e implementó la fila de acciones debajo de la imagen con altura adaptable y las dimensiones originales de «No ver más».

## CONTRATO ACTUALIZADO

El evento de Socket.IO `agregarChat` conserva la solicitud. Para mensajes persistentes admite un callback opcional. Back devuelve `{ ok: true, id }` si guardarMensaje devuelve un identificador positivo. Ante un resultado inválido responde `{ ok: false }`. El manejador general de errores puede añadir `mensaje`. El acuse acredita persistencia, sin garantizar difusión o lectura. Los clientes sin callback siguen funcionando.

Desplegar Back antes que Front. El editor compartido conserva texto y respuesta en la vista abierta hasta confirmar el guardado. Sin conexión no encola el envío. Si pasan 15 segundos sin acuse, pide revisar la conversación antes de reintentar. Un mensaje puede haberse guardado aunque falte el acuse. La actualización de lectura se maneja aparte.

## Verificación local

- Front · `npm.cmd run build` terminó correctamente con advertencias de Browserslist y CommonJS de exceljs.
- Orquestador · `node .work/inicio/medir.cjs` comparó en Edge los estilos anteriores y actuales en una página aislada con raíz de 14 px. Para anchos de 280, 360, 768 y 1100 px, el botón midió 68.92 × 18.56 px en ambas versiones y la fila nueva quedó debajo del cartel. Prueba temporal sin datos reales.
- Back · `node node_modules/typescript/bin/tsc --noEmit --pretty false` terminó correctamente.
- Orquestador · `node .work/inicio/comprobar.cjs` ejecutó métodos extraídos del código con socket, temporizador y persistencia simulados. Reprodujo la pérdida del borrador anterior al forzar un error de envío. Verificó desconexión, id cero, ausencia de acuse, éxito, fallo de lectura posterior, doble envío simultáneo y compatibilidad sin callback. El script es material temporal local.
- Front y Back · `git diff --check` sin errores. Git advirtió sobre normalización de finales de línea en Front.

Pendiente en entorno de pruebas con ambos servicios conectados. Enviar una respuesta de prueba, comprobar una sola inserción y su difusión, interrumpir la conexión y comprobar que texto y referencia se conservan. Revisar los avisos en ambos temas y en móvil.
