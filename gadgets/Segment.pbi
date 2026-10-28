;==============================================================================
; Radget - RadSegmentGadget (nuevo: botones agrupados)
;------------------------------------------------------------------------------
; RadSegmentGadget(#Gadget, x, y, Ancho, Alto [, Flags])
;   Una fila de botones de los que solo uno está elegido (como un grupo de
;   OptionGadget con forma de botón): "Mundo | Local", herramientas, pestañas
;   sueltas...
;   #RadSegment_Fit     ancho de cada botón según su contenido (por defecto, iguales)
;   #RadSegment_Subtle  el elegido se marca con un tono suave (por defecto, acento)
;   #RadSegment_Tint    colorea los iconos con el color del texto (#RadIcon_Tint)
; Elementos: AddGadgetItem(#G, Posición, Texto$ [, ImageID]) (texto "" = solo
;   icono), Remove/ClearGadgetItems, CountGadgetItems, Set/GetGadgetItemText,
;   SetGadgetItemImage, Set/GetGadgetItemData.
; Estado: Get/SetGadgetState = elemento elegido (-1 = ninguno).
; GetGadgetText: texto del elegido.
; Teclado: Izquierda/Derecha, Inicio/Fin.
; Eventos: #PB_EventType_Change al elegir con el ratón o el teclado.
;==============================================================================

Structure RadSegItem
  Text$
  Icon.RadIcon
  Data.i
  X.d                 ; posición y ancho del último dibujado
  W.d
EndStructure

Structure RadSegment Extends RadGadget
  List Items.RadSegItem()
  HoverItem.i
  PressItem.i
  Slide.RadSlide      ; el elegido se desliza al cambiar
  Fade.RadFade        ; resaltado del botón bajo el ratón
EndStructure

Procedure.i SegCount(*g.RadSegment)
  ProcedureReturn ListSize(*g\Items())
EndProcedure

Procedure SegmentDraw(*g.RadSegment, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected bw.d = *t\Value[#RadValue_BorderWidth], r.d = *t\Value[#RadValue_Radius], BorderWidth.d
  Protected Field, Border, Fill, Color, Text, i, n = SegCount(*g), x.d, w.d, Total.d, k.d, In.d = 2
  Protected s.d, tw.d, cx.d, Gap.d, PadX.d = *t\Value[#RadValue_PaddingX] * 0.8, ri.d
  Protected Hot, SelFill, a.d, o.d

  DrawBackground(ParentBack(*g), Width, Height)
  BorderWidth = bw
  If *g\Disabled
    Field = *t\Color[#RadColor_ControlDisabled] : Border = *t\Color[#RadColor_BorderDisabled]
    Text  = *t\Color[#RadColor_TextDisabled]
  Else
    Field = *t\Color[#RadColor_Field]
    If *g\BackColor <> -1 : Field = *g\BackColor : EndIf
    Text = GadgetTextColor(*g, *t)
    If *g\Focused
      Border = *t\Color[#RadColor_FocusRing] : BorderWidth = *t\Value[#RadValue_FocusWidth]
    ElseIf *g\Hover
      Border = *t\Color[#RadColor_BorderHover]
    Else
      Border = *t\Color[#RadColor_Border]
    EndIf
  EndIf
  DrawRoundBox(0, 0, Width, Height, r, Field, Border, BorderWidth)
  If n = 0 : ProcedureReturn : EndIf

  ApplyFont(*g, *t)
  ; anchos
  ForEach *g\Items()
    s = IconSize(*g, @*g\Items()\Icon, *t)
    If *g\Flags & #RadSegment_Fit
      w = TextW(*g\Items()\Text$) + 2 * PadX
      If s > 0 : w = w + s : If *g\Items()\Text$ <> "" : w = w + 6 : EndIf : EndIf
    Else
      w = 1
    EndIf
    *g\Items()\W = w
    Total = Total + w
  Next
  k = (Width - 2 * In) / Total
  x = In
  ForEach *g\Items()
    *g\Items()\X = x
    *g\Items()\W = *g\Items()\W * k
    x = x + *g\Items()\W
  Next

  ri = MaxD(r - In, 0)
  ; elegido (deslizante) y resaltado bajo el ratón (se desvanece)
  If *g\State >= 0 And *g\State < n
    SelectElement(*g\Items(), *g\State)
    AnimSlide(*g, @*g\Slide, *g\State, *g\Items()\X, *g\Items()\W)
  Else
    AnimSlide(*g, @*g\Slide, -1, 0, 0)
  EndIf
  Hot = *g\HoverItem
  If Hot = -1 : Hot = *g\PressItem : EndIf
  If *g\Disabled : Hot = -1 : EndIf
  AnimFade(*g, @*g\Fade, Hot)

  If *g\Disabled
    SelFill = *t\Color[#RadColor_BorderDisabled]
  ElseIf *g\Flags & #RadSegment_Subtle
    SelFill = MixColors(*t\Color[#RadColor_Text], Field, 16)
  Else
    SelFill = *t\Color[#RadColor_Accent]
  EndIf

  If ShapePass()
    i = 0
    ForEach *g\Items()
      x = *g\Items()\X : w = *g\Items()\W
      ; resaltado del ratón
      a = AnimFadeOf(@*g\Fade, i)
      If a > 0.01 And i <> *g\State
        VectorSourceColor(FadeColor(MixColors(*t\Color[#RadColor_Text], Field, 7), a))
        PathRoundBox(x, In, w, Height - 2 * In, ri)
        FillPath()
      EndIf
      ; separador entre botones no elegidos
      If i > 0 And i <> *g\State And i - 1 <> *g\State
        VectorSourceColor(MixColors(Border, Field, 50))
        MovePathCursor(Snap(x) + 0.5, Height * 0.28) : AddPathLine(Snap(x) + 0.5, Height * 0.72)
        StrokePath(1)
      EndIf
      i + 1
    Next
    ; botón elegido
    If *g\Slide\Key <> -1 And *g\Slide\CurW > 0
      VectorSourceColor(SelFill)
      PathRoundBox(*g\Slide\CurX, In, *g\Slide\CurW, Height - 2 * In, ri)
      FillPath()
    EndIf
  EndIf

  i = 0
  ForEach *g\Items()
    x = *g\Items()\X : w = *g\Items()\W
    ; contenido: icono + texto, centrados. Su color sigue al botón elegido
    ; según cuánto lo cubre mientras se desliza.
    Color = Text
    If (*g\Flags & #RadSegment_Subtle) = 0 And *g\Disabled = #False And *g\Slide\Key <> -1 And w > 0
      o = (MinD(x + w, *g\Slide\CurX + *g\Slide\CurW) - MaxD(x, *g\Slide\CurX)) / w
      Color = ColorLerp(Text, *t\Color[#RadColor_AccentText], ClampD(o, 0, 1))
    EndIf
    s = IconSize(*g, @*g\Items()\Icon, *t)
    Gap = 0
    If s > 0 And *g\Items()\Text$ <> "" : Gap = 6 : EndIf
    tw = MinD(TextW(*g\Items()\Text$), MaxD(w - 8 - s - Gap, 0))
    cx = x + (w - (s + Gap + tw)) / 2
    If s > 0 : DrawIcon(@*g\Items()\Icon, cx, (Height - s) / 2, s, Color, *g\Disabled) : EndIf
    DrawTextBox(*g\Items()\Text$, cx + s + Gap, 0, tw + 1, Height, #RadAlign_Left, Color)
    i + 1
  Next
EndProcedure

Procedure.i SegmentAtMouse(*g.RadSegment)
  Protected mx.d = CanvasMouseX(*g), i
  If MouseInside(*g) = #False : ProcedureReturn -1 : EndIf
  ForEach *g\Items()
    If mx >= *g\Items()\X And mx < *g\Items()\X + *g\Items()\W : ProcedureReturn i : EndIf
    i + 1
  Next
  ProcedureReturn -1
EndProcedure

Procedure SegmentSelect(*g.RadSegment, Item, Notify)
  If Item < 0 Or Item >= SegCount(*g) Or Item = *g\State : ProcedureReturn : EndIf
  *g\State = Item
  Redraw(*g)
  If Notify : PostGadgetEvent(*g, #PB_EventType_Change) : EndIf
EndProcedure

Procedure.i SegmentFilter(*g.RadSegment, Type)
  If IsRadPosted() And Type = #PB_EventType_Change : ProcedureReturn Type : EndIf
  ProcedureReturn #RadEventType_Ignored
EndProcedure

Procedure SegmentEvent(*g.RadSegment, Type)
  Protected Item
  Select Type
    Case #PB_EventType_MouseEnter
      *g\Hover = #True : Redraw(*g)
    Case #PB_EventType_MouseLeave
      *g\Hover = #False : *g\HoverItem = -1 : Redraw(*g)
    Case #PB_EventType_MouseMove
      Item = SegmentAtMouse(*g)
      If Item <> *g\HoverItem : *g\HoverItem = Item : Redraw(*g) : EndIf
    Case #PB_EventType_LeftButtonDown
      If *g\Focused = #False : SetActiveGadget(*g\Gadget) : EndIf
      *g\PressItem = SegmentAtMouse(*g)
      Redraw(*g)
    Case #PB_EventType_LeftButtonUp
      Item = SegmentAtMouse(*g)
      If Item <> -1 And Item = *g\PressItem : SegmentSelect(*g, Item, #True) : EndIf
      *g\PressItem = -1
      Redraw(*g)
    Case #PB_EventType_KeyDown
      Select GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
        Case #PB_Shortcut_Left  : SegmentSelect(*g, MaxI(*g\State - 1, 0), #True)
        Case #PB_Shortcut_Right : SegmentSelect(*g, *g\State + 1, #True)
        Case #PB_Shortcut_Home  : SegmentSelect(*g, 0, #True)
        Case #PB_Shortcut_End   : SegmentSelect(*g, SegCount(*g) - 1, #True)
      EndSelect
  EndSelect
EndProcedure

;--- Métodos ---------------------------------------------------------------------

Procedure.i SegmentAddItem(*g.RadSegment, Position, Text$, ImageID, Flags)
  Protected n = SegCount(*g), Index, IconFlags
  If Position < 0 Or Position >= n
    LastElement(*g\Items()) : AddElement(*g\Items()) : Index = n
  Else
    SelectElement(*g\Items(), Position) : InsertElement(*g\Items()) : Index = Position
    If *g\State >= Position : *g\State = *g\State + 1 : EndIf
  EndIf
  *g\Items()\Text$ = Text$
  If *g\Flags & #RadSegment_Tint : IconFlags = #RadIcon_Tint : EndIf
  If ImageID : IconSet(@*g\Items()\Icon, ImageID, IconFlags, 0) : EndIf
  ProcedureReturn Index
EndProcedure

Procedure SegmentFreeIcon(*it.RadSegItem)
  If *it\Icon\TintImg And IsImage(*it\Icon\TintImg) : FreeImage(*it\Icon\TintImg) : EndIf
EndProcedure

Procedure SegmentRemoveItem(*g.RadSegment, Item)
  If Item < 0 Or Item >= SegCount(*g) : ProcedureReturn : EndIf
  SelectElement(*g\Items(), Item)
  SegmentFreeIcon(@*g\Items())
  DeleteElement(*g\Items())
  If *g\State = Item
    *g\State = -1
  ElseIf *g\State > Item
    *g\State = *g\State - 1
  EndIf
EndProcedure

Procedure SegmentClearItems(*g.RadSegment)
  ForEach *g\Items() : SegmentFreeIcon(@*g\Items()) : Next
  ClearList(*g\Items())
  *g\State = -1
EndProcedure

Procedure.i SegmentCountItems(*g.RadSegment)
  ProcedureReturn SegCount(*g)
EndProcedure

Procedure SegmentSetItemText(*g.RadSegment, Item, Text$, Column)
  If Item >= 0 And Item < SegCount(*g) And SelectElement(*g\Items(), Item) : *g\Items()\Text$ = Text$ : EndIf
EndProcedure

Procedure.s SegmentGetItemText(*g.RadSegment, Item, Column)
  If Item >= 0 And Item < SegCount(*g) And SelectElement(*g\Items(), Item) : ProcedureReturn *g\Items()\Text$ : EndIf
  ProcedureReturn ""
EndProcedure

Procedure SegmentSetItemImage(*g.RadSegment, Item, ImageID)
  Protected IconFlags
  If *g\Flags & #RadSegment_Tint : IconFlags = #RadIcon_Tint : EndIf
  If Item >= 0 And Item < SegCount(*g) And SelectElement(*g\Items(), Item)
    If ImageID : IconSet(@*g\Items()\Icon, ImageID, IconFlags, 0) : Else : IconSet(@*g\Items()\Icon, #PB_Default, 0, 0) : EndIf
  EndIf
EndProcedure

Procedure SegmentSetItemData(*g.RadSegment, Item, Value)
  If Item >= 0 And Item < SegCount(*g) And SelectElement(*g\Items(), Item) : *g\Items()\Data = Value : EndIf
EndProcedure

Procedure.i SegmentGetItemData(*g.RadSegment, Item)
  If Item >= 0 And Item < SegCount(*g) And SelectElement(*g\Items(), Item) : ProcedureReturn *g\Items()\Data : EndIf
  ProcedureReturn 0
EndProcedure

Procedure SegmentSetState(*g.RadSegment, State)
  If State >= -1 And State < SegCount(*g) : *g\State = State : EndIf
EndProcedure

Procedure.s SegmentGetText(*g.RadSegment)
  ProcedureReturn SegmentGetItemText(*g, *g\State, 0)
EndProcedure

Procedure SegmentFree(*g.RadSegment)
  SegmentClearItems(*g)
EndProcedure

Procedure.i RadSegmentGadget(Gadget, x, y, Width, Height, Flags = 0)
  Protected *g.RadSegment = AllocateStructure(RadSegment)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type        = #RadType_Segment
  *g\Flags       = Flags
  *g\State       = -1
  *g\HoverItem   = -1
  *g\PressItem   = -1
  *g\Focusable   = #True
  *g\Draw        = @SegmentDraw()
  *g\Animated    = #True
  *g\AnimOwn    = #True
  *g\OnEvent     = @SegmentEvent()
  *g\Filter      = @SegmentFilter()
  *g\SetState    = @SegmentSetState()
  *g\GetText     = @SegmentGetText()
  *g\AddItem     = @SegmentAddItem()
  *g\RemoveItem  = @SegmentRemoveItem()
  *g\ClearItems  = @SegmentClearItems()
  *g\CountItems  = @SegmentCountItems()
  *g\SetItemText = @SegmentSetItemText()
  *g\GetItemText = @SegmentGetItemText()
  *g\SetItemImage = @SegmentSetItemImage()
  *g\SetItemData = @SegmentSetItemData()
  *g\GetItemData = @SegmentGetItemData()
  *g\OnFree      = @SegmentFree()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height)
EndProcedure
