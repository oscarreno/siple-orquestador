# Oferta de cursos y Grupos por materia · Presentación compartida

## Alcance del 20 de diciembre de 2026

**Regla explícita del usuario.** Cada componente reutilizable debe tener la misma apariencia en todas sus invocaciones. Se prohíbe sobrescribir su presentación desde una pantalla o crear variantes visuales locales. Las páginas disponen los componentes y conservan sus funciones y anchos configurables.

Se corrigió la primera integración, que limitaba el diseño a Oferta. En el Front, ambas páginas cargan `src/app/modules/grupos/pages/reporte-grupos.css` para la tabla, los filtros, los encabezados y las acciones comunes. Los componentes de `src/app/components/table/` definen su propia presentación y comparten colores de `src/styles/_tokens.scss`. Se retiraron la vista previa temporal y las variantes compactas de Horario y Cupos en Planeación.

Profesor y Mensajes usan franjas similares a Horario/Espacio. Se mantienen el expediente, la fotografía, el tipo de profesor, los mensajes completos, sus tipos, el contador y los diálogos originales. El cambio alcanza también las fichas de grupo, reserva y UAB donde se usan estos componentes. No cambian el Back, los contratos ni la lógica de consulta.

## Verificación del 20 de diciembre de 2026

- En Front, `npm.cmd run build` terminó con salida 0. Se comprobaron 500 archivos sin variables CSS indefinidas. Angular emitió avisos de navegadores fuera de soporte y de CommonJS en `exceljs`.
- `git -c safe.directory=C:/SIPLE/siple-front diff --check` no detectó errores de espacios. Git avisó sobre la conversión de LF a CRLF. `git -c safe.directory=C:/SIPLE/siple-front status --short` mostró 21 archivos modificados y la nueva hoja compartida.
- Mediante `node` se compararon las plantillas con la copia anterior. Se conservaron las claves de columna, los componentes de celda, los datos y 28 enlaces de eventos en cada reporte. Se comprobó que ambas páginas cargan la misma hoja y que sus CSS locales no sobrescriben las celdas. La comparación es estática.

## Plantilla de cada sesión · 22 de diciembre de 2026

El componente compartido `table-horario` calcula la clave con `numDiaSemana`, `horaInicio` y `horaFin` según el [catálogo de plantillas](../../plantillas.md) y su implementación en `src/app/models/plantillas-canonicas.ts`. El valor guardado en `GrupoHorario.plantilla` puede tener claves en desuso como `06A` o `11B`. Se conserva ese dato en origen y se muestra la clave actual antes del día y la hora, por ejemplo, «Por asignar **D1** Lu 9-11» y «Por asignar **D2** Mi 9-11». La fila incluye la misma clave en su nombre accesible. Se omite si el intervalo queda fuera del catálogo o el horario está oculto. Se reconoce también la sesión completa LN del sábado de 16 a 20.

- En Front, `rg -n '<table-horario\b' src/app -g '*.html' --max-columns 140` confirmó los cuatro usos en Oferta, Grupos por materia, Grupos del plan y la ficha de grupo.
- En Orquestador, `node C:/SIPLE/siple-orquestador/.work/probar-horario-canonico.cjs` ejecutó una prueba temporal en Edge con el componente aislado, una entrada adaptada para Angular JIT y datos ficticios. Se verificaron A1, B1, C1, A2, B2, C2, D1 y D2, sesiones en línea y fuera de catálogo, las etiquetas accesibles y la selección con Enter. En ambos temas, a 146, 165 y 205 px las dos filas de «Por asignar» caben en una línea cada una. A 110 px la clave y la hora bajan juntas. No hubo desbordamiento horizontal.
- En Front, `npm.cmd test -- --watch=false --browsers=ChromeHeadless --include=src/app/components/table/horario/horario.component.spec.ts` falló antes de ejecutar las pruebas por la importación de `zone.js/dist/zone-testing` y errores de tipos en temporizadores de servicios. Repetir al corregir el entorno de Karma. En Orquestador, `node C:/SIPLE/siple-orquestador/.work/spec-horario.cjs` compiló el componente y su prueba con Angular en un entorno temporal con servicio simulado. Pasaron los dos casos de Jasmine en Edge.
- En Front, `npm.cmd run build` terminó con salida 0 y sin variables CSS indefinidas en 502 archivos. Se emitieron avisos de navegadores sin soporte y de CommonJS en `exceljs` y `quill-delta`.
- En Front, `git diff --check` pasó con avisos de conversión de LF a CRLF y `git status --short` mostró el TypeScript, HTML, CSS y la nueva prueba de `HorarioComponent`.

## Anchos predeterminados · 22 de diciembre de 2026

Se adoptaron los 31 anchos de columna guardados para la cuenta de referencia en `UsuarioPreferencias`. La consulta fue de solo lectura. Los valores quedaron en el Front y cada preferencia personal sigue teniendo prioridad. Los cambios futuros en la cuenta de referencia no se propagan.

- Oferta y Grupos por materia comparten las definiciones de `report-table-columns.ts`. Se aplicaron 16 preferencias en Oferta y 15 de ellas en Grupos por materia, que excluye Demanda. Sin preferencias de referencia para Revisado y Tipo, se conservaron 50 y 90 px respectivamente.
- Grupos del plan usa siete valores para Materias y ocho para Grupos. Se mantiene el ajuste proporcional al ancho del panel y los mínimos por columna.
- Se sincronizaron las variables iniciales de `reporte-grupos.css` y `grupos-plan.component.css` con las definiciones de TypeScript.

### Verificación

- En Orquestador, `node C:/SIPLE/siple-orquestador/.work/verificar-anchos-tablas.cjs` comparó los 31 campos con el resultado de la consulta. Se comprobaron las 50 columnas de las cuatro tablas, sus variables CSS, la carga sin preferencias y la prioridad de anchos personalizados con un servicio de usuario simulado. El ajuste de Planeación mantuvo las medidas originales con paneles de 674 y 1103 px.
- En Front, `npm.cmd run build` terminó con salida 0 y sin variables CSS indefinidas. Persisten avisos de navegadores sin soporte y de CommonJS en `exceljs` y `quill-delta`. `git diff --check` pasó con avisos de LF a CRLF. `git status --short` mostró seis archivos de tablas y el cambio previo de Horario.
- Queda pendiente comparar en una sesión real una cuenta sin preferencias con otra que ya tenga anchos personalizados.

## Validación manual pendiente

Comparar el mismo grupo en Oferta, Grupos por materia y la ficha de grupo en ambos temas. Revisar filtros y foco al estrechar columnas. Probar varios profesores, fotos ausentes y mensajes largos de distintos tipos. Comprobar las fichas de reserva y UAB, el espacio de Horario y Cupos en Planeación y los distintivos de observación y deshabilitación.
