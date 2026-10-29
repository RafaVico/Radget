;==============================================================================
; Radget - RadButtonGadget y RadButtonImageGadget
;------------------------------------------------------------------------------
; RadButtonGadget(#Gadget, x, y, Ancho, Alto, Texto$ [, Flags])
;   #PB_Button_Left, #PB_Button_Right  alineación del texto (centrado por defecto)
;   #PB_Button_Default                 botón por defecto (color de acento)
;   #PB_Button_Toggle                  botón conmutable (Get/SetGadgetState)
;   #PB_Button_MultiLine               texto en varias líneas si no cabe
;
; RadButtonImageGadget(#Gadget, x, y, Ancho, Alto, ImageID [, Flags])
;   Acepta ImageID(#Imagen) como el estándar, o directamente el número de
;   imagen (#Imagen). El tamaño se obtiene con ImageWidth/ImageHeight, que
;   necesitan el número: con ImageID se busca el número entre los estáticos;
;   si la imagen se creó con #PB_Any y se pasa su ImageID, se ajusta a un
;   cuadrado (pasar el número para evitarlo).
;   #PB_Button_Toggle
;   Atributos: #PB_Button_Image, #PB_Button_PressedImage
;
; Eventos: #PB_EventType_LeftClick (ratón soltado dentro, Espacio o Intro)
;==============================================================================

Structure RadButton Extends RadGadget
  ImageID.i
  ImageW.d            ; 0 = tamaño desconocido
  ImageH.d
  PressedID.i
  PressedW.d
  PressedH.d
EndStructure

; Interpreta Value como número de imagen o como ImageID
Procedure ButtonSetImage(*g.RadButton, Value, Pressed)
  Protected ID, W.d, H.d, Num = -1
  If IsImage(Value)
    Num = Value
  Else
    Num = ImageNumberFromID(Value)
  EndIf
  If Num <> -1
    ID = ImageID(Num)
    W  = ImageWidth(Num)
    H  = ImageHeight(Num)
  Else
    ID = Value              ; tamaño desconocido: se ajusta a un cuadrado
  EndIf
  If Pressed
    *g\PressedID = ID : *g\PressedW = W : *g\PressedH = H
  Else
    *g\ImageID = ID : *g\ImageW = W : *g\ImageH = H
  EndIf
EndProcedure

Procedure.i ButtonIsDown(*g.RadButton)
  ProcedureReturn Bool((*g\Pressed And *g\Hover) Or *g\KeyPressed)
EndProcedure

Procedure.i ButtonIsAccent(*g.RadButton)
  If *g\Flags & #PB_Button_Default : ProcedureReturn #True : EndIf
  If (*g\Flags & #PB_Button_Toggle) And *g\State : ProcedureReturn #True : EndIf
  ProcedureReturn #False
EndProcedure

; Dibuja el fondo del botón y devuelve el color que debe tener el contenido.
; Los colores de reposo, ratón encima, pulsado y activado se mezclan con los
; valores animados del gadget (transiciones suaves).
Procedure.i ButtonDrawFace(*g.RadButton, *t.RadTheme, Width.d, Height.d)
  Protected Fill, Border, Content, NFill, AFill, hv.d, dn.d, On.d
  Protected BorderWidth.d = *t\Value[#RadValue_BorderWidth]

  DrawBackground(ParentBack(*g), Width, Height)

  If *g\Flags & #PB_Button_Default
    On = 1
  ElseIf *g\Flags & #PB_Button_Toggle
    On = AnimGet(*g, #Anim_On)
  EndIf

  If *g\Disabled
    Fill    = *t\Color[#RadColor_ControlDisabled]
    Border  = *t\Color[#RadColor_BorderDisabled]
    Content = *t\Color[#RadColor_TextDisabled]
  Else
    hv = AnimGet(*g, #Anim_Hover)
    dn = AnimGet(*g, #Anim_Down)
    NFill   = ColorLerp(ColorLerp(*t\Color[#RadColor_Control], *t\Color[#RadColor_ControlHover], hv), *t\Color[#RadColor_ControlPressed], dn)
    AFill   = ColorLerp(ColorLerp(*t\Color[#RadColor_Accent], *t\Color[#RadColor_AccentHover], hv), *t\Color[#RadColor_AccentPressed], dn)
    Fill    = ColorLerp(NFill, AFill, On)
    Border  = ColorLerp(ColorLerp(*t\Color[#RadColor_Border], *t\Color[#RadColor_BorderHover], hv), AFill, On)
    Content = ColorLerp(*t\Color[#RadColor_Text], *t\Color[#RadColor_AccentText], On)
    ; colores fijados con SetGadgetColor()
    If *g\BackColor  <> -1 : Fill    = *g\BackColor  : EndIf
    If *g\FrontColor <> -1 : Content = *g\FrontColor : EndIf
    ; foco: borde más grueso con el color de foco
    If *g\Focused
      BorderWidth = *t\Value[#RadValue_FocusWidth]
      Border = ColorLerp(*t\Color[#RadColor_FocusRing], *t\Color[#RadColor_Text], On)
    EndIf
  EndIf

  DrawRoundBox(0, 0, Width, Height, *t\Value[#RadValue_Radius], Fill, Border, BorderWidth)
  ProcedureReturn Content
EndProcedure

Procedure ButtonDraw(*g.RadButton, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected Content, Align, s.d, Gap.d = 6, tw.d, Total.d, x.d, Avail.d
  Protected PadX.d = *t\Value[#RadValue_PaddingX], PadY.d = *t\Value[#RadValue_PaddingY]
  Protected NewList Lines.s()

  Content = ButtonDrawFace(*g, *t, Width, Height)

  If *g\Flags & #PB_Button_Left
    Align = #RadAlign_Left
  ElseIf *g\Flags & #PB_Button_Right
    Align = #RadAlign_Right
  Else
    Align = #RadAlign_Center
  EndIf

  ApplyFont(*g, *t)
  s = IconSize(*g, @*g\Icon, *t)
  If s > 0
    ; icono (+ texto): el conjunto se alinea como el texto
    If *g\Text$ = "" : Gap = 0 : EndIf
    Avail = Width - 2 * PadX
    tw = MinD(TextW(*g\Text$), MaxD(Avail - s - Gap, 0))
    Total = s + Gap + tw
    Select Align
      Case #RadAlign_Left  : x = PadX
      Case #RadAlign_Right : x = Width - PadX - Total
      Default              : x = (Width - Total) / 2
    EndSelect
    x = MaxD(x, PadX * 0.5)
    If *g\Icon\Flags & #RadIcon_Right
      DrawTextBox(*g\Text$, x, 0, tw + 1, Height, #RadAlign_Left, Content)
      DrawIcon(@*g\Icon, x + tw + Gap, (Height - s) / 2, s, Content, *g\Disabled)
    Else
      DrawIcon(@*g\Icon, x, (Height - s) / 2, s, Content, *g\Disabled)
      DrawTextBox(*g\Text$, x + s + Gap, 0, tw + 1, Height, #RadAlign_Left, Content)
    EndIf
  ElseIf *g\Flags & #PB_Button_MultiLine
    WrapText(*g\Text$, Width - 2 * PadX, Lines())
    DrawTextLines(Lines(), PadX, PadY, Width - 2 * PadX, Height - 2 * PadY, Align, Content, #True)
  Else
    DrawTextBox(*g\Text$, PadX, 0, Width - 2 * PadX, Height, Align, Content)
  EndIf
EndProcedure

Procedure ButtonImageDraw(*g.RadButton, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected Pad.d = *t\Value[#RadValue_PaddingY] + 2, Alpha = 255
  Protected ID = *g\ImageID, W.d = *g\ImageW, H.d = *g\ImageH

  ButtonDrawFace(*g, *t, Width, Height)

  If *g\PressedID And (ButtonIsDown(*g) Or ((*g\Flags & #PB_Button_Toggle) And *g\State))
    ID = *g\PressedID : W = *g\PressedW : H = *g\PressedH
  EndIf
  If *g\Disabled : Alpha = 110 : EndIf
  DrawImageFit(ID, W, H, Pad, Pad, Width - 2 * Pad, Height - 2 * Pad, Alpha)
EndProcedure

Procedure ButtonActivate(*g.RadButton)
  If *g\Flags & #PB_Button_Toggle
    *g\State = Bool(*g\State = 0)
  EndIf
EndProcedure

Procedure ButtonImageSetAttribute(*g.RadButton, Attribute, Value)
  Select Attribute
    Case #PB_Button_Image        : ButtonSetImage(*g, Value, #False)
    Case #PB_Button_PressedImage : ButtonSetImage(*g, Value, #True)
  EndSelect
EndProcedure

Procedure.i ButtonImageGetAttribute(*g.RadButton, Attribute)
  Select Attribute
    Case #PB_Button_Image        : ProcedureReturn *g\ImageID
    Case #PB_Button_PressedImage : ProcedureReturn *g\PressedID
  EndSelect
  ProcedureReturn 0
EndProcedure

Procedure.i NewButton(Type, Text$, Flags)
  Protected *g.RadButton = AllocateStructure(RadButton)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type            = Type
  *g\Text$           = Text$
  *g\Flags           = Flags
  *g\Focusable       = #True
  *g\ReturnActivates = #True
  *g\OnEvent         = @ClickableEvent()
  *g\Activate        = @ButtonActivate()
  *g\Filter          = @ClickFilter()
  *g\Animated        = #True
  ProcedureReturn *g
EndProcedure

Procedure.i RadButtonGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Protected *g.RadButton = NewButton(#RadType_Button, Text$, Flags)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Draw = @ButtonDraw()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height)
EndProcedure

Procedure.i RadButtonImageGadget(Gadget, x, y, Width, Height, ImageID, Flags = 0)
  Protected *g.RadButton = NewButton(#RadType_ButtonImage, "", Flags)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Draw         = @ButtonImageDraw()
  *g\ShapesOnly = #True              ; sin texto: una sola pasada
  *g\SetAttribute = @ButtonImageSetAttribute()
  *g\GetAttribute = @ButtonImageGetAttribute()
  ButtonSetImage(*g, ImageID, #False)
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height)
EndProcedure
