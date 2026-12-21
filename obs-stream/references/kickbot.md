# KickBot

Lee este archivo cuando vayas a tocar el chat, las alertas, la voz o los widgets de KickBot. Las herramientas del conector pueden cambiar con el tiempo: búscalas con `tool_search` y confía en lo que devuelvan antes que en esta lista.

## Conectar

- URL del conector (servidor MCP): `https://kickbot.com/api/v1/mcp`
- El usuario lo añade como conector personalizado y inicia sesión en la página de KickBot. No se pega ninguna clave en el chat.
- Primera comprobación: `get_account_overview`.

## Dos tipos de widget

1. **Widgets instalados de la biblioteca** (por ejemplo un chat básico o una notificación todo en uno). Se configuran con `get_installed_widget` y `update_installed_widget` (campo `values`).
2. **Widgets propios** hechos con el constructor de KickBot. Se leen con `get_widget` y se guardan con `save_widget_files`.

Cada widget instalado tiene un `overlay_url`. Es el enlace que se pone como fuente de navegador en OBS y **es secreto**.

Si el usuario dice «el enlace de mi chat», puede ser un widget instalado y no el overlay de chat integrado. Compara cuál usa su fuente en OBS (`get_input_settings`) sin mostrarle el enlace completo.

## Antes de crear un widget propio

1. Prefiere un widget de la biblioteca o un overlay integrado si cubre lo que pide el usuario. Escribe código solo si quiere algo a medida.
2. Lee la guía del constructor (`get_widget_guide`) antes de escribir una línea. Define los eventos, los ajustes y el tamaño.
3. Guarda con `save_widget_files` (HTML, CSS, JavaScript y `widget_json` con ancho, alto y ajustes). Envía cada archivo completo, no parches.
4. Un widget antiguo pasa a **borrador**: OBS sigue ejecutando la versión anterior hasta que el usuario abra el editor, revise la vista previa y pulse **Make live**. Un widget nuevo suele quedar en vivo.
5. Si cambias el ancho o el alto, el usuario tiene que poner el mismo tamaño en la fuente de navegador de OBS.

Patrones que funcionan:
- Fondo transparente; sombra en el texto para que se lea sobre cualquier imagen.
- Cola de alertas con límite, para que no se acumulen muchas.
- Ajustes con secciones, textos editables, colores, tiempos y un interruptor por evento.
- Nombres largos: reducir la fuente hasta que quepan.
- Insertar siempre texto con `textContent`, nunca como HTML.

## Probar

- `send_widget_test_event` manda eventos falsos a un widget instalado (chat, follow, sub, etc.). **Pueden verse en un directo real**, así que pregunta antes si hay stream.
- En la práctica, los mensajes de chat de prueba a veces no aparecen en OBS aunque el widget funcione. Si el usuario no ve nada, pídele que escriba un mensaje real en su chat de Kick (se puede hacer sin estar en directo).
- No se pueden simular los mensajes del chat de suscripción, subs regalados, seguidor o KICKs. Se verán con el primer evento real.

## Mensajes del chat de KickBot (suscripción, subs regalados, seguidor, KICKs)

- Herramientas: `get_chat_alert_settings`, `update_chat_alert_settings`.
- Variables: `{{username}}`, `{{months}}`, `{{sub_count}}`, `{{amount}}`.
- Cada texto debe tener entre 15 y 300 caracteres.
- Flujo recomendado: muestra los cuatro textos actuales en un bloque de código; el usuario los edita; aplica solo lo que cambió. Si ves una errata probable, pregúntala en vez de corregirla sola.

## Voz (TTS)

- Estado: `get_tts_settings` (activado, volumen, tiempos de espera, lectura automática, longitud máxima).
- Voces añadidas al canal: `list_tts_library_voices` con `added: true`.
- La lectura automática lee los mensajes del chat sin más lógica. Para reglas especiales (por ejemplo «leer cada 3 minutos el último mensaje sin repetir a la misma persona»), usa un widget propio.
- En un widget propio: `kb.tts.say(texto, { voice })`. Límite de unos 6 mensajes de voz por minuto: deja unos 11 segundos entre envíos y descarta lo que sobre.
- La voz solo suena mientras el widget está cargado en OBS. Si hace falta en varias escenas, añade la misma fuente a todas.
- Las voces disponibles dependen del canal. Algunas suenan mal en español: ofrece cambiar de voz.

Lógica para «leer el último mensaje cada N minutos sin repetir»:
1. Guarda en memoria los mensajes que llegan (con tope).
2. Cada N minutos, recorre del más nuevo al más viejo y elige el primero que no sea un comando (`!`), enlace, mensaje del propio streamer, usuario ignorado, texto ya leído ni persona ya leída en los últimos X minutos.
3. Léelo, anota texto y persona con la hora, y vacía el buffer.

## Propinas

Las propinas solo llegan a los widgets cuando suena la alerta de propinas de KickBot, así que esa alerta debe estar como fuente en OBS.

## Otros servicios de alertas

No puedes entrar en Streamlabs ni otros servicios. Si el usuario quiere dejar de usarlos, oculta su fuente en OBS en lugar de borrarla.
