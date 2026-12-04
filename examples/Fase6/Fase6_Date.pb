;==============================================================================
; Radget - Prueba de RadDateGadget (fase 6)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar:
;  1. Fecha con calendario: clic en el botón (o Alt+Abajo / F4) abre el
;     calendario; elegir un día lo cierra y manda Change. En el calendario:
;     flechas, RePág/AvPág, Intro, Escape. Clic fuera, Tab o mover la ventana
;     lo cierran.
;  2. Edición por partes: clic en el día, el mes o el año (o Izquierda/Derecha),
;     Arriba/Abajo y rueda cambian esa parte; escribir cifras ("15" en el día,
;     "2030" en el año) y pasa sola a la siguiente parte.
;  3. Fecha y hora (máscara "%dd/%mm/%yyyy %hh:%ii") con #PB_Date_UpDown:
;     los botones cambian la parte activa (con repetición al mantener pulsado).
;  4. #PB_Date_CheckBox: la casilla deja la fecha sin valor (estado 0, texto
;     atenuado); cambiar la fecha la vuelve a marcar.
;  5. Límites: entre hoy y dentro de 30 días.
;  6. Botones: leer (Get/SetGadgetState, GetGadgetText), poner el 1 de enero
;     con SetGadgetText, deshabilitar, cambiar tema. Comparar con el nativo.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #LblA
  #DateA
  #LblB
  #DateB
  #LblC
  #DateC
  #LblD
  #DateD
  #LblN
  #Native
  #BtnRead
  #BtnSet
  #BtnDisable
  #BtnTheme
  #Log
EndEnumeration

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Define Event, Gadget, Type, i, Now.q = Date()

OpenWindow(#Win, 0, 0, 640, 460, "Radget " + #Radget_Version$ + " - Date", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadTextGadget(#LblA, 16, 20, 200, 24, "Fecha (calendario)")
RadDateGadget(#DateA, 220, 16, 180, 30)
RadTextGadget(#LblB, 16, 60, 200, 24, "Fecha y hora (UpDown)")
RadDateGadget(#DateB, 220, 56, 180, 30, "%dd/%mm/%yyyy %hh:%ii", 0, #PB_Date_UpDown)
RadTextGadget(#LblC, 16, 100, 200, 24, "Opcional (CheckBox)")
RadDateGadget(#DateC, 220, 96, 180, 30, "%dd/%mm/%yyyy", 0, #PB_Date_CheckBox)
RadTextGadget(#LblD, 16, 140, 200, 24, "Próximos 30 días")
RadDateGadget(#DateD, 220, 136, 180, 30, "%yyyy-%mm-%dd")
RadSetGadgetAttribute(#DateD, #PB_Date_Minimum, Now)
RadSetGadgetAttribute(#DateD, #PB_Date_Maximum, AddDate(Now, #PB_Date_Day, 30))
RadTextGadget(#LblN, 16, 180, 200, 24, "Nativo")
DateGadget(#Native, 220, 176, 180, 30)

RadButtonGadget(#BtnRead,    420, 16, 200, 32, "Leer estado y texto")
RadButtonGadget(#BtnSet,     420, 56, 200, 32, "Poner 01/01/2030")
RadButtonGadget(#BtnDisable, 420, 96, 200, 32, "Deshabilitar", #PB_Button_Toggle)
RadButtonGadget(#BtnTheme,   420, 136, 200, 32, "Cambiar tema")

ListViewGadget(#Log, 16, 224, 608, 222)

Repeat
  Event = WaitWindowEvent()
  If Event = #PB_Event_Gadget
    Gadget = EventGadget()
    Type   = RadEventType()
    If Gadget = #Log Or Gadget = #Native Or Type = #RadEventType_Ignored : Continue : EndIf
    Select Gadget
      Case #DateA, #DateB, #DateC, #DateD
        AddLog("Date " + Str(Gadget) + ": Change  estado = " + Str(RadGetGadgetState(Gadget)) + "  texto = '" + RadGetGadgetText(Gadget) + "'")
      Case #BtnRead
        For i = #DateA To #DateD Step 2
          AddLog("Date " + Str(i) + ": estado = " + Str(RadGetGadgetState(i)) + "  texto = '" + RadGetGadgetText(i) + "'  FormatDate = " + FormatDate("%dd/%mm/%yyyy %hh:%ii:%ss", RadGetGadgetState(i)))
        Next
      Case #BtnSet
        RadSetGadgetText(#DateA, "01/01/2030")
        RadSetGadgetState(#DateB, Date(2030, 1, 1, 12, 30, 0))
      Case #BtnDisable
        For i = #DateA To #DateD Step 2
          RadDisableGadget(i, RadGetGadgetState(#BtnDisable))
        Next
      Case #BtnTheme
        If RadGetGlobalTheme() = "Light" : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
        RadApplyThemeToWindow(#Win)
    EndSelect
  EndIf
Until Event = #PB_Event_CloseWindow

; IDE Options = PureBasic 6.50 (Windows - x64)
; CursorPosition = 9
; Folding = -
; EnableXP
; DPIAware