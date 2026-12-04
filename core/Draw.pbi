;==============================================================================
; Radget - Primitivas de dibujo (privado)
;------------------------------------------------------------------------------
; Cada canvas se dibuja en TRES pasadas (ver DrawOne en Core.pbi), llamando a
; *g\Draw() en cada una con las mismas condiciones:
;
;   #Pass_Measure  2D       : se miden los textos (TextW, LineHeight...) y los
;                             valores se guardan en una "cinta" de medidas.
;   #Pass_Shapes   vectorial: se dibujan las formas (antialiasing, esquinas
;                             redondeadas...). Las medidas se leen de la cinta.
;   #Pass_Text     2D       : se dibujan los textos con DrawText, que usa el
;                             motor de texto del sistema y queda nítido.
;
; Reglas para el código de dibujo de los gadgets:
;   - Medir texto solo con TextW() / LineHeight() / FitText() / WrapText().
;   - Dibujar texto solo con DrawTextAt() / DrawTextBox() / DrawTextLines().
;   - Las órdenes vectoriales directas (VectorSourceColor, AddPath..., FillPath,
;     StrokePath...) van dentro de "If ShapePass()". Las primitivas de este
;     archivo ya lo comprueban.
;   - El orden de las llamadas de medida no debe depender de nada que cambie
;     entre pasadas.
; Todas las coordenadas son lógicas; la conversión a píxeles se hace aquí.
;==============================================================================

Enumeration RadAlign
  #RadAlign_Left
  #RadAlign_Center
  #RadAlign_Right
EndEnumeration

Enumeration RadDir
  #RadDir_Up
  #RadDir_Down
  #RadDir_Left
  #RadDir_Right
EndEnumeration

Global NewMap FontLineH.d()              ; altura de línea (lógica) por FontID
Global MeasureImage.i = 0

Procedure.i ShapePass()
  ProcedureReturn Bool(DrawPass = #Pass_Shapes)
EndProcedure

; Ajusta una coordenada lógica al píxel físico más cercano
Procedure.d Snap(v.d)
  If DrawScale <= 0 : ProcedureReturn Round(v, #PB_Round_Nearest) : EndIf
  ProcedureReturn Round(v * DrawScale, #PB_Round_Nearest) / DrawScale
EndProcedure

Procedure.i ToPixel(v.d)
  ProcedureReturn Round(v * DrawScale, #PB_Round_Nearest)
EndProcedure

;--- Fuentes y medidas ---------------------------------------------------------

; Fuente efectiva de un gadget (la suya, la del tema o la del sistema)
Procedure.i GadgetFontID(*g.RadGadget, *t.RadTheme)
  If *g\Owner : *g = *g\Owner : EndIf
  If *g\FontID : ProcedureReturn *g\FontID : EndIf
  ProcedureReturn ThemeFontID(*t)
EndProcedure

; Altura de línea (lógica) de una fuente. Se puede llamar en cualquier momento:
; fuera de las pasadas mide con una imagen auxiliar; en la de medida, directamente.
Procedure.d FontLineHeight(FontID)
  Protected Key$ = Str(FontID), h.d, Scale.d = DpiScale()
  If FindMapElement(FontLineH(), Key$)
    ProcedureReturn FontLineH()
  EndIf
  Select DrawPass
    Case #Pass_None
      If MeasureImage = 0 : MeasureImage = CreateImage(#PB_Any, 8, 8) : EndIf
      If MeasureImage And StartDrawing(ImageOutput(MeasureImage))
        DrawingFont(FontID)
        h = TextHeight("Ag") / Scale
        StopDrawing()
      EndIf
    Case #Pass_Measure, #Pass_Text
      DrawingFont(FontID)
      h = TextHeight("Ag") / DrawScale
      If CurrentFontID : DrawingFont(CurrentFontID) : EndIf    ; aún sin ApplyFont: nada que restaurar
    Default
      ProcedureReturn 16       ; no debería ocurrir: se mide antes en la pasada 2D
  EndSelect
  If h <= 0 : h = 16 : EndIf
  FontLineH(Key$) = h
  ProcedureReturn h
EndProcedure

Procedure.d GadgetLineHeight(*g.RadGadget, *t.RadTheme)
  ProcedureReturn FontLineHeight(GadgetFontID(*g, *t))
EndProcedure

; Selecciona la fuente del gadget para medir y dibujar texto
Procedure ApplyFont(*g.RadGadget, *t.RadTheme)
  CurrentFontID = GadgetFontID(*g, *t)
  If DrawPass = #Pass_Measure Or DrawPass = #Pass_Text
    DrawingFont(CurrentFontID)
  EndIf
EndProcedure

; Guarda o lee una medida de la cinta
Procedure.d TapeValue(v.d)
  If DrawPass = #Pass_Measure
    LastElement(Tape())
    AddElement(Tape())
    Tape() = v
    ProcedureReturn v
  EndIf
  If NextElement(Tape())
    ProcedureReturn Tape()
  EndIf
  ProcedureReturn 0
EndProcedure

; Caché de medidas por fuente y escala: medir un texto con el motor del sistema
; (Pango en GTK) es lo más caro del dibujado, y los mismos textos se miden en cada
; repintado. W: ancho de un texto; Fit: texto recortado con "…" para un ancho.
Structure RadMeasureCache
  Map W.d()
  Map Fit.s()
EndStructure

Global NewMap MeasureCaches.RadMeasureCache()   ; Str(FontID) + "|" + escala
Global *MCache.RadMeasureCache, MCacheFont.i = -1, MCacheScale.d = -1
#MeasureCacheLimit = 20000

; Caché de la fuente actual (0 si no hay fuente fijada con ApplyFont)
Procedure.i MeasureCache()
  If CurrentFontID = 0 : ProcedureReturn 0 : EndIf
  If CurrentFontID <> MCacheFont Or DrawScale <> MCacheScale Or *MCache = 0
    MCacheFont = CurrentFontID : MCacheScale = DrawScale
    *MCache = FindMapElement(MeasureCaches(), Str(MCacheFont) + "|" + StrD(MCacheScale, 3))
    If *MCache = 0
      *MCache = AddMapElement(MeasureCaches(), Str(MCacheFont) + "|" + StrD(MCacheScale, 3))
    EndIf
  EndIf
  ProcedureReturn *MCache
EndProcedure

; Al empezar a dibujar un canvas (nunca entre pasadas): vaciar las cachés grandes
Procedure TrimMeasureCaches()
  ForEach MeasureCaches()
    If MapSize(MeasureCaches()\W()) > #MeasureCacheLimit : ClearMap(MeasureCaches()\W()) : EndIf
    If MapSize(MeasureCaches()\Fit()) > #MeasureCacheLimit : ClearMap(MeasureCaches()\Fit()) : EndIf
  Next
EndProcedure

; Ancho lógico medido ahora con la fuente actual, con caché (pasada de medida)
Procedure.d CachedWidth(Text$)
  Protected *c.RadMeasureCache = MeasureCache(), w.d
  If *c = 0 : ProcedureReturn TextWidth(Text$) / DrawScale : EndIf
  If FindMapElement(*c\W(), Text$) : ProcedureReturn *c\W() : EndIf
  w = TextWidth(Text$) / DrawScale
  *c\W(Text$) = w
  ProcedureReturn w
EndProcedure

; Ancho lógico de un texto con la fuente actual
Procedure.d TextW(Text$)
  If DrawPass = #Pass_Measure
    ProcedureReturn TapeValue(CachedWidth(Text$))
  EndIf
  ProcedureReturn TapeValue(0)
EndProcedure

; Ancho lógico medido en el momento (solo válido en la pasada de medida;
; no pasa por la cinta: para cachés que guarda el propio gadget)
Procedure.d MeasureNow(Text$)
  If DrawPass = #Pass_Measure
    ProcedureReturn TextWidth(Text$) / DrawScale
  EndIf
  ProcedureReturn 0
EndProcedure

Procedure.d LineHeight()
  ProcedureReturn FontLineHeight(CurrentFontID)
EndProcedure

;--- Formas (solo en la pasada vectorial) ------------------------------------------

; Añade al path un rectángulo con esquinas redondeadas (r = 0 -> rectas)
Procedure PathRoundBox(x.d, y.d, w.d, h.d, r.d)
  If DrawPass <> #Pass_Shapes Or w <= 0 Or h <= 0 : ProcedureReturn : EndIf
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
  If DrawPass <> #Pass_Shapes : ProcedureReturn : EndIf
  VectorSourceColor(Color)
  AddPathBox(0, 0, w, h)
  FillPath()
EndProcedure

; Caja con relleno y borde. El borde queda completamente dentro de (x, y, w, h).
Procedure DrawRoundBox(x.d, y.d, w.d, h.d, r.d, FillColor, BorderColor, BorderWidth.d)
  Protected Half.d
  If DrawPass <> #Pass_Shapes : ProcedureReturn : EndIf
  If BorderWidth > 0
    Half = BorderWidth / 2
    PathRoundBox(x + Half, y + Half, w - BorderWidth, h - BorderWidth, MaxD(r - Half, 0))
    VectorSourceColor(FillColor)
    FillPath(#PB_Path_Preserve)
    VectorSourceColor(BorderColor)
    Select DrawBorderStyle
      Case #RadBorder_Dashed : DashPath(BorderWidth, MaxD(BorderWidth * 4, 4))
      Case #RadBorder_Dotted : DotPath(BorderWidth, MaxD(BorderWidth * 2.5, 2.5))
      Default                : StrokePath(BorderWidth)
    EndSelect
  Else
    PathRoundBox(x, y, w, h, r)
    VectorSourceColor(FillColor)
    FillPath()
  EndIf
EndProcedure

; Círculo con relleno y borde interior
Procedure DrawCircle(cx.d, cy.d, r.d, FillColor, BorderColor, BorderWidth.d)
  If DrawPass <> #Pass_Shapes : ProcedureReturn : EndIf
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
  If DrawPass <> #Pass_Shapes : ProcedureReturn : EndIf
  MovePathCursor(x + s * 0.24, y + s * 0.52)
  AddPathLine(x + s * 0.42, y + s * 0.70)
  AddPathLine(x + s * 0.76, y + s * 0.32)
  VectorSourceColor(Color)
  StrokePath(MaxD(s * 0.13, 1.5), #PB_Path_RoundEnd | #PB_Path_RoundCorner)
EndProcedure

; Flecha tipo "chevron" centrada en (cx, cy); s = media anchura
Procedure DrawChevron(cx.d, cy.d, s.d, Dir, Color)
  If DrawPass <> #Pass_Shapes : ProcedureReturn : EndIf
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

; Recorte con la forma interior redondeada de la caja de un gadget (dentro del
; borde), para que el contenido no se salga por las esquinas con radios grandes.
; Llamar en la pasada de formas, después de SaveVectorState(). Se combina con
; los recortes rectangulares que vengan después.
Procedure ClipInnerRound(Width.d, Height.d, bw.d, r.d)
  If DrawPass <> #Pass_Shapes : ProcedureReturn : EndIf
  r = MinD(r, MinD(Width, Height) / 2)
  If r <= bw + 0.5 : ProcedureReturn : EndIf
  PathRoundBox(bw, bw, Width - 2 * bw, Height - 2 * bw, r - bw)
  ClipPath()
EndProcedure

; Margen que deben dejar las barras de desplazamiento (canvas aparte, que no se
; pueden recortar) en los extremos para no salirse de las esquinas redondeadas
Procedure.i BarInset(*g.RadGadget, *t.RadTheme, bw, gw, gh)
  Protected r.d
  If *g\Flags & #RadGadget_BorderLess : ProcedureReturn 0 : EndIf
  r = MinD(*t\Value[#RadValue_Radius], MinD(gw, gh) / 2)
  ProcedureReturn MaxI(Round(r - bw, #PB_Round_Up), 0)
EndProcedure

; Chevron que se voltea de abajo (f = 0) a arriba (f = 1) pasando por plano
Procedure DrawChevronFlip(cx.d, cy.d, s.d, f.d, Color)
  If DrawPass <> #Pass_Shapes : ProcedureReturn : EndIf
  MovePathCursor(cx - s, cy - s / 2 + s * f)
  AddPathLine(cx, cy + s / 2 - s * f)
  AddPathLine(cx + s, cy - s / 2 + s * f)
  VectorSourceColor(Color)
  StrokePath(1.6, #PB_Path_RoundEnd | #PB_Path_RoundCorner)
EndProcedure

; Imagen ajustada (sin deformar) y centrada en la caja. Si no se conoce su
; tamaño (ImgW = 0) se dibuja cuadrada al tamaño de la caja.
Procedure DrawImageFit(ImageID, ImgW.d, ImgH.d, x.d, y.d, w.d, h.d, Alpha = 255)
  Protected k.d, iw.d, ih.d
  If ImageID = 0 Or w <= 0 Or h <= 0 : ProcedureReturn : EndIf
  If DrawPass <> #Pass_Shapes
    CompilerIf #PB_Compiler_OS <> #PB_OS_Windows
      ProcedureReturn
    CompilerElse
      If DrawPass <> #Pass_Text : ProcedureReturn : EndIf
    CompilerEndIf
  EndIf
  If ImgW > 0 And ImgH > 0
    k  = MinD(1.0, MinD(w / ImgW, h / ImgH))
    iw = ImgW * k
    ih = ImgH * k
  Else
    iw = MinD(w, h)
    ih = iw
  EndIf
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    ; Windows dibuja las imágenes vectoriales desplazadas medio píxel y
    ; suavizadas aunque vayan a su tamaño (iconos borrosos). Una imagen que se
    ; dibuja a su tamaño en píxeles va en la pasada de texto, en píxeles enteros.
    ; Los gadgets de una sola pasada (sin pasada de texto) siguen en vectorial.
    If DrawImages2D And ImgW > 0 And ImgH > 0 And Abs(iw * DrawScale - ImgW) < 0.01 And Abs(ih * DrawScale - ImgH) < 0.01
      If DrawPass = #Pass_Text
        DrawAlphaImage(ImageID, ToPixel(x + (w - iw) / 2 - DrawOffX), ToPixel(y + (h - ih) / 2 - DrawOffY), Alpha)
      EndIf
      ProcedureReturn
    EndIf
    If DrawPass <> #Pass_Shapes : ProcedureReturn : EndIf
  CompilerEndIf
  MovePathCursor(x + (w - iw) / 2, y + (h - ih) / 2)
  DrawVectorImage(ImageID, Alpha, iw, ih)
EndProcedure

;--- Iconos ---------------------------------------------------------------------
; Los iconos con #RadIcon_Tint se colorean con una copia de la imagen hecha
; entre la pasada de medida y la vectorial (no se puede dibujar en una imagen
; mientras se dibuja en el canvas): DrawIcon la pide en la pasada de medida y
; ProcessIconTints() (desde DrawOne) la crea.

Global NewList TintRequests.i()
Global TintFilterColor.i

; Número de imagen de un ImageID entre los números estáticos (-1 si no se encuentra)
#MaxImageScan = 4095
Procedure.i ImageNumberFromID(ID)
  Protected i
  If ID = 0 : ProcedureReturn -1 : EndIf
  For i = 0 To #MaxImageScan
    If IsImage(i) And ImageID(i) = ID
      ProcedureReturn i
    EndIf
  Next
  ProcedureReturn -1
EndProcedure

; Image = número de imagen o ImageID (#PB_Default o 0 sin imagen válida: sin icono)
Procedure IconSet(*ic.RadIcon, Image, Flags, Size.d)
  Protected Num = -1
  If *ic\TintImg And IsImage(*ic\TintImg) : FreeImage(*ic\TintImg) : EndIf
  *ic\TintImg = 0 : *ic\TintColor = 0
  *ic\ID = 0 : *ic\W = 0 : *ic\H = 0
  *ic\Flags = Flags : *ic\Size = Size
  If Image = #PB_Default : ProcedureReturn : EndIf
  If IsImage(Image)
    Num = Image
  Else
    Num = ImageNumberFromID(Image)
  EndIf
  If Num <> -1
    *ic\ID = ImageID(Num) : *ic\W = ImageWidth(Num) : *ic\H = ImageHeight(Num)
  ElseIf Image
    *ic\ID = Image                 ; tamaño desconocido (no se puede colorear)
  EndIf
EndProcedure

; Tamaño lógico con el que se dibuja el icono de un gadget
Procedure.d IconSize(*g.RadGadget, *ic.RadIcon, *t.RadTheme)
  If *ic\ID = 0 : ProcedureReturn 0 : EndIf
  If *ic\Size > 0 : ProcedureReturn *ic\Size : EndIf
  ProcedureReturn Round(GadgetLineHeight(*g, *t), #PB_Round_Nearest)
EndProcedure

Procedure DrawIcon(*ic.RadIcon, x.d, y.d, s.d, Color, Disabled)
  Protected ID, Alpha = 255
  If *ic = 0 Or *ic\ID = 0 Or s <= 0 : ProcedureReturn : EndIf
  ID = *ic\ID
  If (*ic\Flags & #RadIcon_Tint) And *ic\W > 0 And *ic\H > 0
    If DrawPass = #Pass_Measure
      If *ic\TintImg = 0 Or *ic\TintColor <> Color
        *ic\WantColor = Color
        AddElement(TintRequests()) : TintRequests() = *ic
      EndIf
    ElseIf *ic\TintImg And IsImage(*ic\TintImg)
      ID = ImageID(*ic\TintImg)
    EndIf
  ElseIf Disabled
    Alpha = 110
  EndIf
  DrawImageFit(ID, *ic\W, *ic\H, x, y, s, s, Alpha)
EndProcedure

; Firma exigida por CustomFilterCallback(): colores en .l (32 bits)
Procedure TintFilter(x, y, SourceColor.l, TargetColor.l)
  ProcedureReturn RGBA(Red(TintFilterColor), Green(TintFilterColor), Blue(TintFilterColor), Alpha(SourceColor) * Alpha(TintFilterColor) / 255)
EndProcedure

Procedure ProcessIconTints()
  Protected *ic.RadIcon
  ForEach TintRequests()
    *ic = TintRequests()
    If *ic\TintImg = 0 Or IsImage(*ic\TintImg) = 0
      *ic\TintImg = CreateImage(#PB_Any, *ic\W, *ic\H, 32, #PB_Image_Transparent)
    EndIf
    If *ic\TintImg And StartDrawing(ImageOutput(*ic\TintImg))
      DrawingMode(#PB_2DDrawing_AllChannels)
      Box(0, 0, *ic\W, *ic\H, RGBA(0, 0, 0, 0))
      DrawingMode(#PB_2DDrawing_CustomFilter)
      TintFilterColor = *ic\WantColor
      CustomFilterCallback(@TintFilter())
      DrawImage(*ic\ID, 0, 0)
      StopDrawing()
      *ic\TintColor = *ic\WantColor
    EndIf
  Next
  ClearList(TintRequests())
EndProcedure

;--- Texto (se mide en la pasada 1, se dibuja en la 3) --------------------------------

; Dibuja un texto con la esquina superior izquierda en (x, y)
Procedure DrawTextAt(Text$, x.d, y.d, Color)
  If DrawPass <> #Pass_Text Or Text$ = "" : ProcedureReturn : EndIf
  DrawText(ToPixel(x - DrawOffX), ToPixel(y - DrawOffY), Text$, Color & $FFFFFF)
EndProcedure

; Recorta el texto con "…" para que quepa en MaxWidth. Busca la longitud por
; bisección (unas pocas medidas en lugar de una por carácter) y guarda el
; resultado en la caché: los repintados siguientes no miden nada. No usa la
; cinta: en las pasadas de formas y texto el resultado sale de la caché (no se
; vacía entre pasadas, ver TrimMeasureCaches).
Procedure.s FitTextMeasure(Text$, MaxWidth.d)
  Protected Ellipsis$ = Chr(8230), Lo, Hi, m, Best = -1
  If CachedWidth(Text$) <= MaxWidth : ProcedureReturn Text$ : EndIf
  Lo = 0 : Hi = Len(Text$) - 1
  While Lo <= Hi
    m = (Lo + Hi) / 2
    If TextWidth(Left(Text$, m) + Ellipsis$) / DrawScale <= MaxWidth
      Best = m : Lo = m + 1
    Else
      Hi = m - 1
    EndIf
  Wend
  If Best = -1 : ProcedureReturn "" : EndIf
  ProcedureReturn Left(Text$, Best) + Ellipsis$
EndProcedure

Procedure.s FitText(Text$, MaxWidth.d)
  Protected *c.RadMeasureCache, Key$, r$
  If MaxWidth <= 0 Or Text$ = "" : ProcedureReturn "" : EndIf
  *c = MeasureCache()
  If *c = 0
    ; sin fuente fijada con ApplyFont: sin caché, el resultado va por la cinta
    ; (-1 = entero, -2 = nada, n = n caracteres + "…")
    If DrawPass = #Pass_Measure
      r$ = FitTextMeasure(Text$, MaxWidth)
      If r$ = Text$ : TapeValue(-1) : ElseIf r$ = "" : TapeValue(-2) : Else : TapeValue(Len(r$) - 1) : EndIf
      ProcedureReturn r$
    EndIf
    Select TapeValue(0)
      Case -1 : ProcedureReturn Text$
      Case -2 : ProcedureReturn ""
    EndSelect
    ProcedureReturn Left(Text$, Tape()) + Chr(8230)
  EndIf
  Key$ = StrD(MaxWidth, 2) + "|" + Text$
  If FindMapElement(*c\Fit(), Key$) : ProcedureReturn *c\Fit() : EndIf
  If DrawPass <> #Pass_Measure : ProcedureReturn Text$ : EndIf    ; no debería pasar
  r$ = FitTextMeasure(Text$, MaxWidth)
  *c\Fit(Key$) = r$
  ProcedureReturn r$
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
; Devuelve el ancho del texto (en todas las pasadas).
Procedure.d DrawTextBox(Text$, x.d, y.d, w.d, h.d, Align, Color)
  Protected t$, tw.d, th.d
  If Text$ = "" : ProcedureReturn 0 : EndIf
  t$ = FitText(Text$, w)
  If t$ = "" : ProcedureReturn 0 : EndIf
  tw = TextW(t$)
  th = LineHeight()
  DrawTextAt(t$, AlignX(x, w, tw, Align), y + (h - th) / 2, Color)
  ProcedureReturn tw
EndProcedure

; Parte el texto en líneas que quepan en MaxWidth (respeta saltos de línea;
; corta por palabras y, si una palabra no cabe sola, por caracteres)
Procedure WrapText(Text$, MaxWidth.d, List Lines.s())
  Protected Para$, Word$, Line$, Test$
  Protected ParaCount, WordCount, i, j, k, Lo, Hi, m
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
      If TextW(Test$) <= MaxWidth
        Line$ = Test$
      ElseIf Line$ <> ""
        AddElement(Lines()) : Lines() = Line$
        Line$ = Word$
      Else
        Line$ = Word$
      EndIf
      ; palabra más larga que la línea: cortar por caracteres
      While Len(Line$) > 1 And TextW(Line$) > MaxWidth
        ; el trozo más largo (al menos 1 carácter) que cabe, por bisección
        k = 1 : Lo = 2 : Hi = Len(Line$) - 1
        While Lo <= Hi
          m = (Lo + Hi) / 2
          If TextW(Left(Line$, m)) <= MaxWidth
            k = m : Lo = m + 1
          Else
            Hi = m - 1
          EndIf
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
  Protected lh.d = LineHeight(), ty.d = y, tw.d
  If VCenter
    ty = y + (h - lh * ListSize(Lines())) / 2
  EndIf
  ForEach Lines()
    If ty >= y + h : Break : EndIf
    If Lines() <> ""
      tw = TextW(Lines())
      DrawTextAt(Lines(), AlignX(x, w, tw, Align), ty, Color)
    EndIf
    ty + lh
  Next
EndProcedure

;--- API pública: iconos --------------------------------------------------------------

Procedure RadSetGadgetIcon(Gadget, Image, Flags = 0, Size = 0)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g = 0 : ProcedureReturn : EndIf
  IconSet(@*g\Icon, Image, Flags, Size)
  RedrawLater(*g)
EndProcedure
