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
; Pendiente: estado indeterminado animado (cuando haya animaciones).
;==============================================================================

Structure RadProgressBar Extends RadGadget
  Minimum.i
  Maximum.i
EndStructure

Procedure ProgressBarDraw(*g.RadProgressBar, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected bw.d = *t\Value[#RadValue_BorderWidth], r.d = *t\Value[#RadValue_Radius]
  Protected Track, Bar, Border, f.d, v.d, Inset.d, iw.d, ih.d, Range
  
  If ShapePass() = #False : ProcedureReturn : EndIf   ; sin texto

  DrawBackground(*t\Color[#RadColor_WindowBack], Width, Height)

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

  Range = *g\Maximum - *g\Minimum
  If Range > 0
    v = *g\State - *g\Minimum
    f = ClampD(v / Range, 0, 1)
  EndIf
  If f <= 0 : ProcedureReturn : EndIf

  Inset = bw + 1
  iw = Width - 2 * Inset
  ih = Height - 2 * Inset
  r  = MaxD(r - Inset, 0)
  VectorSourceColor(Bar)
  If *g\Flags & #PB_ProgressBar_Vertical
    PathRoundBox(Inset, Inset + ih * (1 - f), iw, ih * f, r)
  Else
    PathRoundBox(Inset, Inset, iw * f, ih, r)
  EndIf
  FillPath()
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
  *g\SetAttribute = @ProgressBarSetAttribute()
  *g\GetAttribute = @ProgressBarGetAttribute()
  *g\Filter       = @NoEventFilter()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height, 0, #False)
EndProcedure
