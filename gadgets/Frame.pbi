;==============================================================================
; Radget - RadFrameGadget
;------------------------------------------------------------------------------
; RadFrameGadget(#Gadget, x, y, Ancho, Alto, Texto$ [, Flags])
;   Marco decorativo con título, como el estándar (no es contenedor).
;   Flags: #PB_Frame_Single, #PB_Frame_Double, #PB_Frame_Flat (se aceptan;
;   el aspecto lo da el tema).
;
; Para no tapar los gadgets que hay dentro, el marco se compone de 4 canvas
; (banda superior con el título, laterales y banda inferior). El número de
; gadget corresponde a la banda superior, así que:
;   - Para moverlo, ocultarlo, etc. usar las funciones Rad* (o las macros).
;   - GadgetHeight(#Frame) devuelve la altura de la banda superior.
; No recibe foco ni manda eventos.
;==============================================================================

Structure RadFrame Extends RadGadget
  FX.i                          ; geometría completa del marco
  FY.i
  FW.i
  FH.i
EndStructure

Structure RadFramePart Extends RadGadget
  OffX.d                        ; posición de la parte dentro del marco
  OffY.d
EndStructure

; Medidas del marco a partir del tema
Procedure FrameMetrics(*f.RadFrame, *t.RadTheme, *TitleH.Double, *LineY.Double, *Top.Integer, *Bottom.Integer, *Side.Integer)
  Protected bw.d = MaxD(*t\Value[#RadValue_BorderWidth], 1), r.d = *t\Value[#RadValue_Radius]
  If *f\Text$ <> ""
    *TitleH\d = Round(GadgetLineHeight(*f, *t) + 2, #PB_Round_Up)
  Else
    *TitleH\d = 0
  EndIf
  *LineY\d  = *TitleH\d / 2 - bw / 2
  If *LineY\d < 0 : *LineY\d = 0 : EndIf
  *Top\i    = Round(MaxD(*TitleH\d, *LineY\d + MaxD(r, bw) + bw), #PB_Round_Up)
  *Bottom\i = Round(MaxD(r, bw) + bw, #PB_Round_Up)
  *Side\i   = Round(bw, #PB_Round_Up) + 1
EndProcedure

; Dibuja el marco completo; cada canvas ve solo su trozo
Procedure FrameDrawShape(*f.RadFrame)
  Protected *t.RadTheme = ThemeOf(*f)
  Protected TitleH.d, LineY.d, Top, Bottom, Side
  Protected bw.d = MaxD(*t\Value[#RadValue_BorderWidth], 1), r.d = *t\Value[#RadValue_Radius]
  Protected W.d = *f\FW, H.d = *f\FH, tx.d, tw.d, Border, Back

  FrameMetrics(*f, *t, @TitleH, @LineY, @Top, @Bottom, @Side)
  Back = GadgetBackColor(*f, *t)
  If *f\Disabled
    Border = *t\Color[#RadColor_BorderDisabled]
  Else
    Border = *t\Color[#RadColor_Border]
  EndIf

  DrawBackground(Back, W, H)
  If ShapePass()
    PathRoundBox(bw / 2, LineY + bw / 2, W - bw, H - LineY - bw, MaxD(r - bw / 2, 0))
    VectorSourceColor(Border)
    StrokePath(bw)
  EndIf

  If *f\Text$ <> ""
    ApplyFont(*f, *t)
    tx = MaxD(r, 4) + 6
    tw = TextW(FitText(*f\Text$, W - 2 * tx))
    If ShapePass()
      VectorSourceColor(Back)
      AddPathBox(tx - 4, 0, tw + 8, TitleH)
      FillPath()
    EndIf
    DrawTextBox(*f\Text$, tx, 0, W - 2 * tx, TitleH, #RadAlign_Left, GadgetTextColor(*f, *t))
  EndIf
EndProcedure

Procedure FrameDraw(*f.RadFrame, Width.d, Height.d)
  FrameDrawShape(*f)
EndProcedure

Procedure FramePartDraw(*p.RadFramePart, Width.d, Height.d)
  If ShapePass()
    TranslateCoordinates(0 - *p\OffX, 0 - *p\OffY)
  EndIf
  DrawOffX = *p\OffX
  DrawOffY = *p\OffY
  FrameDrawShape(*p\Owner)
EndProcedure

; Coloca la banda superior (el propio gadget) y las partes
Procedure FrameLayout(*f.RadFrame)
  Protected *t.RadTheme = ThemeOf(*f)
  Protected TitleH.d, LineY.d, Top, Bottom, Side, SideH, i
  Protected *p.RadFramePart

  FrameMetrics(*f, *t, @TitleH, @LineY, @Top, @Bottom, @Side)
  If Top + Bottom > *f\FH : Bottom = MaxD(*f\FH - Top, 1) : EndIf
  SideH = *f\FH - Top - Bottom

  PlaceGadget(*f\Gadget, *f\FX, *f\FY, *f\FW, Top)

  *p = *f\NextPart
  i = 0
  While *p
    Select i
      Case 0  ; izquierda
        *p\OffX = 0 : *p\OffY = Top
        PlaceGadget(*p\Gadget, *f\FX, *f\FY + Top, Side, SideH)
      Case 1  ; derecha
        *p\OffX = *f\FW - Side : *p\OffY = Top
        PlaceGadget(*p\Gadget, *f\FX + *f\FW - Side, *f\FY + Top, Side, SideH)
      Case 2  ; abajo
        *p\OffX = 0 : *p\OffY = *f\FH - Bottom
        PlaceGadget(*p\Gadget, *f\FX, *f\FY + *f\FH - Bottom, *f\FW, Bottom)
    EndSelect
    i + 1
    *p = *p\NextPart
  Wend
EndProcedure

; Posición y tamaño lógicos (para los anclajes)
Procedure FrameGetRect(*f.RadFrame, *r.RadRect)
  *r\x = *f\FX : *r\y = *f\FY : *r\w = *f\FW : *r\h = *f\FH
EndProcedure

Procedure FrameResize(*f.RadFrame, x, y, Width, Height)
  If x      <> #PB_Ignore : *f\FX = x      : EndIf
  If y      <> #PB_Ignore : *f\FY = y      : EndIf
  If Width  <> #PB_Ignore : *f\FW = Width  : EndIf
  If Height <> #PB_Ignore : *f\FH = Height : EndIf
EndProcedure

Procedure.i RadFrameGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Protected *f.RadFrame = AllocateStructure(RadFrame), *p.RadFramePart
  Protected Result, i
  If *f = 0 : ProcedureReturn 0 : EndIf
  *f\Type   = #RadType_Frame
  *f\Text$  = Text$
  *f\Flags  = Flags
  *f\FX = x : *f\FY = y : *f\FW = Width : *f\FH = Height
  *f\Draw   = @FrameDraw()
  *f\Layout = @FrameLayout()
  *f\Resize = @FrameResize()
  *f\GetRect = @FrameGetRect()
  *f\Filter = @NoEventFilter()

  Result = CreateRad(*f, Gadget, x, y, Width, 1, 0, #False)
  If Result = 0 : ProcedureReturn 0 : EndIf

  For i = 1 To 3
    *p = AllocateStructure(RadFramePart)
    If *p : CreatePart(*f, *p, @FramePartDraw()) : EndIf
  Next
  Redraw(*f)
  ProcedureReturn Result
EndProcedure
