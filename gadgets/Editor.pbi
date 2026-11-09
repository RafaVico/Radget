;==============================================================================
; Radget - RadEditorGadget
;------------------------------------------------------------------------------
; RadEditorGadget(#Gadget, x, y, Ancho, Alto [, Flags])
;   #PB_Editor_ReadOnly   solo lectura (se puede seleccionar y copiar)
;   #PB_Editor_WordWrap   ajuste de línea (sin él, desplazamiento horizontal)
; Texto: Get/SetGadgetText (saltos de línea #LF$; al leer se devuelven #LF$,
;   al escribir se aceptan #CRLF$, #CR$ y #LF$).
; Líneas: AddGadgetItem(#G, Posición, Texto$) añade una línea,
;   Get/SetGadgetItemText, RemoveGadgetItem, CountGadgetItems, ClearGadgetItems.
; Ratón: clic, arrastre, doble clic (palabra), rueda (Mayús: horizontal),
;   barras, menú contextual nativo.
; Teclado: flechas, Ctrl+flechas (palabras), Inicio/Fin (fila), Ctrl+Inicio/Fin
;   (texto), RePág/AvPág, Intro, Retroceso/Supr (Ctrl: palabra), Ctrl+A/C/X/V,
;   Ctrl+Z / Ctrl+Y (deshacer / rehacer).
;   Tab pasa al gadget siguiente (no escribe un tabulador).
; Eventos: #PB_EventType_Change, #PB_EventType_Focus, #PB_EventType_LostFocus
; RadSetGadgetPlaceholder(): texto de sugerencia con el editor vacío.
; Atributos: #PB_Editor_ReadOnly, #PB_Editor_WordWrap (Set/GetGadgetAttribute)
;   #RadEditor_LineNumbers (mejora): #True = números de línea en un margen a la
;   izquierda. Con ajuste de línea, el número va solo en la primera fila de cada
;   línea; el de la línea del cursor se ve más marcado. Clic en el margen:
;   selecciona la línea entera; arrastrando, varias (Mayús amplía la selección).
; Estado (Get/SetGadgetState): posición del cursor en el texto (0 = principio).
;   SetGadgetState(#G, -1) lo lleva al final y desplaza hasta él (un registro
;   que siga a la última línea).
; SetGadgetColor: FrontColor = texto, BackColor = fondo
;==============================================================================

Structure RadEdChars
  Array X.d(0)        ; X(i) = ancho de los primeros i caracteres
EndStructure

; Medidas y filas de un texto de línea (compartidas por las líneas iguales y
; conservadas entre ediciones: al escribir solo se mide la línea que cambia)
Structure RadEdInfo
  W.d                 ; ancho de la línea
  Array BreakPos.i(0) ; posiciones donde puede empezar una fila (tras un espacio)
  Array BreakX.d(0)   ; ancho del texto hasta cada una
  Breaks.i
  WrapW.d             ; ancho con el que se calcularon las filas (-1 = sin ajuste, -2 = nunca)
  Rows.i
  Array Wrap.i(0)     ; columna donde empieza cada fila visual
EndStructure

Structure RadEdLine
  Start.i             ; posición en el texto (0 = primer carácter)
  Len.i
  FirstRow.i          ; primera fila visual
  Rows.i
  *Info.RadEdInfo     ; filas (Info\Wrap)
EndStructure

; Filas de una línea aún sin medir (una sola fila)
Global EdNoWrapInfo.RadEdInfo
EdNoWrapInfo\Rows = 1 : EdNoWrapInfo\WrapW = -2

Structure RadEditor Extends RadGadget
  EditData.RadEdit
  Array Lines.RadEdLine(0)
  LineCount.i
  SplitText$          ; texto con el que se dividieron las líneas
  LayoutText$         ; texto con el que se calcularon las filas
  LayoutW.d
  TotalRows.i
  TopRow.i
  ScrollX.d
  MaxW.d
  PrefX.d             ; x deseada al subir / bajar
  KeepPrefX.i
  PendingRow.i        ; fila a la que llevar el cursor en la próxima medida (-1)
  PendingExtend.i
  EnsureCaret.i
  Map Chars.RadEdChars()   ; texto de línea -> posiciones de caracteres
  Map Info.RadEdInfo()     ; texto de línea -> medidas y filas
  CacheFont.i
  CacheScale.d
  RowH.d
  AreaX.d             ; zona de texto (lógica)
  AreaY.d
  AreaW.d
  AreaH.d
  *VScroll.RadScrollBar
  *HScroll.RadScrollBar
  ScrollW.i
  VVis.i
  HVis.i
  LineNumbers.i       ; #RadEditor_LineNumbers: margen con los números de línea
  GutterW.d           ; ancho del margen (0 = sin él)
  GutterLine.i        ; arrastre en el margen: línea donde empezó (-1 = no)
  InGutter.i          ; el ratón está sobre el margen (para el cursor)
EndStructure

Procedure.i EdWrap(*g.RadEditor)
  ProcedureReturn Bool(*g\Flags & #PB_Editor_WordWrap)
EndProcedure

;--- Líneas y medidas ---------------------------------------------------------------

; Divide el texto en líneas recorriéndolo una sola vez (FindString y Mid
; recorren el texto entero en cada llamada: con textos grandes era lo más lento)
Procedure EdSplit(*g.RadEditor)
  Protected n = CountString(*g\Text$, #LF$) + 1, i, Pos, LineStart
  Protected *c.Character = @*g\Text$
  ReDim *g\Lines(n)
  If *c = 0
    ; cadena sin asignar (sin memoria): una línea vacía
    *g\Lines(0)\Start = 0 : *g\Lines(0)\Len = 0
    *g\Lines(0)\Info = @EdNoWrapInfo : *g\Lines(0)\Rows = 1
    *g\LineCount  = 1
    *g\SplitText$ = *g\Text$
    ProcedureReturn
  EndIf
  Repeat
    If *c\c = 10 Or *c\c = 0
      *g\Lines(i)\Start = LineStart
      *g\Lines(i)\Len   = Pos - LineStart
      *g\Lines(i)\Info  = @EdNoWrapInfo     ; hasta la próxima medida
      *g\Lines(i)\Rows  = 1
      i + 1
      If *c\c = 0 Or i >= n : Break : EndIf
      LineStart = Pos + 1
    EndIf
    Pos + 1
    *c + SizeOf(Character)
  ForEver
  *g\LineCount  = n
  *g\SplitText$ = *g\Text$
EndProcedure

; Trozo del texto (posición desde 0) sin recorrer el texto entero
Procedure.s EdSub(*g.RadEditor, Start, Length)
  If Length <= 0 Or @*g\Text$ = 0 : ProcedureReturn "" : EndIf
  ProcedureReturn PeekS(@*g\Text$ + Start * SizeOf(Character), Length)
EndProcedure

Procedure.s EdLineText(*g.RadEditor, L)
  If L < 0 Or L >= *g\LineCount : ProcedureReturn "" : EndIf
  ProcedureReturn EdSub(*g, *g\Lines(L)\Start, *g\Lines(L)\Len)
EndProcedure

; Posiciones de los caracteres de una línea (se miden en la pasada de medida)
Procedure.i EdChars(*g.RadEditor, L)
  Protected t$ = EdLineText(*g, L), *c.RadEdChars, n = Len(t$), i
  If FindMapElement(*g\Chars(), t$) : ProcedureReturn @*g\Chars() : EndIf
  If DrawPass <> #Pass_Measure : ProcedureReturn 0 : EndIf
  *c = AddMapElement(*g\Chars(), t$)
  ReDim *c\X(n)
  For i = 1 To n
    If n <= 200
      *c\X(i) = MeasureNow(Left(t$, i))
    Else
      *c\X(i) = *c\X(i - 1) + MeasureNow(Mid(t$, i, 1))
    EndIf
  Next
  ProcedureReturn *c
EndProcedure

; Medidas de una línea (pasada de medida): su ancho y el de cada trozo hasta
; un espacio, con las que se ajusta a cualquier ancho sin volver a medir
Procedure.i EdInfo(*g.RadEditor, L)
  Protected t$ = EdLineText(*g, L), *in.RadEdInfo, n, p, k
  If FindMapElement(*g\Info(), t$) : ProcedureReturn @*g\Info() : EndIf
  *in = AddMapElement(*g\Info(), t$)
  *in\W = MeasureNow(t$)
  *in\WrapW = -2
  n = Len(t$)
  ; posiciones tras cada espacio; su ancho se mide solo si hace falta (EdBreakX)
  p = FindString(t$, " ")
  While p > 0 And p < n
    k = *in\Breaks
    *in\Breaks = k + 1
    ReDim *in\BreakPos(*in\Breaks)
    ReDim *in\BreakX(*in\Breaks)
    *in\BreakPos(k) = p                    ; la fila siguiente empieza tras el espacio
    *in\BreakX(k) = -1
    p = FindString(t$, " ", p + 1)
  Wend
  ProcedureReturn *in
EndProcedure

; Ancho del texto hasta el corte k (se mide la primera vez)
Procedure.d EdBreakX(*in.RadEdInfo, k, t$)
  If *in\BreakX(k) < 0 : *in\BreakX(k) = MeasureNow(Left(t$, *in\BreakPos(k))) : EndIf
  ProcedureReturn *in\BreakX(k)
EndProcedure

; Filas de una línea para el ancho Wd (-1 = sin ajuste). Corta tras el último
; espacio que cabe; una palabra que no cabe sola se corta por caracteres.
Procedure EdInfoWrap(*g.RadEditor, *in.RadEdInfo, L, Wd.d)
  Protected t$, n, Start, StartX.d, Cut, CutX.d, b, Lo, Hi, m, Rows = 1, Best
  *in\WrapW = Wd
  ReDim *in\Wrap(0)
  *in\Wrap(0) = 0
  If Wd < 0 Or *in\W <= Wd : *in\Rows = 1 : ProcedureReturn : EndIf
  t$ = EdLineText(*g, L)
  n = Len(t$)
  While Start < n And *in\W - StartX > Wd
    ; último corte por espacio que cabe (bisección: los anchos crecen)
    Cut = -1
    While b < *in\Breaks And *in\BreakPos(b) <= Start : b + 1 : Wend
    Best = -1 : Lo = b : Hi = *in\Breaks - 1
    While Lo <= Hi
      m = (Lo + Hi) / 2
      If EdBreakX(*in, m, t$) - StartX <= Wd : Best = m : Lo = m + 1 : Else : Hi = m - 1 : EndIf
    Wend
    If Best >= 0
      Cut = *in\BreakPos(Best) : CutX = *in\BreakX(Best) : b = Best + 1
    EndIf
    If Cut = -1
      ; ningún espacio cabe: por caracteres (al menos uno), por bisección
      Cut = Start + 1 : Lo = 2 : Hi = n - Start
      While Lo <= Hi
        m = (Lo + Hi) / 2
        If MeasureNow(Mid(t$, Start + 1, m)) <= Wd : Cut = Start + m : Lo = m + 1 : Else : Hi = m - 1 : EndIf
      Wend
      CutX = MeasureNow(Left(t$, Cut))
    EndIf
    Start = Cut : StartX = CutX
    ReDim *in\Wrap(Rows)
    *in\Wrap(Rows) = Start
    Rows + 1
  Wend
  *in\Rows = Rows
EndProcedure

; Recalcula las filas (pasada de medida)
Procedure EdLayout(*g.RadEditor)
  Protected i, Row, Wd.d = -1, *in.RadEdInfo
  If *g\Text$ <> *g\SplitText$ : EdSplit(*g) : EndIf
  If *g\LayoutText$ = *g\Text$ And (EdWrap(*g) = #False Or *g\LayoutW = *g\AreaW) And *g\TotalRows > 0
    ProcedureReturn
  EndIf
  If EdWrap(*g) : Wd = *g\AreaW : EndIf
  *g\MaxW = 0
  For i = 0 To *g\LineCount - 1
    *in = EdInfo(*g, i)
    If *in\WrapW <> Wd : EdInfoWrap(*g, *in, i, Wd) : EndIf
    If *in\W > *g\MaxW : *g\MaxW = *in\W : EndIf
    *g\Lines(i)\Info     = *in
    *g\Lines(i)\Rows     = *in\Rows
    *g\Lines(i)\FirstRow = Row
    Row = Row + *in\Rows
  Next
  *g\TotalRows   = MaxI(Row, 1)
  *g\LayoutText$ = *g\Text$
  *g\LayoutW     = *g\AreaW
EndProcedure

; Línea que contiene la posición Pos
Procedure.i EdLineOf(*g.RadEditor, Pos)
  Protected lo = 0, hi = *g\LineCount - 1, mid
  While lo < hi
    mid = (lo + hi + 1) / 2
    If *g\Lines(mid)\Start <= Pos : lo = mid : Else : hi = mid - 1 : EndIf
  Wend
  ProcedureReturn lo
EndProcedure

; Línea de una fila visual
Procedure.i EdLineOfRow(*g.RadEditor, Row)
  Protected lo = 0, hi = *g\LineCount - 1, mid
  While lo < hi
    mid = (lo + hi + 1) / 2
    If *g\Lines(mid)\FirstRow <= Row : lo = mid : Else : hi = mid - 1 : EndIf
  Wend
  ProcedureReturn lo
EndProcedure

; Fila (dentro de la línea) de una columna
Procedure.i EdSubRow(*g.RadEditor, L, Col)
  Protected r = *g\Lines(L)\Rows - 1
  While r > 0 And *g\Lines(L)\Info\Wrap(r) > Col
    r - 1
  Wend
  ProcedureReturn r
EndProcedure

Procedure.i EdRowEnd(*g.RadEditor, L, r)
  If r + 1 < *g\Lines(L)\Rows : ProcedureReturn *g\Lines(L)\Info\Wrap(r + 1) : EndIf
  ProcedureReturn *g\Lines(L)\Len
EndProcedure

; Fila visual del cursor
Procedure.i EdCaretRow(*g.RadEditor)
  Protected L = EdLineOf(*g, *g\EditData\Caret)
  ProcedureReturn *g\Lines(L)\FirstRow + EdSubRow(*g, L, *g\EditData\Caret - *g\Lines(L)\Start)
EndProcedure

; X (desde el principio de la fila) de una columna
Procedure.d EdColX(*g.RadEditor, L, Col)
  Protected *c.RadEdChars = EdChars(*g, L), r
  If *c = 0 : ProcedureReturn 0 : EndIf
  Col = ClampI(Col, 0, ArraySize(*c\X()))
  r = EdSubRow(*g, L, Col)
  ProcedureReturn *c\X(Col) - *c\X(*g\Lines(L)\Info\Wrap(r))
EndProcedure

; Posición en el texto más cercana a x en la fila visual Row
Procedure.i EdPosAt(*g.RadEditor, Row, x.d)
  Protected L, r, *c.RadEdChars, a, b, i, Base.d
  Row = ClampI(Row, 0, *g\TotalRows - 1)
  L = EdLineOfRow(*g, Row)
  r = ClampI(Row - *g\Lines(L)\FirstRow, 0, *g\Lines(L)\Rows - 1)
  *c = EdChars(*g, L)
  a = *g\Lines(L)\Info\Wrap(r)
  b = EdRowEnd(*g, L, r)
  If *c = 0 : ProcedureReturn *g\Lines(L)\Start + a : EndIf
  Base = *c\X(a)
  For i = a To b - 1
    If x < (*c\X(i) + *c\X(i + 1)) / 2 - Base : ProcedureReturn *g\Lines(L)\Start + i : EndIf
  Next
  ; fin de una fila ajustada: antes del corte (si no, el cursor saltaría a la fila siguiente)
  If r + 1 < *g\Lines(L)\Rows And b > a : ProcedureReturn *g\Lines(L)\Start + b - 1 : EndIf
  ProcedureReturn *g\Lines(L)\Start + b
EndProcedure

Procedure.i EdVisibleRows(*g.RadEditor)
  ProcedureReturn MaxI(Round(*g\AreaH / MaxD(*g\RowH, 1), #PB_Round_Down), 1)
EndProcedure

Procedure EdClampScroll(*g.RadEditor)
  *g\TopRow = ClampI(*g\TopRow, 0, MaxI(*g\TotalRows - EdVisibleRows(*g), 0))
  If EdWrap(*g)
    *g\ScrollX = 0
  Else
    *g\ScrollX = ClampD(*g\ScrollX, 0, MaxD(*g\MaxW + 2 - *g\AreaW, 0))
  EndIf
EndProcedure

; Lleva el cursor a la vista (pasada de medida)
Procedure EdEnsureCaretVisible(*g.RadEditor)
  Protected Row = EdCaretRow(*g), Rows = EdVisibleRows(*g), L = EdLineOf(*g, *g\EditData\Caret), cx.d
  If Row < *g\TopRow : *g\TopRow = Row : EndIf
  If Row >= *g\TopRow + Rows : *g\TopRow = Row - Rows + 1 : EndIf
  If EdWrap(*g) = #False
    cx = EdColX(*g, L, *g\EditData\Caret - *g\Lines(L)\Start)
    If cx - *g\ScrollX > *g\AreaW - 2 : *g\ScrollX = cx - *g\AreaW + 2 : EndIf
    If cx - *g\ScrollX < 0 : *g\ScrollX = MaxD(cx - 20, 0) : EndIf
  EndIf
  EdClampScroll(*g)
EndProcedure

;--- Barras ----------------------------------------------------------------------------

Procedure EdVNotify(*g.RadEditor, State)
  *g\TopRow = State : EdClampScroll(*g) : DrawOne(*g)
EndProcedure

Procedure EdHNotify(*g.RadEditor, State)
  *g\ScrollX = State : EdClampScroll(*g) : DrawOne(*g)
EndProcedure

; Grosor del borde (0 con #RadGadget_BorderLess)
Procedure.d EditorBorder(*g.RadGadget, *t.RadTheme)
  If *g\Flags & #RadGadget_BorderLess : ProcedureReturn 0 : EndIf
  ProcedureReturn MaxD(*t\Value[#RadValue_BorderWidth], 1)
EndProcedure

Procedure EditorLayout(*g.RadEditor)
  Protected *t.RadTheme = ThemeOf(*g), bw = Round(EditorBorder(*g, *t), #PB_Round_Up)
  Protected gx = GadgetX(*g\Gadget), gy = GadgetY(*g\Gadget), gw = GadgetWidth(*g\Gadget), gh = GadgetHeight(*g\Gadget)
  Protected Pad.d = *t\Value[#RadValue_PaddingX] * 0.6, i, CornerV, CornerH, Inset
  If *g\VScroll = 0 Or *g\HScroll = 0 : ProcedureReturn : EndIf
  *g\RowH = Round(GadgetLineHeight(*g, *t) + 2, #PB_Round_Nearest)
  ; zona de texto y barras (dos vueltas: una barra puede hacer necesaria la otra)
  For i = 1 To 2
    *g\AreaX = bw + *g\GutterW + Pad
    *g\AreaY = bw + 3
    *g\AreaW = gw - 2 * bw - 2 * Pad - *g\GutterW
    *g\AreaH = gh - 2 * bw - 6
    If *g\VVis : *g\AreaW = *g\AreaW - *g\ScrollW : EndIf
    If *g\HVis : *g\AreaH = *g\AreaH - *g\ScrollW : EndIf
    *g\VVis = Bool(*g\TotalRows > EdVisibleRows(*g))
    *g\HVis = Bool(EdWrap(*g) = #False And *g\MaxW + 2 > *g\AreaW)
  Next
  *g\AreaW = MaxD(*g\AreaW, 10) : *g\AreaH = MaxD(*g\AreaH, *g\RowH)
  EdClampScroll(*g)

  *g\VScroll\Minimum = 0 : *g\VScroll\Maximum = MaxI(*g\TotalRows - 1, 0)
  *g\VScroll\PageLength = EdVisibleRows(*g) : *g\VScroll\State = *g\TopRow
  *g\VScroll\LineStep = 1
  CornerV = 0 : If *g\HVis : CornerV = *g\ScrollW : EndIf
  CornerH = 0 : If *g\VVis : CornerH = *g\ScrollW : EndIf
  Inset = BarInset(*g, *t, bw, gw, gh)       ; margen por las esquinas redondeadas
  PlaceGadget(*g\VScroll\Gadget, gx + gw - bw - *g\ScrollW, gy + bw + Inset, *g\ScrollW, gh - 2 * bw - Inset - MaxI(CornerV, Inset))
  If *g\VScroll\Hidden <> Bool(*g\VVis = #False Or *g\Hidden)
    *g\VScroll\Hidden = Bool(*g\VVis = #False Or *g\Hidden) : HideGadget(*g\VScroll\Gadget, *g\VScroll\Hidden)
  EndIf
  *g\HScroll\Minimum = 0 : *g\HScroll\Maximum = MaxI(Round(*g\MaxW + 2, #PB_Round_Up), 0)
  *g\HScroll\PageLength = MaxI(Round(*g\AreaW, #PB_Round_Down), 1) : *g\HScroll\State = *g\ScrollX
  *g\HScroll\LineStep = 20
  PlaceGadget(*g\HScroll\Gadget, gx + bw + Inset, gy + gh - bw - *g\ScrollW, gw - 2 * bw - Inset - MaxI(CornerH, Inset), *g\ScrollW)
  If *g\HScroll\Hidden <> Bool(*g\HVis = #False Or *g\Hidden)
    *g\HScroll\Hidden = Bool(*g\HVis = #False Or *g\Hidden) : HideGadget(*g\HScroll\Gadget, *g\HScroll\Hidden)
  EndIf
EndProcedure

;--- Dibujo ------------------------------------------------------------------------------

; Ancho del margen de números (pasada de medida): las cifras de la última línea
; (al menos dos) y un poco de aire a cada lado
Procedure.d EdGutterWidth(*g.RadEditor, *t.RadTheme)
  Protected Digits
  If *g\LineNumbers = #False : ProcedureReturn 0 : EndIf
  Digits = MaxI(Len(Str(*g\LineCount)), 2)
  ProcedureReturn Round(MeasureNow(RSet("", Digits, "0")) + *t\Value[#RadValue_PaddingX] * 1.2, #PB_Round_Up)
EndProcedure

; Fin de la línea L con su salto (o el final del texto)
Procedure.i EdLineNext(*g.RadEditor, L)
  If L + 1 < *g\LineCount : ProcedureReturn *g\Lines(L + 1)\Start : EndIf
  ProcedureReturn Len(*g\Text$)
EndProcedure

Procedure EditorDraw(*g.RadEditor, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g), *e.RadEdit = @*g\EditData
  Protected bw.d = EditorBorder(*g, *t), BorderWidth.d = bw, r.d = *t\Value[#RadValue_Radius]
  Protected Field, Border, Text, Sel, Row, L, sr, a, b, y.d, x.d, *c.RadEdChars, s$, Base.d
  Protected SelA, SelB, sa, sb, Rows, OldTop, OldX.d, cl, cy.d, cx.d, FontKey, Pos, Limit, CaretRow
  Protected gw.d, Num, GutterBack

  DrawBackground(ParentBack(*g), Width, Height)
  If *g\Disabled
    Field = *t\Color[#RadColor_ControlDisabled] : Border = *t\Color[#RadColor_BorderDisabled] : Text = *t\Color[#RadColor_TextDisabled]
  Else
    Field = *t\Color[#RadColor_Field]
    If *e\ReadOnly : Field = *t\Color[#RadColor_ControlDisabled] : EndIf
    If *g\BackColor <> -1 : Field = *g\BackColor : EndIf
    If *g\Focused
      Border = *t\Color[#RadColor_FocusRing] : BorderWidth = *t\Value[#RadValue_FocusWidth]
    ElseIf *g\Hover
      Border = *t\Color[#RadColor_BorderHover]
    Else
      Border = *t\Color[#RadColor_Border]
    EndIf
    Text = GadgetTextColor(*g, *t)
  EndIf
  If *g\Flags & #RadGadget_BorderLess
    DrawRoundBox(0, 0, Width, Height, 0, Field, Field, 0)      ; sin borde
  Else
    DrawRoundBox(0, 0, Width, Height, r, Field, Border, BorderWidth)
  EndIf
  If *g\VVis And *g\HVis And ShapePass()
    ; esquina entre las barras (recortada por la esquina redondeada)
    SaveVectorState()
    If (*g\Flags & #RadGadget_BorderLess) = 0 : ClipInnerRound(Width, Height, bw, r) : EndIf
    VectorSourceColor(*t\Color[#RadColor_Track])
    AddPathBox(Width - bw - *g\ScrollW, Height - bw - *g\ScrollW, *g\ScrollW, *g\ScrollW)
    FillPath()
    RestoreVectorState()
  EndIf

  ApplyFont(*g, *t)
  FontKey = CurrentFontID

  ; medidas, filas y cursor a la vista
  If DrawPass = #Pass_Measure
    If FontKey <> *g\CacheFont Or DrawScale <> *g\CacheScale
      ClearMap(*g\Chars()) : ClearMap(*g\Info())
      *g\CacheFont = FontKey : *g\CacheScale = DrawScale
      *g\TotalRows = 0                       ; fuerza el cálculo de filas
    EndIf
    ; cachés limitadas: se rehacen si crecen demasiado (ediciones largas)
    Limit = *g\LineCount * 4 + 200
    If MapSize(*g\Chars()) > Limit : ClearMap(*g\Chars()) : EndIf
    If MapSize(*g\Info()) > Limit : ClearMap(*g\Info()) : *g\TotalRows = 0 : EndIf
    OldTop = *g\TopRow : OldX = *g\ScrollX
    Rows = *g\TotalRows
    ; margen de números: su ancho depende de las cifras de la última línea
    If *g\Text$ <> *g\SplitText$ : EdSplit(*g) : EndIf
    gw = EdGutterWidth(*g, *t)
    If gw <> *g\GutterW
      *g\AreaX = *g\AreaX + gw - *g\GutterW            ; ya para este dibujo
      *g\AreaW = MaxD(*g\AreaW - gw + *g\GutterW, 10)
      *g\GutterW = gw
      RedrawLater(*g)                                  ; y recolocar las barras
    EndIf
    EdLayout(*g)
    *e\Caret  = ClampI(*e\Caret, 0, Len(*g\Text$))
    *e\Anchor = ClampI(*e\Anchor, 0, Len(*g\Text$))
    If *g\PendingRow >= 0
      Pos = EdPosAt(*g, *g\PendingRow, *g\PrefX)
      *e\Caret = Pos
      If *g\PendingExtend = #False : *e\Anchor = Pos : EndIf
      *g\PendingRow = -1
      *g\EnsureCaret = #True
    EndIf
    If *g\EnsureCaret
      EdChars(*g, EdLineOf(*g, *e\Caret))
      EdEnsureCaretVisible(*g)
      *g\EnsureCaret = #False
    EndIf
    If *g\KeepPrefX = #False
      L = EdLineOf(*g, *e\Caret)
      *g\PrefX = EdColX(*g, L, *e\Caret - *g\Lines(L)\Start)
    EndIf
    ; si cambian las filas o el desplazamiento, recolocar las barras
    If Rows <> *g\TotalRows Or OldTop <> *g\TopRow Or OldX <> *g\ScrollX : RedrawLater(*g) : EndIf
  EndIf

  ; margen con los números de línea
  If *g\GutterW > 0
    If ShapePass()
      SaveVectorState()
      If (*g\Flags & #RadGadget_BorderLess) = 0 : ClipInnerRound(Width, Height, bw, r) : EndIf
      GutterBack = MixColors(*t\Color[#RadColor_Text], Field, 4)
      VectorSourceColor(GutterBack)
      AddPathBox(bw, bw, *g\GutterW, Height - 2 * bw)
      FillPath()
      VectorSourceColor(MixColors(*t\Color[#RadColor_Text], Field, 14))
      MovePathCursor(Snap(bw + *g\GutterW) - 0.5, bw) : AddPathLine(Snap(bw + *g\GutterW) - 0.5, Height - bw)
      StrokePath(1)
      RestoreVectorState()
    ElseIf DrawPass = #Pass_Text
      ClipOutput(ToPixel(bw), ToPixel(*g\AreaY), ToPixel(*g\GutterW), ToPixel(*g\AreaH))
    EndIf
    cl = EdLineOf(*g, *e\Caret)
    y = *g\AreaY
    Row = *g\TopRow
    While Row < *g\TotalRows And y < *g\AreaY + *g\AreaH
      L = EdLineOfRow(*g, Row)
      If Row = *g\Lines(L)\FirstRow
        If *g\Disabled
          Num = *t\Color[#RadColor_TextDisabled]
        ElseIf L = cl And *g\Focused
          Num = Text
        Else
          Num = *t\Color[#RadColor_TextMuted]
        EndIf
        DrawTextBox(Str(L + 1), bw, y + 1, *g\GutterW - *t\Value[#RadValue_PaddingX] * 0.5, *g\RowH, #RadAlign_Right, Num)
      EndIf
      y = y + *g\RowH
      Row + 1
    Wend
    If DrawPass = #Pass_Text : UnclipOutput() : EndIf
  EndIf

  If ShapePass()
    SaveVectorState()
    If (*g\Flags & #RadGadget_BorderLess) = 0 : ClipInnerRound(Width, Height, bw, r) : EndIf
    AddPathBox(*g\AreaX - 2, *g\AreaY, *g\AreaW + 4, *g\AreaH)
    ClipPath()
  ElseIf DrawPass = #Pass_Text
    ClipOutput(ToPixel(*g\AreaX - 2), ToPixel(*g\AreaY), ToPixel(*g\AreaW + 4), ToPixel(*g\AreaH))
  EndIf

  SelA = EditSelMin(*e) : SelB = EditSelMax(*e)
  Sel  = MixColors(*t\Color[#RadColor_Accent], Field, 35)
  If *g\Focused = #False : Sel = MixColors(*t\Color[#RadColor_Text], Field, 15) : EndIf

  ; texto de sugerencia
  If *g\Text$ = "" And *e\Placeholder$ <> ""
    DrawTextAt(*e\Placeholder$, *g\AreaX, *g\AreaY, *t\Color[#RadColor_TextDisabled])
  EndIf

  y = *g\AreaY
  Row = *g\TopRow
  While Row < *g\TotalRows And y < *g\AreaY + *g\AreaH
    L  = EdLineOfRow(*g, Row)
    sr = Row - *g\Lines(L)\FirstRow
    *c = EdChars(*g, L)
    If *c
      a = *g\Lines(L)\Info\Wrap(sr)
      b = EdRowEnd(*g, L, sr)
      Base = *c\X(a)
      x = *g\AreaX - *g\ScrollX
      ; selección
      sa = MaxI(SelA, *g\Lines(L)\Start + a) - *g\Lines(L)\Start
      sb = MinI(SelB, *g\Lines(L)\Start + b) - *g\Lines(L)\Start
      If ShapePass() And SelA <> SelB
        If sa < sb
          VectorSourceColor(Sel)
          AddPathBox(x + *c\X(sa) - Base, y, *c\X(sb) - *c\X(sa), *g\RowH)
          FillPath()
        EndIf
        ; salto de línea seleccionado
        If sr = *g\Lines(L)\Rows - 1 And SelA <= *g\Lines(L)\Start + b And SelB > *g\Lines(L)\Start + b
          VectorSourceColor(Sel)
          AddPathBox(x + *c\X(b) - Base, y, 6, *g\RowH)
          FillPath()
        EndIf
      EndIf
      ; texto
      If DrawPass = #Pass_Text And b > a
        s$ = EdSub(*g, *g\Lines(L)\Start + a, b - a)
        DrawTextAt(s$, x, y + 1, Text)
      EndIf
    EndIf
    y = y + *g\RowH
    Row + 1
  Wend

  ; cursor
  If DrawPass = #Pass_Text And *g\Focused And *g\CaretOn And *g\Disabled = #False
    cl = EdLineOf(*g, *e\Caret)
    CaretRow = EdCaretRow(*g) - *g\TopRow
    cy = *g\RowH
    cy = *g\AreaY + cy * CaretRow
    cx = *g\AreaX - *g\ScrollX + EdColX(*g, cl, *e\Caret - *g\Lines(cl)\Start)
    If cy >= *g\AreaY - 1 And cy < *g\AreaY + *g\AreaH
      Box(ToPixel(cx), ToPixel(cy), MaxI(Round(DrawScale, #PB_Round_Down), 1), ToPixel(*g\RowH), Text & $FFFFFF)
    EndIf
  EndIf

  If ShapePass()
    RestoreVectorState()
  ElseIf DrawPass = #Pass_Text
    UnclipOutput()
  EndIf
EndProcedure

;--- Edición ----------------------------------------------------------------------------

Procedure EditorChanged(*g.RadEditor)
  *g\EnsureCaret = #True
  *g\KeepPrefX = #False
  PostGadgetEvent(*g, #PB_EventType_Change)
EndProcedure

; Fila visual bajo el ratón (puede salir de la zona: sirve para arrastrar)
Procedure.i EdMouseRow(*g.RadEditor)
  ProcedureReturn *g\TopRow + Round((CanvasMouseY(*g) - *g\AreaY) / MaxD(*g\RowH, 1), #PB_Round_Down)
EndProcedure

Procedure.i EdMousePos(*g.RadEditor)
  Protected Row = ClampI(EdMouseRow(*g), 0, *g\TotalRows - 1)
  ProcedureReturn EdPosAt(*g, Row, CanvasMouseX(*g) - *g\AreaX + *g\ScrollX)
EndProcedure

; El ratón está sobre el margen de números
Procedure.i EdMouseInGutter(*g.RadEditor)
  ProcedureReturn Bool(*g\GutterW > 0 And CanvasMouseX(*g) < EditorBorder(*g, ThemeOf(*g)) + *g\GutterW)
EndProcedure

; Selección de líneas enteras desde GutterLine hasta la línea de la fila del ratón
Procedure EdGutterSelect(*g.RadEditor, Extend)
  Protected *e.RadEdit = @*g\EditData, L, A
  L = EdLineOfRow(*g, ClampI(EdMouseRow(*g), 0, *g\TotalRows - 1))
  If Extend = #False : *g\GutterLine = L : EndIf
  A = *g\GutterLine
  If L >= A
    *e\Anchor = *g\Lines(A)\Start
    EditMoveTo(*g, *e, EdLineNext(*g, L), #True)
  Else
    *e\Anchor = EdLineNext(*g, A)
    EditMoveTo(*g, *e, *g\Lines(L)\Start, #True)
  EndIf
EndProcedure

Procedure EdMoveVertical(*g.RadEditor, Rows, Extend)
  Protected Row = EdCaretRow(*g) + Rows
  If Row < 0
    EditMoveTo(*g, @*g\EditData, 0, Extend)
  ElseIf Row >= *g\TotalRows
    EditMoveTo(*g, @*g\EditData, Len(*g\Text$), Extend)
  Else
    ; la columna se resuelve en la próxima medida (la fila puede no estar medida)
    *g\KeepPrefX = #True
    *g\PendingRow = Row
    *g\PendingExtend = Extend
    If Rows < 0 And Row < *g\TopRow : *g\TopRow = Row : EndIf
    If Rows > 0 And Row >= *g\TopRow + EdVisibleRows(*g) : *g\TopRow = Row - EdVisibleRows(*g) + 1 : EndIf
    ResetCaretBlink(*g)
    Redraw(*g)
  EndIf
EndProcedure

Procedure EdSelectWord(*g.RadEditor, Pos)
  Protected *e.RadEdit = @*g\EditData, n = Len(*g\Text$), a = Pos, b = Pos
  If n = 0 : ProcedureReturn : EndIf
  If Pos < n And IsWordChar(Asc(EdSub(*g, Pos, 1))) = #False And (Pos = 0 Or IsWordChar(Asc(EdSub(*g, Pos - 1, 1))) = #False)
    b = Pos + 1
  Else
    While a > 0 And IsWordChar(Asc(EdSub(*g, a - 1, 1)))
      a - 1
    Wend
    While b < n And IsWordChar(Asc(EdSub(*g, b, 1)))
      b + 1
    Wend
  EndIf
  *e\Anchor = a : *e\Caret = b
  ResetCaretBlink(*g)
  Redraw(*g)
EndProcedure

Procedure.i EditorFilter(*g.RadEditor, Type)
  Select Type
    Case #PB_EventType_Change
      If IsRadPosted() : ProcedureReturn Type : EndIf
    Case #PB_EventType_Focus, #PB_EventType_LostFocus
      ProcedureReturn Type
  EndSelect
  ProcedureReturn #RadEventType_Ignored
EndProcedure

Procedure EditorEvent(*g.RadEditor, Type)
  Protected *e.RadEdit = @*g\EditData, Key, Mods, Shift, Ctrl, L, Pos, Delta, Old
  Mods  = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Modifiers)
  Shift = Bool(Mods & #PB_Canvas_Shift)
  Ctrl  = Bool(Mods & #EditCtrlMask)
  Select Type
    Case #PB_EventType_MouseEnter
      *g\Hover = #True : RedrawMain(*g)

    Case #PB_EventType_MouseLeave
      *g\Hover = #False : RedrawMain(*g)

    Case #PB_EventType_LeftButtonDown
      If *g\Focused = #False : SetActiveGadget(*g\Gadget) : EndIf
      *e\Dragging = #True
      *g\KeepPrefX = #False
      *g\EnsureCaret = #True
      If EdMouseInGutter(*g)
        ; margen de números: línea entera (con Mayús, desde la línea del cursor)
        If Shift : *g\GutterLine = EdLineOf(*g, *e\Anchor) : EndIf
        EdGutterSelect(*g, Shift)
      Else
        *g\GutterLine = -1
        EditMoveTo(*g, *e, EdMousePos(*g), Shift)
      EndIf

    Case #PB_EventType_MouseMove
      ; cursor: flecha sobre el margen de números
      If EdMouseInGutter(*g) <> *g\InGutter
        *g\InGutter = EdMouseInGutter(*g)
        If *g\InGutter
          SetGadgetAttribute(*g\Gadget, #PB_Canvas_Cursor, #PB_Cursor_Default)
        Else
          SetGadgetAttribute(*g\Gadget, #PB_Canvas_Cursor, #PB_Cursor_IBeam)
        EndIf
      EndIf
      If *e\Dragging And *g\GutterLine >= 0
        *g\EnsureCaret = #True
        EdGutterSelect(*g, #True)
      ElseIf *e\Dragging
        *g\KeepPrefX = #False
        *g\EnsureCaret = #True
        EditMoveTo(*g, *e, EdMousePos(*g), #True)
      EndIf

    Case #PB_EventType_LeftButtonUp
      *e\Dragging = #False
      *g\GutterLine = -1

    Case #PB_EventType_LeftDoubleClick
      *e\Dragging = #False
      If EdMouseInGutter(*g) = #False : EdSelectWord(*g, EdMousePos(*g)) : EndIf

    Case #PB_EventType_RightClick
      EditContextMenu(*g, *e)

    Case #PB_EventType_MouseWheel
      Delta = GetGadgetAttribute(*g\Gadget, #PB_Canvas_WheelDelta)
      If Shift
        *g\ScrollX = *g\ScrollX - Delta * 40
      Else
        *g\TopRow = *g\TopRow - Delta * WheelLines * 3
      EndIf
      EdClampScroll(*g)
      Redraw(*g)

    Case #PB_EventType_KeyDown
      Key = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
      Old = *g\EnsureCaret
      *g\EnsureCaret = #True
      Select Key
        Case #PB_Shortcut_Up       : EdMoveVertical(*g, -1, Shift)
        Case #PB_Shortcut_Down     : EdMoveVertical(*g, 1, Shift)
        Case #PB_Shortcut_PageUp   : EdMoveVertical(*g, -(EdVisibleRows(*g) - 1), Shift)
        Case #PB_Shortcut_PageDown : EdMoveVertical(*g, EdVisibleRows(*g) - 1, Shift)
        Case #PB_Shortcut_Home
          *g\KeepPrefX = #False
          If Ctrl
            EditMoveTo(*g, *e, 0, Shift)
          Else
            L = EdLineOf(*g, *e\Caret)
            EditMoveTo(*g, *e, *g\Lines(L)\Start + *g\Lines(L)\Info\Wrap(EdSubRow(*g, L, *e\Caret - *g\Lines(L)\Start)), Shift)
          EndIf
        Case #PB_Shortcut_End
          *g\KeepPrefX = #False
          If Ctrl
            EditMoveTo(*g, *e, Len(*g\Text$), Shift)
          Else
            L = EdLineOf(*g, *e\Caret)
            Pos = EdSubRow(*g, L, *e\Caret - *g\Lines(L)\Start)
            If Pos + 1 < *g\Lines(L)\Rows
              EditMoveTo(*g, *e, *g\Lines(L)\Start + *g\Lines(L)\Info\Wrap(Pos + 1) - 1, Shift)
            Else
              EditMoveTo(*g, *e, *g\Lines(L)\Start + *g\Lines(L)\Len, Shift)
            EndIf
          EndIf
        Case #PB_Shortcut_Return
          EditReplace(*g, *e, #LF$, #EditKind_Other)
        Default
          ; una tecla que no hace nada (Mayús, Ctrl... solas) no mueve la vista:
          ; si no, tras desplazar con la barra, pulsar Mayús para seleccionar
          ; hasta otro punto la devolvía al cursor
          If EditKeyDown(*g, *e) = #False
            *g\EnsureCaret = Old
          Else
            *g\KeepPrefX = #False
          EndIf
      EndSelect

    Case #PB_EventType_Input
      *g\EnsureCaret = #True : *g\KeepPrefX = #False
      EditInput(*g, *e)

    Case #PB_EventType_Focus
      StartCaret(*g) : RedrawMain(*g)

    Case #PB_EventType_LostFocus
      *e\Dragging = #False
      StopCaret() : RedrawMain(*g)
  EndSelect
EndProcedure

;--- Métodos ------------------------------------------------------------------------------

Procedure EdProgramChanged(*g.RadEditor)
  Protected *e.RadEdit = @*g\EditData
  *e\Caret = ClampI(*e\Caret, 0, Len(*g\Text$))
  *e\Anchor = *e\Caret
  ClearList(*e\Undo()) : ClearList(*e\Redo())
  *e\LastKind = #EditKind_None
EndProcedure

Procedure EditorSetText(*g.RadEditor, Text$)
  *g\Text$ = ReplaceString(ReplaceString(*g\Text$, #CRLF$, #LF$), #CR$, #LF$)
  *g\EditData\Caret = 0 : *g\EditData\Anchor = 0
  *g\TopRow = 0 : *g\ScrollX = 0
  EdProgramChanged(*g)
EndProcedure

Procedure EdEnsureSplit(*g.RadEditor)
  If *g\Text$ <> *g\SplitText$ : EdSplit(*g) : EndIf
EndProcedure

Procedure.i EditorAddItem(*g.RadEditor, Position, Text$, ImageID, Flags)
  Protected Index
  EdEnsureSplit(*g)
  Text$ = ReplaceString(ReplaceString(Text$, #CRLF$, " "), #LF$, " ")
  If *g\Text$ = "" And *g\LineCount <= 1 And Position <= 0
    *g\Text$ = Text$ : Index = 0
  ElseIf Position < 0 Or Position >= *g\LineCount
    *g\Text$ = *g\Text$ + #LF$ + Text$ : Index = *g\LineCount
  Else
    *g\Text$ = Left(*g\Text$, *g\Lines(Position)\Start) + Text$ + #LF$ + Mid(*g\Text$, *g\Lines(Position)\Start + 1)
    Index = Position
  EndIf
  EdProgramChanged(*g)
  ProcedureReturn Index
EndProcedure

Procedure EditorRemoveItem(*g.RadEditor, Item)
  Protected a, b
  EdEnsureSplit(*g)
  If Item < 0 Or Item >= *g\LineCount : ProcedureReturn : EndIf
  a = *g\Lines(Item)\Start
  b = a + *g\Lines(Item)\Len
  If Item < *g\LineCount - 1
    b + 1                              ; con su salto de línea
  ElseIf a > 0
    a - 1                              ; última línea: el salto de la anterior
  EndIf
  *g\Text$ = Left(*g\Text$, a) + Mid(*g\Text$, b + 1)
  EdProgramChanged(*g)
EndProcedure

Procedure EditorClearItems(*g.RadEditor)
  *g\Text$ = ""
  *g\TopRow = 0 : *g\ScrollX = 0
  EdProgramChanged(*g)
EndProcedure

Procedure.i EditorCountItems(*g.RadEditor)
  EdEnsureSplit(*g)
  If *g\Text$ = "" : ProcedureReturn 0 : EndIf
  ProcedureReturn *g\LineCount
EndProcedure

Procedure EditorSetItemText(*g.RadEditor, Item, Text$, Column)
  EdEnsureSplit(*g)
  If Item < 0 Or Item >= *g\LineCount : ProcedureReturn : EndIf
  Text$ = ReplaceString(ReplaceString(Text$, #CRLF$, " "), #LF$, " ")
  *g\Text$ = Left(*g\Text$, *g\Lines(Item)\Start) + Text$ + Mid(*g\Text$, *g\Lines(Item)\Start + *g\Lines(Item)\Len + 1)
  EdProgramChanged(*g)
EndProcedure

Procedure.s EditorGetItemText(*g.RadEditor, Item, Column)
  EdEnsureSplit(*g)
  ProcedureReturn EdLineText(*g, Item)
EndProcedure

; Atributos: #PB_Editor_ReadOnly y #PB_Editor_WordWrap (como el estándar)
Procedure EditorSetAttribute(*g.RadEditor, Attribute, Value)
  Select Attribute
    Case #PB_Editor_ReadOnly
      *g\EditData\ReadOnly = Bool(Value)
    Case #PB_Editor_WordWrap
      If Value : *g\Flags = *g\Flags | #PB_Editor_WordWrap : Else : *g\Flags = *g\Flags & ~#PB_Editor_WordWrap : EndIf
      *g\TotalRows = 0 : *g\ScrollX = 0 : *g\EnsureCaret = #True
    Case #RadEditor_LineNumbers
      *g\LineNumbers = Bool(Value)
  EndSelect
EndProcedure

Procedure.i EditorGetAttribute(*g.RadEditor, Attribute)
  Select Attribute
    Case #PB_Editor_ReadOnly : ProcedureReturn *g\EditData\ReadOnly
    Case #PB_Editor_WordWrap : ProcedureReturn EdWrap(*g)
    Case #RadEditor_LineNumbers : ProcedureReturn *g\LineNumbers
  EndSelect
  ProcedureReturn 0
EndProcedure

; Estado: posición del cursor (-1 o más allá del final = al final); quita la
; selección y desplaza la vista hasta el cursor
Procedure EditorSetState(*g.RadEditor, State)
  If State < 0 Or State > Len(*g\Text$) : State = Len(*g\Text$) : EndIf
  *g\EditData\Caret  = State
  *g\EditData\Anchor = State
  *g\EnsureCaret = #True
EndProcedure

Procedure.i EditorGetState(*g.RadEditor)
  ProcedureReturn *g\EditData\Caret
EndProcedure

Procedure.i RadEditorGadget(Gadget, x, y, Width, Height, Flags = 0)
  Protected *g.RadEditor = AllocateStructure(RadEditor), Result, Sb
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type        = #RadType_Editor
  *g\Flags       = Flags
  *g\Focusable   = #True
  *g\PendingRow  = -1
  *g\GutterLine  = -1
  *g\ScrollW     = 14
  *g\Edit        = @*g\EditData
  *g\EditData\MultiLine = #True
  *g\EditData\ReadOnly  = Bool(Flags & #PB_Editor_ReadOnly)
  *g\EditData\Changed   = @EditorChanged()
  *g\SplitText$  = Chr(1)                ; fuerza la primera división
  *g\Draw        = @EditorDraw()
  *g\OnEvent     = @EditorEvent()
  *g\Layout      = @EditorLayout()
  *g\Filter      = @EditorFilter()
  *g\SetText     = @EditorSetText()
  *g\AddItem     = @EditorAddItem()
  *g\RemoveItem  = @EditorRemoveItem()
  *g\ClearItems  = @EditorClearItems()
  *g\CountItems  = @EditorCountItems()
  *g\SetItemText = @EditorSetItemText()
  *g\GetItemText = @EditorGetItemText()
  *g\SetAttribute = @EditorSetAttribute()
  *g\GetAttribute = @EditorGetAttribute()
  *g\SetState    = @EditorSetState()
  *g\GetState    = @EditorGetState()
  Result = CreateRad(*g, Gadget, x, y, Width, Height)
  If Result
    SetGadgetAttribute(*g\Gadget, #PB_Canvas_Cursor, #PB_Cursor_IBeam)
    Sb = RadScrollBarGadget(#PB_Any, x, y, *g\ScrollW, Height, 0, 0, 1, #PB_ScrollBar_Vertical)
    *g\VScroll = GetRad(Sb)
    If *g\VScroll : *g\VScroll\Notify = @EdVNotify() : AttachPart(*g, *g\VScroll) : EndIf
    Sb = RadScrollBarGadget(#PB_Any, x, y, Width, *g\ScrollW, 0, 0, 1)
    *g\HScroll = GetRad(Sb)
    If *g\HScroll : *g\HScroll\Notify = @EdHNotify() : AttachPart(*g, *g\HScroll) : EndIf
    Redraw(*g)
  EndIf
  ProcedureReturn Result
EndProcedure
