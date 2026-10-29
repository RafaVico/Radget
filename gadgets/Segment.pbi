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
;   #RadSegment_Plain   sin caja de grupo ni separadores: botones sueltos sobre el
;                       fondo (pestañas de documento, barras de herramientas)
; Atributos (Set/GetGadgetAttribute):
;   #RadSegment_Gap           separación entre botones (por defecto 0; con Plain, 4)
;   #RadSegment_ContentWidth  (solo lectura) ancho que ocupan los botones, para
;                             colocar algo justo detrás (con Fit; tras dibujarse)
; RadSetGadgetItemBadge(#G, Elemento, Texto$ [, Color]): insignia tras el texto;
;   Texto$ = "" pone un punto de color (p. ej. "sin guardar"); sin color, el acento.
;   Para quitarla, Color = #RadBadge_None.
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
  HasBadge.i          ; insignia tras el texto (Badge$ = "" -> punto)
  Badge$
  BadgeColor.i        ; -1 = acento
EndStructure

Structure RadSegment Extends RadGadget
  List Items.RadSegItem()
  HoverItem.i
  PressItem.i
  Slide.RadSlide      ; el elegido se desliza al cambiar
  Fade.RadFade        ; resaltado del botón bajo el ratón
  Gap.i               ; #RadSegment_Gap (-1 = automático)
  ContentW.d          ; ancho ocupado por los botones (último dibujado)
EndStructure

#SegDot = 6           ; diámetro del punto de una insignia sin texto

; Ancho de la insignia de un elemento (con su separación del texto)
Procedure.d SegBadgeW(*it.RadSegItem)
  If *it\HasBadge = #False : ProcedureReturn 0 : EndIf
  If *it\Badge$ = "" : ProcedureReturn #SegDot + 6 : EndIf
  ProcedureReturn TextW(*it\Badge$) + 12 + 6
EndProcedure

Procedure.d SegGap(*g)
  Protected *s.RadSegment = *g
  If *s\Gap >= 0 : ProcedureReturn *s\Gap : EndIf
  If *s\Flags & #RadSegment_Plain : ProcedureReturn 4 : EndIf
  ProcedureReturn 0
EndProcedure

Procedure.i SegCount(*g.RadSegment)
  ProcedureReturn ListSize(*g\Items())
EndProcedure

Procedure SegmentDraw(*g.RadSegment, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected bw.d = *t\Value[#RadValue_BorderWidth], r.d = *t\Value[#RadValue_Radius], BorderWidth.d
  Protected Field, Border, Fill, Color, Text, i, n = SegCount(*g), x.d, w.d, Total.d, k.d, In.d = 2
  Protected s.d, tw.d, cx.d, Gap.d, PadX.d = *t\Value[#RadValue_PaddingX] * 0.8, ri.d
  Protected Hot, SelFill, a.d, o.d, Plain = Bool(*g\Flags & #RadSegment_Plain), Sep.d = SegGap(*g)
  Protected bwd.d, bc, bx.d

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
  If Plain
    ; sin caja: los botones van sobre el fondo de detrás
    In = 0
    If *g\BackColor <> -1 : Field = *g\BackColor : Else : Field = ParentBack(*g) : EndIf
    If *g\BackColor <> -1 : DrawBackground(Field, Width, Height) : EndIf
  Else
    DrawRoundBox(0, 0, Width, Height, r, Field, Border, BorderWidth)
  EndIf
  If n = 0 : *g\ContentW = 0 : ProcedureReturn : EndIf

  ApplyFont(*g, *t)
  ; anchos
  ForEach *g\Items()
    s = IconSize(*g, @*g\Items()\Icon, *t)
    If *g\Flags & #RadSegment_Fit
      w = TextW(*g\Items()\Text$) + 2 * PadX + SegBadgeW(@*g\Items())
      If s > 0 : w = w + s : If *g\Items()\Text$ <> "" : w = w + 6 : EndIf : EndIf
    Else
      SegBadgeW(@*g\Items())          ; misma secuencia de medidas en las tres pasadas
      w = 1
    EndIf
    *g\Items()\W = w
    Total = Total + w
  Next
  If (*g\Flags & #RadSegment_Fit) And Plain
    k = MinD(1, (Width - 2 * In - Sep * (n - 1)) / Total)      ; sin caja: lo justo (encoger si no cabe)
  Else
    k = (Width - 2 * In - Sep * (n - 1)) / Total
  EndIf
  x = In
  ForEach *g\Items()
    *g\Items()\X = x
    *g\Items()\W = *g\Items()\W * k
    x = x + *g\Items()\W + Sep
  Next
  *g\ContentW = x - Sep + In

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
      ; separador entre botones no elegidos (solo con la caja y sin separación)
      If Plain = #False And Sep = 0 And i > 0 And i <> *g\State And i - 1 <> *g\State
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
      ; sin caja, el foco se marca alrededor del elegido
      If Plain And *g\Focused And *g\Disabled = #False
        VectorSourceColor(*t\Color[#RadColor_FocusRing])
        PathRoundBox(*g\Slide\CurX + 1, In + 1, *g\Slide\CurW - 2, Height - 2 * In - 2, MaxD(ri - 1, 0))
        StrokePath(MaxD(*t\Value[#RadValue_FocusWidth], 1))
      EndIf
    EndIf
  EndIf

  i = 0
  ForEach *g\Items()
    x = *g\Items()\X : w = *g\Items()\W
    ; contenido: icono + texto + insignia, centrados. Su color sigue al botón
    ; elegido según cuánto lo cubre mientras se desliza.
    Color = Text
    If (*g\Flags & #RadSegment_Subtle) = 0 And *g\Disabled = #False And *g\Slide\Key <> -1 And w > 0
      o = (MinD(x + w, *g\Slide\CurX + *g\Slide\CurW) - MaxD(x, *g\Slide\CurX)) / w
      Color = ColorLerp(Text, *t\Color[#RadColor_AccentText], ClampD(o, 0, 1))
    EndIf
    s = IconSize(*g, @*g\Items()\Icon, *t)
    Gap = 0
    If s > 0 And *g\Items()\Text$ <> "" : Gap = 6 : EndIf
    bwd = SegBadgeW(@*g\Items())
    tw = MinD(TextW(*g\Items()\Text$), MaxD(w - 8 - s - Gap - bwd, 0))
    cx = x + (w - (s + Gap + tw + bwd)) / 2
    If s > 0 : DrawIcon(@*g\Items()\Icon, cx, (Height - s) / 2, s, Color, *g\Disabled) : EndIf
    DrawTextBox(*g\Items()\Text$, cx + s + Gap, 0, tw + 1, Height, #RadAlign_Left, Color)
    ; insignia
    If *g\Items()\HasBadge
      If *g\Disabled
        bc = *t\Color[#RadColor_TextDisabled]
      ElseIf *g\Items()\BadgeColor <> -1
        bc = *g\Items()\BadgeColor
      Else
        bc = *t\Color[#RadColor_Accent]
      EndIf
      bx = cx + s + Gap + tw + 6
      If *g\Items()\Badge$ = ""
        DrawCircle(bx + #SegDot / 2, Height / 2, #SegDot / 2, bc, bc, 0)
      Else
        If ShapePass()
          VectorSourceColor(MixColors(bc, Field, 18))
          PathRoundBox(bx, Height / 2 - LineHeight() / 2 - 1, bwd - 6, LineHeight() + 2, (LineHeight() + 2) / 2)
          FillPath()
        EndIf
        DrawTextBox(*g\Items()\Badge$, bx, 0, bwd - 6, Height, #RadAlign_Center, bc)
      EndIf
    EndIf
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

Procedure SegmentSetAttribute(*g.RadSegment, Attribute, Value)
  If Attribute = #RadSegment_Gap : *g\Gap = MaxI(Value, 0) : EndIf
EndProcedure

Procedure.i SegmentGetAttribute(*g.RadSegment, Attribute)
  Select Attribute
    Case #RadSegment_Gap          : ProcedureReturn SegGap(*g)
    Case #RadSegment_ContentWidth : ProcedureReturn Round(*g\ContentW, #PB_Round_Up)
  EndSelect
  ProcedureReturn 0
EndProcedure

; Insignia de un elemento (desde RadSetGadgetItemBadge). Texto$ = "" -> punto;
; Color = #PB_Default -> acento; Color = #RadBadge_None (-2) quita la insignia.
Procedure SegmentSetBadge(*g.RadSegment, Item, Text$, Color)
  If Item < 0 Or Item >= SegCount(*g) Or SelectElement(*g\Items(), Item) = 0 : ProcedureReturn : EndIf
  If Color = #RadBadge_None
    *g\Items()\HasBadge = #False : *g\Items()\Badge$ = ""
  Else
    *g\Items()\HasBadge = #True
    *g\Items()\Badge$ = Text$
    If Color = #PB_Default : *g\Items()\BadgeColor = -1 : Else : *g\Items()\BadgeColor = ToRGBA(Color) : EndIf
  EndIf
  RedrawLater(*g)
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
  *g\Gap         = -1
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
  *g\SetAttribute = @SegmentSetAttribute()
  *g\GetAttribute = @SegmentGetAttribute()
  *g\GetItemData = @SegmentGetItemData()
  *g\OnFree      = @SegmentFree()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height)
EndProcedure
