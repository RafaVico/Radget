;==============================================================================
; Radget - RadButtonGadget
;------------------------------------------------------------------------------
; Equivalente a ButtonGadget(). Flags soportados:
;   #PB_Button_Left, #PB_Button_Right  alineación del texto (centrado por defecto)
;   #PB_Button_Default                 botón por defecto (color de acento)
;   #PB_Button_Toggle                  botón conmutable (Get/SetGadgetState)
;   #PB_Button_MultiLine               (pendiente, fase 1)
; Eventos: #PB_EventType_LeftClick (ratón, Espacio o Intro)
;==============================================================================

Structure RadButton Extends RadGadget
  ImageID.i           ; reservado: icono (fase 1)
EndStructure

Procedure ButtonDraw(*g.RadButton, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected Accent = Bool(*g\Flags & #PB_Button_Default)
  Protected Down   = Bool((*g\Pressed And *g\Hover) Or *g\KeyPressed)
  Protected Fill, Border, TextColor, Align
  Protected BorderWidth.d = *t\Value[#RadValue_BorderWidth]
  Protected PadX.d = *t\Value[#RadValue_PaddingX]

  If (*g\Flags & #PB_Button_Toggle) And *g\State
    Accent = #True
  EndIf

  DrawBackground(*t\Color[#RadColor_WindowBack], Width, Height)

  If *g\Disabled
    Fill      = *t\Color[#RadColor_ControlDisabled]
    Border    = *t\Color[#RadColor_BorderDisabled]
    TextColor = *t\Color[#RadColor_TextDisabled]
  ElseIf Accent
    If Down
      Fill = *t\Color[#RadColor_AccentPressed]
    ElseIf *g\Hover
      Fill = *t\Color[#RadColor_AccentHover]
    Else
      Fill = *t\Color[#RadColor_Accent]
    EndIf
    Border    = Fill
    TextColor = *t\Color[#RadColor_AccentText]
  Else
    If Down
      Fill = *t\Color[#RadColor_ControlPressed]
    ElseIf *g\Hover
      Fill = *t\Color[#RadColor_ControlHover]
    Else
      Fill = *t\Color[#RadColor_Control]
    EndIf
    If *g\Hover
      Border = *t\Color[#RadColor_BorderHover]
    Else
      Border = *t\Color[#RadColor_Border]
    EndIf
    TextColor = *t\Color[#RadColor_Text]
  EndIf

  ; colores fijados con SetGadgetColor()
  If *g\Disabled = #False
    If *g\BackColor  <> -1 : Fill      = *g\BackColor  : EndIf
    If *g\FrontColor <> -1 : TextColor = *g\FrontColor : EndIf
  EndIf

  ; foco: borde más grueso con el color de foco
  If *g\Focused And *g\Disabled = #False
    BorderWidth = *t\Value[#RadValue_FocusWidth]
    If Accent
      Border = *t\Color[#RadColor_Text]
    Else
      Border = *t\Color[#RadColor_FocusRing]
    EndIf
  EndIf

  DrawRoundBox(0, 0, Width, Height, *t\Value[#RadValue_Radius], Fill, Border, BorderWidth)

  If *g\Flags & #PB_Button_Left
    Align = #RadAlign_Left
  ElseIf *g\Flags & #PB_Button_Right
    Align = #RadAlign_Right
  Else
    Align = #RadAlign_Center
  EndIf

  ApplyFont(*g, *t)
  DrawTextBox(*g\Text$, PadX, 0, Width - 2 * PadX, Height, Align, TextColor)
EndProcedure

; Un botón estándar solo manda LeftClick, y solo si se suelta dentro
Procedure.i ButtonFilter(*g.RadButton, Type)
  If Type = #PB_EventType_LeftClick And *g\ClickValid
    ProcedureReturn Type
  EndIf
  ProcedureReturn #RadEventType_Ignored
EndProcedure

Procedure ButtonActivate(*g.RadButton)
  If *g\Flags & #PB_Button_Toggle
    *g\State = Bool(*g\State = 0)
  EndIf
EndProcedure

Procedure ButtonEvent(*g.RadButton, Type)
  Protected Key, Inside

  Select Type
    Case #PB_EventType_MouseEnter
      *g\Hover = #True
      Redraw(*g)

    Case #PB_EventType_MouseLeave
      *g\Hover = #False
      Redraw(*g)

    Case #PB_EventType_MouseMove
      If *g\Pressed
        Inside = MouseInside(*g)
        If Inside <> *g\Hover
          *g\Hover = Inside
          Redraw(*g)
        EndIf
      EndIf

    Case #PB_EventType_LeftButtonDown
      *g\Pressed = #True
      *g\Hover   = #True
      If *g\Focused = #False
        SetActiveGadget(*g\Gadget)
      EndIf
      Redraw(*g)

    Case #PB_EventType_LeftButtonUp
      Inside = MouseInside(*g)
      *g\ClickValid = Bool(*g\Pressed And Inside)
      If *g\ClickValid
        ButtonActivate(*g)
        ; el LeftClick del ratón lo genera el propio canvas (llega después)
      EndIf
      *g\Pressed = #False
      *g\Hover   = Inside
      Redraw(*g)

    Case #PB_EventType_KeyDown
      Key = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
      If Key = #PB_Shortcut_Space
        If *g\KeyPressed = #False
          *g\KeyPressed = #True
          Redraw(*g)
        EndIf
      ElseIf Key = #PB_Shortcut_Return
        ButtonActivate(*g)
        Redraw(*g)
        *g\ClickValid = #True
        PostGadgetEvent(*g, #PB_EventType_LeftClick)
      EndIf

    Case #PB_EventType_KeyUp
      Key = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
      If Key = #PB_Shortcut_Space And *g\KeyPressed
        *g\KeyPressed = #False
        ButtonActivate(*g)
        Redraw(*g)
        *g\ClickValid = #True
        PostGadgetEvent(*g, #PB_EventType_LeftClick)
      EndIf
  EndSelect
EndProcedure

Procedure.i RadButtonGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Protected *g.RadButton = AllocateStructure(RadButton)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type      = #RadType_Button
  *g\Text$     = Text$
  *g\Flags     = Flags
  *g\Focusable = #True
  *g\Draw      = @ButtonDraw()
  *g\OnEvent   = @ButtonEvent()
  *g\Filter    = @ButtonFilter()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height)
EndProcedure
