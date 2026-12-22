# Configuración de avisos

## Edición directa desde Inicio · 21 de diciembre de 2026

El tema oscuro se aplica mediante las reglas comunes del editor y los botones PrimeNG. En Edge, `node .work/avisos/contraste.cjs` probó el cambio de tema a 390 y 1280 px con datos simulados. Los contrastes medidos fueron 13.56 a 1 para texto, 7.88 para el icono de negrita, 10.36 para el enlace y 9.74 para HTML y Cancelar. Se comprobó el regreso al fondo blanco del editor en tema claro.

En `dashboard.component.html` y `dashboard.component.css` se añadió un lápiz solo para administradores en la esquina superior derecha de cada aviso, independiente del control del acordeón. Abre `/administracion/avisos?id=<id>`. En `avisos.component.ts` y `avisos.component.html` se seleccionan el registro y su página del catálogo. Si el id no existe se indica el problema sin abrir otro aviso. Se conserva el guard de administrador y la autorización de la API. Avisos y chat usan el mismo `EditorEnriquecidoComponent` con PrimeNG y Quill. Avisos conserva el modo HTML y su carga de imágenes.

En el orquestador, `node .work/avisos/link-aot.cjs` comprobó en Edge a 1280 y 390 px la apertura del aviso simulado 21 en la segunda página, edición enriquecida, HTML, enlace, imagen y validación de longitud. Queda verificar el acceso desde Inicio en sesiones reales de administrador y usuario sin ese rol.

21 de diciembre de 2026 · Implementación local en Front y Back. Despliegue pendiente.

## Alcance

Configuración → Avisos abre `/administracion/avisos` con `administradorGuard`. Incluye búsqueda, filtro de estado, orden, paginación, alta, edición y vista previa. La desactivación conserva el id vinculado a lecturas, comentarios y reacciones. No se incluye borrado físico. Al cancelar cambios el diálogo enfoca «Seguir editando». Un fallo del guardado conserva el borrador en el editor.

El catálogo aparece a la izquierda y el detalle editable con vista previa a la derecha. El separador PrimeNG comienza en 32/68 y conserva el ancho en el navegador con la clave local `siple-avisos-columnas`. Captura y vista previa se reparten el espacio del detalle al 50/50 y se apilan cuando este mide hasta 43 rem. En pantallas de hasta 850 px se apilan los paneles exteriores sin cambiar la preferencia guardada. El primer aviso se abre al cargar y el registro guardado permanece seleccionado. Cambiar de aviso, actualizar, cancelar o iniciar otro aviso con cambios pendientes pide confirmación. Si se rechaza, se conserva el borrador.

La tabla existente `dbo.Avisos` tiene id entero autogenerado, periodo varchar(10), nombre varchar(100), título varchar(300), activo y obligatorio smallint. Admite contenido varchar(3000), icono varchar(50) y fechas de inicio y fin nulas. Inicio filtra por activo y ambas fechas inclusivas. No se encontró lógica de publicación, lectura o interacción ligada a `Obligatorio`. El estado del editor se calcula al cargar con la fecha de Ciudad de México.

## Contenido enriquecido

El campo Contenido usa `p-editor` de PrimeNG con Quill 2.0.3. Admite encabezados, negrita, cursiva, subrayado, tachado, listas, citas, enlaces y limpieza de formato. El botón HTML permite editar la fuente y volver a la vista visual. Quill puede normalizar etiquetas cuando se modifica el texto. Para conservar etiquetas especiales de avisos antiguos se recomienda editar en HTML. Abrir el aviso o editar solo otros campos conserva el contenido original.

El editor conserva la vista previa y la carga de imágenes. El límite de 3000 caracteres incluye etiquetas. El Back comprueba el tamaño final al sustituir la marca de imagen. Inicio reconoce una imagen al principio de un párrafo. El contrato de contenido sigue siendo HTML.

En Front se actualizaron `package.json`, `package-lock.json`, `src/app/modules/admin/pages/avisos`, `src/app/utils/avisos.ts`, `src/app/pages/dashboarddemo.component.ts` y `src/styles/_primeng-overrides.scss`. Los ajustes del tema para las listas de Quill 2 y los textos de enlaces son comunes a los editores PrimeNG.

## CONTRATO ACTUALIZADO

REST con cabeceras de sesión de SIPLE, rol Administrador y respuestas sin caché. Las escrituras usan parámetros SQL.

| Operación | Entrada | Respuesta |
|---|---|---|
| GET `/api/admin/avisos` | Sin parámetros | 200 con `avisos` e `iconos` |
| POST `/api/admin/avisos` | Edición sin id efectivo | 201 con el registro creado |
| PUT `/api/admin/avisos/:id` | Id en ruta y edición completa | 200 con el registro actualizado |

La edición lleva `periodo`, `nombre`, `titulo`, `contenido`, `icono`, `activo`, `activoDesde` y `activoHasta`. Las fechas usan YYYY-MM-DD. Si llega `imagen` como URL de datos, requiere `alternativa` y una marca `{{imagen}}` en el contenido. Sharp decodifica PNG, JPEG o WebP estáticos hasta 8 MiB y 32 megapíxeles y guarda WebP con nombre aleatorio. Se valida el tamaño del contenido final con la etiqueta incluida. Los archivos anteriores se conservan para evitar romper referencias.

La API ignora `obligatorio` en las solicitudes y conserva el campo en las respuestas. Las altas escriben 1 explícitamente y las ediciones preservan el valor anterior. El script de Back `scripts/sql/avisos-obligatorio.sql` ajusta el valor predeterminado de SQL Server para altas directas sin modificar registros anteriores. Pendiente de aplicar en el despliegue.

Respuestas de error previstas 400 por validación, 401 sin sesión, 403 sin rol, 404 si el aviso no existe y 413 por exceso de cuerpo. GraphQL `avisosGenerales` mantiene la consulta pública para activos vigentes. Desactivar los filtros o pasar null requiere Administrador.

## Archivos y despliegue

- Back · `src/clases/Avisos.ts`, `src/routes/avisos.routes.ts`, `src/system/app.ts` y `src/graphql/resolvers/queryGeneral.ts`.
- Front · En `src/app`, registro en `app.menu.component.ts` y `app-routing.module.ts`, componente `modules/admin/pages/avisos`, `services/avisos-admin.service.ts`, `utils/avisos.ts`, `services/configuracion.service.ts` y ajuste de interlineado de avisos mixtos en `pages/dashboard.component.css`.
- Desplegar Back antes que Front. Mantener persistente y escribible `src/public/assets/images/avisos` en Back y disponible `src/public/assets/images/fa/solid`. El directorio público está excluido de Git. Preservarlo entre despliegues. Los archivos son públicos para quien conozca la URL, incluso con el aviso desactivado.
- Enrutar `/api/admin/avisos` y los recursos estáticos al servidor correspondiente. Admitir 11 MiB de JSON en el proxy para el archivo codificado. El resto de Express conserva 1 MiB. Las rutas históricas de imágenes se mantienen. Se detectaron cuatro referencias a iconos fuera del catálogo local y se permite conservarlas al editar.

## Evidencia del 21 de diciembre de 2026

- Back · `node node_modules/typescript/bin/tsc --noEmit --pretty false` terminó correctamente.
- Front · `npm.cmd run build` terminó correctamente con advertencias de Browserslist y CommonJS de exceljs y quill-delta. La comprobación de variables CSS informó cero indefinidas.
- Orquestador · `node .work/avisos/probar.cjs` leyó 78 avisos y 996 iconos, verificó cinco rechazos, alta con imagen, edición y 404. Las escrituras se ejecutaron sobre una tabla temporal de SQL Server y un directorio temporal, sin publicar ni modificar registros reales.
- Orquestador · `$env:TS_NODE_PROJECT=(Get-Item ../siple-backTS/tsconfig.json).FullName; node .work/avisos/auth.cjs` obtuvo 401 para GET, POST y PUT sin sesión en Express local. Con sesión y persistencia simuladas, la validación de roles devolvió 403 para Profesor y Enlace y permitió GET, POST y PUT como Administrador.
- Orquestador · `node .work/avisos/render.cjs` probó el componente Angular con servicios simulados en Edge a 390 y 1280 px. Se comprobó la lista, apertura de edición, selección y vista previa de PNG, rechazo de fechas invertidas y guardado simulado. Después del arrastre y al reabrir, el catálogo midió 464 px y las dos columnas interiores 374 px cada una. A 390 px los paneles se apilaron. Los scripts y capturas son material temporal.
- Orquestador · `node .work/avisos/default.cjs` comprobó la migración de 0 a 1 dos veces en una tabla temporal sin alterar el dato anterior. `node .work/avisos/probar.cjs` confirmó el alta sin el campo y la conservación del 0 en edición.
- Front · `npm.cmd install quill@2.0.3 --save-exact --ignore-scripts --no-audit --no-fund --fetch-retries=1 --legacy-peer-deps` terminó correctamente. La instalación inicial sin la última opción encontró un conflicto de dependencias entre Angular ESLint y TypeScript ESLint.
- Orquestador · `node .work/avisos/render.cjs` validó en Edge a 1280 y 390 px el formato de cursiva, listas con viñetas, enlaces, cambio a HTML y regreso al modo visual, vista previa, límite de 3000 caracteres, deshacer carga de imagen y guardado simulado. El separador restauró 461 px y la captura y vista previa midieron 371 px cada una con el editor activo.
- Pendiente en entorno integrado con sesión de administrador y otra sin ese rol. Verificar 403, crear un aviso de prueba inicialmente inactivo, revisar imagen y filtro de fechas en Inicio, guardar la edición conservando el id y desactivar. Verificar lectura de las imágenes tras el despliegue y la disponibilidad de los archivos históricos.
