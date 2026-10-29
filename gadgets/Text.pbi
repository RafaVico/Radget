;==============================================================================
; Radget - RadTextGadget
;------------------------------------------------------------------------------
; RadTextGadget(#Gadget, x, y, Ancho, Alto, Texto$ [, Flags])
;   #PB_Text_Center, #PB_Text_Right   alineación horizontal
;   #PB_Text_Border                   borde alrededor del texto
; Con el estilo "Key" (RadSetGadgetStyle) se ve como la tecla de un atajo:
;   RadTextGadget(#G, x, y, 52, 22, "Ctrl B", #PB_Text_Border | #PB_Text_Center)
;   Como el estándar: el texto se parte en líneas si no cabe y respeta los
;   saltos de línea; empieza arriba.
; No recibe foco ni manda eventos (RadEventType() los ignora).
; SetGadgetColor: FrontColor = texto, BackColor = fondo
;==============================================================================

Structure RadText Extends RadGadget
  Reserved.i
EndStructure

Procedure TextDraw(*g.RadText, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected Back = GadgetBackColor(*g, *t), Align, Pad.d = 0, s.d, IconW.d
  ; estilo "Key" (tecla de un atajo): relleno con el color de los controles
  If *g\BackColor = -1 And FindString(" " + *g\Style$ + " ", " Key ")
    Back = *t\Color[#RadColor_Control]
  EndIf
  Protected NewList Lines.s()

  DrawBackground(ParentBack(*g), Width, Height)
  If *g\Flags & #PB_Text_Border
    Pad = *t\Value[#RadValue_BorderWidth] + 3
    DrawRoundBox(0, 0, Width, Height, *t\Value[#RadValue_Radius], Back, *t\Color[#RadColor_Border], *t\Value[#RadValue_BorderWidth])
  Else
    DrawBackground(Back, Width, Height)
  EndIf

  If *g\Flags & #PB_Text_Center
    Align = #RadAlign_Center
  ElseIf *g\Flags & #PB_Text_Right
    Align = #RadAlign_Right
  Else
    Align = #RadAlign_Left
  EndIf

  ApplyFont(*g, *t)
  ; icono a la izquierda, alineado con la primera línea
  s = IconSize(*g, @*g\Icon, *t)
  If s > 0
    DrawIcon(@*g\Icon, Pad, Pad + (LineHeight() - s) / 2, s, GadgetTextColor(*g, *t), *g\Disabled)
    IconW = s + 6
  EndIf
  WrapText(*g\Text$, Width - 2 * Pad - IconW, Lines())
  DrawTextLines(Lines(), Pad + IconW, Pad, Width - 2 * Pad - IconW, Height - 2 * Pad, Align, GadgetTextColor(*g, *t))
EndProcedure

Procedure.i RadTextGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Protected *g.RadText = AllocateStructure(RadText)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type   = #RadType_Text
  *g\Text$  = Text$
  *g\Flags  = Flags
  *g\Draw   = @TextDraw()
  *g\Filter = @NoEventFilter()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height, 0, #False)
EndProcedure
