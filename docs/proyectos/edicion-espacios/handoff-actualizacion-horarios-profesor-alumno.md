# Actualización visual de grupos en horarios

## Menú de la plantilla de horarios, 16 de diciembre de 2026

En Grupos por Semestre, el perfil Enlace veía la barra superior porque la plantilla solo consultaba `ocultarAcciones`. Ahora `PlantillaHorariosComponent` crea `app-barra-acciones` únicamente cuando `UsuariosService.getUsuarioConectado()` confirma el rol `Administrador`. La barra, el contador de selección y los atajos permanecen ausentes si el perfil está pendiente, falta o falla su consulta. Se respetan `soloLectura` y `ocultarAcciones`.

La regla se aplica a todos los usos de la plantilla. Se conservan la selección de grupos, los botones inferiores y la barra independiente de Grupos por Plan. Los [permisos por período y origen](../administracion-sistema/permisos-creacion-edicion-grupos.md) siguen vigentes. El cambio se limita al Front.

### Verificación local

En `siple-front` pasaron la compilación de Angular, ESLint y la revisión de espacios en blanco.

```powershell
node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit
node node_modules/eslint/bin/eslint.js src/app/components/plantilla-horarios/plantilla-horarios.component.ts src/app/components/plantilla-horarios/plantilla-horarios.component.html src/app/components/plantilla-horarios/plantilla-horarios.component.spec.ts src/app/components/alta-grupo/alta-grupo.component.spec.ts
git diff --check -- src/app/components/plantilla-horarios src/app/components/alta-grupo/alta-grupo.component.spec.ts
```

En Chrome Headless pasaron 40 de 40 pruebas de plantilla y alta con servicios simulados. Se verificaron Enlace y DSE con permisos individuales habilitados, sesión ausente, error al consultar el perfil, espera del rol, visualización para Administrador y ocultación explícita. Se usó un arranque temporal de Karma con `zone.js/testing` y las dos suites indicadas. Se retiró la entrada temporal de Front al terminar.

```powershell
$env:CHROME_BIN = 'C:/Program Files/Google/Chrome/Application/chrome.exe'
node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadless --main=src/app/testing/menu-horarios-test-main.ts --ts-config=C:/SIPLE/siple-orquestador/.work/menu-horarios/tsconfig.spec.json --include=src/app/components/plantilla-horarios/plantilla-horarios.component.spec.ts --include=src/app/components/alta-grupo/alta-grupo.component.spec.ts --progress=false
```

Pendiente de validación con sesiones reales en Grupos por Semestre tras el despliegue. Seleccionar un grupo como Enlace y comprobar que se ve el horario sin la barra superior. Repetir como Administrador y confirmar que aparece el menú.

## Actualización de horarios de profesor y alumno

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
