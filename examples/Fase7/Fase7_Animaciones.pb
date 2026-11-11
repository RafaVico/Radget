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
;  4. Segmentos y pestañas (Pills / Underline): el elegido se desliza hasta
;     el nuevo y el texto cambia de color según lo cubre; el resaltado bajo el
;     ratón aparece y se desvanece (también en las pestañas clásicas).
;  5. Listas (ListView, ListIcon, Tree): el resaltado de la fila bajo el ratón
;     aparece y se desvanece al moverlo; al salir de la lista se apaga.
;     Cabeceras del ListIcon: el resaltado de la columna bajo el ratón y al
;     pulsarla también se desvanece.
;  6. ComboBox: el fondo cambia suave al pasar el ratón y pulsar; la flecha se
;     voltea al abrir y al cerrar; en el editable, la zona de la flecha se
;     ilumina al pasar por ella.
;  7. Cambiar de tema y deshabilitar no deja nada a medias.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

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
  #Seg
  #SegSubtle
  #Pills
  #Underline
  #Classic
  #Combo
  #ComboEdit
  #List
  #Icons
  #Tree
  #Dark
  #Disable
EndEnumeration

#TimerAuto = 1

Define Event, i, Dark

OpenWindow(#Win, 0, 0, 1060, 600, "Radget " + #Radget_Version$ + " - Animaciones", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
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

; segmentos y pestañas
RadSegmentGadget(#Seg, 660, 16, 384, 30)
RadSegmentGadget(#SegSubtle, 660, 54, 384, 30, #RadSegment_Fit | #RadSegment_Subtle)
For i = 0 To 3
  RadAddGadgetItem(#Seg, -1, StringField("Mover,Rotar,Escalar,Seleccionar", i + 1, ","))
  RadAddGadgetItem(#SegSubtle, -1, StringField("Mundo,Local,Vista,Cursor 3D", i + 1, ","))
Next
RadSetGadgetState(#Seg, 0)
RadSetGadgetState(#SegSubtle, 0)

RadPanelGadget(#Pills, 660, 96, 384, 90)
RadSetGadgetAttribute(#Pills, #RadPanel_TabStyle, #RadTabs_Pills)
For i = 0 To 3 : RadAddGadgetItem(#Pills, -1, StringField("Escena,Recursos,Consola,Ajustes", i + 1, ",")) : Next
RadCloseGadgetList()
RadPanelGadget(#Underline, 660, 196, 384, 90)
RadSetGadgetAttribute(#Underline, #RadPanel_TabStyle, #RadTabs_Underline)
For i = 0 To 3 : RadAddGadgetItem(#Underline, -1, StringField("General,Material,Física,Scripts", i + 1, ",")) : Next
RadCloseGadgetList()
RadPanelGadget(#Classic, 660, 296, 384, 90)
For i = 0 To 2 : RadAddGadgetItem(#Classic, -1, StringField("Uno,Dos,Tres", i + 1, ",")) : Next
RadCloseGadgetList()

; combos
RadComboBoxGadget(#Combo, 360, 362, 140, 30)
RadComboBoxGadget(#ComboEdit, 508, 362, 140, 30, #PB_ComboBox_Editable)
For i = 1 To 6
  RadAddGadgetItem(#Combo, -1, "Opción " + Str(i))
  RadAddGadgetItem(#ComboEdit, -1, "Valor " + Str(i))
Next
RadSetGadgetState(#Combo, 0)

; listas
RadListViewGadget(#List, 16, 410, 240, 176)
RadListIconGadget(#Icons, 266, 410, 380, 176, "Nombre", 200, #PB_ListIcon_FullRowSelect)
RadAddGadgetColumn(#Icons, 1, "Tipo", 120)
RadTreeGadget(#Tree, 660, 396, 384, 190)
For i = 1 To 30
  RadAddGadgetItem(#List, -1, "Elemento " + Str(i))
  RadAddGadgetItem(#Icons, -1, "Recurso " + Str(i) + #LF$ + "textura")
Next
RadSetGadgetItemColor(#List, 3, #PB_Gadget_BackColor, RGB(250, 225, 160))
For i = 0 To 5
  RadAddGadgetItem(#Tree, -1, "Grupo " + Str(i + 1), 0, 0)
  RadAddGadgetItem(#Tree, -1, "Malla", 0, 1)
  RadAddGadgetItem(#Tree, -1, "Luz", 0, 1)
Next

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
          For i = #Btn1 To #Tree : If i < #Plus Or i > #Time : RadDisableGadget(i, RadGetGadgetState(#Disable)) : EndIf : Next
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver
