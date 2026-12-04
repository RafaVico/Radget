;==============================================================================
; Radget - Prueba de RadCalendarGadget (fase 6)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar:
;  1. Calendario (izquierda): hoy con un anillo, el día elegido relleno con el
;     acento, días de los meses vecinos atenuados, días marcados con un punto
;     (SetGadgetItemState #RadCalendar_Marked: el 10 y el 20 de cada mes que se ve
;     al pulsar "Marcar días").
;  2. Ratón: flechas de mes, clic en un día (también de otro mes), rueda.
;  3. Teclado (con el foco): flechas, RePág/AvPág, Inicio/Fin. Change en el log.
;  4. Límites (derecha): solo del 5 al 25 del mes actual; los demás días salen
;     deshabilitados y el teclado no pasa de ahí.
;  5. "Semana desde domingo" cambia el primer día; "Textos en inglés" cambia
;     los nombres. Deshabilitar, cambiar tema. Comparar con el nativo.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #Cal
  #CalLimits
  #Native
  #BtnBold
  #BtnFirst
  #BtnLang
  #BtnToday
  #BtnDisable
  #BtnTheme
  #Log
EndEnumeration

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Define Event, Gadget, Type, Now.q, First.q

OpenWindow(#Win, 0, 0, 800, 520, "Radget " + #Radget_Version$ + " - Calendar", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadCalendarGadget(#Cal, 16, 16, 260, 240)
RadCalendarGadget(#CalLimits, 290, 16, 260, 240)
Now = Date()
RadSetGadgetAttribute(#CalLimits, #PB_Calendar_Minimum, Date(Year(Now), Month(Now), 5, 0, 0, 0))
RadSetGadgetAttribute(#CalLimits, #PB_Calendar_Maximum, Date(Year(Now), Month(Now), 25, 0, 0, 0))
CalendarGadget(#Native, 564, 16, 220, 200)

RadButtonGadget(#BtnBold,    16, 270, 260, 32, "Marcar días (10 y 20)")
RadButtonGadget(#BtnFirst,  290, 270, 260, 32, "Semana desde domingo", #PB_Button_Toggle)
RadButtonGadget(#BtnLang,    16, 310, 260, 32, "Textos en inglés", #PB_Button_Toggle)
RadButtonGadget(#BtnToday,  290, 310, 260, 32, "Ir a hoy (SetGadgetState)")
RadButtonGadget(#BtnDisable, 16, 350, 260, 32, "Deshabilitar", #PB_Button_Toggle)
RadButtonGadget(#BtnTheme,  290, 350, 260, 32, "Cambiar tema")

ListViewGadget(#Log, 16, 394, 768, 112)

Repeat
  Event = WaitWindowEvent()
  If Event = #PB_Event_Gadget
    Gadget = EventGadget()
    Type   = RadEventType()
    If Gadget = #Log Or Gadget = #Native Or Type = #RadEventType_Ignored : Continue : EndIf
    Select Gadget
      Case #Cal, #CalLimits
        AddLog("Calendar " + Str(Gadget) + ": Change  " + FormatDate("%dd/%mm/%yyyy", RadGetGadgetState(Gadget)))
      Case #BtnBold
        First = RadGetGadgetState(#Cal)
        RadSetGadgetItemState(#Cal, Date(Year(First), Month(First), 10, 0, 0, 0), #RadCalendar_Marked)
        RadSetGadgetItemState(#Cal, Date(Year(First), Month(First), 20, 0, 0, 0), #RadCalendar_Marked)
      Case #BtnFirst
        If RadGetGadgetState(#BtnFirst) : RadSetCalendarFirstDay(0) : Else : RadSetCalendarFirstDay(1) : EndIf
      Case #BtnLang
        If RadGetGadgetState(#BtnLang)
          RadSetCalendarText("January,February,March,April,May,June,July,August,September,October,November,December", "Su,Mo,Tu,We,Th,Fr,Sa")
        Else
          RadSetCalendarText("Enero,Febrero,Marzo,Abril,Mayo,Junio,Julio,Agosto,Septiembre,Octubre,Noviembre,Diciembre", "D,L,M,X,J,V,S")
        EndIf
      Case #BtnToday
        RadSetGadgetState(#Cal, Date())
      Case #BtnDisable
        RadDisableGadget(#Cal, RadGetGadgetState(#BtnDisable))
        RadDisableGadget(#CalLimits, RadGetGadgetState(#BtnDisable))
      Case #BtnTheme
        If RadGetGlobalTheme() = "Light" : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
        RadApplyThemeToWindow(#Win)
    EndSelect
  EndIf
Until Event = #PB_Event_CloseWindow

; IDE Options = PureBasic 6.50 (Windows - x64)
; Folding = -
; EnableXP
; DPIAware