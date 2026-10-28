;==============================================================================
; Radget - Temas (privado + funciones públicas Rad*Theme*)
;------------------------------------------------------------------------------
; Un tema es un conjunto de colores (RGBA), valores numéricos y una fuente.
; Hay un tema global y cada gadget puede usar otro distinto (RadSetGadgetTheme).
;==============================================================================

Structure RadTheme
  Name$
  Color.i[#RadColor_Count]
  Value.d[#RadValue_Count]
  FontName$
  FontID.i                    ; 0 = fuente por defecto del sistema
EndStructure

Global NewMap Themes.RadTheme()
Global GlobalThemeName$ = "Light"

Declare RefreshAll()          ; definido en Core.pbi
Declare ThemeLoadFont(*t.RadTheme)

Procedure.i ThemePtr(Name$)
  If Name$ <> "" And FindMapElement(Themes(), Name$)
    ProcedureReturn @Themes()
  EndIf
  ProcedureReturn 0
EndProcedure

Procedure.i GlobalTheme()
  Protected *t = ThemePtr(GlobalThemeName$)
  If *t = 0 : *t = ThemePtr("Light") : EndIf
  ProcedureReturn *t
EndProcedure

Procedure.i ThemeFontID(*t.RadTheme)
  If *t And *t\FontID
    ProcedureReturn *t\FontID
  EndIf
  ProcedureReturn GetGadgetFont(#PB_Default)
EndProcedure

;--- Temas predefinidos --------------------------------------------------------

Procedure SetThemeColor(*t.RadTheme, ColorType, r, g, b, a = 255)
  *t\Color[ColorType] = RGBA(r, g, b, a)
EndProcedure

Procedure SetThemeDefaults(*t.RadTheme)
  *t\Value[#RadValue_Radius]      = 5
  *t\Value[#RadValue_BorderWidth] = 1
  *t\Value[#RadValue_FocusWidth]  = 2
  *t\Value[#RadValue_PaddingX]    = 10
  *t\Value[#RadValue_PaddingY]    = 4
  *t\Value[#RadValue_FontSize]    = 0     ; 0 = fuente del sistema tal cual
EndProcedure

Procedure InitThemes()
  Protected *t.RadTheme

  ; --- Claro ---
  *t = AddMapElement(Themes(), "Light")
  *t\Name$ = "Light"
  SetThemeDefaults(*t)
  SetThemeColor(*t, #RadColor_WindowBack,      240, 240, 240)
  SetThemeColor(*t, #RadColor_Text,             30,  30,  30)
  SetThemeColor(*t, #RadColor_TextDisabled,    150, 150, 150)
  SetThemeColor(*t, #RadColor_Control,         253, 253, 253)
  SetThemeColor(*t, #RadColor_ControlHover,    243, 246, 250)
  SetThemeColor(*t, #RadColor_ControlPressed,  223, 229, 236)
  SetThemeColor(*t, #RadColor_ControlDisabled, 245, 245, 245)
  SetThemeColor(*t, #RadColor_Border,          190, 190, 195)
  SetThemeColor(*t, #RadColor_BorderHover,     140, 150, 165)
  SetThemeColor(*t, #RadColor_BorderDisabled,  215, 215, 215)
  SetThemeColor(*t, #RadColor_Accent,            0, 103, 192)
  SetThemeColor(*t, #RadColor_AccentHover,      25, 120, 210)
  SetThemeColor(*t, #RadColor_AccentPressed,     0,  84, 160)
  SetThemeColor(*t, #RadColor_AccentText,      255, 255, 255)
  SetThemeColor(*t, #RadColor_FocusRing,         0, 103, 192)
  SetThemeColor(*t, #RadColor_Field,           255, 255, 255)
  SetThemeColor(*t, #RadColor_Track,           226, 228, 232)

  ; --- Oscuro ---
  *t = AddMapElement(Themes(), "Dark")
  *t\Name$ = "Dark"
  SetThemeDefaults(*t)
  SetThemeColor(*t, #RadColor_WindowBack,       32,  32,  32)
  SetThemeColor(*t, #RadColor_Text,            235, 235, 235)
  SetThemeColor(*t, #RadColor_TextDisabled,    120, 120, 120)
  SetThemeColor(*t, #RadColor_Control,          55,  55,  58)
  SetThemeColor(*t, #RadColor_ControlHover,     66,  66,  71)
  SetThemeColor(*t, #RadColor_ControlPressed,   44,  44,  47)
  SetThemeColor(*t, #RadColor_ControlDisabled,  42,  42,  42)
  SetThemeColor(*t, #RadColor_Border,           82,  82,  88)
  SetThemeColor(*t, #RadColor_BorderHover,     115, 115, 124)
  SetThemeColor(*t, #RadColor_BorderDisabled,   60,  60,  60)
  SetThemeColor(*t, #RadColor_Accent,           45, 125, 220)
  SetThemeColor(*t, #RadColor_AccentHover,      65, 142, 232)
  SetThemeColor(*t, #RadColor_AccentPressed,    30, 105, 190)
  SetThemeColor(*t, #RadColor_AccentText,      255, 255, 255)
  SetThemeColor(*t, #RadColor_FocusRing,       100, 170, 255)
  SetThemeColor(*t, #RadColor_Field,            40,  40,  43)
  SetThemeColor(*t, #RadColor_Track,            62,  62,  67)
EndProcedure

InitThemes()

;--- API pública -------------------------------------------------------------

Procedure.i RadThemeExists(Name$)
  ProcedureReturn Bool(ThemePtr(Name$) <> 0)
EndProcedure

; Crea (o sobrescribe) el tema NewName$ como copia de FromName$
Procedure.i RadThemeCopy(NewName$, FromName$)
  Protected *src.RadTheme, *dst.RadTheme
  Protected Copy.RadTheme
  If NewName$ = "" : ProcedureReturn #False : EndIf
  *src = ThemePtr(FromName$)
  If *src = 0 : ProcedureReturn #False : EndIf
  If NewName$ = FromName$ : ProcedureReturn #True : EndIf
  CopyStructure(*src, @Copy, RadTheme)
  *dst = ThemePtr(NewName$)
  If *dst = 0
    *dst = AddMapElement(Themes(), NewName$)
  EndIf
  CopyStructure(@Copy, *dst, RadTheme)
  *dst\Name$ = NewName$
  RefreshAll()
  ProcedureReturn #True
EndProcedure

Procedure RadThemeSetColor(Name$, ColorType, Color)
  Protected *t.RadTheme = ThemePtr(Name$)
  If *t And ColorType >= 0 And ColorType < #RadColor_Count
    *t\Color[ColorType] = ToRGBA(Color)
    RefreshAll()
  EndIf
EndProcedure

Procedure.i RadThemeGetColor(Name$, ColorType)
  Protected *t.RadTheme = ThemePtr(Name$)
  If *t And ColorType >= 0 And ColorType < #RadColor_Count
    ProcedureReturn *t\Color[ColorType]
  EndIf
  ProcedureReturn 0
EndProcedure

Procedure RadThemeSetValue(Name$, ValueType, Value.d)
  Protected *t.RadTheme = ThemePtr(Name$)
  If *t And ValueType >= 0 And ValueType < #RadValue_Count
    *t\Value[ValueType] = Value
    If ValueType = #RadValue_FontSize : ThemeLoadFont(*t) : EndIf
    RefreshAll()
  EndIf
EndProcedure

Procedure.d RadThemeGetValue(Name$, ValueType)
  Protected *t.RadTheme = ThemePtr(Name$)
  If *t And ValueType >= 0 And ValueType < #RadValue_Count
    ProcedureReturn *t\Value[ValueType]
  EndIf
  ProcedureReturn 0
EndProcedure

; Carga la fuente del tema (nombre + tamaño en puntos)
Procedure ThemeLoadFont(*t.RadTheme)
  Protected Font, Size = *t\Value[#RadValue_FontSize]
  *t\FontID = 0
  If *t\FontName$ <> ""
    If Size <= 0 : Size = 10 : EndIf
    Font = LoadFont(#PB_Any, *t\FontName$, Size)
    If Font : *t\FontID = FontID(Font) : EndIf
  EndIf
EndProcedure

; FontName$ = "" vuelve a la fuente por defecto del sistema.
; El tamaño (en puntos) es #RadValue_FontSize del tema.
Procedure RadThemeSetFont(Name$, FontName$)
  Protected *t.RadTheme = ThemePtr(Name$)
  If *t = 0 : ProcedureReturn : EndIf
  *t\FontName$ = FontName$
  ThemeLoadFont(*t)
  RefreshAll()
EndProcedure

Procedure RadSetGlobalTheme(Name$)
  If ThemePtr(Name$)
    GlobalThemeName$ = Name$
    RefreshAll()
  EndIf
EndProcedure

Procedure.s RadGetGlobalTheme()
  ProcedureReturn GlobalThemeName$
EndProcedure

; Pone como color de fondo de la ventana el WindowBack del tema
; (Name$ = "" -> tema global). Necesario para que las esquinas redondeadas
; se fundan con la ventana.
Procedure RadApplyThemeToWindow(Window, Name$ = "")
  Protected *t.RadTheme = ThemePtr(Name$)
  If *t = 0 : *t = GlobalTheme() : EndIf
  If *t And IsWindow(Window)
    SetWindowColor(Window, *t\Color[#RadColor_WindowBack] & $FFFFFF)
  EndIf
EndProcedure
