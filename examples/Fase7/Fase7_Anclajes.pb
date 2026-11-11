;==============================================================================
; Radget - Prueba de los anclajes (fase 7)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar (redimensionando la ventana):
;  1. Barra superior: el segmento queda a la izquierda, la búsqueda se estira y
;     los botones "Guardar" / "Ejecutar" siguen al borde derecho.
;  2. El Splitter se estira en los dos ejes; al mover su barra o la ventana, el
;     Panel de la derecha se recoloca y, dentro de la pestaña "Escena", la
;     tarjeta (Container) se estira, su lista también y los botones de la
;     tarjeta siguen a su esquina inferior derecha (anclajes en cascada).
;  3. Pestaña "Centrado": el botón queda centrado en los dos ejes.
;  4. Pestaña "Desplazable": dentro del ScrollArea, los botones se anclan al
;     área interior, que mide como mínimo la zona visible: con la ventana
;     grande el botón de abajo a la derecha sigue a la esquina; "Ampliar
;     interior" lo lleva a la nueva esquina del área.
;  5. Barra inferior: el texto de estado se estira y la barra de progreso sigue
;     a la esquina inferior derecha.
;  6. "Mover a mano" usa RadResizeGadget: el botón toma sus nuevas distancias y
;     sigue anclado desde ahí.
;  7. No se llama a ResizeGadget en el bucle de eventos: todo lo hace Radget.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #Tools
  #Search
  #Save
  #Run
  #Tree
  #Panel
  #Card
  #CardTitle
  #CardList
  #CardOk
  #CardCancel
  #Center
  #Scroll
  #ScrollBtn1
  #ScrollBtn2
  #Grow
  #Split
  #Status
  #Progress
  #Move
EndEnumeration

Define Event, i, Grown, Moved

OpenWindow(#Win, 0, 0, 900, 600, "Radget " + #Radget_Version$ + " - Anclajes", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_MaximizeGadget | #PB_Window_ScreenCentered)
WindowBounds(#Win, 560, 380, #PB_Ignore, #PB_Ignore)
RadApplyThemeToWindow(#Win)

; barra superior
RadSegmentGadget(#Tools, 10, 10, 240, 30)
RadAddGadgetItem(#Tools, -1, "Mover")
RadAddGadgetItem(#Tools, -1, "Rotar")
RadAddGadgetItem(#Tools, -1, "Escalar")
RadSetGadgetState(#Tools, 0)
RadStringGadget(#Search, 260, 10, 420, 30, "")
RadSetGadgetPlaceholder(#Search, "Buscar...")
RadButtonGadget(#Save, 690, 10, 95, 30, "Guardar")
RadButtonGadget(#Run, 795, 10, 95, 30, "Ejecutar", #PB_Button_Default)

RadSetGadgetAnchor(#Tools, #RadAnchor_Left | #RadAnchor_Top)
RadSetGadgetAnchor(#Search, #RadAnchor_Left | #RadAnchor_Right | #RadAnchor_Top)
RadSetGadgetAnchor(#Save, #RadAnchor_Right | #RadAnchor_Top)
RadSetGadgetAnchor(#Run, #RadAnchor_Right | #RadAnchor_Top)

; zona central: árbol | panel, en un Splitter
RadTreeGadget(#Tree, 0, 0, 100, 100)
For i = 1 To 5
  RadAddGadgetItem(#Tree, -1, "Grupo " + Str(i), 0, 0)
  RadAddGadgetItem(#Tree, -1, "Malla", 0, 1)
  RadAddGadgetItem(#Tree, -1, "Luz", 0, 1)
Next

RadPanelGadget(#Panel, 0, 0, 600, 480)
RadSetGadgetAttribute(#Panel, #RadPanel_TabStyle, #RadTabs_Underline)
RadAddGadgetItem(#Panel, -1, "Escena")
  RadContainerGadget(#Card, 10, 10, 560, 420, #PB_Container_Flat)
  RadSetGadgetStyle(#Card, "Card")
    RadTextGadget(#CardTitle, 12, 10, 300, 24, "Tarjeta (Container anclado a todo)")
    RadListIconGadget(#CardList, 12, 40, 534, 320, "Recurso", 260, #PB_ListIcon_FullRowSelect)
    RadAddGadgetColumn(#CardList, 1, "Tipo", 120)
    For i = 1 To 40
      RadAddGadgetItem(#CardList, -1, "Recurso " + Str(i) + #LF$ + "textura")
    Next
    RadButtonGadget(#CardOk, 346, 372, 95, 32, "Aceptar", #PB_Button_Default)
    RadButtonGadget(#CardCancel, 451, 372, 95, 32, "Cancelar")
    RadSetGadgetAnchor(#CardTitle, #RadAnchor_Left | #RadAnchor_Top)
    RadSetGadgetAnchor(#CardList, #RadAnchor_All)
    RadSetGadgetAnchor(#CardOk, #RadAnchor_Right | #RadAnchor_Bottom)
    RadSetGadgetAnchor(#CardCancel, #RadAnchor_Right | #RadAnchor_Bottom)
  RadCloseGadgetList()
  RadSetGadgetAnchor(#Card, #RadAnchor_All)
RadAddGadgetItem(#Panel, -1, "Centrado")
  RadButtonGadget(#Center, 230, 200, 140, 40, "En el centro")
  RadSetGadgetAnchor(#Center, #RadAnchor_HCenter | #RadAnchor_VCenter)
RadAddGadgetItem(#Panel, -1, "Desplazable")
  RadScrollAreaGadget(#Scroll, 10, 10, 560, 420, 800, 700)
    RadButtonGadget(#ScrollBtn1, 10, 10, 200, 32, "Arriba a la izquierda")
    RadButtonGadget(#ScrollBtn2, 590, 658, 200, 32, "Abajo a la derecha")
    RadButtonGadget(#Grow, 10, 52, 200, 32, "Ampliar interior", #PB_Button_Toggle)
    RadSetGadgetAnchor(#ScrollBtn2, #RadAnchor_Right | #RadAnchor_Bottom)
  RadCloseGadgetList()
  RadSetGadgetAnchor(#Scroll, #RadAnchor_All)
RadCloseGadgetList()

RadSplitterGadget(#Split, 10, 50, 880, 500, #Tree, #Panel, #PB_Splitter_Vertical)
RadSetGadgetState(#Split, 240)
RadSetGadgetAnchor(#Split, #RadAnchor_All)

; barra inferior
RadTextGadget(#Status, 10, 562, 560, 26, "Listo")
RadButtonGadget(#Move, 580, 560, 120, 30, "Mover a mano")
RadProgressBarGadget(#Progress, 710, 566, 180, 18, 0, 100)
RadSetGadgetState(#Progress, #PB_ProgressBar_Unknown)
RadSetGadgetAnchor(#Status, #RadAnchor_Left | #RadAnchor_Right | #RadAnchor_Bottom)
RadSetGadgetAnchor(#Move, #RadAnchor_Right | #RadAnchor_Bottom)
RadSetGadgetAnchor(#Progress, #RadAnchor_Right | #RadAnchor_Bottom)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_SizeWindow
      RadSetGadgetText(#Status, "Ventana: " + Str(WindowWidth(#Win)) + " x " + Str(WindowHeight(#Win)))
    Case #PB_Event_Gadget
      If RadEventType() = #RadEventType_Ignored : Continue : EndIf
      Select EventGadget()
        Case #Grow
          Grown = RadGetGadgetState(#Grow)
          If Grown
            RadSetGadgetAttribute(#Scroll, #PB_ScrollArea_InnerWidth, 1200)
            RadSetGadgetAttribute(#Scroll, #PB_ScrollArea_InnerHeight, 1000)
          Else
            RadSetGadgetAttribute(#Scroll, #PB_ScrollArea_InnerWidth, 800)
            RadSetGadgetAttribute(#Scroll, #PB_ScrollArea_InnerHeight, 700)
          EndIf
        Case #Move
          ; RadResizeGadget vuelve a tomar las distancias: queda 60 px más a la izquierda
          Moved = 1 - Moved
          If Moved
            RadResizeGadget(#Move, GadgetX(#Move) - 60, #PB_Ignore, #PB_Ignore, #PB_Ignore)
          Else
            RadResizeGadget(#Move, GadgetX(#Move) + 60, #PB_Ignore, #PB_Ignore, #PB_Ignore)
          EndIf
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 beta 4 (Linux - x64)
; CursorPosition = 60
; FirstLine = 46
; EnableXP
; DPIAware
; DisableDebugger