# SIPLE 1: inventario inicial

**Corte:** 2026-11-06. **Estado:** exploración estática inicial; no es un inventario exhaustivo ni una evaluación de equivalencia funcional.

## Referencias y límites

SIPLE 1, también llamado SIPLE legacy o SIPLE viejo, corresponde a `C:\SIPLE\Siple2`. Aunque su solución se llama `SIPLE2.sln`, en este proyecto se usa SIPLE 1 para distinguirlo del sistema nuevo. La aplicación es de escritorio C# y Windows Forms: `SIPLE2.csproj` declara `WinExe` y `Program.cs` inicia `FPrincipal` tras el acceso. El código contiene dependencias de interfaz y acceso a datos, incluida una referencia a Oracle; estas observaciones no describen por sí solas los ambientes actuales.

SIPLE 1 es una referencia exclusiva de lectura: no se modificará ningún archivo ni recurso del proyecto. La adaptación de código seleccionado se realiza en el sistema nuevo.

La exploración se limitó a la estructura, el proyecto, la pantalla principal, nombres de módulos y una búsqueda de archivos en Front. No se ejecutó SIPLE 1, no se inspeccionó integralmente Back ni se validaron permisos, reglas, datos, uso real o resultados con usuarios. Los nombres son indicios para investigación, no prueba de funcionalidad activa ni de paridad.

## Áreas observadas y posibles puntos de comparación

Las rutas de esta tabla son relativas a cada directorio indicado. La comparación indica archivos relacionados, no equivalencia ni una decisión de migración.

| Área a investigar | Evidencia en SIPLE 1 (`C:\SIPLE\Siple2`) | Referencia en SIPLE nuevo o en el orquestador | Estado |
| --- | --- | --- | --- |
| Oferta, demanda y materias | `FPrincipal.cs`: `AnalisisMaterias`; `Controles/Modulos/CalculoDemanda.cs`, `AjustarOferta.cs`, `CopiarOferta.cs` | Front: `src/app/modules/grupos/pages/oferta/` y `src/app/modules/planeacion/pages/calculo-demanda/` | Comparación funcional pendiente. |
| Horarios y alumnos | `FPrincipal.cs`: `AnalisisHorarios`, `AnalisisAlumnos`; `FHistoriaAlumno.cs` | Front: `src/app/modules/alumnos/pages/informacion-alumnos/` | Comparación de flujos y reglas pendiente. |
| Espacios y grupos | `FPrincipal.cs`: `VisorEspacios`; `CambiarEspacioGrupo.cs`, `FEditarGrupo.cs`, `ModificarCupos.cs` | [Edición de espacios](../edicion-espacios/README.md) y [contrato de grupos](../../contratos/grupos-v1/grupos-v1.md) | Hay trabajo documentado en el sistema nuevo; equivalencia por caso pendiente. |
| RCT | `FPrincipal.cs`: `VisorRCT`; `FNuevaRCT.cs`, `Controles/Modulos/ReporteRCT.cs` | Sin comparación realizada | Alcance, uso y contraparte por identificar. |
| Administración y datos | `FPrincipal.cs`: `BaseDatos`; `Controles/Modulos/AbrirPeriodo.cs`, `ImportarBD.cs`, `Configuracion.cs` | Sin comparación realizada | Alcance, permisos y contraparte por identificar. |
| Reportes y operaciones de oferta | `Controles/Modulos/ReporteOferta.cs`, `ReporteCierre.cs`, `ReporteHorarios.cs`, `ExportarOferta.cs`, `ImportarOferta.cs` | Front: `src/app/modules/grupos/pages/cierre-grupos/` y oferta | Comparación de reportes, importaciones y resultados pendiente. |

La pantalla principal declara las pestañas Oferta / Demanda, Horarios, Alumnos, Espacios, RCT y Base de Datos en `FPrincipal.Designer.cs`. En `Controles/Modulos/` hay otros archivos, entre ellos `SimulacionInscripcion.cs`, `PlanesEstudio.cs`, `Notificaciones.cs` y varios reportes; falta determinar cuáles se usan y para qué.

## Próximo paso

Seleccionar con la persona responsable un primer flujo y documentar su recorrido, reglas y evidencias en ambos sistemas siguiendo el [plan de trabajo](./plan-de-trabajo.md). No se ha declarado ninguna funcionalidad faltante ni priorizada con esta exploración.
