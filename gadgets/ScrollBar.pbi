;==============================================================================
; Radget - RadScrollBarGadget
;------------------------------------------------------------------------------
; RadScrollBarGadget(#Gadget, x, y, Ancho, Alto, Mínimo, Máximo, LongitudPágina [, Flags])
;   #PB_ScrollBar_Vertical   barra vertical
;   Como el estándar, el estado va de Mínimo a Máximo - LongitudPágina + 1.
; Atributos: #PB_ScrollBar_Minimum, #PB_ScrollBar_Maximum, #PB_ScrollBar_PageLength
; Ratón: flechas (con repetición), clic en la pista (página, con repetición),
;   arrastre de la barra y rueda.
; No recibe foco (como el estándar).
; Eventos: #PB_EventType_Change cada vez que cambia el valor por el usuario.
;==============================================================================

Prototype ProtoScrollNotify(*owner, State)

Structure RadScrollBar Extends RadGadget
  Notify.ProtoScrollNotify    ; si es parte de otro gadget: avisa al dueño en vez de mandar Change
  Minimum.i
  Maximum.i
  PageLength.i
  HoverPart.i
  PressPart.i
  DragOffset.d
  RepeatStep.i
  LineStep.i          ; paso de las flechas y la rueda (1 por defecto)
EndStructure

Enumeration ScrollPart
  #ScrollPart_None
  #ScrollPart_Arrow1      ; izquierda / arriba
  #ScrollPart_Arrow2      ; derecha / abajo
  #ScrollPart_Thumb
  #ScrollPart_Track1      ; pista antes de la barra
  #ScrollPart_Track2      ; pista después de la barra
EndEnumeration

Structure ScrollGeom
  Vertical.i
  L.d                     ; longitud (eje principal)
  T.d                     ; grosor
  A.d                     ; tamaño de cada flecha
  TrackLen.d
  ThumbPos.d
  ThumbLen.d
EndStructure

Procedure.i ScrollMaxState(*g.RadScrollBar)
  ProcedureReturn MaxI(*g\Minimum, *g\Maximum - MaxI(*g\PageLength, 1) + 1)
EndProcedure

Procedure ScrollClamp(*g.RadScrollBar)
  *g\State = ClampI(*g\State, *g\Minimum, ScrollMaxState(*g))
EndProcedure

Procedure ScrollGeometry(*g.RadScrollBar, *s.ScrollGeom)
  Protected Count.d, Page.d, Span.d, v.d, MaxS
  *s\Vertical = Bool(*g\Flags & #PB_ScrollBar_Vertical)
  If *s\Vertical
    *s\L = *g\Height : *s\T = *g\Width
  Else
    *s\L = *g\Width  : *s\T = *g\Height
  EndIf
  *s\A        = MinD(*s\T, *s\L / 3)
  *s\TrackLen = MaxD(*s\L - *s\A * 2, 0)

  Count = MaxI(*g\Maximum - *g\Minimum + 1, 1)
  Page  = ClampI(*g\PageLength, 1, Count)
  *s\ThumbLen = MaxD(*s\TrackLen * Page / Count, MinD(*s\T, *s\TrackLen))
  *s\ThumbLen = MinD(*s\ThumbLen, *s\TrackLen)

  MaxS = ScrollMaxState(*g)
  *s\ThumbPos = *s\A
  If MaxS > *g\Minimum
    v    = *g\State - *g\Minimum
    Span = MaxS - *g\Minimum
    *s\ThumbPos = *s\A + (*s\TrackLen - *s\ThumbLen) * v / Span
  EndIf
EndProcedure

; Posición del ratón a lo largo del eje principal
Procedure.d ScrollMousePos(*g.RadScrollBar, *s.ScrollGeom)
  If *s\Vertical : ProcedureReturn CanvasMouseY(*g) : EndIf
  ProcedureReturn CanvasMouseX(*g)
EndProcedure

Procedure.i ScrollHitTest(*g.RadScrollBar)
  Protected s.ScrollGeom, p.d
  If MouseInside(*g) = #False : ProcedureReturn #ScrollPart_None : EndIf
  ScrollGeometry(*g, @s)
  p = ScrollMousePos(*g, @s)
  If p < s\A                      : ProcedureReturn #ScrollPart_Arrow1 : EndIf
  If p >= s\L - s\A               : ProcedureReturn #ScrollPart_Arrow2 : EndIf
  If p < s\ThumbPos               : ProcedureReturn #ScrollPart_Track1 : EndIf
  If p >= s\ThumbPos + s\ThumbLen : ProcedureReturn #ScrollPart_Track2 : EndIf
  ProcedureReturn #ScrollPart_Thumb
EndProcedure

; Caja orientada según el eje: (along, across) -> (x, y)
Procedure AxisRoundBox(Vertical, Along.d, AlongLen.d, Across.d, AcrossLen.d, r.d)
  If Vertical
    PathRoundBox(Across, Along, AcrossLen, AlongLen, r)
  Else
    PathRoundBox(Along, Across, AlongLen, AcrossLen, r)
  EndIf
EndProcedure

Procedure ScrollBarDraw(*g.RadScrollBar, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected s.ScrollGeom, Thumb, Arrow, Back, i, Part, Dir, Pad.d = 3
  Protected c.d, a0.d
  
  If ShapePass() = #False : ProcedureReturn : EndIf   ; sin texto

  ScrollGeometry(*g, @s)
  Back = *t\Color[#RadColor_Track]
  If *g\BackColor <> -1 : Back = *g\BackColor : EndIf
  DrawBackground(Back, Width, Height)

  ; flechas
  For i = 1 To 2
    If i = 1 : Part = #ScrollPart_Arrow1 : a0 = 0 : Else : Part = #ScrollPart_Arrow2 : a0 = s\L - s\A : EndIf
    If *g\Disabled = #False And (*g\PressPart = Part Or *g\HoverPart = Part)
      If *g\PressPart = Part
        VectorSourceColor(*t\Color[#RadColor_ControlPressed])
      Else
        VectorSourceColor(*t\Color[#RadColor_ControlHover])
      EndIf
      AxisRoundBox(s\Vertical, a0 + 1, s\A - 2, 1, s\T - 2, MinD(*t\Value[#RadValue_Radius], 3))
      FillPath()
    EndIf
    If *g\Disabled
      Arrow = *t\Color[#RadColor_TextDisabled]
    Else
      Arrow = *t\Color[#RadColor_Text]
    EndIf
    c = a0 + s\A / 2
    If s\Vertical
      If i = 1 : Dir = #RadDir_Up : Else : Dir = #RadDir_Down : EndIf
      DrawChevron(s\T / 2, c, s\T * 0.18, Dir, Arrow)
    Else
      If i = 1 : Dir = #RadDir_Left : Else : Dir = #RadDir_Right : EndIf
      DrawChevron(c, s\T / 2, s\T * 0.18, Dir, Arrow)
    EndIf
  Next

  ; barra
  If s\TrackLen > 0
    If *g\Disabled
      Thumb = *t\Color[#RadColor_BorderDisabled]
    ElseIf *g\PressPart = #ScrollPart_Thumb Or *g\HoverPart = #ScrollPart_Thumb
      Thumb = *t\Color[#RadColor_BorderHover]
    Else
      Thumb = *t\Color[#RadColor_Border]
    EndIf
    If *g\FrontColor <> -1 And *g\Disabled = #False : Thumb = *g\FrontColor : EndIf
    VectorSourceColor(Thumb)
    AxisRoundBox(s\Vertical, s\ThumbPos + 1, s\ThumbLen - 2, Pad, s\T - 2 * Pad, (s\T - 2 * Pad) / 2)
    FillPath()
  EndIf
EndProcedure

; Cambia el valor; devuelve #True si ha cambiado (y avisa con Change)
Procedure.i ScrollStep(*g.RadScrollBar, Delta)
  Protected Old = *g\State
  *g\State = *g\State + Delta
  ScrollClamp(*g)
  If *g\State <> Old
    Redraw(*g)
    If *g\Owner And *g\Notify
      *g\Notify(*g\Owner, *g\State)
    Else
      PostGadgetEvent(*g, #PB_EventType_Change)
    EndIf
    ProcedureReturn #True
  EndIf
  ProcedureReturn #False
EndProcedure

Procedure ScrollBarTimer(*g.RadScrollBar)
  Select *g\PressPart
    Case #ScrollPart_Arrow1, #ScrollPart_Arrow2
      ScrollStep(*g, *g\RepeatStep)
    Case #ScrollPart_Track1, #ScrollPart_Track2
      ; la página se repite mientras el ratón siga en la misma zona de la pista
      If ScrollHitTest(*g) = *g\PressPart
        ScrollStep(*g, *g\RepeatStep)
      EndIf
  EndSelect
EndProcedure

Procedure ScrollBarEvent(*g.RadScrollBar, Type)
  Protected s.ScrollGeom, Part, p.d, NewState, Old, Span.d, Free.d

  Select Type
    Case #PB_EventType_MouseMove
      If *g\PressPart = #ScrollPart_Thumb
        ScrollGeometry(*g, @s)
        Free = s\TrackLen - s\ThumbLen
        If Free > 0
          p    = ScrollMousePos(*g, @s) - *g\DragOffset - s\A
          Span = ScrollMaxState(*g) - *g\Minimum
          NewState = *g\Minimum + Round(ClampD(p / Free, 0, 1) * Span, #PB_Round_Nearest)
          ScrollStep(*g, NewState - *g\State)
        EndIf
      ElseIf *g\PressPart = #ScrollPart_None
        Part = ScrollHitTest(*g)
        If Part <> *g\HoverPart
          *g\HoverPart = Part
          Redraw(*g)
        EndIf
      EndIf

    Case #PB_EventType_MouseLeave
      If *g\PressPart = #ScrollPart_None And *g\HoverPart <> #ScrollPart_None
        *g\HoverPart = #ScrollPart_None
        Redraw(*g)
      EndIf

    Case #PB_EventType_LeftButtonDown
      Part = ScrollHitTest(*g)
      *g\PressPart = Part
      *g\HoverPart = Part
      Select Part
        Case #ScrollPart_Arrow1 : *g\RepeatStep = -MaxI(*g\LineStep, 1)
        Case #ScrollPart_Arrow2 : *g\RepeatStep = MaxI(*g\LineStep, 1)
        Case #ScrollPart_Track1 : *g\RepeatStep = -MaxI(*g\PageLength, 1)
        Case #ScrollPart_Track2 : *g\RepeatStep = MaxI(*g\PageLength, 1)
        Case #ScrollPart_Thumb
          ScrollGeometry(*g, @s)
          *g\DragOffset = ScrollMousePos(*g, @s) - s\ThumbPos
      EndSelect
      If Part <> #ScrollPart_Thumb And Part <> #ScrollPart_None
        ScrollStep(*g, *g\RepeatStep)
        StartRepeat(*g)
      EndIf
      Redraw(*g)

    Case #PB_EventType_LeftButtonUp
      StopRepeat()
      *g\PressPart = #ScrollPart_None
      *g\HoverPart = ScrollHitTest(*g)
      Redraw(*g)

    Case #PB_EventType_MouseWheel
      ScrollStep(*g, -GetGadgetAttribute(*g\Gadget, #PB_Canvas_WheelDelta) * WheelLines * MaxI(*g\LineStep, 1))
  EndSelect
EndProcedure

Procedure ScrollBarSetState(*g.RadScrollBar, State)
  *g\State = State
  ScrollClamp(*g)
EndProcedure

Procedure ScrollBarSetAttribute(*g.RadScrollBar, Attribute, Value)
  Select Attribute
    Case #PB_ScrollBar_Minimum    : *g\Minimum = Value
    Case #PB_ScrollBar_Maximum    : *g\Maximum = Value
    Case #PB_ScrollBar_PageLength : *g\PageLength = Value
  EndSelect
  ScrollClamp(*g)
EndProcedure

Procedure.i ScrollBarGetAttribute(*g.RadScrollBar, Attribute)
  Select Attribute
    Case #PB_ScrollBar_Minimum    : ProcedureReturn *g\Minimum
    Case #PB_ScrollBar_Maximum    : ProcedureReturn *g\Maximum
    Case #PB_ScrollBar_PageLength : ProcedureReturn *g\PageLength
  EndSelect
  ProcedureReturn 0
EndProcedure

Procedure.i RadScrollBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, PageLength, Flags = 0)
  Protected *g.RadScrollBar = AllocateStructure(RadScrollBar)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type         = #RadType_ScrollBar
  *g\Flags        = Flags
  *g\Minimum      = Minimum
  *g\Maximum      = Maximum
  *g\PageLength   = PageLength
  *g\State        = Minimum
  *g\Draw         = @ScrollBarDraw()
  *g\ShapesOnly = #True              ; sin texto: una sola pasada
  *g\OnEvent      = @ScrollBarEvent()
  *g\OnTimer      = @ScrollBarTimer()
  *g\SetState     = @ScrollBarSetState()
  *g\SetAttribute = @ScrollBarSetAttribute()
  *g\GetAttribute = @ScrollBarGetAttribute()
  *g\Filter       = @ChangeFilter()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height, 0, #False)
EndProcedure
