# Evaluación de aceptación: materias y planes

Fecha: 2026-11-30. Estado: implementación incompleta; no aprobar como terminada. Esta evaluación complementa la [especificación](./materias-planes-spec.md), el [contrato](./materias-planes-contrato-propuesto.md) y la evidencia detallada del [handoff](./handoff-materias-planes-primera-implementacion.md).

Las pruebas reales de GraphQL indicadas usan permisos y autenticación simulados. Las pruebas de interfaz usan servicios simulados; no equivalen al recorrido integrado con la sesión y el servidor desplegados.

| Criterio del spec | Evidencia disponible | Pendiente o límite |
| --- | --- | --- |
| 1. Ejemplo SP | Reglas de borrador y alta Oracle/MSSQL con una materia obligatoria. | No se verificó el ejemplo completo desde la pantalla con sesión real. |
| 2. Varios planes y nivel | Reglas del borrador y consulta por nivel; área CU probada en Oracle. | No está demostrada la cobertura de todos los programas vigentes sin alumnos activos. |
| 3. Evitar materia duplicada | Prueba de reglas de borrador. | Falta recorrido integrado completo. |
| 4. Una principal | Validaciones del borrador y servidor; cambio real en MSSQL. | No se ha logrado designar otra principal en Oracle conservando ambas materias. |
| 5. Borrador y recarga | Pruebas de estado y mutaciones reales separadas en ambos orígenes. | Falta recorrido integrado de pantalla y guardado conjunto Oracle. |
| 6. Resultado parcial | Pruebas simuladas del coordinador y SQL MSSQL con fallo del segundo paso. | Falta comprobar el conjunto real con interrupciones y permisos reales. |
| 7. Cupos e inscritos | Pruebas de componentes, validación de inscritos y escritura real de cupos. | Falta comprobar todas las acciones desde la pantalla integrada. |
| 8. Duplicados de origen | Lectura MSSQL real sin truncar y pruebas de resolución explícita. | Falta verificar la resolución y escritura de datos duplicados reales. |
| 9. Retirar añadida e inscritos | Pruebas de reglas, baja real y validación transaccional MSSQL con inscripción sintética. | Falta comprobar la carrera de inscripción mediante conexiones reales concurrentes. |
| 10. Conflicto SP/CU | Pruebas de elección explícita en borrador, editor y servidor. | Falta recorrido integrado completo. |
| 11. Ausentes con `-1` | Pruebas del adaptador y lectura MSSQL real sin relaciones. | Falta verificar desde la pantalla la cobertura de programas vigentes. |
| 12. Retirar principal e ID mayor | Pruebas de borrador y transacciones revertidas en MSSQL y Oracle. | No está demostrado para todos los casos institucionales Oracle ni desde la interfaz. |
| 13. CU y AC | Mutación real Oracle para CU; reasignación AC MSSQL en transacción revertida. | Las áreas Oracle ambiguas se muestran sin identificar; falta recorrido integrado. |
| 14. Exclusiones y relleno | Pruebas de lectura y borrador; las relaciones persistidas y derivadas se distinguen. | En Oracle el procedimiento elimina la relación con cupo negativo; verificar la experiencia integrada y la cobertura de vigencia. |

Además, la regla de agregar materias no está completa en Oracle: el mecanismo disponible no conserva una materia sin ninguna relación activa con programas. El preflight rechaza ese caso para evitar un guardado parcial. No se ha encontrado una operación institucional que cambie la principal conservando ambas materias. Tampoco se ha ejecutado el guardado agregado Oracle completo con los grupos de prueba, porque el procedimiento confirma internamente y la cuenta no permite verificar todas las características que elimina.

La lectura incluye las obligaciones de programas históricos que ya aparecen en el grupo aunque no estén en `programas`; la reasignación automática las usa sin recibir su nivel de estudios. Por ello no está garantizada la exclusión automática de un programa histórico de otro nivel. La consulta de solo lectura `node .work/materias-planes/lectura/analizar-nivel-programas-oracle.cjs` encontró que las relaciones del grupo autorizado consultado son del mismo nivel; no descarta otros casos. `node .work/materias-planes/lectura/analizar-nuevos-grupos-oracle.cjs` contó 12 relaciones fuera del catálogo activo en cada grupo autorizado. Está pendiente precisar si los históricos del mismo nivel deben reasignarse automáticamente o conservarse hasta una elección explícita.

Las pruebas de pérdida de respuesta en ambos orígenes ejercitaron resolvers y bases reales mediante un servidor HTTP local; no usaron el servidor desplegado. Antes de cerrar la entrega siguen pendientes la validación visual e integrada, los permisos reales, los casos Oracle indicados y la definición o comprobación de vigencia y tratamiento de PAP recogidos en el spec.
