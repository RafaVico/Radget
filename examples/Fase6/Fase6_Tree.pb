;==============================================================================
; Radget - Prueba de RadTreeGadget (fase 6)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar:
;  1. Árbol de escena (izquierda): iconos teñidos con el color de cada elemento,
;     insignias a la derecha ("bloque", "física", "jugador"), selección suave
;     (#RadList_SoftSelect) y guías de nivel.
;  2. Ratón: clic en la flecha abre/cierra; clic selecciona (Change); doble clic
;     abre/cierra; clic derecho (RightClick); rueda y barra.
;  3. Teclado: flechas; Derecha abre o baja al primer hijo; Izquierda cierra o
;     sube al padre; + / - / * ; Inicio/Fin, RePág/AvPág; letra inicial.
;  4. Árbol grande (derecha): 2 000 elementos en 3 niveles con casillas
;     (#PB_Tree_CheckBoxes); Espacio o clic en la casilla (Change).
;  5. Botones: abrir todo / cerrar todo (SetGadgetItemState), añadir hijo al
;     seleccionado, quitar el seleccionado (con sus hijos), selección suave
;     sí/no, deshabilitar, cambiar tema. Comparar con el TreeGadget nativo.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Images
  #ImgBlock
  #ImgHouse
  #ImgBox
  #ImgSound
  #ImgPlayer
  #ImgCamera
  #ImgSun
  #ImgCoin
  #ImgPortal
  #ImgPin
EndEnumeration

Enumeration Gadgets
  #Scene
  #Big
  #Native
  #BtnExpand
  #BtnCollapse
  #BtnAdd
  #BtnRemove
  #BtnSoft
  #BtnDisable
  #BtnTheme
  #Log
EndEnumeration

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Procedure.i NewIcon(Image)
  CreateImage(Image, 32, 32, 32, #PB_Image_Transparent)
  If StartVectorDrawing(ImageVectorOutput(Image))
    VectorSourceColor(RGBA(255, 255, 255, 255))
    ProcedureReturn #True
  EndIf
EndProcedure

Procedure MakeIcons()
  If NewIcon(#ImgBlock)
    AddPathBox(5, 5, 22, 22) : StrokePath(3)
    MovePathCursor(5, 16) : AddPathLine(27, 16) : MovePathCursor(16, 5) : AddPathLine(16, 27) : StrokePath(2)
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgHouse)
    MovePathCursor(4, 15) : AddPathLine(16, 5) : AddPathLine(28, 15)
    MovePathCursor(8, 13) : AddPathLine(8, 27) : AddPathLine(24, 27) : AddPathLine(24, 13)
    StrokePath(3, #PB_Path_RoundEnd | #PB_Path_RoundCorner)
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgBox)
    AddPathBox(7, 7, 18, 18) : StrokePath(3)
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgSound)
    MovePathCursor(5, 12) : AddPathLine(11, 12) : AddPathLine(18, 6) : AddPathLine(18, 26) : AddPathLine(11, 20) : AddPathLine(5, 20) : ClosePath()
    StrokePath(2.5, #PB_Path_RoundCorner)
    AddPathCircle(18, 16, 8, -40, 40) : StrokePath(2.5, #PB_Path_RoundEnd)
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgPlayer)
    AddPathCircle(16, 8, 4) : FillPath()
    MovePathCursor(16, 13) : AddPathLine(16, 21) : MovePathCursor(9, 15) : AddPathLine(23, 15)
    MovePathCursor(16, 21) : AddPathLine(11, 28) : MovePathCursor(16, 21) : AddPathLine(21, 28)
    StrokePath(3, #PB_Path_RoundEnd)
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgCamera)
    AddPathBox(4, 10, 18, 14) : StrokePath(3)
    MovePathCursor(22, 14) : AddPathLine(28, 10) : AddPathLine(28, 24) : AddPathLine(22, 20) : ClosePath() : FillPath()
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgSun)
    AddPathCircle(16, 16, 5) : FillPath()
    MovePathCursor(16, 3) : AddPathLine(16, 7) : MovePathCursor(16, 25) : AddPathLine(16, 29)
    MovePathCursor(3, 16) : AddPathLine(7, 16) : MovePathCursor(25, 16) : AddPathLine(29, 16)
    MovePathCursor(7, 7) : AddPathLine(9.5, 9.5) : MovePathCursor(22.5, 22.5) : AddPathLine(25, 25)
    MovePathCursor(25, 7) : AddPathLine(22.5, 9.5) : MovePathCursor(9.5, 22.5) : AddPathLine(7, 25)
    StrokePath(2.5, #PB_Path_RoundEnd)
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgCoin)
    AddPathCircle(16, 16, 11) : StrokePath(3)
    AddPathCircle(16, 16, 5) : StrokePath(2.5)
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgPortal)
    AddPathEllipse(16, 16, 7, 12) : StrokePath(3)
    StopVectorDrawing()
  EndIf
  If NewIcon(#ImgPin)
    AddPathCircle(16, 12, 7) : StrokePath(3)
    MovePathCursor(11, 17) : AddPathLine(16, 28) : AddPathLine(21, 17) : StrokePath(3, #PB_Path_RoundEnd | #PB_Path_RoundCorner)
    StopVectorDrawing()
  EndIf
EndProcedure

Procedure AddScene(Text$, Image, Level, Color = #PB_Default, Badge$ = "", BadgeColor = #PB_Default)
  Protected Item = RadAddGadgetItem(#Scene, -1, Text$, 0, Level)
  RadSetGadgetItemIcon(#Scene, Item, Image, #RadIcon_Tint)
  If Color <> #PB_Default : RadSetGadgetItemColor(#Scene, Item, #PB_Gadget_FrontColor, Color) : EndIf
  If Badge$ <> "" : RadSetGadgetItemBadge(#Scene, Item, Badge$, BadgeColor) : EndIf
  ProcedureReturn Item
EndProcedure

Procedure.s TypeName(Type)
  Select Type
    Case #PB_EventType_LeftClick       : ProcedureReturn "LeftClick"
    Case #PB_EventType_LeftDoubleClick : ProcedureReturn "LeftDoubleClick"
    Case #PB_EventType_RightClick      : ProcedureReturn "RightClick"
    Case #PB_EventType_Change          : ProcedureReturn "Change"
  EndSelect
  ProcedureReturn "Tipo " + Str(Type)
EndProcedure

Define Event, Gadget, Type, i, j, k, t, Item, Level, Soft = #True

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

OpenWindow(#Win, 0, 0, 820, 600, "Radget " + #Radget_Version$ + " - Tree", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

; --- árbol de escena ---
RadTreeGadget(#Scene, 16, 16, 260, 360)
RadSetGadgetAttribute(#Scene, #RadList_SoftSelect, #True)
AddScene("Pueblo", #ImgBlock, 0, RGB(245, 166, 35), "bloque")
AddScene("Casa", #ImgHouse, 1)
AddScene("Molino", #ImgBox, 1, #PB_Default, "física", RGB(245, 166, 35))
AddScene("Casa_2", #ImgHouse, 1)
AddScene("ZonaMusicaCasa2", #ImgSound, 1)
AddScene("Jugador", #ImgPlayer, 0, RGB(110, 200, 110), "jugador", RGB(110, 200, 110))
AddScene("Camara", #ImgCamera, 0)
AddScene("Sol", #ImgSun, 0, RGB(240, 200, 80))
AddScene("Moneda", #ImgCoin, 0, RGB(240, 200, 80))
AddScene("PortalNivel2", #ImgPortal, 0, RGB(190, 140, 255))
AddScene("Inicial", #ImgPin, 0)
RadSetGadgetItemState(#Scene, 0, #PB_Tree_Expanded)
RadSetGadgetState(#Scene, 2)

; --- árbol grande con casillas ---
RadTreeGadget(#Big, 290, 16, 260, 360, #PB_Tree_CheckBoxes)
t = ElapsedMilliseconds()
For i = 1 To 20
  RadAddGadgetItem(#Big, -1, "Carpeta " + Str(i), 0, 0)
  For j = 1 To 9
    RadAddGadgetItem(#Big, -1, "Subcarpeta " + Str(i) + "." + Str(j), 0, 1)
    For k = 1 To 10
      RadAddGadgetItem(#Big, -1, "Archivo " + Str(i) + "." + Str(j) + "." + Str(k), 0, 2)
    Next
  Next
Next
t = ElapsedMilliseconds() - t

; --- nativo para comparar ---
TreeGadget(#Native, 564, 16, 240, 360, #PB_Tree_CheckBoxes)
For i = 1 To 5
  AddGadgetItem(#Native, -1, "Nodo " + Str(i), 0, 0)
  For j = 1 To 3
    AddGadgetItem(#Native, -1, "Hijo " + Str(i) + "." + Str(j), 0, 1)
  Next
Next

RadButtonGadget(#BtnExpand,   16, 388, 125, 32, "Abrir todo")
RadButtonGadget(#BtnCollapse,151, 388, 125, 32, "Cerrar todo")
RadButtonGadget(#BtnAdd,     290, 388, 125, 32, "Añadir hijo")
RadButtonGadget(#BtnRemove,  425, 388, 125, 32, "Quitar")
RadButtonGadget(#BtnSoft,    564, 388, 240, 32, "Selección suave", #PB_Button_Toggle)
RadSetGadgetState(#BtnSoft, #True)
RadButtonGadget(#BtnDisable,  16, 428, 260, 32, "Deshabilitar", #PB_Button_Toggle)
RadButtonGadget(#BtnTheme,   290, 428, 260, 32, "Cambiar tema")

ListViewGadget(#Log, 16, 470, 788, 116)
AddLog("Escala: " + StrD(DesktopResolutionX(), 2) + " - árbol grande: " + Str(RadCountGadgetItems(#Big)) + " elementos en " + Str(t) + " ms")
AddLog("Abrir/Cerrar todo actúa sobre el árbol grande; Añadir/Quitar, sobre el de escena")

Repeat
  Event = WaitWindowEvent()
  If Event = #PB_Event_Gadget
    Gadget = EventGadget()
    Type   = RadEventType()
    If Gadget = #Log Or Gadget = #Native Or Type = #RadEventType_Ignored : Continue : EndIf
    Select Gadget
      Case #Scene, #Big
        Item = RadGetGadgetState(Gadget)
        AddLog("Tree " + Str(Gadget) + ": " + TypeName(Type) + "  estado = " + Str(Item) + "  texto = '" + RadGetGadgetText(Gadget) + "'  nivel = " + Str(RadGetGadgetItemAttribute(Gadget, Item, #PB_Tree_SubLevel)) + "  flags = " + Str(RadGetGadgetItemState(Gadget, Item)))
      Case #BtnExpand
        For i = 0 To RadCountGadgetItems(#Big) - 1
          RadSetGadgetItemState(#Big, i, #PB_Tree_Expanded)
        Next
      Case #BtnCollapse
        For i = 0 To RadCountGadgetItems(#Big) - 1
          RadSetGadgetItemState(#Big, i, #PB_Tree_Collapsed)
        Next
      Case #BtnAdd
        Item = RadGetGadgetState(#Scene)
        If Item >= 0
          Level = RadGetGadgetItemAttribute(#Scene, Item, #PB_Tree_SubLevel)
          ; detrás del último descendiente
          i = Item + 1
          While i < RadCountGadgetItems(#Scene) And RadGetGadgetItemAttribute(#Scene, i, #PB_Tree_SubLevel) > Level
            i + 1
          Wend
          RadAddGadgetItem(#Scene, i, "Nuevo " + FormatDate("%hh:%ii:%ss", Date()), 0, Level + 1)
          RadSetGadgetItemIcon(#Scene, i, #ImgBox, #RadIcon_Tint)
          RadSetGadgetItemState(#Scene, Item, #PB_Tree_Expanded)
          RadSetGadgetState(#Scene, i)
        EndIf
      Case #BtnRemove
        Item = RadGetGadgetState(#Scene)
        If Item >= 0 : RadRemoveGadgetItem(#Scene, Item) : EndIf
      Case #BtnSoft
        RadSetGadgetAttribute(#Scene, #RadList_SoftSelect, RadGetGadgetState(#BtnSoft))
      Case #BtnDisable
        RadDisableGadget(#Scene, RadGetGadgetState(#BtnDisable))
        RadDisableGadget(#Big, RadGetGadgetState(#BtnDisable))
      Case #BtnTheme
        If RadGetGlobalTheme() = "Editor" : RadSetGlobalTheme("Light") : Else : RadSetGlobalTheme("Editor") : EndIf
        RadApplyThemeToWindow(#Win)
    EndSelect
  EndIf
Until Event = #PB_Event_CloseWindow

; IDE Options = PureBasic 6.50 (Windows - x64)
; CursorPosition = 13
; Folding = -
; EnableXP
; DPIAware