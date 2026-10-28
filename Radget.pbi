;==============================================================================
; Radget - Gadgets personalizables para PureBasic basados en CanvasGadget
;------------------------------------------------------------------------------
; Versión : 0.3.0 (fase 2 - gadgets de rango)
; Requiere: PureBasic 6.50 o superior
; Licencia: MIT (ver LICENSE)
;
; Uso:
;   XIncludeFile "Radget.pbi"          ; API con prefijo Rad...
;   XIncludeFile "RadgetMacros.pbi"    ; (opcional) sustituye los comandos estándar
;
; Recomendado: activar "Enable DPI aware executable" en las opciones del
; compilador para que los gadgets se dibujen nítidos con escalado > 100 %.
;==============================================================================

CompilerIf #PB_Compiler_Version < 650
  CompilerError "Radget requiere PureBasic 6.50 o superior."
CompilerEndIf

DeclareModule Radget
  EnableExplicit

  #Radget_Version$ = "0.3.0"

  ;--- Colores de un tema ------------------------------------------------------
  Enumeration RadColor
    #RadColor_WindowBack        ; fondo de la ventana (lo que queda detrás del gadget)
    #RadColor_Text              ; texto normal
    #RadColor_TextDisabled      ; texto deshabilitado
    #RadColor_Control           ; relleno de controles
    #RadColor_ControlHover      ; relleno con el ratón encima
    #RadColor_ControlPressed    ; relleno pulsado
    #RadColor_ControlDisabled   ; relleno deshabilitado
    #RadColor_Border            ; borde normal
    #RadColor_BorderHover       ; borde con el ratón encima
    #RadColor_BorderDisabled    ; borde deshabilitado
    #RadColor_Accent            ; color de acento (botón por defecto, toggle activo...)
    #RadColor_AccentHover
    #RadColor_AccentPressed
    #RadColor_AccentText        ; texto sobre color de acento
    #RadColor_FocusRing         ; indicador de foco
    #RadColor_Field             ; fondo de campos de entrada (Spin, String...)
    #RadColor_Track             ; pista de barras (ProgressBar, TrackBar, ScrollBar)
    #RadColor_Count
  EndEnumeration

  ;--- Valores numéricos de un tema (unidades lógicas, sin escalar) ------------
  Enumeration RadValue
    #RadValue_Radius            ; radio de las esquinas (0 = rectas)
    #RadValue_BorderWidth       ; grosor del borde
    #RadValue_FocusWidth        ; grosor del borde cuando el gadget tiene el foco
    #RadValue_PaddingX          ; margen interior horizontal
    #RadValue_PaddingY          ; margen interior vertical
    #RadValue_FontSize          ; tamaño de fuente en píxeles lógicos
    #RadValue_Count
  EndEnumeration

  ;--- Temas -------------------------------------------------------------------
  ; Temas predefinidos: "Light" y "Dark"
  Declare.i RadThemeExists(Name$)
  Declare.i RadThemeCopy(NewName$, FromName$)
  Declare   RadThemeSetColor(Name$, ColorType, Color)
  Declare.i RadThemeGetColor(Name$, ColorType)
  Declare   RadThemeSetValue(Name$, ValueType, Value.d)
  Declare.d RadThemeGetValue(Name$, ValueType)
  Declare   RadThemeSetFont(Name$, FontName$)
  Declare   RadSetGlobalTheme(Name$)
  Declare.s RadGetGlobalTheme()
  Declare   RadSetGadgetTheme(Gadget, Name$)
  Declare.s RadGetGadgetTheme(Gadget)
  Declare   RadApplyThemeToWindow(Window, Name$ = "")

  ;--- Eventos -----------------------------------------------------------------
  ; El canvas manda eventos que el gadget estándar no mandaría (MouseMove,
  ; MouseEnter, LeftClick al soltar fuera del botón...). RadEventType() se usa
  ; en lugar de EventType() y devuelve #RadEventType_Ignored para esos casos.
  #RadEventType_Ignored = #PB_EventType_FirstCustomValue + 60000

  Declare.i RadEventType()
  Declare   RadSetEventFilter(State)

  ;--- Funciones genéricas (equivalentes a las estándar) -----------------------
  ; Con gadgets que no son Radget llaman al comando nativo correspondiente.
  Declare.i RadIsRadget(Gadget)
  Declare   RadRefreshGadget(Gadget)
  Declare   RadSetGadgetText(Gadget, Text$)
  Declare.s RadGetGadgetText(Gadget)
  Declare   RadSetGadgetState(Gadget, State)
  Declare.i RadGetGadgetState(Gadget)
  Declare   RadSetGadgetAttribute(Gadget, Attribute, Value)
  Declare.i RadGetGadgetAttribute(Gadget, Attribute)
  Declare   RadDisableGadget(Gadget, State)
  Declare   RadHideGadget(Gadget, State)
  Declare   RadResizeGadget(Gadget, x, y, Width, Height)
  Declare   RadSetGadgetFont(Gadget, FontID, Size.d = 0)
  Declare.i RadGetGadgetFont(Gadget)
  Declare   RadSetGadgetColor(Gadget, ColorType, Color)
  Declare.i RadGetGadgetColor(Gadget, ColorType)
  Declare   RadFreeGadget(Gadget)
  Declare   RadSetTabNavigation(State)

  ;--- Gadgets -----------------------------------------------------------------
  
  ; Flags de RadToggleGadget
  #RadToggle_TextLeft = $1    ; texto a la izquierda, interruptor a la derecha
  
  Declare.i RadButtonGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Declare.i RadButtonImageGadget(Gadget, x, y, Width, Height, ImageID, Flags = 0)
  Declare.i RadCheckBoxGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Declare.i RadOptionGadget(Gadget, x, y, Width, Height, Text$)
  Declare.i RadToggleGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Declare.i RadTextGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Declare.i RadFrameGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Declare.i RadHyperLinkGadget(Gadget, x, y, Width, Height, Text$, Color, Flags = 0)
  Declare.i RadProgressBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags = 0)
  Declare.i RadScrollBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, PageLength, Flags = 0)
  Declare.i RadTrackBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags = 0)
  Declare.i RadSpinGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags = 0)

EndDeclareModule

Module Radget
  EnableExplicit

  XIncludeFile #PB_Compiler_FilePath + "core/Util.pbi"
  XIncludeFile #PB_Compiler_FilePath + "core/DPI.pbi"
  XIncludeFile #PB_Compiler_FilePath + "core/Theme.pbi"
  XIncludeFile #PB_Compiler_FilePath + "core/Core.pbi"
  XIncludeFile #PB_Compiler_FilePath + "core/Draw.pbi"

  XIncludeFile #PB_Compiler_FilePath + "gadgets/Button.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/CheckBox.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Option.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Toggle.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Text.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Frame.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/HyperLink.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/ProgressBar.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/ScrollBar.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/TrackBar.pbi"
  XIncludeFile #PB_Compiler_FilePath + "gadgets/Spin.pbi"

EndModule

UseModule Radget
