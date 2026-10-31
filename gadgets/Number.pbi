;==============================================================================
; Radget - RadNumberGadget (nuevo: campo numérico con etiqueta)
;------------------------------------------------------------------------------
; RadNumberGadget(#Gadget, x, y, Ancho, Alto, Mínimo.d, Máximo.d [, Decimales [, Flags]])
;   Campo para valores con decimales, como los de un inspector de propiedades
;   ("X 4.00"). Se escribe el valor, o se arrastra la etiqueta en horizontal:
;   cada píxel suma o resta un paso (Mayús: x0.1, más fino; Ctrl, Cmd en macOS:
;   x10, más rápido).
;   Rueda y flechas arriba/abajo: ± un paso.
; RadSetNumberLabel(#G, Etiqueta$ [, Color])   etiqueta a la izquierda ("X", "Ancho"...)
;   Color = #PB_Default: texto secundario del tema.
; RadSetNumberStep(#G, Paso.d)                 por defecto 1 (sin decimales) o 0.1
; RadSetGadgetValue(#G, Valor.d) / RadGetGadgetValue(#G)  valor con decimales
; Estado (Get/SetGadgetState): el valor redondeado a entero.
; Texto (Get/SetGadgetText): el valor como texto.
; Eventos: #PB_EventType_Change cuando cambia el valor (al arrastrar, con la
;   rueda o las flechas, y al confirmar lo escrito con Intro o al salir),
;   #PB_EventType_Focus, #PB_EventType_LostFocus.
; SetGadgetColor: FrontColor = texto, BackColor = fondo del campo
;==============================================================================

Structure RadNumber Extends RadGadget
  EditData.RadEdit
  Value.d
  Minimum.d
  Maximum.d
  Decimals.i
  StepSize.d
  Label$
  LabelColor.i        ; -1 = texto secundario del tema
  LabelW.d            ; ancho de la zona de la etiqueta (último dibujado)
  Dragging.i
  DragX.d
  DragValue.d
  CursorLabel.i       ; el cursor muestra las flechas de arrastre
EndStructure

Procedure.s NumberFormat(*g.RadNumber, Value.d)
  ProcedureReturn StrD(Value, *g\Decimals)
EndProcedure

Procedure.d NumberClamp(*g.RadNumber, Value.d)
  ProcedureReturn ClampD(Value, MinD(*g\Minimum, *g\Maximum), MaxD(*g\Minimum, *g\Maximum))
EndProcedure

; Pone el valor; Notify: avisa con Change si ha cambiado
Procedure NumberSetValue(*g.RadNumber, Value.d, Notify)
  Protected Old.d = *g\Value
  Value = NumberClamp(*g, ValD(StrD(Value, *g\Decimals)))     ; redondeado a los decimales
  *g\Value = Value
  *g\Text$ = NumberFormat(*g, Value)
  EditReset(*g, @*g\EditData, #True)
  If Notify And Value <> Old : PostGadgetEvent(*g, #PB_EventType_Change) : EndIf
EndProcedure

; Confirma lo escrito (Intro o al perder el foco)
Procedure NumberCommit(*g.RadNumber)
  Protected v.d = *g\Value
  If Trim(*g\Text$) <> "" : v = ValD(*g\Text$) : EndIf
  NumberSetValue(*g, v, #True)
  Redraw(*g)
EndProcedure

Procedure.d NumberStepFactor(*g.RadNumber)
  Protected m = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Modifiers)
  ; Mayús: más fino; Ctrl (Cmd en macOS): más rápido. Como el PropertyGadget nativo.
  If m & #PB_Canvas_Shift : ProcedureReturn 0.1 : EndIf
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    If m & #PB_Canvas_Command : ProcedureReturn 10 : EndIf
  CompilerElse
    If m & #PB_Canvas_Control : ProcedureReturn 10 : EndIf
  CompilerEndIf
  ProcedureReturn 1
EndProcedure

; Paso efectivo (con los modificadores)
Procedure.d NumberStep(*g.RadNumber)
  Protected f.d = NumberStepFactor(*g)
  ProcedureReturn *g\StepSize * f
EndProcedure

Procedure NumberDraw(*g.RadNumber, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected bw.d = *t\Value[#RadValue_BorderWidth], BorderWidth.d = bw, r.d = *t\Value[#RadValue_Radius]
  Protected PadX.d = *t\Value[#RadValue_PaddingX] * 0.7, Field, Border, LabelColor

  DrawBackground(ParentBack(*g), Width, Height)
  If *g\Disabled
    Field  = *t\Color[#RadColor_ControlDisabled]
    Border = *t\Color[#RadColor_BorderDisabled]
    LabelColor = *t\Color[#RadColor_TextDisabled]
  Else
    Field = *t\Color[#RadColor_Field]
    If *g\BackColor <> -1 : Field = *g\BackColor : EndIf
    If *g\Focused
      Border = *t\Color[#RadColor_FocusRing] : BorderWidth = *t\Value[#RadValue_FocusWidth]
    ElseIf *g\Hover Or *g\Dragging
      Border = *t\Color[#RadColor_BorderHover]
    Else
      Border = *t\Color[#RadColor_Border]
    EndIf
    LabelColor = *t\Color[#RadColor_TextMuted]
    If *g\LabelColor <> -1 : LabelColor = *g\LabelColor : EndIf
  EndIf
  DrawRoundBox(0, 0, Width, Height, r, Field, Border, BorderWidth)

  ApplyFont(*g, *t)
  *g\LabelW = 0
  If *g\Label$ <> ""
    *g\LabelW = TextW(*g\Label$) + PadX + 6
    DrawTextBox(*g\Label$, PadX, 0, *g\LabelW - PadX, Height, #RadAlign_Left, LabelColor)
  EndIf
  EditDraw(*g, @*g\EditData, *t, MaxD(*g\LabelW, PadX), Width - PadX, Height, GadgetTextColor(*g, *t))
EndProcedure

Procedure.i NumberOnLabel(*g.RadNumber)
  Protected x.d = CanvasMouseX(*g)
  ProcedureReturn Bool(*g\Label$ <> "" And MouseInside(*g) And x < *g\LabelW)
EndProcedure

Procedure NumberUpdateCursor(*g.RadNumber)
  Protected Want = Bool(NumberOnLabel(*g) Or *g\Dragging)
  If Want
    If *g\CursorLabel = #False
      SetGadgetAttribute(*g\Gadget, #PB_Canvas_Cursor, #PB_Cursor_LeftRight)
      *g\CursorLabel = #True
      *g\EditData\IBeam = #False
    EndIf
  Else
    If *g\CursorLabel
      SetGadgetAttribute(*g\Gadget, #PB_Canvas_Cursor, #PB_Cursor_Default)
      *g\CursorLabel = #False
    EndIf
    EditUpdateCursor(*g, @*g\EditData)
  EndIf
EndProcedure

Procedure NumberEvent(*g.RadNumber, Type)
  Protected *e.RadEdit = @*g\EditData, Key, Delta.d
  Select Type
    Case #PB_EventType_MouseEnter
      *g\Hover = #True : Redraw(*g)

    Case #PB_EventType_MouseLeave
      *g\Hover = #False : Redraw(*g)

    Case #PB_EventType_MouseMove
      NumberUpdateCursor(*g)
      If *g\Dragging
        Delta = Round(CanvasMouseX(*g) - *g\DragX, #PB_Round_Nearest)
        Delta = Delta * NumberStep(*g)
        NumberSetValue(*g, *g\DragValue + Delta, #True)
        Redraw(*g)
      ElseIf *e\Dragging
        EditMouseMove(*g, *e)
      EndIf

    Case #PB_EventType_LeftButtonDown
      If NumberOnLabel(*g)
        If *g\Focused = #False : *e\MouseFocus = #True : SetActiveGadget(*g\Gadget) : EndIf
        If Trim(*g\Text$) <> NumberFormat(*g, *g\Value) : NumberCommit(*g) : EndIf
        *g\Dragging  = #True
        *g\DragX     = CanvasMouseX(*g)
        *g\DragValue = *g\Value
        Redraw(*g)
      Else
        EditMouseDown(*g, *e)
      EndIf

    Case #PB_EventType_LeftButtonUp
      If *g\Dragging
        *g\Dragging = #False
        NumberUpdateCursor(*g)
        Redraw(*g)
      Else
        EditMouseUp(*g, *e)
      EndIf

    Case #PB_EventType_LeftDoubleClick
      If NumberOnLabel(*g) = #False : EditDoubleClick(*g, *e) : EndIf

    Case #PB_EventType_RightClick
      If NumberOnLabel(*g) = #False : EditContextMenu(*g, *e) : EndIf

    Case #PB_EventType_MouseWheel
      If *e\ReadOnly = #False
        If GetGadgetAttribute(*g\Gadget, #PB_Canvas_WheelDelta) > 0
          NumberSetValue(*g, *g\Value + NumberStep(*g), #True)
        Else
          NumberSetValue(*g, *g\Value - NumberStep(*g), #True)
        EndIf
        Redraw(*g)
      EndIf

    Case #PB_EventType_KeyDown
      Key = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
      Select Key
        Case #PB_Shortcut_Up
          NumberSetValue(*g, *g\Value + NumberStep(*g), #True) : Redraw(*g)
        Case #PB_Shortcut_Down
          NumberSetValue(*g, *g\Value - NumberStep(*g), #True) : Redraw(*g)
        Case #PB_Shortcut_Return
          NumberCommit(*g)
          EditSelectAll(*g, *e) : Redraw(*g)
        Case #PB_Shortcut_Escape
          NumberSetValue(*g, *g\Value, #False) : Redraw(*g)
        Default
          EditKeyDown(*g, *e)
      EndSelect

    Case #PB_EventType_Input
      EditInput(*g, *e)

    Case #PB_EventType_Focus
      EditFocus(*g, *e, #True)

    Case #PB_EventType_LostFocus
      NumberCommit(*g)
      EditFocus(*g, *e, #False)
  EndSelect
EndProcedure

Procedure NumberTyped(*g.RadNumber)
  ; lo escrito se confirma con Intro o al salir (NumberCommit)
EndProcedure

Procedure NumberSetState(*g.RadNumber, State)
  NumberSetValue(*g, State, #False)
EndProcedure

Procedure.i NumberGetState(*g.RadNumber)
  ProcedureReturn Round(*g\Value, #PB_Round_Nearest)
EndProcedure

Procedure NumberSetText(*g.RadNumber, Text$)
  NumberSetValue(*g, ValD(Text$), #False)
EndProcedure

Procedure NumberSetAttribute(*g.RadNumber, Attribute, Value)
  Select Attribute
    Case #PB_Spin_Minimum : *g\Minimum = Value
    Case #PB_Spin_Maximum : *g\Maximum = Value
  EndSelect
  NumberSetValue(*g, *g\Value, #False)
EndProcedure

Procedure.i NumberGetAttribute(*g.RadNumber, Attribute)
  Select Attribute
    Case #PB_Spin_Minimum : ProcedureReturn *g\Minimum
    Case #PB_Spin_Maximum : ProcedureReturn *g\Maximum
  EndSelect
  ProcedureReturn 0
EndProcedure

;--- API pública ---------------------------------------------------------------

Procedure RadSetNumberLabel(Gadget, Label$, Color = #PB_Default)
  Protected *g.RadNumber = GetRad(Gadget)
  If *g And *g\Type = #RadType_Number
    *g\Label$ = Label$
    If Color = #PB_Default : *g\LabelColor = -1 : Else : *g\LabelColor = ToRGBA(Color) : EndIf
    Redraw(*g)
  EndIf
EndProcedure

Procedure RadSetNumberStep(Gadget, StepSize.d)
  Protected *g.RadNumber = GetRad(Gadget)
  If *g And *g\Type = #RadType_Number And StepSize > 0 : *g\StepSize = StepSize : EndIf
EndProcedure

Procedure RadSetGadgetValue(Gadget, Value.d)
  Protected *g.RadNumber = GetRad(Gadget)
  If *g And *g\Type = #RadType_Number
    NumberSetValue(*g, Value, #False)
    Redraw(*g)
  ElseIf *g
    RadSetGadgetState(Gadget, Round(Value, #PB_Round_Nearest))
  Else
    SetGadgetState(Gadget, Round(Value, #PB_Round_Nearest))
  EndIf
EndProcedure

Procedure.d RadGetGadgetValue(Gadget)
  Protected *g.RadNumber = GetRad(Gadget)
  If *g And *g\Type = #RadType_Number : ProcedureReturn *g\Value : EndIf
  If *g : ProcedureReturn RadGetGadgetState(Gadget) : EndIf
  ProcedureReturn GetGadgetState(Gadget)
EndProcedure

Procedure.i RadNumberGadget(Gadget, x, y, Width, Height, Minimum.d, Maximum.d, Decimals = 2, Flags = 0)
  Protected *g.RadNumber = AllocateStructure(RadNumber)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type       = #RadType_Number
  *g\Flags      = Flags
  *g\Minimum    = Minimum
  *g\Maximum    = Maximum
  *g\Decimals   = ClampI(Decimals, 0, 10)
  *g\LabelColor = -1
  If *g\Decimals = 0 : *g\StepSize = 1 : Else : *g\StepSize = 0.1 : EndIf
  *g\Focusable  = #True
  *g\Edit       = @*g\EditData
  If *g\Decimals > 0
    *g\EditData\Numeric = 3
  ElseIf MinD(Minimum, Maximum) < 0
    *g\EditData\Numeric = 2
  Else
    *g\EditData\Numeric = 1
  EndIf
  *g\EditData\Changed = @NumberTyped()
  *g\Value = NumberClamp(*g, 0)
  *g\Text$ = NumberFormat(*g, *g\Value)
  EditReset(*g, @*g\EditData, #True)
  *g\Draw         = @NumberDraw()
  *g\OnEvent      = @NumberEvent()
  *g\SetState     = @NumberSetState()
  *g\GetState     = @NumberGetState()
  *g\SetText      = @NumberSetText()
  *g\SetAttribute = @NumberSetAttribute()
  *g\GetAttribute = @NumberGetAttribute()
  *g\Filter       = @EditEventFilter()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height)
EndProcedure
