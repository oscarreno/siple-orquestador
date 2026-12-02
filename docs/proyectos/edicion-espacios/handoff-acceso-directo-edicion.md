# Acceso directo a editar grupos desde origen

Fecha: 2026-10-15.

**Actualización 2026-11-20:** se retiró el botón duplicado de edición de `table-clave-grupo` y su lógica de diálogo; el acceso de `table-origen` descrito abajo permanece. La compilación Angular y ESLint del componente pasaron en una copia aislada. Cambios de Front sin commit.

## Alcance aprobado e implementado

Se agrego un boton de lapiz a `table-origen`, disponible en sus consumidores sin agregar botones por pantalla. Usa las clases de los badges existentes, dimensiones de 24 x 20 px, tooltip y nombre accesible `Editar grupo`.

El acceso reutiliza `EditarGrupoDialogComponent`. No propaga clics ni eventos de teclado al renglon e impide aperturas duplicadas. Desde la correccion del 2026-10-16, consulta el grupo sin publicar actualizaciones de tabla y el dialogo permanece abierto si se recrea el componente del badge.

La regla de alcance se comparte con el chat mediante una funcion de autorizacion del Front:

- `DSE` y `Administrador`: cualquier departamento.
- `Enlace` y `CSI`: solo su departamento, con ambos departamentos definidos.
- Otros roles o usuario ausente: acceso denegado.

Antes de abrir se comprueba `editarGrupos`, se consulta el grupo actualizado y se valida su departamento. El Back conserva la autorizacion sobre el usuario y grupo canonicos antes de guardar. No se modifico el contrato de API en esta tarea.

## Archivos del Front

- `src/app/components/table/origen/origen.component.ts`
- `src/app/components/table/origen/origen.component.html`
- `src/app/components/table/origen/origen.component.css`
- `src/app/components/chat/chat.component.ts`
- `src/app/utils/permisos-edicion-grupo.ts`
- `src/app/utils/permisos-edicion-grupo.spec.ts`

## Validacion ejecutada

En `C:\SIPLE\siple-front`:

| Comando | Resultado |
| --- | --- |
| `node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit` | Correcto; salida 0. |
| `node node_modules/eslint/bin/eslint.js src/app/components/table/origen/origen.component.ts src/app/components/table/origen/origen.component.html src/app/components/chat/chat.component.ts src/app/utils/permisos-edicion-grupo.ts src/app/utils/permisos-edicion-grupo.spec.ts` | Correcto; salida 0. |
| `git -c safe.directory=C:/SIPLE/siple-front diff --check` | Sin errores de espacios; avisos existentes de conversion LF/CRLF. |

En el orquestador se ejecuto `node .work/origen-edicion/run-permisos.cjs`, con Jasmine instalado en Front y compilacion temporal de las pruebas de la funcion compartida: 7 pruebas correctas, 0 fallidas. Cubren departamentos iguales y distintos, Enlace/CSI, DSE/Administrador, normalizacion, departamentos vacios y roles sin permiso.

Se revisaron los archivos nuevos y del componente origen para descartar `any`, mojibake y caracteres de reemplazo; sin hallazgos. El chat reutiliza la funcion compartida sin introducir textos visibles nuevos.

## Corrección de apertura desde el badge (2026-10-16)

El usuario reportó que el badge no abría el editor, sin errores en consola, mientras el acceso del chat sí funcionaba.

La lectura previa usaba `GruposFacadeService.obtenerGrupo`, que publica el grupo en `GruposLiveUpdatesService`. Las tablas reconcilian ese estado con nuevas referencias de filas; el `rowTrackBy` predeterminado de PrimeNG usa la identidad del objeto. Esto puede destruir el badge durante el `await`, y su comprobación de `destroyRef.destroyed` cancela silenciosamente la apertura. Además, el callback de destrucción del badge cerraba cualquier editor asociado durante una actualización posterior de la fila.

Se modificó únicamente `src/app/components/table/origen/origen.component.ts`:

- La apertura consulta `obtenerGrupoParaCambiosV1`, cuya lectura no publica cambios en la tabla. Reutiliza el modelo y endpoint existentes.
- Se eliminó el cierre del editor al destruir el badge. `DialogService` conserva la vida del diálogo; las suscripciones del badge siguen usando `takeUntilDestroyed`.
- Se mantienen las comprobaciones del usuario, permiso `editarGrupos`, departamento del grupo actualizado y vigencia de la acción. El tamaño y estilo del badge no cambian.

Comprobaciones ejecutadas en `C:\SIPLE\siple-front`, todas con salida 0:

```powershell
node node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit
node node_modules/eslint/bin/eslint.js src/app/components/table/origen/origen.component.ts
git -c safe.directory=C:/SIPLE/siple-front diff --check -- src/app/components/table/origen/origen.component.ts
```

Se comprobó UTF-8 sin mojibake. No se añadieron ni ejecutaron pruebas para este ajuste. Falta comprobar en navegador la apertura desde una tabla, una actualización de su fila mientras el editor está abierto y la reapertura después de cerrar. Las pruebas históricas de permisos documentadas arriba no validan este cambio de ciclo de vida.

## Pendiente de validacion en entorno

No se realizo una prueba manual en navegador con cuentas reales. Comprobar en una tabla y en la ficha de grupo: Administrador en otro departamento; Enlace en su departamento; Enlace en otro departamento sin boton; apertura del editor y guardado con actualizacion de la vista. Revisar aspecto en temas claro y oscuro.

El rechazo de guardados fuera de departamento pertenece a la correccion previa del Back y no se volvio a probar contra bases de datos en esta tarea.
