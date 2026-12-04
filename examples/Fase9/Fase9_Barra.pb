;==============================================================================
; Radget - Menús, subfase 9.4: barra de menú propia (fase 9)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. La barra se dibuja con el tema, de lado a lado, y los gadgets empiezan
;     justo debajo (se crean en y = 0 y se colocan con WindowHeight() -
;     RadMenuHeight(), como con el menú nativo).
;  2. Clic en un título: su menú se abre debajo y el título se ve con el color
;     de acento; otro clic lo cierra. Con un menú abierto, pasar el ratón por
;     otro título cambia de menú.
;  3. Pulsar en un título, arrastrar hasta un elemento y soltar lo elige.
;  4. F10 entra en la barra (letras subrayadas): Izquierda/Derecha, Abajo o Intro
;     abre, una letra abre ese título, Escape sale y el foco vuelve al editor.
;     Alt+A, Alt+E, Alt+V... abren el título directamente.
;  5. Con un menú abierto: Izquierda/Derecha pasan al título anterior/siguiente
;     (Derecha sobre un submenú lo abre); Escape vuelve a la barra.
;  6. Estrechar la ventana: los títulos que no caben pasan a un botón "»" al
;     final, con cada título como submenú.
;  7. "Ver > Ocultar la barra" (o el botón) la oculta y el contenido sube; el
;     botón la vuelve a mostrar.
;  8. Tema oscuro, atajos (Ctrl+N, Ctrl+S...), marcas y grupos como antes.
;  9. Clic derecho en el fondo de la ventana (fuera de los gadgets): llega como
;     #PB_Event_RightClick de la ventana, aunque ahora el fondo es el contenedor.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Menus
  #Menu
EndEnumeration

Enumeration MenuItems 1
  #New
  #Open
  #Save
  #SaveAs
  #ExportPng
  #ExportPdf
  #Quit
  #Undo
  #Redo
  #Cut
  #Copy
  #Paste
  #Find
  #Replace
  #ShowStatus
  #HideBar
  #ThemeLight
  #ThemeDark
  #InsertImage
  #InsertTable
  #Bold
  #Italic
  #Options
  #WinCascade
  #WinTile
  #Help
  #About
EndEnumeration

Enumeration Gadgets
  #Editor
  #BtnBar
  #Log
  #Status
EndEnumeration

Define Event, ID, w, h, Hidden

Procedure AddLog(Text$)
  RadAddGadgetItem(#Log, 0, Text$)
EndProcedure

OpenWindow(#Win, 0, 0, 900, 560, "Radget " + #Radget_Version$ + " - Barra de menú (9.4)", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

;--- Menú (antes que los gadgets, como siempre) ---------------------------------------
RadCreateImageMenu(#Menu, WindowID(#Win))
RadMenuTitle("&Archivo")
RadMenuItem(#New, "Nuevo", RadSymbolImage(#RadSymbol_New))
RadMenuItem(#Open, "Abrir…", RadSymbolImage(#RadSymbol_Open))
RadMenuBar()
RadMenuItem(#Save, "Guardar", RadSymbolImage(#RadSymbol_Save))
RadMenuItem(#SaveAs, "Guardar como…")
RadOpenSubMenu("Exportar")
  RadMenuItem(#ExportPng, "Imagen PNG")
  RadMenuItem(#ExportPdf, "Documento PDF")
RadCloseSubMenu()
RadMenuBar()
RadMenuItem(#Quit, "Salir", RadSymbolImage(#RadSymbol_Close))

RadMenuTitle("&Editar")
RadMenuItem(#Undo, "Deshacer", RadSymbolImage(#RadSymbol_Undo))
RadMenuItem(#Redo, "Rehacer", RadSymbolImage(#RadSymbol_Redo))
RadMenuBar()
RadMenuItem(#Cut, "Cortar", RadSymbolImage(#RadSymbol_Cut))
RadMenuItem(#Copy, "Copiar", RadSymbolImage(#RadSymbol_Copy))
RadMenuItem(#Paste, "Pegar", RadSymbolImage(#RadSymbol_Paste))
RadMenuBar()
RadMenuItem(#Find, "Buscar…", RadSymbolImage(#RadSymbol_Search))
RadMenuItem(#Replace, "Reemplazar…")

RadMenuTitle("&Ver")
RadMenuItem(#ShowStatus, "Barra de estado")
RadMenuItem(#HideBar, "Ocultar la barra de menú")
RadMenuBar()
RadMenuItem(#ThemeLight, "Tema claro")
RadMenuItem(#ThemeDark, "Tema oscuro")

RadMenuTitle("&Insertar")
RadMenuItem(#InsertImage, "Imagen…")
RadMenuItem(#InsertTable, "Tabla…")

RadMenuTitle("F&ormato")
RadMenuItem(#Bold, "Negrita")
RadMenuItem(#Italic, "Cursiva")

RadMenuTitle("&Herramientas")
RadMenuItem(#Options, "Opciones…", RadSymbolImage(#RadSymbol_Settings))

RadMenuTitle("Ve&ntana")
RadMenuItem(#WinCascade, "En cascada")
RadMenuItem(#WinTile, "En mosaico")

RadMenuTitle("A&yuda")
RadMenuItem(#Help, "Ayuda", RadSymbolImage(#RadSymbol_Help))
RadMenuBar()
RadMenuItem(#About, "Acerca de Radget", RadSymbolImage(#RadSymbol_Info))

RadSetMenuItemShortcut(#Menu, #New, #RadShortcut_Primary | #PB_Shortcut_N)
RadSetMenuItemShortcut(#Menu, #Open, #RadShortcut_Primary | #PB_Shortcut_O)
RadSetMenuItemShortcut(#Menu, #Save, #RadShortcut_Primary | #PB_Shortcut_S)
RadSetMenuItemShortcut(#Menu, #SaveAs, #RadShortcut_Primary | #PB_Shortcut_Shift | #PB_Shortcut_S)
RadSetMenuItemShortcut(#Menu, #Quit, #RadShortcut_Primary | #PB_Shortcut_Q)
RadSetMenuItemShortcut(#Menu, #Find, #RadShortcut_Primary | #PB_Shortcut_F)
RadSetMenuItemShortcut(#Menu, #Help, #PB_Shortcut_F1)
RadSetMenuItemGroup(#Menu, #ThemeLight, 1)
RadSetMenuItemGroup(#Menu, #ThemeDark, 1)
RadSetMenuItemState(#Menu, #ThemeLight, 1)
RadSetMenuItemState(#Menu, #ShowStatus, 1)

;--- Gadgets (caen en el contenedor de debajo de la barra) --------------------------------
w = WindowWidth(#Win)
h = WindowHeight(#Win) - RadMenuHeight()
RadEditorGadget(#Editor, 10, 10, w - 330, h - 50)
RadSetGadgetText(#Editor, "Los gadgets se crean después del menú: caen en el contenedor de debajo de la barra." + #LF$ + "Pulsa F10 o Alt+letra para usar la barra con el teclado.")
RadSetGadgetAnchor(#Editor, #RadAnchor_All)
RadButtonGadget(#BtnBar, w - 310, 10, 300, 30, "Ocultar / mostrar la barra")
RadSetGadgetAnchor(#BtnBar, #RadAnchor_Top | #RadAnchor_Right)
RadListViewGadget(#Log, w - 310, 50, 300, h - 90)
RadSetGadgetAnchor(#Log, #RadAnchor_Top | #RadAnchor_Right | #RadAnchor_Bottom)
RadTextGadget(#Status, 10, h - 30, w - 20, 22, "RadMenuHeight() = " + Str(RadMenuHeight()))
RadSetGadgetStyle(#Status, "Muted")
RadSetGadgetAnchor(#Status, #RadAnchor_Left | #RadAnchor_Right | #RadAnchor_Bottom)
SetActiveGadget(#Editor)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Menu
      ID = EventMenu()
      If ID >= #New And ID <= #About
        AddLog("Menú " + Str(ID) + ": " + ReplaceString(RadGetMenuItemText(#Menu, ID), #TAB$, " [TAB] ") + " (marca Radget: " + Str(Bool(EventData() = #RadMenuEventTag)) + ")")
        Select ID
          Case #Quit
            Break
          Case #ShowStatus
            RadSetMenuItemState(#Menu, #ShowStatus, Bool(RadGetMenuItemState(#Menu, #ShowStatus) = 0))
            RadHideGadget(#Status, Bool(RadGetMenuItemState(#Menu, #ShowStatus) = 0))
          Case #HideBar
            RadHideMenu(#Menu, #True)
            Hidden = #True
            AddLog("  barra oculta: el botón la vuelve a mostrar")
          Case #ThemeLight
            RadSetGlobalTheme("Light") : RadApplyThemeToWindow(#Win)
          Case #ThemeDark
            RadSetGlobalTheme("Dark") : RadApplyThemeToWindow(#Win)
        EndSelect
      EndIf

    Case #PB_Event_Gadget
      If EventGadget() = #BtnBar And RadEventType() = #PB_EventType_LeftClick
        Hidden = Bool(Hidden = 0)
        RadHideMenu(#Menu, Hidden)
        AddLog("Barra oculta: " + Str(Hidden))
      EndIf

    Case #PB_Event_RightClick
      AddLog("#PB_Event_RightClick de la ventana")

    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 (Windows - x64)
; Folding = -
; EnableXP
; DPIAware