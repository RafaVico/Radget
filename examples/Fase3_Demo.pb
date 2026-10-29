;==============================================================================
; Radget - Demostración de la fase 3 (edición de texto)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar en los campos:
;  1. Escribir, acentos y teclas muertas (á, ñ, ü, €, @ con AltGr...).
;  2. Cursor parpadeante; deja de parpadear mientras se escribe.
;  3. Selección: arrastrar con el ratón, doble clic (palabra), Mayús+flechas,
;     Mayús+Inicio/Fin, Ctrl+A.
;  4. Ctrl+flechas (por palabras), Ctrl+Retroceso / Ctrl+Supr.
;  5. Ctrl+C / Ctrl+X / Ctrl+V, Ctrl+Z / Ctrl+Y (o Ctrl+Mayús+Z).
;  6. Clic derecho: menú contextual (opciones activas según el caso).
;  7. Texto más largo que el campo: se desplaza para seguir al cursor.
;  8. Tab entra seleccionando todo; un clic coloca el cursor sin seleccionar.
;  9. Contraseña: no se puede copiar; el botón del ojo la muestra/oculta.
; 10. Numérico: solo dígitos y máximo 5. Mayúsculas: convierte al escribir.
; 11. Solo lectura: se puede seleccionar y copiar, no modificar.
; 12. Spin: escribir un número, flechas arriba/abajo, rueda; al salir del campo
;     un valor fuera de rango se ajusta.
; 13. Log: Change, Focus, LostFocus (String) y Change/Up/Down (Spin).
;==============================================================================

EnableExplicit

XIncludeFile "../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #LblName
  #StrName
  #LblPass
  #StrPass
  #LblNum
  #StrNum
  #LblUpper
  #StrUpper
  #LblRead
  #StrRead
  #LblBorder
  #StrBorder
  #LblDisabled
  #StrDisabled
  #LblSpin
  #SpinNum
  #LblNative
  #StrNative
  #TxtEcho
  #BtnTheme
  #Log
EndEnumeration

Global NewMap Names.s()

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Procedure.s TypeName(Type)
  Select Type
    Case #PB_EventType_Change    : ProcedureReturn "Change"
    Case #PB_EventType_Focus     : ProcedureReturn "Focus"
    Case #PB_EventType_LostFocus : ProcedureReturn "LostFocus"
    Case #PB_EventType_Up        : ProcedureReturn "Up"
    Case #PB_EventType_Down      : ProcedureReturn "Down"
    Case #PB_EventType_LeftClick : ProcedureReturn "LeftClick"
  EndSelect
  ProcedureReturn "Tipo " + Str(Type)
EndProcedure

Procedure Row(Label, Field, y, Text$, Name$)
  RadTextGadget(Label, 10, y + 6, 120, 22, Text$)
  Names(Str(Field)) = Name$
EndProcedure

OpenWindow(#Win, 0, 0, 560, 600, "Radget " + #Radget_Version$ + " - Fase 3", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

Row(#LblName, #StrName, 10, "Nombre:", "Nombre")
RadStringGadget(#StrName, 130, 10, 300, 30, "", #RadString_ClearButton)
RadSetGadgetPlaceholder(#StrName, "Escribe tu nombre")

Row(#LblPass, #StrPass, 48, "Contraseña:", "Contraseña")
RadStringGadget(#StrPass, 130, 48, 300, 30, "secreto", #PB_String_Password | #RadString_PasswordToggle)

Row(#LblNum, #StrNum, 86, "Numérico (5):", "Numérico")
RadStringGadget(#StrNum, 130, 86, 140, 30, "123", #PB_String_Numeric)
RadSetGadgetAttribute(#StrNum, #PB_String_MaximumLength, 5)

Row(#LblUpper, #StrUpper, 124, "Mayúsculas:", "Mayúsculas")
RadStringGadget(#StrUpper, 130, 124, 300, 30, "", #PB_String_UpperCase)
RadSetGadgetPlaceholder(#StrUpper, "se convierte a mayúsculas")

Row(#LblRead, #StrRead, 162, "Solo lectura:", "Solo lectura")
RadStringGadget(#StrRead, 130, 162, 300, 30, "Este texto se puede seleccionar y copiar, pero no cambiar. Es largo para probar el desplazamiento.", #PB_String_ReadOnly)

Row(#LblBorder, #StrBorder, 200, "Sin borde:", "Sin borde")
RadStringGadget(#StrBorder, 130, 200, 300, 30, "Campo sin borde", #PB_String_BorderLess)

Row(#LblDisabled, #StrDisabled, 238, "Deshabilitado:", "Deshabilitado")
RadStringGadget(#StrDisabled, 130, 238, 300, 30, "No se puede usar")
RadDisableGadget(#StrDisabled, #True)

Row(#LblSpin, #SpinNum, 276, "Spin (-10..100):", "Spin")
RadSpinGadget(#SpinNum, 130, 276, 120, 30, -10, 100, #PB_Spin_Numeric)
RadSetGadgetState(#SpinNum, 25)

RadTextGadget(#LblNative, 10, 320, 120, 22, "Nativo:")
StringGadget(#StrNative, 130, 314, 300, 30, "StringGadget estándar para comparar")

RadTextGadget(#TxtEcho, 10, 354, 420, 22, "")
RadButtonGadget(#BtnTheme, 440, 10, 110, 32, "Cambiar tema", #PB_Button_Default)

ListViewGadget(#Log, 10, 384, 540, 206)
AddLog("Escala del escritorio: " + StrD(DesktopResolutionX(), 2))

Define Event, Gadget, Type, Name$

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Gadget = EventGadget()
      Type   = RadEventType()
      If Gadget = #Log Or Gadget = #StrNative Or Type = #RadEventType_Ignored : Continue : EndIf

      If Gadget = #BtnTheme
        If RadGetGlobalTheme() = "Light" : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
        RadApplyThemeToWindow(#Win)
        Continue
      EndIf

      Name$ = "Gadget " + Str(Gadget)
      If FindMapElement(Names(), Str(Gadget)) : Name$ = Names() : EndIf
      If Gadget = #SpinNum
        AddLog(Name$ + ": " + TypeName(Type) + "  estado = " + Str(RadGetGadgetState(#SpinNum)) + "  texto = '" + RadGetGadgetText(#SpinNum) + "'")
      Else
        AddLog(Name$ + ": " + TypeName(Type))
      EndIf

      If Gadget = #StrName And Type = #PB_EventType_Change
        RadSetGadgetText(#TxtEcho, "Hola, " + RadGetGadgetText(#StrName))
      EndIf

    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver
; IDE Options = PureBasic 6.50 beta 4 - C Backend (MacOS X - arm64)
; Folding = -
; Optimizer
; EnableXP
; DPIAware
; Compiler = PureBasic 6.50 beta 4 - C Backend (MacOS X - arm64)