# Alta de grupos: especificación inicial

Estado: borrador para revisión funcional. Fecha: 2026-12-01.

**Advertencia de continuidad:** este documento se trasladó desde la sesión de Back. Contiene observaciones y propuestas que aún no están aprobadas, incluso en sus criterios de aceptación, y algunas propuestas han sido modificadas por las respuestas posteriores. Para el estado actualizado consultar [hallazgos, peticiones y avances](hallazgos-peticiones-y-avances.md), [las respuestas funcionales](respuestas-funcionales.md) y [las preguntas originales](contexto-y-preguntas.md). No implementar ni tratar las propuestas como decisiones del usuario hasta resolverlas.

## Objetivo y alcance

Capturar en una sola pantalla un grupo nuevo con las capacidades de edición ya existentes, reutilizando componentes y reglas. El flujo se podrá iniciar desde distintos lugares mediante un contexto común; en esta etapa solo se incorporará el botón en Grupos por materia, en el área indicada de Materias. No se implementarán todavía otros puntos de entrada.

El contexto de apertura contiene origen (MSSQL u ORACLE), período y materia opcional. Con una materia seleccionada se precarga; sin ella, se muestra el selector. La materia es obligatoria antes de guardar. Debe capturarse al menos una sesión con espacio; no se crea un grupo sin espacio. No se captura profesor en este flujo.

## Captura

- En una vista integrada, reunir materia, clave propuesta, idioma, tipo, liberable, cupos, planes, mensajes, selección de horarios, búsqueda de espacios, ocupación y sesiones seleccionadas.
- Cuando se elige materia se podrá proponer su cupo sugerido, sujeto a las reglas del perfil y a los espacios asignados. Ningún valor sugerido sustituye las validaciones finales.
- Administradores y enlaces pueden crear grupos en MSSQL y ORACLE. Los enlaces están sujetos a restricciones de fechas. El servidor debe comprobar permisos y vigencia al buscar y al guardar; la interfaz refleja el resultado.
- Administradores capturan cupos libremente dentro de las reglas de consistencia. Los cupos de enlaces son fijos según la capacidad del espacio. La definición exacta de cada campo se encuentra pendiente abajo.
- El grupo y su horario constituyen un borrador hasta completar el alta. Cancelar no crea ni modifica registros.
- Reutilizar editores, catálogos y reglas existentes de generales, cupos, planes y mensajes, y la plantilla y búsqueda de espacios. Extraer comportamiento compartido cuando actualmente exija un grupo persistido; evitar duplicar reglas o simular que existe un grupo ya guardado.

## Nomenclatura según SIPLE 1

La referencia es `Grupo.getGrupoHorarioBaseGrupo()` en `C:/SIPLE/Siple2/Clases/Grupos.cs`, alrededor de la línea 3458. Su entrada son las plantillas de las sesiones, no solamente la hora de inicio.

| Primeros dos caracteres de plantilla | Letra |
| --- | --- |
| 01 | A |
| 02 | B |
| 07 | C |
| 03 | D |
| 04 | E |
| 05 | F |
| 06 | G |
| 08 | H |
| 09 | I |
| 17 | J |
| 10 | K |
| 11 | L |
| 16 | M |
| 12 | N |
| 13 | O |
| 14 | P |
| 15 | Q |
| Otro valor | S |

Si el tipo de asistencia calculado es totalmente en línea, devuelve `LN`. La función original cuenta las letras de las sesiones que tienen plantilla: toma la más frecuente. En un empate da preferencia a la letra asociada al primer día de la semana; si ninguna aparece dos veces, usa la del primer día. El código no define un desempate inequívoco para todas las combinaciones de empates ni para varias sesiones del mismo primer día; se debe acordar una regla determinista antes de implementarla. La identificación de asistencia original está en `getTipoAsistenciaSegunAsignacion()` de la misma clase.

La clave se construye con la base de grupo de la materia y el sufijo del horario. Ejemplo: base `ESO1362` y letra `D` producen `ESO1362D`; si ya existe en el mismo origen y período, se prueban `ESO1362D2`, `ESO1362D3` y los siguientes hasta encontrar una clave libre. La asignación definitiva y la comprobación de unicidad deben protegerse contra creaciones simultáneas. La vista previa puede cambiar si otra operación ocupa la clave antes de guardar; el resultado debe informar la clave efectiva.

En SIPLE 1 el renombre se proponía después de guardar y tiene tratamientos adicionales de bases y excepciones; la regla anterior es la solicitada para el alta web. Queda por definir el tratamiento de bases vacías o terminadas en letra, y si habrá excepciones de nomenclatura por materia.

## Contrato y persistencia: requisitos

Se diseñará una operación de alta diferenciada de edición, con identidad de origen y período, materia obligatoria, datos del borrador, sesiones/espacios y clave de idempotencia. Debe devolver el grupo canónico y su clave efectiva, o errores y advertencias estructurados. El contrato concreto se definirá tras resolver los puntos pendientes; no se utilizará una revisión de grupo inexistente.

El servidor vuelve a verificar identidad de materia, elegibilidad del actor, fechas, cupos, espacios, horarios, disponibilidad y clave al confirmar. El resultado de una búsqueda previa no garantiza la disponibilidad al guardar. La concurrencia y los reintentos no deben crear dos grupos ni reemplazar uno existente. Se debe registrar la creación en auditoría y actualizar las vistas que corresponda.

MSSQL tiene una ruta agregada que inserta o actualiza; el alta necesita protegerse de la actualización accidental. La ruta agregada actual de ORACLE requiere un grupo existente: hay que diseñar y verificar una ruta de creación para ese origen y documentar los efectos parciales o inciertos de sus procedimientos. No se presupone atomicidad entre sistemas.

## Criterios de aceptación propuestos

1. Con período y materia seleccionados, el botón abre el formulario con la materia precargada; sin materia seleccionada abre el mismo formulario para elegirla. Sin período válido no inicia un alta guardable.
2. Cancelar no escribe. Guardar sin materia o sin una sesión con espacio se rechaza sin crear el grupo.
3. Un administrador y un enlace habilitado pueden crear en cada origen; un enlace fuera de la ventana permitida no puede guardar, aunque haya abierto antes el formulario.
4. Los cupos siguen la política de su perfil; al cambiar los espacios se recalculan los valores fijados para enlace. El servidor impide evadir esta regla.
5. Una sesión de plantilla `03` con base `ESO1362` propone `ESO1362D`; si existen esa clave y `ESO1362D2`, se asigna `ESO1362D3`. Dos altas concurrentes no reciben la misma clave ni sobrescriben otro grupo.
6. Los horarios, espacios, generales, planes y mensajes aceptados se recuperan al releer el grupo creado. Una ocupación que cambie antes de guardar se resuelve conforme a las reglas de disponibilidad y permisos vigentes, sin una asignación inadvertida.
7. La letra se prueba con todas las equivalencias de la tabla, mayoría, empates y modalidad en línea; se cubren también disponibilidad, permisos, ventana cerrada, colisiones, errores de persistencia y reintentos.
8. El flujo recibe contexto por una interfaz reutilizable; solo Grupos por materia lo invoca en esta etapa.

## Decisiones pendientes

- **Fechas de enlace:** identificar la configuración y la ventana exactas de alta. La edición de espacios usa `Configuracion.PeriodoCorriendo` y `EnlaceEditarEspacios`, pero no está demostrado que estas sean las reglas de creación. Confirmar también el alcance por departamento y si CSI participa.
- **Cupos fijos:** precisar cómo calcular general, máximo, primer ingreso, reingreso y complementario; cómo tratar varios espacios de distinta capacidad y espacios sin capacidad física. El ajuste actual en `EdicionEspacios.ts` usa la capacidad física mínima y modifica varios campos incluso para administradores: no se debe asumir que cumple la nueva regla de alta.
- **Empates y modalidad:** acordar un desempate determinista cuando SIPLE 1 no lo determina inequívocamente y cómo mapear las claves actuales de espacios virtuales a la excepción `LN`.
- **Clave y base:** definir comportamiento sin base de materia, con base terminada en letra, límites de longitud, excepciones y si el usuario puede editar la clave sugerida.
- **Planes, mensajes y campos iniciales:** definir sus valores por defecto, relaciones obligatorias y restricciones por rol/origen.
- **Reglas de ocupación:** confirmar si en el alta se permiten intercambio o empalme, y con qué perfiles y confirmaciones.
- **Experiencia de pantalla:** concretar la distribución adaptable y los estados de la cuadrícula sin suponer que todos los controles del editor actual son reutilizables sin adaptación.
