;==============================================================================
; Radget - Prueba de nitidez del texto
;------------------------------------------------------------------------------
; Dibuja la misma frase de varias formas para comparar con un TextGadget y un
; StringGadget nativos. Compilar con "Enable DPI aware executable".
;
;  1. Vectorial, 13 px           (lo que usa Radget ahora)
;  2. Vectorial, tamaño propio de la fuente del sistema (VectorFont sin tamaño)
;  3. Vectorial, tamaño calculado a partir de la fuente del sistema
;  4. 2D (DrawText) con la fuente del sistema
;  5. TextGadget nativo
;  6. StringGadget nativo
;
; Mirar cuál se parece más a 5 y 6 en tamaño y nitidez.
;==============================================================================

EnableExplicit

#Frase$ = "Rafalín - StringGadget estándar para comparar 0123456789"

Enumeration
  #C1
  #C2
  #C3
  #C4
  #T5
  #S6
  #Info
EndEnumeration

Define FontID = GetGadgetFont(#PB_Default)
Define Img, Size2D.d, Scale.d, Info$, PxH

OpenWindow(0, 0, 0, 640, 400, "Prueba de nitidez", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)

Scale = DesktopResolutionX()

; Altura del texto 2D con la fuente del sistema (en píxeles físicos)
Img = CreateImage(#PB_Any, 16, 16)
If StartDrawing(ImageOutput(Img))
  DrawingFont(FontID)
  PxH = TextHeight("Ag")
  StopDrawing()
EndIf
FreeImage(Img)
; Aproximación: la altura de línea suele ser ~1.2 veces el tamaño de la fuente
Size2D = PxH / Scale / 1.2

Procedure VectorRow(Canvas, FontID, Size.d, Title$)
  Protected s.d
  If StartVectorDrawing(CanvasVectorOutput(Canvas))
    s = VectorOutputWidth() / GadgetWidth(Canvas)
    VectorSourceColor(RGBA(255, 255, 255, 255))
    AddPathBox(0, 0, VectorOutputWidth(), VectorOutputHeight())
    FillPath()
    ScaleCoordinates(s, s)
    If Size > 0
      VectorFont(FontID, Size)
    Else
      VectorFont(FontID)
    EndIf
    VectorSourceColor(RGBA(0, 0, 0, 255))
    MovePathCursor(6, 4)
    DrawVectorText(Title$ + #Frase$)
    StopVectorDrawing()
  EndIf
EndProcedure

CanvasGadget(#C1, 10, 10, 620, 30)
CanvasGadget(#C2, 10, 50, 620, 30)
CanvasGadget(#C3, 10, 90, 620, 30)
CanvasGadget(#C4, 10, 130, 620, 30)
TextGadget(#T5, 16, 174, 610, 24, "5. " + #Frase$)
StringGadget(#S6, 10, 206, 620, 30, "6. " + #Frase$)
EditorGadget(#Info, 10, 250, 620, 140, #PB_Editor_ReadOnly)

VectorRow(#C1, FontID, 13, "1. ")
VectorRow(#C2, FontID, 0, "2. ")
VectorRow(#C3, FontID, Size2D, "3. ")

If StartDrawing(CanvasOutput(#C4))
  Box(0, 0, OutputWidth(), OutputHeight(), RGB(255, 255, 255))
  DrawingFont(FontID)
  DrawingMode(#PB_2DDrawing_Transparent)
  DrawText(Round(6 * Scale, #PB_Round_Nearest), Round(4 * Scale, #PB_Round_Nearest), "4. " + #Frase$, RGB(0, 0, 0))
  StopDrawing()
EndIf

Info$ = "Escala del escritorio: " + StrD(Scale, 2) + #LF$
Info$ = Info$ + "Altura de línea 2D de la fuente del sistema: " + Str(PxH) + " px físicos" + #LF$
Info$ = Info$ + "Tamaño estimado para la fila 3: " + StrD(Size2D, 2) + " px lógicos" + #LF$
Info$ = Info$ + #LF$ + "¿Qué fila (1-4) se parece más a la 5 y la 6?"
SetGadgetText(#Info, Info$)

Repeat
Until WaitWindowEvent() = #PB_Event_CloseWindow

; IDE Options = PureBasic 6.50 (Windows - x64)
; Folding = -
; EnableXP
; DPIAware