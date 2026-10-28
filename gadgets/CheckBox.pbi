;==============================================================================
; Radget - RadCheckBoxGadget
;------------------------------------------------------------------------------
; RadCheckBoxGadget(#Gadget, x, y, Ancho, Alto, Texto$ [, Flags])
;   #PB_CheckBox_Right       texto alineado a la derecha
;   #PB_CheckBox_Center      texto centrado
;   #PB_CheckBox_ThreeState  admite el estado #PB_Checkbox_Inbetween
;                            (como en el estándar, solo se pone por código;
;                             al hacer clic pasa a marcado)
; Estados: #PB_Checkbox_Unchecked, #PB_Checkbox_Checked, #PB_Checkbox_Inbetween
; Eventos: #PB_EventType_LeftClick (clic soltado dentro o Espacio)
; SetGadgetColor: FrontColor = texto, BackColor = fondo
;==============================================================================

Structure RadCheckBox Extends RadGadget
  Reserved.i
EndStructure

; Tamaño del indicador (casilla, círculo de Option...) según la fuente
Procedure.d IndicatorSize(*g.RadGadget, *t.RadTheme, Height.d)
  ProcedureReturn MinD(Height - 2, Round(GadgetLineHeight(*g, *t) * 0.9, #PB_Round_Nearest))
EndProcedure

; Colores comunes del indicador de CheckBox / Option / Toggle
Procedure IndicatorColors(*g.RadGadget, *t.RadTheme, On, *Fill.Integer, *Border.Integer, *Mark.Integer)
  Protected Down = Bool((*g\Pressed And *g\Hover) Or *g\KeyPressed)
  If *g\Disabled
    If On
      *Fill\i   = *t\Color[#RadColor_BorderDisabled]
      *Border\i = *t\Color[#RadColor_BorderDisabled]
      *Mark\i   = *t\Color[#RadColor_ControlDisabled]
    Else
      *Fill\i   = *t\Color[#RadColor_ControlDisabled]
      *Border\i = *t\Color[#RadColor_BorderDisabled]
      *Mark\i   = *t\Color[#RadColor_TextDisabled]
    EndIf
  ElseIf On
    If Down
      *Fill\i = *t\Color[#RadColor_AccentPressed]
    ElseIf *g\Hover
      *Fill\i = *t\Color[#RadColor_AccentHover]
    Else
      *Fill\i = *t\Color[#RadColor_Accent]
    EndIf
    *Border\i = *Fill\i
    *Mark\i   = *t\Color[#RadColor_AccentText]
  Else
    If Down
      *Fill\i = *t\Color[#RadColor_ControlPressed]
    ElseIf *g\Hover
      *Fill\i = *t\Color[#RadColor_ControlHover]
    Else
      *Fill\i = *t\Color[#RadColor_Control]
    EndIf
    If *g\Hover
      *Border\i = *t\Color[#RadColor_BorderHover]
    Else
      *Border\i = *t\Color[#RadColor_Border]
    EndIf
    *Mark\i = *t\Color[#RadColor_Text]
  EndIf
EndProcedure

; Alineación del texto según los flags de CheckBox
Procedure.i CheckBoxAlign(Flags)
  If Flags & #PB_CheckBox_Right  : ProcedureReturn #RadAlign_Right  : EndIf
  If Flags & #PB_CheckBox_Center : ProcedureReturn #RadAlign_Center : EndIf
  ProcedureReturn #RadAlign_Left
EndProcedure

Procedure CheckBoxDraw(*g.RadCheckBox, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected s.d = IndicatorSize(*g, *t, Height), bx.d = 1, by.d
  Protected Gap.d = 6, Fill, Border, Mark
  Protected BorderWidth.d = *t\Value[#RadValue_BorderWidth]
  Protected On = Bool(*g\State <> #PB_Checkbox_Unchecked)

  by = (Height - s) / 2
  DrawBackground(GadgetBackColor(*g, *t), Width, Height)

  IndicatorColors(*g, *t, On, @Fill, @Border, @Mark)
  If *g\Focused And *g\Disabled = #False
    BorderWidth = *t\Value[#RadValue_FocusWidth]
    If On : Border = *t\Color[#RadColor_Text] : Else : Border = *t\Color[#RadColor_FocusRing] : EndIf
  EndIf
  DrawRoundBox(bx, by, s, s, MinD(*t\Value[#RadValue_Radius], s / 4), Fill, Border, BorderWidth)

  If *g\State = #PB_Checkbox_Checked
    DrawCheckMark(bx, by, s, Mark)
  ElseIf *g\State = #PB_Checkbox_Inbetween And ShapePass()
    MovePathCursor(bx + s * 0.27, by + s / 2)
    AddPathLine(bx + s * 0.73, by + s / 2)
    VectorSourceColor(Mark)
    StrokePath(MaxD(s * 0.13, 1.5), #PB_Path_RoundEnd)
  EndIf

  ApplyFont(*g, *t)
  DrawTextBox(*g\Text$, bx + s + Gap, 0, Width - (bx + s + Gap), Height, CheckBoxAlign(*g\Flags), GadgetTextColor(*g, *t))
EndProcedure

Procedure CheckBoxActivate(*g.RadCheckBox)
  If *g\State = #PB_Checkbox_Checked
    *g\State = #PB_Checkbox_Unchecked
  Else
    *g\State = #PB_Checkbox_Checked     ; desde desmarcado o intermedio
  EndIf
EndProcedure

Procedure CheckBoxSetState(*g.RadCheckBox, State)
  Select State
    Case #PB_Checkbox_Unchecked : *g\State = #PB_Checkbox_Unchecked
    Case #PB_Checkbox_Inbetween
      If *g\Flags & #PB_CheckBox_ThreeState
        *g\State = #PB_Checkbox_Inbetween
      Else
        *g\State = #PB_Checkbox_Checked
      EndIf
    Default : *g\State = #PB_Checkbox_Checked
  EndSelect
EndProcedure

Procedure.i RadCheckBoxGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Protected *g.RadCheckBox = AllocateStructure(RadCheckBox)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type      = #RadType_CheckBox
  *g\Text$     = Text$
  *g\Flags     = Flags
  *g\Focusable = #True
  *g\Draw      = @CheckBoxDraw()
  *g\OnEvent   = @ClickableEvent()
  *g\Activate  = @CheckBoxActivate()
  *g\SetState  = @CheckBoxSetState()
  *g\Filter    = @ClickFilter()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height)
EndProcedure
