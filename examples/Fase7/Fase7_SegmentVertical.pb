;==============================================================================
; Radget - Segment vertical (#RadSegment_Vertical)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Izquierda: barra lateral (Plain + Fit + Tint) con iconos, texto a la
;     izquierda e insignias al borde derecho (número y punto). Al elegir, la
;     caja de acento se desliza en vertical y el texto cambia de color.
;  2. Centro: con caja y botones del mismo alto (reparte el alto del gadget),
;     separadores horizontales entre los no elegidos; estilo Subtle debajo.
;  3. Teclado (con el foco en uno): Arriba/Abajo, Inicio/Fin.
;  4. El registro muestra el elegido (#PB_EventType_Change) y el alto ocupado
;     (#RadSegment_ContentWidth en vertical).
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Gadgets
  #Side
  #Box
  #Soft
  #Dark
  #Log
EndEnumeration

Define Event

Procedure AddLog(Text$)
  RadAddGadgetItem(#Log, 0, Text$)
EndProcedure

OpenWindow(0, 0, 0, 760, 440, "Radget " + #Radget_Version$ + " - Segment vertical", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(0)

; barra lateral
RadSegmentGadget(#Side, 10, 10, 200, 420, #RadSegment_Vertical | #RadSegment_Plain | #RadSegment_Fit | #RadSegment_Tint)
RadAddGadgetItem(#Side, -1, "Inicio", RadSymbolImage(#RadSymbol_Home))
RadAddGadgetItem(#Side, -1, "Archivos", RadSymbolImage(#RadSymbol_Folder))
RadAddGadgetItem(#Side, -1, "Buscar", RadSymbolImage(#RadSymbol_Search))
RadAddGadgetItem(#Side, -1, "Avisos", RadSymbolImage(#RadSymbol_Warning))
RadAddGadgetItem(#Side, -1, "Ajustes", RadSymbolImage(#RadSymbol_Settings))
RadSetGadgetItemBadge(#Side, 1, "12")
RadSetGadgetItemBadge(#Side, 3, "")
RadSetGadgetState(#Side, 0)

; con caja, botones del mismo alto
RadSegmentGadget(#Box, 230, 10, 160, 200, #RadSegment_Vertical)
RadAddGadgetItem(#Box, -1, "Pequeño")
RadAddGadgetItem(#Box, -1, "Mediano")
RadAddGadgetItem(#Box, -1, "Grande")
RadAddGadgetItem(#Box, -1, "Enorme")
RadSetGadgetState(#Box, 1)

RadSegmentGadget(#Soft, 230, 230, 160, 120, #RadSegment_Vertical | #RadSegment_Subtle)
RadAddGadgetItem(#Soft, -1, "Mundo")
RadAddGadgetItem(#Soft, -1, "Local")
RadAddGadgetItem(#Soft, -1, "Pantalla")
RadSetGadgetState(#Soft, 0)

RadToggleGadget(#Dark, 230, 370, 160, 26, "Tema oscuro")
RadListViewGadget(#Log, 410, 10, 340, 420)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #Side, #Box, #Soft
          If RadEventType() = #PB_EventType_Change
            AddLog(Str(EventGadget()) + ": " + RadGetGadgetText(EventGadget()) + " (alto ocupado " + Str(RadGetGadgetAttribute(EventGadget(), #RadSegment_ContentWidth)) + ")")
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
