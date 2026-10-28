;==============================================================================
; Radget - Núcleo: estructura base, registro, eventos, foco y funciones genéricas
;==============================================================================

;--- Métodos que puede implementar cada tipo de gadget -------------------------
Prototype   ProtoDraw(*g, Width.d, Height.d)    ; dibujar (unidades lógicas)
Prototype   ProtoEvent(*g, EventType)           ; procesar un evento del canvas
Prototype   ProtoSetText(*g, Text$)             ; opcional: tras cambiar el texto
Prototype   ProtoSetState(*g, State)            ; opcional: por defecto guarda State
Prototype.i ProtoGetState(*g)                   ; opcional: por defecto devuelve State
Prototype   ProtoFree(*g)                       ; opcional: liberar recursos propios
Prototype.i ProtoFilter(*g, EventType)          ; opcional: traduce el EventType del canvas
                                                ; al del gadget estándar (o #RadEventType_Ignored)

Enumeration RadType
  #RadType_None
  #RadType_Button
EndEnumeration

; Estructura base: todos los gadgets la extienden con "Extends RadGadget"
Structure RadGadget
  Gadget.i            ; número de gadget (el del canvas)
  Type.i              ; #RadType_*
  Flags.i             ; flags de creación (los mismos que el gadget estándar)
  Window.i            ; ventana (se conoce al recibir el primer evento; -1 = aún no)
  GadgetList.i        ; lista de gadgets donde se creó (para el orden de Tab)
  Order.i             ; orden de creación (orden de Tab)
  Focusable.i         ; puede recibir el foco con Tab
  Text$
  State.i
  Theme$              ; "" = tema global
  FontID.i            ; 0 = fuente del tema
  FontSize.d          ; 0 = tamaño del tema
  FrontColor.i        ; -1 = color del tema
  BackColor.i         ; -1 = color del tema
  ; estado visual
  Hover.i
  Pressed.i           ; botón izquierdo pulsado sobre el gadget
  ClickValid.i        ; el último LeftClick es válido (se soltó dentro / teclado)
  KeyPressed.i        ; tecla de activación pulsada (Espacio)
  Focused.i
  Disabled.i
  Hidden.i
  ; DPI y tamaño del último dibujado
  Scale.d
  Width.d
  Height.d
  ; métodos
  Draw.ProtoDraw
  OnEvent.ProtoEvent
  SetText.ProtoSetText
  SetState.ProtoSetState
  GetState.ProtoGetState
  OnFree.ProtoFree
  Filter.ProtoFilter
EndStructure

Global NewMap Gadgets.i()       ; Str(número de gadget) -> *RadGadget
Global OrderCounter.i
Global TabNavigation.i = #True
Global EventFilter.i = #True

;--- Registro ------------------------------------------------------------------

Procedure.i GetRad(Gadget)
  If FindMapElement(Gadgets(), Str(Gadget))
    ProcedureReturn Gadgets()
  EndIf
  ProcedureReturn 0
EndProcedure

Procedure.i ThemeOf(*g.RadGadget)
  Protected *t = 0
  If *g\Theme$ <> "" : *t = ThemePtr(*g\Theme$) : EndIf
  If *t = 0 : *t = GlobalTheme() : EndIf
  ProcedureReturn *t
EndProcedure

;--- Dibujo --------------------------------------------------------------------

Procedure Redraw(*g.RadGadget)
  Protected w.d, h.d
  If *g = 0 Or *g\Draw = 0 Or IsGadget(*g\Gadget) = 0 : ProcedureReturn : EndIf
  w = GadgetWidth(*g\Gadget)
  h = GadgetHeight(*g\Gadget)
  If w <= 0 Or h <= 0 : ProcedureReturn : EndIf
  If StartVectorDrawing(CanvasVectorOutput(*g\Gadget))
    *g\Scale = VectorOutputWidth() / w
    If *g\Scale <= 0 : *g\Scale = 1.0 : EndIf
    *g\Width  = w
    *g\Height = h
    ScaleCoordinates(*g\Scale, *g\Scale)
    *g\Draw(*g, w, h)
    StopVectorDrawing()
  EndIf
EndProcedure

Procedure RefreshAll()
  ForEach Gadgets()
    Redraw(Gadgets())
  Next
EndProcedure

;--- Ratón (unidades lógicas) -----------------------------------------------------

Procedure.d CanvasMouseX(*g.RadGadget)
  ProcedureReturn ToLogical(GetGadgetAttribute(*g\Gadget, #PB_Canvas_MouseX), *g\Scale)
EndProcedure

Procedure.d CanvasMouseY(*g.RadGadget)
  ProcedureReturn ToLogical(GetGadgetAttribute(*g\Gadget, #PB_Canvas_MouseY), *g\Scale)
EndProcedure

Procedure.i MouseInside(*g.RadGadget)
  Protected x.d = CanvasMouseX(*g), y.d = CanvasMouseY(*g)
  ProcedureReturn Bool(x >= 0 And y >= 0 And x < *g\Width And y < *g\Height)
EndProcedure

;--- Emisión de eventos al programa del usuario --------------------------------

Procedure PostGadgetEvent(*g.RadGadget, EventType)
  If *g\Window <> -1
    PostEvent(#PB_Event_Gadget, *g\Window, *g\Gadget, EventType)
  EndIf
EndProcedure

;--- Foco y Tab --------------------------------------------------------------------

Procedure FocusNext(*g.RadGadget, Backward)
  Protected *c.RadGadget, *best.RadGadget = 0, *wrap.RadGadget = 0
  ForEach Gadgets()
    *c = Gadgets()
    If *c <> *g And *c\GadgetList = *g\GadgetList And *c\Focusable And *c\Disabled = #False And *c\Hidden = #False
      If Backward = #False
        If *c\Order > *g\Order And (*best = 0 Or *c\Order < *best\Order) : *best = *c : EndIf
        If *wrap = 0 Or *c\Order < *wrap\Order : *wrap = *c : EndIf
      Else
        If *c\Order < *g\Order And (*best = 0 Or *c\Order > *best\Order) : *best = *c : EndIf
        If *wrap = 0 Or *c\Order > *wrap\Order : *wrap = *c : EndIf
      EndIf
    EndIf
  Next
  If *best = 0 : *best = *wrap : EndIf
  If *best
    SetActiveGadget(*best\Gadget)
  EndIf
EndProcedure

;--- Despacho de eventos del canvas ------------------------------------------------

Procedure CanvasEventHandler()
  Protected *g.RadGadget = GetRad(EventGadget())
  Protected Type = EventType()
  If *g = 0 : ProcedureReturn : EndIf

  *g\Window = EventWindow()
  If *g\Disabled : ProcedureReturn : EndIf

  Select Type
    Case #PB_EventType_Focus
      *g\Focused = #True
      Redraw(*g)
    Case #PB_EventType_LostFocus
      *g\Focused = #False
      *g\KeyPressed = #False
      Redraw(*g)
    Case #PB_EventType_KeyDown
      If TabNavigation And GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key) = #PB_Shortcut_Tab
        FocusNext(*g, Bool(GetGadgetAttribute(*g\Gadget, #PB_Canvas_Modifiers) & #PB_Canvas_Shift))
        ProcedureReturn
      EndIf
  EndSelect

  If *g\OnEvent
    *g\OnEvent(*g, Type)
  EndIf
EndProcedure

;--- Creación y liberación -----------------------------------------------------------

; Libera la estructura interna (no el canvas)
Procedure ReleaseRad(*g.RadGadget)
  If *g = 0 : ProcedureReturn : EndIf
  If *g\OnFree : *g\OnFree(*g) : EndIf
  If IsGadget(*g\Gadget)
    UnbindGadgetEvent(*g\Gadget, @CanvasEventHandler())
  EndIf
  If FindMapElement(Gadgets(), Str(*g\Gadget))
    DeleteMapElement(Gadgets())
  EndIf
  FreeStructure(*g)
EndProcedure

; Crea el canvas y registra el gadget. *g debe venir de AllocateStructure().
; Devuelve lo mismo que el comando estándar (número con #PB_Any, distinto de 0 si no).
Procedure.i CreateRad(*g.RadGadget, Gadget, x, y, Width, Height, CanvasFlags = 0)
  Protected Result, Number, *old.RadGadget

  If Gadget <> #PB_Any
    *old = GetRad(Gadget)
    If *old : ReleaseRad(*old) : EndIf
  EndIf

  Result = CanvasGadget(Gadget, x, y, Width, Height, CanvasFlags | #PB_Canvas_Keyboard)
  If Result = 0
    FreeStructure(*g)
    ProcedureReturn 0
  EndIf
  If Gadget = #PB_Any : Number = Result : Else : Number = Gadget : EndIf

  OrderCounter + 1
  *g\Gadget     = Number
  *g\Window     = -1
  *g\GadgetList = UseGadgetList(0)
  *g\Order      = OrderCounter
  *g\FrontColor = -1
  *g\BackColor  = -1
  *g\Scale      = DpiScale()

  Gadgets(Str(Number)) = *g
  BindGadgetEvent(Number, @CanvasEventHandler())
  Redraw(*g)

  ProcedureReturn Result
EndProcedure

;--- API pública: eventos ------------------------------------------------------------

; Sustituto de EventType(). Para gadgets Radget devuelve el tipo de evento que
; daría el gadget estándar, o #RadEventType_Ignored si el estándar no lo mandaría.
; Para el resto de gadgets devuelve EventType() sin cambios.
Procedure.i RadEventType()
  Protected Type = EventType()
  Protected *g.RadGadget
  If EventFilter
    *g = GetRad(EventGadget())
    If *g And *g\Filter
      ProcedureReturn *g\Filter(*g, Type)
    EndIf
  EndIf
  ProcedureReturn Type
EndProcedure

; #False -> RadEventType() devuelve siempre los eventos del canvas sin filtrar
Procedure RadSetEventFilter(State)
  EventFilter = Bool(State)
EndProcedure

;--- API pública: funciones genéricas ------------------------------------------------

Procedure.i RadIsRadget(Gadget)
  ProcedureReturn Bool(GetRad(Gadget) <> 0)
EndProcedure

Procedure RadRefreshGadget(Gadget)
  Redraw(GetRad(Gadget))
EndProcedure

Procedure RadSetGadgetText(Gadget, Text$)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    *g\Text$ = Text$
    If *g\SetText : *g\SetText(*g, Text$) : EndIf
    Redraw(*g)
  Else
    SetGadgetText(Gadget, Text$)
  EndIf
EndProcedure

Procedure.s RadGetGadgetText(Gadget)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    ProcedureReturn *g\Text$
  EndIf
  ProcedureReturn GetGadgetText(Gadget)
EndProcedure

Procedure RadSetGadgetState(Gadget, State)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\SetState
      *g\SetState(*g, State)
    Else
      *g\State = State
    EndIf
    Redraw(*g)
  Else
    SetGadgetState(Gadget, State)
  EndIf
EndProcedure

Procedure.i RadGetGadgetState(Gadget)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\GetState
      ProcedureReturn *g\GetState(*g)
    EndIf
    ProcedureReturn *g\State
  EndIf
  ProcedureReturn GetGadgetState(Gadget)
EndProcedure

Procedure RadDisableGadget(Gadget, State)
  Protected *g.RadGadget = GetRad(Gadget)
  DisableGadget(Gadget, State)
  If *g
    *g\Disabled   = Bool(State)
    *g\Hover      = #False
    *g\Pressed    = #False
    *g\KeyPressed = #False
    Redraw(*g)
  EndIf
EndProcedure

Procedure RadHideGadget(Gadget, State)
  Protected *g.RadGadget = GetRad(Gadget)
  HideGadget(Gadget, State)
  If *g
    *g\Hidden = Bool(State)
  EndIf
EndProcedure

Procedure RadResizeGadget(Gadget, x, y, Width, Height)
  ResizeGadget(Gadget, x, y, Width, Height)
  Redraw(GetRad(Gadget))
EndProcedure

; Size = 0 -> tamaño del tema. FontID = #PB_Default -> fuente del tema.
Procedure RadSetGadgetFont(Gadget, FontID, Size.d = 0)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If FontID = #PB_Default : FontID = 0 : EndIf
    *g\FontID   = FontID
    *g\FontSize = Size
    Redraw(*g)
  Else
    SetGadgetFont(Gadget, FontID)
  EndIf
EndProcedure

Procedure.i RadGetGadgetFont(Gadget)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\FontID : ProcedureReturn *g\FontID : EndIf
    ProcedureReturn ThemeFontID(ThemeOf(*g))
  EndIf
  ProcedureReturn GetGadgetFont(Gadget)
EndProcedure

; #PB_Gadget_FrontColor -> texto, #PB_Gadget_BackColor -> relleno del control.
; Color = #PB_Default vuelve al color del tema.
Procedure RadSetGadgetColor(Gadget, ColorType, Color)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If Color <> #PB_Default : Color = ToRGBA(Color) : EndIf
    Select ColorType
      Case #PB_Gadget_FrontColor : *g\FrontColor = Color
      Case #PB_Gadget_BackColor  : *g\BackColor  = Color
    EndSelect
    Redraw(*g)
  Else
    SetGadgetColor(Gadget, ColorType, Color)
  EndIf
EndProcedure

Procedure.i RadGetGadgetColor(Gadget, ColorType)
  Protected *g.RadGadget = GetRad(Gadget), Color = -1
  If *g
    Select ColorType
      Case #PB_Gadget_FrontColor : Color = *g\FrontColor
      Case #PB_Gadget_BackColor  : Color = *g\BackColor
    EndSelect
    If Color <> -1 : Color = Color & $FFFFFF : EndIf
    ProcedureReturn Color
  EndIf
  ProcedureReturn GetGadgetColor(Gadget, ColorType)
EndProcedure

Procedure RadFreeGadget(Gadget)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g : ReleaseRad(*g) : EndIf
  If IsGadget(Gadget) : FreeGadget(Gadget) : EndIf
EndProcedure

; Activa/desactiva la navegación con Tab gestionada por Radget
Procedure RadSetTabNavigation(State)
  TabNavigation = Bool(State)
EndProcedure

;--- API pública: tema por gadget ---------------------------------------------------

; Name$ = "" -> vuelve al tema global
Procedure RadSetGadgetTheme(Gadget, Name$)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    *g\Theme$ = Name$
    Redraw(*g)
  EndIf
EndProcedure

Procedure.s RadGetGadgetTheme(Gadget)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    ProcedureReturn *g\Theme$
  EndIf
  ProcedureReturn ""
EndProcedure
