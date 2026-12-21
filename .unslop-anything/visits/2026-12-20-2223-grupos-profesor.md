# Grupos por profesor · 20 de diciembre de 2026

Dictamen conjunto de /unslop y /unslop-anything en modo review. Mantener la estructura actual y corregir primero la correspondencia entre selección y datos.

Ruta `profesores/grupos-profesor` en `app-routing.module.ts:50`. Angular 21.2 y PrimeNG 21.1.6. Referencias desde `siple-front/src/app`. HTML, TS y CSS corresponden a `modules/profesores/pages/grupos-profesor/grupos-profesor.component`. Se revisaron la búsqueda de un docente y la consulta de sus clases, historial y grupos.

## Evaluación técnica

13/24 según la rúbrica de la herramienta. Es una estimación basada en código y simulaciones, sin medición de incidencia real. El símbolo ~ identifica áreas pendientes de comprobar en la interfaz.

| Dimensión | Puntos | Motivo |
|---|---|---|
| Recorrido | 3 | Búsqueda directa, horario y detalle en la misma vista. La espera del panel es fija. |
| Fidelidad | 0 | Una respuesta anterior puede sustituir al docente elegido y una consulta fallida puede devolver la misma lista que una búsqueda vacía. |
| Convenciones web | ~3 | Lista y pestañas PrimeNG, clases operables con teclado. El filtro tiene una etiqueta mal asociada. |
| Estados | ~1 | Hay indicadores de carga, pero una excepción de grupos puede impedir su cierre. |
| Accesibilidad | ~2 | Falta rotulación persistente en búsqueda y asociación del filtro. |
| Identidad | 4 | Expediente, periodo, historia y horario semanal con detalle por grupo son propios de SIPLE. |

## Prioridad alta

1. **La última selección puede perderse.** TS 169–206, 237–278. Solicité A y después B. Resolví B y dejé terminar su consulta de grupos. Después resolví A. El componente terminó con A seleccionado y la última consulta de grupos fue B. La comprobación de vigencia se hace después de cambiar la ficha y emitir eventos. Validar la selección tras cada espera y antes de publicar cambios. Invalidar consultas al cambiar de periodo. Verificar que ficha y horario siempre correspondan al último expediente y periodo.
2. **Una consulta fallida puede dejar la espera abierta.** TS 214–278, `services/profesores.service.ts:118–128`, `components/plantilla-horarios/plantilla-horarios.component.ts:211–225`. Al simular un rechazo de grupos, quedó activo `leyendo` y solo se emitió `plantillaHorarioMuestraEspera`. Finalizar la carga vigente incluso con error y ofrecer reintento para el mismo docente. En búsqueda, `services/profesores.service.ts:112–115` convierte excepciones en una lista vacía. Distinguir error de cero coincidencias y revisar los demás consumidores antes de modificar el servicio.

## Fricciones

- TS 90–94 y 327–365. Tras buscar «Luna» y retroceder a «Lu», el aviso de tres caracteres deja «Luna» en la lista. Mostrar una ayuda bajo el campo y evitar seleccionar resultados de otra consulta. Invalidar solicitudes anteriores también al borrar el texto o cambiar el filtro.
- HTML 12–33, 45–52. El texto «Solo impartiendo» es un `span` con `for`. Usar `label` vinculado a `cper`. Dar al buscador etiqueta persistente según el modo y nombre accesible a la lista. Conservar nombre y expediente. El horario compartido ya declara Enter, espacio, rol y nombre en `components/plantilla-horarios/plantilla-horarios.component.html:50–56`.
- TS 367–383 y HTML 90–103. La capa «Cargando grupo» dura 700 ms por temporizador. El objeto ya se asignó. Vincular la capa al trabajo pendiente real si lo hay. La duración del temporizador no demuestra lentitud del servidor.
- TS 49, 56–58, 210–212 y HTML 65–85. Si se desmarca «Solo impartiendo» con Clases activa, se retira esa pestaña y el componente conserva el valor 1. Probar en PrimeNG si queda visible la ficha. No se confirmó una pantalla vacía.

## Dirección visual de /unslop

- **Producto.** Consultar la actividad docente de una persona en un periodo.
- **Carácter.** Preciso, académico, legible.
- **Entorno.** Directorio de docentes y horario semanal.
- **Énfasis.** Reservar la mayor prominencia para la selección y los bloques del horario.
- **Firma.** Mantener juntos expediente y nombre, con el periodo en la pestaña de clases.

Ajuste ligero. CSS 197–201 asigna el mismo fondo a foco y selección. Diferenciar foco con contorno y conservar el fondo de selección si el tema no los distingue. CSS 68–71, 105–115 y 207–215 define sombras, degradado de espera y tratamiento de pestañas. Verificar con la vista real antes de proponer retirarlos. HTML 61 y 93 admite «Cargando profesor…» y «Selecciona un grupo para ver sus detalles». HTML 67–70 admite «Detalle / Historia» y «Clases en [periodo]». Son propuestas de redacción.

Conservar los componentes de HTML 75–91. Cualquier cambio a `profesor-detalle`, `plantilla-horarios`, `barra-lateral` o `grupo-info` debe hacerse en el componente común para todas las pantallas. Evitar ampliar los selectores locales `::ng-deep` de CSS 155–248. Consultar antes de modificar navegación, orden de pestañas o comportamiento de filtros. No se aplicaron cambios.

## Comprobaciones y límites

- Detector `node <skill-dir>/scripts/detect.js ../siple-front/src/app/modules/profesores/pages/grupos-profesor --platform web --json`. Tres archivos, salida 2, una coincidencia `placeholder-label` en HTML 24. “Input uses a placeholder as its only label.”
- `node .work/grupos-profesor.cjs` ejecutó los métodos TypeScript extraídos del componente con servicios simulados y datos ficticios. Reprodujo los tres casos descritos de selección, búsqueda corta y excepción de grupos. No prueba el resultado visual de Angular.
- Rendimiento sin perfilado. TS 91, 196 y 255–272 contiene una espera de 1000 ms tras escribir, otra de 250 ms al seleccionar y consultas secuenciales de grupo. Medir tiempos reales antes de alterar la concurrencia.
- El acceso a pestañas del navegador no estuvo disponible. Pendientes la vista autenticada en ambos temas, anchos 375, 768, 1280 y 1920, zoom de 200 %, navegación con teclado y lector de pantalla. No se verificaron contraste ni desbordamientos.
