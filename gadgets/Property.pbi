;==============================================================================
; Radget - RadPropertyGadget (inspector de propiedades)
;------------------------------------------------------------------------------
; Compatible con el PropertyGadget nativo (librería de usuario en C): mismas
; funciones con el prefijo Rad (RadAddPropertyText...), mismos parámetros, mismos
; índices de fila (los separadores también cuentan) y mismos eventos. Con
; RadgetMacros.pbi se usan también con los nombres del nativo.
;
; RadPropertyGadget(#Gadget, x, y, Ancho, Alto [, Flags])
;   Filas con «etiqueta | editor» agrupadas por separadores plegables.
;   Eventos: #PB_EventType_Change cuando el usuario cambia una fila (no por
;   código); #PB_EventType_LeftClick en las filas de botón. RadPropertyEventItem()
;   dice qué fila. El desplazamiento del área no manda eventos.
;
; Mejoras de Radget:
;   - Temas, estilos, DPI y navegación con Tab por todas las filas.
;   - Números con RadNumberGadget: se escriben sin el relleno de los campos del
;     sistema, con flechas arriba/abajo, y la etiqueta de la fila se arrastra para
;     cambiar el valor en las tres plataformas (Mayús: más fino; Ctrl: más rápido).
;   - Separadores con dos formas, para todo el gadget (atributo
;     #RadProperty_SeparatorStyle): #RadSeparator_Classic (banda de lado a lado) o
;     #RadSeparator_Box (cada grupo es una caja con esquinas redondeadas). Siempre
;     se pliegan (clic, Espacio o Intro; Izquierda/Derecha), con animación.
;   - Las filas de información crecen en alto si su texto no cabe en el ancho.
;   - Textos propios (por defecto en español) con RadSetPropertyTexts(Ninguno$,
;     NoEncontrado$, Carpeta$, TodosLosArchivos$).
;
; Estructura: un RadScrollAreaGadget; dentro, un contenedor por grupo (la
; cabecera y sus filas). Plegar es reducir el alto del contenedor, que recorta sus
; filas; al acabar se ocultan (Tab no entra). Quitar un separador con
; RadRemoveProperty reconstruye el inspector (sus filas pasan al grupo anterior).
;==============================================================================

#PropDefaultRowHeight   = 30
#PropDefaultLabelWidth  = 120
#RadPropTag = #RadEventTag + 1      ; marca de los eventos del inspector (ver IsRadPosted)

Structure RadPropRow
  Type.i
  Label$
  Text$               ; texto (Text, Info), texto del botón
  Items$              ; combo: elementos separados por "|"
  Value.i             ; número, combo, casilla (para reconstruir)
  FValue.d            ; decimal (para reconstruir)
  Min.i
  Max.i
  FMin.d
  FMax.d
  Decimals.i
  *Owner              ; *RadPropData
  Box.i               ; contenedor donde están sus gadgets (separador: el de su grupo)
  LabelG.i            ; etiqueta (o cabecera, en un separador)
  Editor.i
  Collapsed.i         ; separador: grupo plegado
  Open.d              ; separador: fracción abierta que se ve (0..1, animada)
  Hidden.i            ; fila oculta por estar en un grupo plegado
  Disabled.i
  ; filas compuestas
  Extra.i             ; slider: campo del valor / color: campo hexadecimal
  Extra2.i            ; color RGBA: campo del alfa
  Button.i            ; color: botón "..." / vector: candado
  Steps.i             ; slider decimal: posiciones del TrackBar
  Components.i        ; vector: 2, 3 o 4
  Fields.i[4]         ; vector: un RadNumberGadget por componente
  V.d[4]              ; vector: valores
  Names$              ; vector: nombres de los componentes ("X|Y|Z|W")
  Flags.i             ; vector: #RadProperty_Lockable / _Locked
  Locked.i            ; vector: proporciones bloqueadas
  LockComp.i          ; vector: componente que se está editando (-1 = ninguno)
  LockBase.d[4]       ; vector: valores al empezar a editarlo
  ; archivos
  Pattern$            ; archivo, recurso: patrón del requester ("Imágenes|*.png;*.jpg|Todos|*")
  Info$               ; recurso: línea de información
  Thumb.i             ; recurso: miniatura (imagen reducida) o 0
  CustomThumb.i       ; recurso: la miniatura la ha puesto el programa
EndStructure

Structure RadPropData
  Gadget.i            ; número del inspector (el del ScrollArea)
  *SA.RadScrollArea
  Count.i
  Array Rows.i(0)     ; *RadPropRow por índice
  LabelWidth.i
  RowHeight.i
  SepStyle.i          ; #RadSeparator_*
  SepFront.i          ; -1 = del tema
  SepBack.i
  EventItem.i
  FirstBox.i          ; contenedor de las filas anteriores al primer separador (0 = ninguno)
EndStructure

Structure RadPropLabel Extends RadGadget
  *Row.RadPropRow
  Dragging.i
  DragX.d
  DragValue.d
EndStructure

Structure RadPropHeader Extends RadGadget
  *Row.RadPropRow
EndStructure

Structure RadPropSwatch Extends RadGadget
  *Row.RadPropRow
EndStructure

Structure RadPropThumb Extends RadGadget
  *Row.RadPropRow
EndStructure

Global NewMap PropDatas.i()         ; Str(inspector) -> *RadPropData
Global NewMap PropChildren.i()      ; Str(gadget de una fila) -> *RadPropRow
Global NewMap PropBoldFonts.i()
Global PropMeasureImage.i
Global PropDropBound.i              ; manejador de archivos soltados ya enlazado
#PropThumbPx = 128                  ; tamaño máximo de la miniatura guardada (nítida con DPI)
; Textos propios del inspector (por defecto en español): RadSetPropertyTexts()
Global PropAllFiles$   = "Todos los archivos (*)|*"
Global PropTextNone$     = "Ninguno"
Global PropTextNotFound$ = "No encontrado"
Global PropTextFolder$   = "Carpeta"

; las miniaturas de los recursos leen PNG y JPEG (decodificadores de PureBasic)
UsePNGImageDecoder()
UseJPEGImageDecoder()

Declare PropRebuild(*d.RadPropData)

;--- Utilidades --------------------------------------------------------------------

Procedure.i PropData(Gadget)
  If FindMapElement(PropDatas(), Str(Gadget)) : ProcedureReturn PropDatas() : EndIf
  ProcedureReturn 0
EndProcedure

Procedure.i PropRow(Gadget, Index)
  Protected *d.RadPropData = PropData(Gadget)
  If *d And Index >= 0 And Index < *d\Count : ProcedureReturn *d\Rows(Index) : EndIf
  ProcedureReturn 0
EndProcedure

Procedure.i PropIndexOf(*d.RadPropData, *r)
  Protected i
  For i = 0 To *d\Count - 1
    If *d\Rows(i) = *r : ProcedureReturn i : EndIf
  Next
  ProcedureReturn -1
EndProcedure

; Separador del grupo de una fila (0 si está antes del primero)
Procedure.i PropGroupOf(*d.RadPropData, *r.RadPropRow)
  Protected i = PropIndexOf(*d, *r), *s.RadPropRow
  While i >= 0
    *s = *d\Rows(i)
    If *s\Type = #RadProperty_Separator : ProcedureReturn *s : EndIf
    i - 1
  Wend
  ProcedureReturn 0
EndProcedure

Procedure.i PropScrubbable(*r.RadPropRow)
  ProcedureReturn Bool(*r\Type = #RadProperty_Number Or *r\Type = #RadProperty_Float)
EndProcedure

Procedure.i PropIsVector(*r.RadPropRow)
  ProcedureReturn Bool(*r\Type = #RadProperty_Vector2 Or *r\Type = #RadProperty_Vector3 Or *r\Type = #RadProperty_Vector4)
EndProcedure

Procedure.i PropIsColor(*r.RadPropRow)
  ProcedureReturn Bool(*r\Type = #RadProperty_Color Or *r\Type = #RadProperty_ColorAlpha)
EndProcedure

; Todos los gadgets de una fila (etiqueta, editor y piezas)
Procedure PropRowParts(*r.RadPropRow, List RowParts.i())
  Protected k
  ClearList(RowParts())
  If *r\LabelG : AddElement(RowParts()) : RowParts() = *r\LabelG : EndIf
  If *r\Editor : AddElement(RowParts()) : RowParts() = *r\Editor : EndIf
  If *r\Extra  : AddElement(RowParts()) : RowParts() = *r\Extra  : EndIf
  If *r\Extra2 : AddElement(RowParts()) : RowParts() = *r\Extra2 : EndIf
  If *r\Button : AddElement(RowParts()) : RowParts() = *r\Button : EndIf
  For k = 0 To 3
    If *r\Fields[k] : AddElement(RowParts()) : RowParts() = *r\Fields[k] : EndIf
  Next
EndProcedure

;--- Colores: "#RRGGBB" / "#RRGGBBAA" como el nativo ---------------------------------

Procedure.s PropColorHex(Color, WithAlpha)
  Protected h$ = "#" + RSet(Hex(Red(Color)), 2, "0") + RSet(Hex(Green(Color)), 2, "0") + RSet(Hex(Blue(Color)), 2, "0")
  If WithAlpha : h$ = h$ + RSet(Hex(Alpha(Color)), 2, "0") : EndIf
  ProcedureReturn h$
EndProcedure

; Lee "#RRGGBB" y, con AllowAlpha, "#RRGGBBAA" (sin alfa: opaco). #False si no es válido.
Procedure.i PropHexToColor(Text$, AllowAlpha, *Color.Integer)
  Protected t$ = Trim(Text$), n, i, c, d, v.q
  If Left(t$, 1) = "#" : t$ = Mid(t$, 2) : EndIf
  n = Len(t$)
  If n <> 6 And (n <> 8 Or AllowAlpha = #False) : ProcedureReturn #False : EndIf
  For i = 1 To n
    c = Asc(Mid(t$, i, 1))
    Select c
      Case '0' To '9' : d = c - '0'
      Case 'a' To 'f' : d = c - 'a' + 10
      Case 'A' To 'F' : d = c - 'A' + 10
      Default : ProcedureReturn #False
    EndSelect
    v = (v << 4) | d
  Next
  If n = 6 : v = (v << 8) | $FF : EndIf
  If AllowAlpha
    *Color\i = RGBA((v >> 24) & $FF, (v >> 16) & $FF, (v >> 8) & $FF, v & $FF)
  Else
    *Color\i = RGB((v >> 24) & $FF, (v >> 16) & $FF, (v >> 8) & $FF)
  EndIf
  ProcedureReturn #True
EndProcedure

;--- Vectores: "x, y, z", "x; y; z" o "x y z" como el nativo --------------------------
; La coma separa solo si va seguida de un espacio (si no, es coma decimal).

Declare.i PropParseFloat(Text$, *Value.Double)

Procedure.i PropTextToVector(Text$, Count, Array Values.d(1))
  Protected i, n = Len(Text$), c$, nx$, Token$, Found, Sep, v.d
  For i = 1 To n + 1
    If i <= n : c$ = Mid(Text$, i, 1) : nx$ = Mid(Text$, i + 1, 1) : Else : c$ = "" : EndIf
    Sep = Bool(c$ = "" Or c$ = ";" Or c$ = " " Or c$ = #TAB$ Or (c$ = "," And (nx$ = " " Or nx$ = #TAB$ Or nx$ = "")))
    If Sep
      If Token$ <> ""
        If Found = Count Or PropParseFloat(Token$, @v) = #False : ProcedureReturn #False : EndIf
        Values(Found) = v
        Found + 1
        Token$ = ""
      EndIf
    Else
      Token$ = Token$ + c$
    EndIf
  Next
  ProcedureReturn Bool(Found = Count)
EndProcedure

; Aviso al programa: EventGadget() = el inspector, RadPropertyEventItem() = la fila
Procedure PropNotify(*r.RadPropRow, EventType)
  Protected *d.RadPropData = *r\Owner, Window
  *d\EventItem = PropIndexOf(*d, *r)
  Window = FindWindowOf(*d\SA)
  If Window <> -1 : PostEvent(#PB_Event_Gadget, Window, *d\Gadget, EventType, #RadPropTag) : EndIf
EndProcedure

; Fuente en negrita de los títulos de grupo (la del tema, en negrita).
; LoadFont() no se puede llamar dibujando: con Load = #False solo se busca en la
; caché (0 si aún no está); se carga al recolocar el inspector (PropLayout).
Procedure.i PropBoldFont(*t.RadTheme, Load = #True)
  Protected Name$ = *t\FontName$, Size = *t\Value[#RadValue_FontSize], Key$, Font
  If Name$ = ""
    CompilerSelect #PB_Compiler_OS
      CompilerCase #PB_OS_Windows : Name$ = "Segoe UI"
      CompilerCase #PB_OS_MacOS   : Name$ = "Helvetica Neue"
      CompilerDefault             : Name$ = "Sans"
    CompilerEndSelect
  EndIf
  If Size <= 0
    CompilerSelect #PB_Compiler_OS
      CompilerCase #PB_OS_Windows : Size = 9
      CompilerCase #PB_OS_MacOS   : Size = 13
      CompilerDefault             : Size = 10
    CompilerEndSelect
  EndIf
  Key$ = Name$ + "|" + Str(Size)
  If FindMapElement(PropBoldFonts(), Key$) : ProcedureReturn PropBoldFonts() : EndIf
  If Load = #False : ProcedureReturn 0 : EndIf
  Font = LoadFont(#PB_Any, Name$, Size, #PB_Font_Bold)
  If Font = 0 : ProcedureReturn 0 : EndIf
  PropBoldFonts(Key$) = FontID(Font)
  ProcedureReturn FontID(Font)
EndProcedure

; Líneas que ocupa un texto partido por palabras en Width (unidades lógicas),
; como lo parte RadTextGadget
Procedure.i PropTextLines(Text$, FontID, Width.d)
  Protected Scale.d = DpiScale(), Pw.d = Width * Scale, Lines, i, j, Para$, Line$, Word$, Test$, w.d
  If Pw < 1 : ProcedureReturn 1 : EndIf
  If PropMeasureImage = 0 : PropMeasureImage = CreateImage(#PB_Any, 8, 8) : EndIf
  If PropMeasureImage = 0 Or StartDrawing(ImageOutput(PropMeasureImage)) = 0 : ProcedureReturn 1 : EndIf
  DrawingFont(FontID)
  Text$ = ReplaceString(ReplaceString(Text$, #CRLF$, #LF$), #CR$, #LF$)
  For i = 1 To CountString(Text$, #LF$) + 1
    Para$ = StringField(Text$, i, #LF$)
    Line$ = ""
    Lines + 1
    For j = 1 To CountString(Para$, " ") + 1
      Word$ = StringField(Para$, j, " ")
      If Line$ = "" : Test$ = Word$ : Else : Test$ = Line$ + " " + Word$ : EndIf
      If Line$ = "" Or TextWidth(Test$) <= Pw
        Line$ = Test$
      Else
        Lines + 1
        Line$ = Word$
      EndIf
      ; una palabra más ancha que la línea se corta por caracteres
      w = TextWidth(Line$)
      If w > Pw
        Lines + Int(w / Pw)
        Line$ = ""
      EndIf
    Next
  Next
  StopDrawing()
  ProcedureReturn MaxI(Lines, 1)
EndProcedure

;--- Etiqueta de una fila (se arrastra en las filas numéricas) ---------------------

Procedure PropLabelDraw(*g.RadPropLabel, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  DrawBackground(ParentBack(*g), Width, Height)
  ApplyFont(*g, *t)
  DrawTextBox(*g\Text$, 0, 0, Width, Height, #RadAlign_Left, GadgetTextColor(*g, *t))
EndProcedure

; Arrastrar en horizontal: 1 por píxel (0.1 con decimales); Mayús: 10 veces más
; fino; Ctrl: 10 veces más rápido. Como en el PropertyGadget nativo.
Procedure PropLabelEvent(*g.RadPropLabel, Type)
  Protected *r.RadPropRow = *g\Row, Stp.d, Mods, Old.d, v.d
  If *r = 0 Or PropScrubbable(*r) = #False Or *g\Disabled : ProcedureReturn : EndIf
  Select Type
    Case #PB_EventType_LeftButtonDown
      *g\Dragging  = #True
      *g\DragX     = CanvasMouseX(*g)
      *g\DragValue = RadGetGadgetValue(*r\Editor)
    Case #PB_EventType_LeftButtonUp
      *g\Dragging = #False
    Case #PB_EventType_MouseMove
      If *g\Dragging
        Mods = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Modifiers)
        If *r\Type = #RadProperty_Float And *r\Decimals > 0 : Stp = 0.1 : Else : Stp = 1 : EndIf
        If Mods & #PB_Canvas_Shift : Stp = Stp / 10 : EndIf
        CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
          If Mods & #PB_Canvas_Command : Stp = Stp * 10 : EndIf
        CompilerElse
          If Mods & #PB_Canvas_Control : Stp = Stp * 10 : EndIf
        CompilerEndIf
        v = *g\DragValue + (CanvasMouseX(*g) - *g\DragX) * Stp
        Old = RadGetGadgetValue(*r\Editor)
        RadSetGadgetValue(*r\Editor, v)              ; ajusta a Min/Max y a los decimales
        If RadGetGadgetValue(*r\Editor) <> Old : PropNotify(*r, #PB_EventType_Change) : EndIf
      EndIf
  EndSelect
EndProcedure

Procedure.i PropMakeLabel(*r.RadPropRow)
  Protected *g.RadPropLabel = AllocateStructure(RadPropLabel), Result
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type    = #RadType_PropLabel
  *g\Text$   = *r\Label$
  *g\Row     = *r
  *g\Draw    = @PropLabelDraw()
  *g\OnEvent = @PropLabelEvent()
  *g\Filter  = @NoEventFilter()
  Result = CreateRad(*g, #PB_Any, 0, 0, 10, 10, 0, #False)
  If Result And PropScrubbable(*r) : SetRadCursor(GetRad(Result), #PB_Cursor_LeftRight) : EndIf
  *r\LabelG = Result
  ProcedureReturn Result
EndProcedure

;--- Cabecera de un grupo (separador) ------------------------------------------------

Declare PropSetCollapsed(*r.RadPropRow, State, Animate)

; Objetivo de la animación: 1 = abierto, 0 = plegado
Procedure.d PropHeaderAnim(*g.RadPropHeader)
  If *g\Row And *g\Row\Collapsed : ProcedureReturn 0 : EndIf
  ProcedureReturn 1
EndProcedure

Procedure PropHeaderDraw(*g.RadPropHeader, Width.d, Height.d)
  Protected *r.RadPropRow = *g\Row, *d.RadPropData, *t.RadTheme = ThemeOf(*g)
  Protected t.d = AnimGet(*g, #Anim_Value), Hov.d = AnimGet(*g, #Anim_Hover)
  Protected Front, Back, IsBox, cx.d, cy.d, a.d, ca.d, sa.d, r.d = *t\Value[#RadValue_Radius]
  If *r = 0 : ProcedureReturn : EndIf
  *d = *r\Owner
  IsBox = Bool(*d\SepStyle = #RadSeparator_Box)

  ; la fracción abierta que se ve: el inspector se recoloca con ella
  If DrawPass = #Pass_Measure And Abs(t - *r\Open) > 0.0005
    *r\Open = t
    RedrawLater(*d\SA)
  EndIf

  If *g\Disabled
    Front = *t\Color[#RadColor_TextDisabled]
  ElseIf *d\SepFront <> -1
    Front = *d\SepFront
  Else
    Front = *t\Color[#RadColor_Text]
  EndIf
  If *d\SepBack <> -1 : Back = *d\SepBack : Else : Back = *t\Color[#RadColor_Control] : EndIf

  DrawBackground(ParentBack(*g), Width, Height)
  If ShapePass()
    If IsBox
      ; caja: la cabecera es parte de la tarjeta; resaltado suave con el ratón
      If Hov > 0.01
        VectorSourceColor(FadeColor(*t\Color[#RadColor_ControlHover], Hov))
        PathRoundBox(2, 2, Width - 4, Height - 4, MinD(r, 5))
        FillPath()
      EndIf
      If t > 0.01
        VectorSourceColor(FadeColor(*t\Color[#RadColor_Border], t))
        MovePathCursor(0, Snap(Height) - 0.5) : AddPathLine(Width, Snap(Height) - 0.5)
        StrokePath(1)
      EndIf
    Else
      ; clásica: banda de lado a lado
      VectorSourceColor(ColorLerp(Back, *t\Color[#RadColor_ControlHover], Hov * 0.6))
      AddPathBox(0, 1, Width, Height - 2)
      FillPath()
    EndIf
    If *g\Focused And *g\Disabled = #False
      VectorSourceColor(*t\Color[#RadColor_FocusRing])
      PathRoundBox(1.5, 2.5, Width - 3, Height - 5, MinD(r, 4))
      StrokePath(1.5)
    EndIf
    ; flecha: a la derecha plegado, hacia abajo abierto (gira con la animación)
    If IsBox : cx = 8 : Else : cx = 15 : EndIf
    cy = Height / 2
    a = Radian(t * 90) : ca = Cos(a) : sa = Sin(a)
    VectorSourceColor(Front)
    MovePathCursor(cx + (-2) * ca - (-4) * sa, cy + (-2) * sa + (-4) * ca)
    AddPathLine(cx + 2 * ca, cy + 2 * sa)
    AddPathLine(cx + (-2) * ca - 4 * sa, cy + (-2) * sa + 4 * ca)
    StrokePath(1.6, #PB_Path_RoundEnd | #PB_Path_RoundCorner)
  EndIf
  *g\FontID = PropBoldFont(*t, #False)
  If *g\FontID = 0 : RedrawLater(*d\SA) : EndIf       ; se carga al recolocar (no dibujando)
  ApplyFont(*g, *t)
  If IsBox
    DrawTextBox(*r\Label$, 21, 0, Width - 25, Height, #RadAlign_Left, Front)
  Else
    DrawTextBox(*r\Label$, 28, 0, Width - 34, Height, #RadAlign_Left, Front)
  EndIf
EndProcedure

Procedure PropHeaderEvent(*g.RadPropHeader, Type)
  Protected *r.RadPropRow = *g\Row, Key
  If *r = 0 Or *g\Disabled : ProcedureReturn : EndIf
  Select Type
    Case #PB_EventType_MouseEnter
      *g\Hover = #True : RedrawMain(*g)
    Case #PB_EventType_MouseLeave
      *g\Hover = #False : RedrawMain(*g)
    Case #PB_EventType_LeftClick
      PropSetCollapsed(*r, Bool(*r\Collapsed = #False), #True)
    Case #PB_EventType_KeyDown
      Key = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
      Select Key
        Case #PB_Shortcut_Space, #PB_Shortcut_Return
          PropSetCollapsed(*r, Bool(*r\Collapsed = #False), #True)
        Case #PB_Shortcut_Left
          If *r\Collapsed = #False : PropSetCollapsed(*r, #True, #True) : EndIf
        Case #PB_Shortcut_Right
          If *r\Collapsed : PropSetCollapsed(*r, #False, #True) : EndIf
      EndSelect
  EndSelect
EndProcedure

Procedure.i PropMakeHeader(*r.RadPropRow)
  Protected *g.RadPropHeader = AllocateStructure(RadPropHeader), Result
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type      = #RadType_PropHeader
  *g\Row       = *r
  *g\Draw      = @PropHeaderDraw()
  *g\OnEvent   = @PropHeaderEvent()
  *g\Filter    = @NoEventFilter()
  *g\Animated  = #True
  *g\AnimValue = @PropHeaderAnim()
  Result = CreateRad(*g, #PB_Any, 0, 0, 10, 10)
  If Result : SetRadCursor(GetRad(Result), #PB_Cursor_Hand) : EndIf
  *r\LabelG = Result
  ProcedureReturn Result
EndProcedure

;--- Filas de color ---------------------------------------------------------------------

; Muestra: el color sobre un tablero de ajedrez (para ver la transparencia)
Procedure PropSwatchDraw(*g.RadPropSwatch, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g), *r.RadPropRow = *g\Row, Color, x.d, y.d, Cell.d = 6, rr.d, Border
  DrawBackground(ParentBack(*g), Width, Height)
  If *r = 0 Or ShapePass() = #False : ProcedureReturn : EndIf
  rr = MinD(*t\Value[#RadValue_Radius], 4)
  Color = *r\Value
  If *r\Type = #RadProperty_Color : Color = RGBA(Red(Color), Green(Color), Blue(Color), 255) : EndIf
  SaveVectorState()
  PathRoundBox(0.5, 0.5, Width - 1, Height - 1, rr)
  ClipPath(#PB_Path_Preserve)
  VectorSourceColor(RGBA(255, 255, 255, 255))
  FillPath()
  If Alpha(Color) < 255
    VectorSourceColor(RGBA(200, 200, 200, 255))
    y = 0
    While y < Height
      x = Bool(Int(y / Cell) & 1) * Cell
      While x < Width
        AddPathBox(x, y, Cell, Cell)
        x = x + 2 * Cell
      Wend
      y = y + Cell
    Wend
    FillPath()
  EndIf
  VectorSourceColor(Color)
  AddPathBox(0, 0, Width, Height)
  FillPath()
  RestoreVectorState()
  If *g\Disabled : Border = *t\Color[#RadColor_BorderDisabled] : Else : Border = *t\Color[#RadColor_Border] : EndIf
  VectorSourceColor(Border)
  PathRoundBox(0.5, 0.5, Width - 1, Height - 1, rr)
  StrokePath(1)
EndProcedure

; Pone el color de una fila y actualiza sus piezas (Hex = #False: no tocar el campo
; hexadecimal, porque el usuario está escribiendo en él)
Procedure PropSetColor(*r.RadPropRow, Color, Hex)
  If *r\Type = #RadProperty_Color : Color = RGB(Red(Color), Green(Color), Blue(Color)) : EndIf
  *r\Value = Color
  If *r\Editor : RedrawLater(GetRad(*r\Editor)) : EndIf
  If Hex And *r\Extra : RadSetGadgetText(*r\Extra, PropColorHex(Color, Bool(*r\Type = #RadProperty_ColorAlpha))) : EndIf
  If *r\Extra2 : RadSetGadgetValue(*r\Extra2, Alpha(Color)) : EndIf
EndProcedure

; Selector de color del sistema (sin alfa: se conserva el actual). Si se cancela, no cambia.
Procedure PropPickColor(*r.RadPropRow)
  Protected c = ColorRequester(RGB(Red(*r\Value), Green(*r\Value), Blue(*r\Value))), New
  If c = -1 : ProcedureReturn : EndIf
  If *r\Type = #RadProperty_ColorAlpha
    New = RGBA(Red(c), Green(c), Blue(c), Alpha(*r\Value))
  Else
    New = RGB(Red(c), Green(c), Blue(c))
  EndIf
  If New <> *r\Value
    PropSetColor(*r, New, #True)
    PropNotify(*r, #PB_EventType_Change)
  EndIf
EndProcedure

Procedure PropSwatchEvent(*g.RadPropSwatch, Type)
  If *g\Row And *g\Disabled = #False And Type = #PB_EventType_LeftClick : PropPickColor(*g\Row) : EndIf
EndProcedure

Procedure.i PropMakeSwatch(*r.RadPropRow)
  Protected *g.RadPropSwatch = AllocateStructure(RadPropSwatch), Result
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type    = #RadType_PropSwatch
  *g\Row     = *r
  *g\Draw    = @PropSwatchDraw()
  *g\ShapesOnly = #True
  *g\OnEvent = @PropSwatchEvent()
  *g\Filter  = @NoEventFilter()
  Result = CreateRad(*g, #PB_Any, 0, 0, 10, 10, 0, #False)
  If Result : SetRadCursor(GetRad(Result), #PB_Cursor_Hand) : EndIf
  ProcedureReturn Result
EndProcedure

;--- Sliders decimales: posición del TrackBar (0..Steps) <-> valor ------------------------

Procedure.i PropSliderPos(*r.RadPropRow, Value.d)
  Protected Range.d = *r\FMax - *r\FMin
  If Range <= 0 Or *r\Steps <= 0 : ProcedureReturn 0 : EndIf
  ProcedureReturn Round((Value - *r\FMin) * *r\Steps / Range, #PB_Round_Nearest)
EndProcedure

Procedure.d PropSliderValue(*r.RadPropRow, Pos)
  If *r\Steps <= 0 : ProcedureReturn *r\FMin : EndIf
  ProcedureReturn *r\FMin + (*r\FMax - *r\FMin) * Pos / *r\Steps
EndProcedure

; Slider decimal cambiado por código (ajusta a Min/Max y a los decimales)
Procedure PropSetSliderFloat(*r.RadPropRow, Value.d)
  If *r\Extra
    RadSetGadgetValue(*r\Extra, Value)
    *r\FValue = RadGetGadgetValue(*r\Extra)
    RadSetGadgetState(*r\Editor, PropSliderPos(*r, *r\FValue))
  Else
    *r\FValue = ClampD(Value, *r\FMin, *r\FMax)
  EndIf
EndProcedure

;--- Vectores --------------------------------------------------------------------------------

Procedure PropLockIcon(*r.RadPropRow)
  If *r\Button = 0 : ProcedureReturn : EndIf
  If *r\Locked
    RadSetGadgetIcon(*r\Button, RadSymbolImage(#RadSymbol_Lock), #RadIcon_Tint, 14)
  Else
    RadSetGadgetIcon(*r\Button, RadSymbolImage(#RadSymbol_LockOpen), #RadIcon_Tint, 14)
  EndIf
  RadSetGadgetState(*r\Button, *r\Locked)
EndProcedure

; Un componente ha cambiado (escrito o arrastrado). Con las proporciones bloqueadas
; los demás se escalan respecto a los valores del inicio de la edición, para que
; pasar por 0 al escribir "0.5" no las pierda. Si el componente valía 0, no cambian.
Procedure PropVectorChanged(*r.RadPropRow, k)
  Protected v.d = RadGetGadgetValue(*r\Fields[k]), i, Ratio.d
  If *r\LockComp <> k
    For i = 0 To 3 : *r\LockBase[i] = *r\V[i] : Next
    *r\LockComp = k
  EndIf
  If *r\Locked And *r\LockBase[k] <> 0
    Ratio = v / *r\LockBase[k]
    For i = 0 To *r\Components - 1
      If i <> k
        RadSetGadgetValue(*r\Fields[i], *r\LockBase[i] * Ratio)
        *r\V[i] = RadGetGadgetValue(*r\Fields[i])
      EndIf
    Next
  EndIf
  *r\V[k] = v
  PropNotify(*r, #PB_EventType_Change)
EndProcedure

; Vector cambiado por código (sin bloqueo ni eventos)
Procedure PropSetVector(*r.RadPropRow, Array Values.d(1))
  Protected i
  For i = 0 To *r\Components - 1
    If *r\Fields[i]
      RadSetGadgetValue(*r\Fields[i], Values(i))
      *r\V[i] = RadGetGadgetValue(*r\Fields[i])
    Else
      *r\V[i] = Values(i)
    EndIf
  Next
  *r\LockComp = -1
EndProcedure

Procedure.s PropVectorName(*r.RadPropRow, k)
  Protected n$ = StringField(*r\Names$, k + 1, "|")
  If n$ = "" : n$ = StringField("X|Y|Z|W", k + 1, "|") : EndIf
  ProcedureReturn n$
EndProcedure

;--- Filas de archivo, carpeta y recurso ----------------------------------------------------

; Comodines * y ? sin distinguir mayúsculas
Procedure.i PropWild(Pat$, Str$)
  Protected i, c$
  If Pat$ = "" : ProcedureReturn Bool(Str$ = "") : EndIf
  c$ = Left(Pat$, 1)
  If c$ = "*"
    For i = 0 To Len(Str$)
      If PropWild(Mid(Pat$, 2), Mid(Str$, i + 1)) : ProcedureReturn #True : EndIf
    Next
    ProcedureReturn #False
  EndIf
  If Str$ = "" : ProcedureReturn #False : EndIf
  If c$ <> "?" And LCase(c$) <> LCase(Left(Str$, 1)) : ProcedureReturn #False : EndIf
  ProcedureReturn PropWild(Mid(Pat$, 2), Mid(Str$, 2))
EndProcedure

; ¿Cumple la ruta alguno de los filtros del patrón? Los filtros son los campos pares
; ("Imágenes|*.png;*.jpg|Todos|*"); sin patrón o sin filtros se acepta todo.
Procedure.i PropMatchesPattern(Pattern$, Path$)
  Protected File$ = GetFilePart(Path$), n, i, j, Filters$, f$, HasFilters
  If Pattern$ = "" : ProcedureReturn #True : EndIf
  n = CountString(Pattern$, "|") + 1
  For i = 2 To n Step 2
    Filters$ = StringField(Pattern$, i, "|")
    For j = 1 To CountString(Filters$, ";") + 1
      f$ = Trim(StringField(Filters$, j, ";"))
      If f$ <> ""
        HasFilters = #True
        If PropWild(f$, File$) : ProcedureReturn #True : EndIf
      EndIf
    Next
  Next
  ProcedureReturn Bool(HasFilters = #False)
EndProcedure

Procedure.s PropFileSize(Bytes.q)
  If Bytes < 1024 : ProcedureReturn Str(Bytes) + " bytes" : EndIf
  If Bytes < 1024 * 1024 : ProcedureReturn StrD(Bytes / 1024.0, 1) + " KB" : EndIf
  ProcedureReturn StrD(Bytes / (1024.0 * 1024.0), 1) + " MB"
EndProcedure

Procedure PropFreeThumb(*r.RadPropRow)
  If *r\Thumb And IsImage(*r\Thumb) : FreeImage(*r\Thumb) : EndIf
  *r\Thumb = 0
  *r\CustomThumb = #False
EndProcedure

; Reduce una imagen (en su sitio) para que quepa en Size x Size, sin deformarla
Procedure PropShrinkImage(Image, Size)
  Protected w = ImageWidth(Image), h = ImageHeight(Image), k.d
  If w > Size Or h > Size
    If w > h : k = Size / w : Else : k = Size / h : EndIf
    ResizeImage(Image, MaxI(Round(w * k, #PB_Round_Nearest), 1), MaxI(Round(h * k, #PB_Round_Nearest), 1))
  EndIf
EndProcedure

; Miniatura e información a partir de la ruta: imagen -> "512 × 256 · 12.3 KB",
; otro archivo -> "OBJ · 12.3 KB"; si no existe "No encontrado"; vacía "Ninguno"
Procedure PropUpdateResource(*r.RadPropRow)
  Protected Size.q, Image, Info$
  PropFreeThumb(*r)
  If *r\Text$ = ""
    Info$ = PropTextNone$
  Else
    Size = FileSize(*r\Text$)
    If Size = -1
      Info$ = PropTextNotFound$
    ElseIf Size = -2
      Info$ = PropTextFolder$
    Else
      Image = LoadImage(#PB_Any, *r\Text$)
      If Image
        Info$ = Str(ImageWidth(Image)) + " " + Chr($D7) + " " + Str(ImageHeight(Image))
        PropShrinkImage(Image, #PropThumbPx)
        *r\Thumb = Image
      Else
        Info$ = UCase(GetExtensionPart(*r\Text$))
      EndIf
      If Info$ <> "" : Info$ = Info$ + " " + Chr($B7) + " " : EndIf
      Info$ = Info$ + PropFileSize(Size)
    EndIf
  EndIf
  *r\Info$ = Info$
  If *r\Extra : RadSetGadgetText(*r\Extra, Info$) : EndIf
  If *r\Extra2 : RedrawLater(GetRad(*r\Extra2)) : EndIf
EndProcedure

; Ruta cambiada (requester, archivo soltado o por código): sin eventos
Procedure PropSetPath(*r.RadPropRow, Path$)
  *r\Text$ = Path$
  If *r\Editor : RadSetGadgetText(*r\Editor, Path$) : EndIf
  If *r\Type = #RadProperty_Resource : PropUpdateResource(*r) : EndIf
EndProcedure

; Requester del sistema: la etiqueta como título y la ruta actual preseleccionada.
; Si se cancela, no cambia.
Procedure PropPickPath(*r.RadPropRow)
  Protected p$
  Select *r\Type
    Case #RadProperty_Folder
      p$ = PathRequester(*r\Label$, *r\Text$)
    Case #RadProperty_File
      If *r\Flags & #RadProperty_FileSave
        p$ = SaveFileRequester(*r\Label$, *r\Text$, *r\Pattern$, 0)
      Else
        p$ = OpenFileRequester(*r\Label$, *r\Text$, *r\Pattern$, 0)
      EndIf
    Case #RadProperty_Resource
      p$ = OpenFileRequester(*r\Label$, *r\Text$, *r\Pattern$, 0)
  EndSelect
  If p$ <> "" And p$ <> *r\Text$
    PropSetPath(*r, p$)
    PropNotify(*r, #PB_EventType_Change)
  EndIf
EndProcedure

; Miniatura: la imagen ajustada sobre un fondo claro, o un icono de archivo con su
; extensión; nada si la ruta está vacía
Procedure PropThumbDraw(*g.RadPropThumb, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g), *r.RadPropRow = *g\Row, rr.d, Border, Back, Muted, Opacity = 255
  Protected ph.d, pw.d, px.d, py.d, Fold.d, Ext$
  DrawBackground(ParentBack(*g), Width, Height)
  If *r = 0 : ProcedureReturn : EndIf
  rr = MinD(*t\Value[#RadValue_Radius], 6)
  If *g\Disabled
    Border = *t\Color[#RadColor_BorderDisabled] : Back = *t\Color[#RadColor_ControlDisabled] : Opacity = 110
    Muted = *t\Color[#RadColor_TextDisabled]
  Else
    Border = *t\Color[#RadColor_Border] : Back = *t\Color[#RadColor_Field]
    Muted = *t\Color[#RadColor_TextMuted]
  EndIf
  DrawRoundBox(0, 0, Width, Height, rr, Back, Border, 1)
  If *r\Thumb And IsImage(*r\Thumb)
    DrawImageFit(ImageID(*r\Thumb), ImageWidth(*r\Thumb), ImageHeight(*r\Thumb), 3, 3, Width - 6, Height - 6, Opacity)
  ElseIf *r\Text$ <> ""
    ; hoja con la esquina doblada y la extensión
    ph = Height * 0.72 : pw = ph * 0.78
    px = (Width - pw) / 2 : py = (Height - ph) / 2 : Fold = pw * 0.28
    If ShapePass()
      MovePathCursor(px, py) : AddPathLine(px + pw - Fold, py) : AddPathLine(px + pw, py + Fold)
      AddPathLine(px + pw, py + ph) : AddPathLine(px, py + ph) : ClosePath()
      VectorSourceColor(*t\Color[#RadColor_Control])
      FillPath(#PB_Path_Preserve)
      VectorSourceColor(Muted)
      StrokePath(1.5, #PB_Path_RoundCorner)
      MovePathCursor(px + pw - Fold, py) : AddPathLine(px + pw - Fold, py + Fold) : AddPathLine(px + pw, py + Fold)
      StrokePath(1.5, #PB_Path_RoundCorner | #PB_Path_RoundEnd)
    EndIf
    Ext$ = UCase(GetExtensionPart(*r\Text$))
    If Ext$ = "" : Ext$ = "?" : EndIf
    ApplyFont(*g, *t)
    DrawTextBox(Ext$, px + 2, py + Fold, pw - 4, ph - Fold, #RadAlign_Center, Muted)
  EndIf
EndProcedure

Procedure PropThumbEvent(*g.RadPropThumb, Type)
  If *g\Row And *g\Disabled = #False And Type = #PB_EventType_LeftClick : PropPickPath(*g\Row) : EndIf
EndProcedure

Procedure.i PropMakeThumb(*r.RadPropRow)
  Protected *g.RadPropThumb = AllocateStructure(RadPropThumb), Result
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type    = #RadType_PropThumb
  *g\Row     = *r
  *g\Draw    = @PropThumbDraw()
  *g\OnEvent = @PropThumbEvent()
  *g\Filter  = @NoEventFilter()
  Result = CreateRad(*g, #PB_Any, 0, 0, 10, 10, 0, #False)
  If Result : SetRadCursor(GetRad(Result), #PB_Cursor_Hand) : EndIf
  ProcedureReturn Result
EndProcedure

; Archivos (o texto) soltados sobre la miniatura o la ruta de un recurso: se usa el
; primero, y solo si cumple el patrón y no es una carpeta (el requester del recurso
; solo elige archivos)
Procedure PropDropHandler()
  Protected *r.RadPropRow, d$, p$
  If FindMapElement(PropChildren(), Str(EventGadget())) = 0 : ProcedureReturn : EndIf
  *r = PropChildren()
  If *r\Type <> #RadProperty_Resource Or *r\Disabled : ProcedureReturn : EndIf
  If EventDropType() = #PB_Drop_Files : d$ = EventDropFiles() : Else : d$ = EventDropText() : EndIf
  d$ = ReplaceString(d$, #CR$, #LF$)
  p$ = Trim(StringField(d$, 1, #LF$))
  If p$ <> "" And p$ <> *r\Text$ And FileSize(p$) <> -2 And PropMatchesPattern(*r\Pattern$, p$)
    PropSetPath(*r, p$)
    PropNotify(*r, #PB_EventType_Change)
  EndIf
EndProcedure

Procedure PropEnableDrop(Gadget)
  If Gadget = 0 : ProcedureReturn : EndIf
  EnableGadgetDrop(Gadget, #PB_Drop_Files, #PB_Drag_Copy)
  EnableGadgetDrop(Gadget, #PB_Drop_Text, #PB_Drag_Copy)
EndProcedure

;--- Plegar / desplegar ----------------------------------------------------------------

Procedure PropShowRow(*r.RadPropRow, Show)
  Protected NewList RowParts.i()
  If *r\Hidden = Bool(Show = #False) : ProcedureReturn : EndIf
  *r\Hidden = Bool(Show = #False)
  PropRowParts(*r, RowParts())
  ForEach RowParts() : RadHideGadget(RowParts(), *r\Hidden) : Next
EndProcedure

; Animate = #False (por código): sin animación, como el nativo
Procedure PropSetCollapsed(*r.RadPropRow, State, Animate)
  Protected *d.RadPropData = *r\Owner, *h.RadGadget, i, *o.RadPropRow
  If *r\Type <> #RadProperty_Separator : ProcedureReturn : EndIf
  *r\Collapsed = Bool(State)
  *h = GetRad(*r\LabelG)
  If Animate = #False Or *h = 0
    *r\Open = 1 - *r\Collapsed
    If *h : *h\Anim[#Anim_Value] = *r\Open : *h\AnimTo[#Anim_Value] = *r\Open : EndIf
  EndIf
  ; al abrir, sus filas se ven ya (el contenedor las recorta mientras crece)
  If *r\Collapsed = #False
    For i = PropIndexOf(*d, *r) + 1 To *d\Count - 1
      *o = *d\Rows(i)
      If *o\Type = #RadProperty_Separator : Break : EndIf
      PropShowRow(*o, #True)
    Next
  EndIf
  If *h : RedrawLater(*h) : EndIf
  RedrawLater(*d\SA)
EndProcedure

;--- Disposición -------------------------------------------------------------------------

; Mueve/redimensiona un gadget de la fila; si cambia de tamaño se redibuja
Procedure PropPlace(Gadget, x, y, Width, Height)
  Protected Sized
  If Gadget = 0 Or IsGadget(Gadget) = 0 : ProcedureReturn : EndIf
  Width = MaxI(Width, 1) : Height = MaxI(Height, 1)
  Sized = Bool(GadgetWidth(Gadget) <> Width Or GadgetHeight(Gadget) <> Height)
  PlaceGadget(Gadget, x, y, Width, Height)
  If Sized : RedrawLater(GetRad(Gadget)) : EndIf
EndProcedure

; Alto de una fila en un grupo de ancho GroupW
Procedure.i PropRowHeight(*d.RadPropData, *r.RadPropRow, GroupW)
  Protected *e.RadGadget, *t.RadTheme, lh.d, Lines, ew
  If *r\Type = #RadProperty_Info And *r\Editor
    *e = GetRad(*r\Editor)
    If *e
      *t = ThemeOf(*e)
      lh = FontLineHeight(GadgetFontID(*e, *t))
      ew = GroupW - *d\LabelWidth - 8
      Lines = PropTextLines(*r\Text$, GadgetFontID(*e, *t), ew)
      If Lines > 1 : ProcedureReturn MaxI(*d\RowHeight, Round(Lines * lh + (*d\RowHeight - lh), #PB_Round_Up)) : EndIf
    EndIf
  EndIf
  If *r\Type = #RadProperty_Resource : ProcedureReturn 2 * *d\RowHeight : EndIf
  ProcedureReturn *d\RowHeight
EndProcedure

Procedure PropPlaceRow(*d.RadPropData, *r.RadPropRow, y, GroupW, h)
  Protected RowH = *d\RowHeight, LW = *d\LabelWidth, lx, ex, ew, *e.RadGadget, lh.d
  Protected vw, sw, bw, aw, tw, x, n, k, fw, lockw, th, w
  If *d\SepStyle = #RadSeparator_Box : lx = 10 : ew = GroupW - LW - 8 : Else : lx = 8 : ew = GroupW - LW - 4 : EndIf
  ex = LW
  ew = MaxI(ew, 40)
  PropPlace(*r\LabelG, lx, y, LW - lx - 4, RowH)
  Select *r\Type
    Case #RadProperty_Info
      ; texto de varias líneas: la primera, a la altura de las demás filas
      *e = GetRad(*r\Editor) : lh = 16
      If *e : lh = FontLineHeight(GadgetFontID(*e, ThemeOf(*e))) : EndIf
      PropPlace(*r\Editor, ex + 2, y + Round((RowH - lh) / 2, #PB_Round_Down), ew - 2, h - (RowH - lh) + 2)
    Case #RadProperty_Slider, #RadProperty_SliderFloat
      ; [slider][valor]
      If *r\Type = #RadProperty_Slider : vw = 56 : Else : vw = 72 : EndIf
      vw = MinI(vw, ew / 2)
      PropPlace(*r\Editor, ex, y + 2, ew - vw - 4, RowH - 4)
      PropPlace(*r\Extra, ex + ew - vw, y + 2, vw, RowH - 4)
    Case #RadProperty_Color, #RadProperty_ColorAlpha
      ; [muestra][#RRGGBB][A 255][...]
      sw = 36 : bw = 32
      If *r\Type = #RadProperty_ColorAlpha : aw = 64 : EndIf
      tw = MaxI(ew - sw - 4 - bw - 4 - aw - Bool(aw > 0) * 4, 20)
      x = ex
      PropPlace(*r\Editor, x, y + 4, sw, RowH - 8) : x = x + sw + 4
      PropPlace(*r\Extra, x, y + 2, tw, RowH - 4) : x = x + tw + 4
      If aw : PropPlace(*r\Extra2, x, y + 2, aw, RowH - 4) : EndIf
      PropPlace(*r\Button, ex + ew - bw, y + 2, bw, RowH - 4)
    Case #RadProperty_Vector2, #RadProperty_Vector3, #RadProperty_Vector4
      ; [X 1.00][Y 2.00][Z 3.00][candado]
      n = MaxI(*r\Components, 1)
      If *r\Button : lockw = 28 + 6 : EndIf
      fw = MaxI((ew - lockw - (n - 1) * 6) / n, 30)
      For k = 0 To n - 1
        PropPlace(*r\Fields[k], ex + k * (fw + 6), y + 2, fw, RowH - 4)
      Next
      If *r\Button : PropPlace(*r\Button, ex + ew - 28, y + 2, 28, RowH - 4) : EndIf
    Case #RadProperty_File, #RadProperty_Folder
      ; [ruta][carpeta]
      bw = 32
      PropPlace(*r\Editor, ex, y + 2, MaxI(ew - bw - 4, 20), RowH - 4)
      PropPlace(*r\Button, ex + ew - bw, y + 2, bw, RowH - 4)
    Case #RadProperty_Resource
      ; [miniatura][ruta][carpeta]
      ;            [información]
      bw = 32
      th = 2 * RowH - 4
      PropPlace(*r\Extra2, ex, y + 2, th, th)
      x = ex + th + 6 : w = MaxI(ew - th - 6, 40)
      PropPlace(*r\Editor, x, y + 2, MaxI(w - bw - 4, 20), RowH - 4)
      PropPlace(*r\Button, x + w - bw, y + 2, bw, RowH - 4)
      PropPlace(*r\Extra, x + 4, y + RowH, w - 4, RowH - 2)
    Default
      PropPlace(*r\Editor, ex, y + 2, ew, RowH - 4)
  EndSelect
EndProcedure

; Recorre los grupos: calcula el alto total y, con Place, coloca todo
Procedure.i PropFlow(*d.RadPropData, W, Place)
  Protected i, j, *r.RadPropRow, *sep.RadPropRow, y, gx, gw, gh, Content, h, IsBox, M, Gap, Pad, First = #True
  Protected HeaderH = *d\RowHeight, Show, *bt.RadTheme, cr, cb
  IsBox = Bool(*d\SepStyle = #RadSeparator_Box)
  M = 6 * IsBox : Gap = 6 * IsBox : Pad = 4 * IsBox
  i = 0
  While i < *d\Count
    *r = *d\Rows(i)
    If *r\Type = #RadProperty_Separator
      *sep = *r : i + 1
      If First : y + M : Else : y + Gap : EndIf
    Else
      *sep = 0                                     ; filas antes del primer separador
      If IsBox : y + M : EndIf
    EndIf
    First = #False
    gx = M : gw = W - 2 * M
    ; filas del grupo
    Content = 0
    If *sep : Show = Bool(*sep\Collapsed = #False Or *sep\Open > 0.001) : Else : Show = #True : EndIf
    j = i
    While j < *d\Count
      *r = *d\Rows(j)
      If *r\Type = #RadProperty_Separator : Break : EndIf
      h = PropRowHeight(*d, *r, gw)
      If Place
        PropShowRow(*r, Show)
        PropPlaceRow(*d, *r, Bool(*sep <> 0) * HeaderH + Content, gw, h)
      EndIf
      Content + h
      j + 1
    Wend
    If *sep
      If Content > 0 : Content + Pad : EndIf
      gh = HeaderH + Round(*sep\Open * Content, #PB_Round_Nearest)
      If Place
        PropPlace(*sep\Box, gx, y, gw, gh)
        If IsBox
          ; dentro de la tarjeta, sin tapar su borde ni sus esquinas redondeadas
          *bt = ThemeOf(GetRad(*sep\Box))
          cr = Round(MaxD(*bt\Value[#RadValue_Radius], 0), #PB_Round_Up)
          cb = Round(MaxD(*bt\Value[#RadValue_BorderWidth], 0), #PB_Round_Up)
          cr = MinI(cr, HeaderH / 2)
          PropPlace(*sep\LabelG, cr, cb, gw - 2 * cr, HeaderH - 2 * cb)
        Else
          PropPlace(*sep\LabelG, 0, 0, gw, HeaderH)
        EndIf
      EndIf
    Else
      gh = Content
      If Place And *d\FirstBox : PropPlace(*d\FirstBox, gx, y, gw, MaxI(gh, 1)) : EndIf
    EndIf
    y + gh
    i = j
  Wend
  If IsBox And *d\Count > 0 : y + M : EndIf
  ProcedureReturn y
EndProcedure

; Carga (fuera del dibujo) la negrita del tema de cada cabecera
Procedure PropLoadFonts(*d.RadPropData)
  Protected i, *r.RadPropRow, *h.RadGadget
  For i = 0 To *d\Count - 1
    *r = *d\Rows(i)
    If *r\Type = #RadProperty_Separator And *r\LabelG
      *h = GetRad(*r\LabelG)
      If *h And PropBoldFont(ThemeOf(*h), #False) = 0
        PropBoldFont(ThemeOf(*h))
        RedrawLater(*h)
      EndIf
    EndIf
  Next
EndProcedure

; Layout del ScrollArea: calcula el área interior y coloca los grupos
Procedure PropLayout(*sa.RadScrollArea)
  Protected *d.RadPropData = PropData(*sa\Gadget), W, H
  If *d
    W = *sa\AW
    H = PropFlow(*d, W, #False)
    If H > *sa\AH : W = *sa\AW - *sa\ScrollW : H = PropFlow(*d, W, #False) : EndIf
    W = MaxI(W, 1)
    *sa\InnerW = W
    *sa\InnerH = MaxI(H, 1)
  EndIf
  ScrollAreaLayout(*sa)
  If *d
    PropFlow(*d, W, #True)
    PropLoadFonts(*d)
  EndIf
EndProcedure

;--- Construcción de las filas --------------------------------------------------------------

Declare PropChildEvent()

Procedure PropBind(*r.RadPropRow, Gadget)
  If Gadget = 0 : ProcedureReturn : EndIf
  PropChildren(Str(Gadget)) = *r
  BindGadgetEvent(Gadget, @PropChildEvent())
EndProcedure

; Eventos de los gadgets de las filas (los que manda Radget, no los del canvas)
Procedure PropChildEvent()
  Protected *r.RadPropRow, g = EventGadget(), Type = EventType(), k, v.d, *c.RadGadget
  If FindMapElement(PropChildren(), Str(g)) = 0 : ProcedureReturn : EndIf
  *r = PropChildren()
  ; eventos del propio canvas: perder el foco, y el clic del ratón en botones y
  ; casillas (lo manda el canvas y lo valida el filtro del gadget; el del teclado,
  ; Espacio o Intro, sí lo envía Radget)
  If IsRadPosted() = #False
    If Type = #PB_EventType_LostFocus
      If PropIsColor(*r) And g = *r\Extra
        RadSetGadgetText(*r\Extra, PropColorHex(*r\Value, Bool(*r\Type = #RadProperty_ColorAlpha)))
      ElseIf PropIsVector(*r)
        *r\LockComp = -1                  ; la próxima edición toma una base nueva
      EndIf
      ProcedureReturn
    EndIf
    *c = GetRad(g)
    If Type <> #PB_EventType_LeftClick Or *c = 0 Or *c\Filter = 0 Or *c\Suppressed : ProcedureReturn : EndIf
    If *c\Filter(*c, Type) <> #PB_EventType_LeftClick : ProcedureReturn : EndIf
  EndIf
  Select *r\Type
    Case #RadProperty_Text
      If Type = #PB_EventType_Change
        *r\Text$ = RadGetGadgetText(*r\Editor)
        PropNotify(*r, #PB_EventType_Change)
      EndIf
    Case #RadProperty_Number, #RadProperty_Float, #RadProperty_Combo
      If Type = #PB_EventType_Change : PropNotify(*r, #PB_EventType_Change) : EndIf
    Case #RadProperty_CheckBox
      If Type = #PB_EventType_LeftClick : PropNotify(*r, #PB_EventType_Change) : EndIf
    Case #RadProperty_Button
      If Type = #PB_EventType_LeftClick : PropNotify(*r, #PB_EventType_LeftClick) : EndIf
    Case #RadProperty_Slider
      If Type = #PB_EventType_Change
        If g = *r\Editor
          RadSetGadgetValue(*r\Extra, RadGetGadgetState(*r\Editor))
        Else
          RadSetGadgetState(*r\Editor, RadGetGadgetState(*r\Extra))
        EndIf
        PropNotify(*r, #PB_EventType_Change)
      EndIf
    Case #RadProperty_SliderFloat
      If Type = #PB_EventType_Change
        If g = *r\Editor
          RadSetGadgetValue(*r\Extra, PropSliderValue(*r, RadGetGadgetState(*r\Editor)))
          *r\FValue = RadGetGadgetValue(*r\Extra)
        Else
          *r\FValue = RadGetGadgetValue(*r\Extra)
          RadSetGadgetState(*r\Editor, PropSliderPos(*r, *r\FValue))
        EndIf
        PropNotify(*r, #PB_EventType_Change)
      EndIf
    Case #RadProperty_Color, #RadProperty_ColorAlpha
      If g = *r\Button And Type = #PB_EventType_LeftClick
        PropPickColor(*r)
      ElseIf g = *r\Extra And Type = #PB_EventType_Change
        ; hexadecimal escrito: solo cuenta si es un color válido
        If PropHexToColor(RadGetGadgetText(*r\Extra), Bool(*r\Type = #RadProperty_ColorAlpha), @k)
          If k <> *r\Value : PropSetColor(*r, k, #False) : PropNotify(*r, #PB_EventType_Change) : EndIf
        EndIf
      ElseIf g = *r\Extra2 And Type = #PB_EventType_Change
        k = RGBA(Red(*r\Value), Green(*r\Value), Blue(*r\Value), RadGetGadgetState(*r\Extra2))
        If k <> *r\Value : PropSetColor(*r, k, #True) : PropNotify(*r, #PB_EventType_Change) : EndIf
      EndIf
    Case #RadProperty_File, #RadProperty_Folder, #RadProperty_Resource
      If g = *r\Button And Type = #PB_EventType_LeftClick
        PropPickPath(*r)
      ElseIf g = *r\Editor And Type = #PB_EventType_Change
        ; ruta escrita a mano
        *r\Text$ = RadGetGadgetText(*r\Editor)
        If *r\Type = #RadProperty_Resource : PropUpdateResource(*r) : EndIf
        PropNotify(*r, #PB_EventType_Change)
      EndIf
    Case #RadProperty_Vector2, #RadProperty_Vector3, #RadProperty_Vector4
      If g = *r\Button
        If Type = #PB_EventType_LeftClick : *r\Locked = RadGetGadgetState(*r\Button) : *r\LockComp = -1 : PropLockIcon(*r) : EndIf
      ElseIf Type = #PB_EventType_Change
        For k = 0 To *r\Components - 1
          If *r\Fields[k] = g : PropVectorChanged(*r, k) : Break : EndIf
        Next
      EndIf
  EndSelect
EndProcedure

Procedure.i PropMakeBox(*d.RadPropData, Card)
  Protected Box
  RadOpenGadgetList(*d\Gadget)                ; el área interior
  Box = RadContainerGadget(#PB_Any, 0, 0, 10, 10)
  RadCloseGadgetList()                        ; el contenedor
  RadCloseGadgetList()                        ; el área interior
  If Box And Card : RadSetGadgetStyle(Box, "Card") : EndIf
  ProcedureReturn Box
EndProcedure

; Contenedor para una fila nueva: el del último separador o el inicial
Procedure.i PropCurrentBox(*d.RadPropData)
  Protected i, *r.RadPropRow
  For i = *d\Count - 1 To 0 Step -1
    *r = *d\Rows(i)
    If *r\Type = #RadProperty_Separator : ProcedureReturn *r\Box : EndIf
  Next
  If *d\FirstBox = 0 : *d\FirstBox = PropMakeBox(*d, #False) : EndIf
  ProcedureReturn *d\FirstBox
EndProcedure

; Crea los gadgets de una fila con sus datos (Box = 0 en un separador)
Procedure PropBuildRow(*d.RadPropData, *r.RadPropRow, Box)
  Protected k, n
  Protected NewList RowParts.i()
  *r\Hidden = #False
  If *r\Type = #RadProperty_Separator
    *r\Box = PropMakeBox(*d, Bool(*d\SepStyle = #RadSeparator_Box))
    RadOpenGadgetList(*r\Box)
    PropMakeHeader(*r)
    RadCloseGadgetList()
    If *r\Disabled : RadDisableGadget(*r\LabelG, #True) : EndIf
    ProcedureReturn
  EndIf
  *r\Box = Box
  RadOpenGadgetList(Box)
  PropMakeLabel(*r)
  Select *r\Type
    Case #RadProperty_Text
      *r\Editor = RadStringGadget(#PB_Any, 0, 0, 10, 10, *r\Text$)
    Case #RadProperty_Info
      *r\Editor = RadTextGadget(#PB_Any, 0, 0, 10, 10, *r\Text$)
    Case #RadProperty_Number
      *r\Editor = RadNumberGadget(#PB_Any, 0, 0, 10, 10, *r\Min, *r\Max, 0)
      RadSetGadgetValue(*r\Editor, *r\Value)
    Case #RadProperty_Float
      *r\Editor = RadNumberGadget(#PB_Any, 0, 0, 10, 10, *r\FMin, *r\FMax, *r\Decimals)
      RadSetGadgetValue(*r\Editor, *r\FValue)
    Case #RadProperty_Combo
      *r\Editor = RadComboBoxGadget(#PB_Any, 0, 0, 10, 10)
      If *r\Items$ <> ""
        n = CountString(*r\Items$, "|") + 1
        For k = 1 To n : RadAddGadgetItem(*r\Editor, -1, StringField(*r\Items$, k, "|")) : Next
      EndIf
      If *r\Value >= -1 And *r\Value < RadCountGadgetItems(*r\Editor) : RadSetGadgetState(*r\Editor, *r\Value) : EndIf
    Case #RadProperty_CheckBox
      *r\Editor = RadCheckBoxGadget(#PB_Any, 0, 0, 10, 10, "")
      RadSetGadgetState(*r\Editor, Bool(*r\Value))
    Case #RadProperty_Button
      *r\Editor = RadButtonGadget(#PB_Any, 0, 0, 10, 10, *r\Text$)
    Case #RadProperty_Slider
      *r\Editor = RadTrackBarGadget(#PB_Any, 0, 0, 10, 10, *r\Min, *r\Max)
      RadSetGadgetState(*r\Editor, *r\Value)
      *r\Extra = RadNumberGadget(#PB_Any, 0, 0, 10, 10, *r\Min, *r\Max, 0)
      RadSetGadgetValue(*r\Extra, *r\Value)
    Case #RadProperty_SliderFloat
      *r\Editor = RadTrackBarGadget(#PB_Any, 0, 0, 10, 10, 0, *r\Steps)
      *r\Extra = RadNumberGadget(#PB_Any, 0, 0, 10, 10, *r\FMin, *r\FMax, *r\Decimals)
      RadSetGadgetValue(*r\Extra, *r\FValue)
      *r\FValue = RadGetGadgetValue(*r\Extra)
      RadSetGadgetState(*r\Editor, PropSliderPos(*r, *r\FValue))
    Case #RadProperty_Color, #RadProperty_ColorAlpha
      *r\Editor = PropMakeSwatch(*r)
      *r\Extra = RadStringGadget(#PB_Any, 0, 0, 10, 10, PropColorHex(*r\Value, Bool(*r\Type = #RadProperty_ColorAlpha)))
      If *r\Type = #RadProperty_ColorAlpha
        *r\Extra2 = RadNumberGadget(#PB_Any, 0, 0, 10, 10, 0, 255, 0)
        RadSetNumberLabel(*r\Extra2, "A")
        RadSetGadgetValue(*r\Extra2, Alpha(*r\Value))
      EndIf
      ; "…" como icono: el texto no cabe con el margen del botón en 32 px
      *r\Button = RadButtonGadget(#PB_Any, 0, 0, 10, 10, "")
      RadSetGadgetIcon(*r\Button, RadSymbolImage(#RadSymbol_More), #RadIcon_Tint, 16)
    Case #RadProperty_Vector2, #RadProperty_Vector3, #RadProperty_Vector4
      For k = 0 To *r\Components - 1
        *r\Fields[k] = RadNumberGadget(#PB_Any, 0, 0, 10, 10, -1.0e15, 1.0e15, *r\Decimals)
        RadSetNumberLabel(*r\Fields[k], PropVectorName(*r, k))
        RadSetGadgetValue(*r\Fields[k], *r\V[k])
        *r\V[k] = RadGetGadgetValue(*r\Fields[k])
      Next
      If *r\Flags & (#RadProperty_Lockable | #RadProperty_Locked)
        *r\Button = RadButtonGadget(#PB_Any, 0, 0, 10, 10, "", #PB_Button_Toggle)
        RadSetGadgetStyle(*r\Button, "Flat")
        PropLockIcon(*r)
      EndIf
    Case #RadProperty_File, #RadProperty_Folder, #RadProperty_Resource
      *r\Editor = RadStringGadget(#PB_Any, 0, 0, 10, 10, *r\Text$)
      *r\Button = RadButtonGadget(#PB_Any, 0, 0, 10, 10, "")
      RadSetGadgetIcon(*r\Button, RadSymbolImage(#RadSymbol_Folder), #RadIcon_Tint, 16)
      If *r\Type = #RadProperty_Resource
        *r\Extra2 = PropMakeThumb(*r)
        *r\Extra = RadTextGadget(#PB_Any, 0, 0, 10, 10, *r\Info$)
        RadSetGadgetStyle(*r\Extra, "Muted")
        PropEnableDrop(*r\Extra2)
        PropEnableDrop(*r\Editor)
        If PropDropBound = #False
          BindEvent(#PB_Event_GadgetDrop, @PropDropHandler())
          PropDropBound = #True
        EndIf
      EndIf
  EndSelect
  RadCloseGadgetList()
  PropRowParts(*r, RowParts())
  ForEach RowParts()
    If RowParts() <> *r\LabelG : PropBind(*r, RowParts()) : EndIf
  Next
  If *r\Disabled
    ForEach RowParts() : RadDisableGadget(RowParts(), #True) : Next
  EndIf
EndProcedure

; Guarda en los datos de la fila el valor actual de sus gadgets (para reconstruir)
Procedure PropCapture(*r.RadPropRow)
  If *r\Editor = 0 Or IsGadget(*r\Editor) = 0
    If PropIsVector(*r) = #False : ProcedureReturn : EndIf
  EndIf
  Select *r\Type
    Case #RadProperty_Text                         : *r\Text$  = RadGetGadgetText(*r\Editor)
    Case #RadProperty_Number                       : *r\Value  = RadGetGadgetState(*r\Editor)
    Case #RadProperty_Float                        : *r\FValue = RadGetGadgetValue(*r\Editor)
    Case #RadProperty_Combo, #RadProperty_CheckBox : *r\Value  = RadGetGadgetState(*r\Editor)
    Case #RadProperty_Slider                       : *r\Value  = RadGetGadgetState(*r\Editor)
    Case #RadProperty_File, #RadProperty_Folder, #RadProperty_Resource : *r\Text$ = RadGetGadgetText(*r\Editor)
    ; SliderFloat, color y vector ya guardan su valor en la fila
  EndSelect
EndProcedure

Procedure PropForgetGadgets(*d.RadPropData)
  Protected *o.RadPropRow
  ForEach PropChildren()
    *o = PropChildren()
    If *o\Owner = *d : DeleteMapElement(PropChildren()) : EndIf
  Next
EndProcedure

; Libera los gadgets de todas las filas (los datos se conservan)
Procedure PropFreeGadgets(*d.RadPropData)
  Protected i, *r.RadPropRow
  PropForgetGadgets(*d)
  For i = 0 To *d\Count - 1
    *r = *d\Rows(i)
    If *r\Type = #RadProperty_Separator And *r\Box And IsGadget(*r\Box) : RadFreeGadget(*r\Box) : EndIf
  Next
  If *d\FirstBox And IsGadget(*d\FirstBox) : RadFreeGadget(*d\FirstBox) : EndIf
  *d\FirstBox = 0
  For i = 0 To *d\Count - 1
    *r = *d\Rows(i)
    *r\Box = 0 : *r\LabelG = 0 : *r\Editor = 0 : *r\Hidden = #False
    *r\Extra = 0 : *r\Extra2 = 0 : *r\Button = 0
    *r\Fields[0] = 0 : *r\Fields[1] = 0 : *r\Fields[2] = 0 : *r\Fields[3] = 0
  Next
EndProcedure

; Vuelve a crear todos los gadgets con los valores actuales
Procedure PropRebuild(*d.RadPropData)
  Protected i, *r.RadPropRow, Box
  For i = 0 To *d\Count - 1 : PropCapture(*d\Rows(i)) : Next
  PropFreeGadgets(*d)
  For i = 0 To *d\Count - 1
    *r = *d\Rows(i)
    If *r\Type = #RadProperty_Separator
      PropBuildRow(*d, *r, 0)
      Box = *r\Box
    Else
      If Box = 0
        If *d\FirstBox = 0 : *d\FirstBox = PropMakeBox(*d, #False) : EndIf
        Box = *d\FirstBox
      EndIf
      PropBuildRow(*d, *r, Box)
    EndIf
  Next
  RedrawLater(*d\SA)
EndProcedure

; Nueva fila al final: crea sus gadgets y devuelve su índice
Procedure.i PropAdd(*d.RadPropData, *r.RadPropRow)
  Protected Box, *sep.RadPropRow
  If *r\Type <> #RadProperty_Separator : Box = PropCurrentBox(*d) : EndIf
  If *d\Count > ArraySize(*d\Rows()) : ReDim *d\Rows(*d\Count * 2 + 8) : EndIf
  *d\Rows(*d\Count) = *r
  *d\Count = *d\Count + 1
  *r\Owner = *d
  PropBuildRow(*d, *r, Box)
  ; en un grupo plegado, oculta ya
  *sep = PropGroupOf(*d, *r)
  If *sep And *sep <> *r And *sep\Collapsed : PropShowRow(*r, #False) : EndIf
  RedrawLater(*d\SA)
  ProcedureReturn *d\Count - 1
EndProcedure

Procedure.i PropNewRow(Type, Label$)
  Protected *r.RadPropRow = AllocateStructure(RadPropRow)
  If *r
    *r\Type = Type : *r\Label$ = Label$ : *r\Open = 1
  EndIf
  ProcedureReturn *r
EndProcedure

;--- Métodos del ScrollArea --------------------------------------------------------------

; Solo llegan al programa los eventos del inspector (no los del desplazamiento)
Procedure.i PropFilter(*g.RadGadget, Type)
  If EventData() = #RadPropTag : ProcedureReturn Type : EndIf
  ProcedureReturn #RadEventType_Ignored
EndProcedure

Procedure PropApplyStyle(*d.RadPropData)
  Protected i, *r.RadPropRow, Style$
  If *d\SepStyle = #RadSeparator_Box : Style$ = "Card" : EndIf
  For i = 0 To *d\Count - 1
    *r = *d\Rows(i)
    If *r\Type = #RadProperty_Separator And *r\Box
      RadSetGadgetStyle(*r\Box, Style$)
      If *r\LabelG : RedrawLater(GetRad(*r\LabelG)) : EndIf
    EndIf
  Next
  RedrawLater(*d\SA)
EndProcedure

Procedure PropSetAttribute(*g.RadScrollArea, Attribute, Value)
  Protected *d.RadPropData = PropData(*g\Gadget)
  If Attribute = #RadProperty_SeparatorStyle And *d
    Value = ClampI(Value, #RadSeparator_Classic, #RadSeparator_Box)
    If Value <> *d\SepStyle : *d\SepStyle = Value : PropApplyStyle(*d) : EndIf
  Else
    ScrollAreaSetAttribute(*g, Attribute, Value)
  EndIf
EndProcedure

Procedure.i PropGetAttribute(*g.RadScrollArea, Attribute)
  Protected *d.RadPropData = PropData(*g\Gadget)
  If Attribute = #RadProperty_SeparatorStyle And *d : ProcedureReturn *d\SepStyle : EndIf
  ProcedureReturn ScrollAreaGetAttribute(*g, Attribute)
EndProcedure

; Al liberar el inspector (sus gadgets los libera el núcleo con él)
Procedure PropOnFree(*g.RadGadget)
  Protected *d.RadPropData = PropData(*g\Gadget), i
  If *d = 0 : ProcedureReturn : EndIf
  PropForgetGadgets(*d)
  For i = 0 To *d\Count - 1 : PropFreeThumb(*d\Rows(i)) : FreeStructure(*d\Rows(i)) : Next
  If FindMapElement(PropDatas(), Str(*g\Gadget)) : DeleteMapElement(PropDatas()) : EndIf
  FreeStructure(*d)
EndProcedure

;--- API pública: creación ----------------------------------------------------------------

Procedure.i RadPropertyGadget(Gadget, x, y, Width, Height, Flags = 0)
  Protected Result, Number, *sa.RadScrollArea, *d.RadPropData
  Result = RadScrollAreaGadget(Gadget, x, y, Width, Height, MaxI(Width, 1), 1, #PropDefaultRowHeight, Flags)
  If Result = 0 : ProcedureReturn 0 : EndIf
  RadCloseGadgetList()                        ; como el nativo: no deja su lista abierta
  If Gadget = #PB_Any : Number = Result : Else : Number = Gadget : EndIf
  *sa = GetRad(Number)
  *d = AllocateStructure(RadPropData)
  If *sa = 0 Or *d = 0 : ProcedureReturn Result : EndIf
  *d\Gadget     = Number
  *d\SA         = *sa
  *d\LabelWidth = #PropDefaultLabelWidth
  *d\RowHeight  = #PropDefaultRowHeight
  *d\SepStyle   = #RadSeparator_Classic
  *d\SepFront   = -1
  *d\SepBack    = -1
  *d\EventItem  = -1
  PropDatas(Str(Number)) = *d
  *sa\Layout       = @PropLayout()
  *sa\Filter       = @PropFilter()
  *sa\SetAttribute = @PropSetAttribute()
  *sa\GetAttribute = @PropGetAttribute()
  *sa\OnFree       = @PropOnFree()
  RedrawLater(*sa)
  ProcedureReturn Result
EndProcedure

Procedure RadFreePropertyGadget(Gadget)
  If PropData(Gadget) : RadFreeGadget(Gadget) : EndIf
EndProcedure

Procedure RadResizePropertyGadget(Gadget, x, y, Width, Height)
  RadResizeGadget(Gadget, x, y, Width, Height)
EndProcedure

;--- API pública: filas ----------------------------------------------------------------------

Procedure.i RadAddPropertySeparator(Gadget, Text$)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  *r = PropNewRow(#RadProperty_Separator, Text$)
  If *r = 0 : ProcedureReturn -1 : EndIf
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

Procedure.i RadAddPropertyText(Gadget, Label$, Text$)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  *r = PropNewRow(#RadProperty_Text, Label$)
  If *r = 0 : ProcedureReturn -1 : EndIf
  *r\Text$ = Text$
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

Procedure.i RadAddPropertyInfo(Gadget, Label$, Text$)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  *r = PropNewRow(#RadProperty_Info, Label$)
  If *r = 0 : ProcedureReturn -1 : EndIf
  *r\Text$ = Text$
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

Procedure.i RadAddPropertyNumber(Gadget, Label$, Value, Min, Max)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  *r = PropNewRow(#RadProperty_Number, Label$)
  If *r = 0 : ProcedureReturn -1 : EndIf
  *r\Min = MinI(Min, Max) : *r\Max = MaxI(Min, Max)
  *r\Value = ClampI(Value, *r\Min, *r\Max)
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

Procedure.i RadAddPropertyFloat(Gadget, Label$, Value.d, Min.d, Max.d, Decimals = 2)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  *r = PropNewRow(#RadProperty_Float, Label$)
  If *r = 0 : ProcedureReturn -1 : EndIf
  *r\FMin = MinD(Min, Max) : *r\FMax = MaxD(Min, Max)
  *r\Decimals = ClampI(Decimals, 0, 10)
  *r\FValue = Value
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

Procedure.i RadAddPropertyCombo(Gadget, Label$, Items$, Selected)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  *r = PropNewRow(#RadProperty_Combo, Label$)
  If *r = 0 : ProcedureReturn -1 : EndIf
  *r\Items$ = Items$
  *r\Value = Selected
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

Procedure.i RadAddPropertyCheckBox(Gadget, Label$, State)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  *r = PropNewRow(#RadProperty_CheckBox, Label$)
  If *r = 0 : ProcedureReturn -1 : EndIf
  *r\Value = Bool(State)
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

Procedure.i RadAddPropertyButton(Gadget, Label$, Text$)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  *r = PropNewRow(#RadProperty_Button, Label$)
  If *r = 0 : ProcedureReturn -1 : EndIf
  *r\Text$ = Text$
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

Procedure.i RadAddPropertySlider(Gadget, Label$, Value, Min, Max)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  *r = PropNewRow(#RadProperty_Slider, Label$)
  If *r = 0 : ProcedureReturn -1 : EndIf
  *r\Min = MinI(Min, Max) : *r\Max = MaxI(Min, Max)
  *r\Value = ClampI(Value, *r\Min, *r\Max)
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

; Slider decimal con el valor editable al lado. El TrackBar tiene una posición por
; cada paso de los decimales (como mucho 10000).
Procedure.i RadAddPropertySliderFloat(Gadget, Label$, Value.d, Min.d, Max.d, Decimals = 2)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  *r = PropNewRow(#RadProperty_SliderFloat, Label$)
  If *r = 0 : ProcedureReturn -1 : EndIf
  *r\FMin = MinD(Min, Max) : *r\FMax = MaxD(Min, Max)
  *r\Decimals = ClampI(Decimals, 0, 10)
  *r\Steps = ClampI(Round((*r\FMax - *r\FMin) * Pow(10, *r\Decimals), #PB_Round_Nearest), 1, 10000)
  *r\FValue = ClampD(Value, *r\FMin, *r\FMax)
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

Procedure.i RadAddPropertyColor(Gadget, Label$, Color)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  *r = PropNewRow(#RadProperty_Color, Label$)
  If *r = 0 : ProcedureReturn -1 : EndIf
  *r\Value = RGB(Red(Color), Green(Color), Blue(Color))
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

; Color con transparencia: Color es RGBA()
Procedure.i RadAddPropertyColorAlpha(Gadget, Label$, Color)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  *r = PropNewRow(#RadProperty_ColorAlpha, Label$)
  If *r = 0 : ProcedureReturn -1 : EndIf
  *r\Value = Color
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

Procedure.i PropAddVector(Gadget, Label$, Count, x.d, y.d, z.d, w.d, Decimals, Flags)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  Select Count
    Case 2 : *r = PropNewRow(#RadProperty_Vector2, Label$)
    Case 3 : *r = PropNewRow(#RadProperty_Vector3, Label$)
    Default : *r = PropNewRow(#RadProperty_Vector4, Label$)
  EndSelect
  If *r = 0 : ProcedureReturn -1 : EndIf
  *r\Components = Count
  *r\Decimals = ClampI(Decimals, 0, 10)
  *r\V[0] = x : *r\V[1] = y : *r\V[2] = z : *r\V[3] = w
  *r\Names$ = "X|Y|Z|W"
  *r\Flags = Flags
  *r\Locked = Bool(Flags & #RadProperty_Locked)
  *r\LockComp = -1
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

Procedure.i RadAddPropertyVector2(Gadget, Label$, x.d, y.d, Decimals = 2, Flags = 0)
  ProcedureReturn PropAddVector(Gadget, Label$, 2, x, y, 0, 0, Decimals, Flags)
EndProcedure

Procedure.i RadAddPropertyVector3(Gadget, Label$, x.d, y.d, z.d, Decimals = 2, Flags = 0)
  ProcedureReturn PropAddVector(Gadget, Label$, 3, x, y, z, 0, Decimals, Flags)
EndProcedure

Procedure.i RadAddPropertyVector4(Gadget, Label$, x.d, y.d, z.d, w.d, Decimals = 2, Flags = 0)
  ProcedureReturn PropAddVector(Gadget, Label$, 4, x, y, z, w, Decimals, Flags)
EndProcedure

;--- API pública: vectores ------------------------------------------------------------------

; Componente #RadProperty_X / _Y / _Z / _W (0 si no existe)
Procedure.d RadGetPropertyVector(Gadget, Index, Component)
  Protected *r.RadPropRow = PropRow(Gadget, Index)
  If *r And PropIsVector(*r) And Component >= 0 And Component < *r\Components : ProcedureReturn *r\V[Component] : EndIf
  ProcedureReturn 0
EndProcedure

Procedure PropSetVectorN(Gadget, Index, Count, x.d, y.d, z.d, w.d)
  Protected *r.RadPropRow = PropRow(Gadget, Index)
  Protected Dim Vals.d(3)
  If *r = 0 Or PropIsVector(*r) = #False Or *r\Components <> Count : ProcedureReturn : EndIf
  Vals(0) = x : Vals(1) = y : Vals(2) = z : Vals(3) = w
  PropSetVector(*r, Vals())
EndProcedure

Procedure RadSetPropertyVector2(Gadget, Index, x.d, y.d)
  PropSetVectorN(Gadget, Index, 2, x, y, 0, 0)
EndProcedure

Procedure RadSetPropertyVector3(Gadget, Index, x.d, y.d, z.d)
  PropSetVectorN(Gadget, Index, 3, x, y, z, 0)
EndProcedure

Procedure RadSetPropertyVector4(Gadget, Index, x.d, y.d, z.d, w.d)
  PropSetVectorN(Gadget, Index, 4, x, y, z, w)
EndProcedure

; Nombres de los componentes separados por "|": "X|Y|W|H", "U|V"...
Procedure RadSetPropertyVectorNames(Gadget, Index, Names$)
  Protected *r.RadPropRow = PropRow(Gadget, Index), k
  If *r = 0 Or PropIsVector(*r) = #False : ProcedureReturn : EndIf
  *r\Names$ = Names$
  For k = 0 To *r\Components - 1
    If *r\Fields[k] : RadSetNumberLabel(*r\Fields[k], PropVectorName(*r, k)) : EndIf
  Next
EndProcedure

; Proporciones bloqueadas (funciona aunque la fila no tenga candado)
Procedure RadSetPropertyVectorLock(Gadget, Index, State)
  Protected *r.RadPropRow = PropRow(Gadget, Index)
  If *r = 0 Or PropIsVector(*r) = #False : ProcedureReturn : EndIf
  *r\Locked = Bool(State)
  *r\LockComp = -1
  PropLockIcon(*r)
EndProcedure

Procedure.i RadGetPropertyVectorLock(Gadget, Index)
  Protected *r.RadPropRow = PropRow(Gadget, Index)
  If *r And PropIsVector(*r) : ProcedureReturn *r\Locked : EndIf
  ProcedureReturn #False
EndProcedure

Procedure.i RadAddPropertyFile(Gadget, Label$, Path$, Pattern$ = "", Flags = 0)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  *r = PropNewRow(#RadProperty_File, Label$)
  If *r = 0 : ProcedureReturn -1 : EndIf
  If Pattern$ = "" : Pattern$ = PropAllFiles$ : EndIf
  *r\Text$ = Path$ : *r\Pattern$ = Pattern$ : *r\Flags = Flags
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

Procedure.i RadAddPropertyFolder(Gadget, Label$, Path$)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  *r = PropNewRow(#RadProperty_Folder, Label$)
  If *r = 0 : ProcedureReturn -1 : EndIf
  *r\Text$ = Path$
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

; Recurso (textura, malla...): miniatura + ruta + información; admite soltar archivos.
; Sin patrón se aceptan todos los archivos.
Procedure.i RadAddPropertyResource(Gadget, Label$, Path$, Pattern$ = "")
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow
  If *d = 0 : ProcedureReturn -1 : EndIf
  *r = PropNewRow(#RadProperty_Resource, Label$)
  If *r = 0 : ProcedureReturn -1 : EndIf
  *r\Pattern$ = Pattern$
  *r\Text$ = Path$
  PropUpdateResource(*r)
  If Pattern$ = "" : *r\Pattern$ = PropAllFiles$ : EndIf
  ProcedureReturn PropAdd(*d, *r)
EndProcedure

; Vista previa propia (se guarda una copia); #PB_Default vuelve a la automática.
; Cambiar la ruta también vuelve a la automática.
Procedure RadSetPropertyResourceImage(Gadget, Index, Image)
  Protected *r.RadPropRow = PropRow(Gadget, Index), Copy
  If *r = 0 Or *r\Type <> #RadProperty_Resource : ProcedureReturn : EndIf
  If Image = #PB_Default
    PropUpdateResource(*r)
    ProcedureReturn
  EndIf
  If IsImage(Image) = 0 : ProcedureReturn : EndIf
  Copy = CopyImage(Image, #PB_Any)
  If Copy = 0 : ProcedureReturn : EndIf
  PropShrinkImage(Copy, #PropThumbPx)
  PropFreeThumb(*r)
  *r\Thumb = Copy
  *r\CustomThumb = #True
  If *r\Extra2 : RedrawLater(GetRad(*r\Extra2)) : EndIf
EndProcedure

;--- API pública: consulta y cambio --------------------------------------------------------

Procedure.i RadCountProperties(Gadget)
  Protected *d.RadPropData = PropData(Gadget)
  If *d : ProcedureReturn *d\Count : EndIf
  ProcedureReturn 0
EndProcedure

Procedure.i RadGetPropertyType(Gadget, Index)
  Protected *r.RadPropRow = PropRow(Gadget, Index)
  If *r : ProcedureReturn *r\Type : EndIf
  ProcedureReturn -1
EndProcedure

Procedure.i RadPropertyEventItem(Gadget)
  Protected *d.RadPropData = PropData(Gadget)
  If *d : ProcedureReturn *d\EventItem : EndIf
  ProcedureReturn -1
EndProcedure

; Texto de una fila de texto o de información
Procedure.s PropTextOf(*r.RadPropRow)
  If *r\Type = #RadProperty_Text And *r\Editor : ProcedureReturn RadGetGadgetText(*r\Editor) : EndIf
  ProcedureReturn *r\Text$
EndProcedure

; Decimal escrito con "." o "," (también 1e-3). #False si no es un número.
Procedure.i PropParseFloat(Text$, *Value.Double)
  Protected t$ = ReplaceString(Trim(Text$), ",", "."), i, c$, Digits
  If t$ = "" : ProcedureReturn #False : EndIf
  For i = 1 To Len(t$)
    c$ = Mid(t$, i, 1)
    If FindString("0123456789", c$) : Digits + 1
    ElseIf FindString("+-.eE", c$) = 0 : ProcedureReturn #False
    EndIf
  Next
  If Digits = 0 : ProcedureReturn #False : EndIf
  *Value\d = ValD(t$)
  ProcedureReturn #True
EndProcedure

Procedure PropSetTextValue(*r.RadPropRow, Text$)
  Protected *d.RadPropData = *r\Owner
  *r\Text$ = Text$
  If *r\Editor : RadSetGadgetText(*r\Editor, Text$) : EndIf
  If *r\Type = #RadProperty_Info : RedrawLater(*d\SA) : EndIf     ; puede cambiar de alto
EndProcedure

Procedure.i RadGetPropertyValue(Gadget, Index)
  Protected *r.RadPropRow = PropRow(Gadget, Index)
  If *r = 0 : ProcedureReturn 0 : EndIf
  Select *r\Type
    Case #RadProperty_Number, #RadProperty_Combo, #RadProperty_CheckBox, #RadProperty_Slider
      ProcedureReturn RadGetGadgetState(*r\Editor)
    Case #RadProperty_Separator
      ProcedureReturn *r\Collapsed
    Case #RadProperty_Color, #RadProperty_ColorAlpha
      ProcedureReturn *r\Value
    Case #RadProperty_Float
      ProcedureReturn Round(RadGetGadgetValue(*r\Editor), #PB_Round_Nearest)
    Case #RadProperty_SliderFloat
      ProcedureReturn Round(*r\FValue, #PB_Round_Nearest)
    Case #RadProperty_Text, #RadProperty_Info
      ProcedureReturn Val(PropTextOf(*r))
  EndSelect
  ProcedureReturn 0
EndProcedure

Procedure RadSetPropertyValue(Gadget, Index, Value)
  Protected *r.RadPropRow = PropRow(Gadget, Index)
  If *r = 0 : ProcedureReturn : EndIf
  Select *r\Type
    Case #RadProperty_Separator
      PropSetCollapsed(*r, Bool(Value <> 0), #False)
    Case #RadProperty_Number
      RadSetGadgetValue(*r\Editor, ClampI(Value, *r\Min, *r\Max))
    Case #RadProperty_Slider
      Value = ClampI(Value, *r\Min, *r\Max)
      RadSetGadgetState(*r\Editor, Value)
      RadSetGadgetValue(*r\Extra, Value)
    Case #RadProperty_SliderFloat
      PropSetSliderFloat(*r, Value)
    Case #RadProperty_Color, #RadProperty_ColorAlpha
      PropSetColor(*r, Value, #True)
    Case #RadProperty_Combo
      If Value < -1 Or Value >= RadCountGadgetItems(*r\Editor) : Value = -1 : EndIf
      RadSetGadgetState(*r\Editor, Value)
    Case #RadProperty_CheckBox
      RadSetGadgetState(*r\Editor, Bool(Value <> 0))
    Case #RadProperty_Float
      RadSetGadgetValue(*r\Editor, Value)
    Case #RadProperty_Text, #RadProperty_Info
      PropSetTextValue(*r, Str(Value))
  EndSelect
EndProcedure

Procedure.d RadGetPropertyFloat(Gadget, Index)
  Protected *r.RadPropRow = PropRow(Gadget, Index), v.d
  If *r = 0 : ProcedureReturn 0 : EndIf
  Select *r\Type
    Case #RadProperty_Float
      ProcedureReturn RadGetGadgetValue(*r\Editor)
    Case #RadProperty_SliderFloat
      ProcedureReturn *r\FValue
    Case #RadProperty_Text, #RadProperty_Info
      If PropParseFloat(PropTextOf(*r), @v) : ProcedureReturn v : EndIf
      ProcedureReturn 0
  EndSelect
  ProcedureReturn RadGetPropertyValue(Gadget, Index)
EndProcedure

Procedure RadSetPropertyFloat(Gadget, Index, Value.d)
  Protected *r.RadPropRow = PropRow(Gadget, Index)
  If *r = 0 : ProcedureReturn : EndIf
  If *r\Type = #RadProperty_Float
    RadSetGadgetValue(*r\Editor, Value)
  ElseIf *r\Type = #RadProperty_SliderFloat
    PropSetSliderFloat(*r, Value)
  Else
    RadSetPropertyValue(Gadget, Index, Round(Value, #PB_Round_Nearest))
  EndIf
EndProcedure

Procedure.s RadGetPropertyText(Gadget, Index)
  Protected *r.RadPropRow = PropRow(Gadget, Index), State, i, t$
  If *r = 0 : ProcedureReturn "" : EndIf
  Select *r\Type
    Case #RadProperty_Separator
      ProcedureReturn *r\Label$
    Case #RadProperty_Text, #RadProperty_Info, #RadProperty_Button
      ProcedureReturn PropTextOf(*r)
    Case #RadProperty_Combo
      State = RadGetGadgetState(*r\Editor)
      If State < 0 : ProcedureReturn "" : EndIf
      ProcedureReturn RadGetGadgetItemText(*r\Editor, State)
    Case #RadProperty_Float
      ProcedureReturn StrD(RadGetGadgetValue(*r\Editor), *r\Decimals)
    Case #RadProperty_SliderFloat
      ProcedureReturn StrD(*r\FValue, *r\Decimals)
    Case #RadProperty_Color, #RadProperty_ColorAlpha
      ProcedureReturn PropColorHex(*r\Value, Bool(*r\Type = #RadProperty_ColorAlpha))
    Case #RadProperty_File, #RadProperty_Folder, #RadProperty_Resource
      ProcedureReturn *r\Text$
    Case #RadProperty_Vector2, #RadProperty_Vector3, #RadProperty_Vector4
      For i = 0 To *r\Components - 1
        If i : t$ = t$ + ", " : EndIf
        t$ = t$ + StrD(*r\V[i], *r\Decimals)
      Next
      ProcedureReturn t$
  EndSelect
  ProcedureReturn Str(RadGetPropertyValue(Gadget, Index))
EndProcedure

Procedure RadSetPropertyText(Gadget, Index, Text$)
  Protected *r.RadPropRow = PropRow(Gadget, Index), i, v.d, c
  Protected Dim Vals.d(3)
  If *r = 0 : ProcedureReturn : EndIf
  Select *r\Type
    Case #RadProperty_Separator
      *r\Label$ = Text$
      If *r\LabelG : RedrawLater(GetRad(*r\LabelG)) : EndIf
    Case #RadProperty_Text, #RadProperty_Info, #RadProperty_Button
      PropSetTextValue(*r, Text$)
    Case #RadProperty_Combo
      For i = 0 To RadCountGadgetItems(*r\Editor) - 1
        If RadGetGadgetItemText(*r\Editor, i) = Text$ : RadSetGadgetState(*r\Editor, i) : Break : EndIf
      Next
    Case #RadProperty_Float
      If PropParseFloat(Text$, @v) : RadSetGadgetValue(*r\Editor, v) : EndIf
    Case #RadProperty_SliderFloat
      If PropParseFloat(Text$, @v) : PropSetSliderFloat(*r, v) : EndIf
    Case #RadProperty_Color, #RadProperty_ColorAlpha
      If PropHexToColor(Text$, Bool(*r\Type = #RadProperty_ColorAlpha), @c) : PropSetColor(*r, c, #True) : EndIf
    Case #RadProperty_Vector2, #RadProperty_Vector3, #RadProperty_Vector4
      If PropTextToVector(Text$, *r\Components, Vals()) : PropSetVector(*r, Vals()) : EndIf
    Case #RadProperty_File, #RadProperty_Folder, #RadProperty_Resource
      PropSetPath(*r, Text$)
    Default
      RadSetPropertyValue(Gadget, Index, Val(Text$))
  EndSelect
EndProcedure

Procedure.s RadGetPropertyLabel(Gadget, Index)
  Protected *r.RadPropRow = PropRow(Gadget, Index)
  If *r : ProcedureReturn *r\Label$ : EndIf
  ProcedureReturn ""
EndProcedure

Procedure RadSetPropertyLabel(Gadget, Index, Label$)
  Protected *r.RadPropRow = PropRow(Gadget, Index), *l.RadGadget
  If *r = 0 : ProcedureReturn : EndIf
  *r\Label$ = Label$
  *l = GetRad(*r\LabelG)
  If *l
    If *r\Type <> #RadProperty_Separator : *l\Text$ = Label$ : EndIf
    RedrawLater(*l)
  EndIf
EndProcedure

Procedure RadSetPropertyCollapsed(Gadget, Index, State)
  Protected *r.RadPropRow = PropRow(Gadget, Index)
  If *r And *r\Type = #RadProperty_Separator : PropSetCollapsed(*r, State, #False) : EndIf
EndProcedure

Procedure.i RadGetPropertyCollapsed(Gadget, Index)
  Protected *r.RadPropRow = PropRow(Gadget, Index)
  If *r And *r\Type = #RadProperty_Separator : ProcedureReturn *r\Collapsed : EndIf
  ProcedureReturn #False
EndProcedure

Procedure RadDisableProperty(Gadget, Index, State)
  Protected *r.RadPropRow = PropRow(Gadget, Index)
  Protected NewList RowParts.i()
  If *r = 0 : ProcedureReturn : EndIf
  *r\Disabled = Bool(State)
  PropRowParts(*r, RowParts())
  ForEach RowParts() : RadDisableGadget(RowParts(), *r\Disabled) : Next
EndProcedure

Procedure RadRemoveProperty(Gadget, Index)
  Protected *d.RadPropData = PropData(Gadget), *r.RadPropRow, i
  Protected NewList RowParts.i()
  *r = PropRow(Gadget, Index)
  If *r = 0 : ProcedureReturn : EndIf
  If *r\Type <> #RadProperty_Separator
    PropRowParts(*r, RowParts())
    ForEach RowParts()
      If FindMapElement(PropChildren(), Str(RowParts())) : DeleteMapElement(PropChildren()) : EndIf
      RadFreeGadget(RowParts())
    Next
  EndIf
  For i = Index To *d\Count - 2 : *d\Rows(i) = *d\Rows(i + 1) : Next
  *d\Count = *d\Count - 1
  If *d\EventItem = Index
    *d\EventItem = -1
  ElseIf *d\EventItem > Index
    *d\EventItem = *d\EventItem - 1
  EndIf
  If *r\Type = #RadProperty_Separator
    ; sus filas pasan al grupo anterior: hay que rehacer los contenedores
    For i = 0 To *d\Count - 1 : PropCapture(*d\Rows(i)) : Next
    PropFreeGadgets(*d)                ; (incluido su contenedor, ya fuera de la lista)
    If *r\Box And IsGadget(*r\Box) : RadFreeGadget(*r\Box) : EndIf
    FreeStructure(*r)
    PropRebuild(*d)
  Else
    PropFreeThumb(*r)
    FreeStructure(*r)
    RedrawLater(*d\SA)
  EndIf
EndProcedure

Procedure RadClearProperties(Gadget)
  Protected *d.RadPropData = PropData(Gadget), i
  If *d = 0 : ProcedureReturn : EndIf
  PropFreeGadgets(*d)
  For i = 0 To *d\Count - 1 : PropFreeThumb(*d\Rows(i)) : FreeStructure(*d\Rows(i)) : Next
  *d\Count = 0
  *d\EventItem = -1
  RedrawLater(*d\SA)
EndProcedure

;--- API pública: apariencia ------------------------------------------------------------------

Procedure RadSetPropertyLabelWidth(Gadget, Width)
  Protected *d.RadPropData = PropData(Gadget)
  If *d And Width > 0 : *d\LabelWidth = Width : RedrawLater(*d\SA) : EndIf
EndProcedure

Procedure RadSetPropertyRowHeight(Gadget, Height)
  Protected *d.RadPropData = PropData(Gadget)
  If *d And Height >= 16
    *d\RowHeight = Height
    *d\SA\StepSize = Height
    RedrawLater(*d\SA)
  EndIf
EndProcedure

; Colores de los separadores (#PB_Default = los del tema)
Procedure RadSetPropertySeparatorColor(Gadget, FrontColor, BackColor)
  Protected *d.RadPropData = PropData(Gadget), i, *r.RadPropRow
  If *d = 0 : ProcedureReturn : EndIf
  If FrontColor = #PB_Default : *d\SepFront = -1 : Else : *d\SepFront = ToRGBA(FrontColor) : EndIf
  If BackColor = #PB_Default : *d\SepBack = -1 : Else : *d\SepBack = ToRGBA(BackColor) : EndIf
  For i = 0 To *d\Count - 1
    *r = *d\Rows(i)
    If *r\Type = #RadProperty_Separator And *r\LabelG : RedrawLater(GetRad(*r\LabelG)) : EndIf
  Next
EndProcedure

; Textos propios del inspector: información de los recursos sin ruta, con una ruta
; que no existe o que es una carpeta, y patrón por defecto de los selectores de
; archivo ("Descripción|*"). Un texto vacío deja el actual. Afecta también a las
; filas ya creadas.
Procedure RadSetPropertyTexts(None$, NotFound$, Folder$, AllFiles$ = "")
  Protected *d.RadPropData, *r.RadPropRow, i, New$
  Protected OldNone$ = PropTextNone$, OldNotFound$ = PropTextNotFound$
  Protected OldFolder$ = PropTextFolder$, OldAll$ = PropAllFiles$
  If None$ <> ""     : PropTextNone$ = None$ : EndIf
  If NotFound$ <> "" : PropTextNotFound$ = NotFound$ : EndIf
  If Folder$ <> ""   : PropTextFolder$ = Folder$ : EndIf
  If AllFiles$ <> "" : PropAllFiles$ = AllFiles$ : EndIf
  ForEach PropDatas()
    *d = PropDatas()
    For i = 0 To *d\Count - 1
      *r = *d\Rows(i)
      If *r = 0 : Continue : EndIf
      If *r\Pattern$ = OldAll$ : *r\Pattern$ = PropAllFiles$ : EndIf
      If *r\Type = #RadProperty_Resource
        New$ = ""
        If *r\Info$ = OldNone$         : New$ = PropTextNone$
        ElseIf *r\Info$ = OldNotFound$ : New$ = PropTextNotFound$
        ElseIf *r\Info$ = OldFolder$   : New$ = PropTextFolder$
        EndIf
        If New$ <> ""
          *r\Info$ = New$
          If *r\Extra : RadSetGadgetText(*r\Extra, New$) : EndIf
        EndIf
      EndIf
    Next
  Next
EndProcedure
