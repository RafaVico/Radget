;==============================================================================
; Radget - Menús: cambiar un menú ya creado (archivos recientes)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Archivo > Recientes empieza deshabilitado (lista vacía): no se abre.
;  2. "Abrir un archivo" (botón o Archivo > Abrir…) añade un nombre al principio
;     de la lista (como mucho 6; uno repetido sube al principio). El submenú se
;     rehace con RadClearSubMenu + RadEditSubMenu ... RadCloseSubMenu, con un
;     separador y "Borrar la lista" al final.
;  3. Elegir un reciente lo manda al registro y lo sube al principio.
;  4. "Borrar la lista" lo vacía y Recientes vuelve a deshabilitarse.
;  5. Clic derecho en el fondo: menú emergente de Radget con la misma lista.
;     "Menú nativo" (botón): la misma lista en un menú nativo (#RadMenu_Native):
;     cada cambio rehace el menú nativo a partir del modelo.
;  6. "Quitar Guardar como": RadRemoveMenuItem quita esa opción del menú.
;  7. Con un menú abierto no se puede pulsar un botón, pero el atajo Ctrl+O sí
;     funciona con la barra abierta: el menú se cierra al cambiar.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Menus
  #Menu
  #Popup
  #PopupNative
EndEnumeration

#MaxRecent = 6

Enumeration MenuItems 1
  #New
  #Open
  #Save
  #SaveAs
  #Quit
  #ClearRecent
  #SubRecent                ; número del submenú (no manda eventos)
  #Recent0                  ; #Recent0 .. #Recent0 + #MaxRecent - 1
EndEnumeration

Enumeration Gadgets
  #BtnOpen
  #BtnNative
  #BtnRemove
  #Log
EndEnumeration

Global NewList Recent.s()
Define Event, Id, Name$, i
Global Counter

Procedure AddLog(Text$)
  RadAddGadgetItem(#Log, 0, Text$)
EndProcedure

; Rellena el submenú de recientes de un menú
Procedure FillRecent(Menu)
  RadClearSubMenu(Menu, #SubRecent)
  If RadEditSubMenu(Menu, #SubRecent)
    ForEach Recent()
      RadMenuItem(#Recent0 + ListIndex(Recent()), "&" + Str(ListIndex(Recent()) + 1) + "  " + Recent())
    Next
    If ListSize(Recent())
      RadMenuBar()
      RadMenuItem(#ClearRecent, "Borrar la lista", RadSymbolImage(#RadSymbol_Delete))
    EndIf
    RadCloseSubMenu()
  EndIf
  RadDisableMenuItem(Menu, #SubRecent, Bool(ListSize(Recent()) = 0))
EndProcedure

Procedure UpdateRecent()
  FillRecent(#Menu)
  FillRecent(#Popup)
  FillRecent(#PopupNative)
EndProcedure

; Pone un archivo al principio de la lista
Procedure AddRecent(Name$)
  ForEach Recent()
    If Recent() = Name$ : DeleteElement(Recent()) : Break : EndIf
  Next
  FirstElement(Recent())
  InsertElement(Recent())
  Recent() = Name$
  While ListSize(Recent()) > #MaxRecent
    LastElement(Recent()) : DeleteElement(Recent())
  Wend
  UpdateRecent()
EndProcedure

Procedure OpenSomething()
  Counter + 1
  AddRecent("documento_" + Str(Counter) + ".txt")
  AddLog("Abierto: documento_" + Str(Counter) + ".txt")
EndProcedure

; Menú con el submenú de recientes (vacío al principio)
Procedure BuildPopup(Menu, Flags)
  RadCreatePopupImageMenu(Menu, Flags | #RadMenu_TintIcons)
  RadMenuItem(#Open, "Abrir…", RadSymbolImage(#RadSymbol_Open))
  RadOpenSubMenu("Recientes", RadSymbolImage(#RadSymbol_Folder), #SubRecent)
  RadCloseSubMenu()
EndProcedure

OpenWindow(#Win, 0, 0, 640, 420, "Radget " + #Radget_Version$ + " - Menús: archivos recientes", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadCreateImageMenu(#Menu, WindowID(#Win), #RadMenu_TintIcons)
RadMenuTitle("&Archivo")
RadMenuItem(#New, "Nuevo", RadSymbolImage(#RadSymbol_New))
RadMenuItem(#Open, "Abrir…", RadSymbolImage(#RadSymbol_Open))
RadOpenSubMenu("Recientes", RadSymbolImage(#RadSymbol_Folder), #SubRecent)
RadCloseSubMenu()
RadMenuBar()
RadMenuItem(#Save, "Guardar", RadSymbolImage(#RadSymbol_Save))
RadMenuItem(#SaveAs, "Guardar como…")
RadMenuBar()
RadMenuItem(#Quit, "Salir", RadSymbolImage(#RadSymbol_Close))
RadSetMenuItemShortcut(#Menu, #Open, #RadShortcut_Primary | #PB_Shortcut_O)

BuildPopup(#Popup, 0)
BuildPopup(#PopupNative, #RadMenu_Native)

RadButtonGadget(#BtnOpen, 10, 10, 190, 30, "Abrir un archivo")
RadButtonGadget(#BtnNative, 210, 10, 190, 30, "Menú nativo")
RadButtonGadget(#BtnRemove, 410, 10, 220, 30, "Quitar Guardar como")
RadListViewGadget(#Log, 10, 50, 620, WindowHeight(#Win) - RadMenuHeight() - 60)
UpdateRecent()
AddLog("Clic derecho en el fondo: menú emergente con la misma lista")

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Menu
      Id = EventMenu()
      Select Id
        Case #Open : OpenSomething()
        Case #New, #Save, #SaveAs : AddLog("Menú " + Str(Id))
        Case #Quit : Break
        Case #ClearRecent
          ClearList(Recent())
          UpdateRecent()
          AddLog("Lista de recientes borrada")
        Case #Recent0 To #Recent0 + #MaxRecent - 1
          If SelectElement(Recent(), Id - #Recent0)
            Name$ = Recent()
            AddLog("Abrir reciente: " + Name$)
            AddRecent(Name$)
          EndIf
      EndSelect

    Case #PB_Event_RightClick
      RadDisplayPopupMenu(#Popup, WindowID(#Win))

    Case #PB_Event_Gadget
      If RadEventType() = #PB_EventType_LeftClick
        Select EventGadget()
          Case #BtnOpen : OpenSomething()
          Case #BtnNative : RadDisplayPopupMenu(#PopupNative, WindowID(#Win))
          Case #BtnRemove
            RadRemoveMenuItem(#Menu, #SaveAs)
            AddLog("Quitado 'Guardar como…' (" + Str(RadCountMenuEntries(#Menu)) + " entradas en el menú)")
            RadDisableGadget(#BtnRemove, #True)
        EndSelect
      EndIf

    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 (Windows - x64)
; CursorPosition = 14
; Folding = --
; EnableXP
; DPIAware