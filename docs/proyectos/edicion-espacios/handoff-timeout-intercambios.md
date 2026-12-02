# Handoff: tiempo de espera al buscar intercambios

Fecha: 2026-10-16.

## Incidente y diagnóstico

Front mostró `Http failure response ... graphql: 504 OK` al buscar espacios con intercambios en Oracle. El HTTP 504 corresponde al tiempo de espera del intermediario; `OK` es el texto recibido y no indica éxito.

Se diagnosticó el grupo reportado mediante consultas de lectura, sin guardar grupos, modificar reservas ni enviar correos. Tiene tres sesiones y produjo 21 candidatos a intercambio. La lectura inicial del grupo tomó aproximadamente 8,7 segundos y las ocupaciones, 3,2 segundos.

`buscaIntercambios` cargaba un grupo completo por candidato. Cada lectura canónica repetía el `JOIN` entre `V_SIPF1_GRUPOPLANCOMPARTIDO` y `V_SIPF1_RCTMateria`: esa consulta tomó 3,9 segundos al perfilar un grupo. Las primeras lecturas de candidatos tomaron entre 2 y 5,1 segundos cada una. La ejecución anterior seguía dentro de intercambios al alcanzar el límite de 55 segundos del diagnóstico, después de nueve candidatos completos. Esto reproduce una demora suficiente para explicar el 504; no se inspeccionó la configuración del proxy de producción.

## Cambios implementados

Back:

- `src/clases/Programas.ts`: lectura de planes de varios grupos mediante parámetros y bloques de hasta 800 claves. Reutiliza la construcción y el relleno de planes de la lectura individual. Los programas por nivel se reutilizan solo dentro de la solicitud.
- `src/clases/Grupos.ts`: lectura canónica de varios grupos con la misma construcción existente y sus planes completos. La conexión Oracle compartida se utiliza secuencialmente.
- `src/clases/EdicionEspacios.ts`: usa esa lectura para los candidatos y registra cantidad y duración. Se conservan las comprobaciones de permisos, horarios completos, PB, tipos, espacio común y revisiones al guardar. No se limita ni se trunca la lista de candidatos.

Front:

- `src/app/components/editar-grupo/editar-espacios/editar-espacios.component.ts`: reconoce el 504 en el mensaje normalizado por `DbService` y muestra que la búsqueda agotó el tiempo de espera y no guardó cambios. Los otros errores conservan su mensaje.

El contrato GraphQL, los tiempos del proxy y el esquema de base de datos no cambian.

## Evidencia del 2026-10-16

| Comando y directorio | Resultado |
| --- | --- |
| Back: `node node_modules/typescript/bin/tsc --noEmit` | Correcto. |
| Front: `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` | Correcto. |
| Front: `node node_modules/eslint/bin/eslint.js src/app/components/editar-grupo/editar-espacios/editar-espacios.component.ts` | Correcto. |
| Back: `node C:\SIPLE\siple-orquestador\.work\timeout-intercambios\diagnostico.cjs --intercambios` | La fase de intercambios terminó en 14 471 ms y devolvió 14 familias. Antes alcanzaba el límite del diagnóstico sin terminar. |
| Back: `node C:\SIPLE\siple-orquestador\.work\timeout-intercambios\diagnostico.cjs --completa` | `buscarPropuestas` terminó en 24 675 ms: `BusquedaPropuestasEspacioDisponible`, tres sesiones y 207 opciones totales. |
| Orquestador: `node .work/timeout-intercambios/revisar-encoding.cjs` | Sin marcas de mojibake en los cuatro archivos de código modificados. |
| Front: `git -c safe.directory=C:/SIPLE/siple-front -C C:/SIPLE/siple-front diff --check -- src/app/components/editar-grupo/editar-espacios/editar-espacios.component.ts` | Correcto; aviso de normalización de LF/CRLF. |
| Back: `git -c safe.directory=C:/SIPLE/siple-backTS -C C:/SIPLE/siple-backTS diff --check -- src/clases/EdicionEspacios.ts src/clases/Grupos.ts src/clases/Programas.ts` | Correcto; aviso de normalización de LF/CRLF. |

El material de diagnóstico permanece temporalmente en `.work/timeout-intercambios/`. La medición completa llama directamente al servicio con un actor administrador sustituido solo en el proceso de diagnóstico; no acredita autenticación, transporte GraphQL ni el proxy. Usa espacio común y PB desactivado. Las propuestas se construyen en memoria; no se llamó al guardado. No se añadieron ni ejecutaron suites de pruebas.

## Entrega y pendientes

Los cambios están preparados localmente y requieren despliegue de Back y Front. No se desplegó ni se reinició producción.

- Repetir desde la interfaz de producción la búsqueda reportada y confirmar su duración frente al límite real del proxy.
- Observar el nuevo registro de candidatos y duración en búsquedas con mayor volumen. Las demás lecturas canónicas siguen siendo individuales y el tiempo depende del número de candidatos y la carga de la base.
- Pendientes el recorrido de perfiles Enlace/CSI, la ejecución MSSQL y la comprobación visual del mensaje 504. No se realizó guardado ni intercambio real en este diagnóstico.
