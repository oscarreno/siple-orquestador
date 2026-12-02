# Plan de modernización selectiva de SIPLE 1

**Inicio:** 2026-11-06. **Estado:** marco de trabajo; inventario inicial en curso y secuencia funcional pendiente de acordar.

## Objetivo y alcance

Conocer los procesos de SIPLE 1 y adaptar al sistema SIPLE nuevo las funciones que se decida conservar o incorporar, en un orden acordado y con entregas verificables. La unidad de análisis es el flujo o capacidad de negocio, no necesariamente una pantalla completa. SIPLE 1 aporta evidencia histórica; las necesidades actuales y las decisiones de negocio determinan el comportamiento objetivo.

El trabajo abarca descubrimiento, comparación con Front y Back, decisiones de alcance, diseño, implementación coordinada, pruebas, entrega y seguimiento. No se asume que haya que trasladar todo SIPLE 1, reproducir su interfaz, copiar su código o retirar el sistema anterior. El retiro y cualquier cambio de datos o integración requieren una decisión específica dentro de cada iniciativa.

**Límite permanente:** SIPLE 1 se consulta exclusivamente como referencia de lectura. No se modificará ningún archivo ni recurso del proyecto SIPLE 1; el código que se decida adaptar se implementará en el sistema nuevo. Este límite aplica también a correcciones, configuraciones y pruebas.

## Secuencia de trabajo

1. **Inventariar:** identificar el flujo en SIPLE 1, sus usuarios, entradas, resultados, reglas, dependencias y evidencia de uso. Registrar la ruta y el alcance de la inspección.
2. **Comparar:** localizar los flujos y servicios correspondientes en Front y Back; contrastar comportamiento, permisos, datos y resultados con evidencia. Una coincidencia de nombre no demuestra equivalencia.
3. **Decidir y priorizar:** junto con la persona responsable, clasificar cada capacidad como ya cubierta, adaptar o incorporar, no necesaria, o pendiente de investigación/decisión. Registrar motivo, prioridad, dependencias y responsable. Las decisiones se pueden revisar con nueva evidencia.
4. **Definir la entrega:** para cada capacidad seleccionada, acordar alcance y exclusiones, criterios de aceptación, reglas vigentes, impactos, contratos y pruebas. Identificar lo pendiente antes de implementar.
5. **Implementar y validar:** realizar los cambios en los repositorios correspondientes, probar casos normales, límites y regresiones pertinentes, y documentar comandos, resultados y pruebas de ambiente pendientes. Validar con usuarios cuando corresponda.
6. **Cerrar y continuar:** registrar entrega, evidencia, pendientes y siguiente paso. Actualizar el orden de trabajo sin dar por terminadas las capacidades parcialmente cubiertas.

## Registro de capacidades

El [inventario inicial](./inventario-inicial.md) agrupa áreas observadas; todavía no constituye una lista de funciones priorizadas. Al analizar cada flujo, crear o actualizar un registro con:

- Nombre, objetivo, actores y referencia al código o recorrido observado en SIPLE 1.
- Referencias y evidencia del comportamiento correspondiente en Front y Back, con fecha y límites de la comparación.
- Diferencias y reglas actuales por confirmar; dependencias de datos, permisos y otros procesos.
- Clasificación, justificación, responsable, prioridad y decisión de negocio, o motivo por el que sigue pendiente.
- Para una entrega seleccionada: alcance, exclusiones, criterios de aceptación, vínculos a especificaciones y contratos, pruebas, estado y siguiente paso.

## Tablero inicial

| Bloque | Estado | Evidencia o siguiente paso |
| --- | --- | --- |
| Incorporar SIPLE 1 al alcance | Documentado | [README del orquestador](../../../README.md). |
| Reconocimiento inicial | Parcial | [Inventario inicial](./inventario-inicial.md); ampliar por flujo. |
| Comparación funcional y técnica | Pendiente | Elegir un primer flujo y contrastar SIPLE 1, Front y Back. |
| Priorización y secuencia de entregas | Pendiente de decisión | Acordar capacidades, orden, responsables y criterios con negocio. |
| Implementación y validación | Sin iniciar bajo este plan | Definir por cada entrega seleccionada; el trabajo previo existente conserva su propio estado y documentación. |

## Criterio de cierre por entrega

Una capacidad se considera entregada cuando su alcance y criterios estén acordados, los cambios correspondientes estén implementados, la evidencia de pruebas y validación esté registrada y los pendientes tengan responsable y siguiente paso. La evidencia de ejecución no se presume por la existencia de código. Los contratos y handoffs ya existentes siguen vigentes según su propio estado; este plan no los aprueba ni modifica.
