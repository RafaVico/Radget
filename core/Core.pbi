;==============================================================================
; Radget - Núcleo: estructura base, registro, eventos, foco y funciones genéricas
;==============================================================================

;--- Métodos que puede implementar cada tipo de gadget -------------------------
Prototype   ProtoDraw(*g, Width.d, Height.d)        ; dibujar (unidades lógicas)
Prototype   ProtoEvent(*g, EventType)               ; procesar un evento del canvas
Prototype   ProtoSetText(*g, Text$)                 ; opcional: tras cambiar el texto
Prototype   ProtoSetState(*g, State)                ; opcional: por defecto guarda State
Prototype.i ProtoGetState(*g)                       ; opcional: por defecto devuelve State
Prototype   ProtoSetAttribute(*g, Attribute, Value) ; opcional
Prototype.i ProtoGetAttribute(*g, Attribute)        ; opcional
Prototype   ProtoResize(*g, x, y, Width, Height)    ; opcional: gadgets compuestos
Prototype   ProtoLayout(*g)                         ; opcional: recolocar partes antes de dibujar
Prototype   ProtoActivate(*g)                       ; opcional: acción al hacer clic / Espacio
Prototype   ProtoFree(*g)                           ; opcional: liberar recursos propios
Prototype   ProtoTimer(*g)                          ; opcional: repetición al mantener pulsado
Prototype.s ProtoGetText(*g)                        ; opcional: por defecto devuelve Text$
Prototype.d ProtoAnimValue(*g)                      ; opcional: valor animado (0..1) a alcanzar
Prototype   ProtoGetRect(*g, *r)                    ; opcional: posición y tamaño lógicos (*RadRect)
; elementos (listas)
Prototype.i ProtoAddItem(*g, Position, Text$, ImageID, Flags)
Prototype   ProtoRemoveItem(*g, Item)
Prototype   ProtoClearItems(*g)
Prototype.i ProtoCountItems(*g)
Prototype   ProtoSetItemText(*g, Item, Text$, Column)
Prototype.s ProtoGetItemText(*g, Item, Column)
Prototype   ProtoSetItemState(*g, Item, State)
Prototype.i ProtoGetItemState(*g, Item)
Prototype   ProtoSetItemData(*g, Item, Value)
Prototype.i ProtoGetItemData(*g, Item)
Prototype   ProtoSetItemAttribute(*g, Item, Attribute, Value, Column)
Prototype.i ProtoGetItemAttribute(*g, Item, Attribute, Column)
Prototype.i ProtoAddColumn(*g, Position, Title$, Width)
Prototype   ProtoRemoveColumn(*g, Column)
Prototype   ProtoSetItemImage(*g, Item, ImageID)
Prototype   ProtoSetItemColor(*g, Item, ColorType, Color, Column)
Prototype.i ProtoGetItemColor(*g, Item, ColorType, Column)
Prototype.i ProtoOpenList(*g, Item)                 ; contenedores: canvas cuya lista abrir
Prototype.i ProtoTabHook(*g, Backward)              ; opcional: Tab / Mayús+Tab con el foco en el
                                                    ; gadget; #True = la ha usado (no cambiar de gadget)
Prototype.i ProtoFilter(*g, EventType)              ; opcional: traduce el EventType del canvas
                                                    ; al del gadget estándar (o #RadEventType_Ignored)

Enumeration RadType
  #RadType_None
  #RadType_Button
  #RadType_ButtonImage
  #RadType_CheckBox
  #RadType_Option
  #RadType_Toggle
  #RadType_Text
  #RadType_Frame
  #RadType_FramePart
  #RadType_HyperLink
  #RadType_ProgressBar
  #RadType_ScrollBar
  #RadType_TrackBar
  #RadType_Spin
  #RadType_String
  #RadType_ListView
  #RadType_ComboBox
  #RadType_ListIcon
  #RadType_Container
  #RadType_Panel
  #RadType_PanelTab
  #RadType_ScrollArea
  #RadType_ScrollInner
  #RadType_Splitter
  #RadType_Segment
  #RadType_Number
  #RadType_Tree
  #RadType_Calendar
  #RadType_Date
  #RadType_Editor
  #RadType_Image
  #RadType_PropLabel     ; PropertyGadget: etiqueta de una fila
  #RadType_PropHeader    ; PropertyGadget: cabecera de un grupo (separador)
  #RadType_PropSwatch    ; PropertyGadget: muestra de una fila de color
  #RadType_PropThumb     ; PropertyGadget: miniatura de una fila de recurso
EndEnumeration

; Estructura base: todos los gadgets la extienden con "Extends RadGadget"
Declare ProcessIconTints()          ; core/Draw.pbi
Declare TrimMeasureCaches()         ; core/Draw.pbi

; Icono de un gadget o de un elemento (ver RadSetGadgetIcon y DrawIcon)
Structure RadIcon
  ID.i                ; ImageID (0 = sin icono)
  W.d                 ; tamaño de la imagen en píxeles (0 = desconocido)
  H.d
  Flags.i             ; #RadIcon_*
  Size.d              ; tamaño lógico (0 = altura de línea)
  TintImg.i           ; copia coloreada (#RadIcon_Tint) y su color
  TintColor.i
  WantColor.i
EndStructure

; Posición y tamaño de un gadget (unidades lógicas)
Structure RadRect
  x.i
  y.i
  w.i
  h.i
EndStructure

Structure RadGadget
  Gadget.i            ; número de gadget (el del canvas)
  Type.i              ; #RadType_*
  Flags.i             ; flags de creación (los mismos que el gadget estándar)
  Window.i            ; ventana (se conoce al recibir el primer evento; -1 = aún no)
  GadgetList.i        ; lista de gadgets donde se creó (para el orden de Tab)
  Order.i             ; orden de creación (orden de Tab)
  Focusable.i         ; puede recibir el foco con Tab
  ReturnActivates.i   ; Intro activa el gadget (botones, enlaces)
  Group.i             ; grupo de OptionGadget (0 = ninguno)
  Text$
  State.i
  Theme$              ; "" = tema global
  Style$              ; estilos (separados por espacios) sobre el tema; "" = ninguno
  FontID.i            ; 0 = fuente del tema
  FrontColor.i        ; -1 = color del tema
  BackColor.i         ; -1 = color del tema
  ; estado visual
  Hover.i
  Pressed.i           ; botón izquierdo pulsado sobre el gadget
  ClickValid.i        ; el último LeftClick es válido (se soltó dentro / teclado)
  KeyPressed.i        ; tecla de activación pulsada (Espacio)
  Focused.i
  Disabled.i
  Hidden.i
  CaretOn.i           ; cursor de texto visible (parpadeo)
  OwnDisabled.i       ; deshabilitado por sí mismo (Disabled = propio o de un contenedor)
  *Parent.RadGadget   ; contenedor Radget que lo contiene (0 = ninguno)
  RootList.i          ; lista de gadgets de la ventana (para el orden de Tab)
  IsContainer.i       ; canvas contenedor (abre su propia lista de gadgets)
  *Edit               ; *RadEdit si el gadget tiene edición de texto
  ; DPI y tamaño del último dibujado
  Scale.d
  Width.d
  Height.d
  PxW.i               ; Windows: tamaño real del canvas en píxeles...
  PxH.i
  PxForW.d            ; ...para este tamaño lógico (se vuelve a leer si cambia)
  PxForH.d
  ; gadgets compuestos por varios canvas
  *Owner.RadGadget    ; en una parte: el gadget al que pertenece
  *NextPart.RadGadget ; siguiente parte (lista enlazada)
  ; métodos
  Draw.ProtoDraw
  OnEvent.ProtoEvent
  SetText.ProtoSetText
  SetState.ProtoSetState
  GetState.ProtoGetState
  SetAttribute.ProtoSetAttribute
  GetAttribute.ProtoGetAttribute
  Resize.ProtoResize
  Layout.ProtoLayout
  Activate.ProtoActivate
  OnFree.ProtoFree
  Filter.ProtoFilter
  OnTimer.ProtoTimer
  GetText.ProtoGetText
  AddItem.ProtoAddItem
  RemoveItem.ProtoRemoveItem
  ClearItems.ProtoClearItems
  CountItems.ProtoCountItems
  SetItemText.ProtoSetItemText
  GetItemText.ProtoGetItemText
  SetItemState.ProtoSetItemState
  GetItemState.ProtoGetItemState
  SetItemData.ProtoSetItemData
  GetItemData.ProtoGetItemData
  SetItemAttribute.ProtoSetItemAttribute
  GetItemAttribute.ProtoGetItemAttribute
  AddColumn.ProtoAddColumn
  RemoveColumn.ProtoRemoveColumn
  OpenList.ProtoOpenList
  SetItemColor.ProtoSetItemColor
  SetItemImage.ProtoSetItemImage
  GetItemColor.ProtoGetItemColor
  Icon.RadIcon
  ; doble clic: el sistema manda clic, doble clic y otro clic al soltar; los
  ; gadgets que avisan del doble clic (DoubleAware) no pasan ese último clic
  DoubleAware.i
  SkipLeftTime.i
  SkipRightTime.i
  Suppressed.i        ; el evento actual no debe llegar al programa
  ; animaciones (ver "Animaciones"): valores 0..1 que siguen a su objetivo
  Animated.i          ; el gadget usa animaciones
  Anim.d[4]           ; valor actual: #Anim_Hover, #Anim_Down, #Anim_On, #Anim_Value
  AnimTo.d[4]         ; objetivo
  AnimReady.i         ; ya se ha dibujado una vez (antes no se anima)
  AnimLast.i          ; ElapsedMilliseconds() del último paso
  AnimContinuous.i    ; animación continua (p. ej. ProgressBar indeterminada)
  AnimPhase.d         ; segundos transcurridos en la animación continua
  AnimValue.ProtoAnimValue
  AnimOwn.i           ; solo usa AnimSlide / AnimFade (no los valores Anim[])
  AnimSnap.i          ; en este dibujado no se anima (saltar al objetivo)
  AnimBusy.i          ; algo sigue moviéndose tras este dibujado
  ; anclajes (ver RadSetGadgetAnchor): distancias a los bordes del padre
  AnchorMode.i        ; #RadAnchor_* (0 = sin anclaje)
  AnchorL.i
  AnchorT.i
  AnchorR.i
  AnchorB.i
  AnchorCX.d          ; centro relativo (0..1) para #RadAnchor_HCenter / _VCenter
  AnchorCY.d
  AnchorPending.i     ; aún no se conoce la ventana: distancias por tomar
  GetRect.ProtoGetRect
  ShapesOnly.i        ; su Draw solo dibuja formas: se dibuja en una sola pasada
  EventHook.ProtoFilter ; opcional: ve los eventos del canvas antes que nadie (también
                        ; Tab); #True = consumido (p. ej. el campo que edita una celda)
  TabHook.ProtoTabHook  ; opcional: ver ProtoTabHook (atajos de Tab, más abajo)
  Cursor.i            ; cursor del ratón puesto con SetRadCursor
  CursorOwn.i         ; el gadget gestiona su cursor (se vuelve a poner al soltar)
EndStructure

Declare AnimPrepare(*g.RadGadget)   ; animaciones (más abajo)
Declare AnchorChildren(*c.RadGadget) ; anclajes (al final)
Declare AnchorCapture(*g.RadGadget)
Global AnchorCount.i                ; gadgets con anclaje (0 = no buscar)
Declare AnimFinish(*g.RadGadget)

; Animación de un indicador que se desliza entre elementos (pestaña o segmento
; elegido). Ver AnimSlide.
Structure RadSlide
  Key.i               ; elemento al que va (-1 = ninguno)
  Init.i
  T.d                 ; progreso 0..1
  FromX.d             ; posición y ancho de partida
  FromW.d
  CurX.d              ; posición y ancho para dibujar
  CurW.d
EndStructure

; Resaltado de un elemento (fila o pestaña bajo el ratón) que aparece y se
; desvanece. Ver AnimFade.
Structure RadFade
  Cur.i               ; elemento resaltado (-1 = ninguno) y su opacidad
  CurA.d
  Old.i               ; el anterior, que se desvanece
  OldA.d
  Init.i
EndStructure

Global NewMap Gadgets.i()       ; Str(número de gadget) -> *RadGadget
; Pila de listas de gadgets abiertas por contenedores Radget. UseGadgetList(0)
; no distingue la lista de un contenedor de la de su ventana (en GTK devuelve
; siempre la de la ventana), así que Radget lleva su propia pila: se apila al
; crear/abrir un contenedor y se desapila con RadCloseGadgetList().
Structure RadOpenList
  List.i              ; UseGadgetList(0) tras abrir (separa ventanas)
  *G.RadGadget        ; contenedor Radget cuya lista está abierta (0 = ninguno)
EndStructure
Global NewList OpenLists.RadOpenList()
Global OrderCounter.i
Global TabNavigation.i = #True
Global EventFilter.i = #True
Global WheelLines.i = 1         ; líneas por paso de la rueda (listas, ScrollBar)
Global NewMap Parts.i()         ; Str(número de gadget) -> *RadGadget de las partes
Global DrawScale.d = 1.0        ; escala del canvas que se está dibujando

; Pasadas de dibujo (ver core/Draw.pbi)
Enumeration RadPass
  #Pass_None
  #Pass_Measure
  #Pass_Shapes
  #Pass_Text
EndEnumeration

Global DrawPass.i = #Pass_None
Global DrawOffX.d, DrawOffY.d   ; desplazamiento del texto (partes de gadgets compuestos)
Global DrawImages2D.i            ; Windows: imágenes a su tamaño en la pasada de texto (ver DrawImageFit)
Global DrawBorderStyle.i        ; #RadBorder_* del gadget que se dibuja (DrawRoundBox)
Global CurrentFontID.i
Global NewList Tape.d()         ; cinta de medidas de texto

; Último gadget Radget creado (para formar los grupos de OptionGadget)
Global LastCreatedType.i, LastCreatedList.i, LastCreatedGroup.i, GroupCounter.i, *LastCreatedParent

;--- Registro ------------------------------------------------------------------

Procedure.i GetRad(Gadget)
  If FindMapElement(Gadgets(), Str(Gadget))
    ProcedureReturn Gadgets()
  EndIf
  ProcedureReturn 0
EndProcedure

; Tema de un gadget: el suyo, el de su dueño (partes) o el del contenedor Radget
; más cercano que tenga uno; si no, el global.
; Los estilos son los del propio gadget (o los de su dueño, en las partes).
Procedure.i ThemeOf(*g.RadGadget)
  Protected *t = 0, *s.RadGadget = *g
  If *s = 0 : ProcedureReturn GlobalTheme() : EndIf
  If *s\Owner And *s\Style$ = "" : *s = *s\Owner : EndIf
  While *g
    If *g\Owner : *g = *g\Owner : EndIf
    If *g\Theme$ <> ""
      *t = ThemePtr(*g\Theme$)
      If *t : Break : EndIf
    EndIf
    *g = *g\Parent
  Wend
  If *t = 0 : *t = GlobalTheme() : EndIf
  If *s\Style$ <> "" : ProcedureReturn ResolvedTheme(*t, *s\Style$) : EndIf
  ProcedureReturn *t
EndProcedure

;--- Fondos heredados ----------------------------------------------------------
; ParentBack(): color que queda detrás del gadget (esquinas, gadgets sin fondo).
; ContentBack(): color sobre el que están los gadgets de un contenedor.
Declare.i ContentBack(*c.RadGadget)

Procedure.i ParentBack(*g.RadGadget)
  Protected *o.RadGadget = *g, *t.RadTheme
  If *g = 0 : ProcedureReturn 0 : EndIf
  If *g\Type = #RadType_PanelTab And *g\Owner : ProcedureReturn ContentBack(*g\Owner) : EndIf
  If *o\Owner : *o = *o\Owner : EndIf
  ; un gadget con tema propio conserva el fondo de su tema (como hasta ahora)
  If *o\Parent And *o\Theme$ = "" : ProcedureReturn ContentBack(*o\Parent) : EndIf
  *t = ThemeOf(*o)
  ProcedureReturn *t\Color[#RadColor_WindowBack]
EndProcedure

Procedure.i ContentBack(*c.RadGadget)
  Protected *t.RadTheme
  If *c = 0 : ProcedureReturn 0 : EndIf
  If *c\BackColor <> -1 : ProcedureReturn *c\BackColor : EndIf
  Select *c\Type
    Case #RadType_PanelTab
      If *c\Owner : ProcedureReturn ContentBack(*c\Owner) : EndIf
    Case #RadType_Panel
      *t = ThemeOf(*c) : ProcedureReturn *t\Color[#RadColor_Surface]
    Case #RadType_Container
      ; con borde, estilo o tema propio tiene fondo propio; si no, es transparente
      If (*c\Flags & (#PB_Container_Flat | #PB_Container_Single | #PB_Container_Raised | #PB_Container_Double)) Or *c\Style$ <> "" Or *c\Theme$ <> ""
        *t = ThemeOf(*c) : ProcedureReturn *t\Color[#RadColor_Surface]
      EndIf
  EndSelect
  ProcedureReturn ParentBack(*c)
EndProcedure

;--- Dibujo --------------------------------------------------------------------

; Dibuja un solo canvas en tres pasadas: medida (2D), formas (vectorial) y
; texto (2D). Ver core/Draw.pbi.
; Contadores de dibujado (ver RadGetDrawCount / RadGetDrawTime)
Global DrawCount.i, DrawTimeMs.i

; Windows enseña el canvas en cada StopDrawing: dibujar las pasadas directamente
; en él hace que se vea un instante sin texto (parpadeo). Allí las pasadas se
; dibujan en una imagen intermedia (24 bits, compartida, solo crece) y se copia
; al canvas de una vez. En Linux y macOS el canvas solo se muestra al volver al
; bucle de eventos, así que se dibuja directamente.
CompilerIf #PB_Compiler_OS = #PB_OS_Windows
  Global DrawBufImg.i, DrawBufW.i, DrawBufH.i
  Global WinDrawBuffer.i = #True       ; #False: dibujar directamente en el canvas (solo para medir)
  Global DrawUseBuffer.i               ; este dibujado va por la imagen intermedia

  Procedure.i DrawBufferEnsure(pw, ph)
    If DrawBufImg = 0 Or pw > DrawBufW Or ph > DrawBufH
      If DrawBufImg : FreeImage(DrawBufImg) : DrawBufImg = 0 : EndIf
      DrawBufW = MaxI(pw, DrawBufW) : DrawBufH = MaxI(ph, DrawBufH)
      DrawBufImg = CreateImage(#PB_Any, DrawBufW, DrawBufH, 24)
      If DrawBufImg = 0 : DrawBufW = 0 : DrawBufH = 0 : EndIf
    EndIf
    ProcedureReturn DrawBufImg
  EndProcedure
CompilerEndIf

; Salidas de las pasadas: la imagen intermedia en Windows, el canvas en las demás
Procedure.i DrawStart2D(*g.RadGadget)
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    If DrawUseBuffer : ProcedureReturn StartDrawing(ImageOutput(DrawBufImg)) : EndIf
    ProcedureReturn StartDrawing(CanvasOutput(*g\Gadget))
  CompilerElse
    ProcedureReturn StartDrawing(CanvasOutput(*g\Gadget))
  CompilerEndIf
EndProcedure

Procedure.i DrawStartVector(*g.RadGadget)
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    If DrawUseBuffer : ProcedureReturn StartVectorDrawing(ImageVectorOutput(DrawBufImg)) : EndIf
    ProcedureReturn StartVectorDrawing(CanvasVectorOutput(*g\Gadget))
  CompilerElse
    ProcedureReturn StartVectorDrawing(CanvasVectorOutput(*g\Gadget))
  CompilerEndIf
EndProcedure

; Windows: copia la imagen intermedia al canvas (lo que sobra queda fuera)
Procedure DrawPresent(*g.RadGadget)
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    If DrawUseBuffer And StartDrawing(CanvasOutput(*g\Gadget))
      DrawImage(ImageID(DrawBufImg), 0, 0)
      StopDrawing()
    EndIf
  CompilerEndIf
EndProcedure

Procedure DrawOne(*g.RadGadget)
  Protected w.d, h.d, *t.RadTheme, Start, pw, ph
  If *g = 0 Or *g\Draw = 0 Or IsGadget(*g\Gadget) = 0 : ProcedureReturn : EndIf
  w = GadgetWidth(*g\Gadget)
  h = GadgetHeight(*g\Gadget)
  If w <= 0 Or h <= 0 : ProcedureReturn : EndIf
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    ; tamaño real del canvas en píxeles: con escalas fraccionarias (125 %) no
    ; siempre coincide con DesktopScaledX/Y (un píxel de más agranda la escala:
    ; barras cortadas abajo, líneas borrosas). Se lee una vez por tamaño.
    If *g\PxW = 0 Or *g\PxForW <> w Or *g\PxForH <> h
      If StartDrawing(CanvasOutput(*g\Gadget))
        *g\PxW = OutputWidth() : *g\PxH = OutputHeight()
        StopDrawing()
      EndIf
      *g\PxForW = w : *g\PxForH = h
    EndIf
    pw = *g\PxW : ph = *g\PxH
    If pw < 1 : pw = DesktopScaledX(w) : EndIf
    If ph < 1 : ph = DesktopScaledY(h) : EndIf
    If pw < 1 : pw = 1 : EndIf
    If ph < 1 : ph = 1 : EndIf
    ; los de una sola pasada no pueden verse a medias: directamente en el canvas
    ; (medido: ProgressBar y ScrollBar 0,54 ms por dibujado frente a 0,73)
    DrawUseBuffer = Bool(WinDrawBuffer And *g\ShapesOnly = #False)
    If DrawUseBuffer And DrawBufferEnsure(pw, ph) = 0 : ProcedureReturn : EndIf
  CompilerEndIf
  Start = ElapsedMilliseconds()
  DrawCount + 1
  TrimMeasureCaches()
  *g\Width  = w
  *g\Height = h
  If *g\Animated : AnimPrepare(*g) : EndIf
  *t = ThemeOf(*g)
  DrawBorderStyle = *t\Value[#RadValue_BorderStyle]
  
  DrawImages2D = Bool(*g\ShapesOnly = #False)
  ; sin texto ni medidas: solo la pasada vectorial (1 salida en lugar de 3)
  If *g\ShapesOnly
    If DrawStartVector(*g)
      CompilerIf #PB_Compiler_OS = #PB_OS_Windows
        ; también directamente en el canvas: el canvas puede medir un píxel más
        ; de lo que se dibuja y esa columna se quedaba con lo anterior (raya del
        ; borde viejo al encoger un Container junto a un Splitter)
        VectorSourceColor(ParentBack(*g) | $FF000000)
        If DrawUseBuffer
          AddPathBox(0, 0, MinI(pw + 2, DrawBufW), MinI(ph + 2, DrawBufH))
        Else
          AddPathBox(0, 0, pw + 2, ph + 2)
        EndIf
        FillPath()
        *g\Scale = DpiScale()   ; no pw / w: en un gadget estrecho el redondeo cambia mucho la escala
      CompilerElse
        *g\Scale = VectorOutputWidth() / w
      CompilerEndIf
      If *g\Scale <= 0 : *g\Scale = 1.0 : EndIf
      DrawScale = *g\Scale
      DrawPass = #Pass_Shapes
      DrawOffX = 0 : DrawOffY = 0
      ClearList(Tape())
      ScaleCoordinates(DrawScale, DrawScale)
      *g\Draw(*g, w, h)
      StopVectorDrawing()
      DrawPresent(*g)
    EndIf
    DrawPass = #Pass_None
    DrawBorderStyle = #RadBorder_Solid
    If *g\Animated : AnimFinish(*g) : EndIf
    DrawTimeMs + (ElapsedMilliseconds() - Start)
    ProcedureReturn
  EndIf

  ; 1. medida
  If DrawStart2D(*g)
    CompilerIf #PB_Compiler_OS = #PB_OS_Windows
      ; la imagen es compartida: con escalas fraccionarias (125 %) la última fila y
      ; columna solo se cubren en parte y se mezclarían con lo del gadget anterior
      If DrawUseBuffer : Box(0, 0, MinI(pw + 2, DrawBufW), MinI(ph + 2, DrawBufH), ParentBack(*g) & $FFFFFF) : EndIf
      *g\Scale = DpiScale()   ; no pw / w: en un gadget estrecho el redondeo cambia mucho la escala
    CompilerElse
      *g\Scale = OutputWidth() / w
    CompilerEndIf
    If *g\Scale <= 0 : *g\Scale = 1.0 : EndIf
    DrawScale = *g\Scale
    DrawPass  = #Pass_Measure
    DrawOffX = 0 : DrawOffY = 0
    CurrentFontID = 0                 ; cada salida empieza con la fuente por defecto
    ClearList(Tape())
    *g\Draw(*g, w, h)
    StopDrawing()
  EndIf
  ProcessIconTints()                 ; iconos coloreados pedidos en la medida
  
  ; 2. formas
  If DrawStartVector(*g)
    DrawPass = #Pass_Shapes
    DrawOffX = 0 : DrawOffY = 0
    CurrentFontID = 0                 ; cada salida empieza con la fuente por defecto
    ResetList(Tape())
    ScaleCoordinates(DrawScale, DrawScale)
    *g\Draw(*g, w, h)
    StopVectorDrawing()
  EndIf
  
  ; 3. texto
  If DrawStart2D(*g)
    DrawPass = #Pass_Text
    DrawOffX = 0 : DrawOffY = 0
    CurrentFontID = 0                 ; cada salida empieza con la fuente por defecto
    ResetList(Tape())
    DrawingMode(#PB_2DDrawing_Transparent)
    *g\Draw(*g, w, h)
    StopDrawing()
  EndIf
  DrawPresent(*g)
  
  DrawPass = #Pass_None
  DrawBorderStyle = #RadBorder_Solid
  If *g\Animated : AnimFinish(*g) : EndIf
  DrawTimeMs + (ElapsedMilliseconds() - Start)
EndProcedure

; Recoloca (si hace falta) y dibuja el gadget y todas sus partes
Declare RedrawDone(*g.RadGadget)

Procedure Redraw(*g.RadGadget)
  Protected *p.RadGadget
  If *g = 0 : ProcedureReturn : EndIf
  RedrawDone(*g)                     ; ya no hace falta el dibujado aplazado
  If *g\Layout : *g\Layout(*g) : EndIf
  DrawOne(*g)
  *p = *g\NextPart
  While *p
    ; las partes ocultas no se dibujan (Layout acaba de decidir cuáles se ven y
    ; las que se muestran después pasan otra vez por aquí)
    If *p\Hidden = #False : DrawOne(*p) : EndIf
    *p = *p\NextPart
  Wend
EndProcedure

; Solo el canvas principal, sin recolocar ni dibujar las partes: para cambios
; que no afectan a las partes (ratón encima, foco, cursor, pasos de animación).
; En un gadget compuesto (lista + barras) ahorra repintar las barras.
Procedure RedrawMain(*g.RadGadget)
  DrawOne(*g)
EndProcedure

; Redibujado aplazado: varias operaciones seguidas (p. ej. añadir 10 000
; elementos) se dibujan una sola vez cuando el programa vuelve a procesar eventos.
#RadEvent_Redraw = #PB_Event_FirstCustomValue + 60000

; RefreshAll() también se aplaza: cambiar 20 colores de un tema seguidos repinta
; todo una sola vez.

Global NewMap PendingRedraw.i()
Global RedrawPosted.i               ; ya hay un #RadEvent_Redraw en la cola
Global RefreshPending.i             ; hay que repintar todos los gadgets

; Ventanas abiertas con RadOpenWindow: se abren invisibles y se muestran cuando
; sus gadgets ya están dibujados (sin el fondo blanco del sistema ni canvas vacíos)
Structure RadPendingShow
  Passes.i                          ; pasadas de redibujado esperadas
  NoActivate.i
EndStructure
Global NewMap PendingShow.RadPendingShow()   ; Str(ventana)
#PendingShowMaxPasses = 3           ; si algo se sigue redibujando (animaciones), se muestra igual

Procedure PostRedrawEvent()
  If RedrawPosted = #False
    RedrawPosted = #True
    PostEvent(#RadEvent_Redraw)
  EndIf
EndProcedure

; Se va a dibujar ahora: quitarlo de los pendientes (si estaba)
Procedure RedrawDone(*g.RadGadget)
  If MapSize(PendingRedraw()) And FindMapElement(PendingRedraw(), Str(*g\Gadget))
    DeleteMapElement(PendingRedraw())
  EndIf
EndProcedure

Procedure RedrawLater(*g.RadGadget)
  If *g = 0 : ProcedureReturn : EndIf
  PendingRedraw(Str(*g\Gadget)) = *g
  PostRedrawEvent()
EndProcedure

; Repinta ya todos los gadgets. Las partes que son gadgets Radget (barras de
; las listas, pestañas de un Panel) las dibuja su dueño: no se repiten.
Procedure RefreshAllNow()
  ; copia: Redraw puede buscar en Gadgets() (GetRad) y mover el recorrido
  Protected NewList All.i(), *o.RadGadget
  RefreshPending = #False
  ClearMap(PendingRedraw())
  ForEach Gadgets()
    *o = Gadgets()
    If *o\Owner = 0 : AddElement(All()) : All() = *o : EndIf
  Next
  ForEach All()
    Redraw(All())
  Next
EndProcedure

; Muestra las ventanas de RadOpenWindow cuando ya no queda nada por dibujar
; (los primeros dibujados pueden pedir otros) o tras unas pasadas como mucho
Procedure ShowPendingWindows()
  Protected NewList Show.i(), w
  If MapSize(PendingShow()) = 0 : ProcedureReturn : EndIf
  ForEach PendingShow()
    PendingShow()\Passes + 1
    If (MapSize(PendingRedraw()) = 0 And RefreshPending = #False) Or PendingShow()\Passes >= #PendingShowMaxPasses
      AddElement(Show()) : Show() = Val(MapKey(PendingShow()))
    EndIf
  Next
  ForEach Show()
    w = Show()
    If FindMapElement(PendingShow(), Str(w))
      If IsWindow(w)
        If PendingShow()\NoActivate
          HideWindow(w, #False, #PB_Window_NoActivate)
        Else
          HideWindow(w, #False)
        EndIf
      EndIf
      DeleteMapElement(PendingShow())
    EndIf
  Next
  If MapSize(PendingShow()) : PostRedrawEvent() : EndIf
EndProcedure

Procedure PendingRedrawHandler()
  Protected NewMap Copy.i()
  RedrawPosted = #False
  If RefreshPending
    RefreshAllNow()
  Else
    CopyMap(PendingRedraw(), Copy())
    ClearMap(PendingRedraw())
    ForEach Copy()
      If FindMapElement(Gadgets(), MapKey(Copy())) And Gadgets() = Copy()
        Redraw(Copy())
      EndIf
    Next
  EndIf
  ShowPendingWindows()
EndProcedure

BindEvent(#RadEvent_Redraw, @PendingRedrawHandler())

; Como OpenWindow (mismos parámetros y resultado), con el fondo del tema global
; puesto (RadApplyThemeToWindow) y mostrándose ya pintada: se abre invisible y
; aparece tras el primer dibujado de sus gadgets, al volver al bucle de eventos.
; Con #PB_Window_Invisible queda oculta (la muestra el programa). Con
; #PB_Window_Maximize o #PB_Window_Minimize se muestra al momento, como el nativo.
Procedure.i RadOpenWindow(Window, x, y, Width, Height, Title$, Flags = #PB_Window_SystemMenu, ParentID = 0)
  Protected Result, w, Defer
  Defer = Bool(Flags & (#PB_Window_Invisible | #PB_Window_Maximize | #PB_Window_Minimize) = 0)
  If Defer : Flags | #PB_Window_Invisible : EndIf
  Result = OpenWindow(Window, x, y, Width, Height, Title$, Flags, ParentID)
  If Result = 0 : ProcedureReturn 0 : EndIf
  If Window = #PB_Any : w = Result : Else : w = Window : EndIf
  RadApplyThemeToWindow(w)
  If Defer
    PendingShow(Str(w))\Passes = 0
    PendingShow()\NoActivate = Bool(Flags & #PB_Window_NoActivate)
    PostRedrawEvent()
  EndIf
  ProcedureReturn Result
EndProcedure

; Tema, estilos o colores cambiados: los temas resueltos se invalidan ya y el
; repintado se hace al volver a procesar eventos
Procedure RefreshAll()
  InvalidateStyles()
  RefreshPending = #True
  PostRedrawEvent()
EndProcedure

; Mueve/redimensiona un gadget solo si cambia algo (evita parpadeos)
Procedure PlaceGadget(Gadget, x, y, Width, Height)
  Protected *c.RadGadget, Sized
  If Width < 1 : Width = 1 : EndIf
  If Height < 1 : Height = 1 : EndIf
  If IsGadget(Gadget)
    If GadgetX(Gadget) <> x Or GadgetY(Gadget) <> y Or GadgetWidth(Gadget) <> Width Or GadgetHeight(Gadget) <> Height
      Sized = Bool(GadgetWidth(Gadget) <> Width Or GadgetHeight(Gadget) <> Height)
      ResizeGadget(Gadget, x, y, Width, Height)
      ; contenedor (o parte contenedora, como la pestaña de un Panel) que cambia
      ; de tamaño: recolocar sus gadgets anclados
      If AnchorCount And Sized
        PushMapPosition(Gadgets())
        *c = GetRad(Gadget)
        PopMapPosition(Gadgets())
        If *c = 0 And FindMapElement(Parts(), Str(Gadget)) : *c = Parts() : EndIf
        If *c : AnchorChildren(*c) : EndIf
      EndIf
    EndIf
  EndIf
EndProcedure

;--- Ratón (unidades lógicas) ----------------------------------------------------

; Posición del ratón impuesta durante un clic simulado (ver SimulateClick)
Global *MouseOverrideG.RadGadget, MouseOverrideX.d, MouseOverrideY.d

Procedure.d CanvasMouseX(*g.RadGadget)
  If *g = *MouseOverrideG : ProcedureReturn MouseOverrideX : EndIf
  ProcedureReturn ToLogical(GetGadgetAttribute(*g\Gadget, #PB_Canvas_MouseX), *g\Scale)
EndProcedure

Procedure.d CanvasMouseY(*g.RadGadget)
  If *g = *MouseOverrideG : ProcedureReturn MouseOverrideY : EndIf
  ProcedureReturn ToLogical(GetGadgetAttribute(*g\Gadget, #PB_Canvas_MouseY), *g\Scale)
EndProcedure

; Paso de la rueda del evento actual. Se lee del canvas que recibió el evento:
; la rueda puede atenderla otro gadget (su ScrollArea, o en Windows el gadget
; que está bajo el ratón, ver CanvasEventHandler).
Procedure.i RadWheelDelta()
  ProcedureReturn GetGadgetAttribute(EventGadget(), #PB_Canvas_WheelDelta)
EndProcedure

; Clic simulado (botón izquierdo pulsado y soltado) en la posición actual del
; ratón sobre un gadget de la ventana Window. Lo usan los desplegables en macOS:
; el primer clic en una ventana que no está activa solo la activa y el canvas no
; lo recibe. Devuelve #True si el ratón estaba sobre el gadget.
Global SimulateClickTime.i

Procedure.i SimulateClick(*g.RadGadget, Window)
  Protected x.d, y.d
  If *g = 0 Or *g\OnEvent = 0 Or *g\Hidden Or IsGadget(*g\Gadget) = 0 Or IsWindow(Window) = 0 : ProcedureReturn #False : EndIf
  x = WindowMouseX(Window) - GadgetX(*g\Gadget)
  y = WindowMouseY(Window) - GadgetY(*g\Gadget)
  If WindowMouseX(Window) < 0 Or x < 0 Or y < 0 Or x >= GadgetWidth(*g\Gadget) Or y >= GadgetHeight(*g\Gadget)
    ProcedureReturn #False
  EndIf
  *g\Window = Window
  *MouseOverrideG = *g : MouseOverrideX = x : MouseOverrideY = y
  *g\OnEvent(*g, #PB_EventType_LeftButtonDown)
  *g\OnEvent(*g, #PB_EventType_LeftButtonUp)
  *MouseOverrideG = 0
  ProcedureReturn #True
EndProcedure

; Primer clic sobre un desplegable (macOS): se llama al activarse el desplegable
; o al desactivarse su ventana padre; solo cuenta una vez por pulsación.
Procedure.i PopupFirstClick(Window, *a.RadGadget, *b.RadGadget = 0)
  If ElapsedMilliseconds() - SimulateClickTime < 400 : ProcedureReturn #False : EndIf
  If SimulateClick(*a, Window) Or SimulateClick(*b, Window)
    SimulateClickTime = ElapsedMilliseconds()
    ProcedureReturn #True
  EndIf
  ProcedureReturn #False
EndProcedure

Procedure.i MouseInside(*g.RadGadget)
  Protected x.d = CanvasMouseX(*g), y.d = CanvasMouseY(*g)
  ProcedureReturn Bool(x >= 0 And y >= 0 And x < *g\Width And y < *g\Height)
EndProcedure

;--- Emisión de eventos al programa del usuario --------------------------------

; Los eventos que envía Radget llevan esta marca en EventData(), para que el
; propio gadget no los vuelva a procesar y los filtros los distingan de los del canvas.
#RadEventTag = $5AD0E000

Procedure PostGadgetEvent(*g.RadGadget, EventType)
  If *g\Window <> -1
    PostEvent(#PB_Event_Gadget, *g\Window, *g\Gadget, EventType, #RadEventTag)
  EndIf
EndProcedure

; El evento actual lo ha enviado Radget (no el canvas). Las marcas van de
; #RadEventTag a #RadEventTag + 15: el PropertyGadget usa la suya para separar sus
; eventos (cambios de una fila) de los del área que lo contiene (desplazarse).
Procedure.i IsRadPosted()
  ProcedureReturn Bool((EventData() & ~$F) = #RadEventTag)
EndProcedure

;--- Repetición al mantener pulsado (flechas de ScrollBar, Spin...) --------------
; Usa un temporizador de ventana con un número reservado. Primer disparo a los
; 400 ms y después cada 50 ms. Solo hay una repetición activa a la vez.

#RadTimer_Repeat = $5AD00001

Global *RepeatGadget.RadGadget, RepeatWindow.i, RepeatFast.i

Procedure StopRepeat()
  If *RepeatGadget
    If IsWindow(RepeatWindow)
      RemoveWindowTimer(RepeatWindow, #RadTimer_Repeat)
    EndIf
    *RepeatGadget = 0
  EndIf
EndProcedure

Procedure StartRepeat(*g.RadGadget)
  StopRepeat()
  If *g\Window <> -1 And IsWindow(*g\Window)
    *RepeatGadget = *g
    RepeatWindow  = *g\Window
    RepeatFast    = #False
    AddWindowTimer(RepeatWindow, #RadTimer_Repeat, 400)
  EndIf
EndProcedure

;--- Parpadeo del cursor de texto ------------------------------------------------
; Solo un gadget tiene el foco, así que hay un único temporizador de cursor.

#RadTimer_Caret = $5AD00002
#RadCaretBlink  = 530

Global *CaretGadget.RadGadget, CaretWindow.i

Procedure StopCaret()
  If *CaretGadget
    If IsWindow(CaretWindow)
      RemoveWindowTimer(CaretWindow, #RadTimer_Caret)
    EndIf
    *CaretGadget\CaretOn = #False
    *CaretGadget = 0
  EndIf
EndProcedure

Procedure StartCaret(*g.RadGadget)
  StopCaret()
  *g\CaretOn = #True
  If *g\Window <> -1 And IsWindow(*g\Window)
    *CaretGadget = *g
    CaretWindow  = *g\Window
    AddWindowTimer(CaretWindow, #RadTimer_Caret, #RadCaretBlink)
  EndIf
EndProcedure

; Tras escribir o mover el cursor: visible y empezar de nuevo el parpadeo
Procedure ResetCaretBlink(*g.RadGadget)
  If *CaretGadget = *g
    *g\CaretOn = #True
    If IsWindow(CaretWindow)
      RemoveWindowTimer(CaretWindow, #RadTimer_Caret)
      AddWindowTimer(CaretWindow, #RadTimer_Caret, #RadCaretBlink)
    EndIf
  EndIf
EndProcedure

;--- Llamada aplazada (un único hueco) ---------------------------------------------
; Llama a Proc(*g) pasados Ms milisegundos, con un temporizador de la ventana
; del gadget. Una nueva llamada sustituye a la pendiente.

#RadTimer_Delay = $5AD00003

Prototype ProtoDelayed(*g)
Global DelayedGadget.i = -1, DelayedWindow.i = -1, DelayedProc.ProtoDelayed

Procedure CallLater(*g.RadGadget, Proc, Ms)
  If *g = 0 Or *g\Window = -1 Or IsWindow(*g\Window) = 0 : ProcedureReturn : EndIf
  If DelayedWindow <> -1 And IsWindow(DelayedWindow)
    RemoveWindowTimer(DelayedWindow, #RadTimer_Delay)
  EndIf
  DelayedGadget = *g\Gadget
  DelayedWindow = *g\Window
  DelayedProc   = Proc
  AddWindowTimer(DelayedWindow, #RadTimer_Delay, Ms)
EndProcedure

;--- Foco aplazado ----------------------------------------------------------------
; Con Tab, GTK mueve el foco por su cuenta al control siguiente según su posición
; en pantalla, después de que Radget haya procesado la tecla. Un SetActiveGadget
; inmediato queda deshecho; FocusLater lo repite tras los eventos encolados
; (evento propio) y otra vez con un temporizador corto, cuando GTK ya ha terminado.

#RadEvent_Focus = #PB_Event_FirstCustomValue + 60005
#RadTimer_Focus = $5AD00005

Global FocusLaterGadget.i = -1, FocusLaterWindow.i = -1

Procedure FocusLaterApply()
  If FocusLaterGadget <> -1 And IsGadget(FocusLaterGadget)
    SetActiveGadget(FocusLaterGadget)
  EndIf
EndProcedure

Procedure FocusLaterHandler()
  FocusLaterApply()
EndProcedure

BindEvent(#RadEvent_Focus, @FocusLaterHandler())

Declare.i FindWindowOf(*g.RadGadget)

Procedure FocusLater(*g.RadGadget)
  Protected w = FindWindowOf(*g)
  SetActiveGadget(*g\Gadget)
  If w = -1 Or IsWindow(w) = 0 : ProcedureReturn : EndIf
  If FocusLaterWindow <> -1 And IsWindow(FocusLaterWindow)
    RemoveWindowTimer(FocusLaterWindow, #RadTimer_Focus)
  EndIf
  FocusLaterGadget = *g\Gadget
  FocusLaterWindow = w
  PostEvent(#RadEvent_Focus, w, *g\Gadget)
  AddWindowTimer(w, #RadTimer_Focus, 30)
EndProcedure

;--- Animaciones -------------------------------------------------------------------
; Cada gadget animado tiene unos valores 0..1 (Anim[]) que siguen a su objetivo
; (AnimTo[]): ratón encima, pulsado, activado (State) y un valor propio (p. ej. la
; fracción de una ProgressBar). Al dibujar se calculan los objetivos; si alguno
; cambia, el gadget pasa a la lista de animación y un temporizador de su ventana
; (cada ~15 ms) avanza los valores y lo redibuja hasta que llegan.

#RadTimer_Anim = $5AD00004
#RadAnimTick   = 15

Enumeration RadAnimSlot
  #Anim_Hover
  #Anim_Down
  #Anim_On
  #Anim_Value
EndEnumeration

Global AnimEnabled.i = #True
Global AnimTime.i    = 140          ; ms de una transición completa
Global NewMap Animating.i()         ; Str(gadget) -> *RadGadget
Global NewMap AnimWindows.i()       ; Str(ventana) -> temporizador activo

; Valor para dibujar: suavizado (salvo #Anim_Value, que ya llega suavizado)
Procedure.d AnimGet(*g.RadGadget, Slot)
  Protected t.d = *g\Anim[Slot]
  If *g\Animated = #False                        ; sin animación: el estado actual
    Select Slot
      Case #Anim_Hover : ProcedureReturn Bool(*g\Hover And *g\Disabled = #False)
      Case #Anim_Down  : ProcedureReturn Bool(((*g\Pressed And *g\Hover) Or *g\KeyPressed) And *g\Disabled = #False)
      Case #Anim_On    : ProcedureReturn Bool(*g\State)
    EndSelect
  EndIf
  If Slot = #Anim_Value : ProcedureReturn t : EndIf
  ProcedureReturn t * t * (3 - 2 * t)
EndProcedure

; Color entre A (t = 0) y B (t = 1)
Procedure.i ColorLerp(A, B, t.d)
  If t <= 0 : ProcedureReturn A : EndIf
  If t >= 1 : ProcedureReturn B : EndIf
  ProcedureReturn SafeColor(RGBA(Red(A) + (Red(B) - Red(A)) * t, Green(A) + (Green(B) - Green(A)) * t, Blue(A) + (Blue(B) - Blue(A)) * t, Alpha(A) + (Alpha(B) - Alpha(A)) * t))
EndProcedure

; Colores de elemento ligados al tema (RadSetGadgetItemThemeColor). Los gadgets
; guardan el #RadColor_* + 1 (0 = ninguno) junto al color fijo; los métodos
; SetItemColor / GetItemColor reciben ColorType | #RadItemColor_Theme para él.
#RadItemColor_Theme = $10000

; Color con que se dibuja un elemento: el del tema si lo tiene, si no el fijo (-1 = ninguno)
Procedure.i ItemColorOf(Fixed, ThemeRef, *t.RadTheme)
  If ThemeRef > 0 And ThemeRef <= #RadColor_Count And *t : ProcedureReturn *t\Color[ThemeRef - 1] : EndIf
  ProcedureReturn Fixed
EndProcedure

; Color con la opacidad multiplicada por f (0..1)
Procedure.i FadeColor(Color, f.d)
  ProcedureReturn SafeColor(RGBA(Red(Color), Green(Color), Blue(Color), Alpha(Color) * ClampD(f, 0, 1)))
EndProcedure

; Ventana de un gadget que aún no ha recibido eventos: la de otro gadget de la
; misma lista de gadgets (misma ventana) que ya la conozca
Procedure.i FindWindowOf(*g.RadGadget)
  Protected *o.RadGadget
  If *g\Window <> -1 : ProcedureReturn *g\Window : EndIf
  If *g\RootList = 0 : ProcedureReturn -1 : EndIf
  PushMapPosition(Gadgets())
  ForEach Gadgets()
    *o = Gadgets()
    If *o\RootList = *g\RootList And *o\Window <> -1 And IsWindow(*o\Window)
      *g\Window = *o\Window
      Break
    EndIf
  Next
  PopMapPosition(Gadgets())
  ProcedureReturn *g\Window
EndProcedure

Procedure AnimStartTimer(Window)
  If Window = -1 Or IsWindow(Window) = 0 : ProcedureReturn : EndIf
  If FindMapElement(AnimWindows(), Str(Window)) = 0
    AnimWindows(Str(Window)) = #True
    AddWindowTimer(Window, #RadTimer_Anim, #RadAnimTick)
  EndIf
EndProcedure

Procedure AnimStart(*g.RadGadget)
  If FindMapElement(Animating(), Str(*g\Gadget)) = 0
    Animating(Str(*g\Gadget)) = *g
    *g\AnimLast = ElapsedMilliseconds()
  EndIf
  AnimStartTimer(FindWindowOf(*g))
EndProcedure

Procedure AnimStop(*g.RadGadget)
  If FindMapElement(Animating(), Str(*g\Gadget)) : DeleteMapElement(Animating()) : EndIf
EndProcedure

; Calcula los objetivos; salta directamente a ellos si no se debe animar
Procedure AnimPrepare(*g.RadGadget)
  Protected i, Moving = #False
  *g\AnimTo[#Anim_Hover] = Bool(*g\Hover And *g\Disabled = #False)
  *g\AnimTo[#Anim_Down]  = Bool(((*g\Pressed And *g\Hover) Or *g\KeyPressed) And *g\Disabled = #False)
  *g\AnimTo[#Anim_On]    = Bool(*g\State)
  If *g\AnimValue : *g\AnimTo[#Anim_Value] = *g\AnimValue(*g) : EndIf
  *g\AnimSnap = Bool(AnimEnabled = #False Or AnimTime <= 0 Or *g\AnimReady = #False Or *g\Hidden)
  If *g\AnimSnap Or *g\AnimOwn
    For i = 0 To 3 : *g\Anim[i] = *g\AnimTo[i] : Next
  Else
    For i = 0 To 3
      If *g\Anim[i] <> *g\AnimTo[i] : Moving = #True : EndIf
    Next
  EndIf
  *g\AnimReady = #True
  *g\AnimBusy  = Moving          ; AnimSlide / AnimFade pueden ponerlo al dibujar
EndProcedure

; Tras dibujar: sigue en la lista de animación si algo se mueve
Procedure AnimFinish(*g.RadGadget)
  If *g\AnimBusy Or *g\AnimContinuous
    AnimStart(*g)
  Else
    AnimStop(*g)
  EndIf
EndProcedure

; Milisegundos que avanza la animación en el dibujado actual (solo los
; redibujados del temporizador avanzan; los de eventos solo fijan objetivos)
Global AnimDt.d

Procedure.d AnimStepOf(*g.RadGadget)
  If AnimTime <= 0 : ProcedureReturn 1 : EndIf
  ProcedureReturn AnimDt / AnimTime
EndProcedure

Procedure.i AnimNoMotion(*g.RadGadget)
  ProcedureReturn Bool(*g\Animated = #False Or *g\AnimSnap)
EndProcedure

; Indicador deslizante: Key es el elemento elegido y (x, w) su posición y ancho
; en este dibujado. Deja en *s\CurX / *s\CurW dónde dibujarlo. Llamar en todas
; las pasadas (el progreso solo cambia en la de medida).
Procedure AnimSlide(*g.RadGadget, *s.RadSlide, Key, x.d, w.d)
  Protected e.d
  If DrawPass = #Pass_Measure Or DrawPass = #Pass_None
    If *s\Init = #False Or AnimNoMotion(*g) Or *s\Key = -1 Or Key = -1
      *s\T = 1
    ElseIf Key <> *s\Key
      *s\FromX = *s\CurX : *s\FromW = *s\CurW : *s\T = 0
    EndIf
    *s\Init = #True
    *s\Key  = Key
    If *s\T < 1
      *s\T = MinD(*s\T + AnimStepOf(*g) * 0.8, 1)    ; algo más lento que un cambio de color
      If *s\T < 1 : *g\AnimBusy = #True : EndIf
    EndIf
  EndIf
  e = 1 - Pow(1 - *s\T, 3)                              ; frena al llegar
  *s\CurX = *s\FromX + (x - *s\FromX) * e
  *s\CurW = *s\FromW + (w - *s\FromW) * e
EndProcedure

; Resaltado que aparece y se desvanece: Item es el elemento resaltado ahora
Procedure AnimFade(*g.RadGadget, *f.RadFade, Item)
  Protected tmp, a.d, Stp.d
  If DrawPass <> #Pass_Measure And DrawPass <> #Pass_None : ProcedureReturn : EndIf
  If *f\Init = #False Or AnimNoMotion(*g)
    *f\Cur = Item : *f\CurA = Bool(Item <> -1) : *f\Old = -1 : *f\OldA = 0 : *f\Init = #True
    ProcedureReturn
  EndIf
  If Item <> *f\Cur
    If Item = *f\Old And Item <> -1
      tmp = *f\Cur : a = *f\CurA                       ; vuelve al anterior: intercambiar
      *f\Cur = *f\Old : *f\CurA = *f\OldA
      *f\Old = tmp : *f\OldA = a
    Else
      ; el que se desvanece es el más visible de los dos (el otro desaparece)
      If *f\Cur <> -1
        If *f\Old = -1 Or *f\CurA >= *f\OldA
          *f\Old = *f\Cur : *f\OldA = *f\CurA
        EndIf
      EndIf
      *f\Cur = Item : *f\CurA = 0
    EndIf
  EndIf
  Stp = AnimStepOf(*g)
  If *f\Cur <> -1 And *f\CurA < 1 : *f\CurA = MinD(*f\CurA + Stp * 1.5, 1) : EndIf   ; entra rápido
  If *f\OldA > 0 : *f\OldA = MaxD(*f\OldA - Stp, 0) : EndIf
  If *f\OldA = 0 : *f\Old = -1 : EndIf
  If (*f\Cur <> -1 And *f\CurA < 1) Or *f\Old <> -1 : *g\AnimBusy = #True : EndIf
EndProcedure

; Opacidad (0..1, suavizada) del resaltado de Item
Procedure.d AnimFadeOf(*f.RadFade, Item)
  Protected t.d
  If Item = -1 : ProcedureReturn 0 : EndIf
  If Item = *f\Cur
    t = *f\CurA
  ElseIf Item = *f\Old
    t = *f\OldA
  Else
    ProcedureReturn 0
  EndIf
  ProcedureReturn t * t * (3 - 2 * t)
EndProcedure

; Avanza los valores de un gadget dt milisegundos
Procedure AnimAdvance(*g.RadGadget, dt.d)
  Protected i, Stp.d, k.d, Speed.d
  If AnimTime > 0 : Stp = dt / AnimTime : Else : Stp = 1 : EndIf
  For i = #Anim_Hover To #Anim_On
    Speed = Stp
    If i = #Anim_Down : Speed = Stp * 2 : EndIf    ; la pulsación responde antes
    If *g\Anim[i] < *g\AnimTo[i]
      *g\Anim[i] = MinD(*g\Anim[i] + Speed, *g\AnimTo[i])
    ElseIf *g\Anim[i] > *g\AnimTo[i]
      *g\Anim[i] = MaxD(*g\Anim[i] - Speed, *g\AnimTo[i])
    EndIf
  Next
  ; valor propio: se acerca de forma exponencial (rápido al principio)
  k = 1 - Pow(2.718281828, -dt / MaxD(AnimTime * 0.7, 1))
  *g\Anim[#Anim_Value] = *g\Anim[#Anim_Value] + (*g\AnimTo[#Anim_Value] - *g\Anim[#Anim_Value]) * k
  If Abs(*g\Anim[#Anim_Value] - *g\AnimTo[#Anim_Value]) < 0.002 : *g\Anim[#Anim_Value] = *g\AnimTo[#Anim_Value] : EndIf
  If *g\AnimContinuous : *g\AnimPhase = *g\AnimPhase + dt / 1000 : EndIf
EndProcedure

Procedure AnimTick(Window)
  Protected *g.RadGadget, Now = ElapsedMilliseconds(), dt.d, Left = 0
  Protected NewList Work.i()
  ForEach Animating()
    *g = Animating()
    If *g\Window = Window : AddElement(Work()) : Work() = *g : EndIf
  Next
  ForEach Work()
    *g = Work()
    dt = Now - *g\AnimLast
    If dt > 100 : dt = 100 : EndIf             ; tras una pausa, no saltar
    If dt < 0 : dt = 0 : EndIf
    *g\AnimLast = Now
    AnimAdvance(*g, dt)
    If *g\Hidden = #False Or *g\AnimContinuous = #False
      AnimDt = dt
      RedrawMain(*g)                             ; recalcula objetivos (y se quita si ha llegado);
      AnimDt = 0                                 ; las partes no cambian con la animación
    EndIf
  Next
  ForEach Animating()
    *g = Animating()
    If *g\Window = Window : Left + 1 : EndIf
  Next
  If Left = 0
    If IsWindow(Window) : RemoveWindowTimer(Window, #RadTimer_Anim) : EndIf
    If FindMapElement(AnimWindows(), Str(Window)) : DeleteMapElement(AnimWindows()) : EndIf
  EndIf
EndProcedure

; Una ventana ya conocida: los gadgets de su lista que aún no la sabían la
; aprenden, y se ponen en marcha sus animaciones pendientes
Procedure LearnWindow(List, Window)
  Protected *o.RadGadget
  If List = 0 Or Window = -1 : ProcedureReturn : EndIf
  PushMapPosition(Gadgets())
  ForEach Gadgets()
    *o = Gadgets()
    If *o\Window = -1 And *o\RootList = List : *o\Window = Window : EndIf
    If *o\AnchorPending And *o\Window = Window : AnchorCapture(*o) : EndIf
  Next
  PopMapPosition(Gadgets())
  ForEach Animating()
    *o = Animating()
    If *o\Window = Window : AnimStartTimer(Window) : Break : EndIf
  Next
EndProcedure

; Al activarse una ventana se averigua su lista de gadgets
Procedure RadWindowActivated()
  Protected w = EventWindow(), Old, List
  If IsWindow(w) = 0 Or MapSize(Animating()) = 0 : ProcedureReturn : EndIf
  Old  = UseGadgetList(WindowID(w))
  List = UseGadgetList(0)
  If Old : UseGadgetList(Old) : EndIf
  If List : KnownLists(Str(List)) = w : EndIf
  LearnWindow(List, w)
EndProcedure

BindEvent(#PB_Event_ActivateWindow, @RadWindowActivated())

Procedure RadSetAnimations(State)
  AnimEnabled = Bool(State)
EndProcedure

Procedure.i RadGetAnimations()
  ProcedureReturn AnimEnabled
EndProcedure

Procedure RadSetAnimationTime(Ms)
  AnimTime = Ms
EndProcedure

Procedure RadTimerHandler()
  Protected *g.RadGadget
  Select EventTimer()
    Case #RadTimer_Repeat
      *g = *RepeatGadget
      If *g = 0 : ProcedureReturn : EndIf
      If RepeatFast = #False
        RemoveWindowTimer(RepeatWindow, #RadTimer_Repeat)
        AddWindowTimer(RepeatWindow, #RadTimer_Repeat, 50)
        RepeatFast = #True
      EndIf
      If *g\OnTimer : *g\OnTimer(*g) : EndIf
    Case #RadTimer_Caret
      *g = *CaretGadget
      If *g
        *g\CaretOn = Bool(*g\CaretOn = 0)
        RedrawMain(*g)
      EndIf
    Case #RadTimer_Delay
      If IsWindow(DelayedWindow) : RemoveWindowTimer(DelayedWindow, #RadTimer_Delay) : EndIf
      DelayedWindow = -1
      *g = GetRad(DelayedGadget)
      DelayedGadget = -1
      If *g And DelayedProc : DelayedProc(*g) : EndIf
    Case #RadTimer_Anim
      AnimTick(EventWindow())
    Case #RadTimer_Focus
      If IsWindow(FocusLaterWindow) : RemoveWindowTimer(FocusLaterWindow, #RadTimer_Focus) : EndIf
      FocusLaterApply()
      FocusLaterGadget = -1 : FocusLaterWindow = -1
  EndSelect
EndProcedure

BindEvent(#PB_Event_Timer, @RadTimerHandler())

;--- Filtros de eventos comunes --------------------------------------------------

; Gadgets que solo mandan LeftClick (botones, casillas, opciones, enlaces...)
Procedure.i ClickFilter(*g.RadGadget, Type)
  If Type = #PB_EventType_LeftClick And *g\ClickValid
    ProcedureReturn Type
  EndIf
  ProcedureReturn #RadEventType_Ignored
EndProcedure

; Gadgets que mandan Change (ScrollBar, TrackBar) o Up/Down (Spin).
; El canvas nunca genera estos tipos, así que solo llegan los que envía Radget.
Procedure.i ChangeFilter(*g.RadGadget, Type)
  Select Type
    Case #PB_EventType_Change, #PB_EventType_Up, #PB_EventType_Down
      ProcedureReturn Type
  EndSelect
  ProcedureReturn #RadEventType_Ignored
EndProcedure

; Gadgets de texto (String): Change (enviado por Radget), Focus y LostFocus
Procedure.i EditEventFilter(*g.RadGadget, Type)
  Select Type
    Case #PB_EventType_Change, #PB_EventType_Focus, #PB_EventType_LostFocus
      ProcedureReturn Type
  EndSelect
  ProcedureReturn #RadEventType_Ignored
EndProcedure

; Gadgets que no mandan ningún evento (Text, Frame, ProgressBar)
Procedure.i NoEventFilter(*g.RadGadget, Type)
  ProcedureReturn #RadEventType_Ignored
EndProcedure

;--- Foco y Tab --------------------------------------------------------------------

; Siguiente gadget con foco. En los grupos de Option solo entra en la opción
; seleccionada (o en la primera/última si no hay ninguna), como el estándar.
; ¿Se ve el gadget? (él y todos sus contenedores Radget sin ocultar)
Procedure.i ChainVisible(*g.RadGadget)
  While *g
    If *g\Hidden : ProcedureReturn #False : EndIf
    *g = *g\Parent
  Wend
  ProcedureReturn #True
EndProcedure

Procedure FocusNext(*g.RadGadget, Backward)
  Protected *c.RadGadget, *best.RadGadget = 0, *wrap.RadGadget = 0, Skip
  Protected NewMap GroupSelected.i()

  ForEach Gadgets()
    *c = Gadgets()
    If *c\Type = #RadType_Option And *c\Group And *c\State
      GroupSelected(Str(*c\Group)) = #True
    EndIf
  Next

  ForEach Gadgets()
    *c = Gadgets()
    If *c <> *g And *c\Owner = 0 And *c\RootList = *g\RootList And *c\Focusable And *c\Disabled = #False And ChainVisible(*c)
      Skip = #False
      If *c\Type = #RadType_Option And *c\Group
        If *c\Group = *g\Group
          Skip = #True
        ElseIf *c\State = 0 And FindMapElement(GroupSelected(), Str(*c\Group))
          Skip = #True
        EndIf
      EndIf
      If Skip = #False
        If Backward = #False
          If *c\Order > *g\Order And (*best = 0 Or *c\Order < *best\Order) : *best = *c : EndIf
          If *wrap = 0 Or *c\Order < *wrap\Order : *wrap = *c : EndIf
        Else
          If *c\Order < *g\Order And (*best = 0 Or *c\Order > *best\Order) : *best = *c : EndIf
          If *wrap = 0 Or *c\Order > *wrap\Order : *wrap = *c : EndIf
        EndIf
      EndIf
    EndIf
  Next
  If *best = 0 : *best = *wrap : EndIf
  If *best
    SetActiveGadget(*best\Gadget)
  EndIf
EndProcedure

;--- Tab con atajos de ventana ------------------------------------------------------
; En GTK el canvas no recibe Tab: el sistema la usa antes para pasar al control
; siguiente por su posición en pantalla. Mientras el foco está en un gadget Radget
; se ponen en su ventana atajos de teclado para Tab y Mayús+Tab (llegan antes que
; la navegación del sistema) y Radget elige el gadget siguiente (FocusNext: orden de
; creación, grupos de Option, sin ocultos ni deshabilitados) o se la pasa al gadget
; (TabHook, p. ej. la celda que se edita en un ListIcon). Cuando el foco pasa a un
; gadget nativo se quitan y Tab vuelve a ser la del sistema.

#RadMenu_Tab     = $5AD8
#RadMenu_BackTab = $5AD9

Global TabShortcutWindow.i = -1

; Pone los atajos en Window (-1 = quitarlos)
Procedure TabShortcuts(Window)
  If Window = TabShortcutWindow : ProcedureReturn : EndIf
  If TabShortcutWindow <> -1 And IsWindow(TabShortcutWindow)
    RemoveKeyboardShortcut(TabShortcutWindow, #PB_Shortcut_Tab)
    RemoveKeyboardShortcut(TabShortcutWindow, #PB_Shortcut_Tab | #PB_Shortcut_Shift)
  EndIf
  TabShortcutWindow = -1
  If Window <> -1 And IsWindow(Window)
    AddKeyboardShortcut(Window, #PB_Shortcut_Tab, #RadMenu_Tab)
    AddKeyboardShortcut(Window, #PB_Shortcut_Tab | #PB_Shortcut_Shift, #RadMenu_BackTab)
    TabShortcutWindow = Window
  EndIf
EndProcedure

; ¿Usa Tab el gadget? (navegación de Radget o su propio TabHook)
Procedure.i TabWanted(*g.RadGadget)
  ProcedureReturn Bool(*g And (TabNavigation Or *g\TabHook))
EndProcedure

Procedure RadTabMenu()
  Protected *g.RadGadget, Backward
  Select EventMenu()
    Case #RadMenu_Tab, #RadMenu_BackTab
      If EventWindow() <> TabShortcutWindow : ProcedureReturn : EndIf
      Backward = Bool(EventMenu() = #RadMenu_BackTab)
      *g = GetRad(GetActiveGadget())
      If *g = 0 : TabShortcuts(-1) : ProcedureReturn : EndIf
      If *g\TabHook
        If *g\TabHook(*g, Backward) : ProcedureReturn : EndIf
      EndIf
      If TabNavigation : FocusNext(*g, Backward) : EndIf
  EndSelect
EndProcedure

BindEvent(#PB_Event_Menu, @RadTabMenu())

;--- Comportamiento común de los gadgets que se activan con clic ---------------------
; Hover, pulsado con ratón (solo cuenta si se suelta dentro), Espacio y, si
; ReturnActivates, Intro. Llama a *g\Activate y deja ClickValid preparado para
; ClickFilter. El LeftClick del ratón lo manda el canvas; el del teclado se envía aquí.

Procedure KeyboardActivate(*g.RadGadget)
  If *g\Activate : *g\Activate(*g) : EndIf
  *g\ClickValid = #True
  Redraw(*g)
  PostGadgetEvent(*g, #PB_EventType_LeftClick)
EndProcedure

Procedure ClickableEvent(*g.RadGadget, Type)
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
      If *g\Focusable And *g\Focused = #False
        SetActiveGadget(*g\Gadget)
      EndIf
      Redraw(*g)

    Case #PB_EventType_LeftButtonUp
      Inside = MouseInside(*g)
      *g\ClickValid = Bool(*g\Pressed And Inside)
      If *g\ClickValid And *g\Activate
        *g\Activate(*g)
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
      ElseIf Key = #PB_Shortcut_Return And *g\ReturnActivates
        KeyboardActivate(*g)
      EndIf

    Case #PB_EventType_KeyUp
      Key = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
      If Key = #PB_Shortcut_Space And *g\KeyPressed
        *g\KeyPressed = #False
        KeyboardActivate(*g)
      EndIf
  EndSelect
EndProcedure

;--- Cursor del ratón ------------------------------------------------------------------

; Pone el cursor del canvas de un gadget. En macOS, con el botón pulsado, el sistema
; no aplica la vuelta a #PB_Cursor_Default (los demás cursores sí): el cursor se
; recuerda y CanvasEventHandler lo vuelve a poner al soltar el botón.
Procedure SetRadCursor(*g.RadGadget, Cursor)
  If *g = 0 Or IsGadget(*g\Gadget) = 0 : ProcedureReturn : EndIf
  *g\Cursor    = Cursor
  *g\CursorOwn = #True
  SetGadgetAttribute(*g\Gadget, #PB_Canvas_Cursor, Cursor)
EndProcedure

;--- Despacho de eventos del canvas ------------------------------------------------

; Gadgets que usan la rueda (no la pasan a su ScrollArea)
Procedure.i WheelUser(*g.RadGadget)
  Select *g\Type
    Case #RadType_ListView, #RadType_ListIcon, #RadType_ScrollBar, #RadType_TrackBar, #RadType_Spin, #RadType_ScrollArea, #RadType_ScrollInner
      ProcedureReturn #True
  EndSelect
  ProcedureReturn #False
EndProcedure

; Windows: la rueda llega al gadget que tiene el foco, no al que está bajo el
; ratón (en Linux y macOS, al de debajo). Devuelve el gadget Radget visible de
; la ventana que está bajo el ratón (el de delante: el último creado), o 0.
Global WheelOverride.i

Procedure.i WheelRectHas(*p.RadGadget, mx, my)
  Protected x
  If IsGadget(*p\Gadget) = 0 : ProcedureReturn #False : EndIf
  x = GadgetX(*p\Gadget, #PB_Gadget_WindowCoordinate)
  If mx < x Or mx >= x + GadgetWidth(*p\Gadget) : ProcedureReturn #False : EndIf
  x = GadgetY(*p\Gadget, #PB_Gadget_WindowCoordinate)
  ProcedureReturn Bool(my >= x And my < x + GadgetHeight(*p\Gadget))
EndProcedure

Procedure.i RadGadgetAtMouse(Window)
  Protected *o.RadGadget, *p.RadGadget, *best.RadGadget, mx, my, Ok
  If IsWindow(Window) = 0 : ProcedureReturn 0 : EndIf
  mx = WindowMouseX(Window) : my = WindowMouseY(Window)
  If mx < 0 Or my < 0 : ProcedureReturn 0 : EndIf
  PushMapPosition(Gadgets())
  ForEach Gadgets()
    *o = Gadgets()
    If *o\Window <> Window Or (*best And *o\Order < *best\Order) : Continue : EndIf
    ; visible y dentro de sí mismo y de todos sus contenedores (y su dueño)
    Ok = #True
    *p = *o
    While *p
      If *p\Hidden Or WheelRectHas(*p, mx, my) = #False : Ok = #False : Break : EndIf
      If *p\Owner And *p\Owner\Hidden : Ok = #False : Break : EndIf
      *p = *p\Parent
    Wend
    If Ok : *best = *o : EndIf
  Next
  PopMapPosition(Gadgets())
  ProcedureReturn *best
EndProcedure

Procedure CanvasEventHandler()
  Protected *g.RadGadget = GetRad(EventGadget()), *a.RadGadget
  Protected Type = EventType()
  If WheelOverride : *MouseOverrideG = 0 : WheelOverride = #False : EndIf
  If *g = 0 : ProcedureReturn : EndIf
  If IsRadPosted() : ProcedureReturn : EndIf     ; enviado por el propio Radget
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    ; la rueda la atiende el gadget de debajo del ratón (con su posición)
    If Type = #PB_EventType_MouseWheel And IsWindow(EventWindow())
      *a = RadGadgetAtMouse(EventWindow())
      If *a And *a <> *g
        *g = *a
        *MouseOverrideG = *g : WheelOverride = #True
        MouseOverrideX = WindowMouseX(EventWindow()) - GadgetX(*g\Gadget, #PB_Gadget_WindowCoordinate)
        MouseOverrideY = WindowMouseY(EventWindow()) - GadgetY(*g\Gadget, #PB_Gadget_WindowCoordinate)
      EndIf
      *a = 0
    EndIf
  CompilerEndIf

  If *g\Window <> EventWindow()
    *g\Window = EventWindow()
    LearnWindow(*g\RootList, *g\Window)       ; sus hermanos están en la misma ventana
  EndIf
  *g\Suppressed = #False
  If *g\DoubleAware
    Select Type
      Case #PB_EventType_LeftDoubleClick  : *g\SkipLeftTime = ElapsedMilliseconds()
      Case #PB_EventType_RightDoubleClick : *g\SkipRightTime = ElapsedMilliseconds()
      Case #PB_EventType_LeftClick
        If *g\SkipLeftTime And ElapsedMilliseconds() - *g\SkipLeftTime < 600 : *g\Suppressed = #True : EndIf
        *g\SkipLeftTime = 0
      Case #PB_EventType_RightClick
        If *g\SkipRightTime And ElapsedMilliseconds() - *g\SkipRightTime < 600 : *g\Suppressed = #True : EndIf
        *g\SkipRightTime = 0
    EndSelect
  EndIf
  ; la rueda sobre un gadget que no la usa pasa al ScrollArea que lo contiene
  If Type = #PB_EventType_MouseWheel And WheelUser(*g) = #False
    *a = *g\Parent
    While *a
      If *a\Type = #RadType_ScrollInner Or *a\Type = #RadType_ScrollArea
        If *a\OnEvent And *a <> *g : *a\OnEvent(*a, Type) : ProcedureReturn : EndIf
        Break
      EndIf
      *a = *a\Parent
    Wend
  EndIf
  If *g\Disabled : ProcedureReturn : EndIf
  If *g\EventHook
    If *g\EventHook(*g, Type) : ProcedureReturn : EndIf
  EndIf

  Select Type
    Case #PB_EventType_Focus
      *g\Focused = #True
      If TabWanted(*g) : TabShortcuts(*g\Window) : EndIf
      RedrawMain(*g)
    Case #PB_EventType_LostFocus
      *g\Focused = #False
      *g\KeyPressed = #False
      If *RepeatGadget = *g : StopRepeat() : EndIf
      If *CaretGadget = *g : StopCaret() : EndIf
      ; el foco ha pasado a un gadget nativo (o a ninguno): Tab vuelve a ser del sistema
      If TabWanted(GetRad(GetActiveGadget())) = #False : TabShortcuts(-1) : EndIf
      RedrawMain(*g)
    Case #PB_EventType_KeyDown
      If TabNavigation And GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key) = #PB_Shortcut_Tab
        FocusNext(*g, Bool(GetGadgetAttribute(*g\Gadget, #PB_Canvas_Modifiers) & #PB_Canvas_Shift))
        ProcedureReturn
      EndIf
  EndSelect

  If *g\OnEvent
    *g\OnEvent(*g, Type)
  EndIf

  ; al soltar, volver a poner el cursor (ver SetRadCursor). Se busca de nuevo el
  ; gadget por si el evento lo ha liberado.
  If Type = #PB_EventType_LeftButtonUp
    *g = GetRad(EventGadget())
    If *g And *g\CursorOwn And IsGadget(*g\Gadget)
      SetGadgetAttribute(*g\Gadget, #PB_Canvas_Cursor, *g\Cursor)
    EndIf
  EndIf
EndProcedure

;--- Creación y liberación -----------------------------------------------------------

; Libera la estructura interna y las partes (no el canvas principal)
Procedure ReleaseRad(*g.RadGadget)
  Protected *p.RadGadget, *n.RadGadget, PartGadget
  Protected NewList Children.i()
  If *g = 0 : ProcedureReturn : EndIf
  If *RepeatGadget = *g : StopRepeat() : EndIf
  If *CaretGadget = *g : StopCaret() : EndIf
  AnimStop(*g)
  If FindMapElement(PendingRedraw(), Str(*g\Gadget)) : DeleteMapElement(PendingRedraw()) : EndIf
  If *g\OnFree : *g\OnFree(*g) : EndIf
  If *g\Icon\TintImg And IsImage(*g\Icon\TintImg) : FreeImage(*g\Icon\TintImg) : EndIf
  ; gadgets Radget que contiene (sus canvas los libera el sistema con el contenedor).
  ; Las partes de otros gadgets las libera su dueño.
  ForEach Gadgets()
    If Gadgets() <> *g
      *n = Gadgets()
      If *n\Parent = *g And *n\Owner = 0 : AddElement(Children()) : Children() = *n : EndIf
    EndIf
  Next
  ForEach Children()
    ReleaseRad(Children())
  Next
  ForEach OpenLists()
    If OpenLists()\G = *g : OpenLists()\G = 0 : EndIf
  Next
  *p = *g\NextPart
  While *p
    *n = *p\NextPart
    If FindMapElement(Parts(), Str(*p\Gadget)) : DeleteMapElement(Parts()) : EndIf
    If GetRad(*p\Gadget) = *p
      ; parte que es un gadget Radget completo (p. ej. el ScrollBar de una lista)
      *p\NextPart = 0
      PartGadget = *p\Gadget
      ReleaseRad(*p)
      If IsGadget(PartGadget) : FreeGadget(PartGadget) : EndIf
    Else
      If IsGadget(*p\Gadget) : FreeGadget(*p\Gadget) : EndIf
      FreeStructure(*p)
    EndIf
    *p = *n
  Wend
  *g\NextPart = 0
  If IsGadget(*g\Gadget)
    UnbindGadgetEvent(*g\Gadget, @CanvasEventHandler())
  EndIf
  If FindMapElement(Gadgets(), Str(*g\Gadget))
    DeleteMapElement(Gadgets())
  EndIf
  FreeStructure(*g)
EndProcedure

; Contenedor Radget cuya lista de gadgets está abierta ahora (0 = ninguno)
Procedure.i CurrentContainer()
  Protected Current = UseGadgetList(0)
  If LastElement(OpenLists())
    Repeat
      If OpenLists()\List = Current : ProcedureReturn OpenLists()\G : EndIf
    Until PreviousElement(OpenLists()) = 0
  EndIf
  ProcedureReturn 0
EndProcedure

; Apunta en la pila una lista recién abierta (*c = 0: contenedor no Radget)
Procedure PushOpenList(*c.RadGadget)
  LastElement(OpenLists())
  AddElement(OpenLists())
  OpenLists()\List = UseGadgetList(0)
  OpenLists()\G    = *c
EndProcedure

; Quita de la pila la última lista abierta de la ventana actual
Procedure PopOpenList()
  Protected Current = UseGadgetList(0)
  If LastElement(OpenLists())
    Repeat
      If OpenLists()\List = Current : DeleteElement(OpenLists()) : ProcedureReturn : EndIf
    Until PreviousElement(OpenLists()) = 0
  EndIf
EndProcedure

; Windows: el primer gadget creado queda delante de sus hermanos y un canvas
; pinta encima de los que se le solapan. Allí cada gadget Radget se sube al
; frente al crearlo (y cada parte al unirla a su dueño), así queda delante el
; último creado, como en Linux y macOS (también sobre una OpenWindowedScreen
; creada antes), y todos los canvas recortan a sus hermanos (WS_CLIPSIBLINGS).
; En Linux y macOS no hace nada.
; Única excepción a "sin APIs" en Windows (decisión del 04/12/2026).
Procedure WinClipSiblings(Gadget)
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    Protected hWnd = GadgetID(Gadget)
    SetWindowLongPtr_(hWnd, #GWL_STYLE, GetWindowLongPtr_(hWnd, #GWL_STYLE) | #WS_CLIPSIBLINGS)
  CompilerEndIf
EndProcedure

Procedure WinRaiseGadget(Gadget)
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    SetWindowPos_(GadgetID(Gadget), #HWND_TOP, 0, 0, 0, 0, #SWP_NOMOVE | #SWP_NOSIZE | #SWP_NOACTIVATE)
  CompilerEndIf
EndProcedure

; Un gadget (Radget o nativo) al frente, y sus partes encima de él
Procedure WinRaiseWithParts(Gadget)
  CompilerIf #PB_Compiler_OS = #PB_OS_Windows
    Protected *p.RadGadget
    If IsGadget(Gadget) = 0 : ProcedureReturn : EndIf
    WinRaiseGadget(Gadget)
    PushMapPosition(Gadgets())
    *p = GetRad(Gadget)
    PopMapPosition(Gadgets())
    If *p : *p = *p\NextPart : EndIf
    While *p
      If IsGadget(*p\Gadget) : WinRaiseGadget(*p\Gadget) : EndIf
      *p = *p\NextPart
    Wend
  CompilerEndIf
EndProcedure

; Relleno de un canvas recién creado con el color que quedará detrás del gadget
Procedure PrefillCanvas(*g.RadGadget)
  Protected Color = ParentBack(*g) & $FFFFFF
  If StartDrawing(CanvasOutput(*g\Gadget))
    Box(0, 0, OutputWidth(), OutputHeight(), Color)
    StopDrawing()
  EndIf
EndProcedure

; Crea el canvas y registra el gadget. *g debe venir de AllocateStructure().
; Keyboard = #False para gadgets que no reciben foco (Text, Frame...).
; Devuelve lo mismo que el comando estándar (número con #PB_Any, distinto de 0 si no).
Procedure.i CreateRad(*g.RadGadget, Gadget, x, y, Width, Height, CanvasFlags = 0, Keyboard = #True)
  Protected Result, Number, *old.RadGadget, ParentList

  If Gadget <> #PB_Any
    *old = GetRad(Gadget)
    If *old : ReleaseRad(*old) : EndIf
  EndIf

  If Keyboard : CanvasFlags = CanvasFlags | #PB_Canvas_Keyboard : EndIf
  ParentList = UseGadgetList(0)
  Result = CanvasGadget(Gadget, x, y, Width, Height, CanvasFlags)
  If Result = 0
    FreeStructure(*g)
    ProcedureReturn 0
  EndIf
  If Gadget = #PB_Any : Number = Result : Else : Number = Gadget : EndIf
  WinClipSiblings(Number)
  WinRaiseGadget(Number)             ; Windows: el último creado delante, como en Linux y macOS

  OrderCounter + 1
  *g\Gadget     = Number
  *g\Window     = -1
  *g\GadgetList = ParentList
  *g\RootList   = ParentList
  *g\Parent     = CurrentContainer()
  If *g\Parent
    *g\RootList = *g\Parent\RootList
    If *g\Parent\Disabled : *g\Disabled = #True : DisableGadget(Number, #True) : EndIf
  EndIf
  If CanvasFlags & #PB_Canvas_Container
    *g\IsContainer = #True
    PushOpenList(*g)                         ; el canvas contenedor ya ha abierto su lista
  EndIf
  If FindMapElement(KnownLists(), Str(*g\RootList))   ; ventana ya conocida
    If IsWindow(KnownLists()) : *g\Window = KnownLists() : EndIf
  EndIf
  *g\Order      = OrderCounter
  *g\FrontColor = -1
  *g\BackColor  = -1
  *g\Scale      = DpiScale()
  *g\Width      = GadgetWidth(Number)        ; antes del primer dibujado (aplazado)
  *g\Height     = GadgetHeight(Number)
  If Keyboard = #False : *g\Focusable = #False : EndIf

  Gadgets(Str(Number)) = *g
  BindGadgetEvent(Number, @CanvasEventHandler())

  LastCreatedType  = *g\Type
  LastCreatedList  = *g\GadgetList
  *LastCreatedParent = *g\Parent
  LastCreatedGroup = 0

  ; el canvas nace blanco y su primer dibujado se aplaza: se rellena ya con el
  ; fondo que tendrá detrás (sin destello en el tema oscuro). No hace falta en
  ; una ventana de RadOpenWindow que aún no se ve.
  If *g\Window = -1 Or FindMapElement(PendingShow(), Str(*g\Window)) = 0
    PrefillCanvas(*g)
  EndIf

  ; primer dibujado aplazado: lo que el programa configure justo después
  ; (texto, estado, estilo, icono...) se dibuja todo de una vez
  RedrawLater(*g)
  ProcedureReturn Result
EndProcedure

; Crea una parte adicional (canvas sin teclado) de un gadget compuesto y la
; añade al final de su lista de partes. *p debe venir de AllocateStructure().
Procedure.i CreatePart(*owner.RadGadget, *p.RadGadget, Draw)
  Protected *last.RadGadget
  *p\Gadget = CanvasGadget(#PB_Any, 0, 0, 1, 1)
  If *p\Gadget = 0
    FreeStructure(*p)
    ProcedureReturn 0
  EndIf
  WinClipSiblings(*p\Gadget)
  WinRaiseGadget(*p\Gadget)
  *p\Type       = #RadType_FramePart
  *p\Owner      = *owner
  *p\Window     = -1
  *p\FrontColor = -1
  *p\BackColor  = -1
  *p\Scale      = DpiScale()
  *p\Draw       = Draw
  *last = *owner
  While *last\NextPart
    *last = *last\NextPart
  Wend
  *last\NextPart = *p
  Parts(Str(*p\Gadget)) = *p
  ProcedureReturn *p
EndProcedure

; Saca una parte de la lista de su dueño (sin liberarla)
Procedure DetachPart(*owner.RadGadget, *p.RadGadget)
  Protected *c.RadGadget = *owner
  While *c And *c\NextPart <> *p
    *c = *c\NextPart
  Wend
  If *c : *c\NextPart = *p\NextPart : EndIf
  *p\NextPart = 0
  *p\Owner = 0
  If FindMapElement(Parts(), Str(*p\Gadget)) : DeleteMapElement(Parts()) : EndIf
EndProcedure

; Convierte un gadget Radget ya creado (p. ej. un RadScrollBarGadget) en parte
; de otro: se dibuja, oculta, deshabilita y libera con él, usa su tema y sus
; eventos no llegan al programa.
Procedure AttachPart(*owner.RadGadget, *p.RadGadget)
  Protected *last.RadGadget = *owner
  If *p = 0 : ProcedureReturn : EndIf
  *p\Owner = *owner
  While *last\NextPart
    *last = *last\NextPart
  Wend
  *last\NextPart = *p
  Parts(Str(*p\Gadget)) = *p
  WinRaiseGadget(*p\Gadget)          ; Windows: encima de su dueño
EndProcedure

;--- API pública: eventos ------------------------------------------------------------

; Sustituto de EventType(). Para gadgets Radget devuelve el tipo de evento que
; daría el gadget estándar, o #RadEventType_Ignored si el estándar no lo mandaría.
; Para el resto de gadgets devuelve EventType() sin cambios.
Procedure.i RadEventType()
  Protected Type = EventType()
  Protected *g.RadGadget
  If EventFilter
    If FindMapElement(Parts(), Str(EventGadget()))
      ProcedureReturn #RadEventType_Ignored     ; partes de gadgets compuestos
    EndIf
    *g = GetRad(EventGadget())
    If *g And *g\Suppressed And IsRadPosted() = #False
      ProcedureReturn #RadEventType_Ignored     ; clic que sigue a un doble clic
    EndIf
    If *g And *g\Filter
      ProcedureReturn *g\Filter(*g, Type)
    EndIf
  EndIf
  ProcedureReturn Type
EndProcedure

; #False -> RadEventType() devuelve siempre los eventos del canvas sin filtrar
Procedure RadSetEventFilter(State)
  EventFilter = Bool(State)
EndProcedure

;--- API pública: funciones genéricas ------------------------------------------------

Procedure.i RadIsRadget(Gadget)
  ProcedureReturn Bool(GetRad(Gadget) <> 0)
EndProcedure

Procedure RadRefreshGadget(Gadget)
  Redraw(GetRad(Gadget))
EndProcedure

Procedure RadSetGadgetText(Gadget, Text$)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    *g\Text$ = Text$
    If *g\SetText : *g\SetText(*g, Text$) : EndIf
    RedrawLater(*g)
  Else
    SetGadgetText(Gadget, Text$)
  EndIf
EndProcedure

Procedure.s RadGetGadgetText(Gadget)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\GetText : ProcedureReturn *g\GetText(*g) : EndIf
    ProcedureReturn *g\Text$
  EndIf
  ProcedureReturn GetGadgetText(Gadget)
EndProcedure

;--- API pública: elementos (listas) -------------------------------------------------

Procedure.i RadAddGadgetItem(Gadget, Position, Text$, ImageID = 0, Flags = 0)
  Protected *g.RadGadget = GetRad(Gadget), Result
  If *g
    If *g\AddItem
      Result = *g\AddItem(*g, Position, Text$, ImageID, Flags)
      RedrawLater(*g)
    EndIf
    ProcedureReturn Result
  EndIf
  ProcedureReturn AddGadgetItem(Gadget, Position, Text$, ImageID, Flags)
EndProcedure

Procedure RadRemoveGadgetItem(Gadget, Item)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\RemoveItem : *g\RemoveItem(*g, Item) : RedrawLater(*g) : EndIf
  Else
    RemoveGadgetItem(Gadget, Item)
  EndIf
EndProcedure

Procedure RadClearGadgetItems(Gadget)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\ClearItems : *g\ClearItems(*g) : RedrawLater(*g) : EndIf
  Else
    ClearGadgetItems(Gadget)
  EndIf
EndProcedure

Procedure.i RadCountGadgetItems(Gadget)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\CountItems : ProcedureReturn *g\CountItems(*g) : EndIf
    ProcedureReturn 0
  EndIf
  ProcedureReturn CountGadgetItems(Gadget)
EndProcedure

Procedure RadSetGadgetItemText(Gadget, Item, Text$, Column = 0)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\SetItemText : *g\SetItemText(*g, Item, Text$, Column) : RedrawLater(*g) : EndIf
  Else
    SetGadgetItemText(Gadget, Item, Text$, Column)
  EndIf
EndProcedure

Procedure.s RadGetGadgetItemText(Gadget, Item, Column = 0)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\GetItemText : ProcedureReturn *g\GetItemText(*g, Item, Column) : EndIf
    ProcedureReturn ""
  EndIf
  ProcedureReturn GetGadgetItemText(Gadget, Item, Column)
EndProcedure

Procedure RadSetGadgetItemState(Gadget, Item, State)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\SetItemState : *g\SetItemState(*g, Item, State) : RedrawLater(*g) : EndIf
  Else
    SetGadgetItemState(Gadget, Item, State)
  EndIf
EndProcedure

Procedure.i RadGetGadgetItemState(Gadget, Item)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\GetItemState : ProcedureReturn *g\GetItemState(*g, Item) : EndIf
    ProcedureReturn 0
  EndIf
  ProcedureReturn GetGadgetItemState(Gadget, Item)
EndProcedure

Procedure RadSetGadgetItemData(Gadget, Item, Value)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\SetItemData : *g\SetItemData(*g, Item, Value) : EndIf
  Else
    SetGadgetItemData(Gadget, Item, Value)
  EndIf
EndProcedure

Procedure RadSetGadgetItemAttribute(Gadget, Item, Attribute, Value, Column = 0)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\SetItemAttribute : *g\SetItemAttribute(*g, Item, Attribute, Value, Column) : RedrawLater(*g) : EndIf
  Else
    SetGadgetItemAttribute(Gadget, Item, Attribute, Value, Column)
  EndIf
EndProcedure

Procedure.i RadGetGadgetItemAttribute(Gadget, Item, Attribute, Column = 0)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\GetItemAttribute : ProcedureReturn *g\GetItemAttribute(*g, Item, Attribute, Column) : EndIf
    ProcedureReturn 0
  EndIf
  ProcedureReturn GetGadgetItemAttribute(Gadget, Item, Attribute, Column)
EndProcedure

Procedure.i RadAddGadgetColumn(Gadget, Position, Title$, Width)
  Protected *g.RadGadget = GetRad(Gadget), Result
  If *g
    If *g\AddColumn : Result = *g\AddColumn(*g, Position, Title$, Width) : RedrawLater(*g) : EndIf
    ProcedureReturn Result
  EndIf
  ProcedureReturn AddGadgetColumn(Gadget, Position, Title$, Width)
EndProcedure

Procedure RadRemoveGadgetColumn(Gadget, Column)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\RemoveColumn : *g\RemoveColumn(*g, Column) : RedrawLater(*g) : EndIf
  Else
    RemoveGadgetColumn(Gadget, Column)
  EndIf
EndProcedure

Procedure.i RadGetGadgetItemData(Gadget, Item)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\GetItemData : ProcedureReturn *g\GetItemData(*g, Item) : EndIf
    ProcedureReturn 0
  EndIf
  ProcedureReturn GetGadgetItemData(Gadget, Item)
EndProcedure

; Como SetGadgetItemImage() (Panel, ListView, ListIcon)
Procedure RadSetGadgetItemImage(Gadget, Item, ImageID)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\SetItemImage : *g\SetItemImage(*g, Item, ImageID) : RedrawLater(*g) : EndIf
  Else
    SetGadgetItemImage(Gadget, Item, ImageID)
  EndIf
EndProcedure

; Como SetGadgetItemColor(): #PB_Gadget_FrontColor / #PB_Gadget_BackColor de un
; elemento (#PB_Default vuelve al del tema)
Procedure RadSetGadgetItemColor(Gadget, Item, ColorType, Color, Column = 0)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\SetItemColor
      If Color <> #PB_Default : Color = ToRGBA(Color) : EndIf
      *g\SetItemColor(*g, Item, ColorType, Color, Column)
      RedrawLater(*g)
    EndIf
  Else
    SetGadgetItemColor(Gadget, Item, ColorType, Color, Column)
  EndIf
EndProcedure

Procedure.i RadGetGadgetItemColor(Gadget, Item, ColorType, Column = 0)
  Protected *g.RadGadget = GetRad(Gadget), Color = -1
  If *g
    If *g\GetItemColor : Color = *g\GetItemColor(*g, Item, ColorType, Column) : EndIf
    If Color <> -1 : Color = Color & $FFFFFF : EndIf
    ProcedureReturn Color
  EndIf
  ProcedureReturn GetGadgetItemColor(Gadget, Item, ColorType, Column)
EndProcedure

; Color de un elemento ligado al tema: ThemeColor = #RadColor_* (se resuelve al
; dibujar, así que cambia con el tema); #PB_Default lo quita. Sustituye a un
; color fijo puesto con RadSetGadgetItemColor, y al revés.
; ListView, ListIcon (toda la fila), Tree y ComboBox. Solo gadgets Radget.
Procedure RadSetGadgetItemThemeColor(Gadget, Item, ColorType, ThemeColor, Column = 0)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g And *g\SetItemColor And (ColorType = #PB_Gadget_FrontColor Or ColorType = #PB_Gadget_BackColor)
    If ThemeColor < 0 Or ThemeColor >= #RadColor_Count
      *g\SetItemColor(*g, Item, ColorType, -1, Column)           ; quitar
    Else
      *g\SetItemColor(*g, Item, ColorType | #RadItemColor_Theme, ThemeColor, Column)
    EndIf
    RedrawLater(*g)
  EndIf
EndProcedure

; #RadColor_* ligado al elemento, o -1 si no tiene (o tiene un color fijo)
Procedure.i RadGetGadgetItemThemeColor(Gadget, Item, ColorType, Column = 0)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g And *g\GetItemColor And (ColorType = #PB_Gadget_FrontColor Or ColorType = #PB_Gadget_BackColor)
    ProcedureReturn *g\GetItemColor(*g, Item, ColorType | #RadItemColor_Theme, Column)
  EndIf
  ProcedureReturn -1
EndProcedure

Procedure RadSetGadgetState(Gadget, State)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\SetState
      *g\SetState(*g, State)
    Else
      *g\State = State
    EndIf
    RedrawLater(*g)
  Else
    SetGadgetState(Gadget, State)
  EndIf
EndProcedure

Procedure.i RadGetGadgetState(Gadget)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\GetState
      ProcedureReturn *g\GetState(*g)
    EndIf
    ProcedureReturn *g\State
  EndIf
  ProcedureReturn GetGadgetState(Gadget)
EndProcedure

Procedure RadSetGadgetAttribute(Gadget, Attribute, Value)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\SetAttribute
      *g\SetAttribute(*g, Attribute, Value)
      RedrawLater(*g)
    EndIf
  Else
    SetGadgetAttribute(Gadget, Attribute, Value)
  EndIf
EndProcedure

Procedure.i RadGetGadgetAttribute(Gadget, Attribute)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\GetAttribute
      ProcedureReturn *g\GetAttribute(*g, Attribute)
    EndIf
    ProcedureReturn 0
  EndIf
  ProcedureReturn GetGadgetAttribute(Gadget, Attribute)
EndProcedure

; Recalcula el estado deshabilitado efectivo (propio o de algún contenedor)
; del gadget, de sus partes y de los gadgets que contiene
Procedure UpdateDisabled(*g.RadGadget)
  Protected *p.RadGadget, State, *c.RadGadget
  Protected NewList Children.i()
  State = *g\OwnDisabled
  If *g\Parent And *g\Parent\Disabled : State = #True : EndIf
  If #True
    *g\Disabled = State
    If IsGadget(*g\Gadget) : DisableGadget(*g\Gadget, State) : EndIf
    If State
      If *RepeatGadget = *g : StopRepeat() : EndIf
      If *CaretGadget = *g : StopCaret() : EndIf
      *g\Hover = #False : *g\Pressed = #False : *g\KeyPressed = #False
    EndIf
    *p = *g\NextPart
    While *p
      If IsGadget(*p\Gadget) : DisableGadget(*p\Gadget, State) : EndIf
      *p\Disabled = State
      *p = *p\NextPart
    Wend
    Redraw(*g)
  EndIf
  ForEach Gadgets()
    *c = Gadgets()
    ; los que contiene él o alguna de sus partes contenedoras (pestañas de un Panel)
    If *c\Owner = 0 And *c\Parent And (*c\Parent = *g Or *c\Parent\Owner = *g)
      AddElement(Children()) : Children() = *c
    EndIf
  Next
  ForEach Children()
    UpdateDisabled(Children())
  Next
EndProcedure

Procedure RadDisableGadget(Gadget, State)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    *g\OwnDisabled = Bool(State)
    UpdateDisabled(*g)
  Else
    DisableGadget(Gadget, State)
  EndIf
EndProcedure

Procedure RadHideGadget(Gadget, State)
  Protected *g.RadGadget = GetRad(Gadget), *p.RadGadget
  HideGadget(Gadget, State)
  If *g
    *g\Hidden = Bool(State)
    *p = *g\NextPart
    While *p
      HideGadget(*p\Gadget, State)
      *p\Hidden = *g\Hidden
      *p = *p\NextPart
    Wend
    Redraw(*g)                                 ; Layout decide qué partes se ven
  EndIf
EndProcedure

Global AnchorApplying.i             ; recolocando por anclajes (no volver a tomar distancias)

Procedure RadResizeGadget(Gadget, x, y, Width, Height)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g And *g\Resize
    *g\Resize(*g, x, y, Width, Height)
  Else
    ResizeGadget(Gadget, x, y, Width, Height)
  EndIf
  Redraw(*g)
  If *g
    ; movido por el programa: nuevas distancias a los bordes
    If *g\AnchorMode And AnchorApplying = #False : AnchorCapture(*g) : EndIf
    AnchorChildren(*g)
  EndIf
EndProcedure

;--- Anclajes ------------------------------------------------------------------------
; Un gadget anclado guarda sus distancias a los bordes de su padre (la ventana o
; el contenedor Radget que lo contiene) y Radget lo recoloca cuando el padre cambia
; de tamaño: la ventana (evento #PB_Event_SizeWindow, enganchado con BindEvent) o
; un contenedor (RadResizeGadget, o el propio gadget compuesto: Panel, ScrollArea,
; Splitter). En cada eje: un borde = se mueve con él; los dos = se estira;
; centrado = conserva su centro relativo; ninguno = queda fijo (como izquierda/arriba).
; Los gadgets nativos de PureBasic no se anclan.

; Posición y tamaño lógicos (los gadgets compuestos pueden ocupar más que su canvas)
Procedure GadgetRect(*g.RadGadget, *r.RadRect)
  If *g\GetRect
    *g\GetRect(*g, *r)
  ElseIf IsGadget(*g\Gadget)
    *r\x = GadgetX(*g\Gadget) : *r\y = GadgetY(*g\Gadget)
    *r\w = GadgetWidth(*g\Gadget) : *r\h = GadgetHeight(*g\Gadget)
  EndIf
EndProcedure

; Lista de gadgets de una ventana. Solo se consulta sin ningún contenedor Radget
; abierto: UseGadgetList(WindowID) cambia la lista actual y, en GTK, al restaurarla
; se perdería la del contenedor.
Procedure.i ListOfWindow(Window)
  Protected Old, List
  If IsWindow(Window) = 0 Or CurrentContainer() : ProcedureReturn 0 : EndIf
  Old  = UseGadgetList(WindowID(Window))
  List = UseGadgetList(0)
  If Old : UseGadgetList(Old) : EndIf
  If List : KnownLists(Str(List)) = Window : EndIf
  ProcedureReturn List
EndProcedure

; Ventana de un gadget sin contenedor Radget, aunque aún no haya recibido eventos
Procedure.i AnchorWindowOf(*g.RadGadget)
  Protected w, i
  If FindWindowOf(*g) <> -1 : ProcedureReturn *g\Window : EndIf
  If FindMapElement(KnownLists(), Str(*g\GadgetList)) And IsWindow(KnownLists())
    *g\Window = KnownLists() : ProcedureReturn *g\Window
  EndIf
  w = GetActiveWindow()
  If w <> -1 And IsWindow(w) And ListOfWindow(w) = *g\GadgetList
    *g\Window = w : ProcedureReturn w
  EndIf
  For i = 0 To 1023                           ; ventanas con número fijo
    If IsWindow(i) And ListOfWindow(i) = *g\GadgetList
      *g\Window = i : ProcedureReturn i
    EndIf
  Next
  ProcedureReturn -1
EndProcedure

; Tamaño interior del padre; #False si aún no se conoce
Procedure.i AnchorParentSize(*g.RadGadget, *w.Integer, *h.Integer)
  If *g\Parent
    If IsGadget(*g\Parent\Gadget) = 0 : ProcedureReturn #False : EndIf
    *w\i = GadgetWidth(*g\Parent\Gadget) : *h\i = GadgetHeight(*g\Parent\Gadget)
    ProcedureReturn #True
  EndIf
  If *g\Window = -1 Or IsWindow(*g\Window) = 0 : ProcedureReturn #False : EndIf
  *w\i = WindowWidth(*g\Window) : *h\i = WindowHeight(*g\Window)
  ProcedureReturn #True
EndProcedure

; Toma las distancias actuales a los bordes del padre
Procedure AnchorCapture(*g.RadGadget)
  Protected r.RadRect, pw, ph
  If *g\Parent = 0 And *g\Window = -1 : AnchorWindowOf(*g) : EndIf
  If AnchorParentSize(*g, @pw, @ph) = #False
    *g\AnchorPending = #True
    ProcedureReturn
  EndIf
  GadgetRect(*g, @r)
  *g\AnchorL = r\x
  *g\AnchorT = r\y
  *g\AnchorR = pw - (r\x + r\w)
  *g\AnchorB = ph - (r\y + r\h)
  If pw > 0 : *g\AnchorCX = (r\x + r\w / 2.0) / pw : EndIf
  If ph > 0 : *g\AnchorCY = (r\y + r\h / 2.0) / ph : EndIf
  *g\AnchorPending = #False
EndProcedure

; Recoloca el gadget según sus anclajes y el tamaño actual del padre
Procedure AnchorApply(*g.RadGadget)
  Protected r.RadRect, pw, ph, x, y, w, h, a = *g\AnchorMode, Old = AnchorApplying
  If a = 0 Or *g\AnchorPending : ProcedureReturn : EndIf
  If AnchorParentSize(*g, @pw, @ph) = #False : ProcedureReturn : EndIf
  GadgetRect(*g, @r)
  x = r\x : y = r\y : w = r\w : h = r\h
  If (a & #RadAnchor_Left) And (a & #RadAnchor_Right)
    x = *g\AnchorL : w = MaxI(pw - *g\AnchorL - *g\AnchorR, 1)
  ElseIf a & #RadAnchor_Right
    x = pw - *g\AnchorR - w
  ElseIf a & #RadAnchor_HCenter
    x = Round(*g\AnchorCX * pw - w / 2.0, #PB_Round_Nearest)
  EndIf
  If (a & #RadAnchor_Top) And (a & #RadAnchor_Bottom)
    y = *g\AnchorT : h = MaxI(ph - *g\AnchorT - *g\AnchorB, 1)
  ElseIf a & #RadAnchor_Bottom
    y = ph - *g\AnchorB - h
  ElseIf a & #RadAnchor_VCenter
    y = Round(*g\AnchorCY * ph - h / 2.0, #PB_Round_Nearest)
  EndIf
  If x <> r\x Or y <> r\y Or w <> r\w Or h <> r\h
    AnchorApplying = #True
    RadResizeGadget(*g\Gadget, x, y, w, h)        ; recoloca también sus hijos
    AnchorApplying = Old
  EndIf
EndProcedure

; Recoloca los gadgets anclados dentro de un contenedor (o parte contenedora)
Procedure AnchorChildren(*c.RadGadget)
  Protected *o.RadGadget
  Protected NewList Work.i()
  If AnchorCount = 0 Or *c = 0 : ProcedureReturn : EndIf
  PushMapPosition(Gadgets())
  ForEach Gadgets()
    *o = Gadgets()
    If *o\AnchorMode And *o\Parent = *c And *o <> *c : AddElement(Work()) : Work() = *o : EndIf
  Next
  PopMapPosition(Gadgets())
  ForEach Work()
    AnchorApply(Work())
  Next
EndProcedure

; La ventana ha cambiado de tamaño: recolocar sus gadgets anclados de primer nivel
Procedure RadAnchorWindowSized()
  Protected w = EventWindow(), *o.RadGadget, List
  Protected NewList Work.i()
  If AnchorCount = 0 Or IsWindow(w) = 0 : ProcedureReturn : EndIf
  List = ListOfWindow(w)
  If List : LearnWindow(List, w) : EndIf          ; también toma las distancias pendientes
  PushMapPosition(Gadgets())
  ForEach Gadgets()
    *o = Gadgets()
    If *o\AnchorMode And *o\Parent = 0 And *o\Owner = 0 And *o\Window = w : AddElement(Work()) : Work() = *o : EndIf
  Next
  PopMapPosition(Gadgets())
  ForEach Work()
    AnchorApply(Work())
  Next
EndProcedure

BindEvent(#PB_Event_SizeWindow, @RadAnchorWindowSized())

; Anclajes de un gadget Radget (#RadAnchor_* combinados; 0 = quitar). Las
; distancias se toman ahora, con la posición actual; RadResizeGadget las vuelve
; a tomar.
Procedure RadSetGadgetAnchor(Gadget, Anchor)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g = 0 : ProcedureReturn : EndIf
  If *g\AnchorMode = 0 And Anchor : AnchorCount + 1 : EndIf
  If *g\AnchorMode And Anchor = 0 : AnchorCount - 1 : EndIf
  *g\AnchorMode = Anchor
  *g\AnchorPending = #False
  If Anchor : AnchorCapture(*g) : EndIf
EndProcedure

Procedure.i RadGetGadgetAnchor(Gadget)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g : ProcedureReturn *g\AnchorMode : EndIf
  ProcedureReturn 0
EndProcedure

; Como SetGadgetFont(): FontID = #PB_Default vuelve a la fuente del tema
Procedure RadSetGadgetFont(Gadget, FontID)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If FontID = #PB_Default : FontID = 0 : EndIf
    *g\FontID = FontID
    RedrawLater(*g)
  Else
    SetGadgetFont(Gadget, FontID)
  EndIf
EndProcedure

Procedure.i RadGetGadgetFont(Gadget)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If *g\FontID : ProcedureReturn *g\FontID : EndIf
    ProcedureReturn ThemeFontID(ThemeOf(*g))
  EndIf
  ProcedureReturn GetGadgetFont(Gadget)
EndProcedure

; #PB_Gadget_FrontColor -> texto (o barra), #PB_Gadget_BackColor -> fondo/relleno.
; Color = #PB_Default vuelve al color del tema.
Procedure RadSetGadgetColor(Gadget, ColorType, Color)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    If Color <> #PB_Default : Color = ToRGBA(Color) : EndIf
    Select ColorType
      Case #PB_Gadget_FrontColor : *g\FrontColor = Color
      Case #PB_Gadget_BackColor  : *g\BackColor  = Color
    EndSelect
    If *g\IsContainer Or *g\NextPart
      RefreshAll()                      ; el fondo pasa a lo que lleva dentro
    Else
      RedrawLater(*g)
    EndIf
  Else
    SetGadgetColor(Gadget, ColorType, Color)
  EndIf
EndProcedure

Procedure.i RadGetGadgetColor(Gadget, ColorType)
  Protected *g.RadGadget = GetRad(Gadget), Color = -1
  If *g
    Select ColorType
      Case #PB_Gadget_FrontColor : Color = *g\FrontColor
      Case #PB_Gadget_BackColor  : Color = *g\BackColor
    EndSelect
    If Color <> -1 : Color = Color & $FFFFFF : EndIf
    ProcedureReturn Color
  EndIf
  ProcedureReturn GetGadgetColor(Gadget, ColorType)
EndProcedure

; Como OpenGadgetList(): en los contenedores Radget abre la lista correcta
; (la pestaña Item de un Panel, el área interior de un ScrollArea...)
Procedure.i RadOpenGadgetList(Gadget, Item = -1)
  Protected *g.RadGadget = GetRad(Gadget), Target = Gadget, Result, *c.RadGadget
  If *g
    If *g\OpenList
      Target = *g\OpenList(*g, Item)
      If Target = -1 : ProcedureReturn 0 : EndIf
    ElseIf *g\IsContainer = #False
      ProcedureReturn 0
    EndIf
    Result = OpenGadgetList(Target)
    If Result : PushOpenList(GetRad(Target)) : EndIf
    ProcedureReturn Result
  EndIf
  ; contenedor nativo: lo de dentro sigue perteneciendo al contenedor Radget actual
  *c = CurrentContainer()
  If Item = -1
    Result = OpenGadgetList(Gadget)
  Else
    Result = OpenGadgetList(Gadget, Item)
  EndIf
  If Result : PushOpenList(*c) : EndIf
  ProcedureReturn Result
EndProcedure

; Como CloseGadgetList(). Necesario para cerrar los contenedores Radget
; (con RadgetMacros.pbi, CloseGadgetList() ya lo llama).
Procedure RadCloseGadgetList()
  PopOpenList()
  CloseGadgetList()
EndProcedure

Procedure RadFreeGadget(Gadget)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g : ReleaseRad(*g) : EndIf
  If IsGadget(Gadget) : FreeGadget(Gadget) : EndIf
EndProcedure

; Líneas que avanzan las listas y barras por cada paso de la rueda (por defecto 1)
Procedure RadSetWheelLines(Lines)
  WheelLines = MaxI(Lines, 1)
EndProcedure

; Activa/desactiva la navegación con Tab gestionada por Radget
Procedure RadSetTabNavigation(State)
  TabNavigation = Bool(State)
  If TabNavigation = #False : TabShortcuts(-1) : EndIf
EndProcedure

;--- API pública: tema por gadget ---------------------------------------------------

; Name$ = "" -> vuelve al tema global
Procedure RadSetGadgetTheme(Gadget, Name$)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    *g\Theme$ = Name$
    If *g\IsContainer Or *g\NextPart
      RefreshAll()                      ; contenedor: afecta a lo que lleva dentro
    Else
      RedrawLater(*g)
    EndIf
  EndIf
EndProcedure

; Estilos del gadget, separados por espacios ("" = ninguno): "Primary", "Chip Soft"...
Procedure RadSetGadgetStyle(Gadget, Style$)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    *g\Style$ = Trim(Style$)
    If *g\IsContainer Or *g\NextPart
      RefreshAll()
    Else
      RedrawLater(*g)
    EndIf
  EndIf
EndProcedure

Procedure.s RadGetGadgetStyle(Gadget)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g : ProcedureReturn *g\Style$ : EndIf
  ProcedureReturn ""
EndProcedure

Procedure.s RadGetGadgetTheme(Gadget)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    ProcedureReturn *g\Theme$
  EndIf
  ProcedureReturn ""
EndProcedure

;--- Utilidades de color comunes a los gadgets ---------------------------------------

; Fondo de un gadget "transparente" (casillas, textos...): BackColor o WindowBack
; (BackColor propio, o el fondo del contenedor / ventana que tiene detrás)
Procedure.i GadgetBackColor(*g.RadGadget, *t.RadTheme)
  If *g\BackColor <> -1 : ProcedureReturn *g\BackColor : EndIf
  ProcedureReturn ParentBack(*g)
EndProcedure

; Color del texto: deshabilitado, FrontColor o el del tema
Procedure.i GadgetTextColor(*g.RadGadget, *t.RadTheme)
  If *g\Disabled : ProcedureReturn *t\Color[#RadColor_TextDisabled] : EndIf
  If *g\FrontColor <> -1 : ProcedureReturn *g\FrontColor : EndIf
  ProcedureReturn *t\Color[#RadColor_Text]
EndProcedure

;--- API pública: medidas de rendimiento --------------------------------------------

; Canvas dibujados desde el inicio (o desde RadResetDrawStats)
Procedure.i RadGetDrawCount()
  ProcedureReturn DrawCount
EndProcedure

; Milisegundos pasados dibujando (aproximado: suma de ElapsedMilliseconds)
Procedure.i RadGetDrawTime()
  ProcedureReturn DrawTimeMs
EndProcedure

Procedure RadResetDrawStats()
  DrawCount = 0
  DrawTimeMs = 0
EndProcedure

; Hace ya los dibujados pendientes (aplazados), sin esperar al bucle de eventos
Procedure RadFlushRedraws()
  If RefreshPending Or MapSize(PendingRedraw())
    PendingRedrawHandler()
  EndIf
EndProcedure
