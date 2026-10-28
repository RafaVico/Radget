;==============================================================================
; Radget - RadTrackBarGadget
;------------------------------------------------------------------------------
; RadTrackBarGadget(#Gadget, x, y, Ancho, Alto, Mínimo, Máximo [, Flags])
;   #PB_TrackBar_Ticks      marcas en la escala
;   #PB_TrackBar_Vertical   vertical (el mínimo queda abajo)
; Atributos: #PB_TrackBar_Minimum, #PB_TrackBar_Maximum
; Atributos propios: #RadTrackBar_ShowValue (valor a la derecha, horizontal),
;   #RadTrackBar_Thin (carril y botón finos)
; Ratón: clic en cualquier punto (salta a ese valor) y arrastre; rueda.
; Teclado: flechas (±1), RePág/AvPág (±10 % del rango), Inicio/Fin.
; Eventos: #PB_EventType_Change cada vez que cambia el valor por el usuario.
; SetGadgetColor: FrontColor = parte rellena, BackColor = fondo
;==============================================================================

Structure RadTrackBar Extends RadGadget
  Minimum.i
  Maximum.i
  ShowValue.i         ; #RadTrackBar_ShowValue: valor a la derecha
  Thin.i              ; #RadTrackBar_Thin: carril y botón finos
  ValueW.d            ; ancho reservado para el valor (último dibujado)
EndStructure

Structure TrackGeom
  Vertical.i
  L.d                     ; longitud
  T.d                     ; grosor
  R.d                     ; radio del botón
  C.d                     ; posición del carril en el eje transversal
  U0.d                    ; inicio útil del carril
  U1.d                    ; fin útil del carril
EndStructure

Procedure TrackGeometry(*g.RadTrackBar, *s.TrackGeom)
  Protected Ticks = Bool(*g\Flags & #PB_TrackBar_Ticks)
  *s\Vertical = Bool(*g\Flags & #PB_TrackBar_Vertical)
  If *s\Vertical
    *s\L = *g\Height : *s\T = *g\Width
  Else
    *s\L = *g\Width - *g\ValueW : *s\T = *g\Height
  EndIf
  If *g\Thin And Ticks = #False
    *s\R = MaxD(MinD(*s\T / 2 - 1, 6), 4)
    *s\C = *s\T / 2
  ElseIf Ticks
    *s\R = MaxD(MinD((*s\T - 8) / 2, 9), 4)
    *s\C = (*s\T - 6) / 2
  Else
    *s\R = MaxD(MinD(*s\T / 2 - 1, 9), 4)
    *s\C = *s\T / 2
  EndIf
  *s\U0 = *s\R + 1
  *s\U1 = MaxD(*s\L - *s\R - 1, *s\U0)
EndProcedure

; Posición en el eje principal para un valor (en vertical, el mínimo abajo)
Procedure.d TrackPosOf(*g.RadTrackBar, *s.TrackGeom, Value)
  Protected f.d, v.d, Range.d = *g\Maximum - *g\Minimum
  If Range > 0
    v = Value - *g\Minimum
    f = ClampD(v / Range, 0, 1)
  EndIf
  If *s\Vertical
    ProcedureReturn *s\U1 - (*s\U1 - *s\U0) * f
  EndIf
  ProcedureReturn *s\U0 + (*s\U1 - *s\U0) * f
EndProcedure

Procedure.i TrackValueAtMouse(*g.RadTrackBar)
  Protected s.TrackGeom, p.d, f.d, Len.d
  TrackGeometry(*g, @s)
  Len = s\U1 - s\U0
  If Len <= 0 : ProcedureReturn *g\Minimum : EndIf
  If s\Vertical
    p = CanvasMouseY(*g)
    f = (s\U1 - p) / Len
  Else
    p = CanvasMouseX(*g)
    f = (p - s\U0) / Len
  EndIf
  ProcedureReturn *g\Minimum + Round(ClampD(f, 0, 1) * (*g\Maximum - *g\Minimum), #PB_Round_Nearest)
EndProcedure

; Punto (x, y) a partir de coordenadas (a lo largo, transversal)
Macro TrackPoint(Vertical, Along, Across, X, Y)
  If Vertical : X = Across : Y = Along : Else : X = Along : Y = Across : EndIf
EndMacro

Procedure TrackBarDraw(*g.RadTrackBar, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected s.TrackGeom, Pos.d, Rail.d = 4, Fill, Rest, Knob, KnobBorder, Dot
  Protected kx.d, ky.d, Range, StepTick, i, tp.d, tx.d, ty.d, tx2.d, ty2.d, Start.d
  Protected BorderWidth.d = *t\Value[#RadValue_BorderWidth], DotR.d

  ; valor a la derecha (solo horizontal)
  If *g\ShowValue And (*g\Flags & #PB_TrackBar_Vertical) = 0
    ApplyFont(*g, *t)
    If DrawPass = #Pass_Measure
      *g\ValueW = MaxD(MeasureNow(Str(*g\Maximum)), MeasureNow(Str(*g\Minimum))) + 12
    EndIf
    DrawTextBox(Str(*g\State), Width - *g\ValueW, 0, *g\ValueW, Height, #RadAlign_Right, GadgetTextColor(*g, *t))
  Else
    *g\ValueW = 0
  EndIf
  If ShapePass() = #False : ProcedureReturn : EndIf
  If *g\Thin : Rail = 3 : EndIf

  TrackGeometry(*g, @s)
  DrawBackground(GadgetBackColor(*g, *t), Width, Height)
  ; (el valor ya se dibujó en la pasada de texto; el fondo va debajo)

  If *g\Disabled
    Fill = *t\Color[#RadColor_BorderDisabled]
    Rest = *t\Color[#RadColor_ControlDisabled]
    Knob = *t\Color[#RadColor_ControlDisabled]
    KnobBorder = *t\Color[#RadColor_BorderDisabled]
    Dot  = *t\Color[#RadColor_BorderDisabled]
  Else
    Fill = *t\Color[#RadColor_Accent]
    If *g\FrontColor <> -1 : Fill = *g\FrontColor : EndIf
    Rest = *t\Color[#RadColor_Track]
    Knob = *t\Color[#RadColor_Control]
    KnobBorder = *t\Color[#RadColor_Border]
    Dot  = Fill
  EndIf

  ; marcas
  If *g\Flags & #PB_TrackBar_Ticks
    Range = *g\Maximum - *g\Minimum
    If Range > 0
      StepTick = 1
      While (s\U1 - s\U0) * StepTick / Range < 6
        StepTick = StepTick * 2
      Wend
      VectorSourceColor(*t\Color[#RadColor_Border])
      i = 0
      While i <= Range
        tp = TrackPosOf(*g, @s, *g\Minimum + i)
        TrackPoint(s\Vertical, tp, s\C + s\R + 3, tx, ty)
        TrackPoint(s\Vertical, tp, s\C + s\R + 7, tx2, ty2)
        MovePathCursor(Snap(tx) + 0.5, Snap(ty) + 0.5)
        AddPathLine(Snap(tx2) + 0.5, Snap(ty2) + 0.5)
        i = i + StepTick
      Wend
      StrokePath(1)
    EndIf
  EndIf

  ; carril: resto y parte rellena
  Pos = TrackPosOf(*g, @s, *g\State)
  VectorSourceColor(Rest)
  If s\Vertical
    PathRoundBox(s\C - Rail / 2, s\U0, Rail, s\U1 - s\U0, Rail / 2)
  Else
    PathRoundBox(s\U0, s\C - Rail / 2, s\U1 - s\U0, Rail, Rail / 2)
  EndIf
  FillPath()
  VectorSourceColor(Fill)
  If s\Vertical
    Start = s\U1
    PathRoundBox(s\C - Rail / 2, Pos, Rail, Start - Pos, Rail / 2)
  Else
    PathRoundBox(s\U0, s\C - Rail / 2, Pos - s\U0, Rail, Rail / 2)
  EndIf
  FillPath()

  ; botón
  TrackPoint(s\Vertical, Pos, s\C, kx, ky)
  If *g\Focused And *g\Disabled = #False
    KnobBorder  = *t\Color[#RadColor_FocusRing]
    BorderWidth = *t\Value[#RadValue_FocusWidth]
  EndIf
  DrawCircle(kx, ky, s\R, Knob, KnobBorder, BorderWidth)
  If *g\Pressed
    DotR = s\R * 0.40
  ElseIf *g\Hover
    DotR = s\R * 0.58
  Else
    DotR = s\R * 0.48
  EndIf
  AddPathCircle(kx, ky, DotR)
  VectorSourceColor(Dot)
  FillPath()
EndProcedure

Procedure TrackSetValue(*g.RadTrackBar, Value)
  Value = ClampI(Value, MinI(*g\Minimum, *g\Maximum), MaxI(*g\Minimum, *g\Maximum))
  If Value <> *g\State
    *g\State = Value
    Redraw(*g)
    PostGadgetEvent(*g, #PB_EventType_Change)
  EndIf
EndProcedure

Procedure TrackBarEvent(*g.RadTrackBar, Type)
  Protected Key, Page = MaxI((*g\Maximum - *g\Minimum) / 10, 1)
  Select Type
    Case #PB_EventType_MouseEnter
      *g\Hover = #True : Redraw(*g)
    Case #PB_EventType_MouseLeave
      *g\Hover = #False : Redraw(*g)
    Case #PB_EventType_LeftButtonDown
      *g\Pressed = #True
      If *g\Focused = #False : SetActiveGadget(*g\Gadget) : EndIf
      TrackSetValue(*g, TrackValueAtMouse(*g))
      Redraw(*g)
    Case #PB_EventType_MouseMove
      If *g\Pressed
        TrackSetValue(*g, TrackValueAtMouse(*g))
      EndIf
    Case #PB_EventType_LeftButtonUp
      *g\Pressed = #False
      *g\Hover = MouseInside(*g)
      Redraw(*g)
    Case #PB_EventType_MouseWheel
      TrackSetValue(*g, *g\State + GetGadgetAttribute(*g\Gadget, #PB_Canvas_WheelDelta))
    Case #PB_EventType_KeyDown
      Key = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
      Select Key
        Case #PB_Shortcut_Left, #PB_Shortcut_Down : TrackSetValue(*g, *g\State - 1)
        Case #PB_Shortcut_Right, #PB_Shortcut_Up  : TrackSetValue(*g, *g\State + 1)
        Case #PB_Shortcut_PageDown                : TrackSetValue(*g, *g\State - Page)
        Case #PB_Shortcut_PageUp                  : TrackSetValue(*g, *g\State + Page)
        Case #PB_Shortcut_Home                    : TrackSetValue(*g, *g\Minimum)
        Case #PB_Shortcut_End                     : TrackSetValue(*g, *g\Maximum)
      EndSelect
  EndSelect
EndProcedure

Procedure TrackBarSetState(*g.RadTrackBar, State)
  *g\State = ClampI(State, MinI(*g\Minimum, *g\Maximum), MaxI(*g\Minimum, *g\Maximum))
EndProcedure

Procedure TrackBarSetAttribute(*g.RadTrackBar, Attribute, Value)
  Select Attribute
    Case #PB_TrackBar_Minimum : *g\Minimum = Value
    Case #PB_TrackBar_Maximum : *g\Maximum = Value
    Case #RadTrackBar_ShowValue : *g\ShowValue = Bool(Value)
    Case #RadTrackBar_Thin      : *g\Thin = Bool(Value)
  EndSelect
  TrackBarSetState(*g, *g\State)
EndProcedure

Procedure.i TrackBarGetAttribute(*g.RadTrackBar, Attribute)
  Select Attribute
    Case #PB_TrackBar_Minimum : ProcedureReturn *g\Minimum
    Case #PB_TrackBar_Maximum : ProcedureReturn *g\Maximum
    Case #RadTrackBar_ShowValue : ProcedureReturn *g\ShowValue
    Case #RadTrackBar_Thin      : ProcedureReturn *g\Thin
  EndSelect
  ProcedureReturn 0
EndProcedure

Procedure.i RadTrackBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags = 0)
  Protected *g.RadTrackBar = AllocateStructure(RadTrackBar)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type         = #RadType_TrackBar
  *g\Flags        = Flags
  *g\Minimum      = Minimum
  *g\Maximum      = Maximum
  *g\State        = Minimum
  *g\Focusable    = #True
  *g\Draw         = @TrackBarDraw()
  *g\OnEvent      = @TrackBarEvent()
  *g\SetState     = @TrackBarSetState()
  *g\SetAttribute = @TrackBarSetAttribute()
  *g\GetAttribute = @TrackBarGetAttribute()
  *g\Filter       = @ChangeFilter()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height)
EndProcedure
