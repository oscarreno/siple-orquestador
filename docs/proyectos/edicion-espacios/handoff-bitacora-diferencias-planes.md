# Bitácora: diferencias de materias y planes

Fecha: 2 de diciembre de 2026.

La bitácora compara los estados completos registrados para `materiasPlanes` y presenta cada diferencia en una línea dentro de la misma entrada de bitácora, con sus valores antes y después alineados. Los planes que no existían se agrupan por materia y cupo. Conserva los registros de auditoría originales. Las relaciones repetidas se comparan sin asumir que cada programa tiene una sola materia; las parejas ambiguas se muestran como bajas y altas. Si los datos registrados son incompletos o tienen otro formato, no se infieren diferencias y se conserva la presentación original con un aviso.

Un programa ausente que aparece con cupo `-1` no se reporta como una nueva relación. Los cambios de cupo de programas ya registrados siguen mostrándose.

Cada materia referida se identifica una sola vez por entrada mediante su clave y nombre, consultado gradualmente en el catálogo del origen. Si no se obtiene el nombre, se conserva la clave. Las bajas se identifican como «Eliminada» y las reasignaciones de planes muestran sus materias anterior y nueva.

Validación en copia aislada del Front: `npx.cmd ng test --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/editar-grupo/bitacora/bitacora-materias-planes.spec.ts --progress=false`: 252 pruebas aprobadas. El archivo de entrada de pruebas y la configuración mencionados pertenecen a la copia de validación local.

`npx.cmd ng build --configuration production --progress=false`: compilación correcta, con advertencia de optimización por la dependencia CommonJS `exceljs`. Queda pendiente la revisión visual con una bitácora real en la aplicación.
