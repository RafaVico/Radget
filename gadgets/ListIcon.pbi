;==============================================================================
; Radget - RadListIconGadget
;------------------------------------------------------------------------------
; RadListIconGadget(#Gadget, x, y, Ancho, Alto, Título$, AnchoTítulo [, Flags])
;   #PB_ListIcon_CheckBoxes          casilla en la primera columna
;   #PB_ListIcon_ThreeState          casillas de tres estados (con CheckBoxes)
;   #PB_ListIcon_MultiSelect         selección múltiple
;   #PB_ListIcon_FullRowSelect       la selección ocupa toda la fila
;   #PB_ListIcon_GridLines           líneas de rejilla
;   #PB_ListIcon_AlwaysShowSelection (la selección se ve siempre en Radget)
;   #PB_ListIcon_HeaderDragDrop      reordenar las columnas arrastrando la cabecera
; Modo (Set/GetGadgetAttribute #PB_ListIcon_DisplayMode): #PB_ListIcon_Report
;   (por defecto), #PB_ListIcon_LargeIcon (icono grande con el texto debajo),
;   #PB_ListIcon_SmallIcon y #PB_ListIcon_List (icono pequeño y texto, en
;   rejilla). En los modos de iconos se ve la primera columna, sin cabecera ni
;   casillas; las flechas se mueven por la rejilla. SmallIcon llena por filas
;   (desplazamiento vertical); List llena por columnas (desplazamiento horizontal).
; Atributo propio #RadListIcon_IconSize: tamaño de los iconos grandes (32 por defecto).
; Columnas: AddGadgetColumn / RemoveGadgetColumn; ancho con
;   Set/GetGadgetItemAttribute(#G, 0, #PB_ListIcon_ColumnWidth, Ancho, Columna);
;   título con SetGadgetItemText(#G, -1, Título$, Columna).
;   GetGadgetAttribute(#G, #PB_ListIcon_ColumnCount).
; Elementos: AddGadgetItem(#G, Pos, "col0" + #LF$ + "col1"... [, ImageID]);
;   Get/SetGadgetItemText con columna; Get/SetGadgetItemState con
;   #PB_ListIcon_Selected | #PB_ListIcon_Checked | #PB_ListIcon_Inbetween;
;   Get/SetGadgetItemData.
; Estado: Get/SetGadgetState = elemento seleccionado (-1 = ninguno).
; Cabecera: arrastrar el borde entre columnas cambia el ancho. Un clic en una
;   cabecera manda #RadEventType_ColumnClick; RadGetGadgetClickedColumn() dice
;   cuál. La flecha de orden la pone el programa con RadSetColumnSort().
;   Radget no ordena los datos.
; Teclado: como ListView; Izquierda/Derecha desplazan en horizontal; Espacio
;   marca la casilla (con CheckBoxes) o la selección (MultiSelect).
; Eventos: LeftClick / LeftDoubleClick / RightClick sobre un elemento;
;   Change (selección por teclado o casilla cambiada); #RadEventType_ColumnClick.
; Orden de columnas (#PB_ListIcon_HeaderDragDrop): se arrastra una cabecera a otro
;   sitio (una marca de acento señala dónde caerá; Escape cancela). Como en el
;   estándar, los números de columna NO cambian: GetGadgetItemText(#G, Fila, 2)
;   sigue siendo la columna 2 aunque se vea la primera. La casilla y el icono van
;   siempre en la primera columna visible. Al soltar se manda
;   #RadEventType_ColumnMoved (RadGetGadgetClickedColumn() = la columna movida).
;   Posición visible: Get/SetGadgetItemAttribute(#G, 0, #RadListIcon_ColumnPosition,
;   Posición, Columna) (para guardar y restaurar el orden).
; Edición de celdas (mejora de Radget, solo en modo informe):
;   SetGadgetAttribute(#G, #RadListIcon_Editable, #True) activa una celda activa
;   (fila = estado, columna = atributo #RadListIcon_Column) que se mueve con las
;   flechas y se edita con doble clic, F2, Intro o tecleando (lo tecleado sustituye
;   el texto). Editando: Intro confirma y baja, Tab / Mayús+Tab confirma y pasa de
;   columna, Arriba/Abajo confirma y cambia de fila, Esc cancela; al perder el foco
;   se confirma. Supr vacía la celda; Ctrl+C / Ctrl+V copian y pegan su texto.
;   Por columna: SetGadgetItemAttribute(#G, 0, #RadListIcon_CellEdit, Modo, Columna)
;   con #RadCell_Text (por defecto), #RadCell_Numeric o #RadCell_ReadOnly.
;   Al cambiar el texto de una celda se manda #RadEventType_CellChanged;
;   RadGetEditedItem() / RadGetEditedColumn() dicen cuál. RadEditGadgetCell()
;   empieza a editar una celda desde el programa.
;==============================================================================

Structure RadIconItem
  Array Cols.s(0)
  ImageID.i
  ImageW.d
  ImageH.d
  Data.i
  Selected.i
  Checked.i           ; 0, 1, 2 = intermedio
  Front.i             ; SetGadgetItemColor, toda la fila (-1 = el del tema)
  Back.i
  FrontTheme.i        ; RadSetGadgetItemThemeColor: #RadColor_* + 1 (0 = ninguno)
  BackTheme.i
EndStructure

Structure RadIconColumn
  Title$
  Width.i
  Sort.i              ; #RadSort_*
  CellEdit.i          ; #RadCell_* (edición de celdas)
EndStructure

Structure RadListIcon Extends RadGadget
  List Items.RadIconItem()
  List Columns.RadIconColumn()
  Top.i
  Focus.i
  Anchor.i
  HoverItem.i
  Fade.RadFade        ; resaltado bajo el ratón (aparece y se desvanece)
  HoverCol.i          ; columna de la cabecera bajo el ratón
  PressCol.i          ; columna de la cabecera pulsada
  HeadFade.RadFade    ; resaltado de la columna bajo el ratón
  PressFade.RadFade   ; columna pulsada
  ClickedColumn.i
  Dragging.i
  DoubleValid.i
  ScrollX.i
  *VScroll.RadScrollBar
  *HScroll.RadScrollBar
  ScrollW.i
  VVisible.i
  HVisible.i
  ResizeCol.i         ; columna que se está redimensionando (-1 = ninguna)
  ResizeStartX.d
  ResizeStartW.i
  CursorMode.i
  Mode.i              ; #PB_ListIcon_Report (por defecto) / _LargeIcon / _SmallIcon / _List
  LargeSize.i         ; tamaño de los iconos grandes (#RadListIcon_IconSize)
  ; edición de celdas (#RadListIcon_Editable)
  Editable.i
  FocusCol.i          ; columna de la celda activa (la fila es Focus)
  *CellEdit.RadString ; campo que edita la celda (parte del gadget, oculto si no se edita)
  Editing.i
  EditItem.i
  EditCol.i
  EditedItem.i        ; última celda cambiada (#RadEventType_CellChanged)
  EditedCol.i
  ; orden visible de las columnas (#PB_ListIcon_HeaderDragDrop): ColOrder(v) = número
  ; de columna (el del programa) que se ve en la posición v
  Array ColOrder.i(0)
  PressX.d            ; X del ratón al pulsar una cabecera
  DragCol.i           ; columna que se arrastra (-1 = ninguna)
  DragGrab.d          ; distancia del ratón al borde izquierdo de la cabecera arrastrada
  DragX.d             ; X actual del ratón al arrastrar
  DropAt.i            ; hueco de destino (0..columnas; -1 = no se mueve)
EndStructure

Declare.d IconCheckSize(*g.RadListIcon, *t.RadTheme, RowH.d)

#IconMinColumn = 20

;--- Geometría -----------------------------------------------------------------

; Modos de iconos (rejilla): LargeIcon = icono grande con el texto debajo;
; SmallIcon / List = icono pequeño con el texto al lado, en columnas
Procedure.i IconGridMode(*g.RadListIcon)
  ProcedureReturn Bool(*g\Mode <> #PB_ListIcon_Report)
EndProcedure

Procedure.i IconIsList(*g.RadListIcon)
  ProcedureReturn Bool(*g\Mode = #PB_ListIcon_List)
EndProcedure

Procedure.d IconTileW(*g.RadListIcon, *t.RadTheme)
  Protected lh.d = GadgetLineHeight(*g, *t)
  If *g\Mode = #PB_ListIcon_LargeIcon : ProcedureReturn Round(MaxD(lh * 6, *g\LargeSize + 44), #PB_Round_Nearest) : EndIf
  ProcedureReturn Round(MaxD(lh * 11, 140), #PB_Round_Nearest)
EndProcedure

Procedure.d IconRowHeight(*g.RadListIcon, *t.RadTheme)
  Protected lh.d = GadgetLineHeight(*g, *t)
  If *g\Mode = #PB_ListIcon_LargeIcon : ProcedureReturn Round(*g\LargeSize + 2 * lh + 20, #PB_Round_Nearest) : EndIf
  ProcedureReturn Round(lh + 6, #PB_Round_Nearest)
EndProcedure

Procedure.d IconHeaderHeight(*g.RadListIcon, *t.RadTheme)
  If IconGridMode(*g) : ProcedureReturn 0 : EndIf
  ProcedureReturn IconRowHeight(*g, *t) + 2
EndProcedure

Procedure.d IconBorder(*g.RadGadget, *t.RadTheme)
  If *g\Flags & #RadGadget_BorderLess : ProcedureReturn 0 : EndIf
  ProcedureReturn MaxD(*t\Value[#RadValue_BorderWidth], 1)
EndProcedure

Procedure.i IconTotalWidth(*g.RadListIcon)
  Protected w
  If IconGridMode(*g) : ProcedureReturn 0 : EndIf
  ForEach *g\Columns()
    w = w + *g\Columns()\Width
  Next
  ProcedureReturn w
EndProcedure

Procedure.i IconColumnCount(*g.RadListIcon)
  ProcedureReturn ListSize(*g\Columns())
EndProcedure

;--- Orden visible de las columnas -----------------------------------------------------
; Los números de columna del programa no cambian al reordenar: solo cambia dónde
; se dibuja cada una. La casilla y el icono van siempre en la primera visible.

; Columna que se ve en la posición v (-1 si no hay)
Procedure.i IconOrderCol(*g.RadListIcon, v)
  If v >= 0 And v < IconColumnCount(*g) And v <= ArraySize(*g\ColOrder()) : ProcedureReturn *g\ColOrder(v) : EndIf
  ProcedureReturn -1
EndProcedure

; Posición visible de una columna (-1 si no existe)
Procedure.i IconColPos(*g.RadListIcon, Col)
  Protected v, n = MinI(IconColumnCount(*g), ArraySize(*g\ColOrder()) + 1)
  For v = 0 To n - 1
    If *g\ColOrder(v) = Col : ProcedureReturn v : EndIf
  Next
  ProcedureReturn -1
EndProcedure

; Ancho de una columna (sin cambiar el elemento actual de Items())
Procedure.i IconColW(*g.RadListIcon, Col)
  If Col >= 0 And Col < IconColumnCount(*g) And SelectElement(*g\Columns(), Col) : ProcedureReturn *g\Columns()\Width : EndIf
  ProcedureReturn 0
EndProcedure

; X (sin desplazamiento) donde empieza la posición visible v (v = columnas: el final)
Procedure.i IconPosStart(*g.RadListIcon, v)
  Protected x, i
  For i = 0 To MinI(v, IconColumnCount(*g)) - 1
    x = x + IconColW(*g, IconOrderCol(*g, i))
  Next
  ProcedureReturn x
EndProcedure

; Lleva la columna Col a la posición visible Pos. #True si ha cambiado.
Procedure.i IconMoveColumn(*g.RadListIcon, Col, Pos)
  Protected From = IconColPos(*g, Col), v
  If From < 0 : ProcedureReturn #False : EndIf
  Pos = ClampI(Pos, 0, IconColumnCount(*g) - 1)
  If Pos = From : ProcedureReturn #False : EndIf
  If Pos > From
    For v = From To Pos - 1 : *g\ColOrder(v) = *g\ColOrder(v + 1) : Next
  Else
    For v = From To Pos + 1 Step -1 : *g\ColOrder(v) = *g\ColOrder(v - 1) : Next
  EndIf
  *g\ColOrder(Pos) = Col
  ProcedureReturn #True
EndProcedure

; Ancho y alto útiles (sin bordes ni barras) a partir del tamaño del gadget
Procedure IconInner(*g.RadListIcon, *W.Double, *H.Double)
  Protected *t.RadTheme = ThemeOf(*g), bw.d = IconBorder(*g, *t)
  *W\d = GadgetWidth(*g\Gadget) - 2 * bw - 2
  *H\d = GadgetHeight(*g\Gadget) - 2 * bw - 2 - IconHeaderHeight(*g, *t)
  If *g\VVisible : *W\d = *W\d - *g\ScrollW : EndIf
  If *g\HVisible : *H\d = *H\d - *g\ScrollW : EndIf
EndProcedure

; Elementos por "carril": en la rejilla (iconos grandes / pequeños) un carril es
; una fila y esto es el número de columnas; en el modo Lista un carril es una
; columna (se llena de arriba abajo y se desplaza en horizontal) y esto es el
; número de filas. En informe, 1.
Procedure.i IconGridCols(*g.RadListIcon)
  Protected *t.RadTheme = ThemeOf(*g), bw.d = IconBorder(*g, *t), W.d = GadgetWidth(*g\Gadget) - 2 * bw - 2
  Protected H.d = GadgetHeight(*g\Gadget) - 2 * bw - 2
  If IconGridMode(*g) = #False : ProcedureReturn 1 : EndIf
  If IconIsList(*g)
    If *g\HVisible : H = H - *g\ScrollW : EndIf
    ProcedureReturn MaxI(Round(H / IconRowHeight(*g, *t), #PB_Round_Down), 1)
  EndIf
  If *g\VVisible : W = W - *g\ScrollW : EndIf
  ProcedureReturn MaxI(Round(W / IconTileW(*g, *t), #PB_Round_Down), 1)
EndProcedure

Procedure.i IconRowsTotal(*g.RadListIcon)
  Protected n = ListSize(*g\Items()), Cols = IconGridCols(*g)
  If Cols <= 1 : ProcedureReturn n : EndIf
  ProcedureReturn (n + Cols - 1) / Cols
EndProcedure

; Fila (de la rejilla o del informe) de un elemento
Procedure.i IconRowOf(*g.RadListIcon, Item)
  Protected Cols = IconGridCols(*g)
  If Cols <= 1 : ProcedureReturn Item : EndIf
  ProcedureReturn (Item - Item % Cols) / Cols
EndProcedure

Procedure.i IconVisibleRows(*g.RadListIcon)
  Protected W.d, H.d, *t.RadTheme = ThemeOf(*g)
  IconInner(*g, @W, @H)
  If IconIsList(*g) : ProcedureReturn MaxI(Round(W / IconTileW(*g, *t), #PB_Round_Down), 1) : EndIf
  ProcedureReturn MaxI(Round(H / IconRowHeight(*g, *t), #PB_Round_Down), 1)
EndProcedure

Procedure IconClamp(*g.RadListIcon)
  Protected W.d, H.d
  IconInner(*g, @W, @H)
  *g\Top     = ClampI(*g\Top, 0, MaxI(IconRowsTotal(*g) - IconVisibleRows(*g), 0))
  *g\ScrollX = ClampI(*g\ScrollX, 0, MaxI(IconTotalWidth(*g) - Round(W, #PB_Round_Down), 0))
EndProcedure

Procedure IconEnsureVisible(*g.RadListIcon, Item)
  Protected Rows = IconVisibleRows(*g)
  If Item < 0 : ProcedureReturn : EndIf
  Item = IconRowOf(*g, Item)
  If Item < *g\Top : *g\Top = Item : EndIf
  If Item >= *g\Top + Rows : *g\Top = Item - Rows + 1 : EndIf
  IconClamp(*g)
EndProcedure

;--- Selección ------------------------------------------------------------------

Procedure.i IconMulti(*g.RadListIcon)
  ProcedureReturn Bool(*g\Flags & #PB_ListIcon_MultiSelect)
EndProcedure

Procedure.i IconValid(*g.RadListIcon, Item)
  ProcedureReturn Bool(Item >= 0 And Item < ListSize(*g\Items()))
EndProcedure

Procedure IconSelectNone(*g.RadListIcon)
  ForEach *g\Items()
    *g\Items()\Selected = #False
  Next
EndProcedure

Procedure IconSetSelected(*g.RadListIcon, Item, State)
  If IconValid(*g, Item) And SelectElement(*g\Items(), Item) : *g\Items()\Selected = State : EndIf
EndProcedure

Procedure.i IconIsSelected(*g.RadListIcon, Item)
  If IconValid(*g, Item) And SelectElement(*g\Items(), Item) : ProcedureReturn *g\Items()\Selected : EndIf
  ProcedureReturn #False
EndProcedure

Procedure IconSelectRange(*g.RadListIcon, a, b)
  Protected i
  If a > b : Swap a, b : EndIf
  a = MaxI(a, 0) : b = MinI(b, ListSize(*g\Items()) - 1)
  For i = a To b
    IconSetSelected(*g, i, #True)
  Next
EndProcedure

Procedure IconClick(*g.RadListIcon, Item, Shift, Ctrl, Drag)
  If IconMulti(*g)
    If Shift Or Drag
      If Ctrl = #False : IconSelectNone(*g) : EndIf
      IconSelectRange(*g, *g\Anchor, Item)
    ElseIf Ctrl
      IconSetSelected(*g, Item, Bool(IconIsSelected(*g, Item) = #False))
      *g\Anchor = Item
    Else
      IconSelectNone(*g) : IconSetSelected(*g, Item, #True) : *g\Anchor = Item
    EndIf
  Else
    IconSelectNone(*g) : IconSetSelected(*g, Item, #True) : *g\Anchor = Item
  EndIf
  *g\Focus = Item
  IconEnsureVisible(*g, Item)
  Redraw(*g)
EndProcedure

; Teclado. Devuelve #True si la selección cambió.
Procedure.i IconMoveFocus(*g.RadListIcon, Item, Shift, Ctrl)
  Protected n = ListSize(*g\Items())
  If n = 0 : ProcedureReturn #False : EndIf
  Item = ClampI(Item, 0, n - 1)
  *g\Focus = Item
  If IconMulti(*g) And Shift
    IconSelectNone(*g) : IconSelectRange(*g, *g\Anchor, Item)
  ElseIf IconMulti(*g) And Ctrl
    IconEnsureVisible(*g, Item) : Redraw(*g)
    ProcedureReturn #False
  Else
    IconSelectNone(*g) : IconSetSelected(*g, Item, #True) : *g\Anchor = Item
  EndIf
  IconEnsureVisible(*g, Item)
  Redraw(*g)
  ProcedureReturn #True
EndProcedure

Procedure IconToggleCheck(*g.RadListIcon, Item)
  If IconValid(*g, Item) And SelectElement(*g\Items(), Item)
    If *g\Items()\Checked = 1
      *g\Items()\Checked = 0
    Else
      *g\Items()\Checked = 1
    EndIf
    Redraw(*g)
    PostGadgetEvent(*g, #PB_EventType_Change)
  EndIf
EndProcedure

;--- Edición de celdas ---------------------------------------------------------------
; Con #RadListIcon_Editable (modo informe) hay una celda activa: fila Focus y
; columna FocusCol. Su texto se edita con un RadStringGadget interno (*CellEdit,
; parte del gadget) que IconLayout coloca encima de la celda. Sus eventos pasan
; antes por IconEditHook (EventHook), que se queda con Intro, Tab, Esc y
; Arriba/Abajo, y confirma al perder el foco.

Procedure.i IconCanEdit(*g.RadListIcon)
  ProcedureReturn Bool(*g\Editable And *g\CellEdit And IconGridMode(*g) = #False And *g\Disabled = #False)
EndProcedure

Procedure.i IconColumnMode(*g.RadListIcon, Col)
  If Col >= 0 And Col < IconColumnCount(*g) And SelectElement(*g\Columns(), Col)
    ProcedureReturn *g\Columns()\CellEdit
  EndIf
  ProcedureReturn #RadCell_ReadOnly
EndProcedure

; X (sin desplazamiento) donde empieza una columna (según el orden visible)
Procedure.i IconColumnStart(*g.RadListIcon, Col)
  ProcedureReturn IconPosStart(*g, MaxI(IconColPos(*g, Col), 0))
EndProcedure

; Desplaza en horizontal para que se vea la columna (entera, si cabe)
Procedure IconEnsureColumn(*g.RadListIcon, Col)
  Protected W.d, H.d, a, b
  If Col < 0 Or Col >= IconColumnCount(*g) : ProcedureReturn : EndIf
  IconInner(*g, @W, @H)
  a = IconColumnStart(*g, Col)
  If SelectElement(*g\Columns(), Col) : b = a + *g\Columns()\Width : EndIf
  If a < *g\ScrollX
    *g\ScrollX = a
  ElseIf b > *g\ScrollX + W
    *g\ScrollX = MinI(a, b - Round(W, #PB_Round_Down))
  EndIf
  IconClamp(*g)
EndProcedure

Procedure.s IconCellText(*g.RadListIcon, Item, Col)
  If IconValid(*g, Item) And SelectElement(*g\Items(), Item)
    If Col >= 0 And Col <= ArraySize(*g\Items()\Cols()) : ProcedureReturn *g\Items()\Cols(Col) : EndIf
  EndIf
  ProcedureReturn ""
EndProcedure

; Cambia el texto de una celda; si es distinto manda #RadEventType_CellChanged
Procedure IconCellSet(*g.RadListIcon, Item, Col, Text$)
  If IconValid(*g, Item) And SelectElement(*g\Items(), Item)
    If Col >= 0 And Col <= ArraySize(*g\Items()\Cols()) And *g\Items()\Cols(Col) <> Text$
      *g\Items()\Cols(Col) = Text$
      *g\EditedItem = Item : *g\EditedCol = Col
      PostGadgetEvent(*g, #RadEventType_CellChanged)
    EndIf
  EndIf
EndProcedure

; Termina la edición. Commit: guardar el texto; Refocus: devolver el foco a la lista
Procedure IconEditEnd(*g.RadListIcon, Commit, Refocus)
  Protected *s.RadString = *g\CellEdit
  If *g\Editing = #False Or *s = 0 : ProcedureReturn : EndIf
  *g\Editing = #False
  If Commit : IconCellSet(*g, *g\EditItem, *g\EditCol, *s\Text$) : EndIf
  If Refocus And *g\Disabled = #False : SetActiveGadget(*g\Gadget) : EndIf
  Redraw(*g)                              ; IconLayout oculta el campo
EndProcedure

; Empieza a editar una celda. Replace = #True: el texto inicial es Text$ (lo
; tecleado); si no, el de la celda, con el cursor al final.
Procedure IconEditBegin(*g.RadListIcon, Item, Col, Replace = #False, Text$ = "")
  Protected *s.RadString = *g\CellEdit, Mode
  If IconCanEdit(*g) = #False Or IconValid(*g, Item) = #False : ProcedureReturn : EndIf
  Mode = IconColumnMode(*g, Col)
  If Mode = #RadCell_ReadOnly : ProcedureReturn : EndIf
  If *g\Editing : IconEditEnd(*g, #True, #False) : EndIf
  If Item <> *g\Focus
    IconSelectNone(*g) : IconSetSelected(*g, Item, #True) : *g\Anchor = Item
    *g\Focus = Item
  EndIf
  *g\FocusCol = Col
  IconEnsureVisible(*g, Item)
  IconEnsureColumn(*g, Col)
  If Mode = #RadCell_Numeric : *s\EditData\Numeric = 3 : Else : *s\EditData\Numeric = 0 : EndIf
  *s\Text$ = ""
  If Replace
    *s\Text$ = EditFilterText(*s, @*s\EditData, Text$, 0)
  Else
    *s\Text$ = IconCellText(*g, Item, Col)
  EndIf
  EditReset(*s, @*s\EditData, #True)    ; cursor al final, sin deshacer anterior
  *s\EditData\MouseFocus = #True        ; al recibir el foco no seleccionar todo
  *g\Editing = #True : *g\EditItem = Item : *g\EditCol = Col
  Redraw(*g)                              ; IconLayout coloca y muestra el campo
  SetActiveGadget(*s\Gadget)
EndProcedure

; Mueve la celda activa (dx columnas en el orden visible, dy filas)
Procedure IconCellMove(*g.RadListIcon, dx, dy)
  Protected v, c
  If dx
    v = ClampI(IconColPos(*g, *g\FocusCol) + dx, 0, MaxI(IconColumnCount(*g) - 1, 0))
    c = IconOrderCol(*g, v)
    If c >= 0 : *g\FocusCol = c : EndIf
    IconEnsureColumn(*g, *g\FocusCol)
  EndIf
  If dy And IconValid(*g, *g\Focus + dy)
    If IconMoveFocus(*g, *g\Focus + dy, #False, #False) : PostGadgetEvent(*g, #PB_EventType_Change) : EndIf
  EndIf
  Redraw(*g)
EndProcedure

; Tab / Mayús+Tab editando (llega por los atajos de ventana del núcleo, ver
; TabShortcuts): confirmar y pasar a la celda siguiente / anterior
Procedure.i IconEditTab(*s.RadGadget, Backward)
  Protected *g.RadListIcon = *s\Owner
  If *g = 0 Or *g\Editing = #False : ProcedureReturn #False : EndIf
  IconEditEnd(*g, #True, #True)
  If Backward : IconCellMove(*g, -1, 0) : Else : IconCellMove(*g, 1, 0) : EndIf
  ProcedureReturn #True
EndProcedure

; Eventos del campo de edición (antes que el propio campo y que el Tab del núcleo)
Procedure.i IconEditHook(*s.RadGadget, Type)
  Protected *g.RadListIcon = *s\Owner, Key, Shift
  If *g = 0 Or *g\Editing = #False : ProcedureReturn #False : EndIf
  Select Type
    Case #PB_EventType_KeyDown
      Key   = GetGadgetAttribute(*s\Gadget, #PB_Canvas_Key)
      Shift = Bool(GetGadgetAttribute(*s\Gadget, #PB_Canvas_Modifiers) & #PB_Canvas_Shift)
      Select Key
        Case #PB_Shortcut_Return
          IconEditEnd(*g, #True, #True) : IconCellMove(*g, 0, 1)
          ProcedureReturn #True
        Case #PB_Shortcut_Escape
          IconEditEnd(*g, #False, #True)
          ProcedureReturn #True
        Case #PB_Shortcut_Tab
          ; el sistema puede haber pasado ya el foco al gadget siguiente:
          ; devolverlo a la lista después de esos eventos
          IconEditEnd(*g, #True, #False)
          FocusLater(*g)
          If Shift : IconCellMove(*g, -1, 0) : Else : IconCellMove(*g, 1, 0) : EndIf
          ProcedureReturn #True
        Case #PB_Shortcut_Up
          IconEditEnd(*g, #True, #True) : IconCellMove(*g, 0, -1)
          ProcedureReturn #True
        Case #PB_Shortcut_Down
          IconEditEnd(*g, #True, #True) : IconCellMove(*g, 0, 1)
          ProcedureReturn #True
      EndSelect
    Case #PB_EventType_LostFocus
      IconEditEnd(*g, #True, #False)      ; clic fuera: confirmar (el núcleo sigue)
  EndSelect
  ProcedureReturn #False
EndProcedure

; Coloca el campo de edición sobre la celda (o lo oculta). Desde IconLayout.
Procedure IconPlaceEditor(*g.RadListIcon, *t.RadTheme, bw, gx, gy, gw, HeadH.d, RowH.d)
  Protected *s.RadString = *g\CellEdit, Show, x.d, y.d, w.d, x0.d, x1.d, Off.d, Col = *g\EditCol
  If *s = 0 : ProcedureReturn : EndIf
  If *g\Editing And (*g\Disabled Or IconGridMode(*g) Or IconValid(*g, *g\EditItem) = #False Or Col >= IconColumnCount(*g))
    *g\Editing = #False                   ; ya no se puede editar: cancelar
  EndIf
  If *g\Editing And *g\Hidden = #False And *g\EditItem >= *g\Top And *g\EditItem < *g\Top + IconVisibleRows(*g)
    x0 = bw + 1
    x1 = gw - bw - 1
    If *g\VVisible : x1 = x1 - *g\ScrollW : EndIf
    If IconColPos(*g, Col) = 0            ; casilla e icono: en la primera visible
      If *g\Flags & #PB_ListIcon_CheckBoxes : Off = Off + IconCheckSize(*g, *t, RowH) + 6 : EndIf
      If SelectElement(*g\Items(), *g\EditItem) And *g\Items()\ImageID : Off = Off + MinD(16, RowH - 4) + 6 : EndIf
    EndIf
    x = x0 - *g\ScrollX + IconColumnStart(*g, Col) + Off
    If SelectElement(*g\Columns(), Col) : w = *g\Columns()\Width - Off : EndIf
    If x < x0 : w = w - (x0 - x) : x = x0 : EndIf
    If x + w > x1 : w = x1 - x : EndIf
    y = bw + 1 + HeadH + (*g\EditItem - *g\Top) * RowH
    If w >= 8
      PlaceGadget(*s\Gadget, gx + Round(x, #PB_Round_Nearest), gy + Round(y, #PB_Round_Nearest), Round(w, #PB_Round_Nearest), Round(RowH, #PB_Round_Nearest))
      Show = #True
    EndIf
  EndIf
  If *s\Hidden <> Bool(Show = #False)
    *s\Hidden = Bool(Show = #False)
    HideGadget(*s\Gadget, *s\Hidden)
  EndIf
EndProcedure

;--- Barras de desplazamiento -------------------------------------------------------

Procedure IconVNotify(*g.RadListIcon, State)
  If *g\Editing : IconEditEnd(*g, #True, #False) : EndIf
  *g\Top = State : IconClamp(*g) : DrawOne(*g)
EndProcedure

Procedure IconHNotify(*g.RadListIcon, State)
  If *g\Editing : IconEditEnd(*g, #True, #False) : EndIf
  If IconIsList(*g) : *g\Top = State : Else : *g\ScrollX = State : EndIf
  IconClamp(*g) : DrawOne(*g)
EndProcedure

Procedure IconSetBarHidden(*s.RadScrollBar, Hidden)
  If *s And *s\Hidden <> Hidden
    *s\Hidden = Hidden
    HideGadget(*s\Gadget, Hidden)
  EndIf
EndProcedure

Procedure IconLayout(*g.RadListIcon)
  Protected *t.RadTheme = ThemeOf(*g), bw = Round(IconBorder(*g, *t), #PB_Round_Up)
  Protected gx = GadgetX(*g\Gadget), gy = GadgetY(*g\Gadget), gw = GadgetWidth(*g\Gadget), gh = GadgetHeight(*g\Gadget)
  Protected n = IconRowsTotal(*g), Total = IconTotalWidth(*g), RowH.d = IconRowHeight(*g, *t)
  Protected HeadH.d = IconHeaderHeight(*g, *t), AvailW.d, AvailH.d, Rows, W.d, H.d, HB, VB, Inset, Top
  If *g\VScroll = 0 Or *g\HScroll = 0 : ProcedureReturn : EndIf

  ; modo Lista: columnas que se desplazan en horizontal
  If IconIsList(*g)
    *g\VVisible = #False
    *g\HVisible = #False
    *g\HVisible = Bool(IconRowsTotal(*g) > IconVisibleRows(*g))
    IconClamp(*g)
    IconSetBarHidden(*g\VScroll, #True)
    *g\HScroll\Minimum = 0 : *g\HScroll\Maximum = MaxI(IconRowsTotal(*g) - 1, 0)
    *g\HScroll\PageLength = IconVisibleRows(*g) : *g\HScroll\State = *g\Top
    Inset = BarInset(*g, *t, bw, gw, gh)
    PlaceGadget(*g\HScroll\Gadget, gx + bw + Inset, gy + gh - bw - *g\ScrollW, gw - 2 * bw - 2 * Inset, *g\ScrollW)
    IconSetBarHidden(*g\HScroll, Bool(*g\HVisible = #False Or *g\Hidden))
    IconPlaceEditor(*g, *t, bw, gx, gy, gw, HeadH, RowH)
    ProcedureReturn
  EndIf

  ; ¿hacen falta las barras? (una puede provocar la otra)
  AvailW = gw - 2 * bw - 2
  AvailH = gh - 2 * bw - 2 - HeadH
  *g\VVisible = Bool(n * RowH > AvailH)
  If *g\VVisible : AvailW = AvailW - *g\ScrollW : EndIf
  *g\HVisible = Bool(Total > AvailW)
  If *g\HVisible And *g\VVisible = #False
    *g\VVisible = Bool(n * RowH > AvailH - *g\ScrollW)
  EndIf
  IconClamp(*g)
  IconInner(*g, @W, @H)
  Rows = IconVisibleRows(*g)

  *g\VScroll\Minimum = 0 : *g\VScroll\Maximum = MaxI(n - 1, 0)
  *g\VScroll\PageLength = Rows : *g\VScroll\State = *g\Top
  HB = 0 : VB = 0
  If *g\HVisible : HB = *g\ScrollW : EndIf
  If *g\VVisible : VB = *g\ScrollW : EndIf
  ; con esquinas redondeadas, las barras dejan margen en los extremos
  Inset = BarInset(*g, *t, bw, gw, gh)
  Top = MaxI(Round(HeadH, #PB_Round_Up) + 1, Inset)
  PlaceGadget(*g\VScroll\Gadget, gx + gw - bw - *g\ScrollW, gy + bw + Top, *g\ScrollW, gh - 2 * bw - Top - MaxI(HB, Inset))
  IconSetBarHidden(*g\VScroll, Bool(*g\VVisible = #False Or *g\Hidden))

  *g\HScroll\Minimum = 0 : *g\HScroll\Maximum = MaxI(Total - 1, 0)
  *g\HScroll\PageLength = MaxI(Round(W, #PB_Round_Down), 1) : *g\HScroll\State = *g\ScrollX
  PlaceGadget(*g\HScroll\Gadget, gx + bw + Inset, gy + gh - bw - *g\ScrollW, gw - 2 * bw - Inset - MaxI(VB, Inset), *g\ScrollW)
  IconSetBarHidden(*g\HScroll, Bool(*g\HVisible = #False Or *g\Hidden))
  IconPlaceEditor(*g, *t, bw, gx, gy, gw, HeadH, RowH)
EndProcedure

;--- Dibujo -------------------------------------------------------------------------

; Recorte del contenido; con *g se recorta también por las esquinas redondeadas
Procedure IconClipBegin(x0.d, y0.d, x1.d, y1.d, *g.RadGadget = 0)
  Protected *t.RadTheme
  If ShapePass()
    SaveVectorState()
    If *g And (*g\Flags & #RadGadget_BorderLess) = 0
      *t = ThemeOf(*g)
      ClipInnerRound(*g\Width, *g\Height, IconBorder(*g, *t), *t\Value[#RadValue_Radius])
    EndIf
    AddPathBox(x0, y0, x1 - x0, y1 - y0)
    ClipPath()
  ElseIf DrawPass = #Pass_Text
    ClipOutput(ToPixel(x0), ToPixel(y0), MaxI(ToPixel(x1) - ToPixel(x0), 1), MaxI(ToPixel(y1) - ToPixel(y0), 1))
  EndIf
EndProcedure

Procedure IconClipEnd()
  If ShapePass()
    RestoreVectorState()
  ElseIf DrawPass = #Pass_Text
    UnclipOutput()
  EndIf
EndProcedure

Procedure.d IconCheckSize(*g.RadListIcon, *t.RadTheme, RowH.d)
  ProcedureReturn MinD(RowH - 6, Round(GadgetLineHeight(*g, *t) * 0.85, #PB_Round_Nearest))
EndProcedure

; Rejilla de iconos (LargeIcon / SmallIcon / List)
Procedure IconGridDraw(*g.RadListIcon, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g), bw.d = IconBorder(*g, *t), r.d = *t\Value[#RadValue_Radius], Field, Border
  Protected x0.d, y0.d, x1.d, y1.d, Cols = IconGridCols(*g), tw.d, th.d = IconRowHeight(*g, *t), i, n, Col, RowN
  Protected tx.d, ty.d, s.d, Fill, Color, TextColor, Active, Selected, Alpha = 255, k.d, iw.d, ih.d, Large, Line, lh.d, IsList, ha.d
  Protected NewList Lines.s()

  DrawBackground(ParentBack(*g), Width, Height)
  If *g\Disabled
    Field = *t\Color[#RadColor_ControlDisabled] : Border = *t\Color[#RadColor_BorderDisabled]
    TextColor = *t\Color[#RadColor_TextDisabled] : Alpha = 110
  Else
    Field = *t\Color[#RadColor_Field]
    If *g\BackColor <> -1 : Field = *g\BackColor : EndIf
    If *g\Focused : Border = *t\Color[#RadColor_FocusRing] : ElseIf *g\Hover : Border = *t\Color[#RadColor_BorderHover] : Else : Border = *t\Color[#RadColor_Border] : EndIf
    TextColor = GadgetTextColor(*g, *t)
  EndIf
  If *g\Flags & #RadGadget_BorderLess
    DrawRoundBox(0, 0, Width, Height, 0, Field, Field, 0)      ; sin borde
  Else
    DrawRoundBox(0, 0, Width, Height, r, Field, Border, bw)
  EndIf

  x0 = bw + 1 : y0 = bw + 1 : x1 = Width - bw - 1 : y1 = Height - bw - 1
  If *g\VVisible : x1 = x1 - *g\ScrollW : EndIf
  If *g\HVisible : y1 = y1 - *g\ScrollW : EndIf
  If x1 <= x0 Or y1 <= y0 : ProcedureReturn : EndIf
  IsList = IconIsList(*g)
  If IsList : tw = IconTileW(*g, *t) : Else : tw = (x1 - x0) / Cols : EndIf
  Large = Bool(*g\Mode = #PB_ListIcon_LargeIcon)
  Active = Bool(*g\Focused And *g\Disabled = #False)
  IconClipBegin(x0, y0, x1, y1, *g)
  ApplyFont(*g, *t)
  lh = LineHeight()
  n = ListSize(*g\Items())
  i = *g\Top * Cols
  If i < n And SelectElement(*g\Items(), i)
    Repeat
      Col = i % Cols : RowN = (i - Col) / Cols - *g\Top
      If IsList
        ; carril = columna: RowN es la columna visible y Col la fila
        tx = x0 + RowN * tw : ty = y0 + Col * th
        If tx >= x1 : Break : EndIf
      Else
        tx = x0 + Col * tw : ty = y0 + RowN * th
        If ty >= y1 : Break : EndIf
      EndIf
      Selected = *g\Items()\Selected
      ; fondo
      If ShapePass()
        Fill = -1
        If Selected
          If Active : Fill = *t\Color[#RadColor_Accent] : Else : Fill = *t\Color[#RadColor_ControlPressed] : EndIf
        ElseIf ItemColorOf(*g\Items()\Back, *g\Items()\BackTheme, *t) <> -1
          Fill = ItemColorOf(*g\Items()\Back, *g\Items()\BackTheme, *t)
          If *g\Disabled : Fill = MixColors(Fill, Field, 25) : EndIf
        EndIf
        ha = 0
        If Selected = #False
          ha = AnimFadeOf(@*g\Fade, i)
          If ha > 0.01
            If Fill = -1 : Fill = FadeColor(*t\Color[#RadColor_ControlHover], ha) : Else : Fill = ColorLerp(Fill, *t\Color[#RadColor_ControlHover], ha) : EndIf
          EndIf
        EndIf
        If Fill <> -1
          VectorSourceColor(Fill)
          PathRoundBox(tx + 2, ty + 2, tw - 4, th - 4, MinD(r, 6))
          FillPath()
        EndIf
        If *g\Focused And i = *g\Focus And IconMulti(*g) And *g\Disabled = #False
          VectorSourceColor(*t\Color[#RadColor_Text])
          PathRoundBox(tx + 2.5, ty + 2.5, tw - 5, th - 5, MinD(r, 6))
          DashPath(1, 2)
        EndIf
      EndIf
      Color = TextColor
      If ItemColorOf(*g\Items()\Front, *g\Items()\FrontTheme, *t) <> -1 And *g\Disabled = #False : Color = ItemColorOf(*g\Items()\Front, *g\Items()\FrontTheme, *t) : EndIf
      If Selected And Active : Color = *t\Color[#RadColor_AccentText] : EndIf
      If Large
        ; icono grande (se amplía si hace falta) y texto debajo en dos líneas como mucho
        s = *g\LargeSize
        If *g\Items()\ImageID And ShapePass()
          iw = s : ih = s
          If *g\Items()\ImageW > 0 And *g\Items()\ImageH > 0
            k = MinD(s / *g\Items()\ImageW, s / *g\Items()\ImageH)
            iw = *g\Items()\ImageW * k : ih = *g\Items()\ImageH * k
          EndIf
          MovePathCursor(tx + (tw - iw) / 2, ty + 8 + (s - ih) / 2)
          DrawVectorImage(*g\Items()\ImageID, Alpha, iw, ih)
        EndIf
        ClearList(Lines())
        WrapText(*g\Items()\Cols(0), tw - 10, Lines())
        Line = 0
        ForEach Lines()
          If Line = 1 And ListSize(Lines()) > 2
            DrawTextBox(FitText(Lines() + "…", tw - 10), tx + 5, ty + 12 + s + lh, tw - 10, lh, #RadAlign_Center, Color)
          Else
            DrawTextBox(Lines(), tx + 5, ty + 12 + s + Line * lh, tw - 10, lh, #RadAlign_Center, Color)
          EndIf
          Line + 1
          If Line >= 2 : Break : EndIf
        Next
      Else
        s = MinD(16, th - 4)
        If *g\Items()\ImageID
          DrawImageFit(*g\Items()\ImageID, *g\Items()\ImageW, *g\Items()\ImageH, tx + 6, ty + (th - s) / 2, s, s, Alpha)
        EndIf
        DrawTextBox(*g\Items()\Cols(0), tx + 6 + s + 6, ty, tw - s - 18, th, #RadAlign_Left, Color)
      EndIf
      i + 1
    Until NextElement(*g\Items()) = 0
  EndIf
  IconClipEnd()
EndProcedure

Procedure.i IconGridItemAtMouse(*g.RadListIcon, Clamp)
  Protected *t.RadTheme = ThemeOf(*g), bw.d = IconBorder(*g, *t), Cols = IconGridCols(*g), n = ListSize(*g\Items())
  Protected x0.d = bw + 1, y0.d = bw + 1, x1.d = *g\Width - bw - 1, tw.d, th.d = IconRowHeight(*g, *t), c, r, Item
  Protected mx.d = CanvasMouseX(*g), my.d = CanvasMouseY(*g)
  If *g\VVisible : x1 = x1 - *g\ScrollW : EndIf
  If IconIsList(*g)
    ; columna (carril) y fila dentro de ella
    tw = IconTileW(*g, *t)
    r = Round((mx - x0) / tw, #PB_Round_Down) + *g\Top
    c = Round((my - y0) / th, #PB_Round_Down)
    If Clamp
      c = ClampI(c, 0, Cols - 1)
      ProcedureReturn ClampI(r * Cols + c, 0, n - 1)
    EndIf
    If MouseInside(*g) = #False Or mx < x0 Or my < y0 Or c < 0 Or c >= Cols : ProcedureReturn -1 : EndIf
    If *g\HVisible And my >= *g\Height - bw - *g\ScrollW : ProcedureReturn -1 : EndIf
    Item = r * Cols + c
    If Item < 0 Or Item >= n : ProcedureReturn -1 : EndIf
    ProcedureReturn Item
  EndIf
  tw = (x1 - x0) / Cols
  c = Round((mx - x0) / tw, #PB_Round_Down)
  r = Round((my - y0) / th, #PB_Round_Down) + *g\Top
  If Clamp
    c = ClampI(c, 0, Cols - 1)
    ProcedureReturn ClampI(r * Cols + c, 0, n - 1)
  EndIf
  If MouseInside(*g) = #False Or mx < x0 Or mx >= x1 Or my < y0 Or c < 0 Or c >= Cols : ProcedureReturn -1 : EndIf
  Item = r * Cols + c
  If Item < 0 Or Item >= n : ProcedureReturn -1 : EndIf
  ProcedureReturn Item
EndProcedure

Procedure ListIconDraw(*g.RadListIcon, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g), IconAlpha = 255
  Protected bw.d = IconBorder(*g, *t), r.d = *t\Value[#RadValue_Radius], Field, Border
  Protected RowH.d = IconRowHeight(*g, *t), HeadH.d = IconHeaderHeight(*g, *t)
  Protected x0.d, y0.d, x1.d, y1.d, ry0.d, cx.d, cw.d, y.d, tx.d, Pad.d = 6
  Protected Item, c, Selected, Fill, Color, TextColor, Active, Full, cs.d, IconS.d, Total
  Protected Text$, Grid = Bool(*g\Flags & #PB_ListIcon_GridLines), Checks = Bool(*g\Flags & #PB_ListIcon_CheckBoxes), ha.d
  Protected fx.d, fw.d, v, dw.d
  If *g\Disabled : AnimFade(*g, @*g\Fade, -1) : Else : AnimFade(*g, @*g\Fade, *g\HoverItem) : EndIf

  If IconGridMode(*g) : IconGridDraw(*g, Width, Height) : ProcedureReturn : EndIf
  Full = Bool(*g\Flags & #PB_ListIcon_FullRowSelect)
  Active = Bool(*g\Focused And *g\Disabled = #False)
  Total = IconTotalWidth(*g)

  ; marco
  DrawBackground(ParentBack(*g), Width, Height)
  If *g\Disabled
    Field = *t\Color[#RadColor_ControlDisabled] : Border = *t\Color[#RadColor_BorderDisabled]
  Else
    Field = *t\Color[#RadColor_Field]
    If *g\BackColor <> -1 : Field = *g\BackColor : EndIf
    If *g\Focused : Border = *t\Color[#RadColor_FocusRing] : ElseIf *g\Hover : Border = *t\Color[#RadColor_BorderHover] : Else : Border = *t\Color[#RadColor_Border] : EndIf
  EndIf
  If *g\Flags & #RadGadget_BorderLess
    DrawRoundBox(0, 0, Width, Height, 0, Field, Field, 0)      ; sin borde
  Else
    DrawRoundBox(0, 0, Width, Height, r, Field, Border, bw)
  EndIf

  x0 = bw + 1 : y0 = bw + 1
  x1 = Width - bw - 1
  y1 = Height - bw - 1
  If *g\VVisible : x1 = x1 - *g\ScrollW : EndIf
  If *g\HVisible : y1 = y1 - *g\ScrollW : EndIf
  ry0 = y0 + HeadH
  If x1 <= x0 Or y1 <= y0 : ProcedureReturn : EndIf

  If *g\Disabled
    TextColor = *t\Color[#RadColor_TextDisabled]
  Else
    TextColor = GadgetTextColor(*g, *t)
  EndIf
  If *g\Disabled : IconAlpha = 110 : EndIf
  ApplyFont(*g, *t)

  ;--- cabecera
  ; sin borde: la cabecera llega hasta los bordes (sin el margen de 1 px)
  If ShapePass() And *g\Flags & #RadGadget_BorderLess
    VectorSourceColor(*t\Color[#RadColor_Control])
    AddPathBox(0, 0, Width, ry0)
    FillPath()
  EndIf
  IconClipBegin(x0, y0, Width - bw - 1, ry0, *g)
  If ShapePass()
    VectorSourceColor(*t\Color[#RadColor_Control])
    AddPathBox(x0, y0, Width - bw - 1 - x0, HeadH)
    FillPath()
    VectorSourceColor(*t\Color[#RadColor_Border])
    MovePathCursor(x0, Snap(ry0) - 0.5) : AddPathLine(Width - bw - 1, Snap(ry0) - 0.5)
    StrokePath(1)
  EndIf
  ; resaltado de columnas (aparece y se desvanece)
  If *g\Disabled Or *g\ResizeCol <> -1
    AnimFade(*g, @*g\HeadFade, -1) : AnimFade(*g, @*g\PressFade, -1)
  Else
    AnimFade(*g, @*g\HeadFade, *g\HoverCol) : AnimFade(*g, @*g\PressFade, *g\PressCol)
  EndIf
  cx = x0 - *g\ScrollX
  For v = 0 To IconColumnCount(*g) - 1
    c = IconOrderCol(*g, v)
    If c < 0 Or SelectElement(*g\Columns(), c) = 0 : Continue : EndIf
    cw = *g\Columns()\Width
    If c = *g\DragCol : dw = cw : EndIf
    If ShapePass()
      ha = MaxD(AnimFadeOf(@*g\HeadFade, c), AnimFadeOf(@*g\PressFade, c))
      If ha > 0.01
        VectorSourceColor(FadeColor(ColorLerp(*t\Color[#RadColor_ControlHover], *t\Color[#RadColor_ControlPressed], AnimFadeOf(@*g\PressFade, c)), ha))
        AddPathBox(cx, y0, cw, HeadH - 1)
        FillPath()
      EndIf
      VectorSourceColor(*t\Color[#RadColor_Border])
      MovePathCursor(Snap(cx + cw) - 0.5, y0 + 4) : AddPathLine(Snap(cx + cw) - 0.5, ry0 - 4)
      StrokePath(1)
      If *g\Columns()\Sort <> #RadSort_None
        If *g\Columns()\Sort = #RadSort_Ascending
          DrawChevron(cx + cw - 10, y0 + HeadH / 2, 4, #RadDir_Up, TextColor)
        Else
          DrawChevron(cx + cw - 10, y0 + HeadH / 2, 4, #RadDir_Down, TextColor)
        EndIf
      EndIf
    EndIf
    If *g\Columns()\Sort <> #RadSort_None
      DrawTextBox(*g\Columns()\Title$, cx + Pad, y0, cw - 2 * Pad - 12, HeadH, #RadAlign_Left, TextColor)
    Else
      DrawTextBox(*g\Columns()\Title$, cx + Pad, y0, cw - 2 * Pad, HeadH, #RadAlign_Left, TextColor)
    EndIf
    cx = cx + cw
  Next
  ; arrastrando una cabecera: su silueta sigue al ratón y una marca de acento
  ; señala el hueco donde caerá
  If *g\DragCol <> -1 And ShapePass()
    VectorSourceColor(FadeColor(*t\Color[#RadColor_Accent], 0.18))
    AddPathBox(*g\DragX - *g\DragGrab, y0, dw, HeadH - 1)
    FillPath()
    VectorSourceColor(*t\Color[#RadColor_Accent])
    AddPathBox(*g\DragX - *g\DragGrab + 0.5, y0 + 0.5, dw - 1, HeadH - 2)
    StrokePath(1)
    If *g\DropAt <> -1
      tx = Snap(x0 - *g\ScrollX + IconPosStart(*g, *g\DropAt))
      tx = MinD(MaxD(tx, x0 + 1), Width - bw - 2)
      MovePathCursor(tx, y0 + 2) : AddPathLine(tx, ry0 - 2)
      StrokePath(3, #PB_Path_RoundEnd)
    EndIf
  EndIf
  IconClipEnd()

  ;--- filas
  IconClipBegin(x0, ry0, x1, y1, *g)
  cs = IconCheckSize(*g, *t, RowH)
  IconS = MinD(16, RowH - 4)
  y = ry0
  Item = *g\Top
  If SelectElement(*g\Items(), Item)
    Repeat
      If y >= y1 : Break : EndIf
      Selected = *g\Items()\Selected

      ; fondo de la fila
      If ShapePass()
        Fill = -1
        If Selected
          If Active : Fill = *t\Color[#RadColor_Accent] : Else : Fill = *t\Color[#RadColor_ControlPressed] : EndIf
        ElseIf ItemColorOf(*g\Items()\Back, *g\Items()\BackTheme, *t) <> -1
          Fill = ItemColorOf(*g\Items()\Back, *g\Items()\BackTheme, *t)
          If *g\Disabled : Fill = MixColors(Fill, Field, 25) : EndIf   ; atenuado
        EndIf
        ha = 0
        If Selected = #False
          ha = AnimFadeOf(@*g\Fade, Item)
          If ha > 0.01
            If Fill = -1 : Fill = FadeColor(*t\Color[#RadColor_ControlHover], ha) : Else : Fill = ColorLerp(Fill, *t\Color[#RadColor_ControlHover], ha) : EndIf
          EndIf
        EndIf
        If Fill <> -1
          VectorSourceColor(Fill)
          If Full Or IconColumnCount(*g) = 0 Or (Selected = #False And ha <= 0.01)
            AddPathBox(x0, y, MaxD(Total - *g\ScrollX, x1 - x0), RowH)
          Else
            AddPathBox(x0 - *g\ScrollX, y, IconColW(*g, IconOrderCol(*g, 0)), RowH)
          EndIf
          FillPath()
        EndIf
        If Grid
          VectorSourceColor(*t\Color[#RadColor_Track])
          MovePathCursor(x0, Snap(y + RowH) - 0.5) : AddPathLine(x1, Snap(y + RowH) - 0.5)
          StrokePath(1)
        EndIf
        If *g\Focused And Item = *g\Focus And IconMulti(*g) And *g\Disabled = #False
          VectorSourceColor(*t\Color[#RadColor_Text])
          AddPathBox(x0 + 0.5, y + 0.5, MinD(Total - *g\ScrollX, x1 - x0) - 1, RowH - 1)
          DashPath(1, 2)
        EndIf
      EndIf

      ; celdas
      cx = x0 - *g\ScrollX
      fw = 0
      For v = 0 To IconColumnCount(*g) - 1
        c = IconOrderCol(*g, v)
        cw = IconColW(*g, c)
        If c = *g\FocusCol : fx = cx : fw = cw : EndIf
        If cx + cw > x0 And cx < x1
          tx = cx + Pad
          If v = 0                          ; casilla e icono: en la primera visible
            If Checks
              If *g\Items()\Checked
                DrawRoundBox(tx, y + (RowH - cs) / 2, cs, cs, MinD(r, cs / 4), *t\Color[#RadColor_Accent], *t\Color[#RadColor_Accent], 1)
                If *g\Items()\Checked = 1
                  DrawCheckMark(tx, y + (RowH - cs) / 2, cs, *t\Color[#RadColor_AccentText])
                ElseIf ShapePass()
                  MovePathCursor(tx + cs * 0.27, y + RowH / 2) : AddPathLine(tx + cs * 0.73, y + RowH / 2)
                  VectorSourceColor(*t\Color[#RadColor_AccentText])
                  StrokePath(MaxD(cs * 0.13, 1.5), #PB_Path_RoundEnd)
                EndIf
              Else
                DrawRoundBox(tx, y + (RowH - cs) / 2, cs, cs, MinD(r, cs / 4), *t\Color[#RadColor_Field], *t\Color[#RadColor_BorderHover], 1)
              EndIf
              tx = tx + cs + 6
            EndIf
            If *g\Items()\ImageID
              DrawImageFit(*g\Items()\ImageID, *g\Items()\ImageW, *g\Items()\ImageH, tx, y + (RowH - IconS) / 2, IconS, IconS, IconAlpha)
              tx = tx + IconS + 6
            EndIf
          EndIf
          Color = TextColor
          If ItemColorOf(*g\Items()\Front, *g\Items()\FrontTheme, *t) <> -1 And *g\Disabled = #False : Color = ItemColorOf(*g\Items()\Front, *g\Items()\FrontTheme, *t) : EndIf
          If Selected And Active And (Full Or v = 0) : Color = *t\Color[#RadColor_AccentText] : EndIf
          Text$ = ""
          If c <= ArraySize(*g\Items()\Cols()) : Text$ = *g\Items()\Cols(c) : EndIf
          DrawTextBox(Text$, tx, y, cx + cw - Pad - tx, RowH, #RadAlign_Left, Color)
          If Grid And ShapePass()
            VectorSourceColor(*t\Color[#RadColor_Track])
            MovePathCursor(Snap(cx + cw) - 0.5, y) : AddPathLine(Snap(cx + cw) - 0.5, y + RowH)
            StrokePath(1)
          EndIf
        EndIf
        cx = cx + cw
      Next

      ; celda activa (edición de celdas)
      If ShapePass() And *g\Editable And Item = *g\Focus And Active And *g\Editing = #False And fw > 2
        If Selected And (Full Or IconColPos(*g, *g\FocusCol) = 0)
          VectorSourceColor(*t\Color[#RadColor_AccentText])
        Else
          VectorSourceColor(*t\Color[#RadColor_Accent])
        EndIf
        AddPathBox(fx + 1, y + 1, fw - 2, RowH - 2)
        StrokePath(2)
      EndIf

      y = y + RowH
      Item + 1
    Until NextElement(*g\Items()) = 0
  EndIf
  IconClipEnd()
EndProcedure

;--- Pruebas de posición ---------------------------------------------------------------

; Columna bajo la X del ratón (-1 si ninguna)
Procedure.i IconColumnAt(*g.RadListIcon, x.d)
  Protected *t.RadTheme = ThemeOf(*g), cx.d = IconBorder(*g, *t) + 1 - *g\ScrollX, c, v, w
  For v = 0 To IconColumnCount(*g) - 1
    c = IconOrderCol(*g, v) : w = IconColW(*g, c)
    If x >= cx And x < cx + w : ProcedureReturn c : EndIf
    cx = cx + w
  Next
  ProcedureReturn -1
EndProcedure

; Columna cuyo borde derecho está bajo el ratón (para redimensionar)
Procedure.i IconResizeAt(*g.RadListIcon, x.d)
  Protected *t.RadTheme = ThemeOf(*g), cx.d = IconBorder(*g, *t) + 1 - *g\ScrollX, c, v
  For v = 0 To IconColumnCount(*g) - 1
    c = IconOrderCol(*g, v)
    cx = cx + IconColW(*g, c)
    If Abs(x - cx) <= 4 : ProcedureReturn c : EndIf
  Next
  ProcedureReturn -1
EndProcedure

; Hueco donde caería la columna arrastrada con el ratón en x (0..columnas), o
; -1 si se quedaría donde está
Procedure.i IconDropAt(*g.RadListIcon, x.d)
  Protected *t.RadTheme = ThemeOf(*g), xc.d = x - IconBorder(*g, *t) - 1 + *g\ScrollX
  Protected v, t, w, Start, Pos = IconColPos(*g, *g\DragCol)
  For v = 0 To IconColumnCount(*g) - 1
    w = IconColW(*g, IconOrderCol(*g, v))
    If xc > Start + w / 2 : t = v + 1 : EndIf
    Start = Start + w
  Next
  If t = Pos Or t = Pos + 1 : ProcedureReturn -1 : EndIf
  ProcedureReturn t
EndProcedure

Procedure.i IconInHeader(*g.RadListIcon)
  Protected *t.RadTheme = ThemeOf(*g), y.d = CanvasMouseY(*g) - IconBorder(*g, *t) - 1
  ProcedureReturn Bool(MouseInside(*g) And y >= 0 And y < IconHeaderHeight(*g, *t))
EndProcedure

Procedure.i IconItemAtMouse(*g.RadListIcon, Clamp = #False)
  Protected *t.RadTheme, y.d, Item, n
  If IconGridMode(*g) : ProcedureReturn IconGridItemAtMouse(*g, Clamp) : EndIf
  *t = ThemeOf(*g)
  y = CanvasMouseY(*g) - IconBorder(*g, *t) - 1 - IconHeaderHeight(*g, *t)
  Item = *g\Top + Round(y / IconRowHeight(*g, *t), #PB_Round_Down) : n = ListSize(*g\Items())
  If Clamp : ProcedureReturn ClampI(Item, 0, n - 1) : EndIf
  If y < 0 Or Item >= n Or MouseInside(*g) = #False : ProcedureReturn -1 : EndIf
  If *g\VVisible And CanvasMouseX(*g) >= *g\Width - IconBorder(*g, *t) - *g\ScrollW : ProcedureReturn -1 : EndIf
  If *g\HVisible And CanvasMouseY(*g) >= *g\Height - IconBorder(*g, *t) - *g\ScrollW : ProcedureReturn -1 : EndIf
  ProcedureReturn Item
EndProcedure

; ¿Está el ratón sobre la casilla del elemento?
Procedure.i IconOnCheckBox(*g.RadListIcon)
  Protected *t.RadTheme = ThemeOf(*g), x.d, cs.d
  If (*g\Flags & #PB_ListIcon_CheckBoxes) = 0 Or IconGridMode(*g) : ProcedureReturn #False : EndIf
  cs = IconCheckSize(*g, *t, IconRowHeight(*g, *t))
  x = CanvasMouseX(*g) - (IconBorder(*g, *t) + 1 - *g\ScrollX + 6)
  ProcedureReturn Bool(x >= -2 And x <= cs + 2)
EndProcedure

Procedure IconSetCursor(*g.RadListIcon, Mode)
  If Mode <> *g\CursorMode
    *g\CursorMode = Mode
    If Mode
      SetGadgetAttribute(*g\Gadget, #PB_Canvas_Cursor, #PB_Cursor_LeftRight)
    Else
      SetGadgetAttribute(*g\Gadget, #PB_Canvas_Cursor, #PB_Cursor_Default)
    EndIf
  EndIf
EndProcedure

;--- Eventos -------------------------------------------------------------------------

Procedure.i ListIconFilter(*g.RadListIcon, Type)
  If IsRadPosted()
    Select Type
      Case #PB_EventType_Change, #RadEventType_ColumnClick, #RadEventType_CellChanged, #RadEventType_ColumnMoved : ProcedureReturn Type
    EndSelect
    ProcedureReturn #RadEventType_Ignored
  EndIf
  Select Type
    Case #PB_EventType_LeftClick
      If *g\ClickValid : ProcedureReturn Type : EndIf
    Case #PB_EventType_LeftDoubleClick
      If *g\DoubleValid : ProcedureReturn Type : EndIf
    Case #PB_EventType_RightClick
      If IconItemAtMouse(*g) <> -1 : ProcedureReturn Type : EndIf
  EndSelect
  ProcedureReturn #RadEventType_Ignored
EndProcedure

Procedure ListIconEvent(*g.RadListIcon, Type)
  Protected Item, Mods, Shift, Ctrl, Key, Rows, c, x.d, w, Cols, Text$
  Mods  = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Modifiers)
  Shift = Bool(Mods & #PB_Canvas_Shift)
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    Ctrl = Bool(Mods & #PB_Canvas_Command)
  CompilerElse
    Ctrl = Bool(Mods & #PB_Canvas_Control)
  CompilerEndIf

  Select Type
    Case #PB_EventType_MouseEnter
      *g\Hover = #True : RedrawMain(*g)

    Case #PB_EventType_MouseLeave
      *g\Hover = #False : *g\HoverItem = -1 : *g\HoverCol = -1
      IconSetCursor(*g, 0)
      RedrawMain(*g)

    Case #PB_EventType_MouseMove
      x = CanvasMouseX(*g)
      If *g\ResizeCol <> -1
        If SelectElement(*g\Columns(), *g\ResizeCol)
          w = MaxI(#IconMinColumn, *g\ResizeStartW + Round(x - *g\ResizeStartX, #PB_Round_Nearest))
          If w <> *g\Columns()\Width : *g\Columns()\Width = w : Redraw(*g) : EndIf
        EndIf
      ElseIf *g\DragCol <> -1
        ; arrastrando una cabecera; cerca de los bordes, desplazar
        If x < IconBorder(*g, ThemeOf(*g)) + 12
          *g\ScrollX = *g\ScrollX - 20 : IconClamp(*g)
        ElseIf x > *g\Width - IconBorder(*g, ThemeOf(*g)) - 12 - *g\VVisible * *g\ScrollW
          *g\ScrollX = *g\ScrollX + 20 : IconClamp(*g)
        EndIf
        *g\DragX = x
        *g\DropAt = IconDropAt(*g, x)
        Redraw(*g)
      ElseIf *g\PressCol <> -1 And Bool(*g\Flags & #PB_ListIcon_HeaderDragDrop) And Abs(x - *g\PressX) > 4 And IconColumnCount(*g) > 1
        ; empezar a arrastrar la cabecera pulsada
        *g\DragCol  = *g\PressCol
        *g\DragGrab = *g\PressX - (IconBorder(*g, ThemeOf(*g)) + 1 - *g\ScrollX + IconColumnStart(*g, *g\DragCol))
        *g\DragX    = x
        *g\DropAt   = IconDropAt(*g, x)
        IconSetCursor(*g, 0)
        RedrawMain(*g)
      ElseIf *g\Dragging
        Item = IconItemAtMouse(*g, #True)
        If Item <> *g\Focus And Item >= 0 : IconClick(*g, Item, Shift, Ctrl, #True) : EndIf
      ElseIf IconInHeader(*g)
        IconSetCursor(*g, Bool(IconResizeAt(*g, x) <> -1))
        c = IconColumnAt(*g, x)
        If c <> *g\HoverCol Or *g\HoverItem <> -1 : *g\HoverCol = c : *g\HoverItem = -1 : RedrawMain(*g) : EndIf
      Else
        IconSetCursor(*g, 0)
        Item = IconItemAtMouse(*g)
        If Item <> *g\HoverItem Or *g\HoverCol <> -1 : *g\HoverItem = Item : *g\HoverCol = -1 : RedrawMain(*g) : EndIf
      EndIf

    Case #PB_EventType_LeftButtonDown
      If *g\Editing : IconEditEnd(*g, #True, #False) : EndIf
      If *g\Focused = #False : SetActiveGadget(*g\Gadget) : EndIf
      *g\ClickValid = #False
      x = CanvasMouseX(*g)
      If IconInHeader(*g)
        c = IconResizeAt(*g, x)
        If c <> -1 And SelectElement(*g\Columns(), c)
          *g\ResizeCol = c : *g\ResizeStartX = x : *g\ResizeStartW = *g\Columns()\Width
        Else
          *g\PressCol = IconColumnAt(*g, x)
          *g\PressX = x
        EndIf
        Redraw(*g)
      Else
        Item = IconItemAtMouse(*g)
        If Item <> -1
          *g\ClickValid = #True
          If *g\Editable And IconGridMode(*g) = #False
            c = IconColumnAt(*g, x)
            If c >= 0 : *g\FocusCol = c : EndIf
          EndIf
          If IconOnCheckBox(*g)
            IconToggleCheck(*g, Item)
          Else
            IconClick(*g, Item, Shift, Ctrl, #False)
            *g\Dragging = #True
          EndIf
        EndIf
      EndIf

    Case #PB_EventType_LeftButtonUp
      *g\Dragging = #False
      If *g\ResizeCol <> -1
        *g\ResizeCol = -1
        Redraw(*g)
      ElseIf *g\DragCol <> -1
        ; soltar la cabecera arrastrada: mover la columna (no es un clic)
        c = *g\DragCol : w = *g\DropAt
        *g\DragCol = -1 : *g\DropAt = -1 : *g\PressCol = -1
        If w <> -1
          If w > IconColPos(*g, c) : w = w - 1 : EndIf
          If IconMoveColumn(*g, c, w)
            *g\ClickedColumn = c
            PostGadgetEvent(*g, #RadEventType_ColumnMoved)
          EndIf
        EndIf
        Redraw(*g)
      ElseIf *g\PressCol <> -1
        c = *g\PressCol
        *g\PressCol = -1
        If IconInHeader(*g) And IconColumnAt(*g, CanvasMouseX(*g)) = c
          *g\ClickedColumn = c
          PostGadgetEvent(*g, #RadEventType_ColumnClick)
        EndIf
        Redraw(*g)
      EndIf

    Case #PB_EventType_LeftDoubleClick
      *g\DoubleValid = Bool(IconItemAtMouse(*g) <> -1 And IconOnCheckBox(*g) = #False)
      ; doble clic en una celda editable: editarla (el programa no recibe el doble clic)
      If *g\DoubleValid And IconCanEdit(*g)
        c = IconColumnAt(*g, CanvasMouseX(*g))
        If c >= 0 And IconColumnMode(*g, c) <> #RadCell_ReadOnly
          *g\DoubleValid = #False
          IconEditBegin(*g, IconItemAtMouse(*g), c)
        EndIf
      EndIf

    Case #PB_EventType_Input
      ; tecleando en la celda activa: empezar a editarla con lo tecleado
      If IconCanEdit(*g) And IconValid(*g, *g\Focus) And (Ctrl = #False Or (Mods & #PB_Canvas_Alt))
        Key = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Input)
        If Key >= 32 And Key <> 127
          IconEditBegin(*g, *g\Focus, *g\FocusCol, #True, Chr(Key))
        EndIf
      EndIf

    Case #PB_EventType_MouseWheel
      If *g\Editing : IconEditEnd(*g, #True, #True) : EndIf
      If Shift
        *g\ScrollX = *g\ScrollX - GetGadgetAttribute(*g\Gadget, #PB_Canvas_WheelDelta) * 40
      Else
        *g\Top = *g\Top - GetGadgetAttribute(*g\Gadget, #PB_Canvas_WheelDelta) * WheelLines
      EndIf
      IconClamp(*g)
      *g\HoverItem = IconItemAtMouse(*g)
      Redraw(*g)

    Case #PB_EventType_KeyDown
      Key  = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
      Rows = IconVisibleRows(*g)
      Cols = IconGridCols(*g)
      Item = -2
      ; Escape arrastrando una cabecera: cancelar
      If *g\DragCol <> -1
        If Key = #PB_Shortcut_Escape
          *g\DragCol = -1 : *g\DropAt = -1 : *g\PressCol = -1
          Redraw(*g)
        EndIf
        ProcedureReturn
      EndIf
      ; edición de celdas: la celda activa
      If IconCanEdit(*g)
        Select Key
          Case #PB_Shortcut_Left  : IconCellMove(*g, -1, 0) : ProcedureReturn
          Case #PB_Shortcut_Right : IconCellMove(*g, 1, 0) : ProcedureReturn
          Case #PB_Shortcut_Return, #PB_Shortcut_F2
            IconEditBegin(*g, *g\Focus, *g\FocusCol)
            ProcedureReturn
          Case #PB_Shortcut_Delete
            If IconColumnMode(*g, *g\FocusCol) <> #RadCell_ReadOnly
              IconCellSet(*g, *g\Focus, *g\FocusCol, "") : Redraw(*g)
            EndIf
            ProcedureReturn
          Case #PB_Shortcut_C
            If Ctrl And IconValid(*g, *g\Focus)
              SetClipboardText(IconCellText(*g, *g\Focus, *g\FocusCol))
              ProcedureReturn
            EndIf
          Case #PB_Shortcut_V
            If Ctrl And IconColumnMode(*g, *g\FocusCol) <> #RadCell_ReadOnly
              Text$ = ReplaceString(ReplaceString(GetClipboardText(), #CRLF$, " "), #LF$, " ")
              If IconColumnMode(*g, *g\FocusCol) = #RadCell_Numeric
                *g\CellEdit\Text$ = "" : *g\CellEdit\EditData\Numeric = 3
                Text$ = EditFilterText(*g\CellEdit, @*g\CellEdit\EditData, Text$, 0)
              EndIf
              IconCellSet(*g, *g\Focus, *g\FocusCol, Text$) : Redraw(*g)
              ProcedureReturn
            EndIf
        EndSelect
      EndIf
      Select Key
        Case #PB_Shortcut_Up
          If IconIsList(*g) : Item = *g\Focus - 1 : Else : Item = *g\Focus - Cols : EndIf
        Case #PB_Shortcut_Down
          If IconIsList(*g) : Item = *g\Focus + 1 : Else : Item = *g\Focus + Cols : EndIf
        Case #PB_Shortcut_PageUp   : Item = *g\Focus - (Rows - 1) * Cols
        Case #PB_Shortcut_PageDown : Item = *g\Focus + (Rows - 1) * Cols
        Case #PB_Shortcut_Home     : Item = 0
        Case #PB_Shortcut_End      : Item = ListSize(*g\Items()) - 1
        Case #PB_Shortcut_Left
          If IconIsList(*g)
            Item = *g\Focus - Cols
          ElseIf IconGridMode(*g)
            Item = *g\Focus - 1
          Else
            *g\ScrollX = *g\ScrollX - 40 : IconClamp(*g) : Redraw(*g)
          EndIf
        Case #PB_Shortcut_Right
          If IconIsList(*g)
            Item = *g\Focus + Cols
          ElseIf IconGridMode(*g)
            Item = *g\Focus + 1
          Else
            *g\ScrollX = *g\ScrollX + 40 : IconClamp(*g) : Redraw(*g)
          EndIf
        Case #PB_Shortcut_Space
          If *g\Flags & #PB_ListIcon_CheckBoxes
            IconToggleCheck(*g, *g\Focus)
          ElseIf IconMulti(*g) And IconValid(*g, *g\Focus)
            IconSetSelected(*g, *g\Focus, Bool(IconIsSelected(*g, *g\Focus) = #False))
            *g\Anchor = *g\Focus
            Redraw(*g)
            PostGadgetEvent(*g, #PB_EventType_Change)
          EndIf
        Case #PB_Shortcut_A
          If Ctrl And IconMulti(*g)
            IconSelectRange(*g, 0, ListSize(*g\Items()) - 1)
            Redraw(*g)
            PostGadgetEvent(*g, #PB_EventType_Change)
          EndIf
      EndSelect
      If Item <> -2
        If *g\Focus < 0 And Key = #PB_Shortcut_Down : Item = 0 : EndIf
        If IconMoveFocus(*g, Item, Shift, Ctrl) : PostGadgetEvent(*g, #PB_EventType_Change) : EndIf
      EndIf
  EndSelect
EndProcedure

;--- Métodos --------------------------------------------------------------------------

Procedure IconFillColumns(*it.RadIconItem, Text$, Count)
  Protected i
  ReDim *it\Cols(MaxI(Count - 1, 0))
  For i = 0 To Count - 1
    *it\Cols(i) = StringField(Text$, i + 1, #LF$)
  Next
EndProcedure

Procedure.i ListIconAddItem(*g.RadListIcon, Position, Text$, ImageID, Flags)
  Protected n = ListSize(*g\Items()), Index, *it.RadIconItem, Tmp.RadListItem
  If Position < 0 Or Position >= n
    LastElement(*g\Items()) : AddElement(*g\Items()) : Index = n
  Else
    SelectElement(*g\Items(), Position) : InsertElement(*g\Items()) : Index = Position
    If *g\Focus >= Position : *g\Focus = *g\Focus + 1 : EndIf
    If *g\Editing And *g\EditItem >= Position : *g\EditItem = *g\EditItem + 1 : EndIf
    If *g\Anchor >= Position : *g\Anchor = *g\Anchor + 1 : EndIf
  EndIf
  *it = @*g\Items()
  *it\Front = -1 : *it\Back = -1
  IconFillColumns(*it, Text$, MaxI(IconColumnCount(*g), 1))
  If ImageID
    ListItemSetImage(@Tmp, ImageID)
    *it\ImageID = Tmp\ImageID : *it\ImageW = Tmp\ImageW : *it\ImageH = Tmp\ImageH
  EndIf
  ProcedureReturn Index
EndProcedure

Procedure ListIconRemoveItem(*g.RadListIcon, Item)
  If *g\Editing : IconEditEnd(*g, #False, #False) : EndIf
  If IconValid(*g, Item) And SelectElement(*g\Items(), Item)
    DeleteElement(*g\Items())
    If *g\Focus > Item Or *g\Focus >= ListSize(*g\Items()) : *g\Focus = *g\Focus - 1 : EndIf
    If *g\Anchor > Item : *g\Anchor = *g\Anchor - 1 : EndIf
    IconClamp(*g)
  EndIf
EndProcedure

Procedure ListIconClearItems(*g.RadListIcon)
  If *g\Editing : IconEditEnd(*g, #False, #False) : EndIf
  ClearList(*g\Items())
  *g\Top = 0 : *g\Focus = -1 : *g\Anchor = 0 : *g\HoverItem = -1
EndProcedure

Procedure.i ListIconCountItems(*g.RadListIcon)
  ProcedureReturn ListSize(*g\Items())
EndProcedure

Procedure ListIconSetItemText(*g.RadListIcon, Item, Text$, Column)
  If Item = -1
    If Column >= 0 And Column < IconColumnCount(*g) And SelectElement(*g\Columns(), Column)
      *g\Columns()\Title$ = Text$
    EndIf
  ElseIf IconValid(*g, Item) And SelectElement(*g\Items(), Item)
    If Column >= 0 And Column <= ArraySize(*g\Items()\Cols())
      *g\Items()\Cols(Column) = Text$
    EndIf
  EndIf
EndProcedure

Procedure.s ListIconGetItemText(*g.RadListIcon, Item, Column)
  If Item = -1
    If Column >= 0 And Column < IconColumnCount(*g) And SelectElement(*g\Columns(), Column)
      ProcedureReturn *g\Columns()\Title$
    EndIf
  ElseIf IconValid(*g, Item) And SelectElement(*g\Items(), Item)
    If Column >= 0 And Column <= ArraySize(*g\Items()\Cols())
      ProcedureReturn *g\Items()\Cols(Column)
    EndIf
  EndIf
  ProcedureReturn ""
EndProcedure

Procedure ListIconSetItemState(*g.RadListIcon, Item, State)
  If IconValid(*g, Item) = #False : ProcedureReturn : EndIf
  If State & #PB_ListIcon_Selected
    If IconMulti(*g) = #False : IconSelectNone(*g) : *g\Focus = Item : EndIf
    IconSetSelected(*g, Item, #True)
  Else
    IconSetSelected(*g, Item, #False)
  EndIf
  If SelectElement(*g\Items(), Item)
    If State & #PB_ListIcon_Inbetween
      *g\Items()\Checked = 2
    ElseIf State & #PB_ListIcon_Checked
      *g\Items()\Checked = 1
    Else
      *g\Items()\Checked = 0
    EndIf
  EndIf
EndProcedure

Procedure.i ListIconGetItemState(*g.RadListIcon, Item)
  Protected State
  If IconValid(*g, Item) And SelectElement(*g\Items(), Item)
    If *g\Items()\Selected : State = State | #PB_ListIcon_Selected : EndIf
    Select *g\Items()\Checked
      Case 1 : State = State | #PB_ListIcon_Checked
      Case 2 : State = State | #PB_ListIcon_Inbetween
    EndSelect
  EndIf
  ProcedureReturn State
EndProcedure

; Colores de fila (Column se acepta; el color se aplica a toda la fila)
Procedure ListIconSetItemColor(*g.RadListIcon, Item, ColorType, Color, Column)
  If IconValid(*g, Item) And SelectElement(*g\Items(), Item)
    Select ColorType
      Case #PB_Gadget_FrontColor : *g\Items()\Front = Color : *g\Items()\FrontTheme = 0
      Case #PB_Gadget_BackColor  : *g\Items()\Back  = Color : *g\Items()\BackTheme  = 0
      Case #PB_Gadget_FrontColor | #RadItemColor_Theme : *g\Items()\FrontTheme = Color + 1 : *g\Items()\Front = -1
      Case #PB_Gadget_BackColor  | #RadItemColor_Theme : *g\Items()\BackTheme  = Color + 1 : *g\Items()\Back  = -1
    EndSelect
  EndIf
EndProcedure

Procedure.i ListIconGetItemColor(*g.RadListIcon, Item, ColorType, Column)
  If IconValid(*g, Item) And SelectElement(*g\Items(), Item)
    Select ColorType
      Case #PB_Gadget_FrontColor : ProcedureReturn ItemColorOf(*g\Items()\Front, *g\Items()\FrontTheme, ThemeOf(*g))
      Case #PB_Gadget_BackColor  : ProcedureReturn ItemColorOf(*g\Items()\Back, *g\Items()\BackTheme, ThemeOf(*g))
      Case #PB_Gadget_FrontColor | #RadItemColor_Theme : ProcedureReturn *g\Items()\FrontTheme - 1
      Case #PB_Gadget_BackColor  | #RadItemColor_Theme : ProcedureReturn *g\Items()\BackTheme - 1
    EndSelect
  EndIf
  ProcedureReturn -1
EndProcedure

Procedure ListIconSetItemImage(*g.RadListIcon, Item, ImageID)
  Protected Tmp.RadListItem
  If IconValid(*g, Item) And SelectElement(*g\Items(), Item)
    ListItemSetImage(@Tmp, ImageID)
    *g\Items()\ImageID = Tmp\ImageID : *g\Items()\ImageW = Tmp\ImageW : *g\Items()\ImageH = Tmp\ImageH
  EndIf
EndProcedure

Procedure ListIconSetItemData(*g.RadListIcon, Item, Value)
  If IconValid(*g, Item) And SelectElement(*g\Items(), Item) : *g\Items()\Data = Value : EndIf
EndProcedure

Procedure.i ListIconGetItemData(*g.RadListIcon, Item)
  If IconValid(*g, Item) And SelectElement(*g\Items(), Item) : ProcedureReturn *g\Items()\Data : EndIf
  ProcedureReturn 0
EndProcedure

Procedure ListIconSetItemAttribute(*g.RadListIcon, Item, Attribute, Value, Column)
  If Column < 0 Or Column >= IconColumnCount(*g) Or SelectElement(*g\Columns(), Column) = 0 : ProcedureReturn : EndIf
  Select Attribute
    Case #PB_ListIcon_ColumnWidth     : *g\Columns()\Width = MaxI(Value, 0)
    Case #RadListIcon_CellEdit        : *g\Columns()\CellEdit = Value
    Case #RadListIcon_ColumnPosition  : IconMoveColumn(*g, Column, Value)
  EndSelect
EndProcedure

Procedure.i ListIconGetItemAttribute(*g.RadListIcon, Item, Attribute, Column)
  If Column < 0 Or Column >= IconColumnCount(*g) Or SelectElement(*g\Columns(), Column) = 0 : ProcedureReturn 0 : EndIf
  Select Attribute
    Case #PB_ListIcon_ColumnWidth     : ProcedureReturn *g\Columns()\Width
    Case #RadListIcon_CellEdit        : ProcedureReturn *g\Columns()\CellEdit
    Case #RadListIcon_ColumnPosition  : ProcedureReturn IconColPos(*g, Column)
  EndSelect
  ProcedureReturn 0
EndProcedure

Procedure.i ListIconGetAttribute(*g.RadListIcon, Attribute)
  If Attribute = #PB_ListIcon_ColumnCount : ProcedureReturn IconColumnCount(*g) : EndIf
  If Attribute = #PB_ListIcon_DisplayMode : ProcedureReturn *g\Mode : EndIf
  If Attribute = #RadListIcon_IconSize : ProcedureReturn *g\LargeSize : EndIf
  If Attribute = #RadListIcon_Editable : ProcedureReturn *g\Editable : EndIf
  If Attribute = #RadListIcon_Column : ProcedureReturn *g\FocusCol : EndIf
  ProcedureReturn 0
EndProcedure

; #PB_ListIcon_DisplayMode: #PB_ListIcon_Report, _LargeIcon, _SmallIcon, _List
Procedure ListIconSetAttribute(*g.RadListIcon, Attribute, Value)
  If Attribute = #PB_ListIcon_DisplayMode
    Select Value
      Case #PB_ListIcon_LargeIcon, #PB_ListIcon_SmallIcon, #PB_ListIcon_List, #PB_ListIcon_Report
        If *g\Editing : IconEditEnd(*g, #False, #False) : EndIf
        If Value <> *g\Mode : *g\Mode = Value : *g\Top = 0 : *g\ScrollX = 0 : *g\VVisible = #False : *g\HVisible = #False : EndIf
    EndSelect
  ElseIf Attribute = #RadListIcon_IconSize
    *g\LargeSize = ClampI(Value, 16, 256)
  ElseIf Attribute = #RadListIcon_Editable
    *g\Editable = Bool(Value)
    If *g\Editable = #False And *g\Editing : IconEditEnd(*g, #False, #False) : EndIf
  ElseIf Attribute = #RadListIcon_Column
    If *g\Editing : IconEditEnd(*g, #True, #False) : EndIf
    *g\FocusCol = ClampI(Value, 0, MaxI(IconColumnCount(*g) - 1, 0))
    IconEnsureColumn(*g, *g\FocusCol)
  EndIf
EndProcedure

Procedure.i ListIconAddColumn(*g.RadListIcon, Position, Title$, Width)
  Protected n = IconColumnCount(*g), i, Count, v
  If Position < 0 Or Position > n : Position = n : EndIf
  If *g\DragCol <> -1 : *g\DragCol = -1 : *g\DropAt = -1 : *g\PressCol = -1 : EndIf
  ; orden visible: las columnas desde Position suben un número; la nueva se ve
  ; en la posición Position (o al final, si se ha reordenado menos)
  ReDim *g\ColOrder(n)
  For v = 0 To n - 1
    If *g\ColOrder(v) >= Position : *g\ColOrder(v) = *g\ColOrder(v) + 1 : EndIf
  Next
  For v = n To Position + 1 Step -1
    *g\ColOrder(v) = *g\ColOrder(v - 1)
  Next
  *g\ColOrder(Position) = Position
  If *g\FocusCol >= Position And n > 0 : *g\FocusCol = *g\FocusCol + 1 : EndIf
  If Position = n
    LastElement(*g\Columns()) : AddElement(*g\Columns())
  Else
    SelectElement(*g\Columns(), Position) : InsertElement(*g\Columns())
  EndIf
  *g\Columns()\Title$ = Title$
  *g\Columns()\Width  = MaxI(Width, 0)
  Count = n + 1
  ; desplazar los textos de los elementos
  ForEach *g\Items()
    ReDim *g\Items()\Cols(Count - 1)
    For i = Count - 1 To Position + 1 Step -1
      *g\Items()\Cols(i) = *g\Items()\Cols(i - 1)
    Next
    *g\Items()\Cols(Position) = ""
  Next
  ProcedureReturn Position
EndProcedure

Procedure ListIconRemoveColumn(*g.RadListIcon, Column)
  Protected n = IconColumnCount(*g), i, v
  If Column < 0 Or Column >= n : ProcedureReturn : EndIf
  If *g\Editing : IconEditEnd(*g, #False, #False) : EndIf
  If *g\DragCol <> -1 : *g\DragCol = -1 : *g\DropAt = -1 : *g\PressCol = -1 : EndIf
  If *g\FocusCol > Column : *g\FocusCol = *g\FocusCol - 1 : EndIf
  *g\FocusCol = ClampI(*g\FocusCol, 0, MaxI(n - 2, 0))
  ; orden visible: quitarla y bajar un número las que van detrás
  For v = MaxI(IconColPos(*g, Column), 0) To n - 2
    *g\ColOrder(v) = *g\ColOrder(v + 1)
  Next
  For v = 0 To n - 2
    If *g\ColOrder(v) > Column : *g\ColOrder(v) = *g\ColOrder(v) - 1 : EndIf
  Next
  If n - 2 >= 0 : ReDim *g\ColOrder(n - 2) : Else : *g\ColOrder(0) = 0 : EndIf
  If SelectElement(*g\Columns(), Column) : DeleteElement(*g\Columns()) : EndIf
  ForEach *g\Items()
    For i = Column To n - 2
      *g\Items()\Cols(i) = *g\Items()\Cols(i + 1)
    Next
    If n - 2 >= 0 : ReDim *g\Items()\Cols(n - 2) : Else : *g\Items()\Cols(0) = "" : EndIf
  Next
  IconClamp(*g)
EndProcedure

Procedure ListIconSetState(*g.RadListIcon, State)
  IconSelectNone(*g)
  If IconValid(*g, State)
    IconSetSelected(*g, State, #True)
    *g\Focus = State : *g\Anchor = State
    IconEnsureVisible(*g, State)
  Else
    *g\Focus = -1
  EndIf
EndProcedure

Procedure.i ListIconGetState(*g.RadListIcon)
  Protected i
  If IconIsSelected(*g, *g\Focus) : ProcedureReturn *g\Focus : EndIf
  ForEach *g\Items()
    If *g\Items()\Selected : ProcedureReturn i : EndIf
    i + 1
  Next
  ProcedureReturn -1
EndProcedure

;--- API pública propia ------------------------------------------------------------------

; Flecha de orden en la cabecera: Direction = #RadSort_None / _Ascending / _Descending.
; Quita la flecha de las demás columnas. Radget no ordena los datos.
Procedure RadSetColumnSort(Gadget, Column, Direction)
  Protected *g.RadListIcon = GetRad(Gadget), c
  If *g = 0 Or *g\Type <> #RadType_ListIcon : ProcedureReturn : EndIf
  ForEach *g\Columns()
    If c = Column : *g\Columns()\Sort = Direction : Else : *g\Columns()\Sort = #RadSort_None : EndIf
    c + 1
  Next
  Redraw(*g)
EndProcedure

Procedure.i RadGetColumnSort(Gadget, Column)
  Protected *g.RadListIcon = GetRad(Gadget)
  If *g And *g\Type = #RadType_ListIcon And SelectElement(*g\Columns(), Column)
    ProcedureReturn *g\Columns()\Sort
  EndIf
  ProcedureReturn #RadSort_None
EndProcedure

; Columna de la última pulsación en la cabecera (#RadEventType_ColumnClick)
Procedure.i RadGetGadgetClickedColumn(Gadget)
  Protected *g.RadListIcon = GetRad(Gadget)
  If *g And *g\Type = #RadType_ListIcon : ProcedureReturn *g\ClickedColumn : EndIf
  ProcedureReturn -1
EndProcedure

; Celda de la última edición (#RadEventType_CellChanged)
Procedure.i RadGetEditedItem(Gadget)
  Protected *g.RadListIcon = GetRad(Gadget)
  If *g And *g\Type = #RadType_ListIcon : ProcedureReturn *g\EditedItem : EndIf
  ProcedureReturn -1
EndProcedure

Procedure.i RadGetEditedColumn(Gadget)
  Protected *g.RadListIcon = GetRad(Gadget)
  If *g And *g\Type = #RadType_ListIcon : ProcedureReturn *g\EditedCol : EndIf
  ProcedureReturn -1
EndProcedure

; Empieza a editar una celda desde el programa (con #RadListIcon_Editable)
Procedure RadEditGadgetCell(Gadget, Item, Column)
  Protected *g.RadListIcon = GetRad(Gadget)
  If *g And *g\Type = #RadType_ListIcon : IconEditBegin(*g, Item, Column) : EndIf
EndProcedure

Procedure.i RadListIconGadget(Gadget, x, y, Width, Height, Title$, TitleWidth, Flags = 0)
  Protected *g.RadListIcon = AllocateStructure(RadListIcon), Result, Sb
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type          = #RadType_ListIcon
  *g\DoubleAware = #True
  *g\Flags         = Flags
  *g\Focusable     = #True
  *g\Focus         = -1
  *g\HoverItem     = -1
  *g\HoverCol      = -1
  *g\PressCol      = -1
  *g\ResizeCol     = -1
  *g\ClickedColumn = -1
  *g\ScrollW       = 14
  *g\Mode          = #PB_ListIcon_Report
  *g\LargeSize     = 32
  *g\EditedItem    = -1
  *g\EditedCol     = -1
  *g\DragCol       = -1
  *g\DropAt        = -1
  AddElement(*g\Columns())
  *g\Columns()\Title$ = Title$
  *g\Columns()\Width  = TitleWidth
  *g\Draw             = @ListIconDraw()
  *g\Animated         = #True
  *g\AnimOwn         = #True
  *g\OnEvent          = @ListIconEvent()
  *g\Layout           = @IconLayout()
  *g\Filter           = @ListIconFilter()
  *g\SetState         = @ListIconSetState()
  *g\GetState         = @ListIconGetState()
  *g\GetAttribute     = @ListIconGetAttribute()
  *g\SetAttribute     = @ListIconSetAttribute()
  *g\AddItem          = @ListIconAddItem()
  *g\RemoveItem       = @ListIconRemoveItem()
  *g\ClearItems       = @ListIconClearItems()
  *g\CountItems       = @ListIconCountItems()
  *g\SetItemText      = @ListIconSetItemText()
  *g\GetItemText      = @ListIconGetItemText()
  *g\SetItemState     = @ListIconSetItemState()
  *g\GetItemState     = @ListIconGetItemState()
  *g\SetItemData      = @ListIconSetItemData()
  *g\SetItemColor     = @ListIconSetItemColor()
  *g\GetItemColor     = @ListIconGetItemColor()
  *g\SetItemImage     = @ListIconSetItemImage()
  *g\GetItemData      = @ListIconGetItemData()
  *g\SetItemAttribute = @ListIconSetItemAttribute()
  *g\GetItemAttribute = @ListIconGetItemAttribute()
  *g\AddColumn        = @ListIconAddColumn()
  *g\RemoveColumn     = @ListIconRemoveColumn()
  Result = CreateRad(*g, Gadget, x, y, Width, Height)
  If Result
    Sb = RadScrollBarGadget(#PB_Any, x, y, *g\ScrollW, Height, 0, 0, 1, #PB_ScrollBar_Vertical)
    *g\VScroll = GetRad(Sb)
    If *g\VScroll : *g\VScroll\Notify = @IconVNotify() : AttachPart(*g, *g\VScroll) : EndIf
    Sb = RadScrollBarGadget(#PB_Any, x, y, Width, *g\ScrollW, 0, 0, 1)
    *g\HScroll = GetRad(Sb)
    If *g\HScroll : *g\HScroll\Notify = @IconHNotify() : AttachPart(*g, *g\HScroll) : EndIf
    ; campo para editar celdas (oculto; encima de la lista y de las barras)
    Sb = RadStringGadget(#PB_Any, x, y, 10, 10, "")
    *g\CellEdit = GetRad(Sb)
    If *g\CellEdit
      *g\CellEdit\Focusable = #False
      *g\CellEdit\EventHook = @IconEditHook()
      *g\CellEdit\TabHook   = @IconEditTab()
      *g\CellEdit\Style$    = "RadCellEdit"      ; esquinas rectas (core/Theme.pbi)
      *g\CellEdit\Hidden    = #True
      HideGadget(Sb, #True)
      AttachPart(*g, *g\CellEdit)
    EndIf
    Redraw(*g)
  EndIf
  ProcedureReturn Result
EndProcedure
