;==============================================================================
; Radget - RadListIconGadget (modo informe)
;------------------------------------------------------------------------------
; RadListIconGadget(#Gadget, x, y, Ancho, Alto, Título$, AnchoTítulo [, Flags])
;   #PB_ListIcon_CheckBoxes          casilla en la primera columna
;   #PB_ListIcon_ThreeState          casillas de tres estados (con CheckBoxes)
;   #PB_ListIcon_MultiSelect         selección múltiple
;   #PB_ListIcon_FullRowSelect       la selección ocupa toda la fila
;   #PB_ListIcon_GridLines           líneas de rejilla
;   #PB_ListIcon_AlwaysShowSelection (la selección se ve siempre en Radget)
;   #PB_ListIcon_HeaderDragDrop      (se acepta; pendiente)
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
EndStructure

Structure RadIconColumn
  Title$
  Width.i
  Sort.i              ; #RadSort_*
EndStructure

Structure RadListIcon Extends RadGadget
  List Items.RadIconItem()
  List Columns.RadIconColumn()
  Top.i
  Focus.i
  Anchor.i
  HoverItem.i
  HoverCol.i          ; columna de la cabecera bajo el ratón
  PressCol.i          ; columna de la cabecera pulsada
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
EndStructure

#IconMinColumn = 20

;--- Geometría -----------------------------------------------------------------

Procedure.d IconRowHeight(*g.RadListIcon, *t.RadTheme)
  ProcedureReturn Round(GadgetLineHeight(*g, *t) + 6, #PB_Round_Nearest)
EndProcedure

Procedure.d IconHeaderHeight(*g.RadListIcon, *t.RadTheme)
  ProcedureReturn IconRowHeight(*g, *t) + 2
EndProcedure

Procedure.d IconBorder(*t.RadTheme)
  ProcedureReturn MaxD(*t\Value[#RadValue_BorderWidth], 1)
EndProcedure

Procedure.i IconTotalWidth(*g.RadListIcon)
  Protected w
  ForEach *g\Columns()
    w = w + *g\Columns()\Width
  Next
  ProcedureReturn w
EndProcedure

Procedure.i IconColumnCount(*g.RadListIcon)
  ProcedureReturn ListSize(*g\Columns())
EndProcedure

; Ancho y alto útiles (sin bordes ni barras) a partir del tamaño del gadget
Procedure IconInner(*g.RadListIcon, *W.Double, *H.Double)
  Protected *t.RadTheme = ThemeOf(*g), bw.d = IconBorder(*t)
  *W\d = GadgetWidth(*g\Gadget) - 2 * bw - 2
  *H\d = GadgetHeight(*g\Gadget) - 2 * bw - 2 - IconHeaderHeight(*g, *t)
  If *g\VVisible : *W\d = *W\d - *g\ScrollW : EndIf
  If *g\HVisible : *H\d = *H\d - *g\ScrollW : EndIf
EndProcedure

Procedure.i IconVisibleRows(*g.RadListIcon)
  Protected W.d, H.d, *t.RadTheme = ThemeOf(*g)
  IconInner(*g, @W, @H)
  ProcedureReturn MaxI(Round(H / IconRowHeight(*g, *t), #PB_Round_Down), 1)
EndProcedure

Procedure IconClamp(*g.RadListIcon)
  Protected W.d, H.d
  IconInner(*g, @W, @H)
  *g\Top     = ClampI(*g\Top, 0, MaxI(ListSize(*g\Items()) - IconVisibleRows(*g), 0))
  *g\ScrollX = ClampI(*g\ScrollX, 0, MaxI(IconTotalWidth(*g) - Round(W, #PB_Round_Down), 0))
EndProcedure

Procedure IconEnsureVisible(*g.RadListIcon, Item)
  Protected Rows = IconVisibleRows(*g)
  If Item < 0 : ProcedureReturn : EndIf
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

;--- Barras de desplazamiento -------------------------------------------------------

Procedure IconVNotify(*g.RadListIcon, State)
  *g\Top = State : IconClamp(*g) : DrawOne(*g)
EndProcedure

Procedure IconHNotify(*g.RadListIcon, State)
  *g\ScrollX = State : IconClamp(*g) : DrawOne(*g)
EndProcedure

Procedure IconSetBarHidden(*s.RadScrollBar, Hidden)
  If *s And *s\Hidden <> Hidden
    *s\Hidden = Hidden
    HideGadget(*s\Gadget, Hidden)
  EndIf
EndProcedure

Procedure IconLayout(*g.RadListIcon)
  Protected *t.RadTheme = ThemeOf(*g), bw = Round(IconBorder(*t), #PB_Round_Up)
  Protected gx = GadgetX(*g\Gadget), gy = GadgetY(*g\Gadget), gw = GadgetWidth(*g\Gadget), gh = GadgetHeight(*g\Gadget)
  Protected n = ListSize(*g\Items()), Total = IconTotalWidth(*g), RowH.d = IconRowHeight(*g, *t)
  Protected HeadH.d = IconHeaderHeight(*g, *t), AvailW.d, AvailH.d, Rows, W.d, H.d, HB, VB
  If *g\VScroll = 0 Or *g\HScroll = 0 : ProcedureReturn : EndIf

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
  PlaceGadget(*g\VScroll\Gadget, gx + gw - bw - *g\ScrollW, gy + bw + Round(HeadH, #PB_Round_Up) + 1, *g\ScrollW, gh - 2 * bw - Round(HeadH, #PB_Round_Up) - 1 - HB)
  IconSetBarHidden(*g\VScroll, Bool(*g\VVisible = #False Or *g\Hidden))

  *g\HScroll\Minimum = 0 : *g\HScroll\Maximum = MaxI(Total - 1, 0)
  *g\HScroll\PageLength = MaxI(Round(W, #PB_Round_Down), 1) : *g\HScroll\State = *g\ScrollX
  PlaceGadget(*g\HScroll\Gadget, gx + bw, gy + gh - bw - *g\ScrollW, gw - 2 * bw - VB, *g\ScrollW)
  IconSetBarHidden(*g\HScroll, Bool(*g\HVisible = #False Or *g\Hidden))
EndProcedure

;--- Dibujo -------------------------------------------------------------------------

Procedure IconClipBegin(x0.d, y0.d, x1.d, y1.d)
  If ShapePass()
    SaveVectorState()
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

Procedure ListIconDraw(*g.RadListIcon, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g), IconAlpha = 255
  Protected bw.d = IconBorder(*t), r.d = *t\Value[#RadValue_Radius], Field, Border
  Protected RowH.d = IconRowHeight(*g, *t), HeadH.d = IconHeaderHeight(*g, *t)
  Protected x0.d, y0.d, x1.d, y1.d, ry0.d, cx.d, cw.d, y.d, tx.d, Pad.d = 6
  Protected Item, c, Selected, Fill, Color, TextColor, Active, Full, cs.d, IconS.d, Total
  Protected Text$, Grid = Bool(*g\Flags & #PB_ListIcon_GridLines), Checks = Bool(*g\Flags & #PB_ListIcon_CheckBoxes)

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
  DrawRoundBox(0, 0, Width, Height, r, Field, Border, bw)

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
  IconClipBegin(x0, y0, Width - bw - 1, ry0)
  If ShapePass()
    VectorSourceColor(*t\Color[#RadColor_Control])
    AddPathBox(x0, y0, Width - bw - 1 - x0, HeadH)
    FillPath()
    VectorSourceColor(*t\Color[#RadColor_Border])
    MovePathCursor(x0, Snap(ry0) - 0.5) : AddPathLine(Width - bw - 1, Snap(ry0) - 0.5)
    StrokePath(1)
  EndIf
  cx = x0 - *g\ScrollX
  c = 0
  ForEach *g\Columns()
    cw = *g\Columns()\Width
    If ShapePass()
      If (c = *g\HoverCol Or c = *g\PressCol) And *g\Disabled = #False And *g\ResizeCol = -1
        If c = *g\PressCol
          VectorSourceColor(*t\Color[#RadColor_ControlPressed])
        Else
          VectorSourceColor(*t\Color[#RadColor_ControlHover])
        EndIf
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
    c + 1
  Next
  IconClipEnd()

  ;--- filas
  IconClipBegin(x0, ry0, x1, y1)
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
        ElseIf Item = *g\HoverItem And *g\Disabled = #False
          Fill = *t\Color[#RadColor_ControlHover]
        ElseIf *g\Items()\Back <> -1
          Fill = *g\Items()\Back
          If *g\Disabled : Fill = MixColors(Fill, Field, 25) : EndIf   ; atenuado
        EndIf
        If Fill <> -1
          VectorSourceColor(Fill)
          If Full Or IconColumnCount(*g) = 0 Or (Selected = #False And Item <> *g\HoverItem)
            AddPathBox(x0, y, MaxD(Total - *g\ScrollX, x1 - x0), RowH)
          Else
            FirstElement(*g\Columns())
            AddPathBox(x0 - *g\ScrollX, y, *g\Columns()\Width, RowH)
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
      c = 0
      ForEach *g\Columns()
        cw = *g\Columns()\Width
        If cx + cw > x0 And cx < x1
          tx = cx + Pad
          If c = 0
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
          If *g\Items()\Front <> -1 And *g\Disabled = #False : Color = *g\Items()\Front : EndIf
          If Selected And Active And (Full Or c = 0) : Color = *t\Color[#RadColor_AccentText] : EndIf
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
        c + 1
      Next

      y = y + RowH
      Item + 1
    Until NextElement(*g\Items()) = 0
  EndIf
  IconClipEnd()
EndProcedure

;--- Pruebas de posición ---------------------------------------------------------------

; Columna bajo la X del ratón (-1 si ninguna)
Procedure.i IconColumnAt(*g.RadListIcon, x.d)
  Protected *t.RadTheme = ThemeOf(*g), cx.d = IconBorder(*t) + 1 - *g\ScrollX, c
  ForEach *g\Columns()
    If x >= cx And x < cx + *g\Columns()\Width : ProcedureReturn c : EndIf
    cx = cx + *g\Columns()\Width
    c + 1
  Next
  ProcedureReturn -1
EndProcedure

; Columna cuyo borde derecho está bajo el ratón (para redimensionar)
Procedure.i IconResizeAt(*g.RadListIcon, x.d)
  Protected *t.RadTheme = ThemeOf(*g), cx.d = IconBorder(*t) + 1 - *g\ScrollX, c
  ForEach *g\Columns()
    cx = cx + *g\Columns()\Width
    If Abs(x - cx) <= 4 : ProcedureReturn c : EndIf
    c + 1
  Next
  ProcedureReturn -1
EndProcedure

Procedure.i IconInHeader(*g.RadListIcon)
  Protected *t.RadTheme = ThemeOf(*g), y.d = CanvasMouseY(*g) - IconBorder(*t) - 1
  ProcedureReturn Bool(MouseInside(*g) And y >= 0 And y < IconHeaderHeight(*g, *t))
EndProcedure

Procedure.i IconItemAtMouse(*g.RadListIcon, Clamp = #False)
  Protected *t.RadTheme = ThemeOf(*g), y.d = CanvasMouseY(*g) - IconBorder(*t) - 1 - IconHeaderHeight(*g, *t)
  Protected Item = *g\Top + Round(y / IconRowHeight(*g, *t), #PB_Round_Down), n = ListSize(*g\Items())
  If Clamp : ProcedureReturn ClampI(Item, 0, n - 1) : EndIf
  If y < 0 Or Item >= n Or MouseInside(*g) = #False : ProcedureReturn -1 : EndIf
  If *g\VVisible And CanvasMouseX(*g) >= *g\Width - IconBorder(*t) - *g\ScrollW : ProcedureReturn -1 : EndIf
  If *g\HVisible And CanvasMouseY(*g) >= *g\Height - IconBorder(*t) - *g\ScrollW : ProcedureReturn -1 : EndIf
  ProcedureReturn Item
EndProcedure

; ¿Está el ratón sobre la casilla del elemento?
Procedure.i IconOnCheckBox(*g.RadListIcon)
  Protected *t.RadTheme = ThemeOf(*g), x.d, cs.d
  If (*g\Flags & #PB_ListIcon_CheckBoxes) = 0 : ProcedureReturn #False : EndIf
  cs = IconCheckSize(*g, *t, IconRowHeight(*g, *t))
  x = CanvasMouseX(*g) - (IconBorder(*t) + 1 - *g\ScrollX + 6)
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
      Case #PB_EventType_Change, #RadEventType_ColumnClick : ProcedureReturn Type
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
  Protected Item, Mods, Shift, Ctrl, Key, Rows, c, x.d, w
  Mods  = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Modifiers)
  Shift = Bool(Mods & #PB_Canvas_Shift)
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    Ctrl = Bool(Mods & #PB_Canvas_Command)
  CompilerElse
    Ctrl = Bool(Mods & #PB_Canvas_Control)
  CompilerEndIf

  Select Type
    Case #PB_EventType_MouseEnter
      *g\Hover = #True : Redraw(*g)

    Case #PB_EventType_MouseLeave
      *g\Hover = #False : *g\HoverItem = -1 : *g\HoverCol = -1
      IconSetCursor(*g, 0)
      Redraw(*g)

    Case #PB_EventType_MouseMove
      x = CanvasMouseX(*g)
      If *g\ResizeCol <> -1
        If SelectElement(*g\Columns(), *g\ResizeCol)
          w = MaxI(#IconMinColumn, *g\ResizeStartW + Round(x - *g\ResizeStartX, #PB_Round_Nearest))
          If w <> *g\Columns()\Width : *g\Columns()\Width = w : Redraw(*g) : EndIf
        EndIf
      ElseIf *g\Dragging
        Item = IconItemAtMouse(*g, #True)
        If Item <> *g\Focus And Item >= 0 : IconClick(*g, Item, Shift, Ctrl, #True) : EndIf
      ElseIf IconInHeader(*g)
        IconSetCursor(*g, Bool(IconResizeAt(*g, x) <> -1))
        c = IconColumnAt(*g, x)
        If c <> *g\HoverCol Or *g\HoverItem <> -1 : *g\HoverCol = c : *g\HoverItem = -1 : Redraw(*g) : EndIf
      Else
        IconSetCursor(*g, 0)
        Item = IconItemAtMouse(*g)
        If Item <> *g\HoverItem Or *g\HoverCol <> -1 : *g\HoverItem = Item : *g\HoverCol = -1 : Redraw(*g) : EndIf
      EndIf

    Case #PB_EventType_LeftButtonDown
      If *g\Focused = #False : SetActiveGadget(*g\Gadget) : EndIf
      *g\ClickValid = #False
      x = CanvasMouseX(*g)
      If IconInHeader(*g)
        c = IconResizeAt(*g, x)
        If c <> -1 And SelectElement(*g\Columns(), c)
          *g\ResizeCol = c : *g\ResizeStartX = x : *g\ResizeStartW = *g\Columns()\Width
        Else
          *g\PressCol = IconColumnAt(*g, x)
        EndIf
        Redraw(*g)
      Else
        Item = IconItemAtMouse(*g)
        If Item <> -1
          *g\ClickValid = #True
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

    Case #PB_EventType_MouseWheel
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
      Item = -2
      Select Key
        Case #PB_Shortcut_Up       : Item = *g\Focus - 1
        Case #PB_Shortcut_Down     : Item = *g\Focus + 1
        Case #PB_Shortcut_PageUp   : Item = *g\Focus - Rows + 1
        Case #PB_Shortcut_PageDown : Item = *g\Focus + Rows - 1
        Case #PB_Shortcut_Home     : Item = 0
        Case #PB_Shortcut_End      : Item = ListSize(*g\Items()) - 1
        Case #PB_Shortcut_Left
          *g\ScrollX = *g\ScrollX - 40 : IconClamp(*g) : Redraw(*g)
        Case #PB_Shortcut_Right
          *g\ScrollX = *g\ScrollX + 40 : IconClamp(*g) : Redraw(*g)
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
  If IconValid(*g, Item) And SelectElement(*g\Items(), Item)
    DeleteElement(*g\Items())
    If *g\Focus > Item Or *g\Focus >= ListSize(*g\Items()) : *g\Focus = *g\Focus - 1 : EndIf
    If *g\Anchor > Item : *g\Anchor = *g\Anchor - 1 : EndIf
    IconClamp(*g)
  EndIf
EndProcedure

Procedure ListIconClearItems(*g.RadListIcon)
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
      Case #PB_Gadget_FrontColor : *g\Items()\Front = Color
      Case #PB_Gadget_BackColor  : *g\Items()\Back  = Color
    EndSelect
  EndIf
EndProcedure

Procedure.i ListIconGetItemColor(*g.RadListIcon, Item, ColorType, Column)
  If IconValid(*g, Item) And SelectElement(*g\Items(), Item)
    Select ColorType
      Case #PB_Gadget_FrontColor : ProcedureReturn *g\Items()\Front
      Case #PB_Gadget_BackColor  : ProcedureReturn *g\Items()\Back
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
  If Attribute = #PB_ListIcon_ColumnWidth And Column >= 0 And Column < IconColumnCount(*g)
    If SelectElement(*g\Columns(), Column) : *g\Columns()\Width = MaxI(Value, 0) : EndIf
  EndIf
EndProcedure

Procedure.i ListIconGetItemAttribute(*g.RadListIcon, Item, Attribute, Column)
  If Attribute = #PB_ListIcon_ColumnWidth And Column >= 0 And Column < IconColumnCount(*g)
    If SelectElement(*g\Columns(), Column) : ProcedureReturn *g\Columns()\Width : EndIf
  EndIf
  ProcedureReturn 0
EndProcedure

Procedure.i ListIconGetAttribute(*g.RadListIcon, Attribute)
  If Attribute = #PB_ListIcon_ColumnCount : ProcedureReturn IconColumnCount(*g) : EndIf
  ProcedureReturn 0
EndProcedure

Procedure.i ListIconAddColumn(*g.RadListIcon, Position, Title$, Width)
  Protected n = IconColumnCount(*g), i, Count
  If Position < 0 Or Position > n : Position = n : EndIf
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
  Protected n = IconColumnCount(*g), i
  If Column < 0 Or Column >= n : ProcedureReturn : EndIf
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

Procedure.i RadListIconGadget(Gadget, x, y, Width, Height, Title$, TitleWidth, Flags = 0)
  Protected *g.RadListIcon = AllocateStructure(RadListIcon), Result, Sb
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type          = #RadType_ListIcon
  *g\Flags         = Flags
  *g\Focusable     = #True
  *g\Focus         = -1
  *g\HoverItem     = -1
  *g\HoverCol      = -1
  *g\PressCol      = -1
  *g\ResizeCol     = -1
  *g\ClickedColumn = -1
  *g\ScrollW       = 14
  AddElement(*g\Columns())
  *g\Columns()\Title$ = Title$
  *g\Columns()\Width  = TitleWidth
  *g\Draw             = @ListIconDraw()
  *g\OnEvent          = @ListIconEvent()
  *g\Layout           = @IconLayout()
  *g\Filter           = @ListIconFilter()
  *g\SetState         = @ListIconSetState()
  *g\GetState         = @ListIconGetState()
  *g\GetAttribute     = @ListIconGetAttribute()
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
    Redraw(*g)
  EndIf
  ProcedureReturn Result
EndProcedure
