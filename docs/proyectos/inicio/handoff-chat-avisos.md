# Inicio y chat compartido

## Editor de chat y adjuntos · 21 de diciembre de 2026

Implementación local. Front reutiliza `EditorEnriquecidoComponent` en Avisos y en todos los usos de `ChatComponent`. Se actualizaron `components.module.ts`, los componentes de chat y mensaje, `chat.service.ts` y `copiar-imagen.ts`. Se añadieron `contenido-chat.ts` y `adjunto-chat.component.ts`. Las citas muestran texto o nombres de archivo. El lápiz del menú aparece en mensajes propios activos, incluidos emojis. Al cancelar o guardar una edición se recuperan el borrador, los adjuntos pendientes y la respuesta anterior.

### Contrato actualizado

- Back en `system/sockets.ts`, `clases/Chat.ts`, `clases/AdjuntosChat.ts`, `system/app.ts` y `routes/archivos-chat.routes.ts`. Desplegar Back primero. Se conserva el acuse de `agregarChat`. El editor envía `editor: true` y `archivos` con nombre y datos binarios. El tiempo de espera con archivos sube a 60 segundos.
- `editarChat` usa la identidad de la conexión y comprueba id, sala, autor y estado activo. Actualiza únicamente `Chat.Mensaje`, conserva referencias y admite nuevos adjuntos. `mensajeEditado` transmite id, sala, mensaje y esUnEmoji. En las salas privadas la difusión de altas y cambios se dirige a los participantes.
- Todos los usuarios con sesión pueden adjuntar archivos, incluso sin texto. Límites elegidos para esta implementación de cinco por envío y 12 MiB en total. Formatos admitidos PNG, JPEG, WebP, GIF, PDF, TXT, CSV, DOC, DOCX, XLS, XLSX, PPT, PPTX, ODT, ODS, ZIP, MP3, MP4 y WebM. El HTML y las referencias internas de adjuntos comparten los 1500 caracteres de la columna actual. Sin migración.
- Guardar en `src/public/assets/images/chat/yy-mm-dd/` del Back, hora de Ciudad de México. El nombre nuevo es `usuario-sala-nombreOriginal.ext`. Se usa el usuario de sesión en minúsculas y se conservan espacios, acentos y extensión del archivo. En una colisión se añade `-2`, `-3` y así sucesivamente antes de la extensión. La sala codifica `|` como `~7c~`. Del nombre original se descartan directorios y se sustituyen caracteres incompatibles por `_`. Se mantiene la lectura de archivos anteriores sin renombrarlos.
- El directorio se excluye de Git. Mantenerlo persistente y con permiso de escritura. Si hay un servidor estático externo, bloquear el acceso directo a esa carpeta. Express entrega archivos por `GET /api/chat/archivos/:id/:indice` con sesión y comprobaciones de lectura. El borrado lógico impide descargarlos y conserva los archivos en disco.
- El evento `mensajeEditado` y el tipo GraphQL `MensajeChat` en `mensajes.schema.graphql` incluyen `editado`. Back reserva el sufijo `<!--editado-->` dentro de los 1500 caracteres y lo retira antes de entregar el texto. Se conserva la fecha original. La plantilla y estilos de `mensaje.component` muestran «editado» junto a la fecha o debajo del emoji. Los mensajes previos sin marca permanecen sin etiqueta hasta su próxima modificación.

### Verificación local del 21 de diciembre

- Orquestador · `node .work/chat-nombres.cjs` y `node .work/socket-nombres.cjs` pasaron con archivos temporales y SQL simulado. Se probaron duplicados simultáneos, varios usuarios, acentos y espacios, lectura de nombres anteriores, edición sin cambios, lectura posterior y emoji editado. Los scripts son temporales.

- Front · `npm.cmd run build` terminó correctamente con cero variables CSS indefinidas y avisos de Browserslist y CommonJS de exceljs y quill-delta. Orquestador · `node .work/avisos/iconos-chat.cjs` cargó PrimeIcons en Edge y comprobó el clip en tema oscuro.

- En `src/styles/_primeng-overrides.scss` se usan los colores oscuros de SIPLE para el editor compartido, sus enlaces, el diálogo de URL y los botones secundarios, de texto y enlace de PrimeNG. `chat.component.css` aplica el tema del panel de escritura. En Edge, `node .work/avisos/chat-dark.cjs` verificó a 480 px el fondo del editor, la barra, el clip y el estado del envío. Pasaron edición, cancelación, Ctrl+Enter, fallo, restauración y archivo sin texto con servicios simulados.
- Front y Back · `git diff --check` sin errores. Se revisó `git status --short` en los tres repositorios.

- Back · `node node_modules/typescript/bin/tsc --noEmit --pretty false` terminó correctamente.
- Orquestador · `node .work/chat-check.cjs` validó archivos temporales, secuencias simultáneas, imágenes inválidas, límites, limpieza, acceso privado, autoría y conservación del formato y los archivos en edición. `node .work/chat-socket.cjs` comprobó transmisión binaria y acuses con Socket.IO local, identidad y SQL simulados.
- Orquestador · `node ../siple-front/node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p .work/avisos/ts-editor.json` y `node .work/avisos/chat-final.cjs` probaron en Edge el editor y los métodos de captura aislados con servicio simulado. Pasaron cancelación, Ctrl+Enter, rechazo, recuperación de borrador y envío de un adjunto sin texto. Scripts temporales.
- Pendiente en entorno integrado con dos cuentas y SQL Server real. Comprobar descarga tras recargar, actualización de citas y reacciones, denegación desde otra sala y bloqueo de la ruta pública en el servidor de despliegue.

## Historial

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
