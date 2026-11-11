;==============================================================================
; Radget - Menús con las macros: un programa nativo sin cambios (fase 9)
;------------------------------------------------------------------------------
; El código de abajo es PureBasic normal (CreateImageMenu, MenuItem, OpenSubMenu,
; SetMenuItemState, DisplayPopupMenu, BindMenuEvent...). Solo cambian las tres
; primeras líneas: con #RadgetMenus = #True antes de RadgetMacros.pbi, los
; comandos de menú pasan a ser los de Radget.
;
; Qué comprobar:
;  1. Compila sin tocar nada del programa y funciona igual que con los nativos.
;  2. Opciones > Ajuste de línea y Mostrar números se marcan y desmarcan.
;  3. "Abrir" (también con Ctrl+O) lo atiende un BindMenuEvent: escribe
;     "BindMenuEvent: Abrir" además de la línea normal del bucle.
;  4. Clic derecho en la lista: menú emergente con DisplayPopupMenu.
;  5. Al empezar, el registro muestra IsMenu, GetMenuTitleText y GetMenuItemText.
;  6. Quitar la línea #RadgetMenus: debe comportarse exactamente igual (nativo).
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"
#RadgetMenus = #True
XIncludeFile "../../RadgetMacros.pbi"

Enumeration
  #MenuOpen = 1
  #MenuSave
  #MenuPng
  #MenuPdf
  #MenuQuit
  #MenuWrap
  #MenuNumbers
  #MenuClear
EndEnumeration

Define Event, Img

Procedure AddLog(Text$)
  AddGadgetItem(0, 0, Text$)
EndProcedure

Procedure OnOpen()
  AddLog("BindMenuEvent: Abrir")
EndProcedure

; una imagen nativa cualquiera para el menú
Img = CreateImage(#PB_Any, 16, 16, 32, #PB_Image_Transparent)
If StartDrawing(ImageOutput(Img))
  DrawingMode(#PB_2DDrawing_AllChannels)
  Box(2, 2, 12, 12, RGBA(70, 130, 220, 255))
  StopDrawing()
EndIf

OpenWindow(0, 0, 0, 520, 360, "Menús nativos con las macros de Radget", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)

If CreateImageMenu(0, WindowID(0))
  MenuTitle("Archivo")
  MenuItem(#MenuOpen, "Abrir" + #TAB$ + "Ctrl+O", ImageID(Img))
  MenuItem(#MenuSave, "Guardar" + #TAB$ + "Ctrl+S")
  OpenSubMenu("Exportar")
    MenuItem(#MenuPng, "Imagen PNG")
    MenuItem(#MenuPdf, "Documento PDF")
  CloseSubMenu()
  MenuBar()
  MenuItem(#MenuQuit, "Salir")
  MenuTitle("Opciones")
  MenuItem(#MenuWrap, "Ajuste de línea")
  MenuItem(#MenuNumbers, "Mostrar números")
EndIf
SetMenuItemState(0, #MenuWrap, 1)
AddKeyboardShortcut(0, #PB_Shortcut_Control | #PB_Shortcut_O, #MenuOpen)
AddKeyboardShortcut(0, #PB_Shortcut_Control | #PB_Shortcut_S, #MenuSave)
BindMenuEvent(0, #MenuOpen, @OnOpen())

If CreatePopupMenu(1)
  MenuItem(#MenuClear, "Vaciar el registro")
  MenuItem(#MenuSave, "Guardar")
EndIf

ListViewGadget(0, 10, 10, 500, 340 - MenuHeight())

AddLog("IsMenu(0) = " + Str(IsMenu(0)) + ", IsMenu(1) = " + Str(IsMenu(1)) + ", IsMenu(7) = " + Str(IsMenu(7)))
AddLog("Títulos: " + GetMenuTitleText(0, 0) + " / " + GetMenuTitleText(0, 1))
AddLog("Texto de Abrir: " + ReplaceString(GetMenuItemText(0, #MenuOpen), #TAB$, " [TAB] "))

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Menu
      Select EventMenu()
        Case #MenuOpen    : AddLog("Abrir")
        Case #MenuSave    : AddLog("Guardar")
        Case #MenuPng     : AddLog("Exportar PNG")
        Case #MenuPdf     : AddLog("Exportar PDF")
        Case #MenuQuit    : Break
        Case #MenuWrap
          SetMenuItemState(0, #MenuWrap, Bool(GetMenuItemState(0, #MenuWrap) = 0))
          AddLog("Ajuste de línea: " + Str(GetMenuItemState(0, #MenuWrap)))
        Case #MenuNumbers
          SetMenuItemState(0, #MenuNumbers, Bool(GetMenuItemState(0, #MenuNumbers) = 0))
          AddLog("Mostrar números: " + Str(GetMenuItemState(0, #MenuNumbers)))
        Case #MenuClear
          ClearGadgetItems(0)
      EndSelect
    Case #PB_Event_Gadget
      If EventGadget() = 0 And EventType() = #PB_EventType_RightClick
        DisplayPopupMenu(1, WindowID(0))
      EndIf
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 beta 4 (Linux - x64)
; CursorPosition = 21
; Folding = -
; EnableXP
; DPIAware