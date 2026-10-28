;==============================================================================
; Radget - RadToggleGadget (nuevo, sin equivalente estándar)
;------------------------------------------------------------------------------
; RadToggleGadget(#Gadget, x, y, Ancho, Alto, Texto$ [, Flags])
;   Interruptor deslizante con texto a la derecha.
;   Flags: #RadToggle_TextLeft  texto a la izquierda e interruptor a la derecha
; Estado: 0 / 1 (Get/SetGadgetState)
; Eventos: #PB_EventType_LeftClick (clic soltado dentro o Espacio)
; SetGadgetColor: FrontColor = texto, BackColor = fondo
;==============================================================================

Structure RadToggle Extends RadGadget
  Reserved.i
EndStructure

Procedure ToggleDraw(*g.RadToggle, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected th.d, tw.d, tx.d, ty.d, kr.d, kx.d, Gap.d = 8
  Protected Fill, Border, Knob, On = Bool(*g\State)
  Protected BorderWidth.d = *t\Value[#RadValue_BorderWidth]
  Protected TextLeft = Bool(*g\Flags & #RadToggle_TextLeft)

  th = MinD(Height - 2, Round(GadgetLineHeight(*g, *t) * 1.05, #PB_Round_Nearest))
  tw = Round(th * 1.85, #PB_Round_Nearest)
  ty = (Height - th) / 2
  If TextLeft : tx = Width - tw - 1 : Else : tx = 1 : EndIf

  DrawBackground(GadgetBackColor(*g, *t), Width, Height)

  IndicatorColors(*g, *t, On, @Fill, @Border, @Knob)
  If On = #False
    ; apagado: pista con borde marcado y botón del color del texto
    Border = *t\Color[#RadColor_BorderHover]
    If *g\Disabled : Border = *t\Color[#RadColor_BorderDisabled] : EndIf
  EndIf
  If *g\Focused And *g\Disabled = #False
    BorderWidth = *t\Value[#RadValue_FocusWidth]
    If On : Border = *t\Color[#RadColor_Text] : Else : Border = *t\Color[#RadColor_FocusRing] : EndIf
  EndIf
  DrawRoundBox(tx, ty, tw, th, th / 2, Fill, Border, BorderWidth)

  kr = th / 2 - MaxD(3, BorderWidth + 2)
  If On
    kx = tx + tw - th / 2
  Else
    kx = tx + th / 2
  EndIf
  If ShapePass()
    AddPathCircle(kx, ty + th / 2, kr)
    VectorSourceColor(Knob)
    FillPath()
  EndIf

  ApplyFont(*g, *t)
  If TextLeft
    DrawTextBox(*g\Text$, 0, 0, tx - Gap, Height, #RadAlign_Left, GadgetTextColor(*g, *t))
  Else
    DrawTextBox(*g\Text$, tx + tw + Gap, 0, Width - (tx + tw + Gap), Height, #RadAlign_Left, GadgetTextColor(*g, *t))
  EndIf
EndProcedure

Procedure ToggleActivate(*g.RadToggle)
  *g\State = Bool(*g\State = 0)
EndProcedure

Procedure ToggleSetState(*g.RadToggle, State)
  *g\State = Bool(State)
EndProcedure

Procedure.i RadToggleGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Protected *g.RadToggle = AllocateStructure(RadToggle)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type      = #RadType_Toggle
  *g\Text$     = Text$
  *g\Flags     = Flags
  *g\Focusable = #True
  *g\Draw      = @ToggleDraw()
  *g\OnEvent   = @ClickableEvent()
  *g\Activate  = @ToggleActivate()
  *g\SetState  = @ToggleSetState()
  *g\Filter    = @ClickFilter()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height)
EndProcedure
