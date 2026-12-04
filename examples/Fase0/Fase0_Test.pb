;==============================================================================
; Radget - Prueba de la fase 0 (núcleo + RadButtonGadget)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar (anotar el resultado en cada plataforma):
;  1. Compila sin errores ni avisos.
;  2. Hover, pulsado y foco se ven bien; esquinas redondeadas limpias.
;  3. Tab / Shift+Tab mueven el foco entre los botones Radget, de uno en uno
;     (si salta de dos en dos, el sistema también gestiona el Tab).
;  4. Espacio e Intro sobre un botón con foco -> aparece UN LeftClick en el log.
;  5. Clic normal -> UN LeftClick. Pulsar dentro, arrastrar fuera y soltar:
;     el canvas manda LeftClick igualmente, pero RadEventType() lo ignora.
;  6. El botón deshabilitado no reacciona ni recibe foco.
;  7. El toggle cambia de estado (se muestra en el log).
;  8. "Cambiar tema" alterna Claro/Oscuro; el botón "Tema propio" no cambia.
;  9. Con escalado 150 % / 200 %: texto y bordes nítidos, y el hover/clic
;     responde en todo el botón (si solo responde en una parte, las coordenadas
;     del ratón del canvas no están en píxeles físicos).
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #BtnNormal
  #BtnDefault
  #BtnToggle
  #BtnLeft
  #BtnRight
  #BtnDisabled
  #BtnCustom
  #BtnSquare
  #BtnTheme
  #BtnNative
  #ChkMove
  #Log
EndEnumeration

Global BtnAny

Procedure.s EventTypeName(Type)
  Select Type
    Case #PB_EventType_LeftClick       : ProcedureReturn "LeftClick"
    Case #PB_EventType_LeftDoubleClick : ProcedureReturn "LeftDoubleClick"
    Case #PB_EventType_RightClick      : ProcedureReturn "RightClick"
    Case #PB_EventType_LeftButtonDown  : ProcedureReturn "LeftButtonDown"
    Case #PB_EventType_LeftButtonUp    : ProcedureReturn "LeftButtonUp"
    Case #PB_EventType_MouseEnter      : ProcedureReturn "MouseEnter"
    Case #PB_EventType_MouseLeave      : ProcedureReturn "MouseLeave"
    Case #PB_EventType_MouseMove       : ProcedureReturn "MouseMove"
    Case #PB_EventType_KeyDown         : ProcedureReturn "KeyDown"
    Case #PB_EventType_KeyUp           : ProcedureReturn "KeyUp"
    Case #PB_EventType_Input           : ProcedureReturn "Input"
    Case #PB_EventType_Focus           : ProcedureReturn "Focus"
    Case #PB_EventType_LostFocus       : ProcedureReturn "LostFocus"
    Case #PB_EventType_Change          : ProcedureReturn "Change"
  EndSelect
  ProcedureReturn "Tipo " + Str(Type)
EndProcedure

Procedure.s GadgetName(Gadget)
  Select Gadget
    Case #BtnNormal   : ProcedureReturn "Normal"
    Case #BtnDefault  : ProcedureReturn "Default"
    Case #BtnToggle   : ProcedureReturn "Toggle"
    Case #BtnLeft     : ProcedureReturn "Izquierda"
    Case #BtnRight    : ProcedureReturn "Derecha"
    Case #BtnDisabled : ProcedureReturn "Deshabilitado"
    Case #BtnCustom   : ProcedureReturn "Tema propio"
    Case #BtnSquare   : ProcedureReturn "Colores propios"
    Case #BtnTheme    : ProcedureReturn "Cambiar tema"
    Case #BtnNative   : ProcedureReturn "Nativo"
    Case #ChkMove     : ProcedureReturn "Check"
    Case #Log         : ProcedureReturn "Log"
  EndSelect
  If Gadget = BtnAny : ProcedureReturn "#PB_Any" : EndIf
  ProcedureReturn "Gadget " + Str(Gadget)
EndProcedure

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

; Tema personalizado: copia del claro con esquinas rectas y acento verde
RadThemeCopy("Verde", "Light")
RadThemeSetValue("Verde", #RadValue_Radius, 0)
RadThemeSetColor("Verde", #RadColor_Accent,        RGB(30, 140, 70))
RadThemeSetColor("Verde", #RadColor_AccentHover,   RGB(45, 160, 85))
RadThemeSetColor("Verde", #RadColor_AccentPressed, RGB(20, 115, 55))
RadThemeSetColor("Verde", #RadColor_FocusRing,     RGB(30, 140, 70))

OpenWindow(#Win, 0, 0, 560, 440, "Radget " + #Radget_Version$ + " - Fase 0", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadButtonGadget(#BtnNormal,   10,  10, 180, 32, "Botón normal")
RadButtonGadget(#BtnDefault,  10,  50, 180, 32, "Botón por defecto", #PB_Button_Default)
RadButtonGadget(#BtnToggle,   10,  90, 180, 32, "Toggle", #PB_Button_Toggle)
RadButtonGadget(#BtnLeft,     10, 130, 180, 32, "Texto a la izquierda", #PB_Button_Left)
RadButtonGadget(#BtnRight,    10, 170, 180, 32, "Texto a la derecha", #PB_Button_Right)
RadButtonGadget(#BtnDisabled, 10, 210, 180, 32, "Deshabilitado")
RadDisableGadget(#BtnDisabled, #True)
RadButtonGadget(#BtnCustom,   10, 250, 180, 32, "Tema propio", #PB_Button_Default)
RadSetGadgetTheme(#BtnCustom, "Verde")
RadButtonGadget(#BtnSquare,   10, 290, 180, 32, "Colores propios con un texto muy largo")
RadSetGadgetColor(#BtnSquare, #PB_Gadget_BackColor, RGB(255, 230, 150))
RadSetGadgetColor(#BtnSquare, #PB_Gadget_FrontColor, RGB(120, 60, 0))
BtnAny = RadButtonGadget(#PB_Any, 10, 330, 180, 32, "Creado con #PB_Any")
RadButtonGadget(#BtnTheme,    10, 390, 180, 36, "Cambiar tema", #PB_Button_Default)

ButtonGadget(#BtnNative,     200,  10, 150, 32, "Botón nativo")
CheckBoxGadget(#ChkMove,     360,  10, 190, 32, "Mostrar MouseMove")
ListViewGadget(#Log,         200,  50, 350, 380)

AddLog("Escala del escritorio: " + StrD(DesktopResolutionX(), 2))
AddLog("Tema global: " + RadGetGlobalTheme())
AddLog("¿Nativo es Radget? " + Str(RadIsRadget(#BtnNative)) + " / ¿Normal? " + Str(RadIsRadget(#BtnNormal)))

AddLog("Formato: gadget: EventType() -> RadEventType()")

Define Event, Gadget, Type, RawType, Line$

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Gadget  = EventGadget()
      RawType = EventType()          ; lo que manda el canvas
      Type    = RadEventType()       ; lo que mandaría el gadget estándar
      If Gadget = #Log : Continue : EndIf
      If RawType = #PB_EventType_MouseMove And GetGadgetState(#ChkMove) = 0 : Continue : EndIf

      Line$ = GadgetName(Gadget) + ": " + EventTypeName(RawType) + " -> "
      If Type = #RadEventType_Ignored
        Line$ = Line$ + "(ignorado)"
      Else
        Line$ = Line$ + EventTypeName(Type)
      EndIf
      AddLog(Line$)

      If Type = #PB_EventType_LeftClick
        Select Gadget
          Case #BtnToggle
            AddLog("   estado del toggle = " + Str(RadGetGadgetState(#BtnToggle)))
          Case #BtnTheme
            If RadGetGlobalTheme() = "Light"
              RadSetGlobalTheme("Dark")
            Else
              RadSetGlobalTheme("Light")
            EndIf
            RadApplyThemeToWindow(#Win)
            AddLog("   tema global = " + RadGetGlobalTheme())
          Case #BtnNormal
            RadSetGadgetText(#BtnNormal, "Pulsado " + FormatDate("%hh:%ii:%ss", Date()))
        EndSelect
      EndIf

    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 (Windows - x64)
; Folding = -
; EnableXP
; DPIAware