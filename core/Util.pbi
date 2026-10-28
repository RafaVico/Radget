;==============================================================================
; Radget - Utilidades generales (privado, incluido dentro del módulo)
;==============================================================================

Procedure.d MinD(a.d, b.d)
  If a < b : ProcedureReturn a : EndIf
  ProcedureReturn b
EndProcedure

Procedure.d MaxD(a.d, b.d)
  If a > b : ProcedureReturn a : EndIf
  ProcedureReturn b
EndProcedure

Procedure.d ClampD(Value.d, Low.d, High.d)
  If Value < Low  : ProcedureReturn Low  : EndIf
  If Value > High : ProcedureReturn High : EndIf
  ProcedureReturn Value
EndProcedure

Procedure.i MinI(a, b)
  If a < b : ProcedureReturn a : EndIf
  ProcedureReturn b
EndProcedure

Procedure.i MaxI(a, b)
  If a > b : ProcedureReturn a : EndIf
  ProcedureReturn b
EndProcedure

Procedure.i ClampI(Value, Low, High)
  If Value < Low  : ProcedureReturn Low  : EndIf
  If Value > High : ProcedureReturn High : EndIf
  ProcedureReturn Value
EndProcedure

; Convierte un color RGB (como el de SetGadgetColor) a RGBA opaco.
; Si ya trae canal alfa se respeta.
Procedure.i ToRGBA(Color)
  If Alpha(Color) = 0
    ProcedureReturn RGBA(Red(Color), Green(Color), Blue(Color), 255)
  EndIf
  ProcedureReturn Color
EndProcedure
