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
