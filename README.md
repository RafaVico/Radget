# Radget

Gadgets personalizables para PureBasic, construidos sobre `CanvasGadget`.

- Colores, bordes redondeados o rectos, temas claro, oscuro o personalizados.
- Se usan igual que los gadgets estándar (mismos parámetros, flags y eventos).
- Compatibles con DPI.
- Sin librerías ni APIs externas: solo comandos de PureBasic.
- Linux, Windows y macOS.

**Estado:** fase 5 (contenedores, en pruebas). Ver la hoja de ruta en el proyecto.

| Radget | Equivale a |
|---|---|
| `RadButtonGadget` | `ButtonGadget` (incluye `#PB_Button_MultiLine`) |
| `RadButtonImageGadget` | `ButtonImageGadget` |
| `RadCheckBoxGadget` | `CheckBoxGadget` (incluye tres estados) |
| `RadOptionGadget` | `OptionGadget` |
| `RadTextGadget` | `TextGadget` |
| `RadFrameGadget` | `FrameGadget` |
| `RadHyperLinkGadget` | `HyperLinkGadget` |
| `RadProgressBarGadget` | `ProgressBarGadget` |
| `RadScrollBarGadget` | `ScrollBarGadget` |
| `RadTrackBarGadget` | `TrackBarGadget` |
| `RadSpinGadget` | `SpinGadget` |
| `RadStringGadget` | `StringGadget` (más texto de sugerencia, botón borrar y ver contraseña) |
| `RadListViewGadget` | `ListViewGadget` |
| `RadComboBoxGadget` | `ComboBoxGadget` (editable o no, con iconos) |
| `RadListIconGadget` | `ListIconGadget` (modo informe) |
| `RadContainerGadget` | `ContainerGadget` |
| `RadPanelGadget` | `PanelGadget` |
| `RadScrollAreaGadget` | `ScrollAreaGadget` |
| `RadSplitterGadget` | `SplitterGadget` |
| `RadToggleGadget` | *(nuevo)* interruptor deslizante |

## Requisitos

- PureBasic **6.50** o superior.
- Los archivos fuente están en UTF-8 con BOM (necesario para que el IDE y el compilador lean bien los acentos).
- Recomendado: activar *Enable DPI aware executable* en las opciones del compilador.

## Uso

```purebasic
XIncludeFile "Radget.pbi"

OpenWindow(0, 0, 0, 300, 100, "Radget", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(0)
RadButtonGadget(0, 10, 10, 150, 32, "Aceptar", #PB_Button_Default)

Repeat
  Event = WaitWindowEvent()
  If Event = #PB_Event_Gadget And EventGadget() = 0 And RadEventType() = #PB_EventType_LeftClick
    Debug "Pulsado"
  EndIf
Until Event = #PB_Event_CloseWindow
```

### Usar los nombres estándar

Incluyendo además `RadgetMacros.pbi`, el código existente pasa a usar Radget sin cambios:

```purebasic
XIncludeFile "Radget.pbi"
XIncludeFile "RadgetMacros.pbi"

ButtonGadget(0, 10, 10, 150, 32, "Aceptar")   ; ahora es un RadButtonGadget
```

Las funciones genéricas (`SetGadgetText`, `DisableGadget`, …) detectan si el gadget es Radget y, si no lo es, llaman al comando nativo.

### Temas

```purebasic
RadSetGlobalTheme("Dark")                      ; "Light" (por defecto) o "Dark"
RadApplyThemeToWindow(0)                       ; color de fondo de la ventana

RadThemeCopy("MiTema", "Light")                ; tema propio a partir de otro
RadThemeSetValue("MiTema", #RadValue_Radius, 0)
RadThemeSetColor("MiTema", #RadColor_Accent, RGB(30, 140, 70))
RadSetGadgetTheme(0, "MiTema")                 ; solo para ese gadget

RadSetGadgetColor(0, #PB_Gadget_BackColor, RGB(255, 230, 150))  ; como SetGadgetColor

RadThemeSetValue("MiTema", #RadValue_FontSize, 11)  ; puntos
RadThemeSetFont("MiTema", "DejaVu Sans")           ; "" = fuente del sistema
```

Por defecto los temas usan la fuente del sistema, igual que los gadgets estándar. `SetGadgetFont()` funciona como siempre.

Las formas se dibujan con la librería vectorial (antialiasing, esquinas redondeadas) y los textos con la librería 2D, que usa el motor de texto del sistema y queda tan nítido como en los gadgets nativos.

## Estructura

```
Radget.pbi          punto de entrada (módulo Radget)
RadgetMacros.pbi    macros opcionales con los nombres estándar
core/               núcleo: utilidades, DPI, temas, registro y eventos, dibujo
gadgets/            un archivo por gadget
examples/           programas de prueba
```

## Diferencias conocidas con los gadgets estándar

- El canvas manda eventos que el gadget estándar no mandaría (`MouseMove`, `MouseEnter`, `KeyDown`, un `LeftClick` al soltar fuera del botón…). Usando `RadEventType()` en lugar de `EventType()` se reciben solo los del gadget estándar; el resto llegan como `#RadEventType_Ignored`. Con `RadgetMacros.pbi`, `EventType()` ya hace esto. `RadSetEventFilter(#False)` desactiva el filtro.
- `RadOptionGadget`: los grupos se forman como en el estándar, pero un gadget **nativo** creado entre dos opciones no corta el grupo (Radget no lo ve). Crear un gadget Radget sí lo corta.
- `RadFrameGadget` está hecho con 4 canvas para no tapar lo que hay dentro. Hay que moverlo/ocultarlo con las funciones `Rad*` (o las macros), y `GadgetHeight()` devuelve solo la altura de la banda del título.
- `RadButtonImageGadget` acepta `ImageID(#Imagen)` como el estándar, y también el número `#Imagen`. Para centrar la imagen a su tamaño Radget necesita el número (`ImageWidth()`/`ImageHeight()` no admiten un ImageID): con un ImageID lo busca entre los números estáticos. Solo si la imagen se creó con `#PB_Any` y se pasa su ImageID no puede encontrarlo y la ajusta a un cuadrado; en ese caso, pasar el número.
- `RadHyperLinkGadget` recibe el foco con Tab y se activa con Espacio/Intro. Con `Color = #PB_Default` usa el color de acento del tema.
- `RadScrollBarGadget` y `RadTrackBarGadget` mandan `#PB_EventType_Change`; `RadSpinGadget` manda `#PB_EventType_Up` / `#PB_EventType_Down`.
- `RadTrackBarGadget` vertical tiene el mínimo abajo.
- Radget usa temporizadores de ventana con los números `$5AD00001` (repetición al mantener pulsado), `$5AD00002` (parpadeo del cursor) y `$5AD00003` (comprobaciones aplazadas). Sus eventos `#PB_Event_Timer` también llegan al bucle; basta con comprobar `EventTimer()`.
- El menú contextual de los campos de texto es nativo (`CreatePopupMenu`) y usa los identificadores de menú `$5AD0`–`$5AD5`; sus eventos `#PB_Event_Menu` también llegan al bucle. Los textos se cambian con `RadSetEditMenuText()`.
- `RadStringGadget`: `#RadString_ClearButton`, `#RadString_PasswordToggle` y `RadSetGadgetPlaceholder()` son mejoras propias. Al entrar con Tab se selecciona todo el texto.
- `RadListViewGadget` manda `LeftClick` / `LeftDoubleClick` / `RightClick` sobre un elemento y `Change` cuando la selección cambia con el teclado. Busca por la letra inicial al teclear. Con selección múltiple: Ctrl+flechas mueve el cursor y Espacio marca/desmarca (en ClickSelect basta con las flechas). La rueda avanza 1 línea por paso (`RadSetWheelLines()` lo cambia). Su barra de desplazamiento es un `RadScrollBarGadget` interno que se mueve, oculta y libera con la lista (usar las funciones `Rad*` o las macros para moverla).
- `RadComboBoxGadget`: la lista desplegable es una ventana sin borde propia (con el tema). Manda `Change` (y `Focus`/`LostFocus` si es editable). Abre con clic, Alt+Abajo o F4 (y Espacio si no es editable); con el combo cerrado, las flechas cambian la selección. Usa también los eventos propios `#PB_Event_FirstCustomValue + 60001` y `+ 60002`.
- `RadListIconGadget`: solo modo informe. Un clic en la cabecera manda `#RadEventType_ColumnClick` (la columna la da `RadGetGadgetClickedColumn()`); la flecha de orden se pone con `RadSetColumnSort(Gadget, Columna, #RadSort_Ascending / _Descending / _None)` y **el programa ordena los datos**. Las columnas se redimensionan arrastrando el borde en la cabecera. `Change` al cambiar la selección con el teclado o una casilla. Mayús+rueda desplaza en horizontal.
- Contenedores (`RadContainerGadget`, `RadPanelGadget`, `RadScrollAreaGadget`): se usan como los estándar, pero se cierran con `RadCloseGadgetList()` y se reabren con `RadOpenGadgetList()` (con las macros, `CloseGadgetList()` y `OpenGadgetList()` ya los llaman). Radget necesita su propia pila de listas abiertas porque `UseGadgetList(0)` no distingue la lista de un contenedor de la de la ventana; cerrar un contenedor Radget con el `CloseGadgetList()` nativo deja la pila descolocada y los gadgets siguientes se asignarían a ese contenedor. Los gadgets Radget de dentro heredan el tema del contenedor (`RadSetGadgetTheme`), y se deshabilitan y ocultan con él. Se pueden mezclar gadgets nativos dentro.
- `RadPanelGadget`: cada pestaña es un canvas contenedor colocado sobre la zona de contenido. `RadAddGadgetItem()` cierra la lista de la pestaña anterior y abre la de la nueva; basta un `RadCloseGadgetList()` al final (si no se añade ninguna pestaña no hace falta). Las pestañas reciben el foco con Tab y se cambian con Izquierda/Derecha. Manda `Change` al cambiar de pestaña. Si las pestañas no caben, se estrechan.
- `RadScrollAreaGadget`: la zona visible y el área interior son canvas contenedores; las barras son `RadScrollBarGadget` internos al lado. Rueda sobre el área (Mayús+rueda: horizontal), también encima de los gadgets Radget de dentro que no usan la rueda; encima de un gadget nativo no llega (el canvas no recibe ese evento). Manda `Change` al desplazarse. Los flags de borde se aceptan, pero el aspecto lo da el tema.
- `RadSplitterGadget`: el gadget es el separador; los dos gadgets deben estar en la misma lista que el splitter y se colocan a sus lados (no se reparentan). Moverlo/ocultarlo con `RadResizeGadget()` / `RadHideGadget()` (o las macros). Sin `FirstFixed`/`SecondFixed`, al redimensionar se mantiene la proporción.
- Las operaciones con elementos (`AddGadgetItem`, `RemoveGadgetItem`...) redibujan la lista una sola vez, cuando el programa vuelve a procesar eventos. Para ello Radget envía un evento propio (`#PB_Event_FirstCustomValue + 60000`) que también llega al bucle y se puede ignorar.
- Al cerrar una ventana conviene liberar los gadgets con `RadFreeGadget()` (o `FreeGadget()` con las macros) para liberar su memoria interna.

## Licencia

MIT. Ver [LICENSE](LICENSE).
