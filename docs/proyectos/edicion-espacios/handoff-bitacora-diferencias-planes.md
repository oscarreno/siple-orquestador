# Bitácora: diferencias de materias y planes

Fecha: 2 de diciembre de 2026.

La bitácora compara los estados completos registrados para `materiasPlanes` y presenta cada diferencia en una línea dentro de la misma entrada de bitácora, con sus valores antes y después alineados. Los planes que no existían se agrupan por materia y cupo. Conserva los registros de auditoría originales. Las relaciones repetidas se comparan sin asumir que cada programa tiene una sola materia; las parejas ambiguas se muestran como bajas y altas. Si los datos registrados son incompletos o tienen otro formato, no se infieren diferencias y se conserva la presentación original con un aviso.

Un programa ausente que aparece con cupo `-1` no se reporta como una nueva relación. Los cambios de cupo de programas ya registrados siguen mostrándose.

Cada materia referida se identifica una sola vez por entrada mediante su clave y nombre, consultado gradualmente en el catálogo del origen. Si no se obtiene el nombre, se conserva la clave. Las bajas se identifican como «Eliminada» y las reasignaciones de planes muestran sus materias anterior y nueva.

Validación en copia aislada del Front: `npx.cmd ng test --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/bitacora/bitacora-materias-planes.spec.ts --progress=false`: 252 pruebas aprobadas. El archivo de entrada de pruebas y la configuración mencionados pertenecen a la copia de validación local.

`npx.cmd ng build --configuration production --progress=false`: compilación correcta, con advertencia de optimización por la dependencia CommonJS `exceljs`. Queda pendiente la revisión visual con una bitácora real en la aplicación.

## Elementos sin cambios del 14 de diciembre de 2026

El visor compara las colecciones de «Antes» y «Después» y retira los elementos comunes en ambos lados, incluso si cambia su orden. Aplica a planes compartidos, sesiones y mensajes. Oculta la entrada cuando todos los elementos coinciden y mantiene los valores registrados bajo «Ver valor original». Si el registro está recortado, indica que la comparación no está disponible y deja el original en el desplegable.

`npm.cmd run build` compiló el Front oficial con estos cambios.

En la copia de integración pasaron 24 pruebas en Chrome con `ng test --watch=false --browsers=ChromeHeadlessSinGpu --karma-config=karma.alta.conf.js --main=src/app/testing/bitacora-elementos-test-main.ts --ts-config=tsconfig.bitacora-elementos-spec.json --include=src/app/components/editar-grupo/bitacora/bitacora-valor.component.spec.ts --include=src/app/components/editar-grupo/bitacora/bitacora-materias-planes.spec.ts --include=src/app/testing/bitacora-elementos-integracion.spec.ts --progress=false`. Las pruebas cubren mensajes agregados, planes reordenados, elementos repetidos, registros recortados y la vista conjunta de planes, mensajes y sesiones.

## Mayúsculas en los avisos para alumnos del 14 de diciembre de 2026

El convertidor HTML de la lectura del editor ponía en mayúsculas los encabezados de los avisos `POPUP` por defecto. La lectura de Oracle y la bitácora confirmaron la diferencia en un aviso ya guardado. Se desactivó esa opción y el guardado conserva el HTML original cuando el aviso sigue teniendo el mismo texto. Los avisos editados se guardan con el texto capturado.

En el Back oficial pasaron `.\node_modules\.bin\tsc.cmd --noEmit` y `node -r ts-node/register/transpile-only pruebas/<prueba>.ts` con `validate-grupo-cambios-v1`, `validate-auditoria-servidor`, `validate-guardarGrupo` y `validate-flujo-alta`. Las consultas institucionales fueron de solo lectura.

El visor de `materiasPlanes` coloca el nombre junto a la primera referencia de cada materia. Una alta muestra «Sin relación» en «Antes» y «Agregada» seguida de la clave y el nombre en «Después». La materia eliminada se identifica en «Antes». Pasaron 26 pruebas en Chrome con el comando de la sección «Elementos sin cambios», incluidos el caso reportado y una eliminación con traslado de planes.

## Avisos equivalentes del 15 de diciembre de 2026

El visor compara los avisos `POPUP` por su texto legible y las referencias a ligas e imágenes. Las diferencias en las etiquetas que envuelven el mismo texto dejan de aparecer como cambios. La bitácora almacenada conserva ambos valores originales.

Pasó `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` en Front. En integración pasaron 27 pruebas con `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/components/editar-grupo/bitacora/bitacora-valor.component.spec.ts --include=src/app/components/editar-grupo/bitacora/bitacora-materias-planes.spec.ts`.
