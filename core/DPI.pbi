;==============================================================================
; Radget - Soporte DPI (privado)
;------------------------------------------------------------------------------
; Criterio:
;  - La API pública trabaja en unidades lógicas, igual que los gadgets estándar.
;  - Al dibujar se calcula la relación píxeles físicos / unidades lógicas a partir
;    del tamaño real de la salida del canvas, y se aplica con ScaleCoordinates().
;    Así todo el código de dibujo usa unidades lógicas y queda nítido.
;  - Las coordenadas del ratón del canvas se asumen en píxeles físicos y se
;    dividen por esa misma escala. (PENDIENTE DE VERIFICAR con escalado > 100 %
;    en las tres plataformas: ver examples/Fase0/Fase0_Test.pb)
;==============================================================================

; Escala del escritorio (1.0 si el ejecutable no es DPI aware)
Procedure.d DpiScale()
  Protected Scale.d = DesktopResolutionX()
  If Scale <= 0 : Scale = 1.0 : EndIf
  ProcedureReturn Scale
EndProcedure

; Píxeles físicos -> unidades lógicas
Procedure.d ToLogical(Physical.d, Scale.d)
  If Scale <= 0 : ProcedureReturn Physical : EndIf
  ProcedureReturn Physical / Scale
EndProcedure
