;==============================================================================
; Radget - RadSpinGadget
;------------------------------------------------------------------------------
; RadSpinGadget(#Gadget, x, y, Ancho, Alto, Mínimo, Máximo [, Flags])
;   #PB_Spin_Numeric    el texto muestra el valor; al escribir se actualiza
;                       el estado (solo dígitos, y signo si Mínimo < 0)
;   #PB_Spin_ReadOnly   el texto no se puede escribir (los botones sí funcionan)
; Estado: valor actual (entre Mínimo y Máximo)
; Texto: Get/SetGadgetText (sin #PB_Spin_Numeric lo pone el programa)
; Atributos: #PB_Spin_Minimum, #PB_Spin_Maximum
; Ratón: botones arriba/abajo (con repetición), rueda, edición del texto.
; Teclado: flechas arriba/abajo; el resto edita el texto.
;   Con #PB_Spin_Numeric, al perder el foco o pulsar Intro el valor se ajusta
;   a los límites y el texto se rehace.
; Eventos: #PB_EventType_Up / #PB_EventType_Down (botones, rueda, flechas)
;          #PB_EventType_Change (al escribir)
; SetGadgetColor: FrontColor = texto, BackColor = fondo del campo
;==============================================================================

Structure RadSpin Extends RadGadget
  EditData.RadEdit
  Minimum.i
  Maximum.i
  HoverPart.i         ; 0 = nada / texto, 1 = arriba, 2 = abajo
  PressPart.i
EndStructure

#SpinPart_None = 0
#SpinPart_Up   = 1
#SpinPart_Down = 2

Procedure.d SpinButtonWidth(*g.RadSpin)
  ProcedureReturn Round(MinD(MaxD(16, *g\Height * 0.75), *g\Width / 2), #PB_Round_Nearest)
EndProcedure

Procedure.i SpinHitTest(*g.RadSpin)
  Protected B.d = SpinButtonWidth(*g)
  If MouseInside(*g) = #False Or CanvasMouseX(*g) < *g\Width - B
    ProcedureReturn #SpinPart_None
  EndIf
  If CanvasMouseY(*g) < *g\Height / 2
    ProcedureReturn #SpinPart_Up
  EndIf
  ProcedureReturn #SpinPart_Down
EndProcedure

Procedure SpinDraw(*g.RadSpin, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected B.d = SpinButtonWidth(*g), bw.d = *t\Value[#RadValue_BorderWidth]
  Protected PadX.d = *t\Value[#RadValue_PaddingX] * 0.7, r.d = *t\Value[#RadValue_Radius]
  Protected Field, Border, Arrow, i, Part, y0.d, h2.d, BorderWidth.d = bw

  DrawBackground(*t\Color[#RadColor_WindowBack], Width, Height)

  If *g\Disabled
    Field  = *t\Color[#RadColor_ControlDisabled]
    Border = *t\Color[#RadColor_BorderDisabled]
    Arrow  = *t\Color[#RadColor_TextDisabled]
  Else
    Field = *t\Color[#RadColor_Field]
    If *g\BackColor <> -1 : Field = *g\BackColor : EndIf
    If *g\Focused
      Border = *t\Color[#RadColor_FocusRing]
      BorderWidth = *t\Value[#RadValue_FocusWidth]
    ElseIf *g\Hover
      Border = *t\Color[#RadColor_BorderHover]
    Else
      Border = *t\Color[#RadColor_Border]
    EndIf
    Arrow = *t\Color[#RadColor_Text]
  EndIf
  DrawRoundBox(0, 0, Width, Height, r, Field, Border, BorderWidth)

  ; botones
  h2 = (Height - 2 * BorderWidth) / 2
  For i = 1 To 2
    If i = 1 : Part = #SpinPart_Up : y0 = BorderWidth : Else : Part = #SpinPart_Down : y0 = BorderWidth + h2 : EndIf
    If ShapePass() And *g\Disabled = #False And (*g\PressPart = Part Or *g\HoverPart = Part)
      If *g\PressPart = Part
        VectorSourceColor(*t\Color[#RadColor_ControlPressed])
      Else
        VectorSourceColor(*t\Color[#RadColor_ControlHover])
      EndIf
      PathRoundBox(Width - B, y0 + 1, B - BorderWidth - 1, h2 - 2, MinD(r, 3))
      FillPath()
    EndIf
    If i = 1
      DrawChevron(Width - B / 2 - BorderWidth / 2, y0 + h2 / 2 + 0.5, MinD(B * 0.2, h2 * 0.35), #RadDir_Up, Arrow)
    Else
      DrawChevron(Width - B / 2 - BorderWidth / 2, y0 + h2 / 2 - 0.5, MinD(B * 0.2, h2 * 0.35), #RadDir_Down, Arrow)
    EndIf
  Next

  EditDraw(*g, @*g\EditData, *t, PadX, Width - B - 2, Height, GadgetTextColor(*g, *t))
EndProcedure

Procedure.i SpinClamp(*g.RadSpin, Value)
  ProcedureReturn ClampI(Value, MinI(*g\Minimum, *g\Maximum), MaxI(*g\Minimum, *g\Maximum))
EndProcedure

; Con #PB_Spin_Numeric rehace el texto a partir del estado
Procedure SpinSync(*g.RadSpin, CaretAtEnd = #True)
  If *g\Flags & #PB_Spin_Numeric
    *g\Text$ = Str(*g\State)
    EditReset(*g, @*g\EditData, CaretAtEnd)
  EndIf
EndProcedure

; Sube (Dir = 1) o baja (Dir = -1) y avisa con Up/Down
Procedure SpinStep(*g.RadSpin, Dir)
  *g\State = SpinClamp(*g, *g\State + Dir)
  SpinSync(*g)
  Redraw(*g)
  If Dir > 0
    PostGadgetEvent(*g, #PB_EventType_Up)
  Else
    PostGadgetEvent(*g, #PB_EventType_Down)
  EndIf
EndProcedure

; Al escribir: con #PB_Spin_Numeric el estado sigue al texto
Procedure SpinChanged(*g.RadSpin)
  If *g\Flags & #PB_Spin_Numeric
    *g\State = SpinClamp(*g, Val(*g\Text$))
  EndIf
  PostGadgetEvent(*g, #PB_EventType_Change)
EndProcedure

; Ajusta el texto escrito a los límites (al perder el foco o con Intro)
Procedure SpinCommit(*g.RadSpin)
  If *g\Flags & #PB_Spin_Numeric
    If *g\Text$ <> Str(*g\State)
      SpinSync(*g)
      Redraw(*g)
    EndIf
  EndIf
EndProcedure

Procedure SpinTimer(*g.RadSpin)
  If *g\PressPart <> #SpinPart_None And SpinHitTest(*g) = *g\PressPart
    If *g\PressPart = #SpinPart_Up : SpinStep(*g, 1) : Else : SpinStep(*g, -1) : EndIf
  EndIf
EndProcedure

Procedure SpinEvent(*g.RadSpin, Type)
  Protected *e.RadEdit = @*g\EditData, Part
  Select Type
    Case #PB_EventType_MouseEnter
      *g\Hover = #True : Redraw(*g)

    Case #PB_EventType_MouseLeave
      *g\Hover = #False
      If *g\PressPart = #SpinPart_None : *g\HoverPart = #SpinPart_None : EndIf
      Redraw(*g)

    Case #PB_EventType_MouseMove
      EditUpdateCursor(*g, *e)
      If *e\Dragging
        EditMouseMove(*g, *e)
      ElseIf *g\PressPart = #SpinPart_None
        Part = SpinHitTest(*g)
        If Part <> *g\HoverPart : *g\HoverPart = Part : Redraw(*g) : EndIf
      EndIf

    Case #PB_EventType_LeftButtonDown
      Part = SpinHitTest(*g)
      If Part = #SpinPart_None
        EditMouseDown(*g, *e)
      Else
        If *g\Focused = #False : *e\MouseFocus = #True : SetActiveGadget(*g\Gadget) : EndIf
        *g\PressPart = Part
        If Part = #SpinPart_Up : SpinStep(*g, 1) : Else : SpinStep(*g, -1) : EndIf
        StartRepeat(*g)
        Redraw(*g)
      EndIf

    Case #PB_EventType_LeftButtonUp
      StopRepeat()
      EditMouseUp(*g, *e)
      If *g\PressPart <> #SpinPart_None
        *g\PressPart = #SpinPart_None
        *g\HoverPart = SpinHitTest(*g)
        Redraw(*g)
      EndIf

    Case #PB_EventType_LeftDoubleClick
      If SpinHitTest(*g) = #SpinPart_None : EditDoubleClick(*g, *e) : EndIf

    Case #PB_EventType_RightClick
      If SpinHitTest(*g) = #SpinPart_None : EditContextMenu(*g, *e) : EndIf

    Case #PB_EventType_MouseWheel
      If GetGadgetAttribute(*g\Gadget, #PB_Canvas_WheelDelta) > 0
        SpinStep(*g, 1)
      Else
        SpinStep(*g, -1)
      EndIf

    Case #PB_EventType_KeyDown
      Select GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
        Case #PB_Shortcut_Up     : SpinStep(*g, 1)
        Case #PB_Shortcut_Down   : SpinStep(*g, -1)
        Case #PB_Shortcut_Return : SpinCommit(*g)
        Default                  : EditKeyDown(*g, *e)
      EndSelect

    Case #PB_EventType_Input
      EditInput(*g, *e)

    Case #PB_EventType_Focus
      EditFocus(*g, *e, #True)

    Case #PB_EventType_LostFocus
      SpinCommit(*g)
      EditFocus(*g, *e, #False)
  EndSelect
EndProcedure

Procedure SpinSetState(*g.RadSpin, State)
  *g\State = SpinClamp(*g, State)
  SpinSync(*g)
EndProcedure

Procedure SpinSetText(*g.RadSpin, Text$)
  EditReset(*g, @*g\EditData, #True)
EndProcedure

Procedure SpinSetAttribute(*g.RadSpin, Attribute, Value)
  Select Attribute
    Case #PB_Spin_Minimum : *g\Minimum = Value
    Case #PB_Spin_Maximum : *g\Maximum = Value
  EndSelect
  SpinSetState(*g, *g\State)
EndProcedure

Procedure.i SpinGetAttribute(*g.RadSpin, Attribute)
  Select Attribute
    Case #PB_Spin_Minimum : ProcedureReturn *g\Minimum
    Case #PB_Spin_Maximum : ProcedureReturn *g\Maximum
  EndSelect
  ProcedureReturn 0
EndProcedure

Procedure.i RadSpinGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags = 0)
  Protected *g.RadSpin = AllocateStructure(RadSpin)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type         = #RadType_Spin
  *g\Flags        = Flags
  *g\Minimum      = Minimum
  *g\Maximum      = Maximum
  *g\State        = Minimum
  *g\Focusable    = #True
  *g\Edit         = @*g\EditData
  *g\EditData\ReadOnly = Bool(Flags & #PB_Spin_ReadOnly)
  If Flags & #PB_Spin_Numeric
    If MinI(Minimum, Maximum) < 0
      *g\EditData\Numeric = 2
    Else
      *g\EditData\Numeric = 1
    EndIf
  EndIf
  *g\EditData\Changed = @SpinChanged()
  SpinSync(*g)
  *g\Draw         = @SpinDraw()
  *g\OnEvent      = @SpinEvent()
  *g\OnTimer      = @SpinTimer()
  *g\SetState     = @SpinSetState()
  *g\SetText      = @SpinSetText()
  *g\SetAttribute = @SpinSetAttribute()
  *g\GetAttribute = @SpinGetAttribute()
  *g\Filter       = @ChangeFilter()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height)
EndProcedure
