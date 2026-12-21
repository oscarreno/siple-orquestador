# Oferta de cursos y Grupos por materia · Presentación compartida

## Alcance del 20 de diciembre de 2026

**Regla explícita del usuario.** Cada componente reutilizable debe tener la misma apariencia en todas sus invocaciones. Se prohíbe sobrescribir su presentación desde una pantalla o crear variantes visuales locales. Las páginas disponen los componentes y conservan sus funciones y anchos configurables.

Se corrigió la primera integración, que limitaba el diseño a Oferta. En el Front, ambas páginas cargan `src/app/modules/grupos/pages/reporte-grupos.css` para la tabla, los filtros, los encabezados y las acciones comunes. Los componentes de `src/app/components/table/` definen su propia presentación y comparten colores de `src/styles/_tokens.scss`. Se retiraron la vista previa temporal y las variantes compactas de Horario y Cupos en Planeación.

Profesor y Mensajes usan franjas similares a Horario/Espacio. Se mantienen el expediente, la fotografía, el tipo de profesor, los mensajes completos, sus tipos, el contador y los diálogos originales. El cambio alcanza también las fichas de grupo, reserva y UAB donde se usan estos componentes. No cambian el Back, los contratos ni la lógica de consulta.

## Verificación del 20 de diciembre de 2026

- En Front, `npm.cmd run build` terminó con salida 0. Se comprobaron 500 archivos sin variables CSS indefinidas. Angular emitió avisos de navegadores fuera de soporte y de CommonJS en `exceljs`.
- `git -c safe.directory=C:/SIPLE/siple-front diff --check` no detectó errores de espacios. Git avisó sobre la conversión de LF a CRLF. `git -c safe.directory=C:/SIPLE/siple-front status --short` mostró 21 archivos modificados y la nueva hoja compartida.
- Mediante `node` se compararon las plantillas con la copia anterior. Se conservaron las claves de columna, los componentes de celda, los datos y 28 enlaces de eventos en cada reporte. Se comprobó que ambas páginas cargan la misma hoja y que sus CSS locales no sobrescriben las celdas. La comparación es estática.

## Validación manual pendiente

Comparar el mismo grupo en Oferta, Grupos por materia y la ficha de grupo en ambos temas. Revisar filtros y foco al estrechar columnas. Probar varios profesores, fotos ausentes y mensajes largos de distintos tipos. Comprobar las fichas de reserva y UAB, el espacio de Horario y Cupos en Planeación y los distintivos de observación y deshabilitación.
