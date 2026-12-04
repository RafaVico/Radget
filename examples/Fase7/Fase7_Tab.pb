;==============================================================================
; Radget - Navegación con Tab (fase 7)
;------------------------------------------------------------------------------
; En GTK el canvas no recibe Tab: Radget pone atajos de ventana para Tab y
; Mayús+Tab mientras el foco está en un gadget Radget y elige el siguiente.
;
; Qué comprobar (empezar con un clic en "1"):
;  1. Tab recorre 1, 2, 3... en el ORDEN DE CREACIÓN (los números), aunque en la
;     pantalla estén desordenados. Mayús+Tab vuelve hacia atrás. Al final da la vuelta.
;  2. Grupo de opciones: Tab entra solo en la opción elegida (las flechas cambian
;     de opción dentro del grupo).
;  3. "Oculto" y "Deshabilitado" no reciben el foco (con los botones de abajo
;     se muestran / habilitan y entonces sí).
;  4. Tras el 5 viene la barra de pestañas del Panel (Izquierda/Derecha cambian
;     de pestaña) y luego el 6. Los gadgets de la pestaña oculta no reciben el foco.
;  5. El StringGadget NATIVO no se alcanza con Tab desde los gadgets Radget (sí con
;     el ratón); desde él, Tab es la del sistema (va por posición en pantalla).
;  6. ListIcon con celdas editables: sin editar, Tab pasa al gadget siguiente;
;     editando, a la celda siguiente.
;  7. El registro muestra los eventos de menú que llegan al bucle ($5AD8/$5AD9).
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #G1
  #G2
  #G3
  #Opt1
  #Opt2
  #Opt3
  #G7
  #BtnHidden          ; no #Hidden: en Windows es una constante del sistema
  #Disabled
  #Panel
  #P1
  #P2
  #Native
  #List
  #G14
  #BtnShow
  #BtnEnable
  #Log
EndEnumeration

Define Event, i

OpenWindow(#Win, 0, 0, 760, 560, "Radget " + #Radget_Version$ + " - Tab", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

; creados en un orden distinto al de la pantalla
RadButtonGadget(#G1, 16, 200, 160, 30, "1 (abajo)")
RadStringGadget(#G2, 16, 16, 160, 30, "2 (arriba)")
RadButtonGadget(#G3, 200, 110, 160, 30, "3 (en medio)")
RadOptionGadget(#Opt1, 200, 16, 160, 24, "4 opción A")
RadOptionGadget(#Opt2, 200, 42, 160, 24, "4 opción B")
RadOptionGadget(#Opt3, 200, 68, 160, 24, "4 opción C")
RadSetGadgetState(#Opt2, #True)
RadCheckBoxGadget(#G7, 16, 110, 160, 24, "5 casilla")
RadButtonGadget(#BtnHidden, 16, 150, 160, 30, "Oculto")
RadHideGadget(#BtnHidden, #True)
RadButtonGadget(#Disabled, 200, 150, 160, 30, "Deshabilitado")
RadDisableGadget(#Disabled, #True)

RadPanelGadget(#Panel, 380, 16, 360, 140)
RadAddGadgetItem(#Panel, -1, "Pestaña 1")
  RadStringGadget(#P1, 16, 16, 200, 30, "6 en pestaña 1")
RadAddGadgetItem(#Panel, -1, "Pestaña 2")
  RadStringGadget(#P2, 16, 16, 200, 30, "(pestaña 2)")
RadCloseGadgetList()

StringGadget(#Native, 380, 170, 360, 28, "StringGadget nativo")

RadListIconGadget(#List, 16, 250, 400, 200, "Nombre", 150, #PB_ListIcon_GridLines)
RadAddGadgetColumn(#List, 1, "Valor", 100)
RadSetGadgetAttribute(#List, #RadListIcon_Editable, #True)
For i = 1 To 6 : RadAddGadgetItem(#List, -1, "7 fila " + Str(i) + #LF$ + Str(i * 10)) : Next
RadSetGadgetState(#List, 0)

RadButtonGadget(#G14, 430, 250, 160, 30, "8 (último)")

RadButtonGadget(#BtnShow, 16, 470, 180, 30, "Mostrar oculto", #PB_Button_Toggle)
RadButtonGadget(#BtnEnable, 206, 470, 180, 30, "Habilitar", #PB_Button_Toggle)
ListViewGadget(#Log, 430, 300, 310, 240)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Menu
      AddGadgetItem(#Log, -1, "Menú $" + Hex(EventMenu()) + " (foco: " + Str(GetActiveGadget()) + ")")
      SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
    Case #PB_Event_Gadget
      If RadEventType() = #RadEventType_Ignored : Continue : EndIf
      Select EventGadget()
        Case #BtnShow : RadHideGadget(#BtnHidden, Bool(RadGetGadgetState(#BtnShow) = 0))
        Case #BtnEnable : RadDisableGadget(#Disabled, Bool(RadGetGadgetState(#BtnEnable) = 0))
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 (Windows - x64)
; CursorPosition = 29
; EnableXP
; DPIAware