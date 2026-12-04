;==============================================================================
; Radget - Prueba del archivo opcional de macros
;------------------------------------------------------------------------------
; Código escrito con comandos estándar. Al incluir RadgetMacros.pbi los botones
; pasan a ser Radget sin tocar nada más.
;
; Qué comprobar:
;  1. Compila (PureBasic permite redefinir comandos nativos con Macro).
;  2. Los botones se ven como Radget; el TextGadget sigue siendo nativo.
;  3. SetGadgetText / GetGadgetText / DisableGadget funcionan en ambos tipos.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"
XIncludeFile "../../RadgetMacros.pbi"

Enumeration
  #Btn1
  #Btn2
  #Txt
EndEnumeration

OpenWindow(0, 0, 0, 320, 150, "Radget - macros", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(0)

ButtonGadget(#Btn1, 10, 10, 140, 32, "Cambiar texto")
ButtonGadget(#Btn2, 160, 10, 150, 32, "Deshabilitar", #PB_Button_Toggle)
TextGadget(#Txt, 10, 60, 300, 24, "Texto nativo")

Define Event
Repeat
  Event = WaitWindowEvent()
  If Event = #PB_Event_Gadget And EventType() = #PB_EventType_LeftClick
    Select EventGadget()
      Case #Btn1
        SetGadgetText(#Txt, "Botón: " + GetGadgetText(#Btn1) + " - " + FormatDate("%hh:%ii:%ss", Date()))
      Case #Btn2
        DisableGadget(#Btn1, GetGadgetState(#Btn2))
    EndSelect
  EndIf
Until Event = #PB_Event_CloseWindow

; IDE Options = PureBasic 6.50 (Windows - x64)
; EnableXP
; DPIAware