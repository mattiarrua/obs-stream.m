---
name: obs-stream
description: "Configura y controla OBS Studio y KickBot para streamers de Kick y YouTube: escenas, fuentes (cámara, captura de ventana, navegador), recorte y formato de la cámara, chat vertical, alertas (seguidores, subs, KICKs, propinas, raids), bot de voz (TTS), widgets propios de KickBot y plugins de OBS (Advanced Scene Switcher, Move Transition, Downstream Keyer). También hace la instalación inicial (plugins, WebSocket) y guía la conexión segura de OBS y KickBot. Úsala siempre que el usuario mencione OBS, escenas, directo, stream, overlay, alertas, chat de Kick, KickBot, TTS o bot de voz, aunque no diga «skill». Use for any OBS Studio, Kick streaming overlay, alert, chat widget or KickBot task."
---

# obs-stream

Ayuda a streamers a montar y mantener su directo en OBS Studio (Windows) con KickBot: escenas, cámara, chat, alertas, voz y plugins. Responde siempre en el idioma del usuario.

Esta skill son instrucciones, no herramientas. Para actuar sobre OBS y KickBot hacen falta los conectores correspondientes (ver sección 2). Si faltan, guía al usuario para añadirlos en lugar de improvisar.

## 1. Reglas de seguridad (obligatorias)

1. **Nunca pidas contraseñas, claves de API ni tokens por el chat.** Las credenciales se escriben solo en la pantalla de inicio de sesión del servicio o en los ajustes del conector. Si el usuario las pega por su cuenta, no las repitas, no las guardes y recomiéndale cambiarlas.
2. **Los enlaces de widgets (overlay URL) son secretos**: quien los tenga puede mostrar ese widget. No los escribas en archivos, README, commits, memoria ni resúmenes, y no los repitas en el chat. Obtenlos del conector de KickBot cuando los necesites y úsalos solo para crear la fuente en OBS.
3. **Antes de instalar algo**, di qué es, de dónde viene (releases oficiales de GitHub), y pide confirmación. Verifica siempre el SHA-256 y no instales nada sin verificar. No pidas permisos de administrador salvo que sea imprescindible, y nunca desactives antivirus, UAC ni el firewall.
4. **Cuida el directo en vivo.** Antes de cambiar la escena activa, mandar eventos de prueba o tocar fuentes visibles, consulta si hay stream o grabación en curso. Nunca inicies ni detengas el stream o la grabación si no te lo piden. Los eventos de prueba de KickBot pueden verse en el directo real.
5. **Nada destructivo sin confirmación expresa**: borrar escenas, fuentes o widgets. Prefiere ocultar o desactivar antes que borrar.
6. **Un cambio a la vez**: aplica, lee el resultado y confirma al usuario. Dile siempre qué cambiaste y qué dejaste intacto.
7. **No puedes entrar en servicios de terceros** (Streamlabs, Kick, Spotify...). No pidas su contraseña. Guía al usuario para que lo haga él.

## 2. Primera vez: preparación

Haz esta lista en orden y salta lo que ya esté hecho. Explica cada paso en pocas líneas.

### 2.1 Detecta qué tienes
Busca las herramientas disponibles (por ejemplo con `tool_search`): conector de OBS (WebSocket), conector de KickBot y una herramienta para ejecutar comandos en el PC del usuario (por ejemplo Desktop Commander). Dile qué falta y cómo añadirlo.

### 2.2 Instalar plugins de OBS (opcional, recomendado)
`scripts/setup-windows.ps1` instala Advanced Scene Switcher, Move Transition y Downstream Keyer desde sus releases oficiales, verifica el SHA-256 y los copia a `%ProgramData%\obs-studio\plugins` (OBS 31 o superior, sin administrador).

- Primero ejecútalo con `-DryRun` para mostrar qué se descargaría y pide confirmación.
- Si no tienes herramienta de comandos, entrega el contenido del script en un bloque de código para que el usuario lo pegue en PowerShell.
- Al terminar, el usuario debe abrir (o reiniciar) OBS. Los plugins aparecen en: Herramientas › Advanced Scene Switcher, transición «Move», y Vista › Paneles › Downstream Keyer.

### 2.3 Activar OBS WebSocket
Ejecuta `scripts/check-obs-websocket.ps1` (no muestra contraseñas). Si está apagado, guía al usuario: OBS › Herramientas › Ajustes del servidor WebSocket › Habilitar, puerto 4455.
- **Sin clave** (lo más simple en un PC personal): desmarcar «Habilitar autenticación».
- **Con clave**: el usuario la escribe él mismo en los ajustes del conector de OBS (variable `OBS_PASSWORD`). Tú nunca la pides ni la ves.
Después comprueba con `get_scene_list`. Errores y soluciones: `references/troubleshooting.md`.

### 2.4 Conectar KickBot
Pide al usuario que añada el conector personalizado con la URL `https://kickbot.com/api/v1/mcp` (Plugins › Add › Add custom connector, o Ajustes › Conectores) y que inicie sesión en la página de KickBot. No hay nada que pegar en el chat. Luego prueba con `get_account_overview`.

### 2.5 Inventario inicial
Con OBS y KickBot conectados, resume en pocas líneas: escenas y sus fuentes, widgets instalados (chat, alertas, voz), y qué overlays ya existen. Pregunta qué quiere lograr antes de cambiar nada.

## 3. Flujo de trabajo normal

1. Entiende el objetivo (qué ve el espectador y en qué escena).
2. Lee el estado actual (escenas, transformaciones, ajustes) antes de modificar.
3. Aplica el cambio mínimo y vuelve a leer para comprobarlo.
4. Si hace falta ver el resultado, pide al usuario que mire la vista previa de OBS. No supongas que lo ves: una captura base64 no siempre se puede interpretar.
5. Resume lo hecho y ofrece el siguiente ajuste.

## 4. Recetas rápidas

Detalles y valores exactos en `references/obs-recipes.md` (OBS) y `references/kickbot.md` (KickBot).

- **Cámara más cuadrada**: recortar los lados, no estirar. 4:3 → recorte 240 px por lado en una cámara 1920×1080; 1:1 → 420 px por lado.
- **Cámara por encima de todo**: subirla al último índice de la escena y bloquearla.
- **Fondo con otra app (p. ej. Spotify)**: captura de ventana por ejecutable, enviada al índice 0.
- **Chat vertical a un costado**: fuente de navegador de ancho ~420 y alto igual al lienzo, pegada al borde.
- **Alertas**: preferir el widget oficial; si el usuario quiere algo propio, escribir un widget con el constructor de KickBot siguiendo su guía (`get_widget_guide`).
- **Bot de voz**: ajustes de TTS de KickBot o un widget propio con `kb.tts.say` (límite de 6 por minuto).
- **Textos de los mensajes del chat de KickBot** (suscripción, subs regalados, seguidor, KICKs): ofrece al usuario el texto actual en un bloque de código para que lo edite y luego aplícalo tal cual.

## 5. Errores frecuentes

- `10061` al conectar: OBS cerrado o WebSocket apagado. «failed to identify client»: autenticación. `10053`: conexión vieja tras reiniciar OBS, reintentar. Ver `references/troubleshooting.md`.
- Un widget nuevo de KickBot puede quedar en **borrador**: el usuario debe pulsar «Make live» en el editor.
- Si cambias el tamaño de un widget, indica al usuario el nuevo ancho × alto de la fuente de navegador (o actualízalo tú en OBS).
- Los eventos de prueba no siempre aparecen en OBS (por ejemplo el chat de la biblioteca). Una prueba real es más fiable.
- Las fuentes bloqueadas en OBS se pueden cambiar por la API. Vuelve a bloquearlas si estaban bloqueadas.

## 6. Cómo responder

- Frases cortas, sin jerga. Explica con una línea los términos técnicos (crop, bounds, overlay).
- Después de cada cambio: qué hiciste, dónde, y qué debería ver el usuario.
- Si algo no se pudo comprobar, dilo claramente y propón cómo verificarlo.
