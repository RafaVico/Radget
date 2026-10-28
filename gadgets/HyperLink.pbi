;==============================================================================
; Radget - RadHyperLinkGadget
;------------------------------------------------------------------------------
; RadHyperLinkGadget(#Gadget, x, y, Ancho, Alto, Texto$, Color [, Flags])
;   Color: color del texto con el ratón encima (#PB_Default = acento del tema)
;   #PB_HyperLink_Underline   subrayado con el ratón encima
; Mejora respecto al estándar: recibe foco con Tab y se activa con Espacio/Intro.
; Eventos: #PB_EventType_LeftClick
; SetGadgetColor: FrontColor = texto normal, BackColor = fondo
;==============================================================================

Structure RadHyperLink Extends RadGadget
  LinkColor.i         ; -1 = acento del tema
EndStructure

Procedure HyperLinkDraw(*g.RadHyperLink, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected Color, tw.d, th.d, base.d, ty.d, Pad.d = 2

  DrawBackground(GadgetBackColor(*g, *t), Width, Height)

  If *g\Disabled
    Color = *t\Color[#RadColor_TextDisabled]
  ElseIf *g\Hover
    If *g\LinkColor <> -1 : Color = *g\LinkColor : Else : Color = *t\Color[#RadColor_Accent] : EndIf
  Else
    Color = GadgetTextColor(*g, *t)
  EndIf

  ApplyFont(*g, *t)
  tw = DrawTextBox(*g\Text$, Pad, 0, Width - 2 * Pad, Height, #RadAlign_Left, Color)

  th = LineHeight()
  ty = (Height - th) / 2
  If ShapePass() = #False : ProcedureReturn : EndIf
  If *g\Hover And (*g\Flags & #PB_HyperLink_Underline) And *g\Disabled = #False
    base = Snap(ty + th * 0.86) + 0.5
    MovePathCursor(Pad, base)
    AddPathLine(Pad + tw, base)
    VectorSourceColor(Color)
    StrokePath(1)
  EndIf

  If *g\Focused And *g\Disabled = #False
    PathRoundBox(0.5, MaxD(ty - 1, 0.5), MinD(tw + 2 * Pad, Width) - 1, MinD(th + 2, Height - 1), 3)
    VectorSourceColor(*t\Color[#RadColor_FocusRing])
    StrokePath(1)
  EndIf
EndProcedure

Procedure.i RadHyperLinkGadget(Gadget, x, y, Width, Height, Text$, Color, Flags = 0)
  Protected *g.RadHyperLink = AllocateStructure(RadHyperLink)
  Protected Result
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type            = #RadType_HyperLink
  *g\Text$           = Text$
  *g\Flags           = Flags
  *g\Focusable       = #True
  *g\ReturnActivates = #True
  If Color = #PB_Default
    *g\LinkColor = -1
  Else
    *g\LinkColor = ToRGBA(Color)
  EndIf
  *g\Draw     = @HyperLinkDraw()
  *g\OnEvent  = @ClickableEvent()
  *g\Filter   = @ClickFilter()
  Result = CreateRad(*g, Gadget, x, y, Width, Height)
  If Result
    SetGadgetAttribute(*g\Gadget, #PB_Canvas_Cursor, #PB_Cursor_Hand)
  EndIf
  ProcedureReturn Result
EndProcedure
