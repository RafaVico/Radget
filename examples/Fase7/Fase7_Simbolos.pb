;==============================================================================
; Radget - Iconos vectoriales propios (#RadSymbol_*) (fase 7)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. La rejilla muestra los 39 iconos con su nombre (RadSymbolName). Deben verse
;     nítidos, centrados y con el mismo grosor de trazo.
;  2. "Tema oscuro": los iconos de los botones (con #RadIcon_Tint) cambian al
;     color de texto del tema; también al pasar el ratón por encima y al
;     deshabilitar.
;  3. La fila de tamaños (16, 24, 32 y 48) se ve nítida en todos.
;  4. Segment con iconos (#RadSegment_Tint) y Tree con iconos de color propio
;     (RadSetGadgetItemIcon con #RadIcon_Tint y un color).
;  5. Un ButtonImageGadget NATIVO con ImageID(RadSymbolImage(...)): los iconos
;     también sirven para gadgets que no son de Radget.
;  6. Con el escritorio a 125/150/200 %, los iconos siguen nítidos (la imagen se
;     crea al tamaño real de la pantalla).
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #BtnDark
  #BtnDisable
  #Seg
  #Tree
  #Native
  #FirstIcon            ; botones de la rejilla: #FirstIcon + símbolo
EndEnumeration

#Cols = 6
#CellW = 150
#CellH = 34

Define Event, i, x, y, s, Img

OpenWindow(#Win, 0, 0, 16 + #Cols * (#CellW + 6) + 270, 460, "Radget " + #Radget_Version$ + " - Iconos vectoriales", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

; rejilla con todos los iconos
For i = 0 To #RadSymbol_Count - 1
  x = 16 + (i % #Cols) * (#CellW + 6)
  y = 16 + (i / #Cols) * (#CellH + 6)
  RadButtonGadget(#FirstIcon + i, x, y, #CellW, #CellH, RadSymbolName(i), #PB_Button_Left)
  RadSetGadgetIcon(#FirstIcon + i, RadSymbolImage(i, 16), #RadIcon_Tint, 16)
  RadSetGadgetStyle(#FirstIcon + i, "Flat")
Next

; tamaños
y = 16 + ((#RadSymbol_Count + #Cols - 1) / #Cols) * (#CellH + 6) + 10
x = 16
For s = 0 To 3
  Select s
    Case 0 : i = 16
    Case 1 : i = 24
    Case 2 : i = 32
    Case 3 : i = 48
  EndSelect
  ; #RadImage_Fit: el ImageGadget ajusta la imagen (creada a tamaño de pantalla) a su caja
  Img = RadImageGadget(#PB_Any, x, y, i, i, RadSymbolImage(#RadSymbol_Settings, i))
  RadSetGadgetAttribute(Img, #RadImage_Fit, #True)
  x = x + i + 12
  Img = RadImageGadget(#PB_Any, x, y, i, i, RadSymbolImage(#RadSymbol_Folder, i))
  RadSetGadgetAttribute(Img, #RadImage_Fit, #True)
  x = x + i + 12
  Img = RadImageGadget(#PB_Any, x, y, i, i, RadSymbolImage(#RadSymbol_Warning, i, RGB(230, 150, 20)))
  RadSetGadgetAttribute(Img, #RadImage_Fit, #True)
  x = x + i + 28
Next

; columna derecha: Segment, Tree y un gadget nativo
x = 16 + #Cols * (#CellW + 6) + 10
RadSegmentGadget(#Seg, x, 16, 240, 32, #RadSegment_Tint)
RadAddGadgetItem(#Seg, -1, "", RadSymbolImage(#RadSymbol_Play))
RadAddGadgetItem(#Seg, -1, "", RadSymbolImage(#RadSymbol_Pause))
RadAddGadgetItem(#Seg, -1, "", RadSymbolImage(#RadSymbol_Stop))
RadAddGadgetItem(#Seg, -1, "Repetir", RadSymbolImage(#RadSymbol_Refresh))
RadSetGadgetState(#Seg, 0)

RadTreeGadget(#Tree, x, 60, 240, 230)
RadAddGadgetItem(#Tree, -1, "Proyecto", 0, 0)
RadAddGadgetItem(#Tree, -1, "Escenas", 0, 1)
RadAddGadgetItem(#Tree, -1, "nivel1.scn", 0, 2)
RadAddGadgetItem(#Tree, -1, "nivel2.scn", 0, 2)
RadAddGadgetItem(#Tree, -1, "Scripts", 0, 1)
RadAddGadgetItem(#Tree, -1, "jugador.pb", 0, 2)
RadAddGadgetItem(#Tree, -1, "Ajustes", 0, 1)
RadSetGadgetItemIcon(#Tree, 0, RadSymbolImage(#RadSymbol_Home), #RadIcon_Tint)
RadSetGadgetItemIcon(#Tree, 1, RadSymbolImage(#RadSymbol_Folder), #RadIcon_Tint, RGB(230, 170, 40))
RadSetGadgetItemIcon(#Tree, 2, RadSymbolImage(#RadSymbol_File), #RadIcon_Tint)
RadSetGadgetItemIcon(#Tree, 3, RadSymbolImage(#RadSymbol_File), #RadIcon_Tint)
RadSetGadgetItemIcon(#Tree, 4, RadSymbolImage(#RadSymbol_Folder), #RadIcon_Tint, RGB(230, 170, 40))
RadSetGadgetItemIcon(#Tree, 5, RadSymbolImage(#RadSymbol_Edit), #RadIcon_Tint, RGB(60, 140, 230))
RadSetGadgetItemIcon(#Tree, 6, RadSymbolImage(#RadSymbol_Settings), #RadIcon_Tint)
For i = 0 To RadCountGadgetItems(#Tree) - 1 : RadSetGadgetItemState(#Tree, i, #PB_Tree_Expanded) : Next

ButtonImageGadget(#Native, x, 300, 40, 40, ImageID(RadSymbolImage(#RadSymbol_Save, 24, RGB(40, 40, 40))))
GadgetToolTip(#Native, "ButtonImageGadget nativo")

RadButtonGadget(#BtnDark, x, 360, 240, 32, "Tema oscuro", #PB_Button_Toggle)
RadSetGadgetIcon(#BtnDark, RadSymbolImage(#RadSymbol_Eye), #RadIcon_Tint)
RadButtonGadget(#BtnDisable, x, 400, 240, 32, "Deshabilitar la rejilla", #PB_Button_Toggle)
RadSetGadgetIcon(#BtnDisable, RadSymbolImage(#RadSymbol_Lock), #RadIcon_Tint)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #BtnDark
          If RadEventType() = #PB_EventType_LeftClick
            If RadGetGadgetState(#BtnDark) : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
            RadApplyThemeToWindow(#Win)
          EndIf
        Case #BtnDisable
          If RadEventType() = #PB_EventType_LeftClick
            For i = 0 To #RadSymbol_Count - 1 : RadDisableGadget(#FirstIcon + i, RadGetGadgetState(#BtnDisable)) : Next
          EndIf
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver
