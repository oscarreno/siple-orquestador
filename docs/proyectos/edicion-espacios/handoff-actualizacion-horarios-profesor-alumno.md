# Actualización visual de grupos en horarios

Fecha: 2026-11-19. Estado: cambio local de Front; pendiente de despliegue y validación manual.

## Problema y corrección

En los horarios de grupos por profesor y de alumno se usa `tipo="espacio"` sin filtrar por un salón. Al recibir un grupo guardado, la cuadrícula trataba el salón vacío como un filtro literal: dejaba de considerar visible el grupo y no reconstruía sus columnas. La carga inicial y una reconstrucción simultánea podían además agregar celdas duplicadas.

La cuadrícula interpreta ahora el filtro vacío como todos los salones, tanto para visibilidad como para columnas afectadas. Se serializan la carga inicial, los cambios de entrada, los eventos y el resultado de la barra de acciones. Se conserva el filtro cuando se indica un salón concreto. Los paneles de detalle de profesor y alumno reciben el grupo confirmado; el horario del alumno también actualiza su lista y su caché local por origen, periodo y clave.

## Comprobaciones

- Front: `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` — correcto.
- Front: ESLint sobre los tres componentes y sus pruebas — correcto.
- Front: cinco pruebas focalizadas en Chrome Headless — correctas. Cubren reconstrucción sin filtro, filtro por salón, selección y actualización de detalle y caché.
- Front: `git diff --check` sobre los archivos modificados — correcto, con avisos de normalización LF/CRLF.

La suite general `ng test` falló al compilar por la ruta previa `zone.js/dist/zone-testing` y errores de tipos en pruebas y código ajenos. Para ejecutar la suite focalizada se utilizó temporalmente `src/app/testing/refresco-horarios-test-main.ts`, copiado desde `.work/refresco-horarios/test-main.ts`, y la configuración `.work/refresco-horarios/tsconfig.spec.json`; después se retiró el punto de entrada temporal de Front. El comando ejecutado fue:

```powershell
$env:CHROME_BIN = 'C:/Program Files/Google/Chrome/Application/chrome.exe'
node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadless --main=src/app/testing/refresco-horarios-test-main.ts --ts-config=C:/SIPLE/siple-orquestador/.work/refresco-horarios/tsconfig.spec.json --include=src/app/components/plantilla-horarios/plantilla-horarios.component.spec.ts --include=src/app/modules/profesores/pages/grupos-profesor/grupos-profesor.component.spec.ts --include=src/app/modules/alumnos/pages/informacion-alumnos/horario/horario-alumno.component.spec.ts --progress=false
```

Las pruebas usan componentes y datos simulados. Queda pendiente guardar un grupo desde cada pantalla en un ambiente de prueba y comprobar cuadrícula, detalle y selección en el navegador; no se realizó ese recorrido ni se desplegó el cambio.
