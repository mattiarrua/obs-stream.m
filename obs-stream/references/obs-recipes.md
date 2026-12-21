# Recetas de OBS

Lee este archivo cuando vayas a cambiar escenas, fuentes o la cámara. Los nombres de las herramientas son los habituales de un conector de OBS WebSocket; búscalos con `tool_search` si no los tienes cargados.

## Herramientas que se usan casi siempre

| Para qué | Herramienta |
|---|---|
| Escenas y escena activa | `get_scene_list` |
| Fuentes de una escena | `get_scene_item_list` |
| Leer / cambiar posición, tamaño, recorte | `get_scene_item_transform`, `set_scene_item_transform` |
| Crear una fuente nueva | `create_input` |
| Añadir una fuente que ya existe a otra escena | `create_scene_item` |
| Orden de capas | `set_scene_item_index` (0 = abajo del todo) |
| Mostrar / ocultar | `set_scene_item_enabled` |
| Bloquear / desbloquear | `set_scene_item_locked` |
| Ajustes de una fuente (URL, ancho, alto) | `get_input_settings`, `set_input_settings` |
| Botones de propiedades (recargar navegador) | `press_input_properties_button` |
| Captura de una fuente | `get_source_screenshot` |
| ¿Hay directo o grabación? | `get_stream_status`, `get_record_status` |
| Tamaño del lienzo | `get_video_settings` |

Antes de poner posiciones, comprueba el tamaño del lienzo (normalmente 1920×1080). Si es otro, ajusta todas las cifras.

## Cámara en otro formato (recorte, no estiramiento)

Para no deformar la imagen se recorta la fuente. Fórmula, con una cámara de ancho `W` y alto `H`:

```
recorte por lado = (W - H × relación) / 2
```

| Cámara 1920×1080 | Relación | Recorte izquierdo y derecho |
|---|---|---|
| Original | 16:9 | 0 |
| Un poco más cuadrada | 4:3 | 240 px cada lado |
| Cuadrada | 1:1 | 420 px cada lado |

- Envía solo los campos que cambias: `cropLeft`, `cropRight` (y tamaño si hace falta).
- Con límites (`bounds`) de tipo `OBS_BOUNDS_SCALE_INNER`, pon un ancho × alto con la misma relación que el recorte (por ejemplo 640×480 para 4:3, 540×540 para 1:1). Así la imagen llena el recuadro sin franjas.
- **Efecto espejo**: una escala X negativa (`scaleX < 0`) es un espejo. No envíes `scaleX` si no quieres cambiarlo.
- Con escala negativa y alineación arriba-izquierda, el elemento se extiende hacia la izquierda de `positionX`. Después de cambiar el recorte, lee la transformación y pide al usuario que mire la vista previa por si se movió.
- El usuario puede mover las fuentes a mano entre una consulta y otra. Lee la posición antes de tocarla y respeta la que tenga.

## Cámara por encima de todo

1. Sube la fuente al último índice de la escena (`set_scene_item_index` con el índice más alto).
2. Bloquéala (`set_scene_item_locked`) si el usuario lo pide.

Cuidado en escenas con alertas o chat: subir la cámara puede tapar las alertas. Pregunta antes.

## Fondo con la ventana de otra app (por ejemplo Spotify)

1. Para listar ventanas abiertas, lee `get_input_properties_list_property_items` sobre una captura de ventana existente, propiedad `window`. Si no hay ninguna, crea una primero.
2. La ventana tiene que estar visible. Si está minimizada, en la bandeja o abierta con otros permisos (por ejemplo como administrador), no aparece.
3. Crea la fuente con `create_input` (tipo `window_capture`). El valor de `window` tiene la forma `titulo:clase:ejecutable`.
4. Para apps cuyo título cambia (como un reproductor de música), usa `priority: 2` para que OBS busque por ejecutable y no por título.
5. Envíala al fondo con `set_scene_item_index` en 0.
6. Para que llene el lienzo: `boundsType: OBS_BOUNDS_SCALE_OUTER`, `boundsWidth/boundsHeight` igual que el lienzo, `cropToBounds: true`, posición 0,0.

## Fuentes de navegador (chat, alertas, widgets)

- El tamaño ancho × alto de la fuente debe coincidir con el del widget.
- Para recargar sin caché: `press_input_properties_button` con la propiedad `refreshnocache`.
- Una fuente se puede añadir a varias escenas con `create_scene_item`: es la misma fuente, así que solo hay una instancia en ejecución.
- Los widgets solo funcionan mientras OBS los tiene cargados. Si cambias de escena y la fuente no está en la nueva, deja de recibir eventos.

## Chat vertical al costado

- Ancho ≈ 420, alto = alto del lienzo, escala 1.
- Posición `x = ancho del lienzo - 420`, `y = 0`, alineación arriba-izquierda.
- Revisa que no tape alertas, cámara ni la zona principal del juego.

## Plugins de OBS que instala la skill

- **Advanced Scene Switcher**: reglas automáticas (cambiar de escena, mostrar/ocultar fuentes según condiciones). Menú: Herramientas › Advanced Scene Switcher.
- **Move Transition**: transiciones y filtros que mueven fuentes con animación. Se añade con «+» en Transiciones de escena.
- **Downstream Keyer**: capas que se mantienen sobre cualquier escena (por ejemplo las alertas). Vista › Paneles › Downstream Keyer.

## Ocultar antes que borrar

Cuando el usuario cambia de servicio (por ejemplo de unas alertas a otras), oculta la fuente vieja con `set_scene_item_enabled`. Así conserva el enlace y puede volver atrás. Borra solo con confirmación explícita.
