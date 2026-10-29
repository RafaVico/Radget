;==============================================================================
; Radget - RadProgressBarGadget
;------------------------------------------------------------------------------
; RadProgressBarGadget(#Gadget, x, y, Ancho, Alto, Mínimo, Máximo [, Flags])
;   #PB_ProgressBar_Smooth    (se acepta; la barra siempre es continua)
;   #PB_ProgressBar_Vertical  barra vertical (se llena de abajo arriba)
; Estado: valor actual (Get/SetGadgetState)
; Atributos: #PB_ProgressBar_Minimum, #PB_ProgressBar_Maximum
; No recibe foco ni manda eventos.
; SetGadgetColor: FrontColor = barra, BackColor = fondo de la pista
; SetGadgetState(#Gadget, #PB_ProgressBar_Unknown): estado indeterminado (un
;   tramo de barra recorre la pista continuamente, como el estándar).
; Los cambios de valor se animan (ver RadSetAnimations).
;==============================================================================

Structure RadProgressBar Extends RadGadget
  Minimum.i
  Maximum.i
EndStructure

Procedure ProgressBarDraw(*g.RadProgressBar, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected bw.d = *t\Value[#RadValue_BorderWidth], r.d = *t\Value[#RadValue_Radius]
  Protected Track, Bar, Border, f.d, p.d, seg.d, Inset.d, iw.d, ih.d
  
  If ShapePass() = #False : ProcedureReturn : EndIf   ; sin texto

  DrawBackground(ParentBack(*g), Width, Height)

  If *g\Disabled
    Track  = *t\Color[#RadColor_ControlDisabled]
    Border = *t\Color[#RadColor_BorderDisabled]
    Bar    = *t\Color[#RadColor_BorderDisabled]
  Else
    Track  = *t\Color[#RadColor_Track]
    Border = *t\Color[#RadColor_Border]
    Bar    = *t\Color[#RadColor_Accent]
    If *g\BackColor  <> -1 : Track = *g\BackColor  : EndIf
    If *g\FrontColor <> -1 : Bar   = *g\FrontColor : EndIf
  EndIf
  DrawRoundBox(0, 0, Width, Height, r, Track, Border, bw)

  Inset = bw + 1
  iw = Width - 2 * Inset
  ih = Height - 2 * Inset
  r  = MaxD(r - Inset, 0)
  VectorSourceColor(Bar)

  If *g\State = #PB_ProgressBar_Unknown
    ; indeterminado: un tramo del 30 % que entra por un extremo y sale por el otro
    p = *g\AnimPhase / 1.6
    p = p - Int(p)
    p = p * p * (3 - 2 * p)
    SaveVectorState()
    AddPathBox(Inset, Inset, iw, ih)
    ClipPath()
    If *g\Flags & #PB_ProgressBar_Vertical
      seg = ih * 0.3
      PathRoundBox(Inset, Inset + ih - (ih + seg) * p, iw, seg, r)
    Else
      seg = iw * 0.3
      PathRoundBox(Inset - seg + (iw + seg) * p, Inset, seg, ih, r)
    EndIf
    FillPath()
    RestoreVectorState()
    ProcedureReturn
  EndIf

  f = AnimGet(*g, #Anim_Value)
  If f <= 0.001 : ProcedureReturn : EndIf
  If *g\Flags & #PB_ProgressBar_Vertical
    PathRoundBox(Inset, Inset + ih * (1 - f), iw, ih * f, r)
  Else
    PathRoundBox(Inset, Inset, iw * f, ih, r)
  EndIf
  FillPath()
EndProcedure

; Fracción de la barra (objetivo de la animación)
Procedure.d ProgressBarFraction(*g.RadProgressBar)
  Protected Range.d = *g\Maximum - *g\Minimum, v.d = *g\State - *g\Minimum
  If Range <= 0 Or *g\State = #PB_ProgressBar_Unknown : ProcedureReturn 0 : EndIf
  ProcedureReturn ClampD(v / Range, 0, 1)
EndProcedure

Procedure ProgressBarSetState(*g.RadProgressBar, State)
  *g\State = State
  *g\AnimContinuous = Bool(State = #PB_ProgressBar_Unknown)
  If *g\AnimContinuous = #False : *g\AnimPhase = 0 : EndIf
EndProcedure

Procedure ProgressBarSetAttribute(*g.RadProgressBar, Attribute, Value)
  Select Attribute
    Case #PB_ProgressBar_Minimum : *g\Minimum = Value
    Case #PB_ProgressBar_Maximum : *g\Maximum = Value
  EndSelect
EndProcedure

Procedure.i ProgressBarGetAttribute(*g.RadProgressBar, Attribute)
  Select Attribute
    Case #PB_ProgressBar_Minimum : ProcedureReturn *g\Minimum
    Case #PB_ProgressBar_Maximum : ProcedureReturn *g\Maximum
  EndSelect
  ProcedureReturn 0
EndProcedure

Procedure.i RadProgressBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags = 0)
  Protected *g.RadProgressBar = AllocateStructure(RadProgressBar)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type         = #RadType_ProgressBar
  *g\Flags        = Flags
  *g\Minimum      = Minimum
  *g\Maximum      = Maximum
  *g\State        = Minimum
  *g\Draw         = @ProgressBarDraw()
  *g\ShapesOnly = #True              ; sin texto: una sola pasada
  *g\SetAttribute = @ProgressBarSetAttribute()
  *g\GetAttribute = @ProgressBarGetAttribute()
  *g\Filter       = @NoEventFilter()
  *g\SetState     = @ProgressBarSetState()
  *g\AnimValue    = @ProgressBarFraction()
  *g\Animated     = #True
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height, 0, #False)
EndProcedure
