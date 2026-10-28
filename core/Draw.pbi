;==============================================================================
; Radget - Primitivas de dibujo (privado)
;------------------------------------------------------------------------------
; Todas se llaman dentro de StartVectorDrawing() con las coordenadas ya
; escaladas por DrawOne(), así que trabajan en unidades lógicas.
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

; Círculo con relleno y borde interior
Procedure DrawCircle(cx.d, cy.d, r.d, FillColor, BorderColor, BorderWidth.d)
  If BorderWidth > 0
    AddPathCircle(cx, cy, MaxD(r - BorderWidth / 2, 0))
    VectorSourceColor(FillColor)
    FillPath(#PB_Path_Preserve)
    VectorSourceColor(BorderColor)
    StrokePath(BorderWidth)
  Else
    AddPathCircle(cx, cy, r)
    VectorSourceColor(FillColor)
    FillPath()
  EndIf
EndProcedure

; Marca de verificación dentro del cuadrado (x, y, s, s)
Procedure DrawCheckMark(x.d, y.d, s.d, Color)
  MovePathCursor(x + s * 0.24, y + s * 0.52)
  AddPathLine(x + s * 0.42, y + s * 0.70)
  AddPathLine(x + s * 0.76, y + s * 0.32)
  VectorSourceColor(Color)
  StrokePath(MaxD(s * 0.13, 1.5), #PB_Path_RoundEnd | #PB_Path_RoundCorner)
EndProcedure

Enumeration RadDir
  #RadDir_Up
  #RadDir_Down
  #RadDir_Left
  #RadDir_Right
EndEnumeration

; Flecha tipo "chevron" centrada en (cx, cy); s = media anchura
Procedure DrawChevron(cx.d, cy.d, s.d, Dir, Color)
  Select Dir
    Case #RadDir_Up
      MovePathCursor(cx - s, cy + s / 2) : AddPathLine(cx, cy - s / 2) : AddPathLine(cx + s, cy + s / 2)
    Case #RadDir_Down
      MovePathCursor(cx - s, cy - s / 2) : AddPathLine(cx, cy + s / 2) : AddPathLine(cx + s, cy - s / 2)
    Case #RadDir_Left
      MovePathCursor(cx + s / 2, cy - s) : AddPathLine(cx - s / 2, cy) : AddPathLine(cx + s / 2, cy + s)
    Default
      MovePathCursor(cx - s / 2, cy - s) : AddPathLine(cx + s / 2, cy) : AddPathLine(cx - s / 2, cy + s)
  EndSelect
  VectorSourceColor(Color)
  StrokePath(1.6, #PB_Path_RoundEnd | #PB_Path_RoundCorner)
EndProcedure

; Selecciona la fuente del gadget (o la del tema). En una parte usa la del dueño.
Procedure ApplyFont(*g.RadGadget, *t.RadTheme)
  Protected FontID, Size.d
  If *g\Owner : *g = *g\Owner : EndIf
  FontID = *g\FontID
  Size   = *g\FontSize
  If FontID = 0 : FontID = ThemeFontID(*t) : EndIf
  If Size <= 0 : Size = *t\Value[#RadValue_FontSize] : EndIf
  VectorFont(FontID, Size)
EndProcedure

; Tamaño de fuente efectivo de un gadget (sin necesidad de estar dibujando)
Procedure.d FontSizeOf(*g.RadGadget, *t.RadTheme)
  If *g\Owner : *g = *g\Owner : EndIf
  If *g\FontSize > 0 : ProcedureReturn *g\FontSize : EndIf
  ProcedureReturn *t\Value[#RadValue_FontSize]
EndProcedure

Procedure.d LineHeight()
  ProcedureReturn VectorTextHeight("Ag")
EndProcedure

; Ajusta una coordenada lógica al píxel físico más cercano (texto nítido)
Procedure.d Snap(v.d)
  If DrawScale <= 0 : ProcedureReturn Round(v, #PB_Round_Nearest) : EndIf
  ProcedureReturn Round(v * DrawScale, #PB_Round_Nearest) / DrawScale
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

; Posición X de un texto de ancho tw alineado dentro de (x, w)
Procedure.d AlignX(x.d, w.d, tw.d, Align)
  Select Align
    Case #RadAlign_Left  : ProcedureReturn x
    Case #RadAlign_Right : ProcedureReturn x + w - tw
  EndSelect
  ProcedureReturn x + (w - tw) / 2
EndProcedure

; Texto de una línea alineado horizontalmente y centrado verticalmente en la caja.
; Devuelve el ancho dibujado.
Procedure.d DrawTextBox(Text$, x.d, y.d, w.d, h.d, Align, Color)
  Protected t$, tw.d, th.d
  If Text$ = "" : ProcedureReturn 0 : EndIf
  t$ = FitText(Text$, w)
  If t$ = "" : ProcedureReturn 0 : EndIf
  tw = VectorTextWidth(t$)
  th = VectorTextHeight(t$)
  VectorSourceColor(Color)
  MovePathCursor(Snap(AlignX(x, w, tw, Align)), Snap(y + (h - th) / 2))
  DrawVectorText(t$)
  ProcedureReturn tw
EndProcedure

; Parte el texto en líneas que quepan en MaxWidth (respeta saltos de línea;
; corta por palabras y, si una palabra no cabe sola, por caracteres)
Procedure WrapText(Text$, MaxWidth.d, List Lines.s())
  Protected Para$, Word$, Line$, Test$
  Protected ParaCount, WordCount, i, j, k
  ClearList(Lines())
  Text$ = ReplaceString(Text$, #CRLF$, #LF$)
  Text$ = ReplaceString(Text$, #CR$, #LF$)
  ParaCount = CountString(Text$, #LF$) + 1
  For i = 1 To ParaCount
    Para$ = StringField(Text$, i, #LF$)
    Line$ = ""
    WordCount = CountString(Para$, " ") + 1
    For j = 1 To WordCount
      Word$ = StringField(Para$, j, " ")
      If Line$ = ""
        Test$ = Word$
      Else
        Test$ = Line$ + " " + Word$
      EndIf
      If VectorTextWidth(Test$) <= MaxWidth
        Line$ = Test$
      ElseIf Line$ <> ""
        AddElement(Lines()) : Lines() = Line$
        Line$ = Word$
      Else
        Line$ = Word$
      EndIf
      ; palabra más larga que la línea: cortar por caracteres
      While Len(Line$) > 1 And VectorTextWidth(Line$) > MaxWidth
        k = Len(Line$) - 1
        While k > 1 And VectorTextWidth(Left(Line$, k)) > MaxWidth
          k - 1
        Wend
        AddElement(Lines()) : Lines() = Left(Line$, k)
        Line$ = Mid(Line$, k + 1)
      Wend
    Next
    AddElement(Lines()) : Lines() = Line$
  Next
EndProcedure

; Dibuja varias líneas. VCenter = #True las centra verticalmente en (y, h);
; si no, empiezan arriba.
Procedure DrawTextLines(List Lines.s(), x.d, y.d, w.d, h.d, Align, Color, VCenter = #False)
  Protected lh.d = Snap(LineHeight()), ty.d = y, tw.d
  If VCenter
    ty = y + (h - lh * ListSize(Lines())) / 2
  EndIf
  VectorSourceColor(Color)
  ForEach Lines()
    If ty >= y + h : Break : EndIf
    If Lines() <> ""
      tw = VectorTextWidth(Lines())
      MovePathCursor(Snap(AlignX(x, w, tw, Align)), Snap(ty))
      DrawVectorText(Lines())
    EndIf
    ty + lh
  Next
EndProcedure

; Imagen ajustada (sin deformar) y centrada en la caja. Si no se conoce su
; tamaño (ImgW = 0) se dibuja cuadrada al tamaño de la caja.
Procedure DrawImageFit(ImageID, ImgW.d, ImgH.d, x.d, y.d, w.d, h.d, Alpha = 255)
  Protected k.d, iw.d, ih.d
  If ImageID = 0 Or w <= 0 Or h <= 0 : ProcedureReturn : EndIf
  If ImgW > 0 And ImgH > 0
    k  = MinD(1.0, MinD(w / ImgW, h / ImgH))
    iw = ImgW * k
    ih = ImgH * k
  Else
    iw = MinD(w, h)
    ih = iw
  EndIf
  MovePathCursor(x + (w - iw) / 2, y + (h - ih) / 2)
  DrawVectorImage(ImageID, Alpha, iw, ih)
EndProcedure
