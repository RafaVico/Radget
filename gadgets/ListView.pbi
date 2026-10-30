;==============================================================================
; Radget - RadListViewGadget
;------------------------------------------------------------------------------
; RadListViewGadget(#Gadget, x, y, Ancho, Alto [, Flags])
;   #PB_ListView_MultiSelect   selección múltiple (Ctrl y Mayús)
;   #PB_ListView_ClickSelect   selección múltiple: cada clic marca/desmarca
; Elementos: Add/Remove/ClearGadgetItems, CountGadgetItems,
;   Get/SetGadgetItemText, Get/SetGadgetItemState (1 = seleccionado),
;   Get/SetGadgetItemData. AddGadgetItem admite ImageID (o número de imagen).
; Estado: Get/SetGadgetState = elemento seleccionado (-1 = ninguno).
;   En selección múltiple, GetGadgetState devuelve el elemento activo si está
;   seleccionado.
; GetGadgetText: texto del elemento seleccionado.
; Ratón: clic, arrastre, doble clic, rueda; barra de desplazamiento propia.
; Teclado: flechas, RePág/AvPág, Inicio/Fin, letra inicial.
;   Simple: las flechas seleccionan.
;   MultiSelect: las flechas seleccionan un elemento; Mayús+flechas amplía la
;     selección; Ctrl+flechas mueve solo el cursor (recuadro punteado) y
;     Espacio marca/desmarca; Ctrl+A selecciona todo.
;   ClickSelect: las flechas mueven solo el cursor y Espacio marca/desmarca.
; Eventos: #PB_EventType_LeftClick, #PB_EventType_LeftDoubleClick y
;   #PB_EventType_RightClick sobre un elemento; #PB_EventType_Change cuando la
;   selección cambia con el teclado.
; SetGadgetColor: FrontColor = texto, BackColor = fondo
;==============================================================================

Structure RadListItem
  Text$
  ImageID.i
  ImageW.d
  ImageH.d
  Data.i
  Selected.i
  Front.i             ; SetGadgetItemColor (-1 = el del tema)
  Back.i
  FrontTheme.i        ; RadSetGadgetItemThemeColor: #RadColor_* + 1 (0 = ninguno)
  BackTheme.i
EndStructure

Prototype ProtoListPick(*owner, Item)    ; modo desplegable: elemento elegido

Structure RadListView Extends RadGadget
  List Items.RadListItem()
  Top.i               ; primer elemento visible
  Focus.i             ; elemento activo (cursor de teclado)
  Anchor.i            ; inicio de la selección con Mayús
  HoverItem.i
  Fade.RadFade        ; resaltado bajo el ratón (aparece y se desvanece)
  Dragging.i
  DoubleValid.i
  *Scroll.RadScrollBar
  ScrollW.i           ; ancho de la barra de desplazamiento
  ScrollVisible.i
  PopupMode.i         ; lista dentro de un desplegable (ComboBox): la selección
                      ; sigue al ratón y al soltar se elige el elemento
  Pick.ProtoListPick
EndStructure

;--- Utilidades ----------------------------------------------------------------

Procedure.i ListCount(*g.RadListView)
  ProcedureReturn ListSize(*g\Items())
EndProcedure

Procedure.i ListValid(*g.RadListView, Item)
  ProcedureReturn Bool(Item >= 0 And Item < ListSize(*g\Items()))
EndProcedure

Procedure.i ListMulti(*g.RadListView)
  ProcedureReturn Bool(*g\Flags & (#PB_ListView_MultiSelect | #PB_ListView_ClickSelect))
EndProcedure

Procedure.d ListRowHeight(*g.RadListView, *t.RadTheme)
  ProcedureReturn Round(GadgetLineHeight(*g, *t) + 6, #PB_Round_Nearest)
EndProcedure

Procedure.d ListBorder(*g.RadGadget, *t.RadTheme)
  If *g\Flags & #RadGadget_BorderLess : ProcedureReturn 0 : EndIf
  ProcedureReturn MaxD(*t\Value[#RadValue_BorderWidth], 1)
EndProcedure

; Filas completas que caben
Procedure.i ListVisibleRows(*g.RadListView)
  Protected *t.RadTheme = ThemeOf(*g), h.d = GadgetHeight(*g\Gadget) - 2 * ListBorder(*g, *t) - 2
  ProcedureReturn MaxI(Round(h / ListRowHeight(*g, *t), #PB_Round_Down), 1)
EndProcedure

Procedure ListClampTop(*g.RadListView)
  *g\Top = ClampI(*g\Top, 0, MaxI(ListCount(*g) - ListVisibleRows(*g), 0))
EndProcedure

Procedure ListEnsureVisible(*g.RadListView, Item)
  Protected Rows = ListVisibleRows(*g)
  If Item < 0 : ProcedureReturn : EndIf
  If Item < *g\Top : *g\Top = Item : EndIf
  If Item >= *g\Top + Rows : *g\Top = Item - Rows + 1 : EndIf
  ListClampTop(*g)
EndProcedure

Procedure.i ListSelectedCount(*g.RadListView)
  Protected n
  ForEach *g\Items()
    If *g\Items()\Selected : n + 1 : EndIf
  Next
  ProcedureReturn n
EndProcedure

Procedure ListSelectNone(*g.RadListView)
  ForEach *g\Items()
    *g\Items()\Selected = #False
  Next
EndProcedure

Procedure ListSelectRange(*g.RadListView, a, b, State = #True)
  Protected i
  If a > b : Swap a, b : EndIf
  a = MaxI(a, 0) : b = MinI(b, ListCount(*g) - 1)
  For i = a To b
    If SelectElement(*g\Items(), i) : *g\Items()\Selected = State : EndIf
  Next
EndProcedure

Procedure ListSetSelected(*g.RadListView, Item, State)
  If SelectElement(*g\Items(), Item) : *g\Items()\Selected = State : EndIf
EndProcedure

Procedure.i ListIsSelected(*g.RadListView, Item)
  If ListValid(*g, Item) And SelectElement(*g\Items(), Item)
    ProcedureReturn *g\Items()\Selected
  EndIf
  ProcedureReturn #False
EndProcedure

; Elemento bajo el ratón (-1 si ninguno). Clamp = #True ajusta a los extremos.
Procedure.i ListItemAtMouse(*g.RadListView, Clamp = #False)
  Protected *t.RadTheme = ThemeOf(*g), y.d = CanvasMouseY(*g) - ListBorder(*g, *t) - 1
  Protected Item = *g\Top + Round(y / ListRowHeight(*g, *t), #PB_Round_Down), n = ListCount(*g)
  If Clamp
    ProcedureReturn ClampI(Item, 0, n - 1)
  EndIf
  If y < 0 Or Item >= n Or MouseInside(*g) = #False Or (*g\ScrollVisible And CanvasMouseX(*g) >= *g\Width - *g\ScrollW - ListBorder(*g, *t))
    ProcedureReturn -1
  EndIf
  ProcedureReturn Item
EndProcedure

;--- Barra de desplazamiento ---------------------------------------------------------

Procedure ListScrollNotify(*g.RadListView, State)
  *g\Top = State
  ListClampTop(*g)
  DrawOne(*g)
EndProcedure

; Coloca y ajusta la barra antes de cada dibujado
Procedure ListLayout(*g.RadListView)
  Protected *t.RadTheme = ThemeOf(*g), bw = Round(ListBorder(*g, *t), #PB_Round_Up)
  Protected Rows, n = ListCount(*g), Need, Inset
  Protected gx = GadgetX(*g\Gadget), gy = GadgetY(*g\Gadget), gw = GadgetWidth(*g\Gadget), gh = GadgetHeight(*g\Gadget)
  If *g\Scroll = 0 : ProcedureReturn : EndIf
  Rows = ListVisibleRows(*g)
  ListClampTop(*g)
  Need = Bool(n > Rows)
  *g\ScrollVisible = Need
  *g\Scroll\Minimum    = 0
  *g\Scroll\Maximum    = MaxI(n - 1, 0)
  *g\Scroll\PageLength = Rows
  *g\Scroll\State      = *g\Top
  Inset = BarInset(*g, *t, bw, gw, gh)
  If *g\PopupMode : Inset = 0 : EndIf
  PlaceGadget(*g\Scroll\Gadget, gx + gw - bw - *g\ScrollW, gy + bw + Inset, *g\ScrollW, gh - 2 * bw - 2 * Inset)
  If *g\Scroll\Hidden <> Bool(Need = #False Or *g\Hidden)
    *g\Scroll\Hidden = Bool(Need = #False Or *g\Hidden)
    HideGadget(*g\Scroll\Gadget, *g\Scroll\Hidden)
  EndIf
EndProcedure

;--- Dibujo -------------------------------------------------------------------------

Procedure ListViewDraw(*g.RadListView, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected bw.d = ListBorder(*g, *t), r.d = *t\Value[#RadValue_Radius], Border, Field, BorderWidth.d
  Protected RowH.d = ListRowHeight(*g, *t), x0.d, y0.d, x1.d, y1.d, y.d, Item, Fill, Color
  Protected PadX.d = *t\Value[#RadValue_PaddingX] * 0.6, tx.d, IconS.d, Selected, IconAlpha = 255, ha.d
  If *g\PopupMode : r = 0 : EndIf     ; desplegable: ventana rectangular (no hay transparencia)
  If *g\Disabled : AnimFade(*g, @*g\Fade, -1) : Else : AnimFade(*g, @*g\Fade, *g\HoverItem) : EndIf

  BorderWidth = bw
  If *g\Disabled : IconAlpha = 110 : EndIf
  DrawBackground(ParentBack(*g), Width, Height)
  If *g\Disabled
    Field  = *t\Color[#RadColor_ControlDisabled]
    Border = *t\Color[#RadColor_BorderDisabled]
  Else
    Field = *t\Color[#RadColor_Field]
    If *g\BackColor <> -1 : Field = *g\BackColor : EndIf
    If *g\Focused And *g\PopupMode = #False
      Border = *t\Color[#RadColor_FocusRing]
    ElseIf *g\Hover
      Border = *t\Color[#RadColor_BorderHover]
    Else
      Border = *t\Color[#RadColor_Border]
    EndIf
  EndIf
  If *g\Flags & #RadGadget_BorderLess
    DrawRoundBox(0, 0, Width, Height, 0, Field, Field, 0)      ; sin borde
  Else
    DrawRoundBox(0, 0, Width, Height, r, Field, Border, BorderWidth)
  EndIf

  x0 = bw + 1 : y0 = bw + 1
  x1 = Width - bw - 1
  If *g\ScrollVisible : x1 = Width - bw - *g\ScrollW - 1 : EndIf
  y1 = Height - bw - 1
  If x1 <= x0 Or y1 <= y0 : ProcedureReturn : EndIf

  If ShapePass()
    SaveVectorState()
    If (*g\Flags & #RadGadget_BorderLess) = 0 : ClipInnerRound(Width, Height, bw, r) : EndIf
    AddPathBox(x0, y0, x1 - x0, y1 - y0)
    ClipPath()
  ElseIf DrawPass = #Pass_Text
    ClipOutput(ToPixel(x0), ToPixel(y0), ToPixel(x1) - ToPixel(x0), ToPixel(y1) - ToPixel(y0))
  EndIf

  ApplyFont(*g, *t)
  IconS = MinD(16, RowH - 4)
  y = y0
  Item = *g\Top
  If SelectElement(*g\Items(), Item)
    Repeat
      If y >= y1 : Break : EndIf
      Selected = *g\Items()\Selected

      ; fondo de la fila
      If ShapePass()
        Fill = -1
        If Selected
          If (*g\Focused Or *g\PopupMode) And *g\Disabled = #False
            Fill = *t\Color[#RadColor_Accent]
          Else
            Fill = *t\Color[#RadColor_ControlPressed]
          EndIf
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
          PathRoundBox(x0 + 1, y + 1, x1 - x0 - 2, RowH - 2, MinD(r, 4))
          FillPath()
        EndIf
        ; elemento activo en selección múltiple
        If *g\Focused And Item = *g\Focus And ListMulti(*g) And *g\Disabled = #False
          VectorSourceColor(*t\Color[#RadColor_Text])
          PathRoundBox(x0 + 1.5, y + 1.5, x1 - x0 - 3, RowH - 3, MinD(r, 4))
          DashPath(1, 2)
        EndIf
      EndIf

      ; icono
      tx = x0 + PadX
      If *g\Items()\ImageID
        DrawImageFit(*g\Items()\ImageID, *g\Items()\ImageW, *g\Items()\ImageH, tx, y + (RowH - IconS) / 2, IconS, IconS, IconAlpha)
        tx = tx + IconS + 6
      EndIf

      ; texto
      If *g\Disabled
        Color = *t\Color[#RadColor_TextDisabled]
      ElseIf Selected And (*g\Focused Or *g\PopupMode)
        Color = *t\Color[#RadColor_AccentText]
      ElseIf ItemColorOf(*g\Items()\Front, *g\Items()\FrontTheme, *t) <> -1
        Color = ItemColorOf(*g\Items()\Front, *g\Items()\FrontTheme, *t)
      Else
        Color = GadgetTextColor(*g, *t)
      EndIf
      DrawTextBox(*g\Items()\Text$, tx, y, x1 - tx - PadX, RowH, #RadAlign_Left, Color)

      y = y + RowH
      Item + 1
    Until NextElement(*g\Items()) = 0
  EndIf

  If ShapePass()
    RestoreVectorState()
  ElseIf DrawPass = #Pass_Text
    UnclipOutput()
  EndIf
EndProcedure

;--- Selección --------------------------------------------------------------------

; Mueve el elemento activo (teclado). Devuelve #True si la selección cambió.
Procedure.i ListMoveFocus(*g.RadListView, Item, Shift, Ctrl)
  Protected n = ListCount(*g)
  If n = 0 : ProcedureReturn #False : EndIf
  Item = ClampI(Item, 0, n - 1)
  *g\Focus = Item
  If ListMulti(*g)
    If Shift
      ListSelectNone(*g)
      ListSelectRange(*g, *g\Anchor, Item)
    ElseIf Ctrl Or (*g\Flags & #PB_ListView_ClickSelect)
      ; solo mueve el cursor
      ListEnsureVisible(*g, Item)
      Redraw(*g)
      ProcedureReturn #False
    Else
      ListSelectNone(*g)
      ListSetSelected(*g, Item, #True)
      *g\Anchor = Item
    EndIf
  Else
    ListSelectNone(*g)
    ListSetSelected(*g, Item, #True)
    *g\Anchor = Item
  EndIf
  ListEnsureVisible(*g, Item)
  Redraw(*g)
  ProcedureReturn #True
EndProcedure

; Clic del ratón sobre Item
Procedure ListClick(*g.RadListView, Item, Shift, Ctrl, Drag)
  If *g\Flags & #PB_ListView_ClickSelect
    If Drag = #False
      ListSetSelected(*g, Item, Bool(ListIsSelected(*g, Item) = #False))
      *g\Anchor = Item
    EndIf
  ElseIf *g\Flags & #PB_ListView_MultiSelect
    If Shift Or Drag
      If Ctrl = #False : ListSelectNone(*g) : EndIf
      ListSelectRange(*g, *g\Anchor, Item)
    ElseIf Ctrl
      ListSetSelected(*g, Item, Bool(ListIsSelected(*g, Item) = #False))
      *g\Anchor = Item
    Else
      ListSelectNone(*g)
      ListSetSelected(*g, Item, #True)
      *g\Anchor = Item
    EndIf
  Else
    ListSelectNone(*g)
    ListSetSelected(*g, Item, #True)
    *g\Anchor = Item
  EndIf
  *g\Focus = Item
  ListEnsureVisible(*g, Item)
  Redraw(*g)
EndProcedure

; Busca el siguiente elemento que empieza por el carácter
Procedure.i ListFindChar(*g.RadListView, c$)
  Protected n = ListCount(*g), i, Item
  If n = 0 : ProcedureReturn -1 : EndIf
  c$ = LCase(c$)
  For i = 1 To n
    Item = (*g\Focus + i) % n
    If Item < 0 : Item + n : EndIf
    If SelectElement(*g\Items(), Item)
      If LCase(Left(*g\Items()\Text$, 1)) = c$
        ProcedureReturn Item
      EndIf
    EndIf
  Next
  ProcedureReturn -1
EndProcedure

;--- Eventos -----------------------------------------------------------------------

Procedure.i ListViewFilter(*g.RadListView, Type)
  Select Type
    Case #PB_EventType_LeftClick
      If *g\ClickValid : ProcedureReturn Type : EndIf
    Case #PB_EventType_LeftDoubleClick
      If *g\DoubleValid : ProcedureReturn Type : EndIf
    Case #PB_EventType_RightClick
      If ListItemAtMouse(*g) <> -1 : ProcedureReturn Type : EndIf
    Case #PB_EventType_Change
      ProcedureReturn Type
  EndSelect
  ProcedureReturn #RadEventType_Ignored
EndProcedure

Procedure ListViewEvent(*g.RadListView, Type)
  Protected Item, Mods, Shift, Ctrl, Key, Rows, Old, c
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
      *g\Hover = #False : *g\HoverItem = -1 : RedrawMain(*g)

    Case #PB_EventType_MouseMove
      If *g\PopupMode
        Item = ListItemAtMouse(*g)
        If Item <> -1 And Item <> *g\Focus
          ListClick(*g, Item, #False, #False, #False)
        EndIf
      ElseIf *g\Dragging
        Item = ListItemAtMouse(*g, #True)
        If CanvasMouseY(*g) < 0 And *g\Top > 0 : Item = *g\Top - 1 : EndIf
        If Item <> *g\Focus And Item >= 0
          ListClick(*g, Item, Shift, Ctrl, #True)
        EndIf
      Else
        Item = ListItemAtMouse(*g)
        If Item <> *g\HoverItem : *g\HoverItem = Item : RedrawMain(*g) : EndIf
      EndIf

    Case #PB_EventType_LeftButtonDown
      ; en un desplegable el foco se queda en el combo
      If *g\Focused = #False And *g\PopupMode = #False : SetActiveGadget(*g\Gadget) : EndIf
      Item = ListItemAtMouse(*g)
      *g\ClickValid = Bool(Item <> -1)
      If Item <> -1
        ListClick(*g, Item, Shift, Ctrl, #False)
        *g\Dragging = Bool((*g\Flags & #PB_ListView_ClickSelect) = 0)
      EndIf

    Case #PB_EventType_LeftButtonUp
      *g\Dragging = #False
      If *g\PopupMode And *g\Pick And *g\Owner
        Item = ListItemAtMouse(*g)
        If Item <> -1 : *g\Pick(*g\Owner, Item) : EndIf
      EndIf

    Case #PB_EventType_LeftDoubleClick
      *g\DoubleValid = Bool(ListItemAtMouse(*g) <> -1)

    Case #PB_EventType_MouseWheel
      *g\Top = *g\Top - GetGadgetAttribute(*g\Gadget, #PB_Canvas_WheelDelta) * WheelLines
      ListClampTop(*g)
      *g\HoverItem = ListItemAtMouse(*g)
      Redraw(*g)

    Case #PB_EventType_KeyDown
      Key  = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
      Rows = ListVisibleRows(*g)
      Item = -2
      Select Key
        Case #PB_Shortcut_Up       : Item = *g\Focus - 1
        Case #PB_Shortcut_Down     : Item = *g\Focus + 1
        Case #PB_Shortcut_PageUp   : Item = *g\Focus - Rows + 1
        Case #PB_Shortcut_PageDown : Item = *g\Focus + Rows - 1
        Case #PB_Shortcut_Home     : Item = 0
        Case #PB_Shortcut_End      : Item = ListCount(*g) - 1
        Case #PB_Shortcut_Space
          If ListMulti(*g) And ListValid(*g, *g\Focus)
            ListSetSelected(*g, *g\Focus, Bool(ListIsSelected(*g, *g\Focus) = #False))
            *g\Anchor = *g\Focus
            Redraw(*g)
            PostGadgetEvent(*g, #PB_EventType_Change)
          EndIf
        Case #PB_Shortcut_A
          If Ctrl And ListMulti(*g)
            ListSelectRange(*g, 0, ListCount(*g) - 1)
            Redraw(*g)
            PostGadgetEvent(*g, #PB_EventType_Change)
          EndIf
      EndSelect
      If Item <> -2
        If *g\Focus < 0 And Key = #PB_Shortcut_Down : Item = 0 : EndIf
        If ListMoveFocus(*g, Item, Shift, Ctrl)
          PostGadgetEvent(*g, #PB_EventType_Change)
        EndIf
      EndIf

    Case #PB_EventType_Input
      c = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Input)
      If c > 32 And Ctrl = #False
        Item = ListFindChar(*g, Chr(c))
        If Item <> -1
          If ListMoveFocus(*g, Item, #False, #False)
            PostGadgetEvent(*g, #PB_EventType_Change)
          EndIf
        EndIf
      EndIf
  EndSelect
EndProcedure

;--- Métodos ------------------------------------------------------------------------

; Imagen de un elemento: acepta ImageID o número de imagen
Procedure ListItemSetImage(*it.RadListItem, ImageID)
  Protected Num = -1
  *it\ImageID = 0 : *it\ImageW = 0 : *it\ImageH = 0
  If ImageID = 0 : ProcedureReturn : EndIf
  If IsImage(ImageID) : Num = ImageID : Else : Num = ImageNumberFromID(ImageID) : EndIf
  If Num <> -1
    *it\ImageID = ImageID(Num)
    *it\ImageW  = ImageWidth(Num)
    *it\ImageH  = ImageHeight(Num)
  Else
    *it\ImageID = ImageID
  EndIf
EndProcedure

Procedure.i ListViewAddItem(*g.RadListView, Position, Text$, ImageID, Flags)
  Protected n = ListCount(*g), Index
  If Position < 0 Or Position >= n
    LastElement(*g\Items())
    AddElement(*g\Items())
    Index = n
  Else
    SelectElement(*g\Items(), Position)
    InsertElement(*g\Items())
    Index = Position
    ; los índices guardados se desplazan
    If *g\Focus >= Position : *g\Focus = *g\Focus + 1 : EndIf
    If *g\Anchor >= Position : *g\Anchor = *g\Anchor + 1 : EndIf
  EndIf
  *g\Items()\Text$ = Text$
  *g\Items()\Front = -1 : *g\Items()\Back = -1
  ListItemSetImage(@*g\Items(), ImageID)
  ProcedureReturn Index
EndProcedure

Procedure ListViewRemoveItem(*g.RadListView, Item)
  If ListValid(*g, Item) And SelectElement(*g\Items(), Item)
    DeleteElement(*g\Items())
    If *g\Focus > Item Or *g\Focus >= ListCount(*g) : *g\Focus = *g\Focus - 1 : EndIf
    If *g\Anchor > Item : *g\Anchor = *g\Anchor - 1 : EndIf
    ListClampTop(*g)
  EndIf
EndProcedure

Procedure ListViewClearItems(*g.RadListView)
  ClearList(*g\Items())
  *g\Top = 0 : *g\Focus = -1 : *g\Anchor = 0 : *g\HoverItem = -1
EndProcedure

Procedure.i ListViewCountItems(*g.RadListView)
  ProcedureReturn ListCount(*g)
EndProcedure

Procedure ListViewSetItemText(*g.RadListView, Item, Text$, Column)
  If ListValid(*g, Item) And SelectElement(*g\Items(), Item)
    *g\Items()\Text$ = Text$
  EndIf
EndProcedure

Procedure.s ListViewGetItemText(*g.RadListView, Item, Column)
  If ListValid(*g, Item) And SelectElement(*g\Items(), Item)
    ProcedureReturn *g\Items()\Text$
  EndIf
  ProcedureReturn ""
EndProcedure

Procedure ListViewSetItemState(*g.RadListView, Item, State)
  If ListValid(*g, Item) = #False : ProcedureReturn : EndIf
  If ListMulti(*g) = #False And State
    ListSelectNone(*g)
    *g\Focus = Item
  EndIf
  ListSetSelected(*g, Item, Bool(State))
EndProcedure

Procedure.i ListViewGetItemState(*g.RadListView, Item)
  ProcedureReturn ListIsSelected(*g, Item)
EndProcedure

Procedure ListViewSetItemColor(*g.RadListView, Item, ColorType, Color, Column)
  If ListValid(*g, Item) And SelectElement(*g\Items(), Item)
    Select ColorType
      Case #PB_Gadget_FrontColor : *g\Items()\Front = Color : *g\Items()\FrontTheme = 0
      Case #PB_Gadget_BackColor  : *g\Items()\Back  = Color : *g\Items()\BackTheme  = 0
      Case #PB_Gadget_FrontColor | #RadItemColor_Theme : *g\Items()\FrontTheme = Color + 1 : *g\Items()\Front = -1
      Case #PB_Gadget_BackColor  | #RadItemColor_Theme : *g\Items()\BackTheme  = Color + 1 : *g\Items()\Back  = -1
    EndSelect
  EndIf
EndProcedure

Procedure.i ListViewGetItemColor(*g.RadListView, Item, ColorType, Column)
  If ListValid(*g, Item) And SelectElement(*g\Items(), Item)
    Select ColorType
      Case #PB_Gadget_FrontColor : ProcedureReturn ItemColorOf(*g\Items()\Front, *g\Items()\FrontTheme, ThemeOf(*g))
      Case #PB_Gadget_BackColor  : ProcedureReturn ItemColorOf(*g\Items()\Back, *g\Items()\BackTheme, ThemeOf(*g))
      Case #PB_Gadget_FrontColor | #RadItemColor_Theme : ProcedureReturn *g\Items()\FrontTheme - 1
      Case #PB_Gadget_BackColor  | #RadItemColor_Theme : ProcedureReturn *g\Items()\BackTheme - 1
    EndSelect
  EndIf
  ProcedureReturn -1
EndProcedure

Procedure ListViewSetItemImage(*g.RadListView, Item, ImageID)
  If ListValid(*g, Item) And SelectElement(*g\Items(), Item)
    ListItemSetImage(@*g\Items(), ImageID)
  EndIf
EndProcedure

Procedure ListViewSetItemData(*g.RadListView, Item, Value)
  If ListValid(*g, Item) And SelectElement(*g\Items(), Item)
    *g\Items()\Data = Value
  EndIf
EndProcedure

Procedure.i ListViewGetItemData(*g.RadListView, Item)
  If ListValid(*g, Item) And SelectElement(*g\Items(), Item)
    ProcedureReturn *g\Items()\Data
  EndIf
  ProcedureReturn 0
EndProcedure

Procedure ListViewSetState(*g.RadListView, State)
  ListSelectNone(*g)
  If ListValid(*g, State)
    ListSetSelected(*g, State, #True)
    *g\Focus  = State
    *g\Anchor = State
    ListEnsureVisible(*g, State)
  Else
    *g\Focus = -1
  EndIf
EndProcedure

Procedure.i ListViewGetState(*g.RadListView)
  Protected i
  If ListIsSelected(*g, *g\Focus) : ProcedureReturn *g\Focus : EndIf
  ForEach *g\Items()
    If *g\Items()\Selected : ProcedureReturn i : EndIf
    i + 1
  Next
  ProcedureReturn -1
EndProcedure

Procedure.s ListViewGetText(*g.RadListView)
  ProcedureReturn ListViewGetItemText(*g, ListViewGetState(*g), 0)
EndProcedure

Procedure.i RadListViewGadget(Gadget, x, y, Width, Height, Flags = 0)
  Protected *g.RadListView = AllocateStructure(RadListView), Result, Sb
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type         = #RadType_ListView
  *g\DoubleAware = #True
  *g\Flags        = Flags
  *g\Focusable    = #True
  *g\Focus        = -1
  *g\HoverItem    = -1
  *g\Draw         = @ListViewDraw()
  *g\Animated     = #True
  *g\AnimOwn     = #True
  *g\OnEvent      = @ListViewEvent()
  *g\Layout       = @ListLayout()
  *g\Filter       = @ListViewFilter()
  *g\SetState     = @ListViewSetState()
  *g\GetState     = @ListViewGetState()
  *g\GetText      = @ListViewGetText()
  *g\AddItem      = @ListViewAddItem()
  *g\RemoveItem   = @ListViewRemoveItem()
  *g\ClearItems   = @ListViewClearItems()
  *g\CountItems   = @ListViewCountItems()
  *g\SetItemText  = @ListViewSetItemText()
  *g\GetItemText  = @ListViewGetItemText()
  *g\SetItemState = @ListViewSetItemState()
  *g\GetItemState = @ListViewGetItemState()
  *g\SetItemData  = @ListViewSetItemData()
  *g\SetItemColor = @ListViewSetItemColor()
  *g\GetItemColor = @ListViewGetItemColor()
  *g\SetItemImage = @ListViewSetItemImage()
  *g\GetItemData  = @ListViewGetItemData()
  Result = CreateRad(*g, Gadget, x, y, Width, Height)
  If Result
    ; barra de desplazamiento interna (parte del gadget)
    *g\ScrollW = 14
    Sb = RadScrollBarGadget(#PB_Any, x, y, *g\ScrollW, Height, 0, 0, 1, #PB_ScrollBar_Vertical)
    *g\Scroll = GetRad(Sb)
    If *g\Scroll
      *g\Scroll\Notify = @ListScrollNotify()
      AttachPart(*g, *g\Scroll)
    EndIf
    Redraw(*g)
  EndIf
  ProcedureReturn Result
EndProcedure
