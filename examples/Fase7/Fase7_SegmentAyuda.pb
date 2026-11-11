;==============================================================================
; Radget - Segment: ayuda por botón (RadSetGadgetItemToolTip)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Barra de herramientas (solo iconos): cada botón tiene su ayuda. Al pasar
;     de uno a otro, la abierta se cierra y la del nuevo sale junto a él tras
;     la espera normal.
;  2. "Ajustes" no tiene ayuda propia: muestra la del gadget (RadGadgetToolTip).
;  3. Segment de abajo: solo ayuda del gadget, la misma en todos los botones.
;  4. "Cambiar ayuda de Abrir": la ayuda de un botón cambia desde el programa
;     (RadGetGadgetItemToolTip la lee en el registro).
;  5. Vertical: también por botón.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Gadgets
  #Tools
  #Mode
  #Side
  #Change
  #Log
EndEnumeration

Define Event, Alt

Procedure AddLog(Text$)
  RadAddGadgetItem(#Log, 0, Text$)
EndProcedure

OpenWindow(0, 0, 0, 700, 360, "Radget " + #Radget_Version$ + " - Segment: ayuda por botón", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(0)

; barra de herramientas de solo iconos
RadSegmentGadget(#Tools, 10, 10, 250, 36, #RadSegment_Plain | #RadSegment_Fit | #RadSegment_Tint)
RadAddGadgetItem(#Tools, -1, "", RadSymbolImage(#RadSymbol_New))
RadAddGadgetItem(#Tools, -1, "", RadSymbolImage(#RadSymbol_Open))
RadAddGadgetItem(#Tools, -1, "", RadSymbolImage(#RadSymbol_Save))
RadAddGadgetItem(#Tools, -1, "", RadSymbolImage(#RadSymbol_Search))
RadAddGadgetItem(#Tools, -1, "", RadSymbolImage(#RadSymbol_Settings))
RadSetGadgetItemToolTip(#Tools, 0, "Nuevo documento")
RadSetGadgetItemToolTip(#Tools, 1, "Abrir un archivo")
RadSetGadgetItemToolTip(#Tools, 2, "Guardar")
RadSetGadgetItemToolTip(#Tools, 3, "Buscar en el documento")
RadGadgetToolTip(#Tools, "Herramientas (ayuda del gadget)")
RadSetGadgetState(#Tools, 0)

; solo ayuda del gadget
RadSegmentGadget(#Mode, 10, 60, 250, 32)
RadAddGadgetItem(#Mode, -1, "Mundo")
RadAddGadgetItem(#Mode, -1, "Local")
RadAddGadgetItem(#Mode, -1, "Pantalla")
RadGadgetToolTip(#Mode, "Sistema de coordenadas")
RadSetGadgetState(#Mode, 0)

; vertical
RadSegmentGadget(#Side, 10, 110, 180, 160, #RadSegment_Vertical | #RadSegment_Plain | #RadSegment_Fit | #RadSegment_Tint)
RadAddGadgetItem(#Side, -1, "Inicio", RadSymbolImage(#RadSymbol_Home))
RadAddGadgetItem(#Side, -1, "Archivos", RadSymbolImage(#RadSymbol_Folder))
RadAddGadgetItem(#Side, -1, "Avisos", RadSymbolImage(#RadSymbol_Warning))
RadSetGadgetItemToolTip(#Side, 0, "Volver a la pantalla de inicio")
RadSetGadgetItemToolTip(#Side, 1, "Archivos recientes y carpetas")
RadSetGadgetItemToolTip(#Side, 2, "Avisos pendientes")
RadSetGadgetState(#Side, 0)

RadButtonGadget(#Change, 10, 290, 250, 30, "Cambiar ayuda de Abrir")
RadListViewGadget(#Log, 280, 10, 410, 340)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #Tools, #Mode, #Side
          If RadEventType() = #PB_EventType_Change
            AddLog(Str(EventGadget()) + ": botón " + Str(RadGetGadgetState(EventGadget())) + " - ayuda '" + RadGetGadgetItemToolTip(EventGadget(), RadGetGadgetState(EventGadget())) + "'")
          EndIf
        Case #Change
          If RadEventType() = #PB_EventType_LeftClick
            Alt = Bool(Alt = #False)
            If Alt
              RadSetGadgetItemToolTip(#Tools, 1, "Abrir (Ctrl+O): elige un archivo del disco")
            Else
              RadSetGadgetItemToolTip(#Tools, 1, "Abrir un archivo")
            EndIf
            AddLog("Ayuda de Abrir: '" + RadGetGadgetItemToolTip(#Tools, 1) + "'")
          EndIf
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver
