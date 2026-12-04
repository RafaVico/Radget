;==============================================================================
; Radget - Prueba de iconos y colores de elementos (fase 5.5, parte B)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar:
;  1. Iconos de un color con #RadIcon_Tint: toman el color del texto del
;     gadget (también al pasar el ratón, pulsar, deshabilitar y cambiar de tema).
;     Botón Ejecutar (Primary), botones solo con icono (Flat), botón con el icono
;     a la derecha, campo de búsqueda con lupa, texto con icono.
;  2. Iconos de color (sin Tint): se dibujan tal cual; deshabilitados, atenuados.
;  3. Nitidez: las imágenes son de 32 px y se dibujan a 16-20 unidades lógicas,
;     así que con DPI al 125-200 % deben verse nítidas.
;  4. Panel con imágenes en las pestañas (AddGadgetItem con ImageID) y
;     SetGadgetItemImage desde el botón "Cambiar icono de pestaña".
;  5. ListView y ListIcon con colores por elemento (SetGadgetItemColor): texto
;     de color y filas con fondo; seleccionadas y con el ratón encima se ven como
;     siempre.
;  6. "Deshabilitar" y "Cambiar tema".
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Images
  #ImgSearch
  #ImgPlay
  #ImgMove
  #ImgRotate
  #ImgPlus
  #ImgArrow
  #ImgCube
  #ImgFolder
  #ImgDot
EndEnumeration

Enumeration Gadgets
  #Search
  #BtnRun
  #BtnMove
  #BtnRotate
  #BtnAdd
  #BtnNext
  #BtnDisabledIcon
  #TxtStatus
  #Panel
  #List
  #Icons
  #BtnTabIcon
  #BtnDisable
  #BtnTheme
EndEnumeration

; Iconos de prueba: 32 x 32, blancos (para colorear) o de color
Procedure NewIcon(Image)
  CreateImage(Image, 32, 32, 32, #PB_Image_Transparent)
  ProcedureReturn StartVectorDrawing(ImageVectorOutput(Image))
EndProcedure

Procedure MakeIcons()
  Protected White = RGBA(255, 255, 255, 255)
  If NewIcon(#ImgSearch)
    VectorSourceColor(White)
    AddPathCircle(13, 13, 8) : StrokePath(3.5)
    MovePathCursor(19, 19) : AddPathLine(27, 27) : StrokePath(4, #PB_Path_RoundEnd)
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgPlay)
    VectorSourceColor(White)
    MovePathCursor(9, 5) : AddPathLine(27, 16) : AddPathLine(9, 27) : ClosePath() : FillPath()
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgMove)
    VectorSourceColor(White)
    MovePathCursor(16, 3) : AddPathLine(16, 29) : MovePathCursor(3, 16) : AddPathLine(29, 16)
    StrokePath(3, #PB_Path_RoundEnd)
    MovePathCursor(16, 2) : AddPathLine(11, 8) : AddPathLine(21, 8) : ClosePath()
    MovePathCursor(16, 30) : AddPathLine(11, 24) : AddPathLine(21, 24) : ClosePath()
    MovePathCursor(2, 16) : AddPathLine(8, 11) : AddPathLine(8, 21) : ClosePath()
    MovePathCursor(30, 16) : AddPathLine(24, 11) : AddPathLine(24, 21) : ClosePath()
    FillPath()
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgRotate)
    VectorSourceColor(White)
    AddPathCircle(16, 16, 10, 40, 330) : StrokePath(3.5, #PB_Path_RoundEnd)
    MovePathCursor(27, 6) : AddPathLine(27, 15) : AddPathLine(18, 13) : ClosePath() : FillPath()
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgPlus)
    VectorSourceColor(White)
    MovePathCursor(16, 5) : AddPathLine(16, 27) : MovePathCursor(5, 16) : AddPathLine(27, 16)
    StrokePath(4, #PB_Path_RoundEnd)
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgArrow)
    VectorSourceColor(White)
    MovePathCursor(5, 16) : AddPathLine(25, 16) : StrokePath(4, #PB_Path_RoundEnd)
    MovePathCursor(17, 8) : AddPathLine(26, 16) : AddPathLine(17, 24) : StrokePath(4, #PB_Path_RoundEnd | #PB_Path_RoundCorner)
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgCube)                       ; de color
    MovePathCursor(16, 3) : AddPathLine(28, 9) : AddPathLine(16, 15) : AddPathLine(4, 9) : ClosePath()
    VectorSourceColor(RGBA(120, 180, 255, 255)) : FillPath()
    MovePathCursor(4, 9) : AddPathLine(16, 15) : AddPathLine(16, 29) : AddPathLine(4, 23) : ClosePath()
    VectorSourceColor(RGBA(60, 120, 220, 255)) : FillPath()
    MovePathCursor(28, 9) : AddPathLine(16, 15) : AddPathLine(16, 29) : AddPathLine(28, 23) : ClosePath()
    VectorSourceColor(RGBA(40, 90, 180, 255)) : FillPath()
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgFolder)                     ; de color
    AddPathBox(3, 8, 26, 19) : VectorSourceColor(RGBA(240, 170, 40, 255)) : FillPath()
    AddPathBox(3, 5, 11, 5) : FillPath()
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgDot)
    VectorSourceColor(White)
    AddPathCircle(16, 16, 7) : FillPath()
    StopVectorDrawing()
  EndIf
EndProcedure

Define Event, Gadget, Type, i, TabIcon

MakeIcons()

RadThemeCopy("Editor", "Dark")
RadThemeSetColor("Editor", #RadColor_WindowBack, RGB(22, 24, 28))
RadThemeSetColor("Editor", #RadColor_Surface,    RGB(22, 24, 28))
RadThemeSetColor("Editor", #RadColor_Control,    RGB(33, 36, 42))
RadThemeSetColor("Editor", #RadColor_Field,      RGB(26, 28, 33))
RadThemeSetColor("Editor", #RadColor_Border,     RGB(48, 52, 60))
RadThemeSetColor("Editor", #RadColor_Accent,     RGB(245, 166, 35))
RadThemeSetColor("Editor", #RadColor_AccentHover, RGB(250, 184, 70))
RadThemeSetColor("Editor", #RadColor_AccentPressed, RGB(220, 145, 25))
RadThemeSetColor("Editor", #RadColor_AccentText, RGB(25, 20, 10))
RadThemeSetColor("Editor", #RadColor_FocusRing,  RGB(245, 166, 35))
RadSetGlobalTheme("Editor")

OpenWindow(#Win, 0, 0, 760, 520, "Radget " + #Radget_Version$ + " - Iconos", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

; búsqueda con lupa
RadStringGadget(#Search, 16, 16, 240, 30, "")
RadSetGadgetPlaceholder(#Search, "Buscar objetos")
RadSetGadgetIcon(#Search, #ImgSearch, #RadIcon_Tint, 14)

; barra de herramientas
RadButtonGadget(#BtnMove,   270, 15, 34, 32, "")
RadButtonGadget(#BtnRotate, 308, 15, 34, 32, "")
RadSetGadgetIcon(#BtnMove, #ImgMove, #RadIcon_Tint, 16)
RadSetGadgetIcon(#BtnRotate, #ImgRotate, #RadIcon_Tint, 16)
RadSetGadgetStyle(#BtnMove, "Flat")
RadSetGadgetStyle(#BtnRotate, "Flat")

RadButtonGadget(#BtnRun, 620, 15, 124, 32, "Ejecutar")
RadSetGadgetIcon(#BtnRun, #ImgPlay, #RadIcon_Tint, 12)
RadSetGadgetStyle(#BtnRun, "Primary")

RadButtonGadget(#BtnAdd,  16, 62, 240, 34, "Añadir objeto")
RadSetGadgetIcon(#BtnAdd, #ImgPlus, #RadIcon_Tint, 12)
RadSetGadgetStyle(#BtnAdd, "Dashed")
RadButtonGadget(#BtnNext, 270, 62, 150, 34, "Siguiente")
RadSetGadgetIcon(#BtnNext, #ImgArrow, #RadIcon_Tint | #RadIcon_Right, 14)
RadButtonGadget(#BtnDisabledIcon, 430, 62, 180, 34, "Cubo (deshabilitado)")
RadSetGadgetIcon(#BtnDisabledIcon, #ImgCube)
RadDisableGadget(#BtnDisabledIcon, #True)

RadTextGadget(#TxtStatus, 16, 110, 400, 22, "Comportamientos: 10, sin errores")
RadSetGadgetIcon(#TxtStatus, #ImgDot, #RadIcon_Tint, 10)
RadStyleSetColorRef("Ok", #RadColor_Text, #RadColor_Success)
RadSetGadgetStyle(#TxtStatus, "Ok")

; panel con imágenes en las pestañas
RadPanelGadget(#Panel, 16, 144, 300, 160)
  RadAddGadgetItem(#Panel, -1, "Escena", ImageID(#ImgCube))
    RadTextGadget(#PB_Any, 10, 10, 260, 22, "Pestaña con icono de color")
  RadAddGadgetItem(#Panel, -1, "Recursos", ImageID(#ImgFolder))
    RadTextGadget(#PB_Any, 10, 10, 260, 22, "Otra pestaña")
  RadAddGadgetItem(#Panel, -1, "Sin icono")
RadCloseGadgetList()

; listas con colores por elemento
RadListViewGadget(#List, 330, 144, 200, 300)
For i = 0 To 19
  RadAddGadgetItem(#List, -1, "Objeto " + Str(i + 1), ImageID(#ImgCube))
Next
RadSetGadgetItemColor(#List, 2, #PB_Gadget_FrontColor, RGB(245, 166, 35))
RadSetGadgetItemColor(#List, 4, #PB_Gadget_BackColor, RGB(60, 40, 20))
RadSetGadgetItemColor(#List, 5, #PB_Gadget_FrontColor, RGB(235, 85, 85))
RadSetGadgetItemImage(#List, 6, ImageID(#ImgFolder))

RadListIconGadget(#Icons, 544, 144, 200, 300, "Recurso", 110, #PB_ListIcon_FullRowSelect)
RadAddGadgetColumn(#Icons, 1, "Tipo", 80)
RadAddGadgetItem(#Icons, -1, "Sinbad" + #LF$ + "malla", ImageID(#ImgCube))
RadAddGadgetItem(#Icons, -1, "madera" + #LF$ + "textura", ImageID(#ImgFolder))
RadAddGadgetItem(#Icons, -1, "nivel" + #LF$ + "sonido")
RadAddGadgetItem(#Icons, -1, "brillo" + #LF$ + "efecto")
RadSetGadgetItemColor(#Icons, 1, #PB_Gadget_FrontColor, RGB(70, 190, 110))
RadSetGadgetItemColor(#Icons, 3, #PB_Gadget_BackColor, RGB(45, 35, 60))

RadButtonGadget(#BtnTabIcon, 16, 320, 300, 32, "Cambiar icono de pestaña")
RadButtonGadget(#BtnDisable, 16, 362, 145, 32, "Deshabilitar", #PB_Button_Toggle)
RadButtonGadget(#BtnTheme,  171, 362, 145, 32, "Cambiar tema")

Repeat
  Event = WaitWindowEvent()
  If Event = #PB_Event_Gadget
    Gadget = EventGadget()
    Type   = RadEventType()
    If Type = #RadEventType_Ignored : Continue : EndIf
    Select Gadget
      Case #BtnTabIcon
        TabIcon = 1 - TabIcon
        If TabIcon : RadSetGadgetItemImage(#Panel, 0, ImageID(#ImgFolder)) : Else : RadSetGadgetItemImage(#Panel, 0, ImageID(#ImgCube)) : EndIf
      Case #BtnDisable
        i = RadGetGadgetState(#BtnDisable)
        RadDisableGadget(#Search, i) : RadDisableGadget(#BtnMove, i) : RadDisableGadget(#BtnRotate, i)
        RadDisableGadget(#BtnRun, i) : RadDisableGadget(#BtnAdd, i) : RadDisableGadget(#BtnNext, i)
        RadDisableGadget(#TxtStatus, i) : RadDisableGadget(#Panel, i) : RadDisableGadget(#List, i) : RadDisableGadget(#Icons, i)
      Case #BtnTheme
        If RadGetGlobalTheme() = "Editor" : RadSetGlobalTheme("Light") : Else : RadSetGlobalTheme("Editor") : EndIf
        RadApplyThemeToWindow(#Win)
    EndSelect
  EndIf
Until Event = #PB_Event_CloseWindow

; IDE Options = PureBasic 6.50 (Windows - x64)
; Folding = -
; EnableXP
; DPIAware