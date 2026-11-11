;==============================================================================
; Radget - Demostración de la fase 2 (ScrollBar, TrackBar, Spin)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar:
;  1. ScrollBar: flechas (mantener pulsado repite), clic en la pista avanza
;     una página (y repite mientras el ratón siga ahí), arrastre de la barra,
;     rueda. El valor máximo es Máximo - Página + 1 (90 y 901 aquí).
;  2. TrackBar: clic en cualquier punto, arrastre, rueda y, con foco, flechas,
;     RePág/AvPág, Inicio/Fin. Las marcas no se amontonan.
;  3. El TrackBar vertical tiene el mínimo abajo.
;  4. Spin numérico: botones (con repetición), rueda y flechas; no pasa de los
;     límites. El Spin de meses muestra el texto que pone el programa.
;  5. Log: Change para ScrollBar/TrackBar, Up/Down para Spin, y nada más.
;  6. "Deshabilitar" y "Cambiar tema" afectan a todos.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #ScrollH
  #ScrollV
  #Track
  #TrackTicks
  #TrackV
  #SpinNum
  #SpinMonth
  #TxtValues
  #BtnTheme
  #BtnDisable
  #Log
EndEnumeration

Global Dim Months.s(11)
Define i
For i = 0 To 11
  Months(i) = StringField("Enero,Febrero,Marzo,Abril,Mayo,Junio,Julio,Agosto,Septiembre,Octubre,Noviembre,Diciembre", i + 1, ",")
Next

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Procedure ShowValues()
  RadSetGadgetText(#TxtValues, "ScrollBar H: " + Str(RadGetGadgetState(#ScrollH)) + "   V: " + Str(RadGetGadgetState(#ScrollV)) + #LF$ +
                               "TrackBar: " + Str(RadGetGadgetState(#Track)) + "   marcas: " + Str(RadGetGadgetState(#TrackTicks)) + "   vertical: " + Str(RadGetGadgetState(#TrackV)) + #LF$ +
                               "Spin: " + Str(RadGetGadgetState(#SpinNum)) + "   mes: " + Str(RadGetGadgetState(#SpinMonth)) + " (" + RadGetGadgetText(#SpinMonth) + ")")
EndProcedure

Procedure.s TypeName(Type)
  Select Type
    Case #PB_EventType_Change    : ProcedureReturn "Change"
    Case #PB_EventType_Up        : ProcedureReturn "Up"
    Case #PB_EventType_Down      : ProcedureReturn "Down"
    Case #PB_EventType_LeftClick : ProcedureReturn "LeftClick"
  EndSelect
  ProcedureReturn "Tipo " + Str(Type)
EndProcedure

OpenWindow(#Win, 0, 0, 480, 500, "Radget " + #Radget_Version$ + " - Fase 2", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadScrollBarGadget(#ScrollH, 10, 10, 320, 18, 0, 100, 10)
RadScrollBarGadget(#ScrollV, 350, 10, 18, 220, 0, 1000, 100, #PB_ScrollBar_Vertical)

RadTrackBarGadget(#Track,      10, 44, 320, 28, 0, 100)
RadTrackBarGadget(#TrackTicks, 10, 80, 320, 36, 0, 20, #PB_TrackBar_Ticks)
RadTrackBarGadget(#TrackV,    390, 10, 40, 220, 0, 10, #PB_TrackBar_Vertical | #PB_TrackBar_Ticks)
RadSetGadgetState(#Track, 40)
RadSetGadgetState(#TrackTicks, 5)

RadSpinGadget(#SpinNum,   10, 130, 120, 30, 0, 50, #PB_Spin_Numeric)
RadSetGadgetState(#SpinNum, 10)
RadSpinGadget(#SpinMonth, 150, 130, 180, 30, 0, 11)
RadSetGadgetState(#SpinMonth, 0)
RadSetGadgetText(#SpinMonth, Months(0))

RadTextGadget(#TxtValues, 10, 172, 320, 60, "", #PB_Text_Border)

RadButtonGadget(#BtnTheme,   10, 244, 160, 32, "Cambiar tema", #PB_Button_Default)
RadButtonGadget(#BtnDisable, 180, 244, 150, 32, "Deshabilitar", #PB_Button_Toggle)

ListViewGadget(#Log, 10, 288, 460, 202)
AddLog("Escala del escritorio: " + StrD(DesktopResolutionX(), 2))
ShowValues()

Define Event, Gadget, Type, State

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Gadget = EventGadget()
      Type   = RadEventType()
      If Gadget = #Log Or Type = #RadEventType_Ignored : Continue : EndIf

      Select Gadget
        Case #BtnTheme
          If RadGetGlobalTheme() = "Light" : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
          RadApplyThemeToWindow(#Win)

        Case #BtnDisable
          State = RadGetGadgetState(#BtnDisable)
          For i = #ScrollH To #TxtValues
            RadDisableGadget(i, State)
          Next

        Case #SpinMonth
          RadSetGadgetText(#SpinMonth, Months(RadGetGadgetState(#SpinMonth)))
          AddLog("Spin mes: " + TypeName(Type))

        Default
          AddLog("Gadget " + Str(Gadget) + ": " + TypeName(Type) + ", estado = " + Str(RadGetGadgetState(Gadget)))
      EndSelect
      ShowValues()

    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver
