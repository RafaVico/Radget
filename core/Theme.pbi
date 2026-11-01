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

Declare RefreshAll()          ; definido en Core.pbi (aplazado)
Declare RefreshAllNow()       ; definido en Core.pbi (inmediato)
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
  *t\Color[ColorType] = SafeColor(RGBA(r, g, b, a))
EndProcedure

Procedure SetThemeDefaults(*t.RadTheme)
  *t\Value[#RadValue_Radius]      = 5
  *t\Value[#RadValue_BorderWidth] = 1
  *t\Value[#RadValue_FocusWidth]  = 2
  *t\Value[#RadValue_PaddingX]    = 10
  *t\Value[#RadValue_PaddingY]    = 4
  *t\Value[#RadValue_FontSize]    = 0     ; 0 = fuente del sistema tal cual
  *t\Value[#RadValue_BorderStyle] = #RadBorder_Solid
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
  SetThemeColor(*t, #RadColor_Surface,         240, 240, 240)
  SetThemeColor(*t, #RadColor_TextMuted,       110, 110, 118)
  SetThemeColor(*t, #RadColor_Success,          30, 140,  70)
  SetThemeColor(*t, #RadColor_Warning,         200, 130,   0)
  SetThemeColor(*t, #RadColor_Danger,          200,  40,  40)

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
  SetThemeColor(*t, #RadColor_Surface,          32,  32,  32)
  SetThemeColor(*t, #RadColor_TextMuted,       150, 150, 158)
  SetThemeColor(*t, #RadColor_Success,          70, 190, 110)
  SetThemeColor(*t, #RadColor_Warning,         240, 170,  50)
  SetThemeColor(*t, #RadColor_Danger,          235,  85,  85)
EndProcedure

InitThemes()

;--- Estilos (privado) -----------------------------------------------------------

Enumeration StyleMode
  #StyleColor_None
  #StyleColor_Value       ; color fijo
  #StyleColor_Ref         ; otro color del tema
  #StyleColor_Mix         ; mezcla de dos colores del tema
EndEnumeration

Structure RadStyleColor
  Mode.i
  Value.i                 ; RGBA (Value) o color del tema (Ref, Mix A)
  Other.i                 ; Mix: color B
  Percent.d               ; Mix: porcentaje de A
EndStructure

Structure RadStyle
  Color.RadStyleColor[#RadColor_Count]
  ValueSet.i[#RadValue_Count]
  Value.d[#RadValue_Count]
  FontName$
EndStructure

Global NewMap Styles.RadStyle()          ; Style$ + "@" + Theme$ ("" = todos)
Global NewMap ResolvedThemes.RadTheme()  ; Tema$ + "|" + Estilos$
Global NewMap StyleFonts.i()             ; Nombre$ + "|" + tamaño -> FontID

Procedure InvalidateStyles()
  ClearMap(ResolvedThemes())
EndProcedure

Procedure.i StyleEntry(Style$, Theme$)
  Protected Key$ = Style$ + "@" + Theme$
  If FindMapElement(Styles(), Key$) = 0 : AddMapElement(Styles(), Key$) : EndIf
  ProcedureReturn @Styles()
EndProcedure

Procedure.i MixColors(A, B, PercentA.d)
  Protected k.d = ClampD(PercentA / 100, 0, 1)
  ProcedureReturn SafeColor(RGBA(Red(A) * k + Red(B) * (1 - k), Green(A) * k + Green(B) * (1 - k), Blue(A) * k + Blue(B) * (1 - k), Alpha(A) * k + Alpha(B) * (1 - k)))
EndProcedure

Procedure.i StyleFontID(Name$, Size)
  Protected Key$, Font
  If Size <= 0 : Size = 10 : EndIf
  Key$ = Name$ + "|" + Str(Size)
  If FindMapElement(StyleFonts(), Key$) : ProcedureReturn StyleFonts() : EndIf
  Font = LoadFont(#PB_Any, Name$, Size)
  If Font : StyleFonts(Key$) = FontID(Font) : ProcedureReturn FontID(Font) : EndIf
  ProcedureReturn 0
EndProcedure

; Aplica un estilo (si existe) sobre *r; los colores de referencia se leen de *base
Procedure ApplyStyle(*r.RadTheme, *base.RadTheme, Key$, *FontName.String, *FontSet.Integer)
  Protected *s.RadStyle, i
  If FindMapElement(Styles(), Key$) = 0 : ProcedureReturn : EndIf
  *s = @Styles()
  For i = 0 To #RadColor_Count - 1
    Select *s\Color[i]\Mode
      Case #StyleColor_Value : *r\Color[i] = *s\Color[i]\Value
      Case #StyleColor_Ref   : *r\Color[i] = *base\Color[*s\Color[i]\Value]
      Case #StyleColor_Mix   : *r\Color[i] = MixColors(*base\Color[*s\Color[i]\Value], *base\Color[*s\Color[i]\Other], *s\Color[i]\Percent)
    EndSelect
  Next
  For i = 0 To #RadValue_Count - 1
    If *s\ValueSet[i]
      *r\Value[i] = *s\Value[i]
      If i = #RadValue_FontSize : *FontSet\i = #True : EndIf
    EndIf
  Next
  If *s\FontName$ <> "" : *FontName\s = *s\FontName$ : *FontSet\i = #True : EndIf
EndProcedure

; Tema *base con los estilos Styles$ (separados por espacios) aplicados
Procedure.i ResolvedTheme(*base.RadTheme, Styles$)
  Protected Key$ = *base\Name$ + "|" + Styles$, *r.RadTheme, i, n, One$
  Protected FontName.String, FontSet.Integer
  If FindMapElement(ResolvedThemes(), Key$) : ProcedureReturn @ResolvedThemes() : EndIf
  *r = AddMapElement(ResolvedThemes(), Key$)
  CopyStructure(*base, *r, RadTheme)
  FontName\s = *base\FontName$
  n = CountString(Styles$, " ") + 1
  For i = 1 To n
    One$ = StringField(Styles$, i, " ")
    If One$ <> ""
      ApplyStyle(*r, *base, One$ + "@", @FontName, @FontSet)
      ApplyStyle(*r, *base, One$ + "@" + *base\Name$, @FontName, @FontSet)
    EndIf
  Next
  If FontSet\i And FontName\s <> ""
    *r\FontName$ = FontName\s
    *r\FontID = StyleFontID(FontName\s, *r\Value[#RadValue_FontSize])
  EndIf
  ProcedureReturn *r
EndProcedure

;--- Estilos predefinidos ----------------------------------------------------------

Procedure SetStyleRef(Style$, ColorType, From)
  Protected *s.RadStyle = StyleEntry(Style$, "")
  *s\Color[ColorType]\Mode = #StyleColor_Ref : *s\Color[ColorType]\Value = From
EndProcedure

Procedure SetStyleMix(Style$, ColorType, A, B, PercentA.d)
  Protected *s.RadStyle = StyleEntry(Style$, "")
  *s\Color[ColorType]\Mode = #StyleColor_Mix : *s\Color[ColorType]\Value = A
  *s\Color[ColorType]\Other = B : *s\Color[ColorType]\Percent = PercentA
EndProcedure

Procedure SetStyleValueColor(Style$, ColorType, Color)
  Protected *s.RadStyle = StyleEntry(Style$, "")
  *s\Color[ColorType]\Mode = #StyleColor_Value : *s\Color[ColorType]\Value = Color
EndProcedure

Procedure SetStyleNumber(Style$, ValueType, Value.d)
  Protected *s.RadStyle = StyleEntry(Style$, "")
  *s\ValueSet[ValueType] = #True : *s\Value[ValueType] = Value
EndProcedure

Procedure InitStyles()
  Protected *s.RadStyle
  ; Primary: botón con el color de acento
  SetStyleRef("Primary", #RadColor_Control,        #RadColor_Accent)
  SetStyleRef("Primary", #RadColor_ControlHover,   #RadColor_AccentHover)
  SetStyleRef("Primary", #RadColor_ControlPressed, #RadColor_AccentPressed)
  SetStyleRef("Primary", #RadColor_Border,         #RadColor_Accent)
  SetStyleRef("Primary", #RadColor_BorderHover,    #RadColor_AccentHover)
  SetStyleRef("Primary", #RadColor_Text,           #RadColor_AccentText)
  ; Flat: sin fondo ni borde hasta pasar el ratón
  SetStyleValueColor("Flat", #RadColor_Control, RGBA(0, 0, 0, 0))
  SetStyleValueColor("Flat", #RadColor_Border,  RGBA(0, 0, 0, 0))
  ; Chip: extremos redondos
  SetStyleNumber("Chip", #RadValue_Radius, #RadRadius_Pill)
  ; Card: contenedor (o caja) con el color de los controles como fondo
  SetStyleRef("Card", #RadColor_Surface, #RadColor_Control)
  SetStyleNumber("Card", #RadValue_Radius, 8)
  ; Dashed: borde discontinuo y sin fondo
  SetStyleNumber("Dashed", #RadValue_BorderStyle, #RadBorder_Dashed)
  SetStyleValueColor("Dashed", #RadColor_Control, RGBA(0, 0, 0, 0))
  ; Muted: texto secundario
  SetStyleRef("Muted", #RadColor_Text, #RadColor_TextMuted)
  ; Soft: teñido suave con el acento
  SetStyleMix("Soft", #RadColor_Control,      #RadColor_Accent, #RadColor_Control, 16)
  SetStyleMix("Soft", #RadColor_ControlHover, #RadColor_Accent, #RadColor_Control, 26)
  SetStyleMix("Soft", #RadColor_Border,       #RadColor_Accent, #RadColor_Control, 45)
  SetStyleMix("Soft", #RadColor_Surface,      #RadColor_Accent, #RadColor_Surface, 10)
  SetStyleRef("Soft", #RadColor_Text, #RadColor_Accent)
  ; Caption: títulos de sección (texto secundario)
  SetStyleRef("Caption", #RadColor_Text, #RadColor_TextMuted)
  ; Key: tecla de un atajo ("Ctrl B") en un RadTextGadget con #PB_Text_Border
  ; (el Text la rellena con el color de los controles); fuente monoespaciada pequeña
  SetStyleNumber("Key", #RadValue_Radius, 4)
  SetStyleNumber("Key", #RadValue_FontSize, 9)
  SetStyleRef("Key", #RadColor_Text, #RadColor_TextMuted)
  *s = StyleEntry("Key", "")
  CompilerSelect #PB_Compiler_OS
    CompilerCase #PB_OS_Windows : *s\FontName$ = "Consolas"
    CompilerCase #PB_OS_MacOS   : *s\FontName$ = "Menlo"
    CompilerDefault             : *s\FontName$ = "Monospace"
  CompilerEndSelect
  ; Square: esquinas rectas. Se combina con otros ("Chip Square", "Card Square");
  ; para lo que va encima de una vista 3D, donde las esquinas no pueden ser transparentes
  SetStyleNumber("Square", #RadValue_Radius, 0)
  ; Compact: menos margen vertical (filas de los menús, barra de menú...)
  SetStyleNumber("Compact", #RadValue_PaddingY, 2)
  ; Subtle: el resaltado de los menús (y lo que use el acento) en gris suave
  SetStyleRef("Subtle", #RadColor_Accent,     #RadColor_ControlHover)
  SetStyleRef("Subtle", #RadColor_AccentText, #RadColor_Text)
  ; interno: campo que edita una celda del ListIcon (esquinas rectas)
  SetStyleNumber("RadCellEdit", #RadValue_Radius, 0)
EndProcedure

InitStyles()

;--- API pública: estilos ------------------------------------------------------------

Procedure RadStyleSetColor(Style$, ColorType, Color, Theme$ = "")
  Protected *s.RadStyle
  If Style$ = "" Or ColorType < 0 Or ColorType >= #RadColor_Count : ProcedureReturn : EndIf
  *s = StyleEntry(Style$, Theme$)
  *s\Color[ColorType]\Mode = #StyleColor_Value
  *s\Color[ColorType]\Value = ToRGBA(Color)
  InvalidateStyles() : RefreshAll()
EndProcedure

; El color ColorType del estilo es el color FromColorType del tema activo
Procedure RadStyleSetColorRef(Style$, ColorType, FromColorType, Theme$ = "")
  Protected *s.RadStyle
  If Style$ = "" Or ColorType < 0 Or ColorType >= #RadColor_Count Or FromColorType < 0 Or FromColorType >= #RadColor_Count : ProcedureReturn : EndIf
  *s = StyleEntry(Style$, Theme$)
  *s\Color[ColorType]\Mode = #StyleColor_Ref
  *s\Color[ColorType]\Value = FromColorType
  InvalidateStyles() : RefreshAll()
EndProcedure

; Mezcla de dos colores del tema activo: PercentA % de A y el resto de B
Procedure RadStyleSetColorMix(Style$, ColorType, ColorTypeA, ColorTypeB, PercentA.d, Theme$ = "")
  Protected *s.RadStyle
  If Style$ = "" Or ColorType < 0 Or ColorType >= #RadColor_Count : ProcedureReturn : EndIf
  If ColorTypeA < 0 Or ColorTypeA >= #RadColor_Count Or ColorTypeB < 0 Or ColorTypeB >= #RadColor_Count : ProcedureReturn : EndIf
  *s = StyleEntry(Style$, Theme$)
  *s\Color[ColorType]\Mode = #StyleColor_Mix
  *s\Color[ColorType]\Value = ColorTypeA
  *s\Color[ColorType]\Other = ColorTypeB
  *s\Color[ColorType]\Percent = PercentA
  InvalidateStyles() : RefreshAll()
EndProcedure

Procedure RadStyleSetValue(Style$, ValueType, Value.d, Theme$ = "")
  Protected *s.RadStyle
  If Style$ = "" Or ValueType < 0 Or ValueType >= #RadValue_Count : ProcedureReturn : EndIf
  *s = StyleEntry(Style$, Theme$)
  *s\ValueSet[ValueType] = #True
  *s\Value[ValueType] = Value
  InvalidateStyles() : RefreshAll()
EndProcedure

; Fuente del estilo (nombre; el tamaño es #RadValue_FontSize del estilo o del tema)
Procedure RadStyleSetFont(Style$, FontName$, Theme$ = "")
  Protected *s.RadStyle
  If Style$ = "" : ProcedureReturn : EndIf
  *s = StyleEntry(Style$, Theme$)
  *s\FontName$ = FontName$
  InvalidateStyles() : RefreshAll()
EndProcedure

Procedure RadStyleClear(Style$, Theme$ = "")
  If FindMapElement(Styles(), Style$ + "@" + Theme$) : DeleteMapElement(Styles()) : EndIf
  InvalidateStyles() : RefreshAll()
EndProcedure

Procedure.i RadStyleExists(Style$)
  ForEach Styles()
    If StringField(MapKey(Styles()), 1, "@") = Style$ : ProcedureReturn #True : EndIf
  Next
  ProcedureReturn #False
EndProcedure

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

; Ventanas pasadas a RadApplyThemeToWindow: Str(ventana) -> tema ("" = global).
; Al cambiar el tema global o sus colores se vuelve a poner su color de fondo.
Global NewMap ThemedWindows.s()
; Lista de gadgets de esas ventanas: Str(lista) -> ventana (así los gadgets
; conocen su ventana desde que se crean; ver CreateRad y las animaciones)
Global NewMap KnownLists.i()

Procedure ApplyWindowColor(Window, Name$)
  Protected *t.RadTheme = ThemePtr(Name$)
  If *t = 0 : *t = GlobalTheme() : EndIf
  If *t And IsWindow(Window)
    SetWindowColor(Window, *t\Color[#RadColor_WindowBack] & $FFFFFF)
  EndIf
EndProcedure

Procedure ReapplyWindowColors()
  ForEach ThemedWindows()
    If IsWindow(Val(MapKey(ThemedWindows())))
      ApplyWindowColor(Val(MapKey(ThemedWindows())), ThemedWindows())
    Else
      DeleteMapElement(ThemedWindows())
    EndIf
  Next
EndProcedure

Procedure RadThemeSetColor(Name$, ColorType, Color)
  Protected *t.RadTheme = ThemePtr(Name$)
  If *t And ColorType >= 0 And ColorType < #RadColor_Count
    *t\Color[ColorType] = ToRGBA(Color)
    ReapplyWindowColors()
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
    ReapplyWindowColors()
    RefreshAll()
    RefreshAllNow()           ; ya, a la vez que el fondo de las ventanas
  EndIf
EndProcedure

Procedure.s RadGetGlobalTheme()
  ProcedureReturn GlobalThemeName$
EndProcedure

; Pone como color de fondo de la ventana el WindowBack del tema
; (Name$ = "" -> tema global). Necesario para que las esquinas redondeadas
; se fundan con la ventana.
Procedure RadApplyThemeToWindow(Window, Name$ = "")
  Protected Old, List
  If IsWindow(Window) = 0 : ProcedureReturn : EndIf
  If Name$ <> "" And ThemePtr(Name$) = 0 : Name$ = "" : EndIf
  ThemedWindows(Str(Window)) = Name$
  ApplyWindowColor(Window, Name$)
  Old  = UseGadgetList(WindowID(Window))
  List = UseGadgetList(0)
  If Old : UseGadgetList(Old) : EndIf
  If List : KnownLists(Str(List)) = Window : EndIf
EndProcedure

;--- Nombres, guardar y cargar ---------------------------------------------------------

; Nombres de los colores y valores (claves del archivo de tema; sin el prefijo
; #RadColor_ / #RadValue_)
DataSection
  ThemeColorNames:
  Data.s "WindowBack", "Text", "TextDisabled", "Control", "ControlHover", "ControlPressed"
  Data.s "ControlDisabled", "Border", "BorderHover", "BorderDisabled", "Accent", "AccentHover"
  Data.s "AccentPressed", "AccentText", "FocusRing", "Field", "Track", "Surface", "TextMuted"
  Data.s "Success", "Warning", "Danger"
  ThemeValueNames:
  Data.s "Radius", "BorderWidth", "FocusWidth", "PaddingX", "PaddingY", "FontSize", "BorderStyle"
EndDataSection

Global Dim ThemeColorKey$(#RadColor_Count - 1)
Global Dim ThemeValueKey$(#RadValue_Count - 1)

Procedure InitThemeNames()
  Protected i
  Restore ThemeColorNames
  For i = 0 To #RadColor_Count - 1 : Read.s ThemeColorKey$(i) : Next
  Restore ThemeValueNames
  For i = 0 To #RadValue_Count - 1 : Read.s ThemeValueKey$(i) : Next
EndProcedure

InitThemeNames()

; "Accent" para #RadColor_Accent... ("" si no existe)
Procedure.s RadThemeColorName(ColorType)
  If ColorType >= 0 And ColorType < #RadColor_Count : ProcedureReturn ThemeColorKey$(ColorType) : EndIf
  ProcedureReturn ""
EndProcedure

Procedure.s RadThemeValueName(ValueType)
  If ValueType >= 0 And ValueType < #RadValue_Count : ProcedureReturn ThemeValueKey$(ValueType) : EndIf
  ProcedureReturn ""
EndProcedure

; Nombre de la fuente del tema ("" = fuente del sistema)
Procedure.s RadThemeGetFont(Name$)
  Protected *t.RadTheme = ThemePtr(Name$)
  If *t : ProcedureReturn *t\FontName$ : EndIf
  ProcedureReturn ""
EndProcedure

Procedure.s ThemeColorText(Color)
  CompilerIf #PB_Compiler_Processor = #PB_Processor_x86
    If Color = #RadWhite32 : ProcedureReturn "#FFFFFFFF" : EndIf
  CompilerEndIf
  ProcedureReturn "#" + RSet(Hex(Red(Color)), 2, "0") + RSet(Hex(Green(Color)), 2, "0") + RSet(Hex(Blue(Color)), 2, "0") + RSet(Hex(Alpha(Color)), 2, "0")
EndProcedure

; Guarda el tema Name$ en un archivo de preferencias (texto). Devuelve #True si va bien.
; Usa las preferencias de PureBasic: no debe haber otro archivo de preferencias abierto.
Procedure.i RadThemeSave(Name$, File$)
  Protected *t.RadTheme = ThemePtr(Name$), i
  If *t = 0 Or CreatePreferences(File$) = 0 : ProcedureReturn #False : EndIf
  PreferenceComment("Tema de Radget " + #Radget_Version$)
  PreferenceGroup("Theme")
  WritePreferenceString("Name", Name$)
  WritePreferenceString("Font", *t\FontName$)
  PreferenceGroup("Colors")
  For i = 0 To #RadColor_Count - 1
    WritePreferenceString(ThemeColorKey$(i), ThemeColorText(*t\Color[i]))
  Next
  PreferenceGroup("Values")
  For i = 0 To #RadValue_Count - 1
    WritePreferenceString(ThemeValueKey$(i), StrD(*t\Value[i], 2))
  Next
  ClosePreferences()
  ProcedureReturn #True
EndProcedure

; Carga un tema guardado con RadThemeSave. Name$ = "" usa el nombre guardado en el
; archivo. Lo que falte en el archivo se toma del tema "Light". Devuelve el nombre
; del tema cargado ("" si no se puede leer).
Procedure.s RadThemeLoad(File$, Name$ = "")
  Protected *t.RadTheme, i, c$, Font$
  If OpenPreferences(File$) = 0 : ProcedureReturn "" : EndIf
  PreferenceGroup("Theme")
  If Name$ = "" : Name$ = ReadPreferenceString("Name", "") : EndIf
  If Name$ = "" : Name$ = GetFilePart(File$, #PB_FileSystem_NoExtension) : EndIf
  Font$ = ReadPreferenceString("Font", "")
  If Name$ <> "Light" : RadThemeCopy(Name$, "Light") : EndIf
  *t = ThemePtr(Name$)
  If *t
    PreferenceGroup("Colors")
    For i = 0 To #RadColor_Count - 1
      c$ = ReadPreferenceString(ThemeColorKey$(i), "")
      If Left(c$, 1) = "#" And Len(c$) = 9
        *t\Color[i] = SafeColor(RGBA(Val("$" + Mid(c$, 2, 2)), Val("$" + Mid(c$, 4, 2)), Val("$" + Mid(c$, 6, 2)), Val("$" + Mid(c$, 8, 2))))
      EndIf
    Next
    PreferenceGroup("Values")
    For i = 0 To #RadValue_Count - 1
      *t\Value[i] = ReadPreferenceDouble(ThemeValueKey$(i), *t\Value[i])
    Next
    *t\FontName$ = Font$
    ThemeLoadFont(*t)
  EndIf
  ClosePreferences()
  If *t = 0 : ProcedureReturn "" : EndIf
  ReapplyWindowColors()
  RefreshAll()
  ProcedureReturn Name$
EndProcedure
