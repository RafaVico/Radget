;==============================================================================
; Radget - Menús, subfase 9.5: aspecto y animaciones (fase 9)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Al abrir un menú (o un submenú) su contenido baja un poco y aparece sobre
;     el fondo (~100 ms). Con "Animaciones" desmarcado aparece de golpe.
;  2. Con un menú de la barra abierto, al pasar a otro título la caja de acento
;     se desliza hasta él y el texto cambia de color según lo cubre.
;  3. Iconos teñidos (#RadMenu_TintIcons): del color del texto; sobre el
;     resaltado, del color del texto resaltado; en tema oscuro, claros. El menú
;     emergente (clic derecho en el fondo) tiene iconos con color propio
;     (RadSetMenuItemIcon): verde, ámbar y rojo, blancos al resaltarlos.
;  4. Estilo de los menús (lista de arriba): "Compact" (filas y barra más bajas;
;     el contenido de la ventana sube), "Subtle" (resaltado gris en vez del
;     acento), "Square" (resaltado sin esquinas redondeadas) y combinaciones.
;  5. "Tema propio del menú": la barra y sus menús con un tema oscuro de acento
;     verde mientras la ventana sigue con el tema global.
;  6. "Tema oscuro" (global): la barra y los menús cambian; si el estilo cambia
;     el alto de la barra, el contenido se recoloca.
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
  #Save
  #Recent1
  #Recent2
  #Quit
  #Undo
  #Redo
  #Cut
  #Copy
  #Paste
  #Grid
  #Zoom100
  #Zoom200
  #About
  #Ok
  #Warn
  #Remove
EndEnumeration

Enumeration Gadgets
  #StyleLabel
  #Style
  #OwnTheme
  #Dark
  #Anim
  #Info
  #Log
EndEnumeration

Define Event, Style$

Procedure AddLog(Text$)
  RadAddGadgetItem(#Log, 0, Text$)
EndProcedure

Procedure ShowInfo()
  RadSetGadgetText(#Info, "RadMenuHeight() = " + Str(RadMenuHeight()) + "   ·   clic derecho en el fondo: menú emergente")
EndProcedure

; tema propio para los menús: oscuro con acento verde
RadThemeCopy("MenuVerde", "Dark")
RadThemeSetColor("MenuVerde", #RadColor_Accent, RGB(46, 160, 90))
RadThemeSetColor("MenuVerde", #RadColor_AccentHover, RGB(56, 178, 102))
RadThemeSetColor("MenuVerde", #RadColor_AccentPressed, RGB(38, 140, 78))

OpenWindow(#Win, 0, 0, 860, 520, "Radget " + #Radget_Version$ + " - Menús: aspecto (9.5)", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

;--- Barra con iconos teñidos ----------------------------------------------------------
RadCreateImageMenu(#Menu, WindowID(#Win), #RadMenu_TintIcons)
RadMenuTitle("&Archivo")
RadMenuItem(#New, "Nuevo", RadSymbolImage(#RadSymbol_New))
RadMenuItem(#Open, "Abrir…", RadSymbolImage(#RadSymbol_Open))
RadMenuItem(#Save, "Guardar", RadSymbolImage(#RadSymbol_Save))
RadOpenSubMenu("Recientes", RadSymbolImage(#RadSymbol_Folder))
  RadMenuItem(#Recent1, "casa_rustica.obj")
  RadMenuItem(#Recent2, "molino.obj")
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
RadMenuTitle("&Ver")
RadMenuItem(#Grid, "Rejilla", RadSymbolImage(#RadSymbol_Menu))
RadMenuBar()
RadMenuItem(#Zoom100, "Zoom 100 %")
RadMenuItem(#Zoom200, "Zoom 200 %")
RadMenuTitle("A&yuda")
RadMenuItem(#About, "Acerca de Radget", RadSymbolImage(#RadSymbol_Info))
RadSetMenuItemShortcut(#Menu, #New, #PB_Shortcut_Control | #PB_Shortcut_N)
RadSetMenuItemShortcut(#Menu, #Save, #PB_Shortcut_Control | #PB_Shortcut_S)
RadSetMenuItemShortcut(#Menu, #Undo, #PB_Shortcut_Control | #PB_Shortcut_Z)
RadSetMenuItemState(#Menu, #Grid, 1)
RadSetMenuItemGroup(#Menu, #Zoom100, 1)
RadSetMenuItemGroup(#Menu, #Zoom200, 1)
RadSetMenuItemState(#Menu, #Zoom100, 1)

;--- Menú emergente con iconos de color --------------------------------------------------
RadCreatePopupImageMenu(#Popup, #RadMenu_TintIcons)
RadMenuItem(#Ok, "Marcar como correcto")
RadMenuItem(#Warn, "Marcar con aviso")
RadMenuBar()
RadMenuItem(#Remove, "Quitar")
RadSetMenuItemIcon(#Popup, #Ok, RadSymbolImage(#RadSymbol_Check), #RadIcon_Tint, RGB(46, 160, 90))
RadSetMenuItemIcon(#Popup, #Warn, RadSymbolImage(#RadSymbol_Warning), #RadIcon_Tint, RGB(214, 150, 20))
RadSetMenuItemIcon(#Popup, #Remove, RadSymbolImage(#RadSymbol_Delete), #RadIcon_Tint, RGB(214, 60, 60))

;--- Gadgets ------------------------------------------------------------------------------
RadTextGadget(#StyleLabel, 10, 14, 150, 24, "Estilo de los menús:")
RadComboBoxGadget(#Style, 160, 10, 220, 30)
RadAddGadgetItem(#Style, -1, "(ninguno)")
RadAddGadgetItem(#Style, -1, "Compact")
RadAddGadgetItem(#Style, -1, "Subtle")
RadAddGadgetItem(#Style, -1, "Square")
RadAddGadgetItem(#Style, -1, "Compact Subtle")
RadAddGadgetItem(#Style, -1, "Compact Square")
RadSetGadgetState(#Style, 0)
RadCheckBoxGadget(#OwnTheme, 400, 12, 200, 26, "Tema propio del menú")
RadToggleGadget(#Dark, 610, 12, 140, 26, "Tema oscuro")
RadCheckBoxGadget(#Anim, 10, 48, 200, 26, "Animaciones")
RadSetGadgetState(#Anim, #True)
RadTextGadget(#Info, 220, 50, 630, 24, "")
RadSetGadgetStyle(#Info, "Muted")
RadSetGadgetAnchor(#Info, #RadAnchor_Left | #RadAnchor_Top | #RadAnchor_Right)
RadListViewGadget(#Log, 10, 84, 840, WindowHeight(#Win) - RadMenuHeight() - 94)
RadSetGadgetAnchor(#Log, #RadAnchor_All)
ShowInfo()

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Menu
      If EventMenu() >= #New And EventMenu() <= #Remove
        AddLog("Menú " + Str(EventMenu()))
        If EventMenu() = #Quit : Break : EndIf
      EndIf

    Case #PB_Event_RightClick
      RadDisplayPopupMenu(#Popup, WindowID(#Win))

    Case #PB_Event_Gadget
      Select EventGadget()
        Case #Style
          If RadEventType() = #PB_EventType_Change
            Style$ = RadGetGadgetText(#Style)
            If Style$ = "(ninguno)" : Style$ = "" : EndIf
            RadSetMenuStyle(#Menu, Style$)
            RadSetMenuStyle(#Popup, Style$)
            AddLog("Estilo: '" + Style$ + "' (alto de la barra: " + Str(RadMenuHeight()) + ")")
            ShowInfo()
          EndIf
        Case #OwnTheme
          If RadEventType() = #PB_EventType_LeftClick
            If RadGetGadgetState(#OwnTheme)
              RadSetMenuTheme(#Menu, "MenuVerde") : RadSetMenuTheme(#Popup, "MenuVerde")
            Else
              RadSetMenuTheme(#Menu, "") : RadSetMenuTheme(#Popup, "")
            EndIf
          EndIf
        Case #Dark
          If RadEventType() = #PB_EventType_LeftClick
            If RadGetGadgetState(#Dark) : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
            RadApplyThemeToWindow(#Win)
          EndIf
        Case #Anim
          If RadEventType() = #PB_EventType_LeftClick
            RadSetAnimations(RadGetGadgetState(#Anim))
          EndIf
      EndSelect

    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver
