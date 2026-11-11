;==============================================================================
; Radget - Nitidez de los gadgets de una sola pasada (fase 7, rendimiento)
;------------------------------------------------------------------------------
; Los gadgets sin texto (ScrollBar, ProgressBar, ButtonImage, Image, Container,
; pestañas del Panel, ScrollArea, Splitter) se dibujan en una sola pasada
; vectorial y calculan su escala con VectorOutputWidth().
; Compilar con "Enable DPI aware executable" y probar a 100, 125, 150 y 200 %.
;
; Qué comprobar:
;  1. Los bordes y las esquinas de la columna derecha (una pasada) son igual de
;     nítidos que los de la izquierda (tres pasadas: Button, String, ListView).
;  2. Nada sale desplazado, cortado ni a otra escala (más grande o más pequeño).
;  3. La línea de abajo muestra la escala del escritorio.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  ; tres pasadas
  #Button
  #String
  #List
  ; una pasada
  #Progress
  #HScroll
  #VScroll
  #ImgButton
  #Image
  #Card
  #InCard
  #Panel
  #Split
  #SplitA
  #SplitB
  #Info
  #Dark
EndEnumeration

Enumeration Images
  #Img
EndEnumeration

Define Event, i

; imagen de prueba: un círculo y una cruz finos
CreateImage(#Img, 48, 48, 32, #PB_Image_Transparent)
If StartVectorDrawing(ImageVectorOutput(#Img))
  VectorSourceColor(RGBA(0, 103, 192, 255))
  AddPathCircle(24, 24, 18)
  StrokePath(2)
  MovePathCursor(14, 24) : AddPathLine(34, 24)
  MovePathCursor(24, 14) : AddPathLine(24, 34)
  StrokePath(2)
  StopVectorDrawing()
EndIf

OpenWindow(#Win, 0, 0, 640, 470, "Radget " + #Radget_Version$ + " - Nitidez (una pasada)", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)
RadThemeSetValue("Light", #RadValue_Radius, 8)
RadThemeSetValue("Dark", #RadValue_Radius, 8)

; izquierda: tres pasadas (con texto)
RadButtonGadget(#Button, 16, 16, 280, 34, "Button (tres pasadas)")
RadStringGadget(#String, 16, 60, 280, 30, "String (tres pasadas)")
RadListViewGadget(#List, 16, 100, 280, 160)
For i = 1 To 30 : RadAddGadgetItem(#List, -1, "Elemento " + Str(i)) : Next

; derecha: una pasada
RadProgressBarGadget(#Progress, 316, 16, 300, 20, 0, 100)
RadSetGadgetState(#Progress, 60)
RadScrollBarGadget(#HScroll, 316, 46, 300, 16, 0, 100, 20)
RadScrollBarGadget(#VScroll, 600, 72, 16, 188, 0, 100, 20, #PB_ScrollBar_Vertical)
RadButtonImageGadget(#ImgButton, 316, 72, 60, 60, ImageID(#Img))
RadImageGadget(#Image, 386, 72, 60, 60, ImageID(#Img), #PB_Image_Border)
RadContainerGadget(#Card, 456, 72, 134, 60, #PB_Container_Flat)
RadSetGadgetStyle(#Card, "Card")
  RadProgressBarGadget(#InCard, 10, 22, 114, 16, 0, 100)
  RadSetGadgetState(#InCard, 35)
RadCloseGadgetList()

RadPanelGadget(#Panel, 316, 142, 274, 118)
RadAddGadgetItem(#Panel, -1, "Pestaña 1")
RadAddGadgetItem(#Panel, -1, "Pestaña 2")
RadCloseGadgetList()

RadContainerGadget(#SplitA, 0, 0, 10, 10, #PB_Container_Flat)
RadCloseGadgetList()
RadContainerGadget(#SplitB, 0, 0, 10, 10, #PB_Container_Flat)
RadCloseGadgetList()
RadSplitterGadget(#Split, 16, 276, 600, 110, #SplitA, #SplitB, #PB_Splitter_Vertical)

RadButtonGadget(#Dark, 16, 400, 160, 34, "Tema oscuro", #PB_Button_Toggle)
RadTextGadget(#Info, 190, 408, 430, 24, "Escala del escritorio: " + StrD(DesktopResolutionX() * 100, 0) + " %")

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      If RadEventType() = #RadEventType_Ignored : Continue : EndIf
      If EventGadget() = #Dark
        If RadGetGadgetState(#Dark) : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
      EndIf
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 beta 4 (Linux - x64)
; Optimizer
; EnableXP
; DPIAware
; Compiler = PureBasic 6.50 beta 4 (Linux - x64)