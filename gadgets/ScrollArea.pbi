;==============================================================================
; Radget - RadScrollAreaGadget
;------------------------------------------------------------------------------
; RadScrollAreaGadget(#Gadget, x, y, Ancho, Alto, AnchoInterior, AltoInterior [, Paso [, Flags]])
;   Como el estándar: después se crean los gadgets del área interior y se
;   termina con RadCloseGadgetList() (CloseGadgetList() con las macros). Coordenadas relativas al área interior.
;   Flags #PB_ScrollArea_*: se aceptan; el aspecto lo da el tema (sin borde).
; Atributos: #PB_ScrollArea_InnerWidth, #PB_ScrollArea_InnerHeight,
;   #PB_ScrollArea_X, #PB_ScrollArea_Y, #PB_ScrollArea_ScrollStep
; Ratón: barras, rueda (Mayús+rueda: horizontal) sobre el fondo del área.
; Eventos: #PB_EventType_Change al desplazarse.
;
; Estructura: el gadget es la "ventana" visible (canvas contenedor); dentro
; hay un canvas contenedor del tamaño interior que se mueve; las barras son
; partes del gadget. Mover/ocultar con las funciones Rad*.
;==============================================================================

Structure RadScrollArea Extends RadGadget
  *Inner.RadContainer
  InnerW.i
  InnerH.i
  ScrollX.i
  ScrollY.i
  StepSize.i
  *VScroll.RadScrollBar
  *HScroll.RadScrollBar
  ScrollW.i
  VVisible.i
  HVisible.i
  AX.i                ; geometría completa (con barras)
  AY.i
  AW.i
  AH.i
  WheelTime.i         ; rueda: momento del último evento
  WheelAcc.d          ; rueda: fracción de píxel pendiente
EndStructure

Procedure ScrollAreaClamp(*g.RadScrollArea, VW, VH)
  *g\ScrollX = ClampI(*g\ScrollX, 0, MaxI(*g\InnerW - VW, 0))
  *g\ScrollY = ClampI(*g\ScrollY, 0, MaxI(*g\InnerH - VH, 0))
EndProcedure

Procedure ScrollAreaLayout(*g.RadScrollArea)
  Protected VW, VH, IW, IH, NeedDraw
  If *g\VScroll = 0 Or *g\HScroll = 0 Or *g\Inner = 0 : ProcedureReturn : EndIf
  *g\VVisible = Bool(*g\InnerH > *g\AH)
  *g\HVisible = Bool(*g\InnerW > *g\AW)
  If *g\VVisible And *g\InnerW > *g\AW - *g\ScrollW : *g\HVisible = #True : EndIf
  If *g\HVisible And *g\InnerH > *g\AH - *g\ScrollW : *g\VVisible = #True : EndIf
  VW = *g\AW : VH = *g\AH
  If *g\VVisible : VW = VW - *g\ScrollW : EndIf
  If *g\HVisible : VH = VH - *g\ScrollW : EndIf
  VW = MaxI(VW, 1) : VH = MaxI(VH, 1)
  ScrollAreaClamp(*g, VW, VH)

  PlaceGadget(*g\Gadget, *g\AX, *g\AY, VW, VH)
  IW = MaxI(*g\InnerW, VW) : IH = MaxI(*g\InnerH, VH)
  NeedDraw = Bool(GadgetWidth(*g\Inner\Gadget) <> IW Or GadgetHeight(*g\Inner\Gadget) <> IH Or *g\Inner\BackColor <> *g\BackColor)
  PlaceGadget(*g\Inner\Gadget, -*g\ScrollX, -*g\ScrollY, IW, IH)
  If NeedDraw
    *g\Inner\BackColor = *g\BackColor      ; SetGadgetColor del ScrollArea
    DrawOne(*g\Inner)
  EndIf

  *g\VScroll\Minimum = 0 : *g\VScroll\Maximum = MaxI(*g\InnerH - 1, 0)
  *g\VScroll\PageLength = VH : *g\VScroll\State = *g\ScrollY
  *g\VScroll\LineStep = MaxI(*g\StepSize, 1)
  PlaceGadget(*g\VScroll\Gadget, *g\AX + VW, *g\AY, *g\ScrollW, VH)
  If *g\VScroll\Hidden <> Bool(*g\VVisible = #False Or *g\Hidden)
    *g\VScroll\Hidden = Bool(*g\VVisible = #False Or *g\Hidden)
    HideGadget(*g\VScroll\Gadget, *g\VScroll\Hidden)
  EndIf

  *g\HScroll\Minimum = 0 : *g\HScroll\Maximum = MaxI(*g\InnerW - 1, 0)
  *g\HScroll\PageLength = VW : *g\HScroll\State = *g\ScrollX
  *g\HScroll\LineStep = MaxI(*g\StepSize, 1)
  PlaceGadget(*g\HScroll\Gadget, *g\AX, *g\AY + VH, VW, *g\ScrollW)
  If *g\HScroll\Hidden <> Bool(*g\HVisible = #False Or *g\Hidden)
    *g\HScroll\Hidden = Bool(*g\HVisible = #False Or *g\Hidden)
    HideGadget(*g\HScroll\Gadget, *g\HScroll\Hidden)
  EndIf
EndProcedure

Procedure ScrollAreaBackDraw(*g.RadGadget, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  If ShapePass() : DrawBackground(GadgetBackColor(*g, *t), Width, Height) : EndIf
EndProcedure

Procedure ScrollAreaScrollTo(*g.RadScrollArea, X, Y)
  Protected OldX = *g\ScrollX, OldY = *g\ScrollY
  *g\ScrollX = X : *g\ScrollY = Y
  ScrollAreaLayout(*g)
  If *g\ScrollX <> OldX Or *g\ScrollY <> OldY
    DrawOne(*g\VScroll) : DrawOne(*g\HScroll)
    PostGadgetEvent(*g, #PB_EventType_Change)
  EndIf
EndProcedure

Procedure ScrollAreaVNotify(*g.RadScrollArea, State)
  ScrollAreaScrollTo(*g, *g\ScrollX, State)
EndProcedure

Procedure ScrollAreaHNotify(*g.RadScrollArea, State)
  ScrollAreaScrollTo(*g, State, *g\ScrollY)
EndProcedure

; Rueda sobre el área: su fondo, o un gadget Radget de dentro que no use la
; rueda (el núcleo se la pasa). Delta y modificadores del canvas del evento.
;
; Cada canvas recibe la rueda a su manera: con el trackpad, el canvas
; contenedor del área recibe un evento cada ~8 ms (desplazamiento suave) y
; un canvas normal (un botón) solo uno por cada "paso" acumulado (~40 ms o
; más). Para que la velocidad sea la misma, cada evento avanza una fracción
; del paso según el tiempo desde el anterior: un paso completo si han pasado
; #ScrollWheelFullMs o más (la rueda del ratón), menos si llegan seguidos.
#ScrollWheelFullMs = 50

Procedure ScrollAreaEvent(*g.RadGadget, Type)
  Protected *a.RadScrollArea, Delta, Now = ElapsedMilliseconds(), Dt, Amount.d, Pixels
  ; solo el área interior: la zona visible queda siempre debajo de ella
  If Type <> #PB_EventType_MouseWheel Or *g\Type <> #RadType_ScrollInner : ProcedureReturn : EndIf
  *a = *g\Parent
  If *a = 0 : ProcedureReturn : EndIf
  Delta = GetGadgetAttribute(EventGadget(), #PB_Canvas_WheelDelta)
  If Delta = 0 : ProcedureReturn : EndIf
  If Delta > 0 : Delta = 1 : Else : Delta = -1 : EndIf
  
  Dt = Now - *a\WheelTime
  *a\WheelTime = Now
  If Dt < 0 Or Dt > #ScrollWheelFullMs : Dt = #ScrollWheelFullMs : EndIf
  ; cambio de sentido: empezar de cero
  If (*a\WheelAcc > 0 And Delta < 0) Or (*a\WheelAcc < 0 And Delta > 0) : *a\WheelAcc = 0 : EndIf
  Amount = Delta * WheelLines * MaxI(*a\StepSize, 1) * 2 * Dt / #ScrollWheelFullMs
  *a\WheelAcc = *a\WheelAcc + Amount
  Pixels = Int(*a\WheelAcc)                  ; píxeles enteros; el resto se guarda
  *a\WheelAcc = *a\WheelAcc - Pixels
  If Pixels = 0 : ProcedureReturn : EndIf
  If GetGadgetAttribute(EventGadget(), #PB_Canvas_Modifiers) & #PB_Canvas_Shift
    ScrollAreaScrollTo(*a, *a\ScrollX - Pixels, *a\ScrollY)
  Else
    ScrollAreaScrollTo(*a, *a\ScrollX, *a\ScrollY - Pixels)
  EndIf
EndProcedure

Procedure.i ScrollAreaFilter(*g.RadScrollArea, Type)
  If IsRadPosted() And Type = #PB_EventType_Change : ProcedureReturn Type : EndIf
  ProcedureReturn #RadEventType_Ignored
EndProcedure

; Posición y tamaño lógicos (para los anclajes)
Procedure ScrollAreaGetRect(*g.RadScrollArea, *r.RadRect)
  *r\x = *g\AX : *r\y = *g\AY : *r\w = *g\AW : *r\h = *g\AH
EndProcedure

Procedure ScrollAreaResize(*g.RadScrollArea, x, y, Width, Height)
  If x      <> #PB_Ignore : *g\AX = x      : EndIf
  If y      <> #PB_Ignore : *g\AY = y      : EndIf
  If Width  <> #PB_Ignore : *g\AW = Width  : EndIf
  If Height <> #PB_Ignore : *g\AH = Height : EndIf
EndProcedure

Procedure ScrollAreaSetAttribute(*g.RadScrollArea, Attribute, Value)
  Select Attribute
    Case #PB_ScrollArea_InnerWidth  : *g\InnerW = MaxI(Value, 0)
    Case #PB_ScrollArea_InnerHeight : *g\InnerH = MaxI(Value, 0)
    Case #PB_ScrollArea_X           : *g\ScrollX = Value
    Case #PB_ScrollArea_Y           : *g\ScrollY = Value
    Case #PB_ScrollArea_ScrollStep  : *g\StepSize = MaxI(Value, 1)
  EndSelect
EndProcedure

Procedure.i ScrollAreaGetAttribute(*g.RadScrollArea, Attribute)
  Select Attribute
    Case #PB_ScrollArea_InnerWidth  : ProcedureReturn *g\InnerW
    Case #PB_ScrollArea_InnerHeight : ProcedureReturn *g\InnerH
    Case #PB_ScrollArea_X           : ProcedureReturn *g\ScrollX
    Case #PB_ScrollArea_Y           : ProcedureReturn *g\ScrollY
    Case #PB_ScrollArea_ScrollStep  : ProcedureReturn *g\StepSize
  EndSelect
  ProcedureReturn 0
EndProcedure

Procedure.i ScrollAreaOpenList(*g.RadScrollArea, Item)
  If *g\Inner : ProcedureReturn *g\Inner\Gadget : EndIf
  ProcedureReturn -1
EndProcedure

Procedure.i RadScrollAreaGadget(Gadget, x, y, Width, Height, InnerWidth, InnerHeight, ScrollStep = 10, Flags = 0)
  Protected *g.RadScrollArea = AllocateStructure(RadScrollArea), *in.RadContainer, Result, Sb
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type         = #RadType_ScrollArea
  *g\Flags        = Flags
  *g\InnerW       = InnerWidth
  *g\InnerH       = InnerHeight
  *g\StepSize     = MaxI(ScrollStep, 1)
  *g\ScrollW      = 14
  *g\AX = x : *g\AY = y : *g\AW = Width : *g\AH = Height
  *g\Draw         = @ScrollAreaBackDraw()
  *g\ShapesOnly = #True              ; sin texto: una sola pasada
  *g\OnEvent      = @ScrollAreaEvent()
  *g\Layout       = @ScrollAreaLayout()
  *g\Resize       = @ScrollAreaResize()
  *g\GetRect      = @ScrollAreaGetRect()
  *g\Filter       = @ScrollAreaFilter()
  *g\SetAttribute = @ScrollAreaSetAttribute()
  *g\GetAttribute = @ScrollAreaGetAttribute()
  *g\OpenList     = @ScrollAreaOpenList()

  ; 1. la zona visible (abre su lista)
  Result = CreateRad(*g, Gadget, x, y, Width, Height, #PB_Canvas_Container, #False)
  If Result = 0 : ProcedureReturn 0 : EndIf

  ; 2. el área interior, dentro de la zona visible (abre la suya)
  *in = AllocateStructure(RadContainer)
  If *in
    *in\Type    = #RadType_ScrollInner
    *in\Draw    = @ScrollAreaBackDraw()
    *in\ShapesOnly = #True              ; sin texto: una sola pasada
    *in\OnEvent = @ScrollAreaEvent()
    *in\Filter  = @NoEventFilter()
    If CreateRad(*in, #PB_Any, 0, 0, MaxI(InnerWidth, 1), MaxI(InnerHeight, 1), #PB_Canvas_Container, #False)
      *g\Inner = *in
      Parts(Str(*in\Gadget)) = *in
      RadCloseGadgetList()            ; cierra el interior
    EndIf
  EndIf
  RadCloseGadgetList()                ; cierra la zona visible

  ; 3. barras (en la lista del padre)
  Sb = RadScrollBarGadget(#PB_Any, x, y, *g\ScrollW, Height, 0, 0, 1, #PB_ScrollBar_Vertical)
  *g\VScroll = GetRad(Sb)
  If *g\VScroll : *g\VScroll\Notify = @ScrollAreaVNotify() : AttachPart(*g, *g\VScroll) : EndIf
  Sb = RadScrollBarGadget(#PB_Any, x, y, Width, *g\ScrollW, 0, 0, 1)
  *g\HScroll = GetRad(Sb)
  If *g\HScroll : *g\HScroll\Notify = @ScrollAreaHNotify() : AttachPart(*g, *g\HScroll) : EndIf
  Redraw(*g)

  ; 4. como el estándar, queda abierta la lista del área interior
  If *g\Inner : RadOpenGadgetList(*g\Inner\Gadget) : EndIf
  ProcedureReturn Result
EndProcedure
