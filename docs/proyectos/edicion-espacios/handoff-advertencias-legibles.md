# Handoff: advertencias de intercambio legibles

Fecha: 2026-10-16.

## Cambio de presentación

La advertencia anterior concatenaba resumen, sesiones y movimientos y volvía a mostrar el JSON de `ocupacion`. Front ahora presenta un título breve, explicación y renglones separados para las sesiones que cambiarán de espacio y las que conservarán su espacio actual. Los días numéricos se convierten a nombres y las horas se muestran como `HH:mm`.

Ejemplo ilustrativo con identificadores ficticios:

> **Intercambio parcial**
>
> Solo se moverán las sesiones indicadas. Las demás conservarán su espacio actual.
>
> - **Cambiará de espacio:** GRUPO-EJEMPLO · martes de 11:00 a 13:00 · A-101 → B-202
> - **Conservará su espacio:** GRUPO-EJEMPLO · sábado de 16:00 a 20:00 · EN LINEA

El encabezado es «Confirma los cambios de espacio». El cierre aclara: «Los cambios aún no se han guardado. Pulsa “Confirmar y guardar” para aplicarlos a los grupos indicados».

## Archivos de Front

- `src/app/utils/presentacion-advertencias-espacios.ts`: adaptador de presentación que reutiliza `AdvertenciaCambioEspacios` y `OcupacionSesionEspacio`. Valida el JSON antes de formatearlo, transforma el movimiento textual existente y relaciona su espacio anterior solo cuando coincide una única sesión. Si el formato del movimiento es desconocido, conserva la frase recibida. Si no se puede interpretar la ocupación, conserva el mensaje del servidor. No muestra el JSON crudo.
- `src/app/components/editar-grupo/editar-grupo.component.ts`: deriva la presentación con `computed`, conservando las advertencias originales y sus tokens de confirmación.
- `src/app/components/editar-grupo/editar-grupo.component.html`: muestra el resumen y las líneas, con interpolación de texto y las listas/estilos existentes. Conserva los detalles de capacidad y cupos con sus etiquetas legibles.

Los avisos de incompatibilidad y empalme también reciben explicaciones breves cuando corresponden a ocupación manual; el empalme general conserva el mensaje del servidor y convierte su ocupación a renglones legibles. El cambio es **solo de Front**: no modifica el contrato GraphQL, validaciones, confirmaciones, guardado ni envío de correo.

## Comprobaciones del 2026-10-16

Comandos ejecutados en `C:\SIPLE\siple-front`, con salida 0:

```powershell
node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit
node node_modules/eslint/bin/eslint.js src/app/utils/presentacion-advertencias-espacios.ts src/app/components/editar-grupo/editar-grupo.component.ts src/app/components/editar-grupo/editar-grupo.component.html
git -c safe.directory=C:/SIPLE/siple-front -C C:/SIPLE/siple-front diff --check -- src/app/utils/presentacion-advertencias-espacios.ts src/app/components/editar-grupo/editar-grupo.component.ts src/app/components/editar-grupo/editar-grupo.component.html
```

En el orquestador, `node .work\aviso-intercambio-claro\revisar-encoding.cjs` terminó con salida 0: tres archivos sin marcas de mojibake. Git solo emitió avisos de normalización LF/CRLF.

No se añadieron ni ejecutaron suites de pruebas. No hubo consultas de datos, escrituras, intercambios ni envíos de correo en esta intervención. Pendiente desplegar Front y comprobar la presentación en navegador, incluyendo varias contrapartes, empalmes, incompatibilidades y avisos de capacidad.
