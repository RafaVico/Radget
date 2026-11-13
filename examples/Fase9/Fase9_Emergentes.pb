;==============================================================================
; Radget - Menús, subfase 9.2: menús emergentes propios (fase 9)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Clic derecho en el área de pruebas (o el botón "Abrir aquí"): menú con
;     iconos, marcas, opciones excluyentes (punto), atajos alineados, elementos
;     deshabilitados, separadores y submenús de dos niveles. Esquinas rectas.
;  2. Ratón: el resaltado se desvanece; pasar por "Exportar" abre el submenú a
;     los 250 ms; ir en diagonal hacia el submenú abierto pasando por otras
;     filas no lo cierra. Clic elige; clic fuera, mover o redimensionar la
;     ventana lo cierran sin elegir.
;  3. Teclado (sin tocar el ratón tras abrirlo): Arriba/Abajo (se saltan los
;     deshabilitados y separadores), Inicio/Fin, Derecha/Intro abren el
;     submenú, Izquierda/Escape lo cierran, Escape cierra el menú, Intro elige.
;     Al pulsar una tecla aparecen subrayadas las letras con &; pulsar "g"
;     elige "Guardar"; "c" recorre "Cortar" / "Copiar" (dos con la misma letra).
;  4. "Menú largo": 60 elementos; si no cabe en la pantalla salen flechas
;     arriba y abajo (pasar el ratón por ellas desplaza), y la rueda y las
;     flechas del teclado desplazan.
;  5. Cerca del borde derecho o inferior de la pantalla el menú (y los
;     submenús) se abren hacia el otro lado.
;  6. "Opciones" > "Mostrar rejilla" se marca con el ratón (lo hace el programa,
;     como con el nativo); "Tamaño" es un grupo: se marca solo.
;  7. "Acerca de…" lo atiende un RadBindMenuEvent (línea "BindMenuEvent").
;  8. Tema oscuro: los menús siguen al tema. Tras elegir o Escape, el foco
;     vuelve al campo de texto si estaba en él.
;  9. El registro muestra EventMenu(), EventWindow() y si EventData() lleva la
;     marca de Radget (1 al elegir en el menú; 0 con los atajos Ctrl+S y F2).
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Menus
  #Popup
  #Long
  #Plain
EndEnumeration

Enumeration MenuItems 1
  #Cut
  #Copy
  #Paste
  #Delete
  #Save
  #PngSmall
  #PngLarge
  #Svg
  #PdfA4
  #PdfLetter
  #Grid
  #Rulers
  #SizeS
  #SizeM
  #SizeL
  #About
  #Rename
  #Duplicate
  #LongFirst
EndEnumeration

Enumeration Gadgets
  #Area
  #AreaText
  #BtnHere
  #BtnLong
  #BtnPlain
  #BtnDark
  #Field
  #Log
EndEnumeration

Define Event, i, x, y

Procedure AddLog(Text$)
  RadAddGadgetItem(#Log, 0, Text$)
EndProcedure

Procedure OnAbout()
  AddLog("BindMenuEvent: Acerca de… (EventMenu = " + Str(EventMenu()) + ")")
EndProcedure

OpenWindow(#Win, 0, 0, 820, 520, "Radget " + #Radget_Version$ + " - Menús emergentes (9.2)", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

;--- Menú principal de pruebas ------------------------------------------------------
RadCreatePopupImageMenu(#Popup)
RadMenuItem(#Cut, "&Cortar", RadSymbolImage(#RadSymbol_Cut))
RadMenuItem(#Copy, "&Copiar", RadSymbolImage(#RadSymbol_Copy))
RadMenuItem(#Paste, "&Pegar", RadSymbolImage(#RadSymbol_Paste))
RadMenuItem(#Delete, "&Borrar", RadSymbolImage(#RadSymbol_Delete))
RadMenuBar()
RadMenuItem(#Save, "&Guardar", RadSymbolImage(#RadSymbol_Save))
RadOpenSubMenu("&Exportar", RadSymbolImage(#RadSymbol_File))
  RadOpenSubMenu("Imagen PNG")
    RadMenuItem(#PngSmall, "Pequeña (512 px)")
    RadMenuItem(#PngLarge, "Grande (2048 px)")
  RadCloseSubMenu()
  RadMenuItem(#Svg, "Vectorial SVG")
  RadOpenSubMenu("Documento PDF")
    RadMenuItem(#PdfA4, "A4")
    RadMenuItem(#PdfLetter, "Carta (EE. UU.)")
  RadCloseSubMenu()
RadCloseSubMenu()
RadMenuBar()
RadOpenSubMenu("&Opciones", RadSymbolImage(#RadSymbol_Settings))
  RadMenuItem(#Grid, "Mostrar rejilla")
  RadMenuItem(#Rulers, "Mostrar reglas")
  RadMenuBar()
  RadMenuItem(#SizeS, "Tamaño pequeño")
  RadMenuItem(#SizeM, "Tamaño mediano")
  RadMenuItem(#SizeL, "Tamaño grande")
RadCloseSubMenu()
RadMenuItem(#Rename, "&Renombrar", RadSymbolImage(#RadSymbol_Edit))
RadMenuItem(#Duplicate, "Duplicar (deshabilitado)")
RadMenuBar()
RadMenuItem(#About, "&Acerca de…", RadSymbolImage(#RadSymbol_Info))

; Cortar, Copiar, Pegar y Borrar: solo el texto (sin ventana), para no quitarle
; esas teclas al campo de texto. Guardar y Renombrar: atajos de verdad.
RadSetMenuItemShortcut(#Popup, #Cut, #RadShortcut_Primary | #PB_Shortcut_X)
RadSetMenuItemShortcut(#Popup, #Copy, #RadShortcut_Primary | #PB_Shortcut_C)
RadSetMenuItemShortcut(#Popup, #Paste, #RadShortcut_Primary | #PB_Shortcut_V)
RadSetMenuItemShortcut(#Popup, #Delete, #PB_Shortcut_Delete)
RadSetMenuItemShortcut(#Popup, #Save, #RadShortcut_Primary | #PB_Shortcut_S, #Win)
RadSetMenuItemShortcut(#Popup, #Rename, #PB_Shortcut_F2, #Win)
RadDisableMenuItem(#Popup, #Duplicate, #True)
RadDisableMenuItem(#Popup, #Paste, #True)
RadSetMenuItemState(#Popup, #Rulers, 1)
RadSetMenuItemGroup(#Popup, #SizeS, 1)
RadSetMenuItemGroup(#Popup, #SizeM, 1)
RadSetMenuItemGroup(#Popup, #SizeL, 1)
RadSetMenuItemState(#Popup, #SizeM, 1)
RadBindMenuEvent(#Popup, #About, @OnAbout())

;--- Menú largo (desplazamiento) ---------------------------------------------------------
RadCreatePopupMenu(#Long)
For i = 0 To 59
  RadMenuItem(#LongFirst + i, "Elemento número " + Str(i + 1))
  If i % 10 = 9 And i < 59 : RadMenuBar() : EndIf
Next

;--- Menú sin imágenes ----------------------------------------------------------------------
RadCreatePopupMenu(#Plain)
RadMenuItem(#Cut, "Cortar" + #TAB$ + RadMenuShortcutText(#RadShortcut_Primary | #PB_Shortcut_X))
RadMenuItem(#Copy, "Copiar" + #TAB$ + RadMenuShortcutText(#RadShortcut_Primary | #PB_Shortcut_C))
RadMenuBar()
RadMenuItem(#About, "Acerca de…")

;--- Gadgets ----------------------------------------------------------------------------------
RadContainerGadget(#Area, 10, 10, 400, 260, #PB_Container_Single)
  RadTextGadget(#AreaText, 20, 110, 360, 40, "Clic derecho aquí", #PB_Text_Center)
  RadSetGadgetStyle(#AreaText, "Muted")
RadCloseGadgetList()
RadButtonGadget(#BtnHere, 10, 282, 195, 30, "Abrir aquí (debajo)")
RadButtonGadget(#BtnLong, 215, 282, 195, 30, "Menú largo")
RadButtonGadget(#BtnPlain, 10, 320, 195, 30, "Menú sin imágenes")
RadButtonGadget(#BtnDark, 215, 320, 195, 30, "Tema oscuro", #PB_Button_Toggle)
RadStringGadget(#Field, 10, 360, 400, 30, "El foco vuelve aquí al cerrar el menú")
RadListViewGadget(#Log, 422, 10, 388, 500)
RadSetGadgetAnchor(#Log, #RadAnchor_All)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Menu
      If EventMenu() >= #Cut And EventMenu() < #LongFirst + 60
        AddLog("Menú " + Str(EventMenu()) + " (ventana " + Str(EventWindow()) + ", marca Radget: " + Str(Bool(EventData() = #RadMenuEventTag)) + ")")
        Select EventMenu()
          Case #Grid
            RadSetMenuItemState(#Popup, #Grid, Bool(RadGetMenuItemState(#Popup, #Grid) = 0))
            AddLog("  rejilla: " + Str(RadGetMenuItemState(#Popup, #Grid)))
          Case #Rulers
            RadSetMenuItemState(#Popup, #Rulers, Bool(RadGetMenuItemState(#Popup, #Rulers) = 0))
            AddLog("  reglas: " + Str(RadGetMenuItemState(#Popup, #Rulers)))
          Case #SizeS, #SizeM, #SizeL
            AddLog("  tamaño: S=" + Str(RadGetMenuItemState(#Popup, #SizeS)) + " M=" + Str(RadGetMenuItemState(#Popup, #SizeM)) + " L=" + Str(RadGetMenuItemState(#Popup, #SizeL)))
          Case #Copy
            RadDisableMenuItem(#Popup, #Paste, #False)
            AddLog("  ya se puede pegar")
        EndSelect
      EndIf

    Case #PB_Event_Gadget
      Select EventGadget()
        Case #Area, #AreaText
          If RadEventType() = #PB_EventType_RightClick Or EventType() = #PB_EventType_RightClick
            RadDisplayPopupMenu(#Popup, WindowID(#Win))
          EndIf
        Case #BtnHere
          If RadEventType() = #PB_EventType_LeftClick
            x = GadgetX(#BtnHere, #PB_Gadget_ScreenCoordinate)
            y = GadgetY(#BtnHere, #PB_Gadget_ScreenCoordinate) + GadgetHeight(#BtnHere) + 2
            RadDisplayPopupMenu(#Popup, WindowID(#Win), x, y)
          EndIf
        Case #BtnLong
          If RadEventType() = #PB_EventType_LeftClick
            RadDisplayPopupMenu(#Long, WindowID(#Win))
          EndIf
        Case #BtnPlain
          If RadEventType() = #PB_EventType_LeftClick
            RadDisplayPopupMenu(#Plain, WindowID(#Win))
          EndIf
        Case #BtnDark
          If RadEventType() = #PB_EventType_LeftClick
            If RadGetGadgetState(#BtnDark) : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
            RadApplyThemeToWindow(#Win)
          EndIf
      EndSelect

    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver
