;==============================================================================
; Radget - Macros opcionales de sustitución de comandos estándar
;------------------------------------------------------------------------------
; Incluir DESPUÉS de Radget.pbi:
;
;   XIncludeFile "Radget.pbi"
;   XIncludeFile "RadgetMacros.pbi"
;
; A partir de aquí ButtonGadget(), SetGadgetText(), etc. usan Radget.
; Las funciones genéricas detectan si el gadget es Radget; si no lo es llaman
; al comando nativo, así que se pueden mezclar gadgets estándar y Radget.
;
; Se irán añadiendo macros según se implementen los gadgets.
;==============================================================================

;--- Gadgets -------------------------------------------------------------------

Macro ButtonGadget(Gadget, x, y, Width, Height, Text, Flags = 0)
  Radget::RadButtonGadget(Gadget, x, y, Width, Height, Text, Flags)
EndMacro

Macro ButtonImageGadget(Gadget, x, y, Width, Height, Image, Flags = 0)
  Radget::RadButtonImageGadget(Gadget, x, y, Width, Height, Image, Flags)
EndMacro

Macro CheckBoxGadget(Gadget, x, y, Width, Height, Text, Flags = 0)
  Radget::RadCheckBoxGadget(Gadget, x, y, Width, Height, Text, Flags)
EndMacro

Macro OptionGadget(Gadget, x, y, Width, Height, Text)
  Radget::RadOptionGadget(Gadget, x, y, Width, Height, Text)
EndMacro

Macro TextGadget(Gadget, x, y, Width, Height, Text, Flags = 0)
  Radget::RadTextGadget(Gadget, x, y, Width, Height, Text, Flags)
EndMacro

Macro FrameGadget(Gadget, x, y, Width, Height, Text, Flags = 0)
  Radget::RadFrameGadget(Gadget, x, y, Width, Height, Text, Flags)
EndMacro

Macro HyperLinkGadget(Gadget, x, y, Width, Height, Text, Color, Flags = 0)
  Radget::RadHyperLinkGadget(Gadget, x, y, Width, Height, Text, Color, Flags)
EndMacro

Macro ProgressBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags = 0)
  Radget::RadProgressBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags)
EndMacro

Macro ScrollBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, PageLength, Flags = 0)
  Radget::RadScrollBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, PageLength, Flags)
EndMacro

Macro TrackBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags = 0)
  Radget::RadTrackBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags)
EndMacro

Macro SpinGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags = 0)
  Radget::RadSpinGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags)
EndMacro

Macro StringGadget(Gadget, x, y, Width, Height, Text, Flags = 0)
  Radget::RadStringGadget(Gadget, x, y, Width, Height, Text, Flags)
EndMacro

;--- Eventos -------------------------------------------------------------------

Macro EventType()
  Radget::RadEventType()
EndMacro

;--- Funciones genéricas -------------------------------------------------------

Macro SetGadgetText(Gadget, Text)
  Radget::RadSetGadgetText(Gadget, Text)
EndMacro

Macro GetGadgetText(Gadget)
  Radget::RadGetGadgetText(Gadget)
EndMacro

Macro SetGadgetState(Gadget, State)
  Radget::RadSetGadgetState(Gadget, State)
EndMacro

Macro GetGadgetState(Gadget)
  Radget::RadGetGadgetState(Gadget)
EndMacro

Macro SetGadgetAttribute(Gadget, Attribute, Value)
  Radget::RadSetGadgetAttribute(Gadget, Attribute, Value)
EndMacro

Macro GetGadgetAttribute(Gadget, Attribute)
  Radget::RadGetGadgetAttribute(Gadget, Attribute)
EndMacro

Macro DisableGadget(Gadget, State)
  Radget::RadDisableGadget(Gadget, State)
EndMacro

Macro HideGadget(Gadget, State)
  Radget::RadHideGadget(Gadget, State)
EndMacro

Macro ResizeGadget(Gadget, x, y, Width, Height)
  Radget::RadResizeGadget(Gadget, x, y, Width, Height)
EndMacro

Macro SetGadgetFont(Gadget, FontID)
  Radget::RadSetGadgetFont(Gadget, FontID)
EndMacro

Macro GetGadgetFont(Gadget)
  Radget::RadGetGadgetFont(Gadget)
EndMacro

Macro SetGadgetColor(Gadget, ColorType, Color)
  Radget::RadSetGadgetColor(Gadget, ColorType, Color)
EndMacro

Macro GetGadgetColor(Gadget, ColorType)
  Radget::RadGetGadgetColor(Gadget, ColorType)
EndMacro

Macro FreeGadget(Gadget)
  Radget::RadFreeGadget(Gadget)
EndMacro
