;==============================================================================
; Radget - RadSplitterGadget
;------------------------------------------------------------------------------
; RadSplitterGadget(#Gadget, x, y, Ancho, Alto, #Gadget1, #Gadget2 [, Flags])
;   #PB_Splitter_Vertical     separador vertical (gadgets a izquierda y derecha)
;   #PB_Splitter_Separator    (se acepta; el separador siempre muestra un asa)
;   #PB_Splitter_FirstFixed   al redimensionar, el primero conserva su tamaño
;   #PB_Splitter_SecondFixed  al redimensionar, el segundo conserva su tamaño
;   (sin Fixed se mantiene la proporción)
; Los dos gadgets (estándar o Radget) deben estar en la misma lista de gadgets
; que el splitter; Radget los coloca a los lados del separador.
; Estado (Get/SetGadgetState): posición del separador = tamaño del primer gadget.
; Atributos: #PB_Splitter_FirstMinimumSize, #PB_Splitter_SecondMinimumSize,
;   #PB_Splitter_FirstGadget, #PB_Splitter_SecondGadget
; Eventos: #PB_EventType_Change al mover el separador.
; El gadget es el separador: mover/ocultar el splitter con las funciones Rad*
; (RadResizeGadget recoloca los dos gadgets).
;==============================================================================

Structure RadSplitter Extends RadGadget
  G1.i
  G2.i
  Pos.i
  Min1.i
  Min2.i
  SX.i
  SY.i
  SW.i
  SH.i
  DragOffset.d
  ShownHidden.i       ; último estado oculto aplicado a los dos gadgets
EndStructure

#SplitterBar = 7

Procedure.i SplitterVertical(*g.RadSplitter)
  ProcedureReturn Bool(*g\Flags & #PB_Splitter_Vertical)
EndProcedure

Procedure.i SplitterLength(*g.RadSplitter)
  If SplitterVertical(*g) : ProcedureReturn *g\SW : EndIf
  ProcedureReturn *g\SH
EndProcedure

Procedure SplitterClamp(*g.RadSplitter)
  Protected L = SplitterLength(*g)
  *g\Pos = ClampI(*g\Pos, MinI(*g\Min1, L - #SplitterBar), MaxI(L - #SplitterBar - *g\Min2, 0))
  *g\Pos = ClampI(*g\Pos, 0, MaxI(L - #SplitterBar, 0))
EndProcedure

; Coloca un gadget (Radget o estándar)
Procedure SplitterPlace(Gadget, x, y, w, h)
  If IsGadget(Gadget) = 0 : ProcedureReturn : EndIf
  w = MaxI(w, 0) : h = MaxI(h, 0)
  If GetRad(Gadget)
    RadResizeGadget(Gadget, x, y, w, h)
  Else
    ResizeGadget(Gadget, x, y, w, h)
  EndIf
EndProcedure

Procedure SplitterHide(Gadget, State)
  If IsGadget(Gadget) = 0 : ProcedureReturn : EndIf
  If GetRad(Gadget) : RadHideGadget(Gadget, State) : Else : HideGadget(Gadget, State) : EndIf
EndProcedure

Procedure SplitterLayout(*g.RadSplitter)
  SplitterClamp(*g)
  If *g\ShownHidden <> *g\Hidden            ; ocultar el splitter oculta sus dos gadgets
    *g\ShownHidden = *g\Hidden
    SplitterHide(*g\G1, *g\Hidden)
    SplitterHide(*g\G2, *g\Hidden)
  EndIf
  If SplitterVertical(*g)
    PlaceGadget(*g\Gadget, *g\SX + *g\Pos, *g\SY, #SplitterBar, *g\SH)
    SplitterPlace(*g\G1, *g\SX, *g\SY, *g\Pos, *g\SH)
    SplitterPlace(*g\G2, *g\SX + *g\Pos + #SplitterBar, *g\SY, *g\SW - *g\Pos - #SplitterBar, *g\SH)
  Else
    PlaceGadget(*g\Gadget, *g\SX, *g\SY + *g\Pos, *g\SW, #SplitterBar)
    SplitterPlace(*g\G1, *g\SX, *g\SY, *g\SW, *g\Pos)
    SplitterPlace(*g\G2, *g\SX, *g\SY + *g\Pos + #SplitterBar, *g\SW, *g\SH - *g\Pos - #SplitterBar)
  EndIf
EndProcedure

Procedure SplitterDraw(*g.RadSplitter, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g), i, cx.d, cy.d, Color
  If ShapePass() = #False : ProcedureReturn : EndIf
  DrawBackground(ParentBack(*g), Width, Height)
  If *g\Pressed
    Color = *t\Color[#RadColor_Accent]
  ElseIf *g\Hover
    Color = *t\Color[#RadColor_BorderHover]
  Else
    Color = *t\Color[#RadColor_Border]
  EndIf
  If *g\Disabled : Color = *t\Color[#RadColor_BorderDisabled] : EndIf
  ; asa: tres puntos en el centro
  cx = Width / 2 : cy = Height / 2
  For i = -1 To 1
    If SplitterVertical(*g)
      AddPathCircle(cx, cy + i * 5, 1.4)
    Else
      AddPathCircle(cx + i * 5, cy, 1.4)
    EndIf
  Next
  VectorSourceColor(Color)
  FillPath()
EndProcedure

Procedure.i SplitterFilter(*g.RadSplitter, Type)
  If IsRadPosted() And Type = #PB_EventType_Change : ProcedureReturn Type : EndIf
  ProcedureReturn #RadEventType_Ignored
EndProcedure

Procedure SplitterEvent(*g.RadSplitter, Type)
  Protected p.d, Old
  Select Type
    Case #PB_EventType_MouseEnter
      *g\Hover = #True : Redraw(*g)
    Case #PB_EventType_MouseLeave
      *g\Hover = #False : Redraw(*g)
    Case #PB_EventType_LeftButtonDown
      *g\Pressed = #True
      If SplitterVertical(*g) : *g\DragOffset = CanvasMouseX(*g) : Else : *g\DragOffset = CanvasMouseY(*g) : EndIf
      Redraw(*g)
    Case #PB_EventType_MouseMove
      If *g\Pressed
        ; posición del ratón dentro del splitter = posición del separador + ratón en el separador
        If SplitterVertical(*g) : p = *g\Pos + CanvasMouseX(*g) : Else : p = *g\Pos + CanvasMouseY(*g) : EndIf
        Old = *g\Pos
        *g\Pos = Round(p - *g\DragOffset, #PB_Round_Nearest)
        SplitterClamp(*g)
        If *g\Pos <> Old
          Redraw(*g)
          PostGadgetEvent(*g, #PB_EventType_Change)
        EndIf
      EndIf
    Case #PB_EventType_LeftButtonUp
      *g\Pressed = #False : Redraw(*g)
  EndSelect
EndProcedure

; Posición y tamaño lógicos (para los anclajes)
Procedure SplitterGetRect(*g.RadSplitter, *r.RadRect)
  *r\x = *g\SX : *r\y = *g\SY : *r\w = *g\SW : *r\h = *g\SH
EndProcedure

Procedure SplitterResize(*g.RadSplitter, x, y, Width, Height)
  Protected OldL = SplitterLength(*g), NewL
  If x      <> #PB_Ignore : *g\SX = x      : EndIf
  If y      <> #PB_Ignore : *g\SY = y      : EndIf
  If Width  <> #PB_Ignore : *g\SW = Width  : EndIf
  If Height <> #PB_Ignore : *g\SH = Height : EndIf
  NewL = SplitterLength(*g)
  If NewL <> OldL And OldL > #SplitterBar
    If *g\Flags & #PB_Splitter_SecondFixed
      *g\Pos = *g\Pos + (NewL - OldL)
    ElseIf (*g\Flags & #PB_Splitter_FirstFixed) = 0
      *g\Pos = Round(*g\Pos * (NewL - #SplitterBar) / (OldL - #SplitterBar), #PB_Round_Nearest)
    EndIf
  EndIf
EndProcedure

Procedure SplitterSetState(*g.RadSplitter, State)
  *g\Pos = State
EndProcedure

Procedure.i SplitterGetState(*g.RadSplitter)
  ProcedureReturn *g\Pos
EndProcedure

Procedure SplitterSetAttribute(*g.RadSplitter, Attribute, Value)
  Select Attribute
    Case #PB_Splitter_FirstMinimumSize  : *g\Min1 = MaxI(Value, 0)
    Case #PB_Splitter_SecondMinimumSize : *g\Min2 = MaxI(Value, 0)
    Case #PB_Splitter_FirstGadget       : *g\G1   = Value : WinRaiseWithParts(Value)
    Case #PB_Splitter_SecondGadget      : *g\G2   = Value : WinRaiseWithParts(Value)
  EndSelect
EndProcedure

Procedure.i SplitterGetAttribute(*g.RadSplitter, Attribute)
  Select Attribute
    Case #PB_Splitter_FirstMinimumSize  : ProcedureReturn *g\Min1
    Case #PB_Splitter_SecondMinimumSize : ProcedureReturn *g\Min2
    Case #PB_Splitter_FirstGadget       : ProcedureReturn *g\G1
    Case #PB_Splitter_SecondGadget      : ProcedureReturn *g\G2
  EndSelect
  ProcedureReturn 0
EndProcedure

Procedure.i RadSplitterGadget(Gadget, x, y, Width, Height, Gadget1, Gadget2, Flags = 0)
  Protected *g.RadSplitter = AllocateStructure(RadSplitter), Result
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type = #RadType_Splitter
  *g\Flags = Flags
  *g\G1 = Gadget1 : *g\G2 = Gadget2
  *g\SX = x : *g\SY = y : *g\SW = Width : *g\SH = Height
  *g\Pos = (SplitterLength(*g) - #SplitterBar) / 2
  *g\Draw         = @SplitterDraw()
  *g\ShapesOnly = #True              ; sin texto: una sola pasada
  *g\OnEvent      = @SplitterEvent()
  *g\Layout       = @SplitterLayout()
  *g\Resize       = @SplitterResize()
  *g\GetRect      = @SplitterGetRect()
  *g\Filter       = @SplitterFilter()
  *g\SetState     = @SplitterSetState()
  *g\GetState     = @SplitterGetState()
  *g\SetAttribute = @SplitterSetAttribute()
  *g\GetAttribute = @SplitterGetAttribute()
  Result = CreateRad(*g, Gadget, x, y, Width, #SplitterBar, 0, #False)
  If Result
    ; Windows: con escalas fraccionarias los lados pueden pisar un píxel del
    ; separador; delante de él, su borde no queda tapado
    WinRaiseWithParts(Gadget1)
    WinRaiseWithParts(Gadget2)
    If SplitterVertical(*g)
      SetRadCursor(*g, #PB_Cursor_LeftRight)
    Else
      SetRadCursor(*g, #PB_Cursor_UpDown)
    EndIf
    Redraw(*g)
  EndIf
  ProcedureReturn Result
EndProcedure
