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
; SetGadgetColor: BackColor = fondo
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
  EndIf
  If *g\Disabled : Border = *t\Color[#RadColor_BorderDisabled] : Else : Border = *t\Color[#RadColor_Border] : EndIf
  If bw > 0
    DrawBackground(*t\Color[#RadColor_WindowBack], Width, Height)
    DrawRoundBox(0, 0, Width, Height, *t\Value[#RadValue_Radius], GadgetBackColor(*g, *t), Border, bw)
  Else
    DrawBackground(GadgetBackColor(*g, *t), Width, Height)
  EndIf
EndProcedure

Procedure.i RadContainerGadget(Gadget, x, y, Width, Height, Flags = 0)
  Protected *g.RadContainer = AllocateStructure(RadContainer)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type   = #RadType_Container
  *g\Flags  = Flags
  *g\Draw   = @ContainerDraw()
  *g\Filter = @NoEventFilter()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height, #PB_Canvas_Container, #False)
EndProcedure
