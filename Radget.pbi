;==============================================================================
; Radget - Gadgets personalizables para PureBasic basados en CanvasGadget
;------------------------------------------------------------------------------
; Versión : 1.0
; Requiere: PureBasic 6.50 o superior
; Licencia: MIT (ver LICENSE)
;
; Uso:
;   XIncludeFile "Radget.pbi"          ; API con prefijo Rad...
;   XIncludeFile "RadgetMacros.pbi"    ; (opcional) sustituye los comandos estándar
;
; Recomendado: activar "Enable DPI aware executable" en las opciones del
; compilador para que los gadgets se dibujen nítidos con escalado > 100 %.
;==============================================================================

CompilerIf #PB_Compiler_Version < 640
  CompilerError "Radget requiere PureBasic 6.40 o superior."
CompilerEndIf

DeclareModule Radget
  EnableExplicit

  #Radget_Version$ = "1.0"

  ;--- Colores de un tema ------------------------------------------------------
  Enumeration RadColor
    #RadColor_WindowBack        ; fondo de la ventana (lo que queda detrás del gadget)
    #RadColor_Text              ; texto normal
    #RadColor_TextDisabled      ; texto deshabilitado
    #RadColor_Control           ; relleno de controles
    #RadColor_ControlHover      ; relleno con el ratón encima
    #RadColor_ControlPressed    ; relleno pulsado
    #RadColor_ControlDisabled   ; relleno deshabilitado
    #RadColor_Border            ; borde normal
    #RadColor_BorderHover       ; borde con el ratón encima
    #RadColor_BorderDisabled    ; borde deshabilitado
    #RadColor_Accent            ; color de acento (botón por defecto, toggle activo...)
    #RadColor_AccentHover
    #RadColor_AccentPressed
    #RadColor_AccentText        ; texto sobre color de acento
    #RadColor_FocusRing         ; indicador de foco
    #RadColor_Field             ; fondo de campos de entrada (Spin, String...)
    #RadColor_Track             ; pista de barras (ProgressBar, TrackBar, ScrollBar)
    #RadColor_Surface           ; fondo de los contenedores con borde o estilo, y del Panel
    #RadColor_TextMuted         ; texto secundario (subtítulos, notas)
    #RadColor_Success           ; estados: correcto
    #RadColor_Warning           ;          aviso
    #RadColor_Danger            ;          error / peligro
    #RadColor_Count
  EndEnumeration

  ;--- Valores numéricos de un tema (unidades lógicas, sin escalar) ------------
  Enumeration RadValue
    #RadValue_Radius            ; radio de las esquinas (0 = rectas)
    #RadValue_BorderWidth       ; grosor del borde
    #RadValue_FocusWidth        ; grosor del borde cuando el gadget tiene el foco
    #RadValue_PaddingX          ; margen interior horizontal
    #RadValue_PaddingY          ; margen interior vertical
    #RadValue_FontSize          ; tamaño en puntos de la fuente del tema (si se ha
                                ; puesto nombre con RadThemeSetFont; 0 = 10 puntos)
    #RadValue_BorderStyle       ; #RadBorder_Solid / _Dashed / _Dotted
    #RadValue_Count
  EndEnumeration

  Enumeration RadBorder
    #RadBorder_Solid
    #RadBorder_Dashed
    #RadBorder_Dotted
  EndEnumeration

  #RadRadius_Pill = 1000        ; radio de "pastilla" (extremos redondos)

  ;--- Temas -------------------------------------------------------------------
  ; Temas predefinidos: "Light" y "Dark"
  Declare.i RadThemeExists(Name$)
  Declare.i RadThemeCopy(NewName$, FromName$)
  Declare   RadThemeSetColor(Name$, ColorType, Color)
  Declare.i RadThemeGetColor(Name$, ColorType)
  Declare   RadThemeSetValue(Name$, ValueType, Value.d)
  Declare.d RadThemeGetValue(Name$, ValueType)
  Declare   RadThemeSetFont(Name$, FontName$)
  Declare   RadSetGlobalTheme(Name$)
  Declare.s RadGetGlobalTheme()
  Declare   RadSetGadgetTheme(Gadget, Name$)
  Declare.s RadGetGadgetTheme(Gadget)
  Declare   RadApplyThemeToWindow(Window, Name$ = "")
  Declare.i RadOpenWindow(Window, x, y, Width, Height, Title$, Flags = #PB_Window_SystemMenu, ParentID = 0)  ; se muestra ya pintada
  Declare.s RadThemeGetFont(Name$)
  Declare.s RadThemeColorName(ColorType)       ; "Accent" para #RadColor_Accent...
  Declare.s RadThemeValueName(ValueType)       ; "Radius" para #RadValue_Radius...
  Declare.i RadThemeSave(Name$, File$)         ; archivo de preferencias de texto
  Declare.s RadThemeLoad(File$, Name$ = "")    ; devuelve el nombre del tema cargado

  ;--- Estilos -----------------------------------------------------------------
  ; Un estilo cambia solo algunos colores/valores del tema activo del gadget, así
  ; que sigue funcionando al cambiar de tema. Theme$ = "" vale para todos los
  ; temas; con un nombre de tema, solo para ese (y tiene prioridad).
  ; Un gadget puede llevar varios estilos separados por espacios: "Chip Soft".
  ; Predefinidos: Primary, Flat, Chip, Card, Dashed, Muted, Soft, Caption, Key, Square,
  ; Compact (menos margen vertical) y Subtle (acento en gris suave: menús)
  ; (los últimos se imponen: "Chip Square" = chip con esquinas rectas)
  Declare   RadStyleSetColor(Style$, ColorType, Color, Theme$ = "")
  Declare   RadStyleSetColorRef(Style$, ColorType, FromColorType, Theme$ = "")
  Declare   RadStyleSetColorMix(Style$, ColorType, ColorTypeA, ColorTypeB, PercentA.d, Theme$ = "")
  Declare   RadStyleSetValue(Style$, ValueType, Value.d, Theme$ = "")
  Declare   RadStyleSetFont(Style$, FontName$, Theme$ = "")
  Declare   RadStyleClear(Style$, Theme$ = "")
  Declare.i RadStyleExists(Style$)
  Declare   RadSetGadgetStyle(Gadget, Style$)
  Declare.s RadGetGadgetStyle(Gadget)

  ;--- Eventos -----------------------------------------------------------------
  ; El canvas manda eventos que el gadget estándar no mandaría (MouseMove,
  ; MouseEnter, LeftClick al soltar fuera del botón...). RadEventType() se usa
  ; en lugar de EventType() y devuelve #RadEventType_Ignored para esos casos.
  #RadEventType_Ignored = #PB_EventType_FirstCustomValue + 60000

  Declare.i RadEventType()
  Declare   RadSetEventFilter(State)

  ;--- Funciones genéricas (equivalentes a las estándar) -----------------------
  ; Con gadgets que no son Radget llaman al comando nativo correspondiente.
  Declare.i RadIsRadget(Gadget)
  Declare   RadRefreshGadget(Gadget)
  Declare   RadSetGadgetText(Gadget, Text$)
  Declare.s RadGetGadgetText(Gadget)
  Declare   RadSetGadgetState(Gadget, State)
  Declare.i RadGetGadgetState(Gadget)
  Declare   RadSetGadgetAttribute(Gadget, Attribute, Value)
  ; elementos (listas)
  Declare.i RadAddGadgetItem(Gadget, Position, Text$, ImageID = 0, Flags = 0)
  Declare   RadRemoveGadgetItem(Gadget, Item)
  Declare   RadClearGadgetItems(Gadget)
  Declare.i RadCountGadgetItems(Gadget)
  Declare   RadSetGadgetItemText(Gadget, Item, Text$, Column = 0)
  Declare.s RadGetGadgetItemText(Gadget, Item, Column = 0)
  Declare   RadSetGadgetItemState(Gadget, Item, State)
  Declare.i RadGetGadgetItemState(Gadget, Item)
  Declare   RadSetGadgetItemData(Gadget, Item, Value)
  Declare.i RadGetGadgetItemData(Gadget, Item)
  Declare   RadSetGadgetItemAttribute(Gadget, Item, Attribute, Value, Column = 0)
  Declare.i RadGetGadgetItemAttribute(Gadget, Item, Attribute, Column = 0)
  Declare   RadSetGadgetItemImage(Gadget, Item, ImageID)
  Declare   RadSetGadgetItemColor(Gadget, Item, ColorType, Color, Column = 0)
  Declare.i RadGetGadgetItemColor(Gadget, Item, ColorType, Column = 0)
  ; color de elemento ligado al tema (#RadColor_*): cambia al cambiar de tema.
  ; RadSetGadgetItemColor pone un color fijo; el último que se pone es el que vale.
  Declare   RadSetGadgetItemThemeColor(Gadget, Item, ColorType, ThemeColor, Column = 0)
  Declare.i RadGetGadgetItemThemeColor(Gadget, Item, ColorType, Column = 0)   ; -1 = ninguno

  ;--- Iconos --------------------------------------------------------------------
  ; RadSetGadgetIcon(Gadget, Imagen [, Flags [, Tamaño]]): icono en Button,
  ; String y Text. Imagen = número de imagen o ImageID; #PB_Default lo quita.
  ; Tamaño en unidades lógicas (0 = altura de línea de la fuente). Para que se
  ; vea nítido con DPI, usar una imagen más grande (p. ej. 32 px para 16).
  #RadIcon_Tint  = 1            ; colorea el icono con el color del texto (iconos de un color)
  #RadIcon_Right = 2            ; Button: icono después del texto
  Declare   RadSetGadgetIcon(Gadget, Image, Flags = 0, Size = 0)

  ; Iconos vectoriales propios: RadSymbolImage() los dibuja en una imagen normal
  ; (fondo transparente, al tamaño real de la pantalla) y devuelve su número, para
  ; usarla donde se acepte una imagen. Ver core/Symbols.pbi.
  ;   RadSetGadgetIcon(#Guardar, RadSymbolImage(#RadSymbol_Save), #RadIcon_Tint)
  Enumeration RadSymbol
    ; Archivo
    #RadSymbol_File
    #RadSymbol_New
    #RadSymbol_Folder
    #RadSymbol_Open
    #RadSymbol_Save
    ; Edición
    #RadSymbol_Cut
    #RadSymbol_Copy
    #RadSymbol_Paste
    #RadSymbol_Undo
    #RadSymbol_Redo
    #RadSymbol_Delete
    ; Acciones
    #RadSymbol_Add
    #RadSymbol_Remove
    #RadSymbol_Close
    #RadSymbol_Check
    #RadSymbol_Search
    #RadSymbol_Edit
    #RadSymbol_Refresh
    ; Navegación
    #RadSymbol_ArrowUp
    #RadSymbol_ArrowDown
    #RadSymbol_ArrowLeft
    #RadSymbol_ArrowRight
    #RadSymbol_ChevronUp
    #RadSymbol_ChevronDown
    #RadSymbol_ChevronLeft
    #RadSymbol_ChevronRight
    #RadSymbol_Home
    ; Estado
    #RadSymbol_Info
    #RadSymbol_Warning
    #RadSymbol_Error
    #RadSymbol_Help
    ; Varios
    #RadSymbol_Settings
    #RadSymbol_Menu
    #RadSymbol_Eye
    #RadSymbol_EyeOff
    #RadSymbol_Lock
    ; Reproducción
    #RadSymbol_Play
    #RadSymbol_Pause
    #RadSymbol_Stop
    ; añadidos después
    #RadSymbol_LockOpen
    #RadSymbol_More             ; tres puntos (…): más opciones, abrir un selector
    #RadSymbol_Count
  EndEnumeration
  Declare.i RadSymbolImage(Symbol, Size = 16, Color = #PB_Default)   ; número de imagen (de Radget: no liberarla)
  Declare.s RadSymbolName(Symbol)                                     ; "Save" para #RadSymbol_Save...
  Declare.i RadAddGadgetColumn(Gadget, Position, Title$, Width)
  Declare   RadRemoveGadgetColumn(Gadget, Column)
  Declare.i RadGetGadgetAttribute(Gadget, Attribute)
  Declare   RadDisableGadget(Gadget, State)
  Declare   RadHideGadget(Gadget, State)
  Declare   RadResizeGadget(Gadget, x, y, Width, Height)
  Declare   RadSetGadgetFont(Gadget, FontID)
  Declare.i RadGetGadgetFont(Gadget)
  Declare   RadSetGadgetColor(Gadget, ColorType, Color)
  Declare.i RadGetGadgetColor(Gadget, ColorType)
  Declare   RadFreeGadget(Gadget)
  Declare.i RadOpenGadgetList(Gadget, Item = -1)
  Declare   RadCloseGadgetList()
  Declare   RadSetTabNavigation(State)
  Declare   RadSetWheelLines(Lines)
  ; Anclajes: el gadget se recoloca al cambiar el tamaño de su padre (ventana o
  ; contenedor Radget). Por eje: un borde = se mueve con él; los dos = se estira;
  ; centrado = conserva su centro relativo; ninguno = fijo. Solo gadgets Radget.
  #RadAnchor_Left    = 1
  #RadAnchor_Top     = 2
  #RadAnchor_Right   = 4
  #RadAnchor_Bottom  = 8
  #RadAnchor_HCenter = 16
  #RadAnchor_VCenter = 32
  #RadAnchor_All     = #RadAnchor_Left | #RadAnchor_Top | #RadAnchor_Right | #RadAnchor_Bottom
  Declare   RadSetGadgetAnchor(Gadget, Anchor)
  Declare.i RadGetGadgetAnchor(Gadget)
  Declare   RadSetAnimations(State)          ; transiciones suaves (#True por defecto)
  Declare.i RadGetAnimations()
  Declare   RadSetAnimationTime(Ms)          ; duración de una transición (140 ms)
  ; Rendimiento: los cambios hechos desde el programa (texto, estado, tema...) se
  ; dibujan al volver al bucle de eventos, una sola vez aunque se hagan varios.
  Declare   RadFlushRedraws()                ; dibujar ya lo pendiente
  Declare.i RadGetDrawCount()                ; canvas dibujados (para medir)
  Declare.i RadGetDrawTime()                 ; ms dibujando (aproximado)
  Declare   RadResetDrawStats()

  ;--- Gadgets -----------------------------------------------------------------
  
  ; Flags de RadToggleGadget
  #RadToggle_TextLeft = $1    ; texto a la izquierda, interruptor a la derecha
  
  ; Flags adicionales de RadStringGadget (se combinan con los #PB_String_*)
  #RadString_ClearButton    = $10000000   ; botón × para borrar
  #RadString_PasswordToggle = $20000000   ; botón para ver/ocultar la contraseña
  ; Flag de creación propio para ListView, ListIcon, Tree, Editor y Container
  ; (como #PB_String_BorderLess): sin borde ni anillo de foco. En un Container
  ; con estilo ("Card"...) conserva el fondo y las esquinas, sin la línea.
  #RadGadget_BorderLess     = $40000000
  
  ; Texto
  Declare RadSetGadgetPlaceholder(Gadget, Text$)
  Declare RadSetEditMenuText(Undo$, Cut$, Copy$, Paste$, Delete$, SelectAll$)
  Declare.i RadPopupOpen()                       ; lista de un ComboBox o calendario de un Date abiertos
  
  Declare.i RadButtonGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Declare.i RadButtonImageGadget(Gadget, x, y, Width, Height, ImageID, Flags = 0)
  Declare.i RadCheckBoxGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Declare.i RadOptionGadget(Gadget, x, y, Width, Height, Text$)
  Declare.i RadToggleGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Declare.i RadTextGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Declare.i RadFrameGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Declare.i RadHyperLinkGadget(Gadget, x, y, Width, Height, Text$, Color, Flags = 0)
  Declare.i RadProgressBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags = 0)
  Declare.i RadScrollBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, PageLength, Flags = 0)
  Declare.i RadTrackBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags = 0)
  Declare.i RadSpinGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags = 0)
  Declare.i RadStringGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Declare.i RadListViewGadget(Gadget, x, y, Width, Height, Flags = 0)
  ; ListView y Tree: botones de elemento (iconos con dos estados en cada fila)
  #RadEventType_ItemButton = #PB_EventType_FirstCustomValue + 60005   ; se ha pulsado un botón de elemento
  #RadItemButton_Hidden = -1      ; estado: esa fila no tiene el botón
  #RadListView_ButtonsLeft = $5ADF  ; atributo: #True = botones al principio de la fila
  Declare.i RadAddGadgetItemButton(Gadget, Image, ImageOff = #PB_Default, State = #True, Flags = #RadIcon_Tint)
  Declare   RadClearGadgetItemButtons(Gadget)
  Declare.i RadCountGadgetItemButtons(Gadget)
  Declare   RadSetGadgetItemButtonState(Gadget, Item, Button, State)
  Declare.i RadGetGadgetItemButtonState(Gadget, Item, Button)
  Declare.i RadGetGadgetClickedItem(Gadget)          ; fila del botón pulsado
  Declare.i RadGetGadgetClickedButton(Gadget)        ; botón pulsado (0, 1...)
  Declare.i RadComboBoxGadget(Gadget, x, y, Width, Height, Flags = 0)
  Declare.i RadListIconGadget(Gadget, x, y, Width, Height, Title$, TitleWidth, Flags = 0)
  Declare.i RadContainerGadget(Gadget, x, y, Width, Height, Flags = 0)
  Declare.i RadPanelGadget(Gadget, x, y, Width, Height)
  Declare.i RadScrollAreaGadget(Gadget, x, y, Width, Height, InnerWidth, InnerHeight, ScrollStep = 10, Flags = 0)
  Declare.i RadSplitterGadget(Gadget, x, y, Width, Height, Gadget1, Gadget2, Flags = 0)

  ;--- Gadgets nuevos y variantes -------------------------------------------------
  ; Botones agrupados (uno elegido): ver gadgets/Segment.pbi
  #RadSegment_Fit    = 1        ; ancho según el contenido
  #RadSegment_Subtle = 2        ; elegido con un tono suave (no el acento)
  #RadSegment_Tint   = 4        ; iconos con el color del texto
  #RadSegment_Plain  = 8        ; sin caja de grupo: botones sueltos (pestañas de documento)
  #RadSegment_Vertical = 16     ; botones de arriba abajo (barra lateral)
  #RadSegment_Gap          = $5ADA  ; atributo: separación entre botones
  #RadSegment_ContentWidth = $5ADB  ; atributo (lectura): ancho ocupado por los botones
  #RadBadge_None = -2               ; RadSetGadgetItemBadge: quitar la insignia (Segment)
  Declare.i RadSegmentGadget(Gadget, x, y, Width, Height, Flags = 0)
  Declare   RadSetGadgetItemToolTip(Gadget, Item, Text$)   ; Segment: ayuda propia de un botón
  Declare.s RadGetGadgetItemToolTip(Gadget, Item)

  ; Campo numérico con decimales y etiqueta arrastrable: ver gadgets/Number.pbi
  Declare.i RadNumberGadget(Gadget, x, y, Width, Height, Minimum.d, Maximum.d, Decimals = 2, Flags = 0)
  Declare   RadSetNumberLabel(Gadget, Label$, Color = #PB_Default)
  Declare   RadSetNumberStep(Gadget, StepSize.d)
  Declare   RadSetGadgetValue(Gadget, Value.d)
  Declare.d RadGetGadgetValue(Gadget)

  ; Panel: forma de las pestañas (Set/GetGadgetAttribute)
  #RadPanel_TabStyle = $5AD1
  Enumeration RadTabs
    #RadTabs_Classic
    #RadTabs_Pills
    #RadTabs_Underline
  EndEnumeration

  ; Tree: ver gadgets/Tree.pbi
  Declare.i RadTreeGadget(Gadget, x, y, Width, Height, Flags = 0)
  Declare   RadSetGadgetItemBadge(Gadget, Item, Text$, Color = #PB_Default)
  Declare   RadSetGadgetItemIcon(Gadget, Item, Image, Flags = 0, Color = #PB_Default)
  #RadList_SoftSelect = $5AD4     ; atributo: selección con tono suave y borde de acento
  ; Tree: arrastrar y soltar elementos dentro del árbol (ver gadgets/Tree.pbi)
  #RadTree_DragDrop = $5ADD       ; atributo: #True = se pueden arrastrar los elementos
  #RadEventType_ItemDrop = #PB_EventType_FirstCustomValue + 60004   ; se ha soltado un elemento
  Enumeration RadDrop
    #RadDrop_Before               ; antes del destino (mismo nivel)
    #RadDrop_Inside               ; dentro del destino (primer hijo)
    #RadDrop_After                ; después del destino y de toda su rama (mismo nivel)
  EndEnumeration
  Declare.i RadGetDragItem(Gadget)                   ; elemento arrastrado
  Declare.i RadGetDropItem(Gadget)                   ; elemento de destino
  Declare.i RadGetDropPosition(Gadget)               ; #RadDrop_*
  Declare.i RadMoveTreeItem(Gadget, Item, Target, Position)   ; nuevo índice o -1

  ; Calendar: ver gadgets/Calendar.pbi
  Declare.i RadCalendarGadget(Gadget, x, y, Width, Height, Date = 0, Flags = 0)
  Declare   RadSetCalendarText(Months$, Days$)
  Declare   RadSetCalendarFirstDay(Day)
  #RadCalendar_Normal = 0        ; SetGadgetItemState(#Calendar, Fecha, ...)
  #RadCalendar_Marked = 1        ; día marcado (punto bajo el número)

  ; Date: ver gadgets/Date.pbi
  Declare.i RadDateGadget(Gadget, x, y, Width, Height, Mask$ = "", Date = 0, Flags = 0)

  ; Editor: ver gadgets/Editor.pbi
  Declare.i RadEditorGadget(Gadget, x, y, Width, Height, Flags = 0)
  #RadEditor_LineNumbers = $5AE0  ; atributo: #True = números de línea en el margen izquierdo

  ; Image: ver gadgets/Image.pbi
  Declare.i RadImageGadget(Gadget, x, y, Width, Height, ImageID, Flags = 0)
  #RadImage_Fit = $5AD5         ; atributo: ajustar la imagen al gadget
  #RadListIcon_IconSize = $5AD6 ; atributo: tamaño de los iconos grandes del ListIcon
  Declare   RadGadgetToolTip(Gadget, Text$)

  ; TrackBar: atributos propios (Set/GetGadgetAttribute, #True/#False)
  #RadTrackBar_ShowValue = $5AD2
  #RadTrackBar_Thin      = $5AD3
  
  ; ListIcon: clic en la cabecera y flecha de orden
  #RadEventType_ColumnClick = #PB_EventType_FirstCustomValue + 60001
  Enumeration RadSort
    #RadSort_None
    #RadSort_Ascending
    #RadSort_Descending
  EndEnumeration
  ; ListIcon con #PB_ListIcon_HeaderDragDrop: las columnas se reordenan arrastrando
  ; la cabecera. Los números de columna no cambian (solo dónde se ven).
  #RadListIcon_ColumnPosition = $5ADC  ; atributo de columna: posición visible (0 = primera)
  #RadEventType_ColumnMoved = #PB_EventType_FirstCustomValue + 60003  ; RadGetGadgetClickedColumn() = la movida
  Declare   RadSetColumnSort(Gadget, Column, Direction)
  Declare.i RadGetColumnSort(Gadget, Column)
  Declare.i RadGetGadgetClickedColumn(Gadget)

  ; ListIcon: edición de celdas (modo informe). Ver gadgets/ListIcon.pbi
  #RadListIcon_Editable = $5AD7   ; atributo: #True = celdas editables
  #RadListIcon_CellEdit = $5AD8   ; atributo de columna (Set/GetGadgetItemAttribute): #RadCell_*
  #RadListIcon_Column   = $5AD9   ; atributo: columna de la celda activa
  Enumeration RadCell
    #RadCell_Text                 ; texto (por defecto)
    #RadCell_ReadOnly             ; no se edita
    #RadCell_Numeric              ; dígitos, signo y punto decimal
  EndEnumeration
  #RadEventType_CellChanged = #PB_EventType_FirstCustomValue + 60002
  Declare.i RadGetEditedItem(Gadget)
  Declare.i RadGetEditedColumn(Gadget)
  Declare   RadEditGadgetCell(Gadget, Item, Column)

  ;--- PropertyGadget (inspector de propiedades): ver gadgets/Property.pbi -------
  ; Compatible con el PropertyGadget nativo: mismas funciones con el prefijo Rad,
  ; mismos parámetros, índices y eventos (con RadgetMacros.pbi, también con sus
  ; nombres). Tipos de fila (mismos valores que #Property_*):
  Enumeration RadProperty
    #RadProperty_Separator
    #RadProperty_Text
    #RadProperty_Number
    #RadProperty_Combo
    #RadProperty_Slider
    #RadProperty_Color
    #RadProperty_CheckBox
    #RadProperty_Float
    #RadProperty_Button
    #RadProperty_File
    #RadProperty_Folder
    #RadProperty_Vector3
    #RadProperty_Vector2
    #RadProperty_SliderFloat
    #RadProperty_ColorAlpha
    #RadProperty_Info
    #RadProperty_Vector4
    #RadProperty_Resource
  EndEnumeration
  #RadProperty_X = 0              ; componentes de RadGetPropertyVector
  #RadProperty_Y = 1
  #RadProperty_Z = 2
  #RadProperty_W = 3
  #RadProperty_FileSave = 1       ; RadAddPropertyFile: SaveFileRequester
  #RadProperty_Lockable = 2       ; vectores: botón para bloquear las proporciones
  #RadProperty_Locked   = 4       ; igual, y empieza bloqueado
  ; Forma de los separadores, para todo el gadget (Set/GetGadgetAttribute)
  #RadProperty_SeparatorStyle = $5ADE
  #RadSeparator_Classic = 0       ; banda de lado a lado (como el nativo)
  #RadSeparator_Box     = 1       ; cada grupo es una caja con esquinas redondeadas
  Declare.i RadPropertyGadget(Gadget, x, y, Width, Height, Flags = 0)
  Declare   RadFreePropertyGadget(Gadget)
  Declare   RadResizePropertyGadget(Gadget, x, y, Width, Height)
  Declare.i RadAddPropertySeparator(Gadget, Text$)
  Declare.i RadAddPropertyText(Gadget, Label$, Text$)
  Declare.i RadAddPropertyInfo(Gadget, Label$, Text$)
  Declare.i RadAddPropertyNumber(Gadget, Label$, Value, Min, Max)
  Declare.i RadAddPropertyFloat(Gadget, Label$, Value.d, Min.d, Max.d, Decimals = 2)
  Declare.i RadAddPropertyCombo(Gadget, Label$, Items$, Selected)
  Declare.i RadAddPropertyCheckBox(Gadget, Label$, State)
  Declare.i RadAddPropertyButton(Gadget, Label$, Text$)
  Declare.i RadAddPropertySlider(Gadget, Label$, Value, Min, Max)
  Declare.i RadAddPropertySliderFloat(Gadget, Label$, Value.d, Min.d, Max.d, Decimals = 2)
  Declare.i RadAddPropertyColor(Gadget, Label$, Color)
  Declare.i RadAddPropertyColorAlpha(Gadget, Label$, Color)
  Declare.i RadAddPropertyVector2(Gadget, Label$, x.d, y.d, Decimals = 2, Flags = 0)
  Declare.i RadAddPropertyVector3(Gadget, Label$, x.d, y.d, z.d, Decimals = 2, Flags = 0)
  Declare.i RadAddPropertyVector4(Gadget, Label$, x.d, y.d, z.d, w.d, Decimals = 2, Flags = 0)
  Declare.d RadGetPropertyVector(Gadget, Index, Component)
  Declare   RadSetPropertyVector2(Gadget, Index, x.d, y.d)
  Declare   RadSetPropertyVector3(Gadget, Index, x.d, y.d, z.d)
  Declare   RadSetPropertyVector4(Gadget, Index, x.d, y.d, z.d, w.d)
  Declare   RadSetPropertyVectorNames(Gadget, Index, Names$)
  Declare   RadSetPropertyVectorLock(Gadget, Index, State)
  Declare.i RadGetPropertyVectorLock(Gadget, Index)
  Declare.i RadAddPropertyFile(Gadget, Label$, Path$, Pattern$ = "", Flags = 0)
  Declare.i RadAddPropertyFolder(Gadget, Label$, Path$)
  Declare.i RadAddPropertyResource(Gadget, Label$, Path$, Pattern$ = "")
  Declare   RadSetPropertyResourceImage(Gadget, Index, Image)
  Declare.i RadCountProperties(Gadget)
  Declare.i RadGetPropertyType(Gadget, Index)
  Declare.i RadPropertyEventItem(Gadget)
  Declare.i RadGetPropertyValue(Gadget, Index)
  Declare   RadSetPropertyValue(Gadget, Index, Value)
  Declare.d RadGetPropertyFloat(Gadget, Index)
  Declare   RadSetPropertyFloat(Gadget, Index, Value.d)
  Declare.s RadGetPropertyText(Gadget, Index)
  Declare   RadSetPropertyText(Gadget, Index, Text$)
  Declare.s RadGetPropertyLabel(Gadget, Index)
  Declare   RadSetPropertyLabel(Gadget, Index, Label$)
  Declare   RadSetPropertyCollapsed(Gadget, Index, State)
  Declare.i RadGetPropertyCollapsed(Gadget, Index)
  Declare   RadDisableProperty(Gadget, Index, State)
  Declare   RadRemoveProperty(Gadget, Index)
  Declare   RadClearProperties(Gadget)
  Declare   RadSetPropertyLabelWidth(Gadget, Width)
  Declare   RadSetPropertyRowHeight(Gadget, Height)
  Declare   RadSetPropertySeparatorColor(Gadget, FrontColor, BackColor)
  Declare   RadSetPropertyTexts(None$, NotFound$, Folder$, AllFiles$ = "")

  ;--- Menús (fase 9): ver menus/Menu.pbi ---------------------------------------
  ; Mismas funciones que los menús de PureBasic, con el prefijo Rad, los mismos
  ; parámetros, IDs y eventos (#PB_Event_Menu + EventMenu()). Con RadgetMacros.pbi
  ; y #RadgetMenus = #True, también con los nombres nativos.
  ; Imagen = número de imagen o ImageID (0 = ninguna).
  #RadMenu_Native = $10000000     ; flag de creación: usar siempre el menú nativo
  #RadMenu_Radget = $20000000     ; macOS: barra propia en la ventana (por defecto, la del sistema)
  #RadMenuEventTag = $5AD0E002    ; EventData() de los #PB_Event_Menu de un menú propio
  #RadMenu_TintIcons = $08000000  ; flag de creación: iconos del color del texto (siguen al tema)
  #RadMenu_NoClient  = $04000000  ; barra sin contenedor debajo: el programa coloca sus gadgets
                                  ; bajo la barra con RadMenuHeight() (p. ej. con una vista 3D)
  ; Modificador principal de los atajos: Cmd en macOS, Ctrl en Windows y Linux.
  ; RadSetMenuItemShortcut(#Menu, #Guardar, #RadShortcut_Primary | #PB_Shortcut_S)
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    #RadShortcut_Primary = #PB_Shortcut_Command
  CompilerElse
    #RadShortcut_Primary = #PB_Shortcut_Control
  CompilerEndIf
  Declare.i RadCreateMenu(Menu, WinID, Flags = 0)
  Declare.i RadCreateImageMenu(Menu, WinID, Flags = 0)
  Declare.i RadCreatePopupMenu(Menu, Flags = 0)
  Declare.i RadCreatePopupImageMenu(Menu, Flags = 0)
  Declare.i RadMenuTitle(Title$)
  Declare.i RadMenuItem(MenuItemID, Text$, Image = 0)
  Declare.i RadMenuBar()
  Declare.i RadOpenSubMenu(Text$, Image = 0, SubMenuID = -1)   ; SubMenuID: número para cambiarlo después
  Declare   RadCloseSubMenu()
  Declare   RadSetMenuItemState(Menu, ItemID, State)
  Declare.i RadGetMenuItemState(Menu, ItemID)
  Declare   RadSetMenuItemText(Menu, ItemID, Text$)
  Declare.s RadGetMenuItemText(Menu, ItemID)
  Declare   RadSetMenuTitleText(Menu, Index, Text$)
  Declare.s RadGetMenuTitleText(Menu, Index)
  Declare   RadDisableMenuItem(Menu, ItemID, State)
  Declare   RadHideMenu(Menu, State)
  Declare   RadFreeMenu(Menu)
  Declare.i RadIsMenu(Menu)
  Declare.i RadMenuID(Menu)
  Declare.i RadMenuHeight()
  Declare   RadDisplayPopupMenu(Menu, WinID, x = #PB_Ignore, y = #PB_Ignore)
  Declare   RadBindMenuEvent(Menu, ItemID, *Callback)
  Declare   RadUnbindMenuEvent(Menu, ItemID, *Callback)
  ; mejoras
  Declare   RadSetMenuItemGroup(Menu, ItemID, Group)          ; opciones excluyentes (0 = ninguno)
  Declare.i RadGetMenuItemGroup(Menu, ItemID)
  Declare   RadSetMenuItemShortcut(Menu, ItemID, Shortcut, Window = -1)  ; texto + AddKeyboardShortcut
  Declare.i RadGetMenuItemShortcut(Menu, ItemID)
  Declare.s RadMenuShortcutText(Shortcut)                     ; "Ctrl+Mayús+S"
  Declare   RadSetMenuKeyNames(Control$, Shift$, Alt$, Command$ = "")
  Declare   RadSetMenuKeyName(Key, Name$)                     ; "Supr" -> "Del"...
  Declare.i RadCountMenuEntries(Menu)
  Declare.s RadGetMenuEntryInfo(Menu, Index)                  ; "Nivel|Tipo|ID|Texto|Atajo|Estado|Deshabilitado|Grupo"
  Declare   RadSetMenuItemIcon(Menu, ItemID, Image, Flags = #RadIcon_Tint, Color = #PB_Default)
  Declare   RadSetMenuTheme(Menu, Theme$)                     ; "" = tema global
  Declare.s RadGetMenuTheme(Menu)
  Declare   RadSetMenuStyle(Menu, Style$)                     ; "Compact", "Subtle", "Square"...
  Declare.s RadGetMenuStyle(Menu)
  ; cambiar un menú ya creado (archivos recientes...)
  Declare   RadClearSubMenu(Menu, SubMenuID)                  ; vacía el submenú
  Declare.i RadEditSubMenu(Menu, SubMenuID)                   ; añadir al final del submenú... hasta RadCloseSubMenu()
  Declare   RadRemoveMenuItem(Menu, ItemID)
  Declare   RadSetGadgetPopupMenu(Gadget, Menu)               ; #PB_Default lo quita
  Declare.i RadGetGadgetPopupMenu(Gadget)

EndDeclareModule

Module Radget
  EnableExplicit

  XIncludeFile #PB_Compiler_FilePath + "core/Util.pbi"
  XIncludeFile #PB_Compiler_FilePath + "core/DPI.pbi"
  XIncludeFile #PB_Compiler_FilePath + "core/Theme.pbi"
  XIncludeFile #PB_Compiler_FilePath + "core/Core.pbi"
  XIncludeFile #PB_Compiler_FilePath + "core/Draw.pbi"
  XIncludeFile #PB_Compiler_FilePath + "core/Symbols.pbi"
  XIncludeFile #PB_Compiler_FilePath + "core/TextEdit.pbi"

  XIncludeFile #PB_Compiler_FilePath + "gadgets/Button.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/CheckBox.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Option.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Toggle.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Text.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Frame.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/HyperLink.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/ProgressBar.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/ScrollBar.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/TrackBar.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Spin.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/String.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/ListView.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/ComboBox.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/ListIcon.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Container.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Panel.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/ScrollArea.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Splitter.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Segment.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Number.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Tree.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Calendar.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Date.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Editor.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Image.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Property.pbi"

  XIncludeFile #PB_Compiler_FilePath + "menus/Menu.pbi"
  XIncludeFile #PB_Compiler_FilePath + "menus/MenuPopup.pbi"
  XIncludeFile #PB_Compiler_FilePath + "menus/MenuBar.pbi"

EndModule

UseModule Radget

; IDE Options = PureBasic 6.50 beta 4 (Linux - x64)
; CursorPosition = 16
; FirstLine = 12
; Folding = -
; EnableXP
; DPIAware