# Aviso al abrir la edición de un grupo

Fecha: 2026-11-30.

El botón de edición del componente de origen muestra un reloj mientras se comprueban los permisos y se consulta el grupo. Cuando el componente está en un renglón de tabla, el renglón se atenúa y queda inactivo durante la carga; recupera sus atributos anteriores al abrir el diálogo, ante un error o al destruirse el componente. El botón también evita clics repetidos. Fuera de un renglón de tabla se mantiene la indicación en el botón.

Validación: `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json` terminó correctamente en la copia aislada de Front con los archivos modificados. La suite ejecutada con `node node_modules/@angular/cli/bin/ng.js test mirage --watch=false --browsers=ChromeHeadlessSinGpu --main=src/app/testing/edicion-espacios-test-main.ts --ts-config=tsconfig.edicion-espacios-spec.json --include=src/app/components/table/origen/origen.component.spec.ts --progress=false` pasó 219 pruebas, incluida la presencia del reloj y el bloqueo temporal del renglón hasta abrir o fallar; ESLint pasó sobre el componente y la prueba. Los servicios se simularon. Queda pendiente una comprobación visual en la aplicación integrada.
