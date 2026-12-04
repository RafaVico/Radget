;==============================================================================
; Radget - RadPropertyGadget: lo que añade respecto al nativo (fase 8)
;------------------------------------------------------------------------------
; Un inspector que edita una forma dibujada a la derecha: cada cambio se ve al
; momento. Para probar:
;  - Arrastrar en horizontal la etiqueta de "Radio", "Grosor" o "Tamaño"
;    (Mayús: más fino; Ctrl: más rápido). También los nombres X / Y / W / H.
;  - "Tamaño" de la forma tiene el candado cerrado: escala en proporción.
;  - Plegar y desplegar grupos (animado), con la forma clásica o en cajas.
;  - Tema claro / oscuro, un acento propio (naranja) y filas compactas: todo
;    el inspector sigue al tema, como el resto de gadgets Radget.
;  - Soltar una imagen del explorador sobre "Textura" (rellena la forma).
;  - La fila de información de abajo crece en alto para que quepa el texto;
;    ensanchar o estrechar la ventana la recoloca.
;  - Colores con transparencia ("Borde") sobre damero, hexadecimal escrito.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #Props
  #Preview
  #Log
  #BtnStyle
  #BtnDark
  #BtnAccent
  #BtnCompact
EndEnumeration

Enumeration Fonts
  #FontPreview
EndEnumeration

Global iName, iKind, iPos, iSize, iAngle, iRadius
Global iFill, iBorder, iBorderW, iOpacity, iShadow
Global iText, iTextSize, iTextColor
Global iTexture, iCenter, iInfo
Global TextureImage = 0, TexturePath$ = ""

Define Event, Item

Procedure AddLog(Text$)
  AddGadgetItem(#Log, 0, Text$)
  If CountGadgetItems(#Log) > 200 : RemoveGadgetItem(#Log, 200) : EndIf
EndProcedure

;--- Forma de ejemplo -----------------------------------------------------------

Procedure.d Smaller(a.d, b.d)
  If a < b : ProcedureReturn a : EndIf
  ProcedureReturn b
EndProcedure

Procedure.i Bigger(a, b)
  If a > b : ProcedureReturn a : EndIf
  ProcedureReturn b
EndProcedure

Procedure ShapePath(Kind, x.d, y.d, w.d, h.d, r.d)
  r = Smaller(r, Smaller(w, h) / 2)
  Select Kind
    Case 1                                      ; elipse
      AddPathEllipse(x + w / 2, y + h / 2, w / 2, h / 2)
    Case 2                                      ; rombo
      MovePathCursor(x + w / 2, y)
      AddPathLine(x + w, y + h / 2)
      AddPathLine(x + w / 2, y + h)
      AddPathLine(x, y + h / 2)
      ClosePath()
    Default                                     ; rectángulo, con radio
      If r <= 0
        AddPathBox(x, y, w, h)
      Else
        MovePathCursor(x + r, y)
        AddPathArc(x + w, y, x + w, y + h, r)
        AddPathArc(x + w, y + h, x, y + h, r)
        AddPathArc(x, y + h, x, y, r)
        AddPathArc(x, y, x + w, y, r)
        ClosePath()
      EndIf
  EndSelect
EndProcedure

; La textura se carga cuando cambia la ruta del recurso
Procedure UpdateTexture()
  Protected Path$ = RadGetPropertyText(#Props, iTexture)
  If Path$ = TexturePath$ : ProcedureReturn : EndIf
  TexturePath$ = Path$
  If TextureImage : FreeImage(TextureImage) : TextureImage = 0 : EndIf
  If Path$ <> "" And FileSize(Path$) > 0
    TextureImage = LoadImage(#PB_Any, Path$)
  EndIf
EndProcedure

Procedure.i WithOpacity(Color, Opacity)
  ProcedureReturn RGBA(Red(Color), Green(Color), Blue(Color), Alpha(Color) * Opacity / 100)
EndProcedure

Procedure DrawPreview()
  Protected W = GadgetWidth(#Preview), H = GadgetHeight(#Preview), x.d, y.d, Cell = 12
  Protected Kind, px.d, py.d, sw.d, sh.d, Radius.d, Angle.d, Opacity, Fill, Border, BorderW.d
  Protected Text$, TextSize, TextColor, tw.d, th.d

  Kind    = RadGetPropertyValue(#Props, iKind)
  px      = RadGetPropertyVector(#Props, iPos, #RadProperty_X)
  py      = RadGetPropertyVector(#Props, iPos, #RadProperty_Y)
  sw      = RadGetPropertyVector(#Props, iSize, #RadProperty_X)
  sh      = RadGetPropertyVector(#Props, iSize, #RadProperty_Y)
  Angle   = RadGetPropertyFloat(#Props, iAngle)
  Radius  = RadGetPropertyValue(#Props, iRadius)
  Opacity = RadGetPropertyValue(#Props, iOpacity)
  Fill    = RadGetPropertyValue(#Props, iFill)
  Border  = RadGetPropertyValue(#Props, iBorder)
  BorderW = RadGetPropertyFloat(#Props, iBorderW)
  Text$   = RadGetPropertyText(#Props, iText)
  TextSize = RadGetPropertyValue(#Props, iTextSize)
  TextColor = RadGetPropertyValue(#Props, iTextColor)

  If StartVectorDrawing(CanvasVectorOutput(#Preview)) = 0 : ProcedureReturn : EndIf
  ScaleCoordinates(DesktopResolutionX(), DesktopResolutionY())

  ; fondo de damero
  VectorSourceColor(RGBA(250, 250, 250, 255))
  AddPathBox(0, 0, W, H) : FillPath()
  VectorSourceColor(RGBA(228, 228, 232, 255))
  y = 0
  While y < H
    x = Bool(Int(y / Cell) & 1) * Cell
    While x < W
      AddPathBox(x, y, Cell, Cell)
      x = x + 2 * Cell
    Wend
    y = y + Cell
  Wend
  FillPath()

  ; la forma, centrada en (centro + posición) y girada
  x = W / 2 + px - sw / 2
  y = H / 2 + py - sh / 2
  RotateCoordinates(W / 2 + px, H / 2 + py, Angle)

  If RadGetPropertyValue(#Props, iShadow)
    ShapePath(Kind, x + 8, y + 10, sw, sh, Radius)
    VectorSourceColor(RGBA(0, 0, 0, 50 * Opacity / 100))
    FillPath()
  EndIf

  ShapePath(Kind, x, y, sw, sh, Radius)
  VectorSourceColor(WithOpacity(RGBA(Red(Fill), Green(Fill), Blue(Fill), 255), Opacity))
  FillPath()

  If TextureImage
    SaveVectorState()
    ShapePath(Kind, x, y, sw, sh, Radius)
    ClipPath()
    MovePathCursor(x, y)
    DrawVectorImage(ImageID(TextureImage), 255 * Opacity / 100, sw, sh)
    RestoreVectorState()
  EndIf

  If BorderW > 0
    ShapePath(Kind, x, y, sw, sh, Radius)
    VectorSourceColor(WithOpacity(Border, Opacity))
    StrokePath(BorderW, #PB_Path_RoundCorner)
  EndIf

  If Text$ <> "" And IsFont(#FontPreview)
    VectorFont(FontID(#FontPreview), TextSize)
    tw = VectorTextWidth(Text$) : th = VectorTextHeight(Text$)
    MovePathCursor(x + (sw - tw) / 2, y + (sh - th) / 2)
    VectorSourceColor(WithOpacity(RGBA(Red(TextColor), Green(TextColor), Blue(TextColor), 255), Opacity))
    DrawVectorText(Text$)
  EndIf

  StopVectorDrawing()
EndProcedure

;--- Temas: claro / oscuro, con acento propio opcional --------------------------

Procedure MakeAccentThemes()
  RadThemeCopy("LightOrange", "Light")
  RadThemeSetColor("LightOrange", #RadColor_Accent, RGB(232, 110, 30))
  RadThemeSetColor("LightOrange", #RadColor_AccentHover, RGB(244, 128, 50))
  RadThemeSetColor("LightOrange", #RadColor_AccentPressed, RGB(200, 92, 20))
  RadThemeCopy("DarkOrange", "Dark")
  RadThemeSetColor("DarkOrange", #RadColor_Accent, RGB(240, 128, 48))
  RadThemeSetColor("DarkOrange", #RadColor_AccentHover, RGB(250, 148, 72))
  RadThemeSetColor("DarkOrange", #RadColor_AccentPressed, RGB(210, 104, 30))
EndProcedure

Procedure ApplyTheme()
  Protected Name$
  If RadGetGadgetState(#BtnDark) : Name$ = "Dark" : Else : Name$ = "Light" : EndIf
  If RadGetGadgetState(#BtnAccent) : Name$ = Name$ + "Orange" : EndIf
  RadSetGlobalTheme(Name$)
  RadApplyThemeToWindow(#Win)
EndProcedure

Procedure LayoutWindow()
  Protected W = WindowWidth(#Win), H = WindowHeight(#Win), Px = 430
  ResizeGadget(#Preview, Px, 50, Bigger(W - Px - 10, 50), Bigger(H - 50 - 170, 50))
  ResizeGadget(#Log, Px, H - 160, Bigger(W - Px - 10, 50), 150)
  DrawPreview()
EndProcedure

;--- Ventana ----------------------------------------------------------------------

LoadFont(#FontPreview, "Sans", 12, #PB_Font_Bold)
MakeAccentThemes()

OpenWindow(#Win, 0, 0, 1000, 700, "Radget " + #Radget_Version$ + " - RadPropertyGadget: mejoras", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_MaximizeGadget | #PB_Window_ScreenCentered)
WindowBounds(#Win, 700, 500, #PB_Ignore, #PB_Ignore)
RadApplyThemeToWindow(#Win)

RadPropertyGadget(#Props, 10, 10, 410, 680)
RadSetGadgetAnchor(#Props, #RadAnchor_Left | #RadAnchor_Top | #RadAnchor_Bottom)
RadSetPropertyLabelWidth(#Props, 100)

RadAddPropertySeparator(#Props, "Forma")
iName   = RadAddPropertyText(#Props, "Nombre", "Mi forma")
iKind   = RadAddPropertyCombo(#Props, "Tipo", "Rectángulo|Elipse|Rombo", 0)
iPos    = RadAddPropertyVector2(#Props, "Posición", 0, 0, 0)
iSize   = RadAddPropertyVector2(#Props, "Tamaño", 220, 140, 0, #RadProperty_Locked)
RadSetPropertyVectorNames(#Props, iSize, "W|H")
iAngle  = RadAddPropertySliderFloat(#Props, "Rotación", 0, -180, 180, 1)
iRadius = RadAddPropertyNumber(#Props, "Radio", 16, 0, 200)
iCenter = RadAddPropertyButton(#Props, "", "Centrar y enderezar")

RadAddPropertySeparator(#Props, "Aspecto")
iFill    = RadAddPropertyColor(#Props, "Relleno", RGB(70, 140, 230))
iBorder  = RadAddPropertyColorAlpha(#Props, "Borde", RGBA(20, 40, 90, 200))
iBorderW = RadAddPropertyFloat(#Props, "Grosor", 4, 0, 40, 1)
iOpacity = RadAddPropertySlider(#Props, "Opacidad", 100, 0, 100)
iShadow  = RadAddPropertyCheckBox(#Props, "Sombra", #True)
iTexture = RadAddPropertyResource(#Props, "Textura", "", "Imágenes|*.png;*.jpg;*.jpeg;*.bmp")

RadAddPropertySeparator(#Props, "Texto")
iText      = RadAddPropertyText(#Props, "Texto", "Radget")
iTextSize  = RadAddPropertyNumber(#Props, "Tamaño", 28, 6, 120)
iTextColor = RadAddPropertyColor(#Props, "Color", RGB(255, 255, 255))

RadAddPropertySeparator(#Props, "Ayuda")
iInfo = RadAddPropertyInfo(#Props, "Consejos", "Arrastra la etiqueta de un número para cambiarlo (Mayús: fino, Ctrl: rápido). " +
                                               "Suelta una imagen sobre la textura. Pliega los grupos con su cabecera. " +
                                               "Esta fila crece en alto para que quepa todo el texto.")

RadButtonGadget(#BtnStyle, 430, 10, 130, 30, "Forma: cajas", #PB_Button_Toggle)
RadButtonGadget(#BtnDark, 568, 10, 130, 30, "Tema oscuro", #PB_Button_Toggle)
RadButtonGadget(#BtnAccent, 706, 10, 130, 30, "Acento naranja", #PB_Button_Toggle)
RadButtonGadget(#BtnCompact, 844, 10, 130, 30, "Compacto", #PB_Button_Toggle)
CanvasGadget(#Preview, 430, 50, 560, 480)
ListViewGadget(#Log, 430, 540, 560, 150)

LayoutWindow()
BindEvent(#PB_Event_SizeWindow, @LayoutWindow(), #Win)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #Props
          Item = RadPropertyEventItem(#Props)
          Select RadEventType()
            Case #PB_EventType_Change
              If Item = iTexture : UpdateTexture() : EndIf
              AddLog(RadGetPropertyLabel(#Props, Item) + " = " + RadGetPropertyText(#Props, Item))
              DrawPreview()
            Case #PB_EventType_LeftClick
              If Item = iCenter
                RadSetPropertyVector2(#Props, iPos, 0, 0)        ; por código: sin eventos
                RadSetPropertyFloat(#Props, iAngle, 0)
                AddLog("Centrada y enderezada")
                DrawPreview()
              EndIf
          EndSelect
        Case #BtnStyle
          If RadEventType() = #PB_EventType_LeftClick
            If RadGetGadgetState(#BtnStyle)
              RadSetGadgetAttribute(#Props, #RadProperty_SeparatorStyle, #RadSeparator_Box)
            Else
              RadSetGadgetAttribute(#Props, #RadProperty_SeparatorStyle, #RadSeparator_Classic)
            EndIf
          EndIf
        Case #BtnDark, #BtnAccent
          If RadEventType() = #PB_EventType_LeftClick : ApplyTheme() : EndIf
        Case #BtnCompact
          If RadEventType() = #PB_EventType_LeftClick
            If RadGetGadgetState(#BtnCompact)
              RadSetPropertyRowHeight(#Props, 24)
            Else
              RadSetPropertyRowHeight(#Props, 30)
            EndIf
          EndIf
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 (Windows - x64)
; CursorPosition = 10
; Folding = --
; EnableXP
; DPIAware