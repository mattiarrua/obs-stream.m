# obs-stream

Una skill de Claude para streamers de **Kick** y **YouTube** que usan **OBS Studio** y **KickBot**.

Con ella, Claude te ayuda a montar y mantener tu directo: escenas, cámara, chat, alertas, bot de voz y plugins, explicándote cada paso y pidiendo confirmación antes de tocar nada importante.

> *English:* a Claude skill that helps Kick/YouTube streamers set up OBS Studio scenes, camera framing, chat and alert overlays, TTS voice and OBS plugins through OBS WebSocket and the KickBot connector. Windows only.

## Qué puede hacer

- Leer y ordenar tus **escenas y fuentes** de OBS.
- Dejar la cámara en el formato que quieras (4:3, cuadrada...) **recortando**, sin deformarla.
- Poner el **chat** en vertical a un costado y las **alertas** con fondo transparente y del tamaño que prefieras.
- Crear o editar **alertas propias** con el constructor de widgets de KickBot (seguidores, subs, subs regalados, KICKs, propinas y raids).
- Configurar el **bot de voz**: que hable con seguidores y donaciones y que lea el chat cada cierto tiempo sin repetir mensajes ni personas.
- Cambiar los **textos de los mensajes del chat** de KickBot.
- Poner de fondo la ventana de otra app, como Spotify.
- Instalar tres plugins de OBS: **Advanced Scene Switcher**, **Move Transition** y **Downstream Keyer**.

## Requisitos

- Windows 10 u 11 de 64 bits.
- OBS Studio 31 o superior.
- Una cuenta de Claude con acceso a skills y conectores.
- Un conector de **OBS** (por WebSocket) activo en Claude.
- Una cuenta de **KickBot** (https://kickbot.com).
- Opcional: una herramienta que ejecute comandos en tu PC (por ejemplo Desktop Commander), para que Claude instale los plugins por ti.

## Instalación

1. Descarga `obs-stream.skill` desde la sección **Releases** de este repositorio (o comprime la carpeta `obs-stream/` en un ZIP).
2. En claude.ai abre **Plugins**, pulsa **Add** y elige **Upload plugin**. También acepta skills en ZIP. La ubicación exacta del menú puede variar según tu plan.
3. Activa la skill y abre un chat nuevo.

## Primer uso

Escribe algo como: *«Quiero configurar mi OBS para directos en Kick»*. Claude seguirá este orden:

1. **Detecta** qué conectores y herramientas tienes y te dice cuáles faltan.
2. **Instala los plugins** de OBS (opcional). Primero te muestra qué descargaría y espera tu confirmación.
3. **Activa OBS WebSocket** y comprueba la conexión.
4. **Conecta KickBot**: añades el conector personalizado `https://kickbot.com/api/v1/mcp` e inicias sesión en la página de KickBot.
5. **Hace un inventario** de tus escenas y widgets y te pregunta qué quieres lograr.

### Qué te va a pedir y qué no

| Sí | No |
|---|---|
| Que abras OBS y actives el WebSocket | Tu contraseña de OBS, de Kick o de KickBot por el chat |
| Que añadas el conector de KickBot y inicies sesión tú | Tus claves de API o tokens |
| Confirmación antes de instalar o borrar | Permisos de administrador sin una razón clara |

Si tu OBS usa contraseña de WebSocket, la escribes tú en los ajustes del conector de OBS. Claude no la ve.

## Seguridad y privacidad

- Los enlaces de tus widgets (overlay URL) son secretos. La skill no los escribe en archivos ni los repite.
- Los plugins se descargan de los **releases oficiales en GitHub** y se verifica su **SHA-256**. Si no se puede verificar, no se instalan.
- La skill no desactiva antivirus, UAC ni firewall.
- No inicia ni detiene tu stream o grabación sin que se lo pidas, y pregunta antes de mandar eventos de prueba si estás en directo.
- Antes de borrar algo prefiere ocultarlo.

## Contenido del repositorio

```
obs-stream/
├── SKILL.md                      Instrucciones principales para Claude
├── scripts/
│   ├── setup-windows.ps1         Instala los 3 plugins (verifica SHA-256)
│   └── check-obs-websocket.ps1   Comprueba el WebSocket sin mostrar claves
└── references/
    ├── obs-recipes.md            Recetas de OBS (cámara, capas, ventanas...)
    ├── kickbot.md                Widgets, alertas, chat y voz de KickBot
    └── troubleshooting.md        Errores de conexión y soluciones
```

Para probar el instalador sin cambiar nada:

```powershell
powershell -ExecutionPolicy Bypass -File .\obs-stream\scripts\setup-windows.ps1 -DryRun
```

## Estado del proyecto

Versión 0.1.0. El instalador reutiliza el mismo proceso que se probó a mano con OBS 33, pero el script completo no se ha ejecutado de principio a fin en muchas máquinas. Si encuentras un fallo, abre un *issue* con el mensaje de error (sin claves ni enlaces).

## Avisos

- Proyecto no oficial. No está afiliado a OBS Project, KickBot, Kick ni Anthropic.
- Los plugins son de terceros y tienen sus propias licencias (en sus repositorios). Esta skill **no los redistribuye**: los descarga desde sus páginas oficiales.
- «Claude» es una marca de Anthropic; «OBS», «Kick» y «KickBot» pertenecen a sus dueños.

## Contribuir

Las mejoras son bienvenidas: abre un *issue* o un *pull request*. No incluyas claves, enlaces de widgets ni datos personales en ningún commit.

## Licencia

MIT. Ver [LICENSE](LICENSE).
