;==============================================================================
; Radget - Menús, subfase 9.1: modelo y API (fase 9)
;------------------------------------------------------------------------------
; En esta subfase Radget aún no dibuja los menús: guarda su modelo y lo refleja
; en un menú nativo con el mismo número. Todo debe comportarse como con los
; menús nativos de PureBasic.
;
; Qué comprobar:
;  1. Barra con Archivo / Editar / Vista / Ayuda, con iconos (RadSymbolImage) y
;     el texto de los atajos alineado a la derecha.
;  2. Archivo > Recientes > Más > ...: submenús de dos niveles.
;  3. Los atajos funcionan (Ctrl+N, Ctrl+O, Ctrl+S, Ctrl+Mayús+S, Ctrl+Z,
;     Ctrl+Y, Ctrl+Q...) y llegan como el mismo evento de menú que el clic.
;  4. Vista: "Tema claro / Tema oscuro" y los tres zoom son grupos: al elegir
;     uno se marca él solo y se desmarcan los demás (también con el botón
;     "Zoom 200 % por código"). El tema cambia de verdad.
;  5. Editar > Barra de estado: el programa la marca y desmarca (como con el
;     nativo). Comprobar que la marca no se queda al revés (en GTK el sistema
;     podría cambiarla él solo al hacer clic).
;  6. Botones: deshabilitar "Guardar", renombrar el título "Editar" <-> "Edición",
;     menú emergente (también con clic derecho en el fondo de la ventana; Copiar
;     y Pegar comparten ID con los de Editar) y "Ver modelo", que escribe en el
;     registro las entradas guardadas (nivel, tipo, ID, texto, atajo, estado,
;     deshabilitado, grupo).
;  7. El registro muestra cada evento de menú con GetMenuItemText y su estado.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Menus
  #Menu
  #Popup
EndEnumeration

Enumeration MenuItems 1
  #New
  #Open
  #Recent1
  #Recent2
  #Recent3
  #RecentOld
  #Save
  #SaveAs
  #Quit
  #Undo
  #Redo
  #Cut
  #Copy
  #Paste
  #StatusBar
  #ThemeLight
  #ThemeDark
  #Zoom100
  #Zoom150
  #Zoom200
  #About
  #Properties
EndEnumeration

Enumeration Gadgets
  #BtnDisable
  #BtnRename
  #BtnZoom
  #BtnPopup
  #BtnModel
  #Log
  #Status
EndEnumeration

Define Event, ID, Renamed, i, Info$

Procedure AddLog(Text$)
  RadAddGadgetItem(#Log, 0, Text$)
EndProcedure

OpenWindow(#Win, 0, 0, 760, 500, "Radget " + #Radget_Version$ + " - Menús (9.1: modelo y API)", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

;--- Barra de menú ---------------------------------------------------------------
RadCreateImageMenu(#Menu, WindowID(#Win))

RadMenuTitle("&Archivo")
RadMenuItem(#New, "Nuevo", RadSymbolImage(#RadSymbol_New))
RadMenuItem(#Open, "Abrir…", RadSymbolImage(#RadSymbol_Open))
RadOpenSubMenu("Recientes", RadSymbolImage(#RadSymbol_Folder))
  RadMenuItem(#Recent1, "casa_rustica.obj")
  RadMenuItem(#Recent2, "molino.obj")
  RadMenuItem(#Recent3, "escena_principal.rscene")
  RadOpenSubMenu("Más")
    RadMenuItem(#RecentOld, "prototipo_2025.rscene")
  RadCloseSubMenu()
RadCloseSubMenu()
RadMenuBar()
RadMenuItem(#Save, "Guardar", RadSymbolImage(#RadSymbol_Save))
RadMenuItem(#SaveAs, "Guardar como…")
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
RadMenuItem(#StatusBar, "Barra de estado")

RadMenuTitle("&Vista")
RadMenuItem(#ThemeLight, "Tema claro")
RadMenuItem(#ThemeDark, "Tema oscuro")
RadMenuBar()
RadMenuItem(#Zoom100, "Zoom 100 %")
RadMenuItem(#Zoom150, "Zoom 150 %")
RadMenuItem(#Zoom200, "Zoom 200 %")

RadMenuTitle("A&yuda")
RadMenuItem(#About, "Acerca de Radget", RadSymbolImage(#RadSymbol_Info))

; atajos: texto y AddKeyboardShortcut en una sola llamada
RadSetMenuItemShortcut(#Menu, #New,    #PB_Shortcut_Control | #PB_Shortcut_N)
RadSetMenuItemShortcut(#Menu, #Open,   #PB_Shortcut_Control | #PB_Shortcut_O)
RadSetMenuItemShortcut(#Menu, #Save,   #PB_Shortcut_Control | #PB_Shortcut_S)
RadSetMenuItemShortcut(#Menu, #SaveAs, #PB_Shortcut_Control | #PB_Shortcut_Shift | #PB_Shortcut_S)
RadSetMenuItemShortcut(#Menu, #Quit,   #PB_Shortcut_Control | #PB_Shortcut_Q)
RadSetMenuItemShortcut(#Menu, #Undo,   #PB_Shortcut_Control | #PB_Shortcut_Z)
RadSetMenuItemShortcut(#Menu, #Redo,   #PB_Shortcut_Control | #PB_Shortcut_Y)
RadSetMenuItemShortcut(#Menu, #About,  #PB_Shortcut_F1)

; grupos de opciones excluyentes
RadSetMenuItemGroup(#Menu, #ThemeLight, 1)
RadSetMenuItemGroup(#Menu, #ThemeDark, 1)
RadSetMenuItemGroup(#Menu, #Zoom100, 2)
RadSetMenuItemGroup(#Menu, #Zoom150, 2)
RadSetMenuItemGroup(#Menu, #Zoom200, 2)
RadSetMenuItemState(#Menu, #ThemeLight, 1)
RadSetMenuItemState(#Menu, #Zoom100, 1)
RadSetMenuItemState(#Menu, #StatusBar, 1)

;--- Menú emergente -----------------------------------------------------------------
RadCreatePopupImageMenu(#Popup)
RadMenuItem(#Copy, "Copiar", RadSymbolImage(#RadSymbol_Copy))
RadMenuItem(#Paste, "Pegar", RadSymbolImage(#RadSymbol_Paste))
RadMenuBar()
RadMenuItem(#Properties, "Propiedades…", RadSymbolImage(#RadSymbol_Settings))
; en un emergente el atajo solo se escribe (no tiene ventana propia)
RadSetMenuItemShortcut(#Popup, #Copy, #PB_Shortcut_Control | #PB_Shortcut_C)
RadSetMenuItemShortcut(#Popup, #Paste, #PB_Shortcut_Control | #PB_Shortcut_V)

;--- Gadgets ---------------------------------------------------------------------------
RadButtonGadget(#BtnDisable, 10, 10, 200, 30, "Deshabilitar «Guardar»", #PB_Button_Toggle)
RadButtonGadget(#BtnRename, 10, 48, 200, 30, "Renombrar «Editar»")
RadButtonGadget(#BtnZoom, 10, 86, 200, 30, "Zoom 200 % por código")
RadButtonGadget(#BtnPopup, 10, 124, 200, 30, "Menú emergente")
RadButtonGadget(#BtnModel, 10, 162, 200, 30, "Ver modelo")
; como con el menú nativo: la barra ocupa parte del alto de la ventana
RadListViewGadget(#Log, 222, 10, 528, WindowHeight(#Win) - RadMenuHeight() - 50)
RadSetGadgetAnchor(#Log, #RadAnchor_All)
RadTextGadget(#Status, 10, WindowHeight(#Win) - RadMenuHeight() - 30, 740, 24,"Barra de estado: clic derecho en el fondo de la ventana abre el menú emergente")
RadSetGadgetStyle(#Status, "Muted")
RadSetGadgetAnchor(#Status, #RadAnchor_Left | #RadAnchor_Right | #RadAnchor_Bottom)

AddLog("IsMenu: " + Str(RadIsMenu(#Menu)) + ", MenuID <> 0: " + Str(Bool(RadMenuID(#Menu) <> 0)) + ", MenuHeight: " + Str(RadMenuHeight()))
AddLog("Títulos: " + RadGetMenuTitleText(#Menu, 0) + ", " + RadGetMenuTitleText(#Menu, 1) + ", " + RadGetMenuTitleText(#Menu, 2) + ", " + RadGetMenuTitleText(#Menu, 3))
AddLog("Texto de Guardar como: " + ReplaceString(RadGetMenuItemText(#Menu, #SaveAs), #TAB$, " [TAB] "))

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Menu
      ID = EventMenu()
      If ID >= #New And ID <= #Properties
        If RadIsMenu(#Menu) And RadGetMenuItemText(#Menu, ID) <> ""
          AddLog("Menú " + Str(ID) + ": " + ReplaceString(RadGetMenuItemText(#Menu, ID), #TAB$, " [TAB] ") + " (estado " + Str(RadGetMenuItemState(#Menu, ID)) + ")")
        Else
          AddLog("Menú " + Str(ID) + ": " + RadGetMenuItemText(#Popup, ID) + " (emergente)")
        EndIf
        Select ID
          Case #Quit
            Break
          Case #StatusBar
            RadSetMenuItemState(#Menu, #StatusBar, Bool(RadGetMenuItemState(#Menu, #StatusBar) = 0))
            RadHideGadget(#Status, Bool(RadGetMenuItemState(#Menu, #StatusBar) = 0))
            AddLog("  barra de estado: " + Str(RadGetMenuItemState(#Menu, #StatusBar)))
          Case #ThemeLight
            RadSetGlobalTheme("Light") : RadApplyThemeToWindow(#Win)
          Case #ThemeDark
            RadSetGlobalTheme("Dark") : RadApplyThemeToWindow(#Win)
          Case #Zoom100, #Zoom150, #Zoom200
            AddLog("  zoom marcado: 100=" + Str(RadGetMenuItemState(#Menu, #Zoom100)) + " 150=" + Str(RadGetMenuItemState(#Menu, #Zoom150)) + " 200=" + Str(RadGetMenuItemState(#Menu, #Zoom200)))
        EndSelect
      EndIf

    Case #PB_Event_RightClick
      RadDisplayPopupMenu(#Popup, WindowID(#Win))

    Case #PB_Event_Gadget
      If RadEventType() = #PB_EventType_LeftClick
        Select EventGadget()
          Case #BtnDisable
            RadDisableMenuItem(#Menu, #Save, RadGetGadgetState(#BtnDisable))
            AddLog("Guardar deshabilitado: " + Str(RadGetGadgetState(#BtnDisable)))
          Case #BtnRename
            Renamed = Bool(Renamed = 0)
            If Renamed
              RadSetMenuTitleText(#Menu, 1, "&Edición")
            Else
              RadSetMenuTitleText(#Menu, 1, "&Editar")
            EndIf
            AddLog("Título 1: " + RadGetMenuTitleText(#Menu, 1))
          Case #BtnZoom
            RadSetMenuItemState(#Menu, #Zoom200, 1)
            AddLog("Zoom por código: 100=" + Str(RadGetMenuItemState(#Menu, #Zoom100)) + " 150=" + Str(RadGetMenuItemState(#Menu, #Zoom150)) + " 200=" + Str(RadGetMenuItemState(#Menu, #Zoom200)))
          Case #BtnPopup
            RadDisplayPopupMenu(#Popup, WindowID(#Win))
          Case #BtnModel
            AddLog("--- modelo del menú emergente ---")
            For i = RadCountMenuEntries(#Popup) - 1 To 0 Step -1
              AddLog("  " + RadGetMenuEntryInfo(#Popup, i))
            Next
            AddLog("--- modelo de la barra (" + Str(RadCountMenuEntries(#Menu)) + " entradas) ---")
            For i = RadCountMenuEntries(#Menu) - 1 To 0 Step -1
              Info$ = RadGetMenuEntryInfo(#Menu, i)
              AddLog(Space(2 + 3 * Val(StringField(Info$, 1, "|"))) + Info$)
            Next
            AddLog("(el registro se lee de abajo arriba)")
        EndSelect
      EndIf

    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver
