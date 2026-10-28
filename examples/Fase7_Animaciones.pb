;==============================================================================
; Radget - Prueba de las animaciones (fase 7)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar:
;  1. Botones, casillas, opciones e interruptores: al pasar el ratón, pulsar y
;     cambiar de estado los colores cambian con una transición suave. El
;     interruptor desliza el botón; la marca de la casilla aparece y se
;     desvanece; el punto de la opción crece y encoge.
;  2. ProgressBar: los cambios de valor se deslizan ("+10", "-10", "Aleatorio",
;     "Automático"). "Indeterminado" pone #PB_ProgressBar_Unknown: un tramo
;     recorre la pista sin parar (también la vertical).
;  3. "Animaciones" las desactiva (RadSetAnimations): todo cambia al instante,
;     salvo el estado indeterminado. El deslizador cambia la duración
;     (RadSetAnimationTime); con 600 ms se ven bien las transiciones.
;  4. Cambiar de tema y deshabilitar no deja nada a medias.
;==============================================================================

EnableExplicit

XIncludeFile "../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #Btn1
  #Btn2
  #Btn3
  #Chk1
  #Chk2
  #Chk3
  #Opt1
  #Opt2
  #Opt3
  #Tgl1
  #Tgl2
  #Bar
  #BarUnknown
  #BarV
  #BarVUnknown
  #Plus
  #Minus
  #Random
  #Auto
  #Unknown
  #Anim
  #LblTime
  #Time
  #Dark
  #Disable
EndEnumeration

#TimerAuto = 1

Define Event, i, Dark

OpenWindow(#Win, 0, 0, 640, 420, "Radget " + #Radget_Version$ + " - Animaciones", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadButtonGadget(#Btn1, 16, 16, 140, 34, "Normal")
RadButtonGadget(#Btn2, 166, 16, 140, 34, "Por defecto", #PB_Button_Default)
RadButtonGadget(#Btn3, 316, 16, 140, 34, "Conmutable", #PB_Button_Toggle)

RadCheckBoxGadget(#Chk1, 16, 64, 200, 26, "Casilla")
RadCheckBoxGadget(#Chk2, 16, 94, 200, 26, "Casilla marcada")
RadSetGadgetState(#Chk2, #PB_Checkbox_Checked)
RadCheckBoxGadget(#Chk3, 16, 124, 200, 26, "Tres estados", #PB_CheckBox_ThreeState)
RadSetGadgetState(#Chk3, #PB_Checkbox_Inbetween)

RadOptionGadget(#Opt1, 236, 64, 200, 26, "Opción 1")
RadOptionGadget(#Opt2, 236, 94, 200, 26, "Opción 2")
RadOptionGadget(#Opt3, 236, 124, 200, 26, "Opción 3")
RadSetGadgetState(#Opt1, 1)

RadToggleGadget(#Tgl1, 456, 64, 170, 26, "Interruptor")
RadToggleGadget(#Tgl2, 456, 94, 170, 26, "Encendido")
RadSetGadgetState(#Tgl2, 1)

RadProgressBarGadget(#Bar, 16, 172, 520, 20, 0, 100)
RadSetGadgetState(#Bar, 30)
RadProgressBarGadget(#BarUnknown, 16, 202, 520, 8, 0, 100)
RadSetGadgetState(#BarUnknown, #PB_ProgressBar_Unknown)
RadProgressBarGadget(#BarV, 556, 172, 20, 150, 0, 100, #PB_ProgressBar_Vertical)
RadSetGadgetState(#BarV, 30)
RadProgressBarGadget(#BarVUnknown, 596, 172, 20, 150, 0, 100, #PB_ProgressBar_Vertical)
RadSetGadgetState(#BarVUnknown, #PB_ProgressBar_Unknown)

RadButtonGadget(#Plus, 16, 224, 80, 30, "+10")
RadButtonGadget(#Minus, 104, 224, 80, 30, "-10")
RadButtonGadget(#Random, 192, 224, 100, 30, "Aleatorio")
RadButtonGadget(#Auto, 300, 224, 110, 30, "Automático", #PB_Button_Toggle)
RadButtonGadget(#Unknown, 418, 224, 118, 30, "Indeterminado", #PB_Button_Toggle)

RadToggleGadget(#Anim, 16, 290, 200, 26, "Animaciones")
RadSetGadgetState(#Anim, RadGetAnimations())
RadTextGadget(#LblTime, 236, 292, 120, 24, "Duración (ms)")
RadTrackBarGadget(#Time, 356, 288, 180, 30, 0, 600)
RadSetGadgetAttribute(#Time, #RadTrackBar_ShowValue, #True)
RadSetGadgetState(#Time, 140)

RadButtonGadget(#Dark, 16, 360, 160, 34, "Tema oscuro", #PB_Button_Toggle)
RadButtonGadget(#Disable, 186, 360, 160, 34, "Deshabilitar", #PB_Button_Toggle)

Procedure SetBars(Value)
  If Value < 0 : Value = 0 : EndIf
  If Value > 100 : Value = 100 : EndIf
  RadSetGadgetState(#Bar, Value)
  RadSetGadgetState(#BarV, Value)
EndProcedure

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Timer
      If EventTimer() = #TimerAuto
        If RadGetGadgetState(#Bar) >= 100 : SetBars(0) : Else : SetBars(RadGetGadgetState(#Bar) + 7) : EndIf
      EndIf
    Case #PB_Event_Gadget
      If RadEventType() = #RadEventType_Ignored : Continue : EndIf
      Select EventGadget()
        Case #Plus   : SetBars(RadGetGadgetState(#Bar) + 10)
        Case #Minus  : SetBars(RadGetGadgetState(#Bar) - 10)
        Case #Random : SetBars(Random(100))
        Case #Auto
          If RadGetGadgetState(#Auto)
            AddWindowTimer(#Win, #TimerAuto, 400)
          Else
            RemoveWindowTimer(#Win, #TimerAuto)
          EndIf
        Case #Unknown
          If RadGetGadgetState(#Unknown)
            RadSetGadgetState(#Bar, #PB_ProgressBar_Unknown)
          Else
            RadSetGadgetState(#Bar, RadGetGadgetState(#BarV))
          EndIf
        Case #Anim
          RadSetAnimations(RadGetGadgetState(#Anim))
        Case #Time
          RadSetAnimationTime(RadGetGadgetState(#Time))
        Case #Dark
          If RadGetGadgetState(#Dark) : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
        Case #Disable
          For i = #Btn1 To #BarVUnknown : RadDisableGadget(i, RadGetGadgetState(#Disable)) : Next
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver
