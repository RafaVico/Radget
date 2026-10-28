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
  Shown.i             ; última marca dibujada (para desvanecerla al desmarcar)
EndStructure

; Tamaño del indicador (casilla, círculo de Option...) según la fuente
Procedure.d IndicatorSize(*g.RadGadget, *t.RadTheme, Height.d)
  ProcedureReturn MinD(Height - 2, Round(GadgetLineHeight(*g, *t) * 0.9, #PB_Round_Nearest))
EndProcedure

; Colores comunes del indicador de CheckBox / Option / Toggle. Fuera del estado
; deshabilitado se mezclan con los valores animados (ratón, pulsado, activado).
; TrackOff: borde marcado en apagado (pista del Toggle).
Procedure IndicatorColors(*g.RadGadget, *t.RadTheme, On, *Fill.Integer, *Border.Integer, *Mark.Integer, TrackOff = #False)
  Protected hv.d, dn.d, o.d, OffFill, OnFill, OffBorder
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
  Else
    hv = AnimGet(*g, #Anim_Hover)
    dn = AnimGet(*g, #Anim_Down)
    o  = AnimGet(*g, #Anim_On)
    OffFill = ColorLerp(ColorLerp(*t\Color[#RadColor_Control], *t\Color[#RadColor_ControlHover], hv), *t\Color[#RadColor_ControlPressed], dn)
    OnFill  = ColorLerp(ColorLerp(*t\Color[#RadColor_Accent], *t\Color[#RadColor_AccentHover], hv), *t\Color[#RadColor_AccentPressed], dn)
    If TrackOff
      OffBorder = *t\Color[#RadColor_BorderHover]
    Else
      OffBorder = ColorLerp(*t\Color[#RadColor_Border], *t\Color[#RadColor_BorderHover], hv)
    EndIf
    *Fill\i   = ColorLerp(OffFill, OnFill, o)
    *Border\i = ColorLerp(OffBorder, OnFill, o)
    *Mark\i   = ColorLerp(*t\Color[#RadColor_Text], *t\Color[#RadColor_AccentText], o)
  EndIf
EndProcedure

; Color con la opacidad multiplicada por f (0..1)
Procedure.i FadeColor(Color, f.d)
  ProcedureReturn RGBA(Red(Color), Green(Color), Blue(Color), Alpha(Color) * ClampD(f, 0, 1))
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
  Protected On = Bool(*g\State <> #PB_Checkbox_Unchecked), f.d

  by = (Height - s) / 2
  DrawBackground(GadgetBackColor(*g, *t), Width, Height)

  IndicatorColors(*g, *t, On, @Fill, @Border, @Mark)
  If *g\Focused And *g\Disabled = #False
    BorderWidth = *t\Value[#RadValue_FocusWidth]
    Border = ColorLerp(*t\Color[#RadColor_FocusRing], *t\Color[#RadColor_Text], AnimGet(*g, #Anim_On))
  EndIf
  DrawRoundBox(bx, by, s, s, MinD(*t\Value[#RadValue_Radius], s / 4), Fill, Border, BorderWidth)

  ; marca: aparece y se desvanece con la animación
  If *g\State <> #PB_Checkbox_Unchecked : *g\Shown = *g\State : EndIf
  If *g\Disabled
    f = Bool(On)
  Else
    f = AnimGet(*g, #Anim_On)
  EndIf
  If f > 0.01
    If *g\Shown = #PB_Checkbox_Inbetween
      If ShapePass()
        MovePathCursor(bx + s * 0.27, by + s / 2)
        AddPathLine(bx + s * 0.73, by + s / 2)
        VectorSourceColor(FadeColor(Mark, f))
        StrokePath(MaxD(s * 0.13, 1.5), #PB_Path_RoundEnd)
      EndIf
    Else
      DrawCheckMark(bx, by, s, FadeColor(Mark, f))
    EndIf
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
  *g\Animated  = #True
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height)
EndProcedure
