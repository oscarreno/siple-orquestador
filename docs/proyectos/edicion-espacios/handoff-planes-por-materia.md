# Planes asociados a materias: entrega

Fecha: 2026-12-01.

En los resultados del buscador de materias, Front consulta los planes en segundo plano, en lotes de hasta 20 materias. Cada resultado muestra cantidades de planes activos e inactivos con el detalle de clave, nombre y semestre; si no tiene relaciones se indica expresamente. Un fallo permite reintentar la consulta sin bloquear la búsqueda.

Back expone la consulta autenticada `planesPorMateria`. Usa `RCTMateria`, `RCT` y `Programa` de MSSQL; el estatus se determina mediante `Programa.Estatus`, como en SIPLE1. Las variantes de calendario de un mismo programa se cuentan una vez y sus semestres se agrupan. Los datos incompletos se reportan como error y no como ausencia de planes.

Para desplegar, actualizar primero Back y después Front. No se realizó despliegue ni commit.

## Validación

- Back: `node pruebas/validate-planes-por-materia.cjs` y `node node_modules/typescript/bin/tsc --noEmit`: correctos en copia de trabajo.
- Front: `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json` y ESLint sobre el servicio y componentes modificados: correctos en copia de trabajo.
- Front: `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-planes/materias-planes-borrador.component.spec.ts --progress=false`: 226 pruebas correctas en copia de trabajo.
- Consulta real de solo lectura contra MSSQL: totales y semestres verificados; duración aproximada de 325 ms para el lote comprobado.
- `git diff --check` en Front y Back: sin errores de espacios. Back informó advertencias preexistentes de finales de línea en archivos ajenos a esta entrega.

Pendiente: comprobación visual en el entorno desplegado, en temas claro y oscuro y con teclado, una vez actualizados ambos servicios.

## Detalle de planes

El 2026-12-01 se sustituyó el tooltip por un diálogo que muestra clave, nombre y semestre en columnas. Los indicadores de activos e inactivos solo aparecen cuando su cantidad es mayor que cero; si no hay planes se conserva el mensaje correspondiente. El detalle usa datos ya cargados y no requiere otra consulta.

Validación en copia de trabajo de Front: `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json`, ESLint de los archivos TypeScript afectados y la misma suite de pruebas indicada arriba: correctos, 227 pruebas. Sigue pendiente la revisión visual en el entorno desplegado.

## Búsqueda y nivel educativo

El 2026-12-01 se añadieron columnas de departamento, créditos y nivel educativo a la búsqueda. Al agregar una materia con nivel diferente al de la principal seleccionada en el borrador, o cuando falta alguno de los niveles, se solicita confirmación. Se restituyó el tooltip con las claves de planes separadas por coma; al pulsar permanece disponible el detalle en tabla.

Validación en copia de Front: `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json`, ESLint sobre el componente y su prueba, y la suite de Front indicada arriba: correctos, 230 pruebas. No se efectuó revisión visual en el entorno desplegado ni commit.

El 2026-12-01 se agregó el filtro «Mismo Nivel Educativo», activado por defecto. Filtra los resultados ya cargados según la materia principal actual; al desactivarlo se muestran los demás niveles sin repetir la búsqueda. La confirmación de nivel distinto se conserva. En copia de Front pasaron `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json`, ESLint para componente y prueba, y la suite indicada arriba con 235 pruebas. Pendiente la comprobación visual en el entorno desplegado.

El 2026-12-01 se añadieron departamento, créditos y nivel educativo a la tabla de materias relacionadas. Se usan los datos originales o los de la materia recién agregada al borrador; si falta algún dato se muestra un guion. En copia de Front pasaron la compilación Angular indicada arriba, ESLint del componente y su prueba, y la suite indicada arriba con 239 pruebas. No se hizo despliegue ni commit; queda pendiente la comprobación visual desplegada.

El mismo día se alineó la tabla de materias del editor con la vista anterior: columnas de clave y nombre, distintivo de principal, encabezado y colores equivalentes, conservando los datos y acciones de edición. La compilación Angular, ESLint de la prueba y la suite anterior pasaron en copia de trabajo con 240 pruebas, incluyendo comprobaciones de estilos en tema claro y oscuro. La revisión visual en la aplicación desplegada sigue pendiente; no se hizo despliegue ni commit.

El 2026-12-01 se compactaron los renglones de planes compartidos y se aplicaron fondos por área en su columna. SP y AC conservan los colores de la vista anterior; CU y PAP tienen tonos diferenciados. En copia de Front pasaron la compilación Angular, ESLint de la prueba y la suite anterior con 241 pruebas, incluidas comprobaciones de colores en ambos temas y altura de renglón. Pendiente revisión visual desplegada; no se hizo despliegue ni commit.

Posteriormente se separaron la clave y el nombre del programa y se hizo ordenable cada columna, con orden inicial ascendente por programa. El orden es visual y no modifica el borrador. Por indicación del usuario, SC usa el mismo amarillo que AC. En copia de Front pasaron compilación Angular, ESLint del componente y su prueba, y la suite anterior con 242 pruebas; se verificó la alternancia de orden y que los controles de cupo conserven su funcionamiento. No se hizo despliegue ni commit.
