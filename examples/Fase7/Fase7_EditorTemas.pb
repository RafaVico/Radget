;==============================================================================
; Radget - Editor de temas (fase 7)
;------------------------------------------------------------------------------
; Edita un tema con vista previa en directo:
;  - Arriba: tema base (Light, Dark o uno cargado), nombre del tema, Cargar,
;    Guardar (archivo de texto, RadThemeSave / RadThemeLoad), Copiar código
;    (código PureBasic que crea el tema) y el tema del propio editor.
;  - Izquierda, "Colores": clic en una muestra para elegir el color.
;    "Valores": radio, bordes, márgenes, tamaño de fuente, estilo de borde y fuente.
;  - Derecha: la mayoría de los gadgets de Radget con el tema que se edita.
;
; Qué comprobar:
;  1. Cada cambio se ve al momento en la vista previa (y solo en ella: el editor
;     usa el tema global).
;  2. Cambiar el tema base pone sus colores y valores en el tema que se edita.
;  3. Guardar y volver a Cargar el archivo deja el tema igual; el nombre del tema
;     cargado aparece en la lista de temas base.
;  4. "Copiar código" deja en el portapapeles código que, pegado en un programa,
;     crea el mismo tema.
;  5. La ventana se puede redimensionar (anclajes).
;  6. Pestaña "Variantes": colores de estado (Correcto, Aviso, Error) con estilos
;     del propio ejemplo, estilos Dashed / Key / Square / Soft, pestañas Pills y
;     Underline, Segment sin caja y con iconos, imágenes y contraseña.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

#Work$ = "EditorTemas_Trabajo"     ; tema que se edita (el nombre real es el del campo Nombre)

Enumeration Windows
  #Win
EndEnumeration

Enumeration Images
  #ImgSample
EndEnumeration

Enumeration Gadgets
  #LblBase
  #Base
  #LblName
  #Name
  #BtnLoad
  #BtnSave
  #BtnCode
  #BtnDark
  #Side
  #ColorArea
  #NumRadius
  #NumBorder
  #NumFocus
  #NumPadX
  #NumPadY
  #NumFontSize
  #LblBorderStyle
  #BorderStyle
  #LblFont
  #FontName
  #BtnFont
  #BtnSysFont
  #FontNote
  #Preview
  #Status
  #FirstSwatch = 100                ; muestras de color: #FirstSwatch + #RadColor_*
EndEnumeration

Global Dim ColorLabel$(#RadColor_Count - 1)
Global Syncing.i                      ; actualizando los controles (no aplicar al tema)

Procedure InitLabels()
  ColorLabel$(#RadColor_WindowBack)      = "Fondo de ventana"
  ColorLabel$(#RadColor_Text)            = "Texto"
  ColorLabel$(#RadColor_TextDisabled)    = "Texto deshabilitado"
  ColorLabel$(#RadColor_Control)         = "Control"
  ColorLabel$(#RadColor_ControlHover)    = "Control (ratón encima)"
  ColorLabel$(#RadColor_ControlPressed)  = "Control (pulsado)"
  ColorLabel$(#RadColor_ControlDisabled) = "Control deshabilitado"
  ColorLabel$(#RadColor_Border)          = "Borde"
  ColorLabel$(#RadColor_BorderHover)     = "Borde (ratón encima)"
  ColorLabel$(#RadColor_BorderDisabled)  = "Borde deshabilitado"
  ColorLabel$(#RadColor_Accent)          = "Acento"
  ColorLabel$(#RadColor_AccentHover)     = "Acento (ratón encima)"
  ColorLabel$(#RadColor_AccentPressed)   = "Acento (pulsado)"
  ColorLabel$(#RadColor_AccentText)      = "Texto sobre acento"
  ColorLabel$(#RadColor_FocusRing)       = "Anillo de foco"
  ColorLabel$(#RadColor_Field)           = "Fondo de campos"
  ColorLabel$(#RadColor_Track)           = "Pista de barras"
  ColorLabel$(#RadColor_Surface)         = "Superficie"
  ColorLabel$(#RadColor_TextMuted)       = "Texto secundario"
  ColorLabel$(#RadColor_Success)         = "Correcto"
  ColorLabel$(#RadColor_Warning)         = "Aviso"
  ColorLabel$(#RadColor_Danger)          = "Error"
EndProcedure

Procedure SetStatus(Text$)
  RadSetGadgetText(#Status, Text$)
EndProcedure

;--- Sincronizar los controles con el tema que se edita --------------------------

Procedure.s ColorHex(Color)
  ProcedureReturn "#" + RSet(Hex(Red(Color)), 2, "0") + RSet(Hex(Green(Color)), 2, "0") + RSet(Hex(Blue(Color)), 2, "0")
EndProcedure

Procedure UpdateSwatch(c)
  Protected Color = RadThemeGetColor(#Work$, c), Text
  ; texto en negro o blanco según la luminosidad del color
  If Red(Color) * 0.299 + Green(Color) * 0.587 + Blue(Color) * 0.114 > 150 : Text = RGB(20, 20, 20) : Else : Text = RGB(245, 245, 245) : EndIf
  RadSetGadgetColor(#FirstSwatch + c, #PB_Gadget_BackColor, RGB(Red(Color), Green(Color), Blue(Color)))
  RadSetGadgetColor(#FirstSwatch + c, #PB_Gadget_FrontColor, Text)
  If Alpha(Color) < 255
    RadSetGadgetText(#FirstSwatch + c, ColorHex(Color) + "  α" + Str(Alpha(Color)))
  Else
    RadSetGadgetText(#FirstSwatch + c, ColorHex(Color))
  EndIf
EndProcedure

Procedure SyncControls()
  Protected c, Font$
  Syncing = #True
  For c = 0 To #RadColor_Count - 1 : UpdateSwatch(c) : Next
  RadSetGadgetValue(#NumRadius,   RadThemeGetValue(#Work$, #RadValue_Radius))
  RadSetGadgetValue(#NumBorder,   RadThemeGetValue(#Work$, #RadValue_BorderWidth))
  RadSetGadgetValue(#NumFocus,    RadThemeGetValue(#Work$, #RadValue_FocusWidth))
  RadSetGadgetValue(#NumPadX,     RadThemeGetValue(#Work$, #RadValue_PaddingX))
  RadSetGadgetValue(#NumPadY,     RadThemeGetValue(#Work$, #RadValue_PaddingY))
  RadSetGadgetValue(#NumFontSize, RadThemeGetValue(#Work$, #RadValue_FontSize))
  RadSetGadgetState(#BorderStyle, RadThemeGetValue(#Work$, #RadValue_BorderStyle))
  Font$ = RadThemeGetFont(#Work$)
  If Font$ = "" : Font$ = "(fuente del sistema)" : EndIf
  RadSetGadgetText(#FontName, Font$)
  Syncing = #False
EndProcedure

; Copia el tema Base$ en el que se edita
Procedure UseBase(Base$)
  RadThemeCopy(#Work$, Base$)
  SyncControls()
EndProcedure

;--- Acciones ------------------------------------------------------------------------

Procedure PickColor(c)
  Protected Old = RadThemeGetColor(#Work$, c), New, a = Alpha(Old)
  New = ColorRequester(RGB(Red(Old), Green(Old), Blue(Old)))
  If New = -1 : ProcedureReturn : EndIf
  ; el selector de GTK puede devolver un punto menos por redondeo (#F0F0F0 ->
  ; #EFEFEF) aunque no se haya tocado: diferencias de 1 se ignoran
  If Abs(Red(New) - Red(Old)) <= 1 And Abs(Green(New) - Green(Old)) <= 1 And Abs(Blue(New) - Blue(Old)) <= 1 : ProcedureReturn : EndIf
  If a = 0 : a = 255 : EndIf                ; se conserva la transparencia que tuviera
  RadThemeSetColor(#Work$, c, RGBA(Red(New), Green(New), Blue(New), a))
  UpdateSwatch(c)
EndProcedure

Procedure SetValue(ValueType, Gadget)
  If Syncing : ProcedureReturn : EndIf
  RadThemeSetValue(#Work$, ValueType, RadGetGadgetValue(Gadget))
EndProcedure

Procedure PickFont()
  Protected Font$ = RadThemeGetFont(#Work$), Size = RadThemeGetValue(#Work$, #RadValue_FontSize)
  If Size <= 0 : Size = 10 : EndIf
  If FontRequester(Font$, Size, 0)
    RadThemeSetFont(#Work$, SelectedFontName())
    RadThemeSetValue(#Work$, #RadValue_FontSize, SelectedFontSize())
    SyncControls()
  EndIf
EndProcedure

Procedure.s ThemeName()
  Protected Name$ = Trim(RadGetGadgetText(#Name))
  If Name$ = "" : Name$ = "MiTema" : EndIf
  ProcedureReturn Name$
EndProcedure

; Código PureBasic que crea el tema
Procedure.s ThemeCode()
  Protected Name$ = ThemeName(), Code$, c, v, Color, Font$ = RadThemeGetFont(#Work$)
  Code$ = "; Tema " + #DQUOTE$ + Name$ + #DQUOTE$ + " (editor de temas de Radget " + #Radget_Version$ + ")" + #LF$
  Code$ = Code$ + "RadThemeCopy(" + #DQUOTE$ + Name$ + #DQUOTE$ + ", " + #DQUOTE$ + "Light" + #DQUOTE$ + ")" + #LF$
  For c = 0 To #RadColor_Count - 1
    Color = RadThemeGetColor(#Work$, c)
    Code$ = Code$ + "RadThemeSetColor(" + #DQUOTE$ + Name$ + #DQUOTE$ + ", #RadColor_" + RadThemeColorName(c) + ", RGBA(" + Str(Red(Color)) + ", " + Str(Green(Color)) + ", " + Str(Blue(Color)) + ", " + Str(Alpha(Color)) + "))" + #LF$
  Next
  For v = 0 To #RadValue_Count - 1
    Code$ = Code$ + "RadThemeSetValue(" + #DQUOTE$ + Name$ + #DQUOTE$ + ", #RadValue_" + RadThemeValueName(v) + ", " + StrD(RadThemeGetValue(#Work$, v), 2) + ")" + #LF$
  Next
  If Font$ <> ""
    Code$ = Code$ + "RadThemeSetFont(" + #DQUOTE$ + Name$ + #DQUOTE$ + ", " + #DQUOTE$ + Font$ + #DQUOTE$ + ")" + #LF$
  EndIf
  Code$ = Code$ + "; RadSetGlobalTheme(" + #DQUOTE$ + Name$ + #DQUOTE$ + ") o RadSetGadgetTheme(#Gadget, " + #DQUOTE$ + Name$ + #DQUOTE$ + ")" + #LF$
  ProcedureReturn Code$
EndProcedure

Procedure AddBase(Name$)
  Protected i
  For i = 0 To RadCountGadgetItems(#Base) - 1
    If RadGetGadgetItemText(#Base, i) = Name$ : RadSetGadgetState(#Base, i) : ProcedureReturn : EndIf
  Next
  RadAddGadgetItem(#Base, -1, Name$)
  RadSetGadgetState(#Base, RadCountGadgetItems(#Base) - 1)
EndProcedure

Procedure SaveTheme()
  Protected File$, Name$ = ThemeName()
  File$ = SaveFileRequester("Guardar tema", Name$ + ".radtheme", "Tema de Radget (*.radtheme)|*.radtheme|Todos (*.*)|*.*", 0)
  If File$ = "" : ProcedureReturn : EndIf
  If GetExtensionPart(File$) = "" : File$ = File$ + ".radtheme" : EndIf
  RadThemeCopy(Name$, #Work$)
  If RadThemeSave(Name$, File$)
    AddBase(Name$)
    SetStatus("Guardado: " + File$)
  Else
    SetStatus("No se ha podido guardar " + File$)
  EndIf
EndProcedure

Procedure LoadTheme()
  Protected File$, Name$
  File$ = OpenFileRequester("Cargar tema", "", "Tema de Radget (*.radtheme)|*.radtheme|Todos (*.*)|*.*", 0)
  If File$ = "" : ProcedureReturn : EndIf
  Name$ = RadThemeLoad(File$)
  If Name$ = ""
    SetStatus("No se ha podido leer " + File$)
    ProcedureReturn
  EndIf
  AddBase(Name$)
  RadSetGadgetText(#Name, Name$)
  UseBase(Name$)
  SetStatus("Cargado: " + File$)
EndProcedure

;--- Vista previa ----------------------------------------------------------------------

Procedure BuildPreview(x, y, w, h)
  Protected g, i, Text$
  RadPanelGadget(#Preview, x, y, w, h)
  RadSetGadgetTheme(#Preview, #Work$)
  RadSetGadgetAnchor(#Preview, #RadAnchor_All)

  ; --- Controles
  RadAddGadgetItem(#Preview, -1, "Controles")
  RadButtonGadget(#PB_Any, 12, 12, 120, 32, "Normal")
  RadButtonGadget(#PB_Any, 140, 12, 120, 32, "Por defecto", #PB_Button_Default)
  g = RadButtonGadget(#PB_Any, 268, 12, 120, 32, "Primary") : RadSetGadgetStyle(g, "Primary")
  g = RadButtonGadget(#PB_Any, 396, 12, 120, 32, "Deshabilitado") : RadDisableGadget(g, #True)
  RadButtonGadget(#PB_Any, 12, 54, 120, 32, "Alternar", #PB_Button_Toggle)
  g = RadButtonGadget(#PB_Any, 140, 54, 120, 32, "Flat") : RadSetGadgetStyle(g, "Flat")
  g = RadButtonGadget(#PB_Any, 268, 54, 120, 32, "Chip Soft") : RadSetGadgetStyle(g, "Chip Soft")
  RadHyperLinkGadget(#PB_Any, 396, 60, 140, 24, "Enlace", #PB_Default)
  g = RadCheckBoxGadget(#PB_Any, 12, 98, 150, 24, "Casilla") : RadSetGadgetState(g, #True)
  g = RadCheckBoxGadget(#PB_Any, 170, 98, 150, 24, "Deshabilitada") : RadDisableGadget(g, #True)
  g = RadToggleGadget(#PB_Any, 330, 98, 180, 24, "Interruptor") : RadSetGadgetState(g, #True)
  RadOptionGadget(#PB_Any, 12, 130, 110, 24, "Opción A")
  g = RadOptionGadget(#PB_Any, 130, 130, 110, 24, "Opción B") : RadSetGadgetState(g, #True)
  RadOptionGadget(#PB_Any, 248, 130, 110, 24, "Opción C")
  g = RadStringGadget(#PB_Any, 12, 166, 250, 30, "", #RadString_ClearButton) : RadSetGadgetPlaceholder(g, "Buscar...")
  RadSpinGadget(#PB_Any, 272, 166, 110, 30, 0, 100, #PB_Spin_Numeric)
  g = RadNumberGadget(#PB_Any, 392, 166, 150, 30, -1000, 1000, 2) : RadSetNumberLabel(g, "X") : RadSetGadgetValue(g, 4)
  g = RadTrackBarGadget(#PB_Any, 12, 208, 250, 30, 0, 100) : RadSetGadgetState(g, 40)
  g = RadProgressBarGadget(#PB_Any, 272, 214, 270, 18, 0, 100) : RadSetGadgetState(g, 65)
  g = RadComboBoxGadget(#PB_Any, 12, 250, 250, 30)
  For i = 1 To 8 : RadAddGadgetItem(g, -1, "Elemento " + Str(i)) : Next
  RadSetGadgetState(g, 0)
  g = RadSegmentGadget(#PB_Any, 272, 250, 270, 30)
  RadAddGadgetItem(g, -1, "Mundo") : RadAddGadgetItem(g, -1, "Local") : RadAddGadgetItem(g, -1, "Vista")
  RadSetGadgetState(g, 0)
  RadFrameGadget(#PB_Any, 12, 294, 530, 130, "Grupo")
  g = RadTextGadget(#PB_Any, 28, 320, 240, 22, "PROPIEDADES") : RadSetGadgetStyle(g, "Caption")
  RadTextGadget(#PB_Any, 28, 344, 240, 22, "Texto normal")
  g = RadTextGadget(#PB_Any, 28, 368, 240, 22, "Texto secundario") : RadSetGadgetStyle(g, "Muted")
  g = RadContainerGadget(#PB_Any, 290, 318, 236, 92, #PB_Container_Flat) : RadSetGadgetStyle(g, "Card")
    RadTextGadget(#PB_Any, 12, 10, 200, 22, "Tarjeta (Card)")
    g = RadButtonGadget(#PB_Any, 12, 44, 100, 30, "Aceptar") : RadSetGadgetStyle(g, "Primary")
  RadCloseGadgetList()

  ; --- Listas
  RadAddGadgetItem(#Preview, -1, "Listas")
  g = RadListViewGadget(#PB_Any, 12, 12, 200, 290)
  For i = 1 To 30 : RadAddGadgetItem(g, -1, "Elemento " + Str(i)) : Next
  RadSetGadgetState(g, 2)
  g = RadListIconGadget(#PB_Any, 222, 12, 440, 290, "Nombre", 160, #PB_ListIcon_CheckBoxes | #PB_ListIcon_GridLines | #PB_ListIcon_FullRowSelect)
  RadAddGadgetColumn(g, 1, "Tipo", 120)
  RadAddGadgetColumn(g, 2, "Tamaño", 100)
  For i = 1 To 30 : RadAddGadgetItem(g, -1, "Recurso " + Str(i) + #LF$ + "Textura" + #LF$ + Str(i * 64) + " KB") : Next
  RadSetGadgetState(g, 1)
  g = RadTreeGadget(#PB_Any, 12, 312, 320, 280)
  For i = 1 To 6
    RadAddGadgetItem(g, -1, "Grupo " + Str(i), 0, 0)
    RadAddGadgetItem(g, -1, "Malla", 0, 1)
    RadAddGadgetItem(g, -1, "Luz", 0, 1)
  Next
  RadSetGadgetItemState(g, 0, #PB_Tree_Expanded)
  RadSetGadgetItemBadge(g, 0, "3")
  RadSetGadgetState(g, 1)
  g = RadScrollBarGadget(#PB_Any, 344, 312, 318, 16, 0, 100, 20)
  g = RadScrollBarGadget(#PB_Any, 646, 340, 16, 252, 0, 100, 20, #PB_ScrollBar_Vertical)

  ; --- Texto y fechas
  RadAddGadgetItem(#Preview, -1, "Texto y fechas")
  g = RadEditorGadget(#PB_Any, 12, 12, 340, 260, #PB_Editor_WordWrap)
  For i = 1 To 20 : Text$ = Text$ + "Línea " + Str(i) + " del editor, con texto para ver el ajuste de línea." + #LF$ : Next
  RadSetGadgetText(g, Text$)
  RadCalendarGadget(#PB_Any, 362, 12, 300, 260)
  RadDateGadget(#PB_Any, 12, 286, 200, 30)
  RadDateGadget(#PB_Any, 222, 286, 200, 30, "%dd/%mm/%yyyy %hh:%ii", 0, #PB_Date_UpDown)

  ; --- Variantes: estilos y formas que no salen en las otras pestañas
  RadAddGadgetItem(#Preview, -1, "Variantes")
  g = RadTextGadget(#PB_Any, 12, 12, 300, 20, "ESTADOS (Correcto, Aviso, Error)") : RadSetGadgetStyle(g, "Caption")
  g = RadButtonGadget(#PB_Any, 12, 36, 110, 28, "Correcto") : RadSetGadgetStyle(g, "Chip EdOk")
  g = RadButtonGadget(#PB_Any, 128, 36, 110, 28, "Aviso") : RadSetGadgetStyle(g, "Chip EdWarn")
  g = RadButtonGadget(#PB_Any, 244, 36, 110, 28, "Error") : RadSetGadgetStyle(g, "Chip EdError")
  g = RadTextGadget(#PB_Any, 370, 40, 290, 22, "Sin errores") : RadSetGadgetStyle(g, "EdOk")

  g = RadTextGadget(#PB_Any, 12, 80, 300, 20, "ESTILOS") : RadSetGadgetStyle(g, "Caption")
  g = RadButtonGadget(#PB_Any, 12, 104, 150, 32, "Dashed") : RadSetGadgetStyle(g, "Dashed")
  g = RadButtonGadget(#PB_Any, 170, 104, 150, 32, "Chip Square") : RadSetGadgetStyle(g, "Chip Square")
  g = RadTextGadget(#PB_Any, 330, 109, 56, 22, "Ctrl S", #PB_Text_Border | #PB_Text_Center) : RadSetGadgetStyle(g, "Key")
  g = RadTextGadget(#PB_Any, 394, 110, 150, 22, "estilo Key") : RadSetGadgetStyle(g, "Muted")
  g = RadContainerGadget(#PB_Any, 12, 146, 300, 56, #PB_Container_Flat) : RadSetGadgetStyle(g, "Card Square")
    RadTextGadget(#PB_Any, 12, 16, 270, 22, "Card Square (esquinas rectas)")
  RadCloseGadgetList()
  g = RadContainerGadget(#PB_Any, 330, 146, 330, 56, #PB_Container_Flat) : RadSetGadgetStyle(g, "Card Soft")
    RadTextGadget(#PB_Any, 12, 16, 300, 22, "Card Soft (superficie teñida)")
  RadCloseGadgetList()

  g = RadTextGadget(#PB_Any, 12, 216, 300, 20, "PESTAÑAS Y SEGMENTOS") : RadSetGadgetStyle(g, "Caption")
  g = RadPanelGadget(#PB_Any, 12, 240, 210, 110)
  RadSetGadgetAttribute(g, #RadPanel_TabStyle, #RadTabs_Pills)
  RadAddGadgetItem(g, -1, "Pills") : RadAddGadgetItem(g, -1, "Otra")
  RadCloseGadgetList()
  g = RadPanelGadget(#PB_Any, 232, 240, 210, 110)
  RadSetGadgetAttribute(g, #RadPanel_TabStyle, #RadTabs_Underline)
  RadAddGadgetItem(g, -1, "Underline") : RadAddGadgetItem(g, -1, "Otra")
  RadCloseGadgetList()
  g = RadSegmentGadget(#PB_Any, 452, 240, 210, 30, #RadSegment_Plain | #RadSegment_Fit | #RadSegment_Subtle)
  RadAddGadgetItem(g, -1, "Nivel1") : RadAddGadgetItem(g, -1, "Nivel2")
  RadSetGadgetState(g, 0) : RadSetGadgetItemBadge(g, 0, "")
  g = RadSegmentGadget(#PB_Any, 452, 280, 210, 30)
  RadAddGadgetItem(g, -1, "Acento") : RadAddGadgetItem(g, -1, "B") : RadAddGadgetItem(g, -1, "C")
  RadSetGadgetState(g, 0)
  g = RadSegmentGadget(#PB_Any, 452, 320, 210, 30, #RadSegment_Subtle | #RadSegment_Tint)
  RadAddGadgetItem(g, -1, "", ImageID(#ImgSample)) : RadAddGadgetItem(g, -1, "Suave", ImageID(#ImgSample))
  RadSetGadgetState(g, 1)

  g = RadTextGadget(#PB_Any, 12, 364, 300, 20, "IMÁGENES") : RadSetGadgetStyle(g, "Caption")
  RadButtonImageGadget(#PB_Any, 12, 388, 56, 56, ImageID(#ImgSample))
  g = RadButtonGadget(#PB_Any, 76, 400, 150, 32, "Con icono") : RadSetGadgetIcon(g, #ImgSample, #RadIcon_Tint)
  g = RadImageGadget(#PB_Any, 236, 388, 56, 56, ImageID(#ImgSample), #PB_Image_Border)
  RadSetGadgetAttribute(g, #RadImage_Fit, #True)
  g = RadStringGadget(#PB_Any, 302, 400, 200, 32, "secreto", #PB_String_Password | #RadString_PasswordToggle)
  RadCloseGadgetList()
EndProcedure

;--- Ventana ---------------------------------------------------------------------------

Procedure BuildWindow()
  Protected c, y, g
  OpenWindow(#Win, 0, 0, 1120, 760, "Radget " + #Radget_Version$ + " - Editor de temas", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_MaximizeGadget | #PB_Window_ScreenCentered)
  WindowBounds(#Win, 1000, 600, #PB_Ignore, #PB_Ignore)
  RadApplyThemeToWindow(#Win)

  ; barra superior
  RadTextGadget(#LblBase, 16, 18, 80, 24, "Tema base")
  RadComboBoxGadget(#Base, 96, 14, 160, 30)
  RadAddGadgetItem(#Base, -1, "Light")
  RadAddGadgetItem(#Base, -1, "Dark")
  RadSetGadgetState(#Base, 0)
  RadTextGadget(#LblName, 270, 18, 60, 24, "Nombre")
  RadStringGadget(#Name, 330, 14, 160, 30, "MiTema")
  RadButtonGadget(#BtnLoad, 504, 14, 100, 30, "Cargar...")
  RadButtonGadget(#BtnSave, 612, 14, 100, 30, "Guardar...")
  RadButtonGadget(#BtnCode, 720, 14, 130, 30, "Copiar código")
  RadButtonGadget(#BtnDark, 964, 14, 140, 30, "Editor oscuro", #PB_Button_Toggle)
  RadSetGadgetAnchor(#BtnDark, #RadAnchor_Right | #RadAnchor_Top)

  ; izquierda: colores y valores
  RadPanelGadget(#Side, 16, 56, 380, 660)
  RadSetGadgetAnchor(#Side, #RadAnchor_Left | #RadAnchor_Top | #RadAnchor_Bottom)
  RadAddGadgetItem(#Side, -1, "Colores")
    RadScrollAreaGadget(#ColorArea, 6, 6, 362, 610, 336, #RadColor_Count * 34 + 12, 34, #PB_ScrollArea_BorderLess)
    RadSetGadgetAnchor(#ColorArea, #RadAnchor_All)
    For c = 0 To #RadColor_Count - 1
      y = 8 + c * 34
      RadTextGadget(#PB_Any, 8, y + 4, 180, 24, ColorLabel$(c))
      RadButtonGadget(#FirstSwatch + c, 190, y, 140, 28, "")
      RadGadgetToolTip(#FirstSwatch + c, "#RadColor_" + RadThemeColorName(c) + " (clic para cambiarlo)")
    Next
    RadCloseGadgetList()
  RadAddGadgetItem(#Side, -1, "Valores")
    RadNumberGadget(#NumRadius, 12, 14, 340, 30, 0, 1000, 0)   : RadSetNumberLabel(#NumRadius, "Radio")
    RadNumberGadget(#NumBorder, 12, 54, 340, 30, 0, 10, 1)     : RadSetNumberLabel(#NumBorder, "Borde")
    RadNumberGadget(#NumFocus, 12, 94, 340, 30, 0, 10, 1)      : RadSetNumberLabel(#NumFocus, "Foco")
    RadNumberGadget(#NumPadX, 12, 134, 340, 30, 0, 50, 0)      : RadSetNumberLabel(#NumPadX, "Margen X")
    RadNumberGadget(#NumPadY, 12, 174, 340, 30, 0, 50, 0)      : RadSetNumberLabel(#NumPadY, "Margen Y")
    RadNumberGadget(#NumFontSize, 12, 214, 340, 30, 0, 48, 0)  : RadSetNumberLabel(#NumFontSize, "Tamaño fuente")
    RadTextGadget(#LblBorderStyle, 12, 262, 340, 22, "Estilo de borde")
    RadSetGadgetStyle(#LblBorderStyle, "Caption")
    RadSegmentGadget(#BorderStyle, 12, 286, 340, 30)
    RadAddGadgetItem(#BorderStyle, -1, "Continuo")
    RadAddGadgetItem(#BorderStyle, -1, "Discontinuo")
    RadAddGadgetItem(#BorderStyle, -1, "Punteado")
    RadTextGadget(#LblFont, 12, 334, 340, 22, "Fuente")
    RadSetGadgetStyle(#LblFont, "Caption")
    RadStringGadget(#FontName, 12, 358, 340, 30, "", #PB_String_ReadOnly)
    RadButtonGadget(#BtnFont, 12, 396, 165, 30, "Elegir fuente...")
    RadButtonGadget(#BtnSysFont, 187, 396, 165, 30, "Fuente del sistema")
    RadTextGadget(#FontNote, 12, 436, 340, 66, "El tamaño solo se aplica con una fuente elegida; con la del sistema se usa su tamaño.", #PB_Text_Center)
    RadSetGadgetStyle(#FontNote, "Muted")
  RadCloseGadgetList()

  ; derecha: vista previa
  BuildPreview(408, 56, 696, 660)

  RadTextGadget(#Status, 16, 724, 1088, 24, "Clic en una muestra de color para cambiarlo.")
  RadSetGadgetStyle(#Status, "Muted")
  RadSetGadgetAnchor(#Status, #RadAnchor_Left | #RadAnchor_Right | #RadAnchor_Bottom)
EndProcedure

;--- Programa --------------------------------------------------------------------------

Define Event, Gadget, Type

InitLabels()

; estilos de la vista previa para los colores de estado (Correcto, Aviso, Error)
RadStyleSetColorRef("EdOk", #RadColor_Text, #RadColor_Success)
RadStyleSetColorRef("EdOk", #RadColor_Border, #RadColor_Success)
RadStyleSetColorMix("EdOk", #RadColor_Control, #RadColor_Success, #RadColor_Control, 16)
RadStyleSetColorRef("EdWarn", #RadColor_Text, #RadColor_Warning)
RadStyleSetColorRef("EdWarn", #RadColor_Border, #RadColor_Warning)
RadStyleSetColorMix("EdWarn", #RadColor_Control, #RadColor_Warning, #RadColor_Control, 16)
RadStyleSetColorRef("EdError", #RadColor_Text, #RadColor_Danger)
RadStyleSetColorRef("EdError", #RadColor_Border, #RadColor_Danger)
RadStyleSetColorMix("EdError", #RadColor_Control, #RadColor_Danger, #RadColor_Control, 16)

; imagen de muestra (el cuadrado blanco se tiñe con #RadIcon_Tint en el botón con icono)
If CreateImage(#ImgSample, 48, 48, 32, #PB_Image_Transparent) And StartVectorDrawing(ImageVectorOutput(#ImgSample))
  VectorSourceColor(RGBA(90, 150, 230, 255))
  AddPathCircle(24, 24, 18) : FillPath()
  VectorSourceColor(RGBA(255, 255, 255, 255))
  AddPathBox(15, 15, 18, 18) : FillPath()
  StopVectorDrawing()
EndIf

RadThemeCopy(#Work$, "Light")
BuildWindow()
SyncControls()

Repeat
  Event = WaitWindowEvent()
  If Event = #PB_Event_CloseWindow : Break : EndIf
  If Event <> #PB_Event_Gadget : Continue : EndIf
  Type = RadEventType()
  If Type = #RadEventType_Ignored : Continue : EndIf
  Gadget = EventGadget()

  If Gadget >= #FirstSwatch And Gadget < #FirstSwatch + #RadColor_Count
    If Type = #PB_EventType_LeftClick : PickColor(Gadget - #FirstSwatch) : EndIf
    Continue
  EndIf

  Select Gadget
    Case #Base
      If Type = #PB_EventType_Change
        UseBase(RadGetGadgetText(#Base))
        SetStatus("Tema base: " + RadGetGadgetText(#Base))
      EndIf
    Case #NumRadius   : If Type = #PB_EventType_Change : SetValue(#RadValue_Radius, Gadget) : EndIf
    Case #NumBorder   : If Type = #PB_EventType_Change : SetValue(#RadValue_BorderWidth, Gadget) : EndIf
    Case #NumFocus    : If Type = #PB_EventType_Change : SetValue(#RadValue_FocusWidth, Gadget) : EndIf
    Case #NumPadX     : If Type = #PB_EventType_Change : SetValue(#RadValue_PaddingX, Gadget) : EndIf
    Case #NumPadY     : If Type = #PB_EventType_Change : SetValue(#RadValue_PaddingY, Gadget) : EndIf
    Case #NumFontSize : If Type = #PB_EventType_Change : SetValue(#RadValue_FontSize, Gadget) : EndIf
    Case #BorderStyle
      If Type = #PB_EventType_Change And Syncing = #False
        RadThemeSetValue(#Work$, #RadValue_BorderStyle, RadGetGadgetState(#BorderStyle))
      EndIf
    Case #BtnFont    : If Type = #PB_EventType_LeftClick : PickFont() : EndIf
    Case #BtnSysFont
      If Type = #PB_EventType_LeftClick : RadThemeSetFont(#Work$, "") : SyncControls() : EndIf
    Case #BtnLoad : If Type = #PB_EventType_LeftClick : LoadTheme() : EndIf
    Case #BtnSave : If Type = #PB_EventType_LeftClick : SaveTheme() : EndIf
    Case #BtnCode
      If Type = #PB_EventType_LeftClick
        SetClipboardText(ThemeCode())
        SetStatus("Código del tema " + #DQUOTE$ + ThemeName() + #DQUOTE$ + " copiado al portapapeles.")
      EndIf
    Case #BtnDark
      If Type = #PB_EventType_LeftClick
        If RadGetGadgetState(#BtnDark) : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
      EndIf
  EndSelect
ForEver
; IDE Options = PureBasic 6.50 beta 4 (Linux - x64)
; Folding = ---
; Optimizer
; EnableXP
; DPIAware