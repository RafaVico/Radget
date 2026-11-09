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
;   #RadSegment_Vertical botones de arriba abajo (barra lateral, lista de secciones).
;                       El contenido se alinea a la izquierda y la insignia a la
;                       derecha; con Fit, alto de cada botón según su contenido.
; Atributos (Set/GetGadgetAttribute):
;   #RadSegment_Gap           separación entre botones (por defecto 0; con Plain, 4)
;   #RadSegment_ContentWidth  (solo lectura) ancho que ocupan los botones, para
;                             colocar algo justo detrás (con Fit; tras dibujarse).
;                             En vertical, el alto que ocupan.
; RadSetGadgetItemBadge(#G, Elemento, Texto$ [, Color]): insignia tras el texto;
;   Texto$ = "" pone un punto de color (p. ej. "sin guardar"); sin color, el acento.
;   Para quitarla, Color = #RadBadge_None.
; Elementos: AddGadgetItem(#G, Posición, Texto$ [, ImageID]) (texto "" = solo
;   icono), Remove/ClearGadgetItems, CountGadgetItems, Set/GetGadgetItemText,
;   SetGadgetItemImage, Set/GetGadgetItemData.
; Estado: Get/SetGadgetState = elemento elegido (-1 = ninguno).
; GetGadgetText: texto del elegido.
; Teclado: Izquierda/Derecha (en vertical, Arriba/Abajo), Inicio/Fin.
; Eventos: #PB_EventType_Change al elegir con el ratón o el teclado.
; RadSetGadgetItemToolTip(#G, Elemento, Texto$) (mejora): ayuda propia de cada
;   botón; al pasar a otro botón la ayuda se cierra y sale la del nuevo. Los
;   botones sin ayuda propia muestran la del gadget (RadGadgetToolTip).
;   RadGetGadgetItemToolTip(#G, Elemento) la devuelve.
;==============================================================================

Structure RadSegItem
  Text$
  Icon.RadIcon
  Data.i
  X.d                 ; posición y largo del último dibujado (en vertical: y y alto)
  W.d
  HasBadge.i          ; insignia tras el texto (Badge$ = "" -> punto)
  Badge$
  BadgeColor.i        ; -1 = acento
  ToolTip$            ; ayuda propia del botón ("" = la del gadget)
EndStructure

Structure RadSegment Extends RadGadget
  List Items.RadSegItem()
  HoverItem.i
  PressItem.i
  Slide.RadSlide      ; el elegido se desliza al cambiar
  Fade.RadFade        ; resaltado del botón bajo el ratón
  Gap.i               ; #RadSegment_Gap (-1 = automático)
  ContentW.d          ; largo ocupado por los botones (último dibujado)
  ToolTip$            ; ayuda del gadget (RadGadgetToolTip)
  TipShown$           ; la que tiene puesta el canvas ahora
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

; Caja de un botón: p, l = posición y largo en el eje de los botones; c, cl =
; posición y ancho en el otro eje
Procedure SegPathBox(Vert, p.d, l.d, c.d, cl.d, r.d)
  If Vert : PathRoundBox(c, p, cl, l, r) : Else : PathRoundBox(p, c, l, cl, r) : EndIf
EndProcedure

Procedure SegmentDraw(*g.RadSegment, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected bw.d = *t\Value[#RadValue_BorderWidth], r.d = *t\Value[#RadValue_Radius], BorderWidth.d
  Protected Field, Border, Fill, Color, Text, i, n = SegCount(*g), p.d, l.d, Total.d, k.d, In.d = 2
  Protected s.d, tw.d, cx.d, cy.d, Gap.d, PadX.d = *t\Value[#RadValue_PaddingX] * 0.8, ri.d
  Protected Hot, SelFill, a.d, o.d, Plain = Bool(*g\Flags & #RadSegment_Plain), Sep.d = SegGap(*g)
  Protected bwd.d, bc, bx.d, Vert = Bool(*g\Flags & #RadSegment_Vertical), Len.d, Cross.d
  Protected ix.d, iy.d, iw.d, ih.d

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

  ; eje de los botones (Len) y el otro (Cross)
  If Vert : Len = Height : Cross = Width : Else : Len = Width : Cross = Height : EndIf

  ApplyFont(*g, *t)
  ; largos
  ForEach *g\Items()
    s = IconSize(*g, @*g\Items()\Icon, *t)
    If *g\Flags & #RadSegment_Fit
      If Vert
        SegBadgeW(@*g\Items())         ; misma secuencia de medidas en las tres pasadas
        l = MaxD(LineHeight(), s) + 2 * *t\Value[#RadValue_PaddingY] + 4
      Else
        l = TextW(*g\Items()\Text$) + 2 * PadX + SegBadgeW(@*g\Items())
        If s > 0 : l = l + s : If *g\Items()\Text$ <> "" : l = l + 6 : EndIf : EndIf
      EndIf
    Else
      SegBadgeW(@*g\Items())
      l = 1
    EndIf
    *g\Items()\W = l
    Total = Total + l
  Next
  If (*g\Flags & #RadSegment_Fit) And Plain
    k = MinD(1, (Len - 2 * In - Sep * (n - 1)) / Total)        ; sin caja: lo justo (encoger si no cabe)
  ElseIf (*g\Flags & #RadSegment_Fit) And Vert
    k = MinD(1, (Len - 2 * In - Sep * (n - 1)) / Total)        ; en vertical, Fit no estira
  Else
    k = (Len - 2 * In - Sep * (n - 1)) / Total
  EndIf
  p = In
  ForEach *g\Items()
    *g\Items()\X = p
    *g\Items()\W = *g\Items()\W * k
    p = p + *g\Items()\W + Sep
  Next
  *g\ContentW = p - Sep + In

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
      p = *g\Items()\X : l = *g\Items()\W
      ; resaltado del ratón
      a = AnimFadeOf(@*g\Fade, i)
      If a > 0.01 And i <> *g\State
        VectorSourceColor(FadeColor(MixColors(*t\Color[#RadColor_Text], Field, 7), a))
        SegPathBox(Vert, p, l, In, Cross - 2 * In, ri)
        FillPath()
      EndIf
      ; separador entre botones no elegidos (solo con la caja y sin separación)
      If Plain = #False And Sep = 0 And i > 0 And i <> *g\State And i - 1 <> *g\State
        VectorSourceColor(MixColors(Border, Field, 50))
        If Vert
          MovePathCursor(Width * 0.12, Snap(p) + 0.5) : AddPathLine(Width * 0.88, Snap(p) + 0.5)
        Else
          MovePathCursor(Snap(p) + 0.5, Height * 0.28) : AddPathLine(Snap(p) + 0.5, Height * 0.72)
        EndIf
        StrokePath(1)
      EndIf
      i + 1
    Next
    ; botón elegido
    If *g\Slide\Key <> -1 And *g\Slide\CurW > 0
      VectorSourceColor(SelFill)
      SegPathBox(Vert, *g\Slide\CurX, *g\Slide\CurW, In, Cross - 2 * In, ri)
      FillPath()
      ; sin caja, el foco se marca alrededor del elegido
      If Plain And *g\Focused And *g\Disabled = #False
        VectorSourceColor(*t\Color[#RadColor_FocusRing])
        SegPathBox(Vert, *g\Slide\CurX + 1, *g\Slide\CurW - 2, In + 1, Cross - 2 * In - 2, MaxD(ri - 1, 0))
        StrokePath(MaxD(*t\Value[#RadValue_FocusWidth], 1))
      EndIf
    EndIf
  EndIf

  i = 0
  ForEach *g\Items()
    p = *g\Items()\X : l = *g\Items()\W
    ; rectángulo del botón
    If Vert
      ix = In : iy = p : iw = Width - 2 * In : ih = l
    Else
      ix = p : iy = In : iw = l : ih = Height - 2 * In
    EndIf
    ; contenido: icono + texto + insignia. Su color sigue al botón elegido según
    ; cuánto lo cubre mientras se desliza.
    Color = Text
    If (*g\Flags & #RadSegment_Subtle) = 0 And *g\Disabled = #False And *g\Slide\Key <> -1 And l > 0
      o = (MinD(p + l, *g\Slide\CurX + *g\Slide\CurW) - MaxD(p, *g\Slide\CurX)) / l
      Color = ColorLerp(Text, *t\Color[#RadColor_AccentText], ClampD(o, 0, 1))
    EndIf
    s = IconSize(*g, @*g\Items()\Icon, *t)
    Gap = 0
    If s > 0 And *g\Items()\Text$ <> "" : Gap = 6 : EndIf
    bwd = SegBadgeW(@*g\Items())
    If Vert
      ; a la izquierda; la insignia, al borde derecho
      tw = MinD(TextW(*g\Items()\Text$), MaxD(iw - 2 * PadX - s - Gap - bwd, 0))
      cx = ix + PadX
      bx = ix + iw - PadX - (bwd - 6)
    Else
      ; centrado
      tw = MinD(TextW(*g\Items()\Text$), MaxD(iw - 8 - s - Gap - bwd, 0))
      cx = ix + (iw - (s + Gap + tw + bwd)) / 2
      bx = cx + s + Gap + tw + 6
    EndIf
    cy = iy + ih / 2
    If s > 0 : DrawIcon(@*g\Items()\Icon, cx, cy - s / 2, s, Color, *g\Disabled) : EndIf
    DrawTextBox(*g\Items()\Text$, cx + s + Gap, iy, tw + 1, ih, #RadAlign_Left, Color)
    ; insignia
    If *g\Items()\HasBadge
      If *g\Disabled
        bc = *t\Color[#RadColor_TextDisabled]
      ElseIf *g\Items()\BadgeColor <> -1
        bc = *g\Items()\BadgeColor
      Else
        bc = *t\Color[#RadColor_Accent]
      EndIf
      If *g\Items()\Badge$ = ""
        DrawCircle(bx + #SegDot / 2, cy, #SegDot / 2, bc, bc, 0)
      Else
        If ShapePass()
          VectorSourceColor(MixColors(bc, Field, 18))
          PathRoundBox(bx, cy - LineHeight() / 2 - 1, bwd - 6, LineHeight() + 2, (LineHeight() + 2) / 2)
          FillPath()
        EndIf
        DrawTextBox(*g\Items()\Badge$, bx, iy, bwd - 6, ih, #RadAlign_Center, bc)
      EndIf
    EndIf
    i + 1
  Next
EndProcedure

Procedure.i SegmentAtMouse(*g.RadSegment)
  Protected m.d, i
  If MouseInside(*g) = #False : ProcedureReturn -1 : EndIf
  If *g\Flags & #RadSegment_Vertical : m = CanvasMouseY(*g) : Else : m = CanvasMouseX(*g) : EndIf
  ForEach *g\Items()
    If m >= *g\Items()\X And m < *g\Items()\X + *g\Items()\W : ProcedureReturn i : EndIf
    i + 1
  Next
  ProcedureReturn -1
EndProcedure
; Ayuda del canvas según el botón bajo el ratón. Al cambiar se quita antes la
; anterior: así se cierra y la nueva sale en su sitio, tras la espera normal.
Procedure SegUpdateTip(*g.RadSegment)
  Protected Tip$ = *g\ToolTip$
  If *g\HoverItem >= 0 And SelectElement(*g\Items(), *g\HoverItem)
    If *g\Items()\ToolTip$ <> "" : Tip$ = *g\Items()\ToolTip$ : EndIf
  EndIf
  If Tip$ = *g\TipShown$ Or IsGadget(*g\Gadget) = 0 : ProcedureReturn : EndIf
  If *g\TipShown$ <> "" : GadgetToolTip(*g\Gadget, "") : EndIf
  If Tip$ <> "" : GadgetToolTip(*g\Gadget, Tip$) : EndIf
  *g\TipShown$ = Tip$
EndProcedure

; Ayuda del gadget (desde RadGadgetToolTip)
Procedure SegmentSetToolTip(*g.RadSegment, Text$)
  *g\ToolTip$ = Text$
  SegUpdateTip(*g)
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
      *g\Hover = #False : *g\HoverItem = -1 : SegUpdateTip(*g) : Redraw(*g)
    Case #PB_EventType_MouseMove
      Item = SegmentAtMouse(*g)
      If Item <> *g\HoverItem : *g\HoverItem = Item : SegUpdateTip(*g) : Redraw(*g) : EndIf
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
        Case #PB_Shortcut_Left, #PB_Shortcut_Up    : SegmentSelect(*g, MaxI(*g\State - 1, 0), #True)
        Case #PB_Shortcut_Right, #PB_Shortcut_Down : SegmentSelect(*g, *g\State + 1, #True)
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

;--- Ayuda por botón (funciones públicas) ------------------------------------------

; Ayuda propia de un botón ("" = la del gadget)
Procedure RadSetGadgetItemToolTip(Gadget, Item, Text$)
  Protected *g.RadSegment = GetRad(Gadget)
  If *g = 0 Or *g\Type <> #RadType_Segment : ProcedureReturn : EndIf
  If Item < 0 Or Item >= SegCount(*g) Or SelectElement(*g\Items(), Item) = 0 : ProcedureReturn : EndIf
  *g\Items()\ToolTip$ = Text$
  SegUpdateTip(*g)
EndProcedure

Procedure.s RadGetGadgetItemToolTip(Gadget, Item)
  Protected *g.RadSegment = GetRad(Gadget)
  If *g = 0 Or *g\Type <> #RadType_Segment : ProcedureReturn "" : EndIf
  If Item < 0 Or Item >= SegCount(*g) Or SelectElement(*g\Items(), Item) = 0 : ProcedureReturn "" : EndIf
  ProcedureReturn *g\Items()\ToolTip$
EndProcedure
