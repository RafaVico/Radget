;==============================================================================
; Radget - Botones de elemento en RadTreeGadget (jerarquía de escena)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Cada elemento tiene un ojo y un candado a la derecha, antes de la
;     insignia. Apagados se ven tenues; en la fila elegida, del color de su texto.
;  2. Pulsar un botón cambia su estado sin seleccionar, sin desplegar y sin
;     empezar un arrastre; el registro muestra el elemento (índice de siempre).
;  3. "Escena" no tiene candado (#RadItemButton_Hidden).
;  4. Ocultar un grupo oculta también sus hijos (lo hace el programa).
;  5. "Botones delante" (#RadListView_ButtonsLeft): pasan al principio de la
;     fila; la sangría, las guías y las flechas se apartan y el clic en la flecha
;     sigue desplegando.
;  6. Arrastrar un elemento (por el texto) lo mueve con su rama, y sus botones
;     conservan el estado.
;  7. "Selección suave" (#RadList_SoftSelect): los botones de la fila elegida
;     conservan sus colores.
;  8. Doble clic en un botón no despliega ni manda LeftDoubleClick.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Gadgets
  #Arbol
  #Left
  #Soft
  #Dark
  #Add
  #Log
EndEnumeration

Define Event, Ojo, Candado, Item, Boton, Estado, i, Nivel, n

Procedure AddLog(Text$)
  RadAddGadgetItem(#Log, 0, Text$)
EndProcedure

OpenWindow(0, 0, 0, 760, 460, "Radget " + #Radget_Version$ + " - Botones de elemento en el árbol", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(0)

RadTreeGadget(#Arbol, 10, 10, 320, 340)
Ojo     = RadAddGadgetItemButton(#Arbol, RadSymbolImage(#RadSymbol_Eye), RadSymbolImage(#RadSymbol_EyeOff))
Candado = RadAddGadgetItemButton(#Arbol, RadSymbolImage(#RadSymbol_Lock), RadSymbolImage(#RadSymbol_LockOpen), #False)
RadAddGadgetItem(#Arbol, -1, "Escena", 0, 0)
RadAddGadgetItem(#Arbol, -1, "Cámaras", 0, 1)
RadAddGadgetItem(#Arbol, -1, "Cámara principal", 0, 2)
RadAddGadgetItem(#Arbol, -1, "Luces", 0, 1)
RadAddGadgetItem(#Arbol, -1, "Sol", 0, 2)
RadAddGadgetItem(#Arbol, -1, "Relleno", 0, 2)
RadAddGadgetItem(#Arbol, -1, "Geometría", 0, 1)
RadAddGadgetItem(#Arbol, -1, "Casa", 0, 2)
RadAddGadgetItem(#Arbol, -1, "Tejado", 0, 3)
RadAddGadgetItem(#Arbol, -1, "Paredes", 0, 3)
RadAddGadgetItem(#Arbol, -1, "Molino con un nombre bastante largo", 0, 2)
RadAddGadgetItem(#Arbol, -1, "Terreno", 0, 2)
For i = 0 To RadCountGadgetItems(#Arbol) - 1
  RadSetGadgetItemState(#Arbol, i, #PB_Tree_Expanded)
Next
RadSetGadgetItemIcon(#Arbol, 1, RadSymbolImage(#RadSymbol_Folder), #RadIcon_Tint)
RadSetGadgetItemIcon(#Arbol, 3, RadSymbolImage(#RadSymbol_Folder), #RadIcon_Tint)
RadSetGadgetItemIcon(#Arbol, 6, RadSymbolImage(#RadSymbol_Folder), #RadIcon_Tint)
RadSetGadgetItemBadge(#Arbol, 7, "3")
RadSetGadgetItemButtonState(#Arbol, 0, Candado, #RadItemButton_Hidden)
RadSetGadgetItemButtonState(#Arbol, 5, Ojo, #False)
RadSetGadgetItemButtonState(#Arbol, 11, Candado, #True)
RadSetGadgetAttribute(#Arbol, #RadTree_DragDrop, #True)
RadSetGadgetState(#Arbol, 7)

RadCheckBoxGadget(#Left, 10, 358, 160, 26, "Botones delante")
RadCheckBoxGadget(#Soft, 170, 358, 160, 26, "Selección suave")
RadToggleGadget(#Dark, 10, 392, 160, 26, "Tema oscuro")
RadButtonGadget(#Add, 170, 390, 160, 30, "Añadir a Geometría")
RadListViewGadget(#Log, 340, 10, 410, 440)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #Arbol
          Select RadEventType()
            Case #RadEventType_ItemButton
              Item   = RadGetGadgetClickedItem(#Arbol)
              Boton  = RadGetGadgetClickedButton(#Arbol)
              Estado = RadGetGadgetItemButtonState(#Arbol, Item, Boton)
              AddLog(RadGetGadgetItemText(#Arbol, Item) + " (" + Str(Item) + "): botón " + Str(Boton) + " = " + Str(Estado))
              ; el ojo de un grupo se aplica también a su rama
              If Boton = Ojo
                Nivel = RadGetGadgetItemAttribute(#Arbol, Item, #PB_Tree_SubLevel)
                i = Item + 1
                While i < RadCountGadgetItems(#Arbol) And RadGetGadgetItemAttribute(#Arbol, i, #PB_Tree_SubLevel) > Nivel
                  RadSetGadgetItemButtonState(#Arbol, i, Ojo, Estado)
                  i + 1
                Wend
              EndIf
            Case #RadEventType_ItemDrop
              RadMoveTreeItem(#Arbol, RadGetDragItem(#Arbol), RadGetDropItem(#Arbol), RadGetDropPosition(#Arbol))
              AddLog("Movido: " + RadGetGadgetText(#Arbol))
            Case #PB_EventType_LeftClick
              AddLog("Clic en " + RadGetGadgetText(#Arbol))
            Case #PB_EventType_LeftDoubleClick
              AddLog("Doble clic en " + RadGetGadgetText(#Arbol))
          EndSelect
        Case #Left
          If RadEventType() = #PB_EventType_LeftClick
            RadSetGadgetAttribute(#Arbol, #RadListView_ButtonsLeft, RadGetGadgetState(#Left))
          EndIf
        Case #Soft
          If RadEventType() = #PB_EventType_LeftClick
            RadSetGadgetAttribute(#Arbol, #RadList_SoftSelect, RadGetGadgetState(#Soft))
          EndIf
        Case #Add
          If RadEventType() = #PB_EventType_LeftClick
            n + 1
            RadAddGadgetItem(#Arbol, 7, "Objeto " + Str(n), 0, 2)    ; primer hijo de Geometría
            AddLog("Añadido: Objeto " + Str(n))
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
