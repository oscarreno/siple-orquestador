# Lectura de avisos en la bandeja general

El procedimiento `dbo.ResumenNotificaciones` reúne avisos personales y pendientes compartidos de DSE. Los cuatro avisos reportados tenían registros pendientes de DSE. Abrir una conversación y marcarla como leída con el flujo de chat afecta registros personales, por lo que el pendiente compartido podía seguir apareciendo.

Al elegir un aviso se abre la conversación de esa sala. El chat registra la lectura cuando recibe y muestra mensajes. La mutación `marcarNotificacionResumenLeida` obtiene el usuario de la sesión autenticada y guarda, por usuario y sala, el corte que acompañaba al aviso al abrirlo. `ResumenNotificaciones` aplica el corte antes de agrupar. Así se conservan los pendientes de los demás, los de otra sala del mismo grupo y los que llegan durante o después de la carga del chat. Cerrar el diálogo antes de recibir mensajes deja el aviso pendiente.

## Validación del 14 de diciembre de 2026

- El Back compiló con `node ./node_modules/typescript/bin/tsc --noEmit --incremental false`. El Back local reconoció la firma de la mutación y rechazó una petición sin sesión.
- El Front compiló con `node ./node_modules/@angular/compiler-cli/bundles/src/bin/ngc.js -p tsconfig.app.json --noEmit`.
- En MSSQL, `node .work/notificaciones-resumen/verificar-resumen.cjs` ejecutó el procedimiento y la escritura con objetos temporales. Pasaron la lectura persistente, el reintento de una lectura anterior, la separación de salas del mismo grupo, la visibilidad para otros usuarios y la conservación de un aviso recibido durante o después de la carga.
- En la base configurada para el Back local se instaló la actualización, se comprobó una escritura sintética con reversión y se confirmó que las cuatro salas reportadas contienen mensajes.

## Corrección de ProblemaFoto

Las tres salas de foto reportadas ya tenían un cierre en el historial. Sus siete registros compartidos seguían pendientes porque el cierre solo actualizaba las llamadas a DSE con estatus `3`. Los avisos de foto se guardan con estatus `4`. También había lecturas personales previas cuyo efecto no se aplicaba a la rama compartida del resumen.

El cierre actualiza ahora los avisos de foto anteriores al control de cierre. El resumen reconoce una lectura personal anterior del mismo mensaje o de la sala cuando cubre la fecha del aviso. El procedimiento sigue mostrando las novedades y mantiene el aviso disponible para quienes todavía no lo han leído. La bandeja actualiza el resumen al abrirse.

Se comprobó el comportamiento con `node .work/notificaciones-resumen/verificar-resumen.cjs`. En MSSQL se conciliaron siete avisos con cierre previo y una ejecución del procedimiento confirmó que las tres salas quedaron fuera del resumen y sin registros compartidos de foto pendientes.

## Activación

Para otros entornos, publicar `scripts/sql/ResumenNotificaciones.sql` en el MSSQL de destino antes de actualizar Back y Front. Quedó pendiente la prueba visual con una sesión autenticada.
