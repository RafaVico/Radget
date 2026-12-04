;==============================================================================
; Radget - Prueba de los contenedores (fase 5)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
; Sin las macros, los contenedores Radget se cierran con RadCloseGadgetList().
;
; Qué comprobar:
;  1. Container con borde: los gadgets de dentro se colocan relativos a él.
;     "Tema oscuro al contenedor" cambia solo el contenedor y lo de dentro.
;     "Ocultar contenedor" / "Deshabilitar contenedor" afectan a todo lo de dentro.
;  2. Panel con 3 pestañas: clic en las pestañas, o foco en ellas (Tab) y
;     flechas Izquierda/Derecha/Inicio/Fin. Log: Change con la pestaña activa.
;     Hay un StringGadget nativo en la pestaña 2 (se mezclan nativos y Radget).
;     "Añadir pestaña" usa RadAddGadgetItem + RadOpenGadgetList.
;     "Deshabilitar panel" deshabilita el panel y el contenido de todas las pestañas.
;  3. ScrollArea (interior 600 x 700): barras, rueda, Mayús+rueda; las barras
;     solo aparecen si hacen falta. Log: Change con la posición.
;  4. Splitter vertical entre una lista y un texto: arrastrar el separador
;     (mínimos de 80 px); al redimensionar la ventana se mantiene la proporción.
;  5. Tab recorre todos los gadgets, también los de dentro de los contenedores,
;     y salta los de las pestañas ocultas.
;  6. Cambiar tema global.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #Cont
  #ContLabel
  #ContButton
  #ContCheck
  #ContToggle
  #Panel
  #P1Label
  #P1Option1
  #P1Option2
  #P2Label
  #P2String
  #P2Native
  #P3Track
  #P3Progress
  #Scroll
  #List
  #Info
  #Split
  #BtnContTheme
  #BtnContHide
  #BtnContDisable
  #BtnPanelDisable
  #BtnAddTab
  #BtnTheme
  #ChkWheel
  #Log
EndEnumeration

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Procedure LayoutWindow()
  Protected w = WindowWidth(#Win), h = WindowHeight(#Win)
  RadResizeGadget(#Split, 560, 10, w - 570, h - 240)
  ; la fila de botones y la casilla bajan con la ventana (si no, el Splitter las tapa)
  RadResizeGadget(#BtnContTheme,    #PB_Ignore, h - 220, #PB_Ignore, #PB_Ignore)
  RadResizeGadget(#BtnContHide,     #PB_Ignore, h - 220, #PB_Ignore, #PB_Ignore)
  RadResizeGadget(#BtnContDisable,  #PB_Ignore, h - 220, #PB_Ignore, #PB_Ignore)
  RadResizeGadget(#BtnPanelDisable, #PB_Ignore, h - 220, #PB_Ignore, #PB_Ignore)
  RadResizeGadget(#BtnAddTab,       #PB_Ignore, h - 220, #PB_Ignore, #PB_Ignore)
  RadResizeGadget(#BtnTheme,        #PB_Ignore, h - 220, #PB_Ignore, #PB_Ignore)
  RadResizeGadget(#ChkWheel,        #PB_Ignore, h - 178, #PB_Ignore, #PB_Ignore)
  ResizeGadget(#Log, 10, h - 140, w - 20, 130)
EndProcedure

Define i, Event, Gadget, Type, Tabs = 3, Tab, WheelTime, Name$

OpenWindow(#Win, 0, 0, 900, 640, "Radget " + #Radget_Version$ + " - Contenedores", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered)
WindowBounds(#Win, 760, 520, #PB_Ignore, #PB_Ignore)
RadApplyThemeToWindow(#Win)

; 1. Container
RadContainerGadget(#Cont, 10, 10, 260, 170, #PB_Container_Single)
  RadTextGadget(#ContLabel, 10, 10, 240, 22, "Dentro de un Container")
  RadButtonGadget(#ContButton, 10, 40, 240, 32, "Botón dentro")
  RadCheckBoxGadget(#ContCheck, 10, 82, 240, 24, "Casilla dentro")
  RadToggleGadget(#ContToggle, 10, 116, 240, 32, "Interruptor dentro")
RadCloseGadgetList()

; 2. Panel
RadPanelGadget(#Panel, 280, 10, 270, 170)
  RadAddGadgetItem(#Panel, -1, "General")
    RadTextGadget(#P1Label, 10, 10, 240, 22, "Pestaña 1")
    RadOptionGadget(#P1Option1, 10, 40, 240, 24, "Opción A")
    RadOptionGadget(#P1Option2, 10, 70, 240, 24, "Opción B")
    RadSetGadgetState(#P1Option1, #True)
  RadAddGadgetItem(#Panel, -1, "Textos")
    RadTextGadget(#P2Label, 10, 10, 240, 22, "Radget y nativo:")
    RadStringGadget(#P2String, 10, 36, 240, 28, "Radget")
    StringGadget(#P2Native, 10, 72, 240, 26, "Nativo")
  RadAddGadgetItem(#Panel, -1, "Valores")
    RadTrackBarGadget(#P3Track, 10, 14, 240, 30, 0, 100)
    RadProgressBarGadget(#P3Progress, 10, 56, 240, 20, 0, 100)
RadCloseGadgetList()

; 3. ScrollArea
RadScrollAreaGadget(#Scroll, 10, 190, 540, 220, 600, 700, 20)
  For i = 0 To 13
    RadButtonGadget(#PB_Any, 10 + (i % 2) * 300, 10 + (i / 2) * 95, 280, 80, "Botón " + Str(i + 1) + " del área")
  Next
RadCloseGadgetList()

; 4. Splitter
RadListViewGadget(#List, 0, 0, 100, 100)
For i = 1 To 40
  RadAddGadgetItem(#List, -1, "Elemento " + Str(i))
Next
RadTextGadget(#Info, 0, 0, 100, 100, "Arrastra el separador. Al redimensionar la ventana el reparto se mantiene en proporción.", #PB_Text_Border)
RadSplitterGadget(#Split, 560, 10, 330, 400, #List, #Info, #PB_Splitter_Vertical)
RadSetGadgetAttribute(#Split, #PB_Splitter_FirstMinimumSize, 80)
RadSetGadgetAttribute(#Split, #PB_Splitter_SecondMinimumSize, 80)

; botones de prueba
RadButtonGadget(#BtnContTheme,    10, 420, 170, 32, "Tema oscuro al contenedor", #PB_Button_Toggle)
RadButtonGadget(#BtnContHide,    186, 420, 140, 32, "Ocultar contenedor", #PB_Button_Toggle)
RadButtonGadget(#BtnContDisable, 332, 420, 170, 32, "Deshabilitar contenedor", #PB_Button_Toggle)
RadButtonGadget(#BtnPanelDisable,508, 420, 150, 32, "Deshabilitar panel", #PB_Button_Toggle)
RadButtonGadget(#BtnAddTab,      664, 420, 110, 32, "Añadir pestaña")
RadButtonGadget(#BtnTheme,       780, 420, 110, 32, "Cambiar tema", #PB_Button_Default)

RadCheckBoxGadget(#ChkWheel, 10, 462, 400, 24, "Registrar los eventos de rueda (diagnóstico)")
ListViewGadget(#Log, 10, 500, 880, 130)
LayoutWindow()
AddLog("Escala: " + StrD(DesktopResolutionX(), 2) + "  - Panel: ItemWidth = " + Str(RadGetGadgetAttribute(#Panel, #PB_Panel_ItemWidth)) + ", ItemHeight = " + Str(RadGetGadgetAttribute(#Panel, #PB_Panel_ItemHeight)))

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_SizeWindow
      LayoutWindow()

    Case #PB_Event_Gadget
      Gadget = EventGadget()
      ; diagnóstico: eventos de rueda tal como llegan de cada canvas
      If RadGetGadgetState(#ChkWheel) And EventType() = #PB_EventType_MouseWheel
        If Gadget = #Scroll
          Name$ = "zona visible"
        ElseIf RadGetGadgetText(Gadget) = ""
          Name$ = "fondo (área interior)"
        Else
          Name$ = "'" + RadGetGadgetText(Gadget) + "'"
        EndIf
        AddLog("Rueda: " + Name$ + "  delta = " + Str(GetGadgetAttribute(Gadget, #PB_Canvas_WheelDelta)) + "  +" + Str(ElapsedMilliseconds() - WheelTime) + " ms  Y = " + Str(RadGetGadgetAttribute(#Scroll, #PB_ScrollArea_Y)))
        WheelTime = ElapsedMilliseconds()
      EndIf
      Type   = RadEventType()
      If Gadget = #Log Or Type = #RadEventType_Ignored : Continue : EndIf

      Select Gadget
        Case #Panel
          AddLog("Panel: Change  pestaña = " + Str(RadGetGadgetState(#Panel)) + " '" + RadGetGadgetItemText(#Panel, RadGetGadgetState(#Panel)) + "'")
        Case #Scroll
          AddLog("ScrollArea: Change  X = " + Str(RadGetGadgetAttribute(#Scroll, #PB_ScrollArea_X)) + "  Y = " + Str(RadGetGadgetAttribute(#Scroll, #PB_ScrollArea_Y)))
        Case #Split
          AddLog("Splitter: Change  posición = " + Str(RadGetGadgetState(#Split)))
        Case #P3Track
          RadSetGadgetState(#P3Progress, RadGetGadgetState(#P3Track))
        Case #ContButton
          AddLog("Botón del contenedor: clic")
        Case #BtnContTheme
          If RadGetGadgetState(#BtnContTheme) : RadSetGadgetTheme(#Cont, "Dark") : Else : RadSetGadgetTheme(#Cont, "") : EndIf
        Case #BtnContHide
          RadHideGadget(#Cont, RadGetGadgetState(#BtnContHide))
        Case #BtnContDisable
          RadDisableGadget(#Cont, RadGetGadgetState(#BtnContDisable))
        Case #BtnPanelDisable
          RadDisableGadget(#Panel, RadGetGadgetState(#BtnPanelDisable))
        Case #BtnAddTab
          Tabs + 1
          Tab = RadAddGadgetItem(#Panel, -1, "Nueva " + Str(Tabs))
          ; AddGadgetItem deja abierta la lista de la nueva pestaña, como el estándar
          RadButtonGadget(#PB_Any, 10, 10, 200, 32, "Botón de la pestaña " + Str(Tabs))
          RadCloseGadgetList()
          RadSetGadgetState(#Panel, Tab)
          AddLog("Añadida la pestaña " + Str(Tab))
        Case #BtnTheme
          If RadGetGlobalTheme() = "Light" : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
          RadApplyThemeToWindow(#Win)
      EndSelect

    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 (Windows - x64)
; Folding = -
; EnableXP
; DPIAware