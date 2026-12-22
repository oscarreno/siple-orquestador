# Inicio y chat compartido

## Adjuntos de chat por sala · 22 de diciembre de 2026

### CONTRATO ACTUALIZADO

- Back · Las cargas nuevas de `agregarChat` y `editarChat` se guardan en `src/public/assets/chat/{sala}/{usuario}-{nombreOriginal.ext}`. Por ejemplo, `General/ana-Plan de curso.pdf` y `General/ana-Plan de curso-2.pdf`. La escritura exclusiva evita sobrescrituras concurrentes. El consecutivo se calcula en cada sala y se coloca antes de la extensión.
- En las carpetas nuevas, el separador `|` entre periodo y grupo se representa con un guion. Por ejemplo, la sala `P2027|ESO072D` usa la carpeta `P2027-ESO072D`. El identificador de sala en SQL y Socket.IO se conserva. Se mantiene el usuario de sesión en minúsculas y el tratamiento del nombre original. Las referencias nuevas de `Chat.Mensaje` guardan solo el nombre. El servidor determina la carpeta con la sala del mensaje y valida el prefijo del autor.
- Front · `contenido-chat.ts` reconoce tanto `<!--adjunto:ana-nota.txt-->` como las referencias anteriores con fecha. Se conserva el orden de los adjuntos al editar. Se mantienen los campos, límites, permisos y la descarga autenticada por `GET /api/chat/archivos/:id/:indice`.
- Compatibilidad · El Back ignora las carpetas de prueba con `~7c~`. Las descargas por sala y los consecutivos se resuelven únicamente en la carpeta con guion. Los archivos por fecha permanecen en `src/public/assets/images/chat/yy-mm-dd/`. No se migraron archivos ni datos. El servidor bloquea el acceso estático a ambas raíces y Git las excluye. Si hay un servidor estático externo, bloquear en él `/assets/chat/` y `/assets/images/chat/`. Conservar ambas carpetas entre despliegues, con escritura en la nueva.
- Para este cambio, actualizar el Front antes de habilitar las cargas por sala en el Back. La versión anterior del Front solo reconoce referencias con fecha.

### Verificación local de adjuntos

- Back · Pasaron `node node_modules/typescript/bin/tsc --noEmit --pretty false` y `node -r ts-node/register pruebas/validate-html-seguro.ts` con las rutas nuevas y las dos variantes históricas. `git check-ignore src/public/assets/chat/General/ana-demo.txt src/public/assets/images/chat/26-12-22/ana-General-demo.txt` confirmó las dos exclusiones.
- Front · Pasó `npm.cmd run build` con cero variables CSS indefinidas y avisos de Browserslist y CommonJS de `quill-delta` y `exceljs`. Pasó `git diff --check` en Front y Back.
- Orquestador · Pasaron `node .work/adjuntos-por-sala.cjs` y `node .work/socket-seguro.cjs`. Con archivos temporales, HTTP y Socket.IO locales, identidad y SQL simulados, se comprobó que dos cargas simultáneas usan el nombre original y el sufijo `-2` aunque la carpeta de prueba contenga un homónimo. También se verificaron acentos, separación por sala y usuario, limpieza al fallar, edición y descarga de adjuntos mixtos, bloqueo estático y rechazo de un tercero en sala privada.
- Pendiente en entorno integrado con SQL Server y sesión real. Subir dos veces el mismo archivo, recargar y descargar ambas copias y un adjunto anterior a través del servidor de despliegue.

## Formato y seguridad del contenido · 22 de diciembre de 2026

### CONTRATO ACTUALIZADO

**Todos los usuarios del chat pueden usar los formatos del editor.** La misma validación se aplica a todos los roles, incluido `Administrador`. El permiso para publicar Avisos sigue siendo independiente.

Implementación local. Desplegar primero el Back con `parse5` y después el Front con `dompurify`. Se conservan los campos, tipos, fechas, paginación y acuses existentes. Sin migración de datos.

- Chat · `agregarChat` y `editarChat` usan la identidad de la conexión. Se admiten H2, negrita, cursiva, subrayado, tachado, listas numeradas y con viñetas, citas, enlaces y texto sin formato. Los envíos temporales y sin la marca `editor` pasan por el mismo filtro. Se conservan adjuntos, emojis, Ctrl+Enter y recuperación del borrador.
- Historial · `getChat` responde al socket solicitante. También se filtran `mensajesChat` y `mensajeChat` de GraphQL. Los formatos válidos se conservan con independencia del rol del autor. Se separan las referencias de adjuntos y la marca de edición. `eliminarChat` valida la autoría y genera el evento desde el registro. Las reacciones usan parámetros SQL.
- Avisos · La escritura REST sigue reservada a `Administrador`. Se filtran título y contenido al guardar, listar, previsualizar y mostrar en Inicio. Se admiten imágenes locales de Avisos. Los símbolos fuera de Latin-1 se guardan como entidades para respetar las columnas `varchar`.
- El Back analiza el HTML, limita el árbol a 16 niveles y 600 nodos y serializa únicamente el contenido permitido. Valida el anidamiento de listas y bloques de chat. Bloquea estilos, clases, identificadores, eventos, contenido ejecutable y recursos externos incrustados. Los enlaces admiten los protocolos de Quill `http`, `https`, `mailto`, `tel` y `sms`. El Front filtra antes de mostrar, editar y copiar. Los emoticonos se sustituyen en nodos de texto. Los formatos históricos ajenos a la lista permitida pueden perder su apariencia.

### Verificación local

- Back · Pasaron `node node_modules/typescript/bin/tsc --noEmit --pretty false` y `node -r ts-node/register/transpile-only pruebas/validate-html-seguro.ts` con formatos compartidos, texto literal, enlaces, anidamiento, normalización de HTML incompleto, historial y adjuntos.
- Front · `npm.cmd run build` pasó con cero variables CSS indefinidas y avisos de Browserslist y CommonJS de `quill-delta` y `exceljs`. Pasó `git diff --check` en ambos repositorios.
- Orquestador · Pasaron `node .work/socket-seguro.cjs` y `node .work/comprobar-html.cjs` con identidad y SQL simulados. Profesor, DSE y Administrador pudieron enviar y editar con formato. Se rechazaron atributos no permitidos incluso en envíos temporales. Se comprobaron acuses, adjuntos, historial, borrado propio y rechazo ajeno, parámetros de reacciones, imágenes WebP y entidades.
- Orquestador · Pasaron `node ../siple-front/node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p .work/avisos/ts-editor.json` y `node .work/avisos/chat-seguro.cjs`. En Edge a 480 px con el editor aislado y servicio simulado se probaron pegado y envío de los formatos de Quill, enlaces, texto literal, vista previa, Ctrl+Enter, edición, cancelación, fallo y recuperación del borrador. Los scripts de `.work/` son temporales.
- Pendiente en pruebas integradas con SQL Server y dos sesiones reales. Enviar y editar mensajes con formato, recargar el historial y revisar los avisos históricos antes de publicar.

## H2 de los mensajes de chat · 22 de diciembre de 2026

En Front, `src/styles/_primeng-overrides.scss` limita el ajuste a `chat-mensaje .mensajeTexto h2`. El encabezado pasa de `2rem` a `1.2rem` (60 %). El editor compartido y Avisos conservan sus estilos.

- Front · `npm.cmd run build` y `git diff --check` pasaron. Cero variables CSS indefinidas. Avisos de Browserslist y CommonJS en `quill-delta` y `exceljs`.
- Orquestador · `node .work/chat-h2.cjs` (prueba temporal en Edge con HTML aislado y CSS compilado) comprobó el tema claro a 390 px y el oscuro a 1024 px. El H2 pasó de 28 a 16.8 px sin desbordamiento. El párrafo mantuvo 14.7 px y el H2 de Avisos, 28 px.

## Editor de chat y adjuntos · 21 de diciembre de 2026

Implementación local. Front reutiliza `EditorEnriquecidoComponent` en Avisos y en todos los usos de `ChatComponent`. Se actualizaron `components.module.ts`, los componentes de chat y mensaje, `chat.service.ts` y `copiar-imagen.ts`. Se añadieron `contenido-chat.ts` y `adjunto-chat.component.ts`. Las citas muestran texto o nombres de archivo. El lápiz del menú aparece en mensajes propios activos, incluidos emojis. Al cancelar o guardar una edición se recuperan el borrador, los adjuntos pendientes y la respuesta anterior.

### Contrato actualizado

- Back en `system/sockets.ts`, `clases/Chat.ts`, `clases/AdjuntosChat.ts`, `system/app.ts` y `routes/archivos-chat.routes.ts`. Desplegar Back primero. Se conserva el acuse de `agregarChat`. El editor envía `editor: true` y `archivos` con nombre y datos binarios. El tiempo de espera con archivos sube a 60 segundos.
- `editarChat` usa la identidad de la conexión y comprueba id, sala, autor y estado activo. Actualiza únicamente `Chat.Mensaje`, conserva referencias y admite nuevos adjuntos. `mensajeEditado` transmite id, sala, mensaje y esUnEmoji. En las salas privadas la difusión de altas y cambios se dirige a los participantes.
- Todos los usuarios con sesión pueden adjuntar archivos, incluso sin texto. Límites elegidos para esta implementación de cinco por envío y 12 MiB en total. Formatos admitidos PNG, JPEG, WebP, GIF, PDF, TXT, CSV, DOC, DOCX, XLS, XLSX, PPT, PPTX, ODT, ODS, ZIP, MP3, MP4 y WebM. El HTML y las referencias internas de adjuntos comparten los 1500 caracteres de la columna actual. Sin migración.
- Esquema anterior, sustituido el 22 de diciembre. Se guardaba en `src/public/assets/images/chat/yy-mm-dd/` del Back, hora de Ciudad de México. El nombre era `usuario-sala-nombreOriginal.ext`. Se usa el usuario de sesión en minúsculas y se conservan espacios, acentos y extensión del archivo. En una colisión se añade `-2`, `-3` y así sucesivamente antes de la extensión. La sala codifica `|` como `~7c~`. Del nombre original se descartan directorios y se sustituyen caracteres incompatibles por `_`. Se mantiene la lectura de archivos anteriores sin renombrarlos.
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
