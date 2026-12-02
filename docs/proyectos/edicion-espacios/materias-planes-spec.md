# Especificación de materias y planes de un grupo

Fecha: 2026-11-23.

Estado: propuesta funcional en elaboración. Las reglas indicadas como acordadas proceden de las instrucciones del usuario. Las decisiones pendientes requieren definición antes de cerrar el contrato técnico.

## Objetivo

Permitir que, desde la sección Planes de la edición de un grupo, se administren sus materias y la materia con la que se relaciona cada programa o plan de estudios. Las modificaciones se preparan en el editor y se aplican mediante el guardado del grupo.

## Contexto y términos

- **Materia principal**. La materia principal del grupo. Debe existir exactamente una.
- **Materia añadida**. Otra materia relacionada con el mismo grupo, para ofrecer contenidos equivalentes bajo distintos nombres.
- **Plan**. Programa o plan de estudios al que se asigna una de las materias del grupo. Esta especificación utiliza la clave de programa usada por el sistema para identificarlo. Está pendiente confirmar si siempre identifica una versión única del plan.
- **SP y CU**. Áreas de materias obligatorias. Ambas determinan la asignación prioritaria del plan a la materia.
- **AC**. Área complementaria. Una materia obligatoria puede ofrecerse como AC a un plan que no la tenga como SP o CU.
- **PAP**. Área de proyectos. Su tratamiento en esta funcionalidad queda pendiente.

`RCTMateria` relaciona materias con planes y áreas. La pertenencia de una materia a SP o CU es la base para proponer sus planes asociados.

## Reglas acordadas

1. Un grupo tiene exactamente una materia principal y puede tener cero o varias materias añadidas.
2. El usuario puede agregar una o varias materias y remover materias de la lista del grupo.
3. Por defecto, el grupo contempla todos los programas activos de su mismo nivel de estudios. Si un programa no tiene una relación registrada, se muestra con cupo `-1`.
4. Para la materia principal, los planes que la cursan en SP o CU se relacionan con ella en su área correspondiente. Los demás planes activos del mismo nivel se relacionan con ella en AC.
5. Al añadir una materia, se relacionan por defecto con ella todos los planes del mismo nivel que la tengan en SP o CU, con cupo máximo. Si alguno estaba relacionado con otra materia en AC, la nueva relación sustituye a la anterior. Si el plan tiene más de una de las materias del grupo en SP o CU, se solicita la elección del usuario.
6. En el alcance inicial, cada plan se relaciona con una sola materia del grupo. La representación y el contrato deberán poder evolucionar para admitir excepcionalmente varias relaciones entre un plan y las materias del mismo grupo, sin depender de que la clave del plan sea la identidad única permanente de una relación. Esta excepción queda fuera de la funcionalidad inicial.
7. El usuario puede editar las relaciones y los cupos de los planes. Un cupo de `-1` indica exclusión.
8. Al remover una materia añadida, sus planes se reasignan a la materia principal en el área correspondiente y con cupo máximo.
9. La materia principal se puede remover si hay otra materia que pueda quedar como principal. La materia restante con el ID mayor pasa a ser principal. Los planes se rellenan con AC según corresponda.
10. Si dos materias relacionadas son obligatorias en SP o CU de un mismo plan, la interfaz informa del conflicto y solicita al usuario que elija la materia para ese plan.
11. El Back ya prohíbe quitar una materia cuando tiene alumnos inscritos. Esta restricción se conserva y debe verificarse en el nuevo flujo.
12. Administradores y enlaces pueden utilizar la funcionalidad. El acceso se controla desde la pantalla de edición existente.
13. Las relaciones existentes con cupo `-1` se muestran. Los programas vigentes faltantes se completan en la lista con cupo `-1`. La fuente de programas vigentes es la consulta GraphQL `programas`.

## Ejemplo acordado

El grupo tiene como materia principal **23858 Estrategias de Comunicación en Redes Sociales**, SP de PCP2018. Antes de agregar otra materia, PCP2018 se relaciona con 23858 en SP y LGC2016 se relaciona con 23858 en AC.

El usuario agrega **14853 Gestión de Redes Sociales**, SP de LGC2016. El resultado propuesto es:

| Plan | Materia | Área |
| --- | --- | --- |
| PCP2018 | 23858 Estrategias de Comunicación en Redes Sociales | SP |
| LGC2016 | 14853 Gestión de Redes Sociales | SP |

Si otros planes activos del mismo nivel tienen 14853 en SP, también se propone relacionarlos con ella. Las relaciones anteriores de esos planes se sustituyen dentro de la propuesta.

## Comportamiento de la sección

- Mostrar las materias del grupo e identificar de forma explícita la principal.
- Permitir buscar y seleccionar materias para agregarlas, evitando duplicados.
- Permitir remover materias, asignar una principal y aplicar las reglas de reasignación de planes.
- Mostrar para cada relación su plan, materia, área y los datos de cupo e inscritos que ya presenta la sección.
- Al agregar una materia, reflejar en la propuesta las relaciones SP o CU resultantes y sus sustituciones. El usuario debe poder identificar los cambios antes de guardar.
- Conservar las modificaciones como borrador hasta que se confirme el guardado del grupo. Si falla o se rechaza, conservar el borrador y presentar el resultado real.
- Si el grupo no tiene relaciones de planes registradas, mostrar los programas que correspondan con cupo `-1` para que puedan editarse.

## Criterios de aceptación iniciales

1. Al agregar 14853 al ejemplo, la propuesta muestra LGC2016 con 14853 en SP y PCP2018 con 23858 en SP.
2. Si una materia añadida es SP o CU de varios planes activos del nivel, cada uno queda propuesto con esa materia y cupo máximo. Un plan de otro nivel queda fuera de esa asignación predeterminada.
3. Agregar una materia ya presente no crea otra entrada.
4. Tras cualquier edición válida queda una sola materia principal.
5. Antes de guardar, los cambios solo afectan al borrador. La recarga posterior a un guardado confirmado muestra las relaciones persistidas.
6. Si la persistencia falla o solo se confirma parcialmente, la interfaz informa el resultado y permite identificar qué quedó pendiente. No presenta el conjunto como guardado sin comprobarlo.
7. La pantalla conserva los cupos, inscritos y acciones de cupo existentes de acuerdo con las decisiones pendientes.
8. La implementación inicial rechaza o evita dos relaciones simultáneas del mismo plan con materias distintas del grupo. Los datos preexistentes que ya tengan esa forma requieren una estrategia explícita, sin descartarlos silenciosamente.
9. Al remover una materia añadida, sus planes se reasignan a la principal con cupo máximo y el área que corresponda. La operación se rechaza si la materia tiene alumnos inscritos.
10. Si una materia nueva y otra relacionada son obligatorias en SP o CU del mismo plan, se informa al usuario y se solicita su elección antes de guardar.
11. Un programa sin relación registrada se muestra con cupo `-1`. El usuario puede editar el cupo y las relaciones desde la sección.
12. Si se remueve la principal y existen otras materias, la restante con ID mayor pasa a ser principal y se completan las relaciones AC correspondientes.
13. Un plan que tiene la materia en CU conserva CU como área obligatoria. Un plan que no la tiene en SP ni CU se relaciona en AC conforme a las reglas acordadas.
14. Los registros existentes con cupo `-1` se conservan visibles. Los programas vigentes ausentes del origen aparecen con cupo `-1`.

## Evidencia del sistema actual

- `editar-planes.component` muestra materias relacionadas y planes compartidos, y permite modificar cupos. Su plantilla muestra un estado especial cuando no hay planes.
- El modelo de grupo expone `materia`, `materiasAdicionales` y `planesCompartidos`. Cada relación de plan incluye programa, materia y cupo, además de datos de área.
- La escritura de MSSQL en `Grupos.ts` reconstruye `GrupoMateria` y `GrupoPlanCompartido` cuando corresponde. Es necesario verificar su alcance transaccional y los efectos sobre datos existentes para este flujo.
- La ruta atomizada V1 de planes de Oracle admite actualizaciones de cupo de relaciones existentes. Las altas, bajas y sustituciones de materia requieren investigar y definir su mecanismo de persistencia y verificación.
- En el editor hay una función que construye la clave de persistencia de un plan. La revisión técnica deberá comprobar todas las suposiciones de unicidad por programa y mantener la identidad programa–materia preparada para la excepción futura.
- La consulta GraphQL `programas(nivelEducativo, minimoAlumnos)` recibe el nivel educativo. El resolver usa por defecto un mínimo de un alumno activo. La integración debe comprobar los parámetros y la cobertura de programas vigentes requeridos.
- La lectura actual de planes compartidos rellena algunos programas con `999`, incluido el relleno general en MSSQL. La regla acordada de mostrar los faltantes con `-1` requiere ajustar esa lectura o distinguir sus filas derivadas.

Estas observaciones describen el código revisado, no garantizan que las operaciones requeridas estén disponibles en todos los ambientes.

## Decisiones pendientes

1. **Única materia.** La regla exige una principal. Si se intenta remover la única materia, el editor debe impedir que el grupo quede sin materia principal.
2. **Área PAP.** Definir cómo se trata un plan que tiene la materia en PAP y no en SP o CU.
3. **Datos y catálogo.** Comprobar las claves, los parámetros de `programas` y la conservación de cupos y exclusiones existentes. Distinguir los registros del origen de los renglones completados con `-1`.
4. **Persistencia y concurrencia.** Investigar altas, sustituciones y bajas en Oracle y MSSQL, operaciones disponibles, lectura posterior, control de revisión, idempotencia y resultados parciales. No asumir atomicidad entre sistemas o procedimientos sin comprobarla.
5. **Excepción futura.** Definir posteriormente cómo se autoriza y presenta más de una materia para el mismo plan, sus cupos y sus efectos sobre alumnos. La primera entrega no ofrece esta opción.

## Siguiente etapa de especificación

Resolver las decisiones funcionales y comprobar los catálogos y procedimientos disponibles para ambos orígenes. El [contrato técnico propuesto](./materias-planes-contrato-propuesto.md) contiene un ejemplo de solicitud, validaciones y pruebas. La implementación comienza cuando el alcance y el contrato estén aprobados.
