# Contrato propuesto para editar materias y planes

Fecha: 2026-11-25.

Estado: propuesta técnica en elaboración. Complementa la [especificación funcional](./materias-planes-spec.md). Los ejemplos describen la información necesaria para el contrato y no corresponden todavía a campos GraphQL implementados.

## Alcance

Preparar y guardar, en la edición de un grupo, las materias relacionadas y la asignación de cada plan a una materia con su cupo. La primera versión admite una materia por plan y debe conservar una identidad de relación que incluya programa y materia para permitir la excepción futura.

El mismo flujo debe funcionar con grupos Oracle y MSSQL. La interfaz seguirá el acceso de la pantalla de edición para administradores y enlaces. El servidor debe validar las autorizaciones aplicables al grupo en cada solicitud.

## Lectura y preparación

La lectura del editor necesita:

- La referencia del grupo y una revisión de su estado, incluidas materias y relaciones de planes.
- La materia principal y las adicionales con sus identificadores.
- Las relaciones persistidas con programa, materia y cupo, incluidos los valores `-1`.
- Los programas vigentes del mismo nivel. Se usa la consulta GraphQL `programas`; debe comprobarse la cobertura con el parámetro `minimoAlumnos` antes de elegirlo.
- Las áreas SP y CU de cada materia por programa obtenidas de `RCTMateria`, y la información de inscritos necesaria para validar la baja de una materia.

Para completar la lista, se conservan las relaciones leídas y se agregan renglones para los programas vigentes faltantes con cupo `-1`. El borrador debe distinguir los renglones derivados de los registros persistidos. Eliminar o sustituir una materia recalcula sus relaciones de acuerdo con el spec funcional, preservando los cambios manuales del usuario cuando las reglas no indiquen reemplazarlos.

La lectura debe conservar las filas existentes aunque un programa no aparezca en el catálogo vigente. Si el origen contiene varias relaciones para un mismo programa, debe mostrarlas sin pérdida y solicitar que el usuario resuelva el caso antes de guardar en la primera versión.

## Propuesta de comando

El comando representa el estado final deseado, acompañado de la revisión leída y una clave estable para el intento. Los nombres definitivos y el tipo de operación GraphQL se definirán al comprobar la persistencia en ambos orígenes.

```json
{
  "grupo": { "origen": "ORACLE", "periodo": "P2027", "clave": "EJEMPLO" },
  "revisionEsperada": "revision-leida",
  "claveSolicitud": "identificador-del-intento",
  "materiaPrincipal": "23858",
  "materias": ["23858", "14853"],
  "relaciones": [
    { "programa": "PCP2018", "materia": "23858", "cupo": 999 },
    { "programa": "LGC2016", "materia": "14853", "cupo": 999 },
    { "programa": "OTRO", "materia": "23858", "cupo": -1 }
  ]
}
```

El ejemplo usa `999` como representación existente de máximo, su aplicación por origen debe verificarse. Las áreas se calculan con los datos académicos vigentes; el cliente puede mostrarlas, pero el servidor debe comprobar las asignaciones obligatorias y los conflictos. El significado exacto de persistir una relación excluida frente a dejarla derivada se definirá tras comprobar las operaciones de cada origen.

La respuesta debe distinguir aplicación confirmada, conflicto de revisión, rechazo de validación y resultado parcial o pendiente. Una confirmación incluye el estado releído del grupo y su nueva revisión. Un resultado parcial identifica los cambios confirmados y pendientes con información suficiente para que el usuario pueda continuar. Los mensajes deben indicar la materia o el plan involucrado sin exponer datos de alumnos.

## Validaciones

- Existe exactamente una materia principal y pertenece al conjunto de materias. La materia de mayor ID restante pasa a ser principal cuando se elimina la principal.
- Cada relación apunta a una materia del grupo y cada programa aparece una sola vez en la primera versión. Se permiten cupos válidos existentes, incluido `-1`.
- Una baja de materia se contrasta con los alumnos inscritos antes de escribir, usando la validación real del Back. Debe identificarse y comprobarse esa validación en ambos orígenes.
- Para SP y CU, las asignaciones predeterminadas y los conflictos se calculan con las relaciones académicas del plan. El usuario resuelve los casos de dos materias obligatorias para el mismo plan.
- Se relee y compara la revisión inmediatamente antes de escribir. La clave de solicitud debe conservarse durante la recuperación del mismo intento.
- Los cambios de cupo vigentes en el editor y las operaciones de otras pestañas deben integrarse sin perder datos. Su combinación con la edición de materias requiere definir una ruta de persistencia verificable.

## Observaciones del código actual

- `Programas.construyePlanesCompartidos` combina relaciones del origen con relleno. Actualmente asigna `999` a algunas filas inferidas, usa `999` para programas faltantes de MSSQL y `-1` para Oracle. Recorre áreas de `RCTMateria` y usa la primera relación encontrada por programa. Este comportamiento debe revisarse para cumplir las reglas acordadas sin confundir datos guardados y derivados.
- `Programas.getProgramas` utiliza por defecto diez alumnos activos cuando se invoca directamente. El resolver GraphQL usa uno por defecto y un valor no positivo deja de filtrar la lista por alumnos activos. Debe verificarse con datos de catálogo qué parámetros satisfacen la definición de programas vigentes del usuario.
- El editor compara planes mediante materia y programa, pero la ruta V1 del Back restringe las actualizaciones a una por programa, con materia existente y cupo no negativo. Esta ruta no cubre el comando propuesto.
- MSSQL reconstruye `GrupoMateria` y `GrupoPlanCompartido` en el guardado completo. Es necesario confirmar la transacción, las restricciones y el manejo de inscritos.
- Oracle usa `SIPF1_ALTAGMAP22` para planes. La ruta atomizada actual comprueba el resultado de actualizaciones de cupo. El código revisado no demuestra cómo agregar o quitar materias, eliminar relaciones, sustituir materia o persistir una exclusión `-1`. Algunos procedimientos pueden confirmar internamente, por lo que se requiere comprobar sus efectos y mecanismos de recuperación antes de prometer atomicidad.

## Pruebas de aceptación y técnicas

1. Materia principal con planes SP, CU y AC, incluyendo filas persistidas con `-1` y programas faltantes derivados con `-1`.
2. Agregar una materia obligatoria y sustituir sus relaciones AC con cupo máximo. Resolver explícitamente la coincidencia de dos materias obligatorias.
3. Remover una materia añadida, reasignar sus planes y aplicar máximo. Rechazar la baja si hay inscritos.
4. Remover la principal y elegir automáticamente el ID mayor restante. Impedir eliminar la única materia.
5. Editar manualmente relaciones y cupos, guardar y releer, para ambos orígenes. Verificar también un grupo sin relaciones persistidas y uno con relaciones históricas no vigentes.
6. Mantener el borrador ante un conflicto de revisión o un rechazo. Comprobar repetición de la misma clave de solicitud y recuperación de una respuesta tardía.
7. Simular fallas antes de escribir, durante la persistencia y durante la relectura. Comprobar qué estados parciales pueden producir los procedimientos reales y presentar el resultado correspondiente.
8. Comprobar que una lectura con varias relaciones por programa no se trunque, aunque la primera versión requiera resolverlas antes de guardar.

## Investigación pendiente

- Localizar y comprobar el mecanismo que impide dar de baja una materia con alumnos inscritos.
- Identificar los procedimientos Oracle y sus efectos para altas, bajas, sustituciones, exclusiones y materia principal. Comprobar transacciones y relectura en un ambiente de prueba autorizado.
- Confirmar el significado de `999` y `-1`, y la representación de relaciones ausentes para cada origen.
- Verificar la cobertura de `programas`, las claves de plan y las relaciones SP/CU en `RCTMateria`. Definir el tratamiento de PAP.
- Definir el contrato GraphQL definitivo, la integración con el guardado conjunto y el tratamiento de resultados parciales con base en la evidencia anterior.
