# SIPLE Orquestador

Este repositorio coordina el trabajo que atraviesa los proyectos SIPLE. El código de la aplicación vive en los repositorios separados de Front y Back; aquí se mantienen los contratos compartidos, las especificaciones, los planes y los handoffs entre equipos.

También integra como fuente de conocimiento a **SIPLE 1** (SIPLE legacy o SIPLE viejo), la aplicación de escritorio C# ubicada en `C:\SIPLE\Siple2`. Su nombre de solución es `SIPLE2.sln`; para evitar confusiones, en esta documentación SIPLE 1 designa al sistema anterior y SIPLE nuevo al conjunto Front/Back. Se analizarán y adaptarán al sistema nuevo únicamente las funcionalidades que se seleccionen, en una secuencia acordada; no se presupone una migración completa ni una copia literal de pantallas o código.

**SIPLE 1 es exclusivamente una referencia de lectura:** no se modificará ningún archivo ni recurso de ese proyecto. Se puede estudiar su código y adaptar partes seleccionadas en el proyecto nuevo; los cambios se realizan fuera de SIPLE 1.

El [plan de modernización selectiva](docs/proyectos/modernizacion-siple-1/plan-de-trabajo.md) define cómo inventariar, comparar, priorizar y entregar cada función. El [inventario inicial](docs/proyectos/modernizacion-siple-1/inventario-inicial.md) registra la evidencia disponible y los cruces pendientes.

## Organización

SIPLE Web utiliza PrimeNG para los controles y las confirmaciones. Al descartar una captura, el diálogo conserva los datos si el usuario vuelve y enfoca inicialmente la opción que los conserva.

- `docs/contratos/`: contratos compartidos de API, permisos y políticas.
- `docs/cambioGrupos/`: historial de fases y decisiones del trabajo de cambios de grupos.
- `docs/proyectos/<proyecto>/`: documentación vigente por proyecto. Por ejemplo, [edición de espacios](docs/proyectos/edicion-espacios/README.md).
- [Administración del sistema](docs/proyectos/administracion-sistema/plan-inicial.md): nueva sección para administradores y primera pantalla de configuración.
- `docs/plantillas.md`: plantillas disponibles para documentar el trabajo.
- `plan-de-trabajo-guardar-grupo-segmentado.md` y `orquestador-guardar-por-partes.md`: plan e implementación coordinada para el guardado segmentado de grupos.

## Flujo de trabajo

1. Acordar aquí los requisitos, contratos y decisiones que afectan a más de un repositorio.
2. Cuando el origen sea SIPLE 1, estudiar su comportamiento y compararlo con Front y Back antes de decidir si se adapta, conserva, descarta o requiere investigación.
3. Implementar los cambios seleccionados en Front y Back, manteniendo sus responsabilidades y versiones del contrato alineadas.
4. Registrar en la documentación del proyecto las decisiones, los comandos ejecutados, sus resultados y las validaciones que queden pendientes.

## Cómo continuar entre Jensen y Codex

Este flujo aplica solo a SIPLE. Los repositorios oficiales son `oscarreno/siple-orquestador`, `oscarreno/siple-front` (sin año ni sufijo) y `oscarreno/siple-backTS`. Jensen consulta y trabaja únicamente en esos tres. Si falta una fuente, lo indica antes de buscar en otro lugar.

- **Punto de partida.** Oscar puede continuar por voz o texto con Jensen, o escribirle al agente de Codex en el hilo de Orquestador. No necesita mantener dos conversaciones en paralelo. Basta con indicar el tema, por ejemplo: «Sigamos con SIPLE, alta de grupos».
- **Contexto compartido.** Orquestador es la referencia común: revisar primero la documentación vigente del tema en `docs/proyectos/`. Si el avance solo está en un chat o en una copia local, usar un relevo breve. No se presupone acceso al otro hilo ni a los cambios que aún no están en GitHub.
- **Relevo en ambos sentidos.** Al cambiar de un lugar a otro, pasar el objetivo, lo ya decidido, lo pendiente, el siguiente paso y las pruebas realmente ejecutadas. Incluir rama o commit solo si ayuda a ubicar el trabajo. No hace falta crear un commit solo para pasar una nota.
- **Quién hace qué.** Jensen puede retomar el descubrimiento, ordenar preguntas y coordinar decisiones entre Front y Back. Si el siguiente paso exige el entorno local, Codex continúa ahí con el relevo y devuelve los resultados. Cuando se cierre una decisión que afecte a ambos repositorios, actualizar la documentación del tema en Orquestador.
- **No adelantarse.** Separar decisiones aprobadas, propuestas, hallazgos y preguntas pendientes. No asumir reglas ni pasar de descubrimiento a implementación sin confirmar el alcance. Distinguir lo probado de lo pendiente y verificar el entorno antes de cualquier prueba con datos.

## Validación

Este repositorio no contiene una aplicación ni una suite de pruebas propia. Para cambios de documentación, revisar enlaces y ejecutar:

```powershell
git diff --check
git status --short
rg --files -g '*.md'
```

Las validaciones de código deben ejecutarse en los repositorios Front o Back correspondientes y documentarse en el handoff del proyecto.
