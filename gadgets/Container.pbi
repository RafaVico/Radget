;==============================================================================
; Radget - RadContainerGadget
;------------------------------------------------------------------------------
; RadContainerGadget(#Gadget, x, y, Ancho, Alto [, Flags])
;   Como el estándar: después se crean los gadgets de dentro y se termina con
;   RadCloseGadgetList() (CloseGadgetList() con las macros). Las coordenadas de dentro son relativas al contenedor.
;   #PB_Container_BorderLess (por defecto), #PB_Container_Flat,
;   #PB_Container_Single, #PB_Container_Raised: borde de 1 px
;   #PB_Container_Double: borde de 2 px
; Los gadgets Radget de dentro heredan su tema (RadSetGadgetTheme) y se
; deshabilitan / ocultan con él.
; #RadGadget_BorderLess: sin línea de borde aunque tenga estilo ("Card"...):
;   conserva su fondo (#RadColor_Surface) y las esquinas redondeadas.
;   (#PB_Container_BorderLess vale 0 en PureBasic, así que no sirve para esto.)
; SetGadgetColor: BackColor = fondo. Con borde o estilo ("Card"...) el fondo es
; #RadColor_Surface; sin ellos es transparente (el de lo que tiene detrás).
; No manda eventos.
;==============================================================================

Structure RadContainer Extends RadGadget
  Reserved.i
EndStructure

Procedure ContainerDraw(*g.RadContainer, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g), bw.d = 0, Border
  If ShapePass() = #False : ProcedureReturn : EndIf
  If *g\Flags & #PB_Container_Double
    bw = 2
  ElseIf *g\Flags & (#PB_Container_Flat | #PB_Container_Single | #PB_Container_Raised)
    bw = 1
  ElseIf *g\Style$ <> ""
    bw = *t\Value[#RadValue_BorderWidth]     ; con estilo (p. ej. "Card"): borde del tema
  EndIf
  If *g\Flags & #RadGadget_BorderLess : bw = 0 : EndIf
  If *g\Disabled : Border = *t\Color[#RadColor_BorderDisabled] : Else : Border = *t\Color[#RadColor_Border] : EndIf
  If bw > 0 Or *g\Style$ <> "" Or ((*g\Flags & #RadGadget_BorderLess) And (*g\Flags & (#PB_Container_Flat | #PB_Container_Single | #PB_Container_Raised | #PB_Container_Double)))
    ; caja: fuera, el fondo de lo que tiene detrás; dentro, el suyo
    DrawBackground(ParentBack(*g), Width, Height)
    DrawRoundBox(0, 0, Width, Height, *t\Value[#RadValue_Radius], ContentBack(*g), Border, bw)
  Else
    DrawBackground(ContentBack(*g), Width, Height)
  EndIf
EndProcedure

Procedure.i RadContainerGadget(Gadget, x, y, Width, Height, Flags = 0)
  Protected *g.RadContainer = AllocateStructure(RadContainer)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type   = #RadType_Container
  *g\Flags  = Flags
  *g\Draw   = @ContainerDraw()
  *g\ShapesOnly = #True              ; sin texto: una sola pasada
  *g\Filter = @NoEventFilter()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height, #PB_Canvas_Container, #False)
EndProcedure
