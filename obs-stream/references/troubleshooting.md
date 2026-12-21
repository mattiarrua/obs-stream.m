# Solución de problemas

## No conecta con OBS

| Mensaje | Qué significa | Qué hacer |
|---|---|---|
| `WinError 10061` / conexión rechazada | OBS está cerrado o el servidor WebSocket está apagado | Abrir OBS. Herramientas › Ajustes del servidor WebSocket › Habilitar. Puerto 4455. Puedes comprobarlo con `scripts/check-obs-websocket.ps1`. |
| `failed to identify client` | La autenticación no coincide | Opción 1: desmarcar «Habilitar autenticación» y pulsar Aplicar. Opción 2: el usuario escribe la misma contraseña en `OBS_PASSWORD` del conector y reinicia el conector. Nunca le pidas la clave. |
| `WinError 10053` | La conexión anterior quedó rota (por ejemplo tras reiniciar OBS) | Reintentar la consulta. Si persiste, reiniciar el conector (o la app de escritorio de Claude). |
| La autenticación sigue fallando tras cambiarla | El cambio no se aplicó o el conector guarda la sesión vieja | Pulsar Aplicar y Aceptar, cerrar OBS del todo (también en la bandeja), abrirlo, y reiniciar el conector. |

Si el conector tiene una contraseña configurada y OBS ya no la pide, deja la variable vacía.

## Los plugins no aparecen

1. Reinicia OBS por completo.
2. Comprueba que existen las carpetas en `C:\ProgramData\obs-studio\plugins\` (`advanced-scene-switcher`, `move-transition`, `downstream-keyer`).
3. Comprueba que tu OBS es 31 o superior. Con versiones anteriores la estructura de carpetas es otra y este instalador no sirve.
4. Revisa el registro de OBS (Ayuda › Archivos de registro › Ver registro actual) y busca el nombre del plugin.
5. Un antivirus puede bloquear las DLL descargadas. No lo desactives: restaura el archivo desde la cuarentena si estás seguro de que viene del repositorio oficial.

## Una fuente se ve vacía

- ¿La escena está activa y la fuente visible (ojo abierto)?
- Fuente de navegador: recarga sin caché (`refreshnocache`) y comprueba que el tamaño coincide con el del widget.
- Widget nuevo o modificado: puede estar en borrador, hace falta «Make live» en el editor de KickBot.
- Captura de ventana: la ventana no puede estar minimizada ni cerrada en la bandeja.

## La ventana de una app no aparece en la lista

- Abre la app y déjala visible, no minimizada.
- Si estaba en la bandeja, restaura su ventana.
- OBS y la app deben ejecutarse con los mismos permisos (si una se abre como administrador y la otra no, OBS no la ve).

## Escenas que «desaparecen»

Las escenas pertenecen a una **colección de escenas**. Si el usuario cambia de colección (Colección de escenas en el menú), verá otras escenas. Antes de asumir que se borró algo, comprueba la colección activa.

## Las alertas o la voz no suenan

- Comprueba que la fuente del widget está en la escena activa.
- OBS reproduce el audio de las fuentes de navegador solo si el audio de la fuente está activo y no silenciado.
- La voz tiene un límite de mensajes por minuto: si llegan muchos eventos seguidos, parte se descarta.
