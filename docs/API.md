# Radget — Referencia de la API

Versión **1.0**. Funciones, constantes y eventos públicos del módulo `Radget`, ordenados por temas y gadgets.

Convenciones de esta referencia:

- Los parámetros entre corchetes `[ ]` son opcionales.
- Las medidas (posición, tamaño, radios, márgenes, tamaños de icono) van en **unidades lógicas**, como en PureBasic. Radget las escala según el DPI.
- Los colores se pasan como `RGB()` o `RGBA()`, los opacos no llevan alfa. `#PB_Default` vuelve al color del tema. En 32 bits, el blanco opaco se pasa con `RGB(255, 255, 255)` (ver [Diferencias](#15-diferencias-con-los-gadgets-estándar)).
- Las funciones con un número de gadget aceptan también gadgets **nativos**. Las genéricas (`RadSetGadgetText`, `RadHideGadget`…) llaman al comando estándar.

## Índice

1. [Primeros pasos](#1-primeros-pasos)
2. [Macros con los gadgets nativos](#2-macros-con-los-gadgets-nativos)
3. [Eventos](#3-eventos)
4. [Temas](#4-temas)
5. [Estilos](#5-estilos)
6. [Funciones genéricas](#6-funciones-genéricas)
7. [Iconos, insignias y colores de elementos](#7-iconos-insignias-y-colores-de-elementos)
8. [Anclajes](#8-anclajes)
9. [Animaciones](#9-animaciones)
10. [Navegación con Tab](#10-navegación-con-tab)
11. [Dibujo y rendimiento](#11-dibujo-y-rendimiento)
12. [Identificadores que usa Radget](#12-identificadores-que-usa-radget)
13. [Gadgets](#13-gadgets)
14. [Menús](#14-menús)
15. [Diferencias con los gadgets estándar](#15-diferencias-con-los-gadgets-estándar)

---

## 1. Primeros pasos

```purebasic
XIncludeFile "Radget.pbi"
UseModule Radget                    ; o anteponer Radget:: a cada nombre

RadOpenWindow(0, 0, 0, 320, 120, "Radget", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
                                    ; fondo del tema; aparece ya pintada
RadButtonGadget(1, 10, 10, 150, 32, "Aceptar", #PB_Button_Default)

Repeat
  Event = WaitWindowEvent()
  If Event = #PB_Event_Gadget And EventGadget() = 1 And RadEventType() = #PB_EventType_LeftClick
    Debug "Pulsado"
  EndIf
Until Event = #PB_Event_CloseWindow
```

Requisitos:

- PureBasic 6.40 o superior. Es posible que funcione con versiones anteriores, pero no está probado. Puedes cambiar el requisito de versión del compilador en Radget.pbi y probar.
- Archivos fuente en UTF-8 con BOM.
- Recomendado: activar *Enable DPI aware executable* en las opciones del compilador.

Constante `#Radget_Version$`: versión de la librería (`"1.0"`).

---

## 2. Macros con los gadgets nativos

Si se incluye `RadgetMacros.pbi` **después** de `Radget.pbi`, los gadgets nativos de Purebasic pasan a usar Radget. Así se puede convertir un programa existente sin tocar su código:

```purebasic
XIncludeFile "Radget.pbi"
XIncludeFile "RadgetMacros.pbi"
```

Las funciones genéricas detectan si el gadget es Radget. Si no lo es, llaman al comando nativo, así que se pueden mezclar gadgets estándar y Radget. Aunque lo normal es usar Radget para crear interfaces diferentes de las que proporciona el sistema.

| Grupo | Macros ( llaman a la función `Rad*` del mismo nombre, por ejemplo: `RadButtonGadget`) |
|---|---|
| Gadgets | `ButtonGadget`, `ButtonImageGadget`, `CheckBoxGadget`, `OptionGadget`, `TextGadget`, `FrameGadget`, `HyperLinkGadget`, `ProgressBarGadget`, `ScrollBarGadget`, `TrackBarGadget`, `SpinGadget`, `StringGadget`, `ListViewGadget`, `ComboBoxGadget`, `TreeGadget`, `CalendarGadget`, `DateGadget`, `EditorGadget`, `ImageGadget`, `ListIconGadget`, `ContainerGadget`, `PanelGadget`, `ScrollAreaGadget`, `SplitterGadget` |
| Eventos | `EventType()` |
| Texto, estado, atributos | `SetGadgetText`, `GetGadgetText`, `SetGadgetState`, `GetGadgetState`, `SetGadgetAttribute`, `GetGadgetAttribute` |
| Elementos | `AddGadgetItem`, `RemoveGadgetItem`, `ClearGadgetItems`, `CountGadgetItems`, `SetGadgetItemText`, `GetGadgetItemText`, `SetGadgetItemState`, `GetGadgetItemState`, `SetGadgetItemData`, `GetGadgetItemData`, `SetGadgetItemAttribute`, `GetGadgetItemAttribute`, `SetGadgetItemImage`, `SetGadgetItemColor`, `GetGadgetItemColor` |
| Columnas | `AddGadgetColumn`, `RemoveGadgetColumn` |
| Gadget | `DisableGadget`, `HideGadget`, `ResizeGadget`, `SetGadgetFont`, `GetGadgetFont`, `SetGadgetColor`, `GetGadgetColor`, `FreeGadget`, `GadgetToolTip` |
| Listas de gadgets | `OpenGadgetList`, `CloseGadgetList` |
| Inspector de propiedades | Todas las de la librería de usuario PropertyGadget: `PropertyGadget`, `AddProperty*`, `Get/SetProperty*`… (ver [RadPropertyGadget](#radpropertygadget)) |
| Menús (solo con `#RadgetMenus = #True`, ver [Menús](#14-menús)) | `CreateMenu`, `CreateImageMenu`, `CreatePopupMenu`, `CreatePopupImageMenu`, `MenuTitle`, `MenuItem`, `MenuBar`, `OpenSubMenu`, `CloseSubMenu`, `SetMenuItemState`, `GetMenuItemState`, `SetMenuItemText`, `GetMenuItemText`, `SetMenuTitleText`, `GetMenuTitleText`, `DisableMenuItem`, `HideMenu`, `FreeMenu`, `IsMenu`, `MenuID`, `MenuHeight`, `DisplayPopupMenu`, `BindMenuEvent`, `UnbindMenuEvent` |

Las funciones nuevas que no tienen nada equivalente en PureBasic (salvo el inspector de propiedades, que imita una librería de usuario), no tienen macros, y se llaman con su nombre `Rad*`: temas, estilos, iconos, anclajes y gadgets nuevos (`RadToggleGadget`, `RadSegmentGadget`, `RadNumberGadget`).

> `GadgetX()`, `GadgetY()`, `GadgetWidth()`, `GadgetHeight()`, `GadgetID()`, `IsGadget()` y `SetActiveGadget()` funcionan tal cual sobre el canvas del gadget, salvo los casos de varios elementos indicados en cada gadget (Frame).

---

## 3. Eventos

Un canvas manda más eventos que el gadget nativos equivalente: `MouseMove`, `MouseEnter`, `KeyDown`, un `LeftClick` al soltar fuera del botón… `RadEventType()` se usa en lugar de `EventType()`. Devuelve los mismos valores que el gadget nativo y `#RadEventType_Ignored` para el resto.

| Función | Descripción |
|---|---|
| `RadEventType()` | Tipo de evento filtrado del último `#PB_Event_Gadget`. |
| `RadSetEventFilter(State)` | `#False` desactiva el filtro: `RadEventType()` devuelve todos los eventos del canvas. |

Tipos de evento propios definidos para acciones que extienden la funcionalidad de los nuevos gadgets:

| Constante | Valor | Gadget | Cuándo |
|---|---|---|---|
| `#RadEventType_Ignored` | `#PB_EventType_FirstCustomValue + 60000` | todos | evento que el gadget estándar no mandaría |
| `#RadEventType_ColumnClick` | `#PB_EventType_FirstCustomValue + 60001` | ListIcon | clic en una cabecera de columna |
| `#RadEventType_CellChanged` | `#PB_EventType_FirstCustomValue + 60002` | ListIcon | se ha cambiado el texto de una celda |
| `#RadEventType_ColumnMoved` | `#PB_EventType_FirstCustomValue + 60003` | ListIcon | el usuario ha movido una columna arrastrando su cabecera |
| `#RadEventType_ItemDrop` | `#PB_EventType_FirstCustomValue + 60004` | Tree | el usuario ha soltado un elemento arrastrado sobre otro |
| `#RadEventType_ItemButton` | `#PB_EventType_FirstCustomValue + 60005` | ListView, Tree | se ha pulsado un botón de elemento (`RadGetGadgetClickedItem`, `RadGetGadgetClickedButton`) |

---

## 4. Temas

Un tema es un conjunto de colores, valores numéricos y una fuente. Hay dos predefinidos: **`"Light"`** (el global por defecto) y **`"Dark"`**. Se pueden crear otros nuevos copiando uno y cambiando lo que se considere necesario.

### 4.1 Colores (`#RadColor_*`)

| Constante | Clave en archivo | Uso |
|---|---|---|
| `#RadColor_WindowBack` | `WindowBack` | fondo de la ventana (lo que hay detrás de los gadgets) |
| `#RadColor_Text` | `Text` | texto normal |
| `#RadColor_TextDisabled` | `TextDisabled` | texto deshabilitado |
| `#RadColor_Control` | `Control` | relleno de los controles |
| `#RadColor_ControlHover` | `ControlHover` | relleno con el ratón encima |
| `#RadColor_ControlPressed` | `ControlPressed` | relleno pulsado |
| `#RadColor_ControlDisabled` | `ControlDisabled` | relleno deshabilitado |
| `#RadColor_Border` | `Border` | borde normal |
| `#RadColor_BorderHover` | `BorderHover` | borde con el ratón encima |
| `#RadColor_BorderDisabled` | `BorderDisabled` | borde deshabilitado |
| `#RadColor_Accent` | `Accent` | acento: botón por defecto, toggle activo, selección… |
| `#RadColor_AccentHover` | `AccentHover` | acento con el ratón encima |
| `#RadColor_AccentPressed` | `AccentPressed` | acento pulsado |
| `#RadColor_AccentText` | `AccentText` | texto sobre el acento |
| `#RadColor_FocusRing` | `FocusRing` | indicador de foco |
| `#RadColor_Field` | `Field` | fondo de los campos de entrada (String, Spin, Editor…) |
| `#RadColor_Track` | `Track` | pista de ProgressBar, TrackBar y ScrollBar |
| `#RadColor_Surface` | `Surface` | fondo de contenedores con borde o estilo, y del Panel |
| `#RadColor_TextMuted` | `TextMuted` | texto secundario (subtítulos, notas, etiquetas) |
| `#RadColor_Success` | `Success` | estado correcto |
| `#RadColor_Warning` | `Warning` | estado de aviso |
| `#RadColor_Danger` | `Danger` | estado de error o peligro |

`#RadColor_Count` es el número de colores.

### 4.2 Valores (`#RadValue_*`)

Están en unidades lógicas, sin escalar.

| Constante | Clave | Uso |
|---|---|---|
| `#RadValue_Radius` | `Radius` | radio de las esquinas (0 = rectas; `#RadRadius_Pill` = 1000, extremos redondos) |
| `#RadValue_BorderWidth` | `BorderWidth` | grosor del borde |
| `#RadValue_FocusWidth` | `FocusWidth` | grosor del borde con el foco |
| `#RadValue_PaddingX` | `PaddingX` | margen interior horizontal |
| `#RadValue_PaddingY` | `PaddingY` | margen interior vertical |
| `#RadValue_FontSize` | `FontSize` | tamaño en puntos de la fuente del tema (0 = 10) |
| `#RadValue_BorderStyle` | `BorderStyle` | `#RadBorder_Solid`, `#RadBorder_Dashed`, `#RadBorder_Dotted` |

`#RadValue_Count` es el número de valores.

### 4.3 Funciones de temas

| Función | Descripción |
|---|---|
| `RadThemeExists(Name$)` | `#True` si el tema existe. |
| `RadThemeCopy(NewName$, FromName$)` | Crea o sobrescribe `NewName$` como copia de `FromName$`. |
| `RadThemeSetColor(Name$, ColorType, Color)` | Cambia un color del tema. |
| `RadThemeGetColor(Name$, ColorType)` | Lee un color (RGBA). |
| `RadThemeSetValue(Name$, ValueType, Value.d)` | Cambia un valor numérico. |
| `RadThemeGetValue(Name$, ValueType)` | Lee un valor (`.d`). |
| `RadThemeSetFont(Name$, FontName$)` | Fuente del tema por nombre. `""` = fuente del sistema. El tamaño es `#RadValue_FontSize`. |
| `RadThemeGetFont(Name$)` | Nombre de la fuente del tema. |
| `RadThemeColorName(ColorType)` | Nombre de un color: `"Accent"` para `#RadColor_Accent`… |
| `RadThemeValueName(ValueType)` | Nombre de un valor: `"Radius"` para `#RadValue_Radius`… |
| `RadSetGlobalTheme(Name$)` | Tema global, es asignado a todos los gadgets. Si un gadget tiene un tema propio, tiene preferencia sobre el global. Se repinta en el momento. |
| `RadGetGlobalTheme()` | Nombre del tema global. |
| `RadSetGadgetTheme(Gadget, Name$)` | Tema de un gadget. En un contenedor lo heredan los hijos. `""` vuelve al global. |
| `RadGetGadgetTheme(Gadget)` | Tema propio del gadget (`""` si usa el global). |
| `RadApplyThemeToWindow(Window [, Name$])` | Pone `#RadColor_WindowBack` como fondo de la ventana. Sin él, las esquinas redondeadas no se funden con la ventana. `Name$ = ""` usa el tema global. |
| `RadOpenWindow(Window, x, y, Width, Height, Title$ [, Flags [, ParentID]])` | Como `OpenWindow` (mismos parámetros y resultado), con `RadApplyThemeToWindow` ya hecho y **sin destello**: la ventana se abre invisible y aparece cuando sus gadgets están dibujados, al volver al bucle de eventos (como mucho tres pasadas de redibujado). Con `#PB_Window_Invisible` queda oculta y la muestra el programa; con `#PB_Window_Maximize` o `#PB_Window_Minimize` se muestra al momento. Respeta `#PB_Window_NoActivate`. Con `RadgetMacros.pbi`, `OpenWindow` es `RadOpenWindow`. |

Con `OpenWindow` nativo, la ventana se ve un instante con el fondo del sistema (blanco) antes de `RadApplyThemeToWindow`. Los gadgets Radget nuevos, en cualquier ventana, se rellenan al crearse con el fondo que tendrán detrás, así que no se ven en blanco hasta su primer dibujado.

```purebasic
RadThemeCopy("Azul", "Dark")
RadThemeSetColor("Azul", #RadColor_Accent, RGB(40, 120, 220))
RadThemeSetValue("Azul", #RadValue_Radius, 8)
RadSetGlobalTheme("Azul")
RadApplyThemeToWindow(0)
```

### 4.4 Guardar y cargar temas

| Función | Descripción |
|---|---|
| `RadThemeSave(Name$, File$)` | Guarda el tema en un archivo de texto (preferencias de PureBasic). Devuelve `#True` si va bien. Los temas se escriben y leen con las funciones Preference() de Purebasic, por lo tanto hay que tener cuidado de no llamar a estas funciones con un archivo de preferencias abierto, o abrir preferencias en hilos sin tener esto en cuenta. |
| `RadThemeLoad(File$ [, Name$])` | Carga un tema y lo crea o sustituye. Devuelve su nombre, o `""` si no se puede leer. Con `Name$ = ""` usa el nombre guardado en el archivo (o, si falta, el nombre del archivo). Los valores que falten en el archivo se toman de `"Light"`. Repinta los gadgets que ya usan ese tema. |

Cargar un tema no lo activa, hay que aplicarlo:

```purebasic
Name$ = RadThemeLoad("mitema.radtheme")
If Name$
  RadSetGlobalTheme(Name$)        ; o RadSetGadgetTheme(#G, Name$)
  RadApplyThemeToWindow(0)
EndIf
```

Formato del archivo (se puede editar a mano):

```ini
; Tema de Radget 1.0
[Theme]
Name = Azul
Font =
[Colors]
WindowBack = #1E1F22FF        ; #RRGGBBAA
Accent = #2878DCFF
...
[Values]
Radius = 8.00
...
```

`examples/Fase7/Fase7_EditorTemas.pb` es un editor visual de temas: edita todos los colores y valores, guarda y carga, y muestra una vista previa con todos los gadgets y estilos.

---

## 5. Estilos

Un estilo cambia solo algunos colores o valores del tema del gadget, así que sigue funcionando al cambiar de tema. Un gadget puede llevar varios estilos separados por espacios (`"Chip Soft"`). Si chocan, se impone el último.

| Función | Descripción |
|---|---|
| `RadSetGadgetStyle(Gadget, Style$)` | Estilos del gadget, separados por espacios. `""` = ninguno. |
| `RadGetGadgetStyle(Gadget)` | Estilos del gadget. |
| `RadStyleSetColor(Style$, ColorType, Color [, Theme$])` | Color fijo. |
| `RadStyleSetColorRef(Style$, ColorType, FromColorType [, Theme$])` | El color pasa a ser otro color del tema (p. ej. `Control` = `Accent`). |
| `RadStyleSetColorMix(Style$, ColorType, ColorTypeA, ColorTypeB, PercentA.d [, Theme$])` | Mezcla de dos colores del tema: `PercentA` % de A y el resto de B. |
| `RadStyleSetValue(Style$, ValueType, Value.d [, Theme$])` | Valor numérico. |
| `RadStyleSetFont(Style$, FontName$ [, Theme$])` | Fuente por nombre. El tamaño es `#RadValue_FontSize` del estilo o del tema. |
| `RadStyleClear(Style$ [, Theme$])` | Borra lo definido en el estilo. |
| `RadStyleExists(Style$)` | `#True` si el estilo existe. |

`Theme$ = ""` define el estilo para todos los temas. Con un nombre de tema, solo para ese, y tiene prioridad sobre la definición general. Así un estilo puede verse distinto en `"Light"` y en `"Dark"`.

```purebasic
RadStyleSetColorRef("Aviso", #RadColor_Text, #RadColor_Warning)
RadStyleSetColorMix("Aviso", #RadColor_Control, #RadColor_Warning, #RadColor_Control, 15)
RadSetGadgetStyle(#Etiqueta, "Aviso Chip")
```

### Estilos predefinidos

| Estilo | Efecto | Uso típico |
|---|---|---|
| `Primary` | relleno, borde y texto con los colores de acento | botón principal |
| `Flat` | sin fondo ni borde hasta pasar el ratón | botones de barra de herramientas |
| `Chip` | radio de pastilla (extremos redondos) | etiquetas, filtros |
| `Card` | fondo `Control` en lugar de `Surface`, radio 8 | tarjetas (Container) |
| `Dashed` | borde discontinuo, sin fondo | zonas de "soltar aquí", huecos |
| `Muted` | texto secundario | notas |
| `Soft` | tinte suave con el acento, texto de acento | elementos destacados sin llegar a Primary |
| `Caption` | texto secundario | títulos de sección |
| `Key` | radio 4, fuente monoespaciada de 9 pt, texto secundario. En un `RadTextGadget` con `#PB_Text_Border`, fondo `Control`. | tecla de atajo: `"Ctrl B"` |
| `Square` | radio 0 | esquinas rectas. Se combina: `"Chip Square"`, `"Card Square"`. Necesario encima de una vista 3D. |
| `Compact` | margen vertical (`PaddingY`) 2 en lugar de 4 | menús y barra de menú más bajos |
| `Subtle` | `Accent` = `ControlHover` y `AccentText` = `Text` | resaltado gris en los menús en vez del acento |

---

## 6. Funciones genéricas

Equivalen a los comandos estándar. Usándolas con gadgets nativos llaman al comando nativo.

### Gadget

| Función | Descripción |
|---|---|
| `RadIsRadget(Gadget)` | `#True` si el gadget es Radget. |
| `RadSetGadgetText(Gadget, Text$)` / `RadGetGadgetText(Gadget)` | Texto. |
| `RadSetGadgetState(Gadget, State)` / `RadGetGadgetState(Gadget)` | Estado. |
| `RadSetGadgetAttribute(Gadget, Attribute, Value)` / `RadGetGadgetAttribute(Gadget, Attribute)` | Atributos (ver cada gadget). |
| `RadDisableGadget(Gadget, State)` | Deshabilita. En un contenedor, también deshabilita los hijos. |
| `RadHideGadget(Gadget, State)` | Oculta un gadget con todos sus elementos (barras, pestañas, bandas del Frame…). |
| `RadResizeGadget(Gadget, x, y, Width, Height)` | Mueve o redimensiona. `#PB_Ignore` conserva un valor. Recoloca piezas e hijos anclados, y vuelve a medir las distancias de anclaje. |
| `RadSetGadgetFont(Gadget, FontID)` / `RadGetGadgetFont(Gadget)` | Fuente. `#PB_Default` vuelve a la del tema. |
| `RadSetGadgetColor(Gadget, ColorType, Color)` / `RadGetGadgetColor(Gadget, ColorType)` | `#PB_Gadget_FrontColor` / `#PB_Gadget_BackColor`. `#PB_Default` vuelve al tema. Lo que colorea cada uno se indica en cada gadget. |
| `RadGadgetToolTip(Gadget, Text$)` | Ayuda emergente nativa del sistema. |
| `RadRefreshGadget(Gadget)` | Repinta el gadget ya. |
| `RadFreeGadget(Gadget)` | Libera el gadget, sus piezas y su memoria interna. En un contenedor, también libera los hijos. |

### Elementos

| Función | Descripción |
|---|---|
| `RadAddGadgetItem(Gadget, Position, Text$ [, ImageID [, Flags]])` | Añade un elemento (`-1` = al final). Devuelve su índice. `ImageID` admite también el número de imagen. En Tree, `Flags` es el nivel. En Panel, abre la lista de la pestaña nueva. |
| `RadRemoveGadgetItem(Gadget, Item)` | Quita un elemento. |
| `RadClearGadgetItems(Gadget)` | Quita todos los elementos. |
| `RadCountGadgetItems(Gadget)` | Número de elementos. |
| `RadSetGadgetItemText(Gadget, Item, Text$ [, Column])` / `RadGetGadgetItemText(…)` | Texto. ListIcon: `Item = -1` es el título de la columna. |
| `RadSetGadgetItemState(Gadget, Item, State)` / `RadGetGadgetItemState(…)` | Estado del elemento. |
| `RadSetGadgetItemData(Gadget, Item, Value)` / `RadGetGadgetItemData(…)` | Dato del programa asociado. |
| `RadSetGadgetItemAttribute(Gadget, Item, Attribute, Value [, Column])` / `RadGetGadgetItemAttribute(…)` | Atributos de elemento o columna. |
| `RadSetGadgetItemImage(Gadget, Item, ImageID)` | Imagen del elemento. |
| `RadSetGadgetItemColor(Gadget, Item, ColorType, Color [, Column])` / `RadGetGadgetItemColor(…)` | `#PB_Gadget_FrontColor` / `#PB_Gadget_BackColor` de un elemento, color **fijo**. `#PB_Default` lo quita (también uno de tema). `Get` devuelve el color que se ve, ya resuelto con el tema actual, o -1 si no tiene. |
| `RadSetGadgetItemThemeColor(Gadget, Item, ColorType, ThemeColor [, Column])` | Color de elemento **ligado al tema**: `ThemeColor` es un `#RadColor_*` y se resuelve al dibujar, así que cambia con el tema. Sustituye a un color fijo, y al revés: vale el último que se pone. `#PB_Default` lo quita. ListView, ListIcon (toda la fila), Tree y ComboBox. |
| `RadGetGadgetItemThemeColor(Gadget, Item, ColorType [, Column])` | `#RadColor_*` asignado al elemento, o -1 si no tiene (o tiene un color fijo). |
| `RadAddGadgetColumn(Gadget, Position, Title$, Width)` | Añade una columna (ListIcon). |
| `RadRemoveGadgetColumn(Gadget, Column)` | Quita una columna (ListIcon). |

### Listas de gadgets (contenedores)

| Función | Descripción |
|---|---|
| `RadOpenGadgetList(Gadget [, Item])` | Reabre la lista de un contenedor. En un Panel, la de la pestaña `Item`. En un ScrollArea, la del área interior. |
| `RadCloseGadgetList()` | Cierra la lista abierta. Hay que usarla siempre con contenedores Radget, no `CloseGadgetList()` nativo (ver [Diferencias](#15-diferencias-con-los-gadgets-estándar)). |

### Campos de texto

| Función | Descripción |
|---|---|
| `RadSetGadgetPlaceholder(Gadget, Text$)` | Texto de sugerencia con el campo vacío: String, Editor, Spin, ComboBox editable y Number. |
| `RadSetEditMenuText(Undo$, Cut$, Copy$, Paste$, Delete$, SelectAll$)` | Textos del menú contextual de edición (un menú emergente de Radget, con iconos, atajos y el tema del gadget). Por defecto en español. Con `RadSetGadgetPopupMenu` se sustituye por un menú propio. |
| `RadSetWheelLines(Lines)` | Líneas que avanza la rueda en las listas (1 por defecto). |
| `RadPopupOpen()` | `#True` si está abierta la lista de un ComboBox o el calendario de un Date (son ventanas sin borde que no se activan). Sirve para no quitarles el foco, por ejemplo al capturar el ratón sobre una vista 3D. |

---

## 7. Iconos, insignias y colores de elementos

| Función / constante | Descripción |
|---|---|
| `RadSetGadgetIcon(Gadget, Image [, Flags [, Size]])` | Icono en Button, String y Text. `Image` = número de imagen o ImageID. `#PB_Default` lo quita. `Size` en unidades lógicas; 0 = altura de línea de la fuente. |
| `#RadIcon_Tint` | Flag: tiñe el icono con el color del texto. Para iconos de un color. |
| `#RadIcon_Right` | Flag: En Button el icono va después del texto. |
| `RadSetGadgetItemIcon(Gadget, Item, Image [, Flags [, Color]])` | Tree: icono del elemento. Con `#RadIcon_Tint` se tiñe con `Color`, o, si no se da, con el color del texto del elemento. |
| `RadSetGadgetItemBadge(Gadget, Item, Text$ [, Color])` | Tree: etiqueta a la derecha. Segment: insignia tras el texto; con `Text$ = ""` es un punto. `Color = #PB_Default` usa el acento. `#RadBadge_None` la quita (Segment). |

Para que un icono se vea nítido con DPI alto, usar una imagen mayor que el tamaño lógico (p. ej. 32 px para un icono de 16).

**Colores de elemento** (ListView, ListIcon, Tree y ComboBox): con `SetGadgetItemColor` el color es fijo; con `RadSetGadgetItemThemeColor` va ligado a un color del tema y cambia con él. Vale el último que se pone, y `#PB_Default` quita cualquiera de los dos (ver [funciones de elementos](#elementos)).

```purebasic
SetGadgetItemColor(#Lista, 3, #PB_Gadget_FrontColor, RGB(200, 0, 0))             ; fijo
RadSetGadgetItemThemeColor(#Lista, 4, #PB_Gadget_FrontColor, #RadColor_Danger)   ; del tema
RadSetGadgetItemThemeColor(#Lista, 5, #PB_Gadget_BackColor, #RadColor_Track)
Debug RadGetGadgetItemThemeColor(#Lista, 4, #PB_Gadget_FrontColor)               ; #RadColor_Danger
```

### Iconos vectoriales (`#RadSymbol_*`)

Radget trae 41 iconos propios dibujados con la librería vectorial (rejilla de 24×24, trazo de 2, extremos redondeados), sin archivos de imagen.

![Iconos de Radget](images/simbolos.png)

| Grupo | `#RadSymbol_…` |
|---|---|
| Archivo | `File`, `New`, `Folder`, `Open`, `Save` |
| Edición | `Cut`, `Copy`, `Paste`, `Undo`, `Redo`, `Delete` |
| Acciones | `Add`, `Remove`, `Close`, `Check`, `Search`, `Edit`, `Refresh` |
| Navegación | `ArrowUp`, `ArrowDown`, `ArrowLeft`, `ArrowRight`, `ChevronUp`, `ChevronDown`, `ChevronLeft`, `ChevronRight`, `Home` |
| Estado | `Info`, `Warning`, `Error`, `Help` |
| Varios | `Settings`, `Menu`, `Eye`, `EyeOff`, `Lock` |
| Reproducción | `Play`, `Pause`, `Stop` |
| Añadidos después | `LockOpen` (candado abierto), `More` (tres puntos: más opciones, abrir un selector) |

| Función | Descripción |
|---|---|
| `RadSymbolImage(Symbol [, Size [, Color]])` | Dibuja el icono en una imagen normal con fondo transparente y devuelve su **número**. `Size` en unidades lógicas (16 por defecto); la imagen se crea al tamaño real de la pantalla (16 a 200 % = 32 píxeles). `Color = #PB_Default`: el texto del tema global en ese momento. Las imágenes van en caché (mismo icono, tamaño y color = misma imagen) y son de Radget: **no liberarlas con `FreeImage`**. |
| `RadSymbolName(Symbol)` | Nombre del icono: `"Save"` para `#RadSymbol_Save`. |
| `#RadSymbol_Count` | Número de iconos. |

Cómo usarlos:

- Con funciones de Radget, pasar **el número** que devuelve `RadSymbolImage`, no su `ImageID`: así Radget conoce su tamaño y puede teñirlo.
- Con `#RadIcon_Tint` (en `RadSetGadgetIcon`, `RadSetGadgetItemIcon` y `#RadSegment_Tint`), el icono toma el color del texto del gadget: sigue al tema, al ratón y al estado deshabilitado. Es la forma recomendada.
- Sin tinte, el icono se queda con el color con que se creó. Al cambiar de tema hay que pedirlo de nuevo con el color nuevo.
- Para gadgets nativos y menús: `ImageID(RadSymbolImage(…))`.
- Donde la imagen se dibuja a su tamaño (`RadImageGadget`, `RadButtonImageGadget`), con DPI alto se vería más grande: en el ImageGadget usar `#RadImage_Fit`, y para botones, mejor `RadButtonGadget` con `RadSetGadgetIcon`.

```purebasic
RadButtonGadget(#Guardar, 10, 10, 120, 32, "Guardar")
RadSetGadgetIcon(#Guardar, RadSymbolImage(#RadSymbol_Save), #RadIcon_Tint)

RadAddGadgetItem(#Arbol, -1, "Escenas", RadSymbolImage(#RadSymbol_Folder), 0)
RadSetGadgetItemIcon(#Arbol, 0, RadSymbolImage(#RadSymbol_Folder), #RadIcon_Tint, RGB(230, 170, 40))

ButtonImageGadget(#Nativo, 10, 50, 32, 32, ImageID(RadSymbolImage(#RadSymbol_Play, 24)))
```

Los trazos de cada icono están en `tools/simbolos/iconos.py`; `tools/simbolos/generar.py` vuelve a generar `core/Symbols.pbi` y la lámina de arriba.

---

## 8. Anclajes

Al cambiar el tamaño del padre (ventana o contenedor Radget), el gadget se recoloca. Solo funciona con gadgets Radget.

| Constante | Valor |
|---|---|
| `#RadAnchor_Left` | 1 |
| `#RadAnchor_Top` | 2 |
| `#RadAnchor_Right` | 4 |
| `#RadAnchor_Bottom` | 8 |
| `#RadAnchor_HCenter` | 16 |
| `#RadAnchor_VCenter` | 32 |
| `#RadAnchor_All` | Left \| Top \| Right \| Bottom |

Por eje:

- un borde: el gadget se mueve con él;
- los dos bordes: se estira;
- centrado: conserva su centro relativo;
- ninguno: queda fijo.

| Función | Descripción |
|---|---|
| `RadSetGadgetAnchor(Gadget, Anchor)` | Combina `#RadAnchor_*`; 0 los quita. Las distancias se toman de la posición actual. |
| `RadGetGadgetAnchor(Gadget)` | Anclajes actuales. |

```purebasic
RadEditorGadget(#Texto, 10, 10, 380, 240)
RadSetGadgetAnchor(#Texto, #RadAnchor_All)                        ; se estira
RadButtonGadget(#Ok, 300, 260, 90, 30, "Aceptar")
RadSetGadgetAnchor(#Ok, #RadAnchor_Right | #RadAnchor_Bottom)     ; esquina inferior derecha
```

---

## 9. Animaciones

Los cambios de color al pasar el ratón, el toggle y el avance de ProgressBar son transiciones suaves.

| Función | Descripción |
|---|---|
| `RadSetAnimations(State)` | `#True` (por defecto) o `#False`. |
| `RadGetAnimations()` | Estado actual. |
| `RadSetAnimationTime(Ms)` | Duración de una transición (140 ms por defecto). |

---

## 10. Navegación con Tab

Tab y Mayús+Tab recorren los gadgets Radget por orden de creación. Entran en los contenedores y saltan los deshabilitados y ocultos. Option entra solo en la opción elegida.

En GTK el canvas no recibe Tab. Por eso, mientras un gadget Radget tiene el foco, Radget pone dos atajos de teclado en su ventana y los quita al pasar el foco a un gadget nativo (ver [12](#12-identificadores-que-usa-radget)).

| Función | Descripción |
|---|---|
| `RadSetTabNavigation(State)` | `#False` desactiva la navegación propia y quita los atajos. Editar celdas del ListIcon sigue usando Tab. |

---

## 11. Dibujo y rendimiento

Los cambios hechos desde el programa se dibujan **una sola vez, al volver al bucle de eventos**, aunque se hagan muchos seguidos. Entran ahí crear gadgets, `SetGadgetText`, `SetGadgetState`, atributos, fuentes, colores, estilos, iconos, temas y `AddGadgetItem`. `RadResizeGadget`, `RadHideGadget` y `RadSetGlobalTheme` dibujan en el momento.

| Función | Descripción |
|---|---|
| `RadFlushRedraws()` | Dibuja ya lo pendiente. Útil en un bucle largo que llama a `WindowEvent()` por su cuenta, o antes de capturar la ventana. |
| `RadGetDrawCount()` | Canvas dibujados desde el último reinicio. |
| `RadGetDrawTime()` | Milisegundos dibujando (aproximado). |
| `RadResetDrawStats()` | Pone los contadores a cero. |

```purebasic
RadResetDrawStats()
For i = 1 To 1000 : RadAddGadgetItem(#Lista, -1, "Elemento " + i) : Next
RadFlushRedraws()
Debug Str(RadGetDrawCount()) + " dibujados en " + RadGetDrawTime() + " ms"
```

---

## 12. Identificadores que usa Radget

Estos eventos llegan también al bucle del programa. Se pueden ignorar, pero hay que tener en cuenta no usar los mismos valores.

| Tipo | Identificadores | Uso |
|---|---|---|
| Temporizadores de ventana (`EventTimer()`) | `$5AD00001` | repetición al mantener pulsado |
| | `$5AD00002` | parpadeo del cursor |
| | `$5AD00003` | comprobaciones aplazadas |
| | `$5AD00004` | animaciones |
| | `$5AD00005` | devolver el foco tras Tab |
| | `$5AD00006`, `$5AD00007` | menús emergentes: abrir submenús, desplazar |
| Eventos propios (`Event()`) | `#PB_Event_FirstCustomValue + 60000` | dibujo aplazado |
| | `+ 60001`, `+ 60002` | lista desplegable del ComboBox |
| | `+ 60003`, `+ 60004` | calendario desplegable del Date |
| | `+ 60005` | devolver el foco a un gadget |
| | `+ 60006` | menús emergentes: comprobar el foco |
| Menús (`EventMenu()`) | `$5AD0`–`$5AD5` | menú contextual de los campos de texto |
| | `$5AD8`, `$5AD9` | atajos de Tab y Mayús+Tab |
| | `$5AE0`–`$5AFE` | barra de menú: F10 y Alt+letra de cada título |
| Atributos propios | `$5AD1`–`$5AD9`, `$5ADA`–`$5ADF`, `$5AE0` | ver cada gadget |

---

## 13. Gadgets

Para todos los gadgets:

- `#Gadget` admite `#PB_Any`, como en el estándar.
- Lo que no se indica funciona como en PureBasic.
- "Eventos" son los que devuelve `RadEventType()`.

### Resumen

| Gadget | Estándar equivalente |
|---|---|
| [RadButtonGadget](#radbuttongadget) / [RadButtonImageGadget](#radbuttonimagegadget) | `ButtonGadget` / `ButtonImageGadget` |
| [RadCheckBoxGadget](#radcheckboxgadget) | `CheckBoxGadget` |
| [RadOptionGadget](#radoptiongadget) | `OptionGadget` |
| [RadToggleGadget](#radtogglegadget) | *nuevo*: interruptor |
| [RadTextGadget](#radtextgadget) | `TextGadget` |
| [RadFrameGadget](#radframegadget) | `FrameGadget` |
| [RadHyperLinkGadget](#radhyperlinkgadget) | `HyperLinkGadget` |
| [RadProgressBarGadget](#radprogressbargadget) | `ProgressBarGadget` |
| [RadScrollBarGadget](#radscrollbargadget) | `ScrollBarGadget` |
| [RadTrackBarGadget](#radtrackbargadget) | `TrackBarGadget` |
| [RadSpinGadget](#radspingadget) | `SpinGadget` |
| [RadStringGadget](#radstringgadget) | `StringGadget` |
| [RadNumberGadget](#radnumbergadget) | *nuevo*: número con decimales y etiqueta arrastrable |
| [RadEditorGadget](#radeditorgadget) | `EditorGadget` |
| [RadListViewGadget](#radlistviewgadget) | `ListViewGadget` |
| [RadComboBoxGadget](#radcomboboxgadget) | `ComboBoxGadget` |
| [RadListIconGadget](#radlisticongadget) | `ListIconGadget` |
| [RadTreeGadget](#radtreegadget) | `TreeGadget` |
| [RadSegmentGadget](#radsegmentgadget) | *nuevo*: botones agrupados |
| [RadCalendarGadget](#radcalendargadget) | `CalendarGadget` |
| [RadDateGadget](#raddategadget) | `DateGadget` |
| [RadImageGadget](#radimagegadget) | `ImageGadget` |
| [RadContainerGadget](#radcontainergadget) | `ContainerGadget` |
| [RadPanelGadget](#radpanelgadget) | `PanelGadget` |
| [RadScrollAreaGadget](#radscrollareagadget) | `ScrollAreaGadget` |
| [RadSplitterGadget](#radsplittergadget) | `SplitterGadget` |
| [RadPropertyGadget](#radpropertygadget) | *nuevo*: inspector de propiedades, compatible con la librería de usuario PropertyGadget |

### Flag común `#RadGadget_BorderLess`

Valor `$40000000`. Es un flag de creación para ListView, ListIcon, Tree, Editor y Container: el gadget no lleva borde ni anillo de foco. En un Container con estilo (`"Card"`…) conserva el fondo y las esquinas, sin la línea. En String se usa el estándar `#PB_String_BorderLess`.

---

### RadButtonGadget

`RadButtonGadget(#Gadget, x, y, Width, Height, Text$ [, Flags])`

| Flag | Efecto |
|---|---|
| `#PB_Button_Left`, `#PB_Button_Right` | alineación del texto (centrado por defecto) |
| `#PB_Button_Default` | botón por defecto (color de acento) |
| `#PB_Button_Toggle` | conmutable (`Get/SetGadgetState`) |
| `#PB_Button_MultiLine` | texto en varias líneas si no cabe |

- **Eventos:** `#PB_EventType_LeftClick` (ratón soltado dentro, Espacio o Intro).
- **Extras:**
  - `RadSetGadgetIcon` (con `#RadIcon_Right`);
  - estilos `Primary`, `Flat`, `Soft`, `Chip`…

### RadButtonImageGadget

`RadButtonImageGadget(#Gadget, x, y, Width, Height, ImageID [, Flags])`

- Acepta `ImageID(#Imagen)` o el número `#Imagen`.
- Si la imagen se creó con `#PB_Any`, pasar el número. Con su ImageID, Radget no puede saber su tamaño y la ajusta a un cuadrado.
- **Flags:** `#PB_Button_Toggle`.
- **Atributos:** `#PB_Button_Image`, `#PB_Button_PressedImage`.
- **Eventos:** `#PB_EventType_LeftClick`.

### RadCheckBoxGadget

`RadCheckBoxGadget(#Gadget, x, y, Width, Height, Text$ [, Flags])`

- **Flags:**
  - `#PB_CheckBox_Right` / `#PB_CheckBox_Center`: alineación del texto;
  - `#PB_CheckBox_ThreeState`: admite `#PB_Checkbox_Inbetween`. Como en el estándar, solo se pone por código; un clic pasa a marcado.
- **Estado:** `#PB_Checkbox_Unchecked`, `#PB_Checkbox_Checked`, `#PB_Checkbox_Inbetween`.
- **Eventos:** `#PB_EventType_LeftClick` (clic o Espacio).
- **Colores:** Front = texto, Back = fondo.

### RadOptionGadget

`RadOptionGadget(#Gadget, x, y, Width, Height, Text$)`

- Las opciones creadas seguidas forman un grupo. Crear otro gadget Radget, o cambiar de lista de gadgets, empieza uno nuevo. Un gadget **nativo** creado en medio no corta el grupo.
- **Teclado:** flechas dentro del grupo; Tab entra solo en la opción elegida.
- **Eventos:** `#PB_EventType_LeftClick` (al seleccionar con ratón, Espacio o flechas).
- **Colores:** Front = texto, Back = fondo.

### RadToggleGadget

`RadToggleGadget(#Gadget, x, y, Width, Height, Text$ [, Flags])` — *nuevo*.

- Interruptor deslizante con texto.
- **Flags:** `#RadToggle_TextLeft` pone el texto a la izquierda y el interruptor a la derecha.
- **Estado:** 0 / 1.
- **Eventos:** `#PB_EventType_LeftClick` (clic o Espacio).
- **Colores:** Front = texto, Back = fondo.

### RadTextGadget

`RadTextGadget(#Gadget, x, y, Width, Height, Text$ [, Flags])`

- **Flags:**
  - `#PB_Text_Center`, `#PB_Text_Right`: alineación;
  - `#PB_Text_Border`: borde.
- Como el estándar, parte el texto en líneas si no cabe y respeta los saltos de línea. Empieza arriba.
- No recibe foco ni manda eventos.
- **Extras:**
  - `RadSetGadgetIcon`;
  - estilos `Caption`, `Muted` y `Key`:

```purebasic
RadTextGadget(#Atajo, x, y, 52, 22, "Ctrl B", #PB_Text_Border | #PB_Text_Center)
RadSetGadgetStyle(#Atajo, "Key")
```

- **Colores:** Front = texto, Back = fondo.

### RadFrameGadget

`RadFrameGadget(#Gadget, x, y, Width, Height, Text$ [, Flags])`

- Marco decorativo con título. No es contenedor.
- **Flags:** `#PB_Frame_Single`, `_Double`, `_Flat` se aceptan; el aspecto lo da el tema.
- Para no tapar lo que hay dentro, está hecho con 4 canvas. El número de gadget es la banda superior:
  - moverlo u ocultarlo con las funciones `Rad*` (o las macros);
  - `GadgetHeight()` devuelve la altura de la banda del título.
- No recibe foco ni manda eventos.

### RadHyperLinkGadget

`RadHyperLinkGadget(#Gadget, x, y, Width, Height, Text$, Color [, Flags])`

- `Color`: color con el ratón encima. `#PB_Default` = acento del tema.
- **Flags:** `#PB_HyperLink_Underline` subraya con el ratón encima.
- **Mejora:** recibe foco con Tab y se activa con Espacio o Intro.
- **Eventos:** `#PB_EventType_LeftClick`.
- **Colores:** Front = texto normal, Back = fondo.

### RadProgressBarGadget

`RadProgressBarGadget(#Gadget, x, y, Width, Height, Minimum, Maximum [, Flags])`

- **Flags:**
  - `#PB_ProgressBar_Smooth` se acepta; la barra siempre es continua;
  - `#PB_ProgressBar_Vertical` se llena de abajo arriba.
- **Estado:** el valor. `#PB_ProgressBar_Unknown` = indeterminado (un tramo recorre la pista).
- **Atributos:** `#PB_ProgressBar_Minimum`, `#PB_ProgressBar_Maximum`.
- Los cambios se animan.
- No recibe foco ni manda eventos.
- **Colores:** Front = barra, Back = pista.

### RadScrollBarGadget

`RadScrollBarGadget(#Gadget, x, y, Width, Height, Minimum, Maximum, PageLength [, Flags])`

- **Flags:** `#PB_ScrollBar_Vertical`.
- **Estado:** de `Minimum` a `Maximum - PageLength + 1`, como el estándar.
- **Atributos:** `#PB_ScrollBar_Minimum`, `_Maximum`, `_PageLength`.
- **Ratón:** flechas y pista con repetición, arrastre, rueda.
- No recibe foco.
- **Eventos:** `#PB_EventType_Change` cuando el usuario cambia el valor.

### RadTrackBarGadget

`RadTrackBarGadget(#Gadget, x, y, Width, Height, Minimum, Maximum [, Flags])`

- **Flags:**
  - `#PB_TrackBar_Ticks`: marcas;
  - `#PB_TrackBar_Vertical`: el mínimo queda abajo.
- **Atributos:** `#PB_TrackBar_Minimum`, `_Maximum`.
- **Atributos propios** (`#True` / `#False`):
  - `#RadTrackBar_ShowValue` (`$5AD2`): valor a la derecha (horizontal);
  - `#RadTrackBar_Thin` (`$5AD3`): carril y botón finos.
- **Ratón:** un clic salta a ese valor; también arrastre y rueda.
- **Teclado:** flechas (±1), RePág/AvPág (±10 % del rango), Inicio/Fin.
- **Eventos:** `#PB_EventType_Change`.
- **Colores:** Front = parte rellena, Back = fondo.

### RadSpinGadget

`RadSpinGadget(#Gadget, x, y, Width, Height, Minimum, Maximum [, Flags])`

- **Flags:**
  - `#PB_Spin_Numeric`: el texto muestra el valor y al escribir se actualiza el estado;
  - `#PB_Spin_ReadOnly`: el texto no se escribe.
- **Estado:** el valor. **Texto:** `Get/SetGadgetText`.
- **Atributos:** `#PB_Spin_Minimum`, `_Maximum`.
- Con Numeric, al pulsar Intro o perder el foco el valor se ajusta a los límites.
- **Eventos:**
  - `#PB_EventType_Up` / `_Down`: botones, rueda y flechas;
  - `#PB_EventType_Change`: al escribir.
- **Colores:** Front = texto, Back = campo.

### RadStringGadget

`RadStringGadget(#Gadget, x, y, Width, Height, Text$ [, Flags])`

| Flag | Efecto |
|---|---|
| `#PB_String_Password` | texto oculto |
| `#PB_String_ReadOnly` | solo lectura (se puede seleccionar y copiar) |
| `#PB_String_Numeric` | solo dígitos |
| `#PB_String_UpperCase` / `_LowerCase` | convierte a mayúsculas / minúsculas |
| `#PB_String_BorderLess` | sin borde |
| `#RadString_ClearButton` (`$10000000`) | botón × para borrar |
| `#RadString_PasswordToggle` (`$20000000`) | botón para ver u ocultar la contraseña |

- **Atributos:** `#PB_String_MaximumLength`.
- **Extras:**
  - `RadSetGadgetPlaceholder`;
  - `RadSetGadgetIcon`: icono a la izquierda; con `#RadIcon_Tint` toma el color del texto secundario.
- **Teclado:**
  - edición completa, con Ctrl+Z / Ctrl+Y, Ctrl+A/C/X/V y Ctrl+flechas;
  - al entrar con Tab se selecciona todo.
- **Eventos:** `Change`, `Focus`, `LostFocus`.
- **Colores:** Front = texto, Back = campo.

### RadNumberGadget

`RadNumberGadget(#Gadget, x, y, Width, Height, Minimum.d, Maximum.d [, Decimals [, Flags]])` — *nuevo*.

- Campo para valores con decimales, como los de un inspector de propiedades (`X 4.00`).
- Se escribe el valor, o se arrastra la etiqueta en horizontal: cada píxel es un paso. Mayús ×0.1 (más fino), Ctrl ×10 (más rápido; Cmd en macOS), como en el inspector de propiedades.
- Rueda y flechas arriba/abajo: ± un paso.

| Función | Descripción |
|---|---|
| `RadSetNumberLabel(#G, Label$ [, Color])` | Etiqueta a la izquierda. `Color = #PB_Default`: texto secundario. |
| `RadSetNumberStep(#G, Step.d)` | Paso. Por defecto 1 sin decimales, 0.1 con decimales. |
| `RadSetGadgetValue(#G, Value.d)` / `RadGetGadgetValue(#G)` | Valor con decimales. |

- **Estado:** el valor redondeado a entero. **Texto:** el valor como texto.
- **Eventos:**
  - `Change`: al arrastrar, con la rueda o las flechas, y al confirmar lo escrito con Intro o al salir;
  - `Focus`, `LostFocus`.
- **Colores:** Front = texto, Back = campo.

### RadEditorGadget

`RadEditorGadget(#Gadget, x, y, Width, Height [, Flags])`

- **Flags** (también como atributos): `#PB_Editor_ReadOnly`, `#PB_Editor_WordWrap`. Sin WordWrap, desplazamiento horizontal.
- **Texto:** `Get/SetGadgetText`.
  - Al leer, los saltos son `#LF$`.
  - Al escribir se aceptan `#CRLF$`, `#CR$` y `#LF$`.
- **Líneas:** `AddGadgetItem` (añade una línea), `Get/SetGadgetItemText`, `RemoveGadgetItem`, `CountGadgetItems`, `ClearGadgetItems`.
- **Estado:** `Get/SetGadgetState` = posición del cursor en el texto (0 = principio). `SetGadgetState(#G, -1)` lo lleva al final y desplaza hasta él: un registro que siga a la última línea hace `AddGadgetItem(#G, -1, Linea$)` y después `SetGadgetState(#G, -1)`.
- **Ratón:** clic, arrastre, doble clic (palabra), rueda (Mayús: horizontal), menú contextual.
- **Teclado:**
  - flechas, Ctrl+flechas, Inicio/Fin, Ctrl+Inicio/Fin, RePág/AvPág;
  - Retroceso/Supr (con Ctrl: palabra), Ctrl+A/C/X/V, Ctrl+Z / Ctrl+Y;
  - Tab pasa al gadget siguiente.
- **Extras:** `RadSetGadgetPlaceholder`, `#RadGadget_BorderLess`.
- **Números de línea** (mejora): atributo `#RadEditor_LineNumbers` (`$5AE0`), `RadSetGadgetAttribute(#G, #RadEditor_LineNumbers, #True)`.
  - Margen a la izquierda, con un tono suave y una línea de separación; su ancho crece con las cifras de la última línea (como mínimo, dos).
  - Con `#PB_Editor_WordWrap`, el número va solo en la primera fila de cada línea.
  - El número de la línea del cursor se ve con el color del texto; los demás, tenues.
  - Clic en el margen: selecciona la línea entera (con su salto); arrastrando, varias; Mayús+clic, desde la línea del cursor. Sobre el margen, el cursor es una flecha.
- Preparado para textos grandes.
- Un solo estilo de texto (sin formato enriquecido).
- **Eventos:** `Change`, `Focus`, `LostFocus`.
- **Colores:** Front = texto, Back = fondo.

### RadListViewGadget

`RadListViewGadget(#Gadget, x, y, Width, Height [, Flags])`

- **Flags:**
  - `#PB_ListView_MultiSelect`: con Ctrl y Mayús;
  - `#PB_ListView_ClickSelect`: cada clic marca o desmarca.
- **Elementos:**
  - `Add/Remove/ClearGadgetItems`, `CountGadgetItems`;
  - `Get/SetGadgetItemText`, `Get/SetGadgetItemState` (1 = seleccionado), `Get/SetGadgetItemData`;
  - `SetGadgetItemColor`;
  - `AddGadgetItem` admite imagen.
- **Estado:** el elemento seleccionado (-1 = ninguno). En multiselección, el elemento activo si está seleccionado.
- **Texto:** el del elemento seleccionado.
- **Teclado:** flechas, RePág/AvPág, Inicio/Fin, letra inicial.
  - En MultiSelect: Mayús+flechas amplía; Ctrl+flechas mueve el cursor y Espacio marca; Ctrl+A selecciona todo.
  - En ClickSelect: las flechas mueven el cursor y Espacio marca.
- **Eventos:**
  - `LeftClick`, `LeftDoubleClick`, `RightClick` sobre un elemento;
  - `Change` al cambiar la selección con el teclado.
- **Colores:** Front = texto, Back = fondo.

#### Botones de elemento

Iconos pequeños a la derecha de cada fila con dos estados, como el ojo y el candado de un panel de capas. Se definen una vez para toda la lista (valen también para las filas que se añadan después) y cada fila guarda su estado.

```purebasic
Ojo      = RadAddGadgetItemButton(#Capas, RadSymbolImage(#RadSymbol_Eye), RadSymbolImage(#RadSymbol_EyeOff))
Candado  = RadAddGadgetItemButton(#Capas, RadSymbolImage(#RadSymbol_Lock), RadSymbolImage(#RadSymbol_LockOpen), #False)
RadSetGadgetItemButtonState(#Capas, 2, Ojo, #False)              ; la capa 2, oculta
RadSetGadgetItemButtonState(#Capas, 0, Candado, #RadItemButton_Hidden)   ; el fondo no tiene candado
...
If EventGadget() = #Capas And RadEventType() = #RadEventType_ItemButton
  Capa = RadGetGadgetClickedItem(#Capas) : Boton = RadGetGadgetClickedButton(#Capas)
  Visible = RadGetGadgetItemButtonState(#Capas, Capa, Boton)
EndIf
```

| Función | Descripción |
|---|---|
| `RadAddGadgetItemButton(#G, Imagen [, ImagenApagada [, Estado [, Flags]]])` | Añade un botón a todas las filas y devuelve su número (0, 1…; como mucho 30). `Imagen` = estado `#True`; `ImagenApagada` = estado `#False` (`#PB_Default` = la misma imagen, más tenue). `Estado` = el de las filas (por defecto `#True`). `Flags` = `#RadIcon_Tint` (por defecto: del color del texto) o 0. Imágenes: número de imagen, como `RadSymbolImage()`. |
| `RadSetGadgetItemButtonState(#G, Elemento, Botón, Estado)` / `RadGetGadgetItemButtonState` | `#True`, `#False` o `#RadItemButton_Hidden` (esa fila no tiene el botón). |
| `RadCountGadgetItemButtons(#G)`, `RadClearGadgetItemButtons(#G)` | Número de botones; quitarlos todos. |
| `RadGetGadgetClickedItem(#G)`, `RadGetGadgetClickedButton(#G)` | Fila y botón de la última pulsación. |
| Atributo `#RadListView_ButtonsLeft` (`$5ADF`, también en el Tree) | `#True`: todos los botones al principio de la fila, antes del icono y del texto (como el ojo de muchos paneles de capas). Por defecto, al final. |

- Al pulsar un botón cambia de estado (como una casilla) **sin cambiar la selección** ni mandar `LeftClick`, y llega `#RadEventType_ItemButton`. Para impedir el cambio, el programa vuelve a poner el estado anterior.
- Aspecto: encendido, del color del texto; apagado, tenue (`TextMuted`); en la fila elegida, del color de su texto. Bajo el ratón, un fondo suave. El texto de la fila se recorta antes de los botones (o empieza después, si van delante).
- No se ven en la lista desplegable del ComboBox.
- También en [RadTreeGadget](#radtreegadget), con las mismas funciones.

### RadComboBoxGadget

`RadComboBoxGadget(#Gadget, x, y, Width, Height [, Flags])`

- **Flags:**
  - `#PB_ComboBox_Editable`;
  - `#PB_ComboBox_UpperCase` / `_LowerCase` (con Editable);
  - `#PB_ComboBox_Image`: icono del elemento elegido.
- **Elementos:** como ListView. Los colores de elemento (fijos o de tema) se ven en la lista desplegable, y el de texto también en el elemento elegido con el combo cerrado (no editable).
- **Estado:** el elemento elegido (-1 = ninguno).
- **Texto:** el texto mostrado. `SetGadgetText`:
  - en editable, cambia el texto;
  - si no, elige el elemento con ese texto.
- **Lista desplegable:** ventana propia con el tema, con esquinas rectas. Se cierra al elegir, con Escape, al hacer clic fuera, al mover la ventana o al cambiar el foco.
- **Teclado:**
  - cerrado: flechas, RePág/AvPág, Inicio/Fin; Alt+Abajo o F4 abre; sin Editable, también letra inicial y Espacio;
  - abierto: flechas, Intro elige, Escape cierra.
- **Eventos:** `Change` (y `Focus` / `LostFocus` si es editable).
- **Colores:** Front = texto, Back = fondo.

### RadListIconGadget

`RadListIconGadget(#Gadget, x, y, Width, Height, Title$, TitleWidth [, Flags])`

| Flag | Efecto |
|---|---|
| `#PB_ListIcon_CheckBoxes` | casilla en la primera columna |
| `#PB_ListIcon_ThreeState` | casillas de tres estados |
| `#PB_ListIcon_MultiSelect` | selección múltiple |
| `#PB_ListIcon_FullRowSelect` | la selección ocupa toda la fila |
| `#PB_ListIcon_GridLines` | líneas de rejilla |
| `#PB_ListIcon_AlwaysShowSelection` | se acepta (la selección siempre se ve) |
| `#PB_ListIcon_HeaderDragDrop` | reordenar las columnas arrastrando la cabecera |

**Modos** (`Set/GetGadgetAttribute(#G, #PB_ListIcon_DisplayMode)`):

- `#PB_ListIcon_Report`: el modo por defecto;
- `#PB_ListIcon_LargeIcon`: icono grande con el texto debajo;
- `#PB_ListIcon_SmallIcon`: rejilla por filas;
- `#PB_ListIcon_List`: rejilla por columnas.

En los modos de iconos se ve la primera columna, sin cabecera ni casillas.

**Columnas:**

- `AddGadgetColumn` / `RemoveGadgetColumn`;
- ancho: `Set/GetGadgetItemAttribute(#G, 0, #PB_ListIcon_ColumnWidth, Ancho, Columna)`;
- título: `SetGadgetItemText(#G, -1, Título$, Columna)`;
- número: `GetGadgetAttribute(#G, #PB_ListIcon_ColumnCount)`;
- el ancho se cambia arrastrando el borde en la cabecera.

**Elementos:**

- `AddGadgetItem(#G, Pos, "col0" + #LF$ + "col1"… [, ImageID])`;
- `Get/SetGadgetItemText` con columna;
- `Get/SetGadgetItemState` con `#PB_ListIcon_Selected | _Checked | _Inbetween`;
- `Get/SetGadgetItemData`, `Set/GetGadgetItemColor`.

**Estado:** el elemento seleccionado (-1 = ninguno).

**Orden:**

- un clic en una cabecera manda `#RadEventType_ColumnClick`;
- la flecha de orden la pone el programa;
- **Radget no ordena los datos.**

| Función / constante | Descripción |
|---|---|
| `RadGetGadgetClickedColumn(#G)` | Columna del último `ColumnClick`. |
| `RadSetColumnSort(#G, Column, Direction)` | Flecha de orden: `#RadSort_None`, `#RadSort_Ascending`, `#RadSort_Descending`. |
| `RadGetColumnSort(#G, Column)` | Dirección actual. |
| `#RadListIcon_IconSize` (`$5AD6`) | Atributo: tamaño de los iconos grandes (32 por defecto). |

**Reordenar columnas** (con `#PB_ListIcon_HeaderDragDrop`):

- se arrastra una cabecera a otro sitio; una marca de acento señala dónde caerá y Escape cancela;
- cerca de los bordes, la lista se desplaza en horizontal;
- **los números de columna no cambian**: `GetGadgetItemText(#G, Fila, 2)` sigue siendo la columna 2 aunque se vea la primera, y lo mismo `AddGadgetItem`, `RadGetGadgetClickedColumn()`, `RadGetEditedColumn()` y `#RadListIcon_Column`;
- la casilla y el icono van siempre en la primera columna visible;
- con celdas editables, Tab y las flechas recorren las columnas en el orden en que se ven.

| Función / constante | Descripción |
|---|---|
| `#RadEventType_ColumnMoved` | Se manda al soltar una columna en otro sitio. `RadGetGadgetClickedColumn()` dice cuál. |
| `#RadListIcon_ColumnPosition` (`$5ADC`) | Atributo de columna: posición visible (0 = primera). `Get/SetGadgetItemAttribute(#G, 0, #RadListIcon_ColumnPosition, Posición, Columna)`. Sirve también sin el flag, desde el programa. |

Para guardar el orden, leer la posición de cada columna. Para restaurarlo, colocarlas de la posición 0 a la última:

```purebasic
For Pos = 0 To Columnas - 1
  For c = 0 To Columnas - 1
    If Guardado(c) = Pos : SetGadgetItemAttribute(#Lista, 0, #RadListIcon_ColumnPosition, Pos, c) : EndIf
  Next
Next
```

**Edición de celdas** (mejora de Radget, solo en modo informe):

| Función / constante | Descripción |
|---|---|
| `#RadListIcon_Editable` (`$5AD7`) | Atributo: `#True` activa la celda activa y la edición. |
| `#RadListIcon_Column` (`$5AD9`) | Atributo: columna de la celda activa. La fila es el estado. |
| `#RadListIcon_CellEdit` (`$5AD8`) | Atributo de columna: `SetGadgetItemAttribute(#G, 0, #RadListIcon_CellEdit, Modo, Columna)`. |
| `#RadCell_Text` / `#RadCell_Numeric` / `#RadCell_ReadOnly` | Modos: texto (por defecto); dígitos, signo y punto; no editable. |
| `#RadEventType_CellChanged` | Se manda al cambiar el texto de una celda. |
| `RadGetEditedItem(#G)` / `RadGetEditedColumn(#G)` | Celda del último `CellChanged`. |
| `RadEditGadgetCell(#G, Item, Column)` | Empieza a editar una celda desde el programa. |

La celda activa se mueve con las flechas.

- **Para empezar a editar:** doble clic, F2, Intro, o teclear (lo tecleado sustituye el texto).
- **Mientras se edita:**
  - Intro confirma y baja;
  - Tab / Mayús+Tab confirma y cambia de columna;
  - Arriba/Abajo confirma y cambia de fila;
  - Esc cancela;
  - al perder el foco, se confirma.
- **Sin editar:** Supr vacía la celda; Ctrl+C / Ctrl+V copian y pegan su texto.

```purebasic
RadSetGadgetAttribute(#Lista, #RadListIcon_Editable, #True)
RadSetGadgetItemAttribute(#Lista, 0, #RadListIcon_CellEdit, #RadCell_Numeric, 2)
...
If EventGadget() = #Lista And RadEventType() = #RadEventType_CellChanged
  Debug GetGadgetItemText(#Lista, RadGetEditedItem(#Lista), RadGetEditedColumn(#Lista))
EndIf
```

**Teclado:**

- como ListView;
- Izquierda/Derecha desplazan en horizontal (con edición, mueven la celda);
- Espacio marca la casilla o la selección;
- Mayús+rueda: desplazamiento horizontal.

**Eventos:**

- `LeftClick`, `LeftDoubleClick`, `RightClick` sobre un elemento;
- `Change`: selección por teclado o casilla;
- `#RadEventType_ColumnClick`, `#RadEventType_ColumnMoved`, `#RadEventType_CellChanged`.

### RadTreeGadget

`RadTreeGadget(#Gadget, x, y, Width, Height [, Flags])`

- **Flags:**
  - `#PB_Tree_NoLines`: sin guías de nivel;
  - `#PB_Tree_NoButtons`: sin flechas; el doble clic despliega;
  - `#PB_Tree_CheckBoxes`;
  - `#PB_Tree_ThreeState`;
  - `#PB_Tree_AlwaysShowSelection`: se acepta.
- **Elementos:** `AddGadgetItem(#G, Pos, Texto$ [, ImageID [, Nivel]])`.
  - El nivel es el último parámetro; 0 = raíz.
  - Los índices cuentan también los elementos ocultos en nodos cerrados.
  - `RemoveGadgetItem` quita también los hijos.
  - Funcionan `ClearGadgetItems`, `CountGadgetItems`, `Get/SetGadgetItemText/Data`, `SetGadgetItemImage` y `Set/GetGadgetItemColor`.
- **Estados de elemento:** `#PB_Tree_Selected`, `_Expanded`, `_Collapsed`, `_Checked`, `_Inbetween`. Como en el nativo, `SetGadgetItemState` deja la casilla como dice el estado: sin `_Checked` ni `_Inbetween` se desmarca, aunque lleve `_Expanded` o `_Selected`.
- `GetGadgetItemAttribute(#G, Item, #PB_Tree_SubLevel)`: nivel.
- **Estado:** el elemento seleccionado. `SetGadgetState` abre los nodos necesarios para que se vea.
- **Texto:** el del seleccionado.
- **Teclado:**
  - flechas: Derecha abre o baja al hijo; Izquierda cierra o sube al padre;
  - RePág/AvPág, Inicio/Fin;
  - `+` / `-` / `*`;
  - Espacio marca la casilla;
  - letra inicial.
- **Mejoras:**
  - `RadSetGadgetItemBadge`: etiqueta a la derecha;
  - `RadSetGadgetItemIcon` con color de tinte por elemento;
  - `#RadList_SoftSelect` (`$5AD4`): atributo; selección con tono suave y borde de acento;
  - `#RadGadget_BorderLess`;
  - arrastrar y soltar elementos (abajo);
  - botones de elemento (abajo).
- **Eventos:**
  - `LeftClick`, `LeftDoubleClick`, `RightClick` sobre un elemento;
  - `Change` al cambiar la selección o una casilla;
  - `#RadEventType_ItemDrop` al soltar un elemento arrastrado;
  - `#RadEventType_ItemButton` al pulsar un botón de elemento.
- **Colores:** Front = texto, Back = fondo.

**Arrastrar y soltar** (mejora de Radget, dentro del propio árbol):

- se activa con `SetGadgetAttribute(#G, #RadTree_DragDrop, #True)`;
- el arrastre empieza al mover 4 px con el botón pulsado sobre un elemento, así que un clic corto sigue siendo un clic;
- la posición del ratón en la fila de destino decide dónde caería:
  - en el cuarto superior, **antes**, marcado con una línea de acento encima;
  - en el centro, **dentro** como primer hijo, marcado con un recuadro de acento;
  - en el cuarto inferior, **después** de toda su rama, marcado con una línea debajo;
  - en un nodo abierto con hijos, la parte inferior cuenta como "dentro", porque se ve justo encima de su primer hijo;
- no se puede soltar en el propio elemento ni dentro de su rama;
- Escape cancela; cerca de los bordes, la lista se desplaza al mover el ratón;
- al soltar se manda `#RadEventType_ItemDrop`;
- **Radget no mueve nada**: el programa decide si acepta, y para moverlo usa `RadMoveTreeItem`.

| Función / constante | Descripción |
|---|---|
| `#RadTree_DragDrop` (`$5ADD`) | Atributo: `#True` = se pueden arrastrar los elementos. |
| `#RadEventType_ItemDrop` | Se ha soltado un elemento sobre un destino válido. |
| `RadGetDragItem(#G)` | Elemento arrastrado (el del último `ItemDrop`). |
| `RadGetDropItem(#G)` | Elemento de destino. |
| `RadGetDropPosition(#G)` | `#RadDrop_Before`, `#RadDrop_Inside` o `#RadDrop_After`. |
| `RadMoveTreeItem(#G, Item, Target, Position)` | Mueve `Item` con toda su rama antes, dentro (primer hijo) o después de `Target`. Conserva texto, iconos, colores, datos, casillas, insignias y nodos abiertos, y la selección sigue en el mismo elemento. Devuelve el nuevo índice de `Item`, o -1 si `Target` está en su rama. Sirve también sin arrastre, desde el programa. |

```purebasic
SetGadgetAttribute(#Arbol, #RadTree_DragDrop, #True)
...
If EventGadget() = #Arbol And EventType() = #RadEventType_ItemDrop
  Origen = RadGetDragItem(#Arbol) : Destino = RadGetDropItem(#Arbol)
  ; el programa decide: por ejemplo, nada dentro de un archivo
  If RadGetDropPosition(#Arbol) <> #RadDrop_Inside Or GetGadgetItemData(#Arbol, Destino) = #Carpeta
    RadMoveTreeItem(#Arbol, Origen, Destino, RadGetDropPosition(#Arbol))
  EndIf
EndIf
```

Los índices cambian al mover, así que conviene guardar en `SetGadgetItemData` lo que identifique cada elemento.

**Botones de elemento** (como en el [ListView](#botones-de-elemento), con las mismas funciones: `RadAddGadgetItemButton`, `RadSet/GetGadgetItemButtonState`, `RadGetGadgetClickedItem`…):

- `Elemento` es el índice de siempre (cuenta también los ocultos en nodos cerrados), y el estado viaja con el elemento al moverlo con `RadMoveTreeItem`;
- por defecto van a la derecha, antes de la insignia; con el atributo `#RadListView_ButtonsLeft`, al principio de la fila, antes de la sangría (las guías y la flecha se apartan);
- pulsarlos no selecciona, no despliega, no empieza un arrastre ni cuenta como doble clic;
- con `#RadList_SoftSelect` la fila elegida conserva sus colores; si no, los botones toman el color del texto de la selección.

```purebasic
Ojo = RadAddGadgetItemButton(#Arbol, RadSymbolImage(#RadSymbol_Eye), RadSymbolImage(#RadSymbol_EyeOff))
SetGadgetAttribute(#Arbol, #RadListView_ButtonsLeft, #True)
```

### RadSegmentGadget

`RadSegmentGadget(#Gadget, x, y, Width, Height [, Flags])` — *nuevo*.

Una fila de botones de los que solo uno está elegido, como un grupo de Option con forma de botón. Sirve para opciones (`Mundo | Local`), herramientas o pestañas de documento.

| Flag | Efecto |
|---|---|
| `#RadSegment_Fit` | ancho de cada botón según su contenido (por defecto, iguales) |
| `#RadSegment_Subtle` | el elegido con un tono suave (por defecto, acento) |
| `#RadSegment_Tint` | iconos con el color del texto |
| `#RadSegment_Plain` | sin caja ni separadores: botones sueltos (pestañas de documento, barras de herramientas) |
| `#RadSegment_Vertical` (16) | botones de arriba abajo (barra lateral, lista de secciones): el elegido se desliza en vertical, el contenido va a la izquierda y la insignia al borde derecho; con Fit, el alto de cada botón es el de su contenido (sin estirar). Se combina con los demás. |

| Atributo | Descripción |
|---|---|
| `#RadSegment_Gap` (`$5ADA`) | Separación entre botones (0; con Plain, 4). |
| `#RadSegment_ContentWidth` (`$5ADB`) | Solo lectura: ancho que ocupan los botones, para colocar algo justo detrás (con Fit, tras dibujarse). En vertical, el alto. |

- **Elementos:**
  - `AddGadgetItem(#G, Pos, Texto$ [, ImageID])`; con texto `""` el botón lleva solo icono;
  - `Remove/ClearGadgetItems`, `CountGadgetItems`;
  - `Set/GetGadgetItemText`, `SetGadgetItemImage`, `Set/GetGadgetItemData`.
- **Insignias:** `RadSetGadgetItemBadge(#G, Item, Texto$ [, Color])`.
  - `""` = punto, p. ej. para "sin guardar";
  - `#RadBadge_None` la quita.
- **Estado:** el elemento elegido (-1 = ninguno).
- **Texto:** el del elegido.
- **Ayuda por botón** (mejora): `RadSetGadgetItemToolTip(#G, Item, Texto$)`; `RadGetGadgetItemToolTip(#G, Item)` la devuelve.
  - Al pasar de un botón a otro, la ayuda abierta se cierra y la del nuevo sale tras la espera normal del sistema.
  - Un botón sin ayuda propia (`""`) muestra la del gadget (`RadGadgetToolTip`), si la tiene.
  - Útil sobre todo con botones de solo icono.
- **Teclado:** Izquierda/Derecha (también Arriba/Abajo; en vertical son las naturales), Inicio/Fin.
- **Eventos:** `Change`.

### RadCalendarGadget

`RadCalendarGadget(#Gadget, x, y, Width, Height [, Date [, Flags]])`

- `Date = 0`: hoy.
- **Flags:** `#PB_Calendar_Borderless`.
- **Estado:** la fecha elegida, a las 00:00:00.
- **Atributos:** `#PB_Calendar_Minimum`, `#PB_Calendar_Maximum` (0 = sin límite).
- **Días marcados:** `SetGadgetItemState(#G, Fecha, #RadCalendar_Marked)` pone un punto bajo el número; `#RadCalendar_Normal` lo quita. PureBasic quitó `#PB_Calendar_Bold` en la 6.1x.
- **Ratón:** flechas de mes, clic en un día (también de los meses vecinos), rueda.
- **Teclado:** flechas (día / semana), RePág/AvPág (mes), Inicio/Fin.
- **Eventos:** `Change`.

| Función | Descripción |
|---|---|
| `RadSetCalendarText(Months$, Days$)` | Nombres separados por comas; los días empiezan por domingo, como `DayOfWeek()`. Por defecto en español. Vale también para el Date. |
| `RadSetCalendarFirstDay(Day)` | Primer día de la semana: 0 = domingo, 1 = lunes (por defecto). |

### RadDateGadget

`RadDateGadget(#Gadget, x, y, Width, Height [, Mask$ [, Date [, Flags]]])`

- `Mask$` como `FormatDate()`: `%yyyy %yy %mm %dd %hh %ii %ss`. Por defecto `"%dd/%mm/%yyyy"`.
- `Date = 0`: ahora.
- **Flags:**
  - `#PB_Date_UpDown`: botones arriba/abajo en lugar del calendario;
  - `#PB_Date_CheckBox`: casilla para dejar la fecha sin valor; `GetGadgetState` devuelve 0 si está desmarcada.
- **Estado:** la fecha.
- **Texto:** la fecha con la máscara; `SetGadgetText` la lee con la máscara.
- **Atributos:** `#PB_Date_Minimum`, `#PB_Date_Maximum`.
- **Edición por partes:**
  - clic o Izquierda/Derecha elige la parte;
  - Arriba/Abajo y la rueda la cambian;
  - se pueden escribir los dígitos.
- **Calendario desplegable** (esquinas rectas):
  - se abre con el botón, Alt+Abajo o F4;
  - dentro: flechas, RePág/AvPág; Intro elige; Escape cierra.
- **Eventos:** `Change`.
- **Colores:** Front = texto, Back = campo.

### RadImageGadget

`RadImageGadget(#Gadget, x, y, Width, Height, ImageID [, Flags])`

- `ImageID` o número de imagen; 0 = sin imagen.
- **Flags:** `#PB_Image_Border`.
- La imagen se dibuja a su tamaño, arriba a la izquierda, como el estándar.
- **Atributo propio:** `#RadImage_Fit` (`$5AD5`) ajusta la imagen al gadget sin deformarla, centrada. También la amplía.
- **Estado:** el ImageID mostrado.
- **Eventos:** `LeftClick`, `LeftDoubleClick`, `RightClick`, `RightDoubleClick`.

### RadContainerGadget

`RadContainerGadget(#Gadget, x, y, Width, Height [, Flags])`

- Después se crean los gadgets de dentro (coordenadas relativas) y se termina con `RadCloseGadgetList()`.
- **Flags:**
  - `#PB_Container_BorderLess`: el valor por defecto;
  - `_Flat`, `_Single`, `_Raised`: borde de 1 px;
  - `_Double`: borde de 2 px;
  - `#RadGadget_BorderLess`: sin línea aunque tenga estilo. `#PB_Container_BorderLess` vale 0 y no sirve para esto.
- **Fondo:**
  - con borde o estilo (`"Card"`), `#RadColor_Surface`;
  - sin ellos, transparente (el de lo que tiene detrás).
- Los gadgets Radget de dentro heredan su tema y se deshabilitan u ocultan con él.
- No manda eventos.
- **Colores:** Back = fondo.

### RadPanelGadget

`RadPanelGadget(#Gadget, x, y, Width, Height)`

```purebasic
RadPanelGadget(#Panel, 10, 10, 400, 300)
  RadAddGadgetItem(#Panel, -1, "General")       ; abre la lista de la pestaña
    RadButtonGadget(#PB_Any, 10, 10, 100, 30, "Uno")
  RadAddGadgetItem(#Panel, -1, "Avanzado")      ; cierra la anterior y abre esta
    RadButtonGadget(#PB_Any, 10, 10, 100, 30, "Dos")
RadCloseGadgetList()                            ; uno solo al final
```

- Para añadir más tarde: `RadOpenGadgetList(#Panel, Pestaña)` … `RadCloseGadgetList()`.
- **Estado:** la pestaña activa.
- **Elementos:** `Count/Remove/ClearGadgetItems`, `Get/SetGadgetItemText`.
- **Atributos de lectura:** `#PB_Panel_ItemWidth`, `#PB_Panel_ItemHeight`, `#PB_Panel_TabHeight`.
- **Atributo propio** `#RadPanel_TabStyle` (`$5AD1`): `#RadTabs_Classic` (por defecto), `#RadTabs_Pills` o `#RadTabs_Underline`.
- Si las pestañas no caben, se estrechan.
- **Teclado** (con el foco en las pestañas): Izquierda/Derecha, Inicio/Fin.
- **Eventos:** `Change`.

### RadScrollAreaGadget

`RadScrollAreaGadget(#Gadget, x, y, Width, Height, InnerWidth, InnerHeight [, ScrollStep [, Flags]])`

- Después se crean los gadgets del área interior y se termina con `RadCloseGadgetList()`.
- **Flags:** `#PB_ScrollArea_*` se aceptan; el aspecto lo da el tema.
- **Atributos:** `#PB_ScrollArea_InnerWidth`, `_InnerHeight`, `_X`, `_Y`, `_ScrollStep`.
- **Ratón:**
  - barras;
  - rueda sobre el área y sobre los gadgets Radget de dentro que no la usan; Mayús+rueda desplaza en horizontal;
  - sobre un gadget nativo la rueda no llega.
- **Eventos:** `Change` al desplazarse.

### RadSplitterGadget

`RadSplitterGadget(#Gadget, x, y, Width, Height, #Gadget1, #Gadget2 [, Flags])`

- **Flags:**
  - `#PB_Splitter_Vertical`: gadgets a izquierda y derecha;
  - `#PB_Splitter_Separator`: se acepta;
  - `#PB_Splitter_FirstFixed` / `_SecondFixed`: ese gadget conserva su tamaño al redimensionar. Sin ellos, se mantiene la proporción.
- Los dos gadgets (estándar o Radget) deben estar en la misma lista que el splitter. Se colocan a sus lados; no se reparentan.
- **Estado:** posición del separador, es decir, el tamaño del primer gadget.
- **Atributos:** `#PB_Splitter_FirstMinimumSize`, `_SecondMinimumSize`, `_FirstGadget`, `_SecondGadget`.
- El gadget es el separador. Moverlo con `RadResizeGadget`, que recoloca los dos.
- **Eventos:** `Change`.

### RadPropertyGadget

`RadPropertyGadget(#Gadget, x, y, Width, Height [, Flags])` — *nuevo*: inspector de propiedades.

Un contenedor con filas «etiqueta | editor», agrupadas por separadores plegables. Hace lo mismo que la librería de usuario **PropertyGadget** (escrita en C), con las mismas funciones, índices, constantes y eventos, y añade lo propio de Radget: temas, estilos, DPI, separadores en caja y etiquetas arrastrables en todos los sistemas.

- **Flags:** `#PB_ScrollArea_*`. El inspector es un `RadScrollAreaGadget`: se desplaza con la barra o la rueda.
- Como el nativo, no deja su lista de gadgets abierta: no hace falta `RadCloseGadgetList()`.
- Las filas se crean con los gadgets Radget (`RadNumberGadget`, `RadStringGadget`, `RadComboBoxGadget`, `RadTrackBarGadget`…), así que siguen el tema y se recorren con Tab.
- Con `RadgetMacros.pbi`, las funciones se llaman con los nombres del nativo (`PropertyGadget`, `AddPropertyText`…), aunque la librería nativa esté instalada. Las constantes `#Property_*` se definen solo si no existen; tienen los mismos valores que las `#RadProperty_*`.

```purebasic
RadPropertyGadget(#Props, 10, 10, 360, 500)
RadSetGadgetAttribute(#Props, #RadProperty_SeparatorStyle, #RadSeparator_Box)

RadAddPropertySeparator(#Props, "Transformación")
Pos   = RadAddPropertyVector3(#Props, "Posición", 0, 1.5, 0)
Scale = RadAddPropertyVector3(#Props, "Escala", 1, 1, 1, 2, #RadProperty_Locked)
RadAddPropertySeparator(#Props, "Material")
Color = RadAddPropertyColorAlpha(#Props, "Color", RGBA(80, 160, 255, 255))
Tex   = RadAddPropertyResource(#Props, "Textura", "", "Imágenes|*.png;*.jpg|Todos|*")

; en el bucle de eventos
If EventGadget() = #Props And RadEventType() = #PB_EventType_Change
  Item = RadPropertyEventItem(#Props)
  Debug RadGetPropertyLabel(#Props, Item) + " = " + RadGetPropertyText(#Props, Item)
EndIf
```

#### Tipos de fila

Cada `RadAddProperty*` devuelve el índice de la fila, o -1 si falla. Los separadores también cuentan como fila.

| Función | Fila |
|---|---|
| `RadAddPropertySeparator(#G, Text$)` | Cabecera de un grupo, que llega hasta el siguiente separador. Plegable. |
| `RadAddPropertyText(#G, Label$, Text$)` | Texto editable. |
| `RadAddPropertyInfo(#G, Label$, Text$)` | Texto de solo lectura. Si no cabe en el ancho, la fila crece en alto. |
| `RadAddPropertyNumber(#G, Label$, Value, Min, Max)` | Número entero. |
| `RadAddPropertyFloat(#G, Label$, Value.d, Min.d, Max.d [, Decimals])` | Decimal. `Decimals` por defecto 2 (0–10). |
| `RadAddPropertyCombo(#G, Label$, Items$, Selected)` | Lista desplegable. Elementos separados por `\|`. |
| `RadAddPropertyCheckBox(#G, Label$, State)` | Casilla. |
| `RadAddPropertyButton(#G, Label$, Text$)` | Botón: al pulsarlo envía `#PB_EventType_LeftClick`. |
| `RadAddPropertySlider(#G, Label$, Value, Min, Max)` | Slider entero con el valor editable al lado. |
| `RadAddPropertySliderFloat(#G, Label$, Value.d, Min.d, Max.d [, Decimals])` | Slider decimal con el valor editable al lado. |
| `RadAddPropertyColor(#G, Label$, Color)` | Color: muestra, `#RRGGBB` editable y botón del selector del sistema. |
| `RadAddPropertyColorAlpha(#G, Label$, Color)` | Color con transparencia: `RGBA()`, `#RRGGBBAA` y campo de alfa. |
| `RadAddPropertyVector2(#G, Label$, x.d, y.d [, Decimals [, Flags]])` | Vector de 2 componentes (X, Y). |
| `RadAddPropertyVector3(#G, Label$, x.d, y.d, z.d [, Decimals [, Flags]])` | Vector de 3 (X, Y, Z). |
| `RadAddPropertyVector4(#G, Label$, x.d, y.d, z.d, w.d [, Decimals [, Flags]])` | Vector de 4 (X, Y, Z, W). |
| `RadAddPropertyFile(#G, Label$, Path$ [, Pattern$ [, Flags]])` | Archivo: ruta editable y botón con `OpenFileRequester()`. `Pattern$` como en el requester (por defecto todos los archivos). `#RadProperty_FileSave` usa `SaveFileRequester()`. |
| `RadAddPropertyFolder(#G, Label$, Path$)` | Carpeta: ruta editable y botón con `PathRequester()`. |
| `RadAddPropertyResource(#G, Label$, Path$ [, Pattern$])` | Recurso (textura, malla, material…): miniatura, ruta, botón e información. Ocupa dos filas. Admite soltar archivos. |

Flags de los vectores: `#RadProperty_Lockable` añade el candado para bloquear las proporciones; `#RadProperty_Locked` igual, y empieza bloqueado.

#### Consulta y cambio

| Función | Descripción |
|---|---|
| `RadGetPropertyValue(#G, Index)` / `RadSetPropertyValue(#G, Index, Value)` | Valor entero: número, posición del slider, índice del combo, color `RGB` o `RGBA`, estado de la casilla, separador plegado (1) o no (0). |
| `RadGetPropertyFloat(#G, Index)` / `RadSetPropertyFloat(#G, Index, Value.d)` | Valor decimal. En las filas que no son decimales, convierte desde y hacia el valor entero. |
| `RadGetPropertyText(#G, Index)` / `RadSetPropertyText(#G, Index, Text$)` | Valor como texto: el texto, el elemento del combo, `"#RRGGBB"` / `"#RRGGBBAA"`, `"1.50"`, la ruta, el texto del botón, `"1.00, 2.50, -3.00"` para un vector… |
| `RadGetPropertyLabel(#G, Index)` / `RadSetPropertyLabel(#G, Index, Label$)` | Etiqueta (en un separador, su texto). |
| `RadGetPropertyType(#G, Index)` | `#RadProperty_Separator`, `_Text`, `_Number`, `_Combo`, `_Slider`, `_Color`, `_CheckBox`, `_Float`, `_Button`, `_File`, `_Folder`, `_Vector3`, `_Vector2`, `_SliderFloat`, `_ColorAlpha`, `_Info`, `_Vector4`, `_Resource`, o -1. |
| `RadCountProperties(#G)` | Número de filas. |
| `RadPropertyEventItem(#G)` | Índice de la última fila que ha cambiado el usuario. |
| `RadGetPropertyVector(#G, Index, Component)` | Componente `#RadProperty_X`, `_Y`, `_Z` o `_W` de un vector (0 si no existe). |
| `RadSetPropertyVector2(#G, Index, x.d, y.d)` / `…Vector3(…, z.d)` / `…Vector4(…, z.d, w.d)` | Cambia un vector. Se ignora si la fila tiene otro número de componentes. |
| `RadSetPropertyTexts(Ninguno$, NoEncontrado$, Carpeta$ [, TodosLosArchivos$])` | Textos propios del inspector (por defecto en español): información de un recurso sin ruta (`"Ninguno"`), con una ruta que no existe (`"No encontrado"`) o que es una carpeta (`"Carpeta"`), y patrón por defecto de los selectores de archivo (`"Todos los archivos (*)\|*"`). Un texto vacío deja el actual. Afecta a todos los inspectores, también a las filas ya creadas. |
| `RadSetPropertyVectorNames(#G, Index, Names$)` | Nombres de los componentes, separados por `\|`: `"X\|Y\|W\|H"`, `"U\|V"`… |
| `RadSetPropertyVectorLock(#G, Index, State)` / `RadGetPropertyVectorLock(#G, Index)` | Bloquea o consulta las proporciones de un vector (aunque no tenga candado). |
| `RadSetPropertyResourceImage(#G, Index, Image)` | Vista previa propia para un recurso (se guarda una copia). `#PB_Default` vuelve a la automática; cambiar la ruta, también. |
| `RadSetPropertyCollapsed(#G, Index, State)` / `RadGetPropertyCollapsed(#G, Index)` | Pliega, despliega o consulta el grupo de un separador. |
| `RadDisableProperty(#G, Index, State)` | Deshabilita una fila (o la cabecera de un grupo). |
| `RadRemoveProperty(#G, Index)` / `RadClearProperties(#G)` | Quita una fila / todas. Al quitar un separador, sus filas pasan al grupo anterior. |
| `RadFreePropertyGadget(#G)` / `RadResizePropertyGadget(#G, x, y, Width, Height)` | Como `RadFreeGadget` / `RadResizeGadget`, que también valen. |

Las filas de un grupo plegado siguen existiendo: se leen y se cambian por código normalmente. Los cambios por código no mandan eventos.

#### Aspecto

| Función / atributo | Descripción |
|---|---|
| `#RadProperty_SeparatorStyle` (`$5ADE`) | Atributo (`RadSetGadgetAttribute`) para todo el inspector: `#RadSeparator_Classic` (por defecto, banda de lado a lado como el nativo) o `#RadSeparator_Box` (cada grupo es una caja con esquinas redondeadas, estilo `Card`). |
| `RadSetPropertyLabelWidth(#G, Width)` | Ancho de la columna de etiquetas (por defecto 120). |
| `RadSetPropertyRowHeight(#G, Height)` | Alto de las filas (por defecto 30). |
| `RadSetPropertySeparatorColor(#G, FrontColor, BackColor)` | Colores de las cabeceras. `#PB_Default` vuelve al tema. |

El resto del aspecto lo da el tema del inspector, que se aplica a todas sus filas (`RadSetGadgetTheme`, `RadSetGlobalTheme`).

#### Eventos

- `#PB_EventType_Change` cuando el usuario cambia un valor, con `RadPropertyEventItem()` apuntando a la fila.
- `#PB_EventType_LeftClick` al pulsar una fila de botón.
- Plegar o desplegar un grupo no manda eventos. El desplazamiento del inspector tampoco: `RadEventType()` devuelve `#RadEventType_Ignored`.
- Funciona igual con `BindGadgetEvent()`.

#### Manejo

- **Grupos:** clic en la cabecera, o Espacio / Intro con el foco en ella, pliega o despliega el grupo con una animación. Izquierda pliega y Derecha despliega. Plegado, Tab no entra en sus filas.
- **Arrastrar para cambiar valores:** en las filas de número y de decimal, arrastrando la etiqueta en horizontal. En los vectores, arrastrando el nombre de cada componente.
  - Cada píxel suma 1 en los enteros y 0.1 en los decimales.
  - Mayús: 10 veces más fino. Ctrl (Cmd en macOS): 10 veces más rápido. Es como el nativo, y como en un `RadNumberGadget` suelto.
- **Rueda:** sobre un campo numérico desplaza el inspector, para no cambiar valores sin querer.
- **Decimales:** se aceptan `.` o `,` como separador (y `1e-3`). El valor se ajusta a Min/Max y a los decimales y avisa al confirmar (Intro o al salir del campo) o al arrastrar.
- **Vectores:** con `RadSetPropertyText()` se aceptan `"1.5, 2, 3"`, `"1,5; 2; 3"` o `"1.5 2 3"`: la coma solo separa si la sigue un espacio; si no, es coma decimal. Con las proporciones bloqueadas, al cambiar un componente los demás se escalan respecto a los valores del inicio de la edición, para que escribir `0.5` (pasando por `0`) no las pierda. Un componente que vale 0 sigue en 0.
- **Colores:** el hexadecimal solo cuenta cuando es un color válido, y al salir del campo se normaliza. Clic en la muestra o en el botón: `ColorRequester()`. El selector del sistema no tiene alfa, así que se conserva el actual. La muestra se dibuja sobre un damero para que se vea la transparencia.
- **Archivo y carpeta:** el botón abre el requester con la etiqueta como título y la ruta actual. Si se cancela, no cambia nada. Escribir la ruta también manda `Change`.
- **Recursos:**
  - La miniatura es la propia imagen (PNG o JPEG: el inspector registra esos decodificadores; BMP siempre se lee). Si no es una imagen, se dibuja una hoja con la extensión.
  - La información muestra `512 × 256 · 12.3 KB` para una imagen, `OBJ · 12.3 KB` para otro archivo, o «No encontrado», «Carpeta» o «Ninguno».
  - Un clic en la miniatura o en el botón abre `OpenFileRequester()` con el patrón.
  - Se pueden soltar archivos del sistema, o texto arrastrado con `DragText()`, sobre la miniatura o la ruta. Se usa el primero, y solo si cumple los filtros del patrón (`*` y `?`, sin distinguir mayúsculas) y no es una carpeta.

Diferencias con la librería nativa:
- Los decimales avisan al confirmar o al arrastrar, no en cada tecla.
- Arrastrar las etiquetas funciona en los tres sistemas (en el nativo, solo en Linux).
- Soltar una carpeta sobre un recurso no se acepta.
- Se añaden: separadores en caja, filas de información de alto variable, temas, estilos y DPI.

Ejemplos: `examples/Fase8/Fase8_Propiedades.pb`, `Fase8_Compuestas.pb`, `Fase8_Archivos.pb` y `Fase8_Mejoras.pb`.

---

## 14. Menús

> Radget dibuja los **menús emergentes** y la **barra de menú** (salvo en macOS, donde por defecto la barra es la del sistema). Funcionan como los menús de PureBasic. Probados en Linux, Windows y macOS.

Mismas funciones que la librería Menu de PureBasic, con el prefijo `Rad`, los mismos parámetros, los mismos IDs de elemento y el mismo evento (`#PB_Event_Menu` + `EventMenu()`).

```purebasic
RadCreateImageMenu(0, WindowID(0))
RadMenuTitle("&Archivo")
RadMenuItem(1, "Abrir…", RadSymbolImage(#RadSymbol_Open))
RadMenuItem(2, "Guardar", RadSymbolImage(#RadSymbol_Save))
RadSetMenuItemShortcut(0, 2, #PB_Shortcut_Control | #PB_Shortcut_S)   ; texto + atajo
```

### Macros

Las macros de menú **no** se activan solo con `RadgetMacros.pbi`: hay que definir antes la constante `#RadgetMenus`. Sin ella, los menús siguen siendo los nativos aunque los gadgets usen Radget.

```purebasic
XIncludeFile "Radget.pbi"
#RadgetMenus = #True
XIncludeFile "RadgetMacros.pbi"
```

### Funciones

| Función | Notas |
|---|---|
| `RadCreateMenu(#Menu, WinID [, Flags])`, `RadCreateImageMenu(#Menu, WinID [, Flags])` | Barra de menú de una ventana. Admiten `#PB_Any`. |
| `RadCreatePopupMenu(#Menu [, Flags])`, `RadCreatePopupImageMenu(#Menu [, Flags])` | Menú emergente. |
| `RadMenuTitle(Title$)`, `RadMenuItem(ID, Text$ [, Imagen])`, `RadMenuBar()`, `RadOpenSubMenu(Text$ [, Imagen])`, `RadCloseSubMenu()` | Construyen el último menú creado con `Rad*`. El texto del atajo va tras `#TAB$`, como en el nativo. |
| `RadSetMenuItemState`, `RadGetMenuItemState`, `RadSetMenuItemText`, `RadGetMenuItemText`, `RadSetMenuTitleText`, `RadGetMenuTitleText`, `RadDisableMenuItem` | Como las nativas. Con un ID repetido en el mismo menú, `Set*` cambia todas las entradas. |
| `RadHideMenu`, `RadFreeMenu`, `RadIsMenu`, `RadMenuID`, `RadMenuHeight()` | Como las nativas. |
| `RadDisplayPopupMenu(#Menu, WinID [, x, y])` | Posición en la pantalla; sin ella, donde está el ratón. |
| `RadBindMenuEvent(#Menu, ID, @Callback())`, `RadUnbindMenuEvent` | Como las nativas. |

Imagen: número de imagen o `ImageID` (como en el resto de Radget). `0` = sin imagen, como en el nativo, así que la imagen número 0 se pasa con `ImageID(0)`. Las imágenes de `RadSymbolImage()` valen tal cual.

Con un número de menú que no es de Radget, las funciones llaman a la nativa.

Flags propios de creación:

| Flag | Efecto |
|---|---|
| `#RadMenu_Native` (`$10000000`) | El menú es siempre el nativo. |
| `#RadMenu_Radget` (`$20000000`) | macOS: barra propia dentro de la ventana. Por defecto, en macOS la barra es la del sistema (arriba de la pantalla) y solo los menús emergentes son de Radget. |

### Mejoras

| Función | Descripción |
|---|---|
| `RadSetMenuItemGroup(#Menu, ID, Grupo)` / `RadGetMenuItemGroup` | Opciones excluyentes (`0` = ninguno). Al elegir una (ratón, teclado o atajo), Radget la marca y desmarca las demás de su grupo. `RadSetMenuItemState(..., 1)` también desmarca las demás. |
| `RadSetMenuItemShortcut(#Menu, ID, Atajo [, Ventana])` / `RadGetMenuItemShortcut` | Escribe el texto del atajo (`"Ctrl+Mayús+S"`; en macOS `"⇧⌘S"`) y hace el `AddKeyboardShortcut` en la ventana de la barra. En un menú emergente, en la ventana indicada; sin ella, solo se escribe el texto. `0` quita el atajo. El atajo manda el mismo `EventMenu()` que el elemento. |
| `RadMenuShortcutText(Atajo)` | Texto de un atajo `#PB_Shortcut_*`. |
| `#RadShortcut_Primary` | Modificador principal de los atajos: `#PB_Shortcut_Command` en macOS y `#PB_Shortcut_Control` en Windows y Linux. Evita el `CompilerIf` en cada programa: `RadSetMenuItemShortcut(#Menu, #Guardar, #RadShortcut_Primary \| #PB_Shortcut_S)` es Cmd+S en el Mac y Ctrl+S en los demás. También vale con `AddKeyboardShortcut`. |
| `RadSetMenuKeyNames(Ctrl$, Mayús$, Alt$ [, Cmd$])` | Nombres de los modificadores (por defecto `Ctrl`, `Mayús`, `Alt`). |
| `RadSetMenuKeyName(Tecla, Nombre$)` | Nombre de una tecla `#PB_Shortcut_*` en el texto de los atajos (por defecto en español: `Intro`, `Espacio`, `Retroceso`, `Supr`, `Inicio`, `Fin`, `RePág`, `AvPág`, `Izquierda`, `Derecha`, `Arriba`, `Abajo`). `""` vuelve al nombre por defecto. Llamarla antes de poner los atajos: no cambia los ya escritos. |
| `RadCountMenuEntries(#Menu)`, `RadGetMenuEntryInfo(#Menu, Índice)` | Recorren el modelo: `"Nivel\|Tipo\|ID\|Texto\|Atajo\|Estado\|Deshabilitado\|Grupo"` (Tipo: `Title`, `Item`, `Bar`, `Sub`; en un `Sub`, el ID es su número o -1). |

#### Cambiar un menú ya creado

Pensado para listas que cambian, como los archivos recientes.

| Función | Descripción |
|---|---|
| `RadOpenSubMenu(Text$ [, Imagen [, IDSubmenú]])` | El tercer parámetro da un número al submenú para poder cambiarlo después. No manda eventos; conviene un número que no use ningún elemento. |
| `RadClearSubMenu(#Menu, IDSubmenú)` | Quita todo lo que hay dentro del submenú (con sus atajos e iconos). |
| `RadEditSubMenu(#Menu, IDSubmenú)` … `RadCloseSubMenu()` | Las `RadMenuItem`, `RadMenuBar` y `RadOpenSubMenu` de en medio se añaden al final del submenú. Devuelve `#False` si no lo encuentra. |
| `RadRemoveMenuItem(#Menu, ID)` | Quita un elemento (todas las entradas con ese ID). |
| `RadDisableMenuItem(#Menu, IDSubmenú, Estado)` | También deshabilita un submenú entero. Un submenú vacío no se abre. |

- Si el menú está abierto al cambiarlo, se cierra.
- En un menú nativo (barra de macOS, `#RadMenu_Native`), cada cambio rehace el menú nativo a partir del modelo, con sus marcas, deshabilitados y `RadBindMenuEvent`. Un submenú nativo no se puede deshabilitar.

```purebasic
; al crear el menú
RadOpenSubMenu("Recientes", RadSymbolImage(#RadSymbol_Folder), #SubRecientes)
RadCloseSubMenu()

; cada vez que cambia la lista
RadClearSubMenu(#Menu, #SubRecientes)
RadEditSubMenu(#Menu, #SubRecientes)
  ForEach Recientes()
    RadMenuItem(#Reciente0 + ListIndex(Recientes()), GetFilePart(Recientes()))
  Next
  RadMenuBar()
  RadMenuItem(#BorrarRecientes, "Borrar la lista")
RadCloseSubMenu()
RadDisableMenuItem(#Menu, #SubRecientes, Bool(ListSize(Recientes()) = 0))
```

### Menús emergentes propios

`RadDisplayPopupMenu()` abre una ventana sin borde por nivel (el menú y cada submenú abierto), dibujada con el tema activo, nítida con DPI y con esquinas rectas.

- **Contenido:** iconos (solo en los menús creados con `RadCreatePopupImageMenu`), marcas (`RadSetMenuItemState`), punto en las opciones de un grupo, atajos alineados a la derecha, flecha de submenú, separadores y elementos deshabilitados.
- **Ratón:** el resaltado aparece y se desvanece. Pasar por un submenú lo abre a los 250 ms, y se puede ir en diagonal hacia un submenú abierto pasando por otras filas sin cerrarlo. Un clic elige, y también soltar el botón tras abrir el menú arrastrando.
- **Teclado:** Arriba/Abajo (se saltan separadores y deshabilitados), Inicio/Fin, Derecha/Intro/Espacio abren un submenú, Izquierda cierra un submenú, Escape cierra un nivel, Intro/Espacio eligen. Al pulsar una tecla se subrayan las letras marcadas con `&`; pulsar una elige ese elemento (si hay varios con la misma letra, los recorre). Sin `&`, una letra recorre los que empiezan por ella.
- **Pantalla:** si no cabe a la derecha o abajo, se abre hacia el otro lado (también los submenús). Si es más alto que la pantalla, aparecen flechas arriba y abajo: pasar el ratón por ellas, la rueda o el teclado desplazan.
- **Cierre:** al elegir, con Escape, al hacer clic fuera o al mover o redimensionar la ventana. Tras elegir o con Escape, el foco vuelve a la ventana y al gadget que lo tenían.
- **Evento:** `#PB_Event_Menu` en la ventana pasada a `RadDisplayPopupMenu`, con `EventMenu()` = ID del elemento y `EventData()` = `#RadMenuEventTag`. Antes se llaman los `RadBindMenuEvent` de ese menú, y los grupos (`RadSetMenuItemGroup`) se marcan solos.
- Cambiar el texto, la marca o el estado de un elemento con el menú abierto lo redibuja.
- **Aparición:** el contenido baja un poco y aparece sobre el fondo (unos 100 ms; la ventana no puede ser semitransparente sin APIs). Sigue a `RadSetAnimations`.

### Barra de menú propia

`RadCreateMenu` / `RadCreateImageMenu` crean en la ventana:

- **la barra**, arriba y de lado a lado, dibujada con el tema;
- **debajo, un contenedor sin borde que ocupa el resto de la ventana y queda abierto**: los gadgets que se creen después caen dentro, con `y = 0` justo debajo de la barra, igual que con el menú nativo.

Los dos se anclan a la ventana. `RadMenuHeight()` (`MenuHeight()` con las macros) devuelve el alto de la barra, así que el código habitual `WindowHeight(#Win) - MenuHeight()` da el alto disponible. Hay que crear el menú **antes** que los gadgets, como se hace siempre.

- **Ratón:** un clic en un título abre su menú debajo (y lo resalta con el color de acento); otro clic lo cierra. Con un menú abierto, pasar por otro título lo cambia. Pulsar en un título, arrastrar y soltar sobre un elemento lo elige.
- **Teclado:** F10 entra en la barra (Izquierda/Derecha; Abajo, Intro o Espacio abren; una letra con `&` abre ese título; Escape o F10 salen y devuelven el foco). Alt+letra abre directamente el título con esa letra marcada con `&`. Con un menú de la barra abierto, Izquierda/Derecha pasan al título anterior/siguiente y Escape vuelve a la barra.
- **Títulos que no caben:** pasan a un botón `»` al final, con cada título como submenú.
- Con un menú abierto, la caja de acento del título se desliza al pasar a otro y el texto cambia de color según lo cubre.
- Su alto depende del tema (fuente y `PaddingY`): al cambiar de tema, de fuente o de estilo, la barra cambia de alto y el contenedor se recoloca.
- `RadHideMenu` oculta la barra y el contenedor sube a ocupar la ventana. `RadFreeMenu` quita la barra; el contenedor y sus gadgets se quedan.
- Los clics en el fondo del contenedor llegan a la ventana como `#PB_Event_LeftClick` / `#PB_Event_RightClick`, igual que sin él.
- **Atajos en la barra nativa de macOS:** PureBasic toma el texto tras `#TAB$` como atajo de verdad (el equivalente de teclado del elemento) y solo lo entiende escrito como `"Shift+Cmd+S"`; con símbolos o nombres traducidos enseña solo el primer carácter. Por eso Radget le pasa los atajos de `RadSetMenuItemShortcut` en ese formato (macOS los dibuja con sus símbolos) y no hace además el `AddKeyboardShortcut`, que los mandaría dos veces. Solo letras, números, signos y teclas F; otras teclas (Intro, Supr, flechas…) van con `AddKeyboardShortcut` y no se ven en el menú. Un atajo escrito a mano en el texto del elemento no se muestra en la barra nativa, porque sería también de verdad y les quitaría las teclas a los campos de texto.
- En macOS la barra es la del sistema salvo con `#RadMenu_Radget`. Si Radget no conoce el número de la ventana (una ventana `#PB_Any` que no está activa ni pasada a `RadApplyThemeToWindow`), también se usa la nativa.

### Aspecto

| Función / flag | Descripción |
|---|---|
| `#RadMenu_NoClient` (`$04000000`) | Flag de creación de la barra: sin contenedor debajo. El programa coloca sus gadgets bajo la barra con `RadMenuHeight()`. Necesario con una vista 3D (`OpenWindowedScreen`), que el contenedor taparía. Ver la demo del editor de escenas. |
| `#RadMenu_TintIcons` (`$08000000`) | Flag de creación: los iconos del menú se tiñen con el color del texto (siguen al tema, al resaltado y al deshabilitado). Pensado para los de `RadSymbolImage()`. |
| `RadSetMenuItemIcon(#Menu, ID, Imagen [, Flags [, Color]])` | Cambia el icono de un elemento. `Flags` = `#RadIcon_Tint` (por defecto) o 0; `Color` = color propio del icono teñido (sobre el resaltado, el del texto resaltado). `#PB_Default` como imagen lo quita. No cambia el icono de una barra nativa (macOS). |
| `RadSetMenuTheme(#Menu, Tema$)` / `RadGetMenuTheme` | Tema propio del menú y de su barra (`""` = el global). |
| `RadSetMenuStyle(#Menu, Estilos$)` / `RadGetMenuStyle` | Estilos del menú y de su barra: `Compact`, `Subtle`, `Square` o propios (con `RadStyleSet*`). |

### Menús contextuales

| Función | Descripción |
|---|---|
| `RadSetGadgetPopupMenu(Gadget, #Menu)` | El menú se abre solo con el clic derecho sobre el gadget y, en un gadget Radget, también con la tecla Menú o Mayús+F10 (junto a la esquina del gadget). Vale para gadgets Radget y nativos, y para menús Radget y nativos. En los campos de texto sustituye al menú de edición. `#PB_Default` lo quita. |
| `RadGetGadgetPopupMenu(Gadget)` | Menú asignado (`#PB_Default` = ninguno). |

El menú de edición de los campos de texto (String, Editor, Spin, Number, ComboBox editable, celdas del ListIcon) es un menú emergente de Radget con el tema del gadget. Sus elementos usan los ID `$5AD0`–`$5AD5` y sus eventos llegan también al bucle.

Colores que usan: fondo `Surface`, borde y separadores `Border`, resaltado `Accent` con texto `AccentText` (en un elemento deshabilitado, `ControlHover`), atajos `TextMuted`, deshabilitados `TextDisabled`; en la barra, el ratón `ControlHover`. Radio del resaltado: el del tema, como mucho 4. Alto de fila: línea de texto + 2 × `PaddingY` + 2.

Ejemplos: `examples/Fase9/Fase9_Modelo.pb` (API `Rad*`), `Fase9_Macros.pb` (programa nativo con las macros), `Fase9_Emergentes.pb` (menús emergentes), `Fase9_Barra.pb` (barra de menú), `Fase9_Estilos.pb` (aspecto y animaciones), `Fase9_Contextual.pb` (menús contextuales) y `Fase9_Recientes.pb` (cambiar un menú ya creado: archivos recientes). La demo del editor de escenas (`examples/Demo/Demo_Editor.pb`) usa una barra con `#RadMenu_NoClient` sobre la vista 3D y un menú contextual en el árbol.

---

## 15. Diferencias con los gadgets estándar

- **Eventos de más:** el canvas Radget manda eventos que el nativo no manda. Usar `RadEventType()`, o `EventType()` con las macros.
- **Contenedores:** se cierran con `RadCloseGadgetList()` y se reabren con `RadOpenGadgetList()`. Con las macros, `CloseGadgetList()` y `OpenGadgetList()` ya los llaman.
  - Radget lleva su propia pila de listas, porque PureBasic no distingue la lista de un contenedor de la de la ventana.
  - Cerrar un contenedor Radget con el comando nativo descoloca esa pila.
- **Gadgets de varias piezas** (Frame, Panel, ScrollArea, Splitter, listas con barras): moverlos, ocultarlos y liberarlos con las funciones `Rad*` o las macros, no con los comandos nativos.
- **Option:** un gadget nativo creado entre dos opciones no corta el grupo.
- **Dibujo aplazado:** los cambios desde el programa se ven al volver al bucle de eventos (ver [11](#11-dibujo-y-rendimiento)).
- **Tab:**
  - solo recorre gadgets Radget; los nativos se alcanzan con el ratón o con Tab desde otro nativo;
  - un atajo propio del programa con Tab en esa ventana se pierde mientras un gadget Radget tiene el foco.
- **Ventanas desplegables** (ComboBox, Date): tienen esquinas rectas porque son una ventana emergente.
- **Encima de una vista 3D** (`OpenWindowedScreen`): los gadgets Radget se ven encima sin parpadeo, pero sus esquinas no pueden ser transparentes. Usar el estilo `Square` en todo lo que vaya encima. Los gadgets nativos quedan debajo de la vista.
- **ListIcon:** Radget no ordena los datos; solo pinta la flecha. Al reordenar columnas, los números de columna no cambian (como en el estándar).
- **Editor:** sin formato enriquecido. Tab no escribe un tabulador.
- **Calendar / Date:** textos en español y semana desde el lunes por defecto. Para marcar días se usa `#RadCalendar_Marked`.
- **Menús emergentes:** mientras están abiertos, su ventana está activa (para recibir el teclado), así que la del programa se ve inactiva. Tienen esquinas rectas y sin sombra (son ventanas sin borde). El clic que cierra un menú al pulsar fuera llega también a lo que se ha pulsado. `DisplayPopupMenu()` no espera a que se cierre el menú (en Windows, el nativo sí).
- **Barra de menú propia:** los gadgets creados después del menú quedan dentro de un contenedor Radget bajo la barra. F10 y Alt+letra de los títulos son atajos de la ventana: un atajo propio del programa con esas teclas se pierde.
- **Menús:** las funciones de construcción (`RadMenuItem`…) trabajan sobre el último menú creado con `Rad*`; no mezclar en la misma construcción `CreateMenu` nativo con `RadMenuItem`.
- **Al cerrar una ventana**, conviene liberar sus gadgets con `RadFreeGadget()` (o `FreeGadget()` con las macros).
- **Blanco en ejecutables de 32 bits:** `RGBA(255, 255, 255, 255)` vale -1, igual que `#PB_Default`, así que pasado tal cual se entiende como "color del tema". Para un blanco opaco, usar `RGB(255, 255, 255)`. Internamente, Radget guarda ese blanco con alfa 254 (a la vista es igual), y `RadThemeGetColor` lo devuelve así. En 64 bits no pasa.
