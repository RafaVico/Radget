;==============================================================================
; Radget - Primitivas de dibujo (privado)
;------------------------------------------------------------------------------
; Todas se llaman dentro de StartVectorDrawing() con las coordenadas ya
; escaladas por Redraw(), así que trabajan en unidades lógicas.
;==============================================================================

Enumeration RadAlign
  #RadAlign_Left
  #RadAlign_Center
  #RadAlign_Right
EndEnumeration

; Añade al path un rectángulo con esquinas redondeadas (r = 0 -> rectas)
Procedure PathRoundBox(x.d, y.d, w.d, h.d, r.d)
  If w <= 0 Or h <= 0 : ProcedureReturn : EndIf
  r = ClampD(r, 0, MinD(w, h) / 2)
  If r < 0.01
    AddPathBox(x, y, w, h)
  Else
    MovePathCursor(x + r, y)
    AddPathArc(x + w, y,     x + w, y + h, r)
    AddPathArc(x + w, y + h, x,     y + h, r)
    AddPathArc(x,     y + h, x,     y,     r)
    AddPathArc(x,     y,     x + w, y,     r)
    ClosePath()
  EndIf
EndProcedure

; Rellena todo el gadget (lo que queda fuera de las esquinas redondeadas)
Procedure DrawBackground(Color, w.d, h.d)
  VectorSourceColor(Color)
  AddPathBox(0, 0, w, h)
  FillPath()
EndProcedure

; Caja con relleno y borde. El borde queda completamente dentro de (x, y, w, h).
Procedure DrawRoundBox(x.d, y.d, w.d, h.d, r.d, FillColor, BorderColor, BorderWidth.d)
  Protected Half.d
  If BorderWidth > 0
    Half = BorderWidth / 2
    PathRoundBox(x + Half, y + Half, w - BorderWidth, h - BorderWidth, MaxD(r - Half, 0))
    VectorSourceColor(FillColor)
    FillPath(#PB_Path_Preserve)
    VectorSourceColor(BorderColor)
    StrokePath(BorderWidth)
  Else
    PathRoundBox(x, y, w, h, r)
    VectorSourceColor(FillColor)
    FillPath()
  EndIf
EndProcedure

; Selecciona la fuente del gadget (o la del tema)
Procedure ApplyFont(*g.RadGadget, *t.RadTheme)
  Protected FontID = *g\FontID, Size.d = *g\FontSize
  If FontID = 0 : FontID = ThemeFontID(*t) : EndIf
  If Size <= 0 : Size = *t\Value[#RadValue_FontSize] : EndIf
  VectorFont(FontID, Size)
EndProcedure

; Recorta el texto con "…" para que quepa en MaxWidth
Procedure.s FitText(Text$, MaxWidth.d)
  Protected Ellipsis$ = Chr(8230), Length = Len(Text$)
  If MaxWidth <= 0 : ProcedureReturn "" : EndIf
  If VectorTextWidth(Text$) <= MaxWidth : ProcedureReturn Text$ : EndIf
  While Length > 0
    Length - 1
    If VectorTextWidth(Left(Text$, Length) + Ellipsis$) <= MaxWidth
      ProcedureReturn Left(Text$, Length) + Ellipsis$
    EndIf
  Wend
  ProcedureReturn ""
EndProcedure

; Texto de una línea alineado horizontalmente y centrado verticalmente en la caja
Procedure DrawTextBox(Text$, x.d, y.d, w.d, h.d, Align, Color)
  Protected t$, tw.d, th.d, tx.d
  If Text$ = "" : ProcedureReturn : EndIf
  t$ = FitText(Text$, w)
  If t$ = "" : ProcedureReturn : EndIf
  tw = VectorTextWidth(t$)
  th = VectorTextHeight(t$)
  Select Align
    Case #RadAlign_Left  : tx = x
    Case #RadAlign_Right : tx = x + w - tw
    Default              : tx = x + (w - tw) / 2
  EndSelect
  VectorSourceColor(Color)
  MovePathCursor(tx, y + (h - th) / 2)
  DrawVectorText(t$)
EndProcedure
