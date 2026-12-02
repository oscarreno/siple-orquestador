# Desplegable de materias y captura de cupos

Fecha: 2026-12-01.

En el editor de materias y planes, los resultados de búsqueda aparecen en un desplegable con el botón «Agregar» a la izquierda de cada materia. Se puede cerrar con el botón de cierre o la tecla Escape. El desplegable usa colores del tema y limita su altura con desplazamiento.

El cupo máximo se presenta como `MAX` y conserva internamente el valor `999`. Los ajustes manuales aceptan enteros entre `-1` y `24`; las flechas respetan esos límites y, desde `MAX`, pasan a `24`. Los valores existentes superiores a `24` se conservan hasta que el usuario los modifique. Los botones existentes para aplicar `MAX` o cero siguen disponibles.

Validación en copia aislada de Front: `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-planes/materias-planes-borrador.component.spec.ts --progress=false` pasó 223 pruebas. Incluyen orden del botón, cierre con Escape, posición y colores calculados en temas claro y oscuro, entrada directa, flechas, límites y conservación de valores existentes. También pasaron `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json` y ESLint del componente y su prueba. No se realizó una inspección visual del diálogo integrado ni una prueba con el servidor desplegado.
