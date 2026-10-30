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
; Radget usa -1 como "sin color" (como #PB_Default). En 64 bits ningún color vale
; -1, pero en 32 bits el blanco opaco RGBA(255, 255, 255, 255) es justo -1. Todos
; los colores que Radget guarda o calcula pasan por aquí: ese blanco se guarda con
; alfa 254 (a la vista es igual; rojo, verde y azul siguen a 255).
CompilerIf #PB_Compiler_Processor = #PB_Processor_x86
  #RadWhite32 = -16777217       ; $FEFFFFFF = RGBA(255, 255, 255, 254)
CompilerEndIf

Procedure.i SafeColor(Color)
  CompilerIf #PB_Compiler_Processor = #PB_Processor_x86
    If Color = -1 : ProcedureReturn #RadWhite32 : EndIf
  CompilerEndIf
  ProcedureReturn Color
EndProcedure

Procedure.i ToRGBA(Color)
  If Alpha(Color) = 0
    ProcedureReturn SafeColor(RGBA(Red(Color), Green(Color), Blue(Color), 255))
  EndIf
  ProcedureReturn SafeColor(Color)
EndProcedure
