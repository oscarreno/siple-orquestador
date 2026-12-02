# Antecedentes de materias compartidas

Fecha: 2026-12-01.

La edición muestra materias que aparecen junto con la materia principal en grupos registrados en Oracle. La búsqueda es simétrica y agrupa los periodos por materia; excluye del selector las materias ya incluidas en el borrador. Las sugerencias se verifican contra el catálogo del origen del grupo y el botón de agregar reutiliza la confirmación de nivel existente. Al cambiar la principal se actualiza la consulta y se descartan respuestas tardías.

Los tres periodos más recientes se muestran en la fila; los demás se resumen como «y N más» con un tooltip que contiene todos los periodos. Si la consulta falla se permite reintentar.

Back incorpora `historialMateriasCompartidas`, protegido por el permiso y alcance de edición del grupo. Consulta solamente Oracle para los antecedentes y consulta el catálogo del origen de edición para validar las materias. La consulta refleja los grupos y relaciones que aún existen en Oracle; no reconstruye relaciones que hayan sido eliminadas. Desplegar Back antes de Front.

## Validación

- Back, copia aislada: `node node_modules/typescript/bin/tsc --noEmit` y `node pruebas/validate-historial-materias.cjs`, correctos.
- Consulta de solo lectura: `node .work/planes-materia/probar-historial-real.cjs` encontró el antecedente esperado en Oracle y verificó la materia en ambos catálogos; aproximadamente 522 ms para Oracle y 499 ms para MSSQL en ese caso.
- Front, copia aislada: `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json`, ESLint sobre los archivos modificados y `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/editar-planes/materias-planes-borrador.component.spec.ts --progress=false`: correctos, 233 pruebas.
- Pendiente revisión visual en el entorno desplegado. No se efectuó despliegue ni commit.

## Exclusión de grupos especiales

El 2026-12-01 se excluyeron de la consulta Oracle los grupos con clave `REVALI` o `VIEJO`, antes de agrupar materias y periodos. Se normalizan espacios y mayúsculas; las coincidencias en otros grupos se conservan.

Validación en copia de Back: `node node_modules/typescript/bin/tsc --noEmit` y `node pruebas/validate-historial-materias.cjs`, correctos. `node .work/planes-materia/verificar-exclusion-historial.cjs` ejecutó una consulta de solo lectura en Oracle con casos simulados de claves excluidas y válidas; `node .work/planes-materia/probar-historial-real.cjs` verificó que una compartición válida sigue apareciendo para ambos orígenes de edición. No se efectuó despliegue ni commit.

El 2026-12-01 se agregó `INTERC` a las claves excluidas. Se verificó con `node pruebas/validate-historial-materias.cjs`, la consulta simulada de solo lectura `node .work/planes-materia/verificar-exclusion-historial.cjs` y la consulta de antecedentes reales `node .work/planes-materia/probar-historial-real.cjs`; todas correctas. No se hizo despliegue ni commit.

## Materias existentes fuera del catálogo

El 2026-12-01 se diagnosticó un grupo Oracle con dos materias relacionadas ausentes de la vista y del catálogo local. La lectura sustituía ambas por la misma materia de clave `0`, por lo que el editor rechazaba el borrador. La lectura de materias adicionales recupera ahora los datos de `S_MATERIA` cuando falta la entrada en el catálogo; si tampoco existen allí conserva el identificador con un nombre informativo. Las relaciones originales se conservan.

La sección de antecedentes dejó de mencionar la fuente y se oculta cuando no hay sugerencias; un error de consulta sigue ofreciendo reintento.

Validación en copias de trabajo: `node node_modules/typescript/bin/tsc --noEmit`, `node pruebas/validate-materia-adicional-historica.cjs`, compilación Angular, ESLint de la prueba del componente y la suite Angular documentada arriba (235 pruebas), correctos. La consulta de solo lectura `node .work/planes-materia/verificar-grupo-materias.cjs` recuperó las dos materias reales y creó el borrador conservando las relaciones persistidas. No se guardó el grupo real ni se hizo despliegue o commit.

## Lista desplegable de antecedentes

El 2026-12-01 la sección pasó a ser desplegable, con altura de tres renglones y desplazamiento. Se añadieron departamento, créditos y nivel educativo junto con los indicadores de planes y el detalle ya utilizado en la búsqueda. Los planes se consultan al abrir la lista, por lotes, y sus errores permiten reintento; al cambiar las materias seleccionadas se actualizan las sugerencias.

En copia de Front pasaron `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json`, ESLint del componente y su prueba, y la suite Angular documentada arriba con 238 pruebas. Queda pendiente la revisión visual en el entorno desplegado. No se hizo despliegue ni commit.
