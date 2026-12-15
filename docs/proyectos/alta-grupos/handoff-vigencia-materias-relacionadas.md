# Selección de materias relacionadas por Enlaces

El editor que comparten el alta y la edición muestra a los Enlaces las materias compartidas anteriormente. La columna **Vigente** muestra el estado de la materia en el catálogo curricular de Oracle. Al pulsar **Agregar** en una materia no vigente, la fila indica el motivo. El filtro de departamento del alta conserva su alcance. Los administradores conservan la búsqueda y pueden agregar materias no vigentes.

El Back valida las materias nuevas antes de guardar. En edición toma los antecedentes de la materia principal del grupo persistido y permite conservar las materias que ya estaban relacionadas. En alta comprueba la vigencia de la materia principal y que las adicionales sean vigentes y se hayan compartido con ella. La búsqueda del editor tiene control de rol en GraphQL. Los selectores de catálogo de otras pantallas conservan su acceso.

## Validación del 14 de diciembre de 2026

- La consulta de la materia de la captura devolvió cinco antecedentes, tres vigentes, con la misma clasificación para ambos orígenes.
- Se verificaron el catálogo, la lectura de vigencia y los rechazos por falta de historial o por vigencia con `node pruebas/validate-historial-materias.cjs`.
- Se verificó el flujo de guardado con `node -r ts-node/register/transpile-only pruebas/validate-flujo-alta.ts`.
- El Back compiló con `node ./node_modules/typescript/bin/tsc --noEmit --incremental false` y el Front con `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit`.
- En una copia temporal del Front, `node ./node_modules/@angular/cli/bin/ng.js test --watch=false --browsers=ChromeHeadless --include=src/app/components/editar-grupo/editar-planes/materias-planes-borrador.component.spec.ts` aprobó 35 pruebas. La copia aisló el arranque de Zone.js y la configuración de tipos de las pruebas ajenas al editor, que impiden ejecutar ese comando directamente en el repositorio.
