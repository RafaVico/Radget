;==============================================================================
; Radget - Menús, subfase 9.6: menús contextuales (fase 9)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Clic derecho en los campos de texto (String, Editor, Spin, Number, ComboBox
;     editable): el menú de edición es ahora un menú Radget, con iconos, atajos
;     y el tema del gadget (el campo con tema oscuro lo abre oscuro). Deshacer,
;     Cortar, Copiar, Pegar, Eliminar y Seleccionar todo funcionan como antes y
;     se deshabilitan cuando no tienen sentido.
;  2. "Notas" tiene un menú propio (RadSetGadgetPopupMenu): sustituye al de edición.
;  3. Lista y botón nativo con menú propio: clic derecho. En la lista, también
;     Mayús+F10 con el foco en ella (el menú sale junto a la esquina).
;  4. "Quitar el menú de Notas": vuelve el menú de edición.
;  5. RadSetEditMenuText cambia los textos (botón "Textos en inglés").
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration MenuItems 1
  #NoteBold
  #NoteDate
  #NoteClear
  #ListOpen
  #ListRename
  #ListRemove
  #BtnA
  #BtnB
EndEnumeration

Enumeration Gadgets
  #String
  #StringDark
  #Notes
  #Spin
  #Number
  #Combo
  #List
  #Native
  #BtnRemove
  #BtnEnglish
  #Log
EndEnumeration

Define Event, NotesMenu, ListMenu, NativeMenu, i

Procedure AddLog(Text$)
  RadAddGadgetItem(#Log, 0, Text$)
EndProcedure

OpenWindow(#Win, 0, 0, 820, 520, "Radget " + #Radget_Version$ + " - Menús contextuales (9.6)", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

; menús propios
NotesMenu = RadCreatePopupImageMenu(#PB_Any, #RadMenu_TintIcons)
RadMenuItem(#NoteBold, "Marcar como importante", RadSymbolImage(#RadSymbol_Warning))
RadMenuItem(#NoteDate, "Insertar la fecha", RadSymbolImage(#RadSymbol_Edit))
RadMenuBar()
RadMenuItem(#NoteClear, "Vaciar", RadSymbolImage(#RadSymbol_Delete))

ListMenu = RadCreatePopupImageMenu(#PB_Any, #RadMenu_TintIcons)
RadMenuItem(#ListOpen, "Abrir", RadSymbolImage(#RadSymbol_Open))
RadMenuItem(#ListRename, "Renombrar", RadSymbolImage(#RadSymbol_Edit))
RadMenuBar()
RadMenuItem(#ListRemove, "Quitar", RadSymbolImage(#RadSymbol_Remove))
RadSetMenuItemShortcut(ListMenu, #ListRename, #PB_Shortcut_F2)

NativeMenu = RadCreatePopupMenu(#PB_Any)
RadMenuItem(#BtnA, "Opción A")
RadMenuItem(#BtnB, "Opción B")

; gadgets
RadStringGadget(#String, 10, 10, 390, 30, "Clic derecho: menú de edición de Radget")
RadStringGadget(#StringDark, 10, 48, 390, 30, "Este campo tiene el tema oscuro")
RadSetGadgetTheme(#StringDark, "Dark")
RadEditorGadget(#Notes, 10, 86, 390, 120)
RadSetGadgetText(#Notes, "Notas: este editor tiene su propio menú contextual.")
RadSpinGadget(#Spin, 10, 214, 120, 30, 0, 100, #PB_Spin_Numeric)
RadSetGadgetState(#Spin, 42)
RadNumberGadget(#Number, 140, 214, 120, 30, 0, 10, 2)
RadSetNumberLabel(#Number, "X")
RadComboBoxGadget(#Combo, 270, 214, 130, 30, #PB_ComboBox_Editable)
RadAddGadgetItem(#Combo, -1, "Rojo") : RadAddGadgetItem(#Combo, -1, "Verde")
RadListViewGadget(#List, 10, 252, 390, 160)
For i = 1 To 8 : RadAddGadgetItem(#List, -1, "archivo_" + Str(i) + ".txt") : Next
ButtonGadget(#Native, 10, 420, 190, 30, "Botón nativo (clic derecho)")
RadButtonGadget(#BtnRemove, 210, 420, 190, 30, "Quitar el menú de Notas", #PB_Button_Toggle)
RadButtonGadget(#BtnEnglish, 10, 458, 190, 30, "Textos en inglés", #PB_Button_Toggle)
RadListViewGadget(#Log, 412, 10, 398, 500)

RadSetGadgetPopupMenu(#Notes, NotesMenu)
RadSetGadgetPopupMenu(#List, ListMenu)
RadSetGadgetPopupMenu(#Native, NativeMenu)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Menu
      Select EventMenu()
        Case #NoteBold   : AddLog("Notas: importante")
        Case #NoteDate   : RadSetGadgetText(#Notes, RadGetGadgetText(#Notes) + #LF$ + FormatDate("%dd/%mm/%yyyy", Date()))
        Case #NoteClear  : RadSetGadgetText(#Notes, "")
        Case #ListOpen   : AddLog("Abrir " + RadGetGadgetText(#List))
        Case #ListRename : AddLog("Renombrar " + RadGetGadgetText(#List))
        Case #ListRemove : If RadGetGadgetState(#List) >= 0 : RadRemoveGadgetItem(#List, RadGetGadgetState(#List)) : EndIf
        Case #BtnA, #BtnB : AddLog("Botón nativo: opción " + Chr('A' + EventMenu() - #BtnA))
        Case $5AD0 To $5AD5 : AddLog("Menú de edición: " + Hex(EventMenu()))
      EndSelect

    Case #PB_Event_Gadget
      Select EventGadget()
        Case #BtnRemove
          If RadEventType() = #PB_EventType_LeftClick
            If RadGetGadgetState(#BtnRemove)
              RadSetGadgetPopupMenu(#Notes, #PB_Default)
              AddLog("Notas: vuelve el menú de edición")
            Else
              RadSetGadgetPopupMenu(#Notes, NotesMenu)
              AddLog("Notas: menú propio")
            EndIf
          EndIf
        Case #BtnEnglish
          If RadEventType() = #PB_EventType_LeftClick
            If RadGetGadgetState(#BtnEnglish)
              RadSetEditMenuText("Undo", "Cut", "Copy", "Paste", "Delete", "Select all")
            Else
              RadSetEditMenuText("Deshacer", "Cortar", "Copiar", "Pegar", "Eliminar", "Seleccionar todo")
            EndIf
          EndIf
      EndSelect

    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 (Windows - x64)
; Folding = -
; EnableXP
; DPIAware