;==============================================================================
; Radget - Soporte DPI (privado)
;------------------------------------------------------------------------------
; Criterio:
;  - La API pública trabaja en unidades lógicas, igual que los gadgets estándar.
;  - Al dibujar se calcula la relación píxeles físicos / unidades lógicas a partir
;    del tamaño real de la salida del canvas, y se aplica con ScaleCoordinates().
;    Así todo el código de dibujo usa unidades lógicas y queda nítido.
;  - Las coordenadas del ratón del canvas vienen en píxeles físicos y se dividen
;    por esa misma escala (comprobado en Linux y en macOS con Retina).
;  - Las coordenadas de pantalla (DesktopMouseX/Y, DesktopX/Y/Width/Height) vienen
;    en píxeles en Windows y Linux, pero en macOS ya vienen en puntos (unidades
;    lógicas): pasar siempre por DesktopToLogical(). Las de ventanas y gadgets
;    (WindowX, GadgetX con #PB_Gadget_ScreenCoordinate...) son lógicas en todas.
;==============================================================================

; Escala del escritorio (1.0 si el ejecutable no es DPI aware)
Procedure.d DpiScale()
  Protected Scale.d = DesktopResolutionX()
  If Scale <= 0 : Scale = 1.0 : EndIf
  ProcedureReturn Scale
EndProcedure

; Coordenada o tamaño de pantalla (DesktopMouseX/Y, DesktopX/Y/Width/Height) en
; unidades lógicas. En macOS ya vienen en puntos (comprobado el 13/11/2026: con
; Retina, DesktopMouseX = WindowX + WindowMouseX y DesktopResolutionX = 2).
Procedure.d DesktopToLogical(Value.d)
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    ProcedureReturn Value
  CompilerElse
    ProcedureReturn Value / DpiScale()
  CompilerEndIf
EndProcedure

; Píxeles físicos -> unidades lógicas
Procedure.d ToLogical(Physical.d, Scale.d)
  If Scale <= 0 : ProcedureReturn Physical : EndIf
  ProcedureReturn Physical / Scale
EndProcedure
