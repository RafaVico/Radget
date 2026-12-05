# Radget

Gadgets personalizables para PureBasic, construidos sobre `CanvasGadget`.

- Colores, bordes redondeados o rectos, temas claro, oscuro o personalizados.
- Se usan igual que los gadgets estándar (mismos parámetros, flags y eventos).
- Compatibles con DPI.
- Sin librerías externas: solo comandos de PureBasic, salvo unas pocas llamadas al sistema donde no hay otra forma (orden de apilado de los gadgets en Windows, teclas muertas en macOS).
- Linux, Windows y macOS.

**Estado:** versión **1.0**. Todos los gadgets, el inspector de propiedades y los menús, probados en Linux, Windows y macOS.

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
| `RadListIconGadget` | `ListIconGadget` (informe, iconos grandes, iconos pequeños y lista) |
| `RadCalendarGadget` | `CalendarGadget` (días marcados con `#RadCalendar_Marked`) |
| `RadDateGadget` | `DateGadget` (edición por partes, calendario desplegable, UpDown, CheckBox) |
| `RadEditorGadget` | `EditorGadget` (multilínea, ajuste de línea, deshacer) |
| `RadImageGadget` | `ImageGadget` (más `#RadImage_Fit`) |
| `RadTreeGadget` | `TreeGadget` (más insignias, iconos teñidos y selección suave) |
| `RadContainerGadget` | `ContainerGadget` |
| `RadPanelGadget` | `PanelGadget` |
| `RadScrollAreaGadget` | `ScrollAreaGadget` |
| `RadSplitterGadget` | `SplitterGadget` |
| `RadToggleGadget` | *(nuevo)* interruptor deslizante |
| `RadSegmentGadget` | *(nuevo)* botones agrupados, uno elegido (Mundo / Local, herramientas...) |
| `RadNumberGadget` | *(nuevo)* campo numérico con decimales y etiqueta arrastrable (X / Y / Z) |
| `RadPropertyGadget` | *(nuevo)* inspector de propiedades, compatible con la librería de usuario PropertyGadget |

La referencia completa de funciones, constantes, eventos y atributos está en [`docs/API.md`](docs/API.md).

## Requisitos

- Desarrollado con PureBasic **6.50 beta**, pero es posible que funciones con versiones anteriores.
- Los archivos fuente están en UTF-8 con BOM (necesario para que el IDE y el compilador lean bien los acentos).
- Recomendado: activar *Enable DPI aware executable* en las opciones del compilador.

## Uso

```purebasic
XIncludeFile "Radget.pbi"

RadOpenWindow(0, 0, 0, 300, 100, "Radget", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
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
                                               ; (RadOpenWindow ya lo pone, sin destello)

RadThemeCopy("MiTema", "Light")                ; tema propio a partir de otro
RadThemeSetValue("MiTema", #RadValue_Radius, 0)
RadThemeSetColor("MiTema", #RadColor_Accent, RGB(30, 140, 70))
RadSetGadgetTheme(0, "MiTema")                 ; solo para ese gadget

RadSetGadgetColor(0, #PB_Gadget_BackColor, RGB(255, 230, 150))  ; como SetGadgetColor

RadThemeSetValue("MiTema", #RadValue_FontSize, 11)  ; puntos
RadThemeSetFont("MiTema", "DejaVu Sans")           ; "" = fuente del sistema

RadThemeSave("MiTema", "mitema.radtheme")      ; archivo de texto (preferencias)
Nombre$ = RadThemeLoad("mitema.radtheme")      ; devuelve el nombre del tema cargado
```

`examples/Fase7/Fase7_EditorTemas.pb` es un editor de temas con vista previa: guarda y carga archivos `.radtheme` y copia al portapapeles el código PureBasic que crea el tema. `RadThemeColorName()` / `RadThemeValueName()` dan el nombre de cada color y valor ("Accent", "Radius"...) y `RadThemeGetFont()` la fuente de un tema.

### Estilos

Un estilo cambia solo algunos colores o valores del tema activo del gadget, así que sigue funcionando al cambiar de tema. Se pueden combinar varios separándolos con espacios.

```purebasic
RadSetGadgetStyle(#Ejecutar, "Primary")            ; predefinidos: Primary, Flat, Chip, Card,
RadSetGadgetStyle(#Etiqueta, "Chip Soft")          ;   Dashed, Muted, Soft, Caption, Key, Square
RadSetGadgetStyle(#Vista, "Chip Square")           ; Square = esquinas rectas (encima de una vista 3D)
RadSetGadgetStyle(#Tarjeta, "Card")                ; un Container con fondo #RadColor_Surface

RadStyleSetColorRef("Ok", #RadColor_Text, #RadColor_Success)       ; color de otro color del tema
RadStyleSetColorMix("Tinte", #RadColor_Control, #RadColor_Accent, #RadColor_Control, 20)
RadStyleSetColor("Aviso", #RadColor_Text, RGB(200, 120, 0), "Light")  ; solo para el tema Light
RadStyleSetValue("Redondo", #RadValue_Radius, #RadRadius_Pill)
RadStyleSetValue("Rayas", #RadValue_BorderStyle, #RadBorder_Dashed)
RadStyleSetFont("Mono", "DejaVu Sans Mono")        ; tamaño: #RadValue_FontSize del estilo o del tema
```

Colores del tema añadidos en la 0.6.5: `#RadColor_Surface` (fondo de contenedores con borde o estilo, y del Panel), `#RadColor_TextMuted`, `#RadColor_Success`, `#RadColor_Warning`, `#RadColor_Danger`. Valor nuevo: `#RadValue_BorderStyle` (`#RadBorder_Solid`, `_Dashed`, `_Dotted`).

### Iconos y colores de elementos

```purebasic
RadSetGadgetIcon(#Buscar, #ImgLupa, #RadIcon_Tint, 14)    ; Button, String y Text
RadSetGadgetIcon(#Siguiente, #ImgFlecha, #RadIcon_Tint | #RadIcon_Right)
RadSetGadgetIcon(#Boton, #PB_Default)                    ; quitar el icono
RadAddGadgetItem(#Panel, -1, "Escena", ImageID(#ImgCubo)) ; pestañas con imagen, como el estándar
RadSetGadgetItemImage(#Panel, 0, ImageID(#ImgCarpeta))    ; Panel, ListView, ListIcon
RadSetGadgetItemColor(#Lista, 3, #PB_Gadget_FrontColor, RGB(245, 166, 35))  ; ListView, ListIcon, Tree, ComboBox: color fijo
RadSetGadgetItemThemeColor(#Lista, 4, #PB_Gadget_FrontColor, #RadColor_Danger) ; color del tema: cambia con él
```

- `#RadIcon_Tint` colorea el icono con el color del texto del gadget (cambia con el ratón, al deshabilitar y con el tema); pensado para iconos de un solo color. Sin él, la imagen se dibuja tal cual y se atenúa al deshabilitar.
- El tamaño es en unidades lógicas (0 = altura de línea de la fuente). Para que el icono quede nítido con DPI conviene una imagen más grande que el tamaño de dibujo (p. ej. 32 px para 16).
- Para colorear, Radget necesita el número de imagen (o un ImageID de una imagen con número estático, que busca como en `RadButtonImageGadget`).
- En el ListIcon, `SetGadgetItemColor` colorea toda la fila (el parámetro de columna se acepta).
- `RadSetGadgetItemThemeColor` liga el color del elemento a un color del tema (`#RadColor_*`), que se resuelve al dibujar: al cambiar de tema, cambia. `SetGadgetItemColor` sigue poniendo un color fijo; el último que se pone es el que vale, y `#PB_Default` quita cualquiera de los dos. `GetGadgetItemColor` devuelve el color que se ve; `RadGetGadgetItemThemeColor`, el `#RadColor_*` asignado (-1 si no tiene). Ver `examples/Fase7/Fase7_ColoresTema.pb`.

### Iconos vectoriales

Radget trae 41 iconos propios (`#RadSymbol_*`: archivo, edición, acciones, flechas, estado, ajustes, reproducción…) dibujados en vectorial, sin archivos de imagen. `RadSymbolImage()` los convierte en una imagen al tamaño real de la pantalla, para usarla donde se acepte una imagen; con `#RadIcon_Tint` siguen el color del texto y del tema. Lista y uso en [`docs/API.md`](docs/API.md#iconos-vectoriales-radsymbol_); ejemplo en `examples/Fase7/Fase7_Simbolos.pb`.

```purebasic
RadSetGadgetIcon(#Guardar, RadSymbolImage(#RadSymbol_Save), #RadIcon_Tint)
```

### Variantes

```purebasic
RadSegmentGadget(#Espacio, x, y, 150, 30, #RadSegment_Subtle)   ; también _Fit y _Tint
RadAddGadgetItem(#Espacio, -1, "Mundo") : RadAddGadgetItem(#Espacio, -1, "Local")

RadSetGadgetAttribute(#Panel, #RadPanel_TabStyle, #RadTabs_Pills)  ; _Classic, _Pills, _Underline

RadNumberGadget(#PosX, x, y, 106, 28, -100, 100, 2)              ; mínimo, máximo, decimales
RadSetNumberLabel(#PosX, "X", RGB(240, 90, 90))                  ; arrastrar la etiqueta cambia el valor
RadSetNumberStep(#PosX, 0.5)
RadSetGadgetValue(#PosX, 4.25) : Debug RadGetGadgetValue(#PosX)

RadSetGadgetAttribute(#Vel, #RadTrackBar_Thin, #True)            ; carril fino
RadSetGadgetAttribute(#Vel, #RadTrackBar_ShowValue, #True)       ; valor a la derecha
```

### Piezas para interfaces de editor

```purebasic
; pestañas de documento: botones sueltos, cada uno a su ancho, con punto de "sin guardar"
RadSegmentGadget(#Docs, x, y, w, h, #RadSegment_Plain | #RadSegment_Fit | #RadSegment_Subtle)
RadSetGadgetItemBadge(#Docs, 0, "")                        ; punto (acento); #RadBadge_None lo quita
RadSetGadgetAttribute(#Docs, #RadSegment_Gap, 6)           ; separación
Ancho = RadGetGadgetAttribute(#Docs, #RadSegment_ContentWidth)

; árbol: icono con su propio color y texto normal
RadSetGadgetItemIcon(#Arbol, Elemento, #Imagen, #RadIcon_Tint, RGB(245, 166, 35))

; tecla de un atajo
RadTextGadget(#Tecla, x, y, 56, 22, "Ctrl B", #PB_Text_Border | #PB_Text_Center)
RadSetGadgetStyle(#Tecla, "Key")
```

Ver `examples/Fase7/Fase7_Piezas.pb`.

### Inspector de propiedades

`RadPropertyGadget` es un inspector con filas «etiqueta | editor» agrupadas en separadores plegables: texto, información, números y decimales, combo, casilla, botón, sliders, colores (RGB y RGBA), vectores de 2, 3 y 4 componentes con proporciones bloqueables, archivo, carpeta y recursos con miniatura (se pueden soltar archivos). Tiene las mismas funciones, índices y eventos que la librería de usuario PropertyGadget, y con `RadgetMacros.pbi` se usa con sus mismos nombres. Además sigue el tema, se ve bien con DPI, las etiquetas numéricas se arrastran para cambiar el valor en los tres sistemas, las filas de información crecen en alto si el texto no cabe, y los grupos pueden ser una banda clásica o cajas con esquinas redondeadas.

```purebasic
RadPropertyGadget(#Props, 10, 10, 360, 500)
RadSetGadgetAttribute(#Props, #RadProperty_SeparatorStyle, #RadSeparator_Box)
RadAddPropertySeparator(#Props, "Transformación")
Escala = RadAddPropertyVector3(#Props, "Escala", 1, 1, 1, 2, #RadProperty_Locked)
RadAddPropertySeparator(#Props, "Material")
RadAddPropertyColorAlpha(#Props, "Color", RGBA(80, 160, 255, 255))
RadAddPropertyResource(#Props, "Textura", "", "Imágenes|*.png;*.jpg|Todos|*")
```

Referencia en [`docs/API.md`](docs/API.md#radpropertygadget); ejemplos en `examples/Fase8/` (`Fase8_Mejoras.pb` edita una forma dibujada al momento).

### Menús

Barra de menú, menús emergentes y contextuales con las mismas funciones que los de PureBasic (`RadCreateMenu`, `RadMenuItem`, `RadDisplayPopupMenu`…; con `#RadgetMenus = #True` antes de `RadgetMacros.pbi`, con sus nombres de siempre), los mismos IDs y el mismo `#PB_Event_Menu`. Los dibuja Radget: siguen al tema, se ven bien con DPI, llevan iconos teñidos, atajos alineados, opciones excluyentes que se marcan solas, aparición y resaltado animados, y se manejan con el ratón y el teclado (F10, Alt+letra, flechas). La barra crea debajo un contenedor donde caen los gadgets, así que un programa nativo funciona sin tocar coordenadas. En macOS la barra es la del sistema.

```purebasic
RadCreateImageMenu(0, WindowID(0), #RadMenu_TintIcons)
RadMenuTitle("&Archivo")
RadMenuItem(1, "Guardar", RadSymbolImage(#RadSymbol_Save))
RadSetMenuItemShortcut(0, 1, #PB_Shortcut_Control | #PB_Shortcut_S)   ; texto + atajo
RadSetGadgetPopupMenu(#Lista, #MenuLista)                              ; clic derecho
```

### Demo

`examples/Demo/Demo_Editor.pb` es un prototipo de editor de escenas completo hecho con Radget y una vista 3D de OGRE: pestañas de documento, árbol de escena con iconos de color, vista 3D con piezas flotantes, recursos / registro / consola, inspector con tarjetas (posición, rotación y escala mueven el objeto en 3D) y barra de estado. Con `#Demo3D = #False` funciona sin OGRE.

![Demo del editor de escenas hecha con Radget](docs/images/demo-editor.png)

### Encima de una vista 3D

Los gadgets Radget se pueden poner encima de una vista 3D (`OpenWindowedScreen` con OGRE): se ven sin parpadeo y sin restar fotogramas (probado en Linux, Windows y macOS). Los gadgets nativos pueden quedar debajo de la vista (en Linux). Las esquinas no pueden ser transparentes, así que encima del 3D conviene usar esquinas rectas con el estilo `Square` ("Chip Square", "Card Square"...). Ver `examples/Fase7/Fase7_Superposicion3D.pb`.

### Animaciones

Botones, casillas, opciones, interruptores y barras de progreso cambian con transiciones suaves (ratón encima, pulsado, marcado, valor). El interruptor desliza su botón, la marca de la casilla aparece y se desvanece y el punto de la opción crece. En los segmentos y las pestañas (Pills / Underline) el elegido se desliza hasta el nuevo, y en listas, árboles, segmentos, pestañas y cabeceras del ListIcon el resaltado bajo el ratón aparece y se desvanece. En el ComboBox la flecha se voltea al abrir y cerrar. `SetGadgetState(#Barra, #PB_ProgressBar_Unknown)` pone la barra en estado indeterminado, como el estándar.

```purebasic
RadSetAnimations(#False)        ; todo al instante (el estado indeterminado sigue moviéndose)
RadSetAnimationTime(200)        ; duración de una transición en ms (140 por defecto)
```

Usan un temporizador de la ventana del gadget (número reservado `$5AD00004`) que solo está activo mientras algo se anima.

### Anclajes

Un gadget anclado se recoloca solo cuando su padre (la ventana o el contenedor Radget que lo contiene) cambia de tamaño; no hace falta redimensionar nada en `#PB_Event_SizeWindow`.

```purebasic
RadSetGadgetAnchor(#Buscar, #RadAnchor_Left | #RadAnchor_Right | #RadAnchor_Top)   ; se estira a lo ancho
RadSetGadgetAnchor(#Aceptar, #RadAnchor_Right | #RadAnchor_Bottom)                ; sigue a la esquina
RadSetGadgetAnchor(#Lista, #RadAnchor_All)                                         ; se estira en los dos ejes
RadSetGadgetAnchor(#Aviso, #RadAnchor_HCenter | #RadAnchor_VCenter)                ; queda centrado
```

En cada eje: un borde = se mueve con él; los dos = se estira; `HCenter` / `VCenter` = conserva su centro relativo; ninguno = fijo. Las distancias se toman al llamar a `RadSetGadgetAnchor` y de nuevo con cada `RadResizeGadget`. Funciona en cascada dentro de Container, pestañas de Panel, ScrollArea (respecto al área interior) y en los lados de un Splitter. Los gadgets nativos de PureBasic no se anclan; el tamaño mínimo se controla con `WindowBounds()`.

### Sin borde

Como `#PB_String_BorderLess` y `#PB_Calendar_Borderless`, el flag propio `#RadGadget_BorderLess` crea ListView, ListIcon, Tree y Editor sin borde ni anillo de foco (el foco se ve en el color de la selección); útil dentro de tarjetas o pestañas. En un Container con estilo (`"Card"`...) o con `#PB_Container_Flat` quita solo la línea: conserva el fondo de superficie y las esquinas redondeadas (`#PB_Container_BorderLess` vale 0 en PureBasic y no sirve para esto).

```purebasic
RadTreeGadget(#Escena, 0, 0, 240, 400, #RadGadget_BorderLess)
```

### Fondos heredados

Los gadgets sin fondo propio (textos, casillas, opciones, las esquinas de los botones...) toman el fondo del contenedor Radget que los contiene, o el de la ventana si no están dentro de ninguno. Un Container sin borde ni estilo es transparente. Un gadget con tema propio (`RadSetGadgetTheme`) conserva el fondo de su tema, como antes.

Por defecto los temas usan la fuente del sistema, igual que los gadgets estándar. `SetGadgetFont()` funciona como siempre.

Las formas se dibujan con la librería vectorial (antialiasing, esquinas redondeadas) y los textos con la librería 2D, que usa el motor de texto del sistema y queda tan nítido como en los gadgets nativos.

### Rendimiento

Solo se repinta lo que cambia: el ratón encima, el foco, el cursor y los pasos de las animaciones repintan solo el canvas del gadget, no sus barras ni sus pestañas; los cambios desde el programa se agrupan (ver *Diferencias conocidas*). Para medir:

```purebasic
RadResetDrawStats()
; ... operaciones ...
RadFlushRedraws()
Debug RadGetDrawCount()         ; canvas dibujados
Debug RadGetDrawTime()          ; ms dibujando (aproximado)
```

`examples/Fase7/Fase7_Rendimiento.pb` mide los casos típicos (crear muchos gadgets, cambiar de tema, listas grandes, Editor).

## Estructura

```
Radget.pbi          punto de entrada (módulo Radget)
RadgetMacros.pbi    macros opcionales con los nombres estándar
core/               núcleo: utilidades, DPI, temas, registro y eventos, dibujo
gadgets/            un archivo por gadget
menus/              menús (barra, emergentes y contextuales; fase 9)
tools/simbolos/     definición de los iconos vectoriales y generador de core/Symbols.pbi
examples/           programas de prueba: una carpeta por fase (Fase0…Fase9, Fase55)
                    y Demo/ con la demo del editor de escenas
```

## Diferencias conocidas con los gadgets estándar

- El canvas manda eventos que el gadget estándar no mandaría (`MouseMove`, `MouseEnter`, `KeyDown`, un `LeftClick` al soltar fuera del botón…). Usando `RadEventType()` en lugar de `EventType()` se reciben solo los del gadget estándar; el resto llegan como `#RadEventType_Ignored`. Con `RadgetMacros.pbi`, `EventType()` ya hace esto. `RadSetEventFilter(#False)` desactiva el filtro.
- `RadOptionGadget`: los grupos se forman como en el estándar, pero un gadget **nativo** creado entre dos opciones no corta el grupo (Radget no lo ve). Crear un gadget Radget sí lo corta.
- `RadFrameGadget` está hecho con 4 canvas para no tapar lo que hay dentro. Hay que moverlo/ocultarlo con las funciones `Rad*` (o las macros), y `GadgetHeight()` devuelve solo la altura de la banda del título.
- `RadButtonImageGadget` acepta `ImageID(#Imagen)` como el estándar, y también el número `#Imagen`. Para centrar la imagen a su tamaño Radget necesita el número (`ImageWidth()`/`ImageHeight()` no admiten un ImageID): con un ImageID lo busca entre los números estáticos. Solo si la imagen se creó con `#PB_Any` y se pasa su ImageID no puede encontrarlo y la ajusta a un cuadrado; en ese caso, pasar el número.
- `RadHyperLinkGadget` recibe el foco con Tab y se activa con Espacio/Intro. Con `Color = #PB_Default` usa el color de acento del tema.
- `RadScrollBarGadget` y `RadTrackBarGadget` mandan `#PB_EventType_Change`; `RadSpinGadget` manda `#PB_EventType_Up` / `#PB_EventType_Down`.
- `RadTrackBarGadget` vertical tiene el mínimo abajo.
- Radget usa temporizadores de ventana con los números `$5AD00001` (repetición al mantener pulsado), `$5AD00002` (parpadeo del cursor) y `$5AD00003` (comprobaciones aplazadas), `$5AD00004` (animaciones) y `$5AD00005` (devolver el foco tras Tab). Sus eventos `#PB_Event_Timer` también llegan al bucle; basta con comprobar `EventTimer()`.
- El menú contextual de los campos de texto es un menú emergente de Radget (con el tema del gadget) y usa los identificadores de menú `$5AD0`–`$5AD5`; sus eventos `#PB_Event_Menu` también llegan al bucle. Los textos se cambian con `RadSetEditMenuText()`; `RadSetGadgetPopupMenu()` lo sustituye por un menú propio.
- `RadStringGadget`: `#RadString_ClearButton`, `#RadString_PasswordToggle` y `RadSetGadgetPlaceholder()` son mejoras propias. Al entrar con Tab se selecciona todo el texto.
- `RadListViewGadget` manda `LeftClick` / `LeftDoubleClick` / `RightClick` sobre un elemento y `Change` cuando la selección cambia con el teclado. Busca por la letra inicial al teclear. Con selección múltiple: Ctrl+flechas mueve el cursor y Espacio marca/desmarca (en ClickSelect basta con las flechas). La rueda avanza 1 línea por paso (`RadSetWheelLines()` lo cambia). Su barra de desplazamiento es un `RadScrollBarGadget` interno que se mueve, oculta y libera con la lista (usar las funciones `Rad*` o las macros para moverla).
- `RadComboBoxGadget`: la lista desplegable es una ventana sin borde propia (con el tema). Manda `Change` (y `Focus`/`LostFocus` si es editable). Abre con clic, Alt+Abajo o F4 (y Espacio si no es editable); con el combo cerrado, las flechas cambian la selección. Usa también los eventos propios `#PB_Event_FirstCustomValue + 60001` y `+ 60002`.
- `RadListIconGadget`: solo modo informe. Un clic en la cabecera manda `#RadEventType_ColumnClick` (la columna la da `RadGetGadgetClickedColumn()`); la flecha de orden se pone con `RadSetColumnSort(Gadget, Columna, #RadSort_Ascending / _Descending / _None)` y **el programa ordena los datos**. Las columnas se redimensionan arrastrando el borde en la cabecera. Con `#PB_ListIcon_HeaderDragDrop` se reordenan arrastrando la cabecera (`#RadEventType_ColumnMoved`, atributo `#RadListIcon_ColumnPosition`); los números de columna no cambian, como en el estándar, y la casilla y el icono siguen en la primera columna visible. `Change` al cambiar la selección con el teclado o una casilla. Mayús+rueda desplaza en horizontal.
- Contenedores (`RadContainerGadget`, `RadPanelGadget`, `RadScrollAreaGadget`): se usan como los estándar, pero se cierran con `RadCloseGadgetList()` y se reabren con `RadOpenGadgetList()` (con las macros, `CloseGadgetList()` y `OpenGadgetList()` ya los llaman). Radget necesita su propia pila de listas abiertas porque `UseGadgetList(0)` no distingue la lista de un contenedor de la de la ventana; cerrar un contenedor Radget con el `CloseGadgetList()` nativo deja la pila descolocada y los gadgets siguientes se asignarían a ese contenedor. Los gadgets Radget de dentro heredan el tema del contenedor (`RadSetGadgetTheme`), y se deshabilitan y ocultan con él. Se pueden mezclar gadgets nativos dentro.
- `RadPanelGadget`: cada pestaña es un canvas contenedor colocado sobre la zona de contenido. `RadAddGadgetItem()` cierra la lista de la pestaña anterior y abre la de la nueva; basta un `RadCloseGadgetList()` al final (si no se añade ninguna pestaña no hace falta). Las pestañas reciben el foco con Tab y se cambian con Izquierda/Derecha. Manda `Change` al cambiar de pestaña. Si las pestañas no caben, se estrechan.
- `RadScrollAreaGadget`: la zona visible y el área interior son canvas contenedores; las barras son `RadScrollBarGadget` internos al lado. Rueda sobre el área (Mayús+rueda: horizontal), también encima de los gadgets Radget de dentro que no usan la rueda; encima de un gadget nativo no llega (el canvas no recibe ese evento). Manda `Change` al desplazarse. Los flags de borde se aceptan, pero el aspecto lo da el tema.
- `RadSplitterGadget`: el gadget es el separador; los dos gadgets deben estar en la misma lista que el splitter y se colocan a sus lados (no se reparentan). Moverlo/ocultarlo con `RadResizeGadget()` / `RadHideGadget()` (o las macros). Sin `FirstFixed`/`SecondFixed`, al redimensionar se mantiene la proporción.
- `RadTreeGadget`: como el estándar, el nivel de cada elemento es el último parámetro de `AddGadgetItem` y los índices cuentan también los elementos ocultos en nodos cerrados. `RemoveGadgetItem` quita también los hijos. Manda `Change` al cambiar la selección (ratón o teclado) o una casilla, y `LeftClick` / `LeftDoubleClick` / `RightClick` sobre un elemento. Mejoras: `RadSetGadgetItemBadge` (etiqueta a la derecha), `RadSetGadgetItemIcon` (con `#RadIcon_Tint` toma el color del texto del elemento), el atributo `#RadList_SoftSelect` y arrastrar y soltar elementos dentro del árbol (`#RadTree_DragDrop`, evento `#RadEventType_ItemDrop`; Radget no mueve nada: el programa decide y usa `RadMoveTreeItem`). En vez de las líneas clásicas dibuja guías de nivel (`#PB_Tree_NoLines` las quita).
- `RadCalendarGadget` / `RadDateGadget`: textos en español por defecto y semana desde el lunes (`RadSetCalendarText`, `RadSetCalendarFirstDay`). PureBasic quitó `#PB_Calendar_Bold` en la 6.1x; para marcar días se usa `SetGadgetItemState(#Cal, Fecha, #RadCalendar_Marked)` (punto bajo el número). El calendario desplegable del Date es una ventana sin borde propia y usa los eventos `#PB_Event_FirstCustomValue + 60003` y `+ 60004`. Solo mandan `Change`.
- `RadEditorGadget`: el texto se guarda con saltos `#LF$` (al escribir se aceptan `#CRLF$` y `#CR$`). Tab pasa al gadget siguiente en lugar de escribir un tabulador. Solo un estilo de texto (sin formato enriquecido). `#PB_Editor_ReadOnly` y `#PB_Editor_WordWrap` funcionan como flags y como atributos.
- `RadGadgetToolTip()` (o `GadgetToolTip()` con las macros) usa la ayuda nativa del sistema; en los gadgets de varias partes (Frame) la pone en todas.
- Tab: en GTK el canvas no recibe Tab (el sistema la usa para pasar al control siguiente por su posición en pantalla). Mientras el foco está en un gadget Radget, Radget pone en su ventana atajos de teclado para Tab y Mayús+Tab (identificadores de menú `$5AD8` y `$5AD9`; sus `#PB_Event_Menu` también llegan al bucle) y elige el gadget siguiente por orden de creación (solo entre gadgets Radget; los nativos se alcanzan con el ratón o con Tab desde otro nativo). Al pasar el foco a un gadget nativo los quita. Un atajo propio del programa con Tab en esa ventana se pierde. `RadSetTabNavigation(#False)` los desactiva (salvo para editar celdas del ListIcon).
- `RadListIconGadget` en modos de iconos (`#PB_ListIcon_DisplayMode`): se ve la primera columna, sin cabecera ni casillas; las flechas se mueven por la rejilla.
- Los cambios hechos desde el programa (crear un gadget, `SetGadgetText`, `SetGadgetState`, `SetGadgetAttribute`, fuente, colores, estilos, iconos, temas, `AddGadgetItem`, `RemoveGadgetItem`...) se dibujan una sola vez, cuando el programa vuelve a procesar eventos, aunque se hagan varios seguidos. Para ello Radget envía un evento propio (`#PB_Event_FirstCustomValue + 60000`) que también llega al bucle y se puede ignorar; lo mismo con `+ 60005` (devolver el foco a un gadget tras los eventos ya encolados). `RadFlushRedraws()` dibuja ya lo pendiente (p. ej. dentro de un bucle largo que llama a `WindowEvent()` por su cuenta). `RadResizeGadget`, `RadHideGadget` y `RadSetGlobalTheme` siguen dibujando en el momento.
- Windows: el sistema manda la rueda del ratón al gadget que tiene el foco, no al que está debajo. Radget la pasa al gadget Radget que está bajo el ratón, pero si el foco está en un gadget nativo (o en ninguno), la rueda no llega a los gadgets Radget.
- Windows: cada gadget Radget se pone delante de los demás al crearlo, así que, como en Linux y macOS, si dos gadgets se solapan queda delante el último creado. Desde un gadget nativo, Tab sigue ese orden del sistema.
- Al cerrar una ventana conviene liberar los gadgets con `RadFreeGadget()` (o `FreeGadget()` con las macros) para liberar su memoria interna.
- Blanco en ejecutables de 32 bits: `RGBA(255, 255, 255, 255)` vale -1, igual que `#PB_Default`, así que pasado tal cual se entiende como "color del tema". Para un blanco opaco, usar `RGB(255, 255, 255)`. Internamente, Radget guarda ese blanco con alfa 254 (a la vista es igual), y `RadThemeGetColor` lo devuelve así. En 64 bits no pasa.

## Licencia

MIT. Ver [LICENSE](LICENSE).

## Anexo: desarrollo con ayuda de IA

El código y la documentación de Radget se han desarrollado con la ayuda de Claude, el asistente de IA de Anthropic. El planteamiento, las decisiones de diseño y las pruebas en Linux, Windows y macOS son del autor, que ha revisado y probado cada cambio antes de incorporarlo.
