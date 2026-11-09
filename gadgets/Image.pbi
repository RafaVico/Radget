;==============================================================================
; Radget - RadImageGadget
;------------------------------------------------------------------------------
; RadImageGadget(#Gadget, x, y, Ancho, Alto, ImageID [, Flags])
;   ImageID(#Imagen) como el estándar (o el número de imagen; 0 = sin imagen).
;   #PB_Image_Border   borde alrededor
; La imagen se dibuja a su tamaño, arriba a la izquierda (como el estándar).
; Atributo propio #RadImage_Fit (#True/#False): ajustar la imagen al gadget
;   sin deformarla, centrada (también la amplía).
; Estado: Get/SetGadgetState = ImageID mostrado.
; Eventos: #PB_EventType_LeftClick (soltado dentro), #PB_EventType_LeftDoubleClick,
;   #PB_EventType_RightClick, #PB_EventType_RightDoubleClick
;==============================================================================

Structure RadImage Extends RadGadget
  Img.RadIcon         ; ID y tamaño de la imagen
  Fit.i
EndStructure

Procedure ImageDraw(*g.RadImage, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g), Pad.d = 0, Alpha = 255, w.d, h.d, k.d, bw.d
  If ShapePass() = #False : ProcedureReturn : EndIf
  DrawBackground(GadgetBackColor(*g, *t), Width, Height)
  If *g\Flags & #PB_Image_Border
    bw = MaxD(*t\Value[#RadValue_BorderWidth], 1)
    DrawRoundBox(0, 0, Width, Height, 0, GadgetBackColor(*g, *t), *t\Color[#RadColor_Border], bw)
    Pad = bw + 1
  EndIf
  If *g\Img\ID = 0 : ProcedureReturn : EndIf
  If *g\Disabled : Alpha = 110 : EndIf
  w = *g\Img\W : h = *g\Img\H
  If w <= 0 Or h <= 0 : w = Width - 2 * Pad : h = Height - 2 * Pad : EndIf
  SaveVectorState()
  AddPathBox(Pad, Pad, Width - 2 * Pad, Height - 2 * Pad)
  ClipPath()
  If *g\Fit
    k = MinD((Width - 2 * Pad) / w, (Height - 2 * Pad) / h)
    MovePathCursor(Pad + (Width - 2 * Pad - w * k) / 2, Pad + (Height - 2 * Pad - h * k) / 2)
    DrawVectorImage(*g\Img\ID, Alpha, w * k, h * k)
  Else
    MovePathCursor(Pad, Pad)
    DrawVectorImage(*g\Img\ID, Alpha, w, h)
  EndIf
  RestoreVectorState()
EndProcedure

Procedure.i ImageFilter(*g.RadImage, Type)
  Select Type
    Case #PB_EventType_LeftClick
      If *g\ClickValid : ProcedureReturn Type : EndIf
    Case #PB_EventType_LeftDoubleClick, #PB_EventType_RightClick, #PB_EventType_RightDoubleClick
      ProcedureReturn Type
  EndSelect
  ProcedureReturn #RadEventType_Ignored
EndProcedure

Procedure ImageSetState(*g.RadImage, State)
  If State : IconSet(@*g\Img, State, 0, 0) : Else : IconSet(@*g\Img, #PB_Default, 0, 0) : EndIf
EndProcedure

Procedure.i ImageGetState(*g.RadImage)
  ProcedureReturn *g\Img\ID
EndProcedure

Procedure ImageSetAttribute(*g.RadImage, Attribute, Value)
  If Attribute = #RadImage_Fit : *g\Fit = Bool(Value) : EndIf
EndProcedure

Procedure.i ImageGetAttribute(*g.RadImage, Attribute)
  If Attribute = #RadImage_Fit : ProcedureReturn *g\Fit : EndIf
  ProcedureReturn 0
EndProcedure

Procedure.i RadImageGadget(Gadget, x, y, Width, Height, ImageID, Flags = 0)
  Protected *g.RadImage = AllocateStructure(RadImage)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type         = #RadType_Image
  *g\Flags        = Flags
  *g\Draw         = @ImageDraw()
  *g\ShapesOnly = #True              ; sin texto: una sola pasada
  *g\DoubleAware = #True
  *g\OnEvent      = @ClickableEvent()
  *g\Filter       = @ImageFilter()
  *g\SetState     = @ImageSetState()
  *g\GetState     = @ImageGetState()
  *g\SetAttribute = @ImageSetAttribute()
  *g\GetAttribute = @ImageGetAttribute()
  ImageSetState(*g, ImageID)
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height, 0, #False)
EndProcedure

;--- Información sobre herramientas ----------------------------------------------

; Como GadgetToolTip(); en los gadgets de varias partes (Frame) se pone en todas
Procedure RadGadgetToolTip(Gadget, Text$)
  Protected *g.RadGadget = GetRad(Gadget), *p.RadGadget
  If *g And *g\Type = #RadType_Segment : SegmentSetToolTip(*g, Text$) : ProcedureReturn : EndIf   ; con ayuda por botón
  If IsGadget(Gadget) : GadgetToolTip(Gadget, Text$) : EndIf
  If *g
    *p = *g\NextPart
    While *p
      If *p\Type = #RadType_FramePart And IsGadget(*p\Gadget) : GadgetToolTip(*p\Gadget, Text$) : EndIf
      *p = *p\NextPart
    Wend
  EndIf
EndProcedure
