;==============================================================================
; Radget - Gadgets sin borde (#RadGadget_BorderLess)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Arriba, con borde (como siempre); abajo, dentro de una tarjeta, los mismos
;     gadgets con #RadGadget_BorderLess: sin línea de borde ni anillo de foco y
;     sin hueco; las barras de desplazamiento llegan al borde.
;     La tarjeta (Container con estilo "Card") también lleva el flag: fondo de
;     superficie y esquinas redondeadas, sin la línea.
;  2. Con el foco, la selección usa el color de acento (sin foco, el tono gris).
;  3. Cambiar de tema y deshabilitar.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #List1
  #Icons1
  #Tree1
  #Edit1
  #Card
  #List2
  #Icons2
  #Tree2
  #Edit2
  #Dark
  #Disable
EndEnumeration

Define Event, i, Text$

Procedure Fill(List, Icons, Tree, Edit, Text$)
  Protected i
  For i = 1 To 30
    RadAddGadgetItem(List, -1, "Elemento " + Str(i))
    RadAddGadgetItem(Icons, -1, "Recurso " + Str(i) + #LF$ + "textura")
  Next
  For i = 1 To 8
    RadAddGadgetItem(Tree, -1, "Grupo " + Str(i), 0, 0)
    RadAddGadgetItem(Tree, -1, "Malla", 0, 1)
    RadAddGadgetItem(Tree, -1, "Luz", 0, 1)
  Next
  RadSetGadgetText(Edit, Text$)
EndProcedure

For i = 1 To 40 : Text$ = Text$ + "Línea " + Str(i) + " del editor" + #LF$ : Next

OpenWindow(#Win, 0, 0, 900, 560, "Radget " + #Radget_Version$ + " - Sin borde", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)
RadThemeSetValue("Dark", #RadValue_Radius, 14)

RadListViewGadget(#List1, 16, 16, 200, 220)
RadListIconGadget(#Icons1, 226, 16, 220, 220, "Nombre", 120, #PB_ListIcon_FullRowSelect)
RadAddGadgetColumn(#Icons1, 1, "Tipo", 80)
RadTreeGadget(#Tree1, 456, 16, 200, 220)
RadEditorGadget(#Edit1, 666, 16, 218, 220)
Fill(#List1, #Icons1, #Tree1, #Edit1, Text$)

RadContainerGadget(#Card, 16, 252, 868, 240, #PB_Container_Flat | #RadGadget_BorderLess)
RadSetGadgetStyle(#Card, "Card")
  RadListViewGadget(#List2, 0, 0, 217, 240, #RadGadget_BorderLess)
  RadListIconGadget(#Icons2, 217, 0, 217, 240, "Nombre", 120, #PB_ListIcon_FullRowSelect | #RadGadget_BorderLess)
  RadAddGadgetColumn(#Icons2, 1, "Tipo", 80)
  RadTreeGadget(#Tree2, 434, 0, 217, 240, #RadGadget_BorderLess)
  RadEditorGadget(#Edit2, 651, 0, 217, 240, #RadGadget_BorderLess)
  Fill(#List2, #Icons2, #Tree2, #Edit2, Text$)
RadCloseGadgetList()

RadButtonGadget(#Dark, 16, 508, 160, 34, "Tema oscuro", #PB_Button_Toggle)
RadButtonGadget(#Disable, 186, 508, 160, 34, "Deshabilitar", #PB_Button_Toggle)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      If RadEventType() = #RadEventType_Ignored : Continue : EndIf
      Select EventGadget()
        Case #Dark
          If RadGetGadgetState(#Dark) : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
        Case #Disable
          For i = #List1 To #Edit2 : RadDisableGadget(i, RadGetGadgetState(#Disable)) : Next
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 beta 4 (Linux - x64)
; CursorPosition = 55
; FirstLine = 32
; Folding = -
; EnableXP
; DPIAware