# Grupos por Semestre

## Entrega del 19 de diciembre de 2026

Se actualizó la consulta de Planeación en SIPLE Front. Se conservaron el acceso por rol, la ruta de navegación y la selección de materias SP por semestre. El número y el tono de cada ciclo se repiten en el selector y la ruta. Los tonos de los semestres 1 y 10 coinciden en la paleta previa. Ambos mantienen su número. El horario y las siglas identifican cada materia con un color independiente.

El nivel educativo usa un selector de PrimeNG. Limpiar el periodo invalida la consulta. La ruta distingue carga, error y falta de materias. Elegir un semestre abre el panel de información. La pantalla muestra progreso por materia, descarta lecturas canceladas u obsoletas y permite reintentar sin perder la selección. El resumen y la plantilla reciben los datos al terminar la lectura completa. El total del horario cuenta cada grupo una vez. Se mantienen los conteos académicos por materia de la tabla.

La plantilla compartida ya no muestra el botón Colores. Sigue disponible Refrescar y la barra de administración conserva la validación por rol. Las horas se expresan en formato de 24 horas. En Grupos por Semestre la cuadrícula permite desplazamiento horizontal en pantallas estrechas, conserva las horas a la vista y amplía la franja de las 15 horas si hay una sesión que la ocupa. El indicador de oferta y demanda agrega cantidades y saldo en lugares en esta consulta.

## Ajustes del 20 de diciembre de 2026

Se recuperó la paleta original de los grupos. La tabla usa indicadores de siglas más grandes, con el mismo fondo, degradado y borde que las sesiones ordinarias de cada materia. La selección y los estados especiales de la plantilla conservan sus marcas. Los colores del semestre siguen vinculados al número de ciclo en la ruta.

Al cambiar materias desde la ruta, la página conserva los resultados vigentes y consulta únicamente las materias nuevas. La plantilla conserva los elementos de las sesiones existentes y recalcula los empalmes en los días afectados. Si se retira una materia, sus grupos compartidos siguen visibles mientras estén incluidos en otra materia seleccionada. Al cancelar o fallar una adición, permanece visible la última consulta completa. Cambiar de programa, periodo, origen o semestre, limpiar y refrescar la consulta completa invalidan los resultados anteriores.

## Estilos de los componentes compartidos del 20 de diciembre de 2026

Grupos por Semestre ya consumía `seleccionar-periodo` y `plantilla-horarios`. Se retiraron las reglas de la página que cambiaban sus elementos internos. El selector comparte tipografía, espaciado y ancho adaptable. El control de origen conserva el ajuste de su propia fila en Grupos por Semestre.

La cuadrícula compartida define las horas, los encabezados, los espacios vacíos y el desplazamiento móvil. El alto se adapta a los límites de cada pantalla. Se retiró una excepción de Alta de grupo para las letras de las celdas vacías en tema oscuro. La paleta y los degradados de las materias se mantienen. Las claves, descripciones y abreviaturas toman el color de texto del tema y los grupos seleccionados mantienen texto claro sobre fondo oscuro. Se conserva la vista semanal de solo lectura. No se agregaron componentes ni se modificó el acceso a las acciones administrativas.

## Evidencia visual

Capturas de los componentes en Chrome Headless con programa, materias, horarios, cupos y perfil de enlace simulados. Se aisló la página de los servicios reales y del marco de navegación. No representan un periodo ni grupos reales.

[Escritorio claro](./grupos-semestre-claro.png) · [Escritorio oscuro](./grupos-semestre-oscuro.png) · [Pantalla estrecha](./grupos-semestre-movil.png)

## Validación

Comandos ejecutados en SIPLE Front. Los archivos auxiliares de `.work` son temporales. El arranque de Karma creó un archivo de entrada temporal en `src/app/testing` y lo retiró al terminar.

```powershell
npm.cmd run build
node ../siple-orquestador/.work/semestres-ui/tests.cjs
$files = @(git -c safe.directory=C:/SIPLE/siple-front -c core.autocrlf=false diff --name-only -- src/app | Where-Object { $_ -match '\.(ts|html)$' })
$files += 'src/app/modules/planeacion/pages/grupos-semestre/grupos-semestre.component.spec.ts'
node node_modules/eslint/bin/eslint.js $files
node ../siple-orquestador/.work/semestres-ui/mock.cjs
node ../siple-orquestador/.work/semestres-ui/visual.cjs
node ../siple-orquestador/.work/semestres-ui/interaction.cjs
node ../siple-orquestador/.work/semestres-ui/delta.cjs
git -c safe.directory=C:/SIPLE/siple-front diff --check
git -c safe.directory=C:/SIPLE/siple-front status --short
```

- Compilación de producción correcta. El control de variables CSS pasó al definir los tonos de respaldo. Persisten las advertencias de Browserslist y ExcelJS.
- ESLint pasó en TypeScript y HTML. Se verificó la codificación de los 16 archivos. Git solo indicó normalización de finales de línea.
- Karma informó 20 pruebas correctas entre `grupos-semestre.component.spec.ts`, `plantilla-horarios.component.spec.ts` y `materias-indicadores.spec.ts`. La prueba existente de actualización visible por socket avisa que no ejecutó una aserción de Jasmine. Su auxiliar sale en cuanto aparece el texto previsto y solo ejecuta `expect` al agotar los intentos.
- Se comprobaron anchos de 320, 375, 640, 768, 1280, 1440 y 1920 píxeles en ambos temas. La prueba a 640 con escala 2 simula el espacio disponible con aumento. La cuadrícula tiene desplazamiento local y la página no se desborda horizontalmente.
- Se probó la relación de tonos entre selector y ruta, el saldo de lugares, la columna fija de horas, el teclado para contraer y reabrir el panel, el refresco, la limpieza del periodo y de la selección, y un semestre vacío.
- El inventario de unslop-anything conservó los 17 archivos iniciales y reconoció 19 de 24 manejadores. Cuatro cambiaron su enlace en la plantilla para cancelar, elegir semestre, limpiar y refrescar. Se eliminó el de Colores por autorización expresa. El detector reportó nueve patrones en controles compartidos, correspondientes al contenedor con teclado y rol dinámico, sombras, desenfoques y transiciones.

En el orquestador se revisaron los vínculos, `git diff --check` y `git status --short`. No se modificaron Back, base de datos ni contratos.

### Comprobaciones del 20 de diciembre

Se repitieron los comandos de Front, incluyendo `delta.cjs` para el cambio de materias. Con una demora simulada de 300 ms, Chrome mantuvo los ocho elementos de las sesiones iniciales y la plantilla visible. Se añadieron dos sesiones empalmadas. Al retirarlas, las anteriores recuperaron su ancho sin volver a consultar. Se comprobó también la eliminación de una materia intermedia, los clics rápidos, el descarte de la respuesta tardía y la coincidencia de fondos y bordes entre horario y siglas. Se actualizaron las tres capturas con datos simulados.

La compilación de producción y ESLint finalizaron correctamente. Se comprobó la codificación de 18 archivos. Karma informó 24 pruebas correctas, incluidas las cuatro nuevas de selección incremental, respuestas tardías, reintento tras error y conservación de sesiones seleccionadas con empalme. Persisten las advertencias de Browserslist, ExcelJS y la prueba de socket indicada arriba. El detector y el inventario de controles mantuvieron los mismos resultados. Se verificó que el archivo temporal de Karma ya no estaba en el Front al finalizar.

### Validación de componentes compartidos del 20 de diciembre

Se repitieron los comandos de Front registrados arriba y se ejecutó `node ../siple-orquestador/.work/semestres-ui/shared.cjs` desde el Front. Compilación, ESLint, comprobación de codificación en 21 archivos y 24 pruebas correctas, con los avisos ya descritos. En Chrome se compararon el selector y la cuadrícula de la página con instancias de los componentes fuera de ella. Con las alturas de 37 y 40 rem y sin límite se vieron la franja ocupada de las 15:00 y la última hora.

Al alternar el tema con la vista abierta, la opacidad del degradado podía quedar desactualizada. En esa revisión, los valores de texto y opacidad para grupos y siglas se centralizaron en `src/styles/_tokens.scss`. Se verificaron ambos sentidos del cambio de tema sin recargar, la coincidencia de los indicadores y el texto claro del grupo seleccionado. Se repitieron las comprobaciones de empalmes y selección incremental.

[Componentes en tema claro](./plantilla-compartida-claro.png) · [Componentes en tema oscuro](./plantilla-compartida-oscuro.png)

## Corrección visual del 20 de diciembre de 2026

Se recuperó el estilo anterior de los grupos en la plantilla compartida, incluidos los márgenes, la tipografía clara, las sombras y la franja de la clave. Su opacidad es del 12 % en tema claro y del 34 % en oscuro. Los grupos y sus siglas conservan el mismo degradado. El tema controla su transparencia. Se retiraron los cambios experimentales de color de texto. Las horas usan el color secundario de cada tema. La etiqueta de las 15:00 forma parte de la cuadrícula y siempre está visible. Su franja mide 1.5 rem cuando está vacía y 2 rem si hay actividad. Grupos por Espacio aprovecha el ancho variable entre paneles. Origen, periodo y departamento comparten una hoja de estilos de los componentes existentes.

[Grupos por Espacio claro](./grupos-espacio-claro.png) · [Grupos por Espacio oscuro](./grupos-espacio-oscuro.png) · [Filtros claros](./filtros-claro.png) · [Filtros oscuros](./filtros-oscuro.png)

Se ejecutaron en el Front `node ../siple-orquestador/.work/semestres-ui/esp.cjs` y `node ../siple-orquestador/.work/semestres-ui/esp-qa.cjs`. La primera lectura de estilos coincidió con una compilación en curso y se repitió con los estilos compilados. El montaje de Angular usó 24 grupos ficticios, sin conexión al Back. A 1860 px, la cuadrícula midió 1337 px con el panel de información cerrado y 1113 px con el panel abierto. En ambos casos quedaron 8 px de separación. Los tres filtros midieron 35 px de alto. Se comprobaron las reglas originales de ambos temas en el navegador.

Se simularon un alta y una baja. La sesión apareció y después se desvaneció y se retiró. El contador mostró `25 / 24` tras el alta porque el denominador conserva la carga inicial. Se dejó sin cambios la lógica de eventos y conteos. En algunos colores claros el texto original tiene poco contraste. Los nombres largos pueden exceder las líneas disponibles.

La verificación final utilizó los comandos de compilación, ESLint y Karma registrados arriba. La compilación, ESLint y la comprobación de codificación de 27 archivos pasaron. Karma informó 25 pruebas correctas, incluida la nueva comprobación de las 15:00 sin grupos. Persisten los avisos de Browserslist, ExcelJS y la prueba de socket indicada antes. Desde el Front se ejecutaron también los siguientes comandos con datos ficticios.

```powershell
node ../siple-orquestador/.work/semestres-ui/ambas.cjs
node ../siple-orquestador/.work/semestres-ui/esp-qa.cjs
node ../siple-orquestador/.work/semestres-ui/shared.cjs
node ../siple-orquestador/.work/semestres-ui/visual.cjs
```

En Chrome se comprobó que la fila de las 15:00 permanece visible sin actividad en Grupos por Espacio y con actividad en la plantilla independiente. En ambos temas usa el mismo color de texto que las demás horas. Las capturas enlazadas corresponden al ajuste final.

## Pendiente de ambiente

Verificar en la aplicación integrada con perfiles de enlace y administrador una ruta grande con grupos empalmados, la navegación con lector de pantalla y el zoom nativo al 200 %. El rendimiento real no se ha medido. Sin despliegue.
