;==============================================================================
; Radget - Botones de elemento en RadListViewGadget (panel de capas)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Cada fila tiene un ojo (visible / oculta) y un candado (bloqueada /
;     libre) a la derecha. Apagados se ven tenues; en la fila elegida, del color
;     de su texto. Bajo el ratón, un fondo suave.
;  2. Pulsar un botón cambia su estado sin cambiar la fila elegida, y el registro
;     muestra la fila, el botón y el estado nuevo (#RadEventType_ItemButton).
;  3. "Fondo" no tiene candado (#RadItemButton_Hidden).
;  4. "Bloquear todo" y "Mostrar todo" cambian los estados desde el programa.
;  5. "Añadir capa": la fila nueva aparece con el estado por defecto (visible,
;     sin bloquear).
;  6. Las capas bloqueadas no se pueden ocultar: el programa deshace el cambio.
;  7. Clic en el texto: selección normal (LeftClick); doble clic en un botón no
;     manda LeftDoubleClick.
;  8. "Botones delante" (#RadListView_ButtonsLeft): pasan al principio de la
;     fila y el texto empieza después; el ratón los sigue encontrando.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Gadgets
  #Capas
  #Add
  #LockAll
  #ShowAll
  #Dark
  #Left
  #Log
EndEnumeration

Define Event, Ojo, Candado, Capa, Boton, i, n

Procedure AddLog(Text$)
  RadAddGadgetItem(#Log, 0, Text$)
EndProcedure

OpenWindow(0, 0, 0, 720, 420, "Radget " + #Radget_Version$ + " - Botones de elemento", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(0)

RadListViewGadget(#Capas, 10, 10, 280, 300)
Ojo     = RadAddGadgetItemButton(#Capas, RadSymbolImage(#RadSymbol_Eye), RadSymbolImage(#RadSymbol_EyeOff))
Candado = RadAddGadgetItemButton(#Capas, RadSymbolImage(#RadSymbol_Lock), RadSymbolImage(#RadSymbol_LockOpen), #False)
RadAddGadgetItem(#Capas, -1, "Fondo")
RadAddGadgetItem(#Capas, -1, "Terreno")
RadAddGadgetItem(#Capas, -1, "Edificios")
RadAddGadgetItem(#Capas, -1, "Vegetación")
RadAddGadgetItem(#Capas, -1, "Personajes")
RadAddGadgetItem(#Capas, -1, "Interfaz con un nombre bastante largo")
RadSetGadgetItemButtonState(#Capas, 0, Candado, #RadItemButton_Hidden)
RadSetGadgetItemButtonState(#Capas, 3, Ojo, #False)
RadSetGadgetItemButtonState(#Capas, 1, Candado, #True)
RadSetGadgetState(#Capas, 2)

RadButtonGadget(#Add, 10, 320, 135, 30, "Añadir capa")
RadButtonGadget(#LockAll, 155, 320, 135, 30, "Bloquear todo")
RadButtonGadget(#ShowAll, 10, 356, 135, 30, "Mostrar todo")
RadToggleGadget(#Dark, 155, 358, 135, 26, "Tema oscuro")
RadCheckBoxGadget(#Left, 10, 392, 280, 24, "Botones delante")
RadListViewGadget(#Log, 300, 10, 410, 400)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #Capas
          Select RadEventType()
            Case #RadEventType_ItemButton
              Capa = RadGetGadgetClickedItem(#Capas)
              Boton = RadGetGadgetClickedButton(#Capas)
              ; una capa bloqueada no se puede ocultar: deshacer
              If Boton = Ojo And RadGetGadgetItemButtonState(#Capas, Capa, Candado) = #True
                RadSetGadgetItemButtonState(#Capas, Capa, Ojo, #True)
                AddLog(RadGetGadgetItemText(#Capas, Capa) + ": bloqueada, no se oculta")
              Else
                AddLog(RadGetGadgetItemText(#Capas, Capa) + ": botón " + Str(Boton) + " = " + Str(RadGetGadgetItemButtonState(#Capas, Capa, Boton)))
              EndIf
            Case #PB_EventType_LeftClick
              AddLog("Clic en " + RadGetGadgetText(#Capas))
            Case #PB_EventType_LeftDoubleClick
              AddLog("Doble clic en " + RadGetGadgetText(#Capas))
          EndSelect
        Case #Add
          If RadEventType() = #PB_EventType_LeftClick
            n = RadCountGadgetItems(#Capas)
            RadAddGadgetItem(#Capas, -1, "Capa " + Str(n + 1))
            AddLog("Añadida: Capa " + Str(n + 1))
          EndIf
        Case #LockAll, #ShowAll
          If RadEventType() = #PB_EventType_LeftClick
            For i = 0 To RadCountGadgetItems(#Capas) - 1
              If EventGadget() = #LockAll
                If RadGetGadgetItemButtonState(#Capas, i, Candado) <> #RadItemButton_Hidden
                  RadSetGadgetItemButtonState(#Capas, i, Candado, #True)
                EndIf
              Else
                RadSetGadgetItemButtonState(#Capas, i, Ojo, #True)
              EndIf
            Next
          EndIf
        Case #Left
          If RadEventType() = #PB_EventType_LeftClick
            RadSetGadgetAttribute(#Capas, #RadListView_ButtonsLeft, RadGetGadgetState(#Left))
          EndIf
        Case #Dark
          If RadEventType() = #PB_EventType_LeftClick
            If RadGetGadgetState(#Dark) : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
            RadApplyThemeToWindow(0)
          EndIf
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver
