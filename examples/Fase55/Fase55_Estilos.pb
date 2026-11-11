;==============================================================================
; Radget - Prueba de estilos y fondos heredados (fase 5.5, parte A)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar:
;  1. Fondo heredado: dentro de las tarjetas ("Card") las casillas, opciones,
;     textos, el interruptor y las esquinas de los botones usan el fondo de la
;     tarjeta, sin rectángulos del color de la ventana.
;  2. Estilos de botón: normal, Primary, Flat (sin fondo hasta pasar el ratón),
;     Soft (teñido), Chip (pastilla), "Chip Soft" (dos estilos a la vez) y
;     Dashed (borde discontinuo).
;  3. Textos: Caption (título de sección), Muted (secundario), "Ok" (estilo
;     propio creado en el programa con el color Success del tema).
;  4. Campos con fuente monoespaciada (estilo "Mono", propio).
;  5. "Cambiar tema" alterna entre dos temas propios (oscuro y claro, ambos
;     con acento naranja): los estilos se adaptan solos al tema.
;  6. "Esquinas rectas" pone el radio del tema a 0 (las tarjetas siguen con su
;     radio, porque el estilo Card lo fija).
;  7. La pestaña del Panel y el ScrollArea dentro de la tarjeta toman su fondo.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #Title
  #Subtitle
  #CardT
  #CapT
  #LblPos
  #PosX
  #PosY
  #PosZ
  #ChkShadow
  #OptA
  #OptB
  #CardB
  #CapB
  #ChkActive
  #LblSpeed
  #Speed
  #Toggle
  #Buttons
  #BtnNormal
  #BtnPrimary
  #BtnFlat
  #BtnSoft
  #BtnChip
  #BtnChipSoft
  #BtnDashed
  #Status
  #Panel
  #PTxt
  #PChk
  #Scroll
  #BtnTheme
  #BtnSquare
  #BtnDisable
EndEnumeration

Define Event, Gadget, Type, i, Mono$, Card3

; --- temas propios: oscuro y claro con acento naranja ---
RadThemeCopy("Editor", "Dark")
RadThemeSetColor("Editor", #RadColor_WindowBack,     RGB(22, 24, 28))
RadThemeSetColor("Editor", #RadColor_Surface,        RGB(22, 24, 28))
RadThemeSetColor("Editor", #RadColor_Control,        RGB(33, 36, 42))
RadThemeSetColor("Editor", #RadColor_ControlHover,   RGB(42, 46, 53))
RadThemeSetColor("Editor", #RadColor_ControlPressed, RGB(28, 30, 35))
RadThemeSetColor("Editor", #RadColor_Field,          RGB(26, 28, 33))
RadThemeSetColor("Editor", #RadColor_Border,         RGB(48, 52, 60))
RadThemeSetColor("Editor", #RadColor_BorderHover,    RGB(70, 76, 88))
RadThemeSetColor("Editor", #RadColor_Accent,         RGB(245, 166, 35))
RadThemeSetColor("Editor", #RadColor_AccentHover,    RGB(250, 184, 70))
RadThemeSetColor("Editor", #RadColor_AccentPressed,  RGB(220, 145, 25))
RadThemeSetColor("Editor", #RadColor_AccentText,     RGB(25, 20, 10))
RadThemeSetColor("Editor", #RadColor_FocusRing,      RGB(245, 166, 35))
RadThemeSetColor("Editor", #RadColor_TextMuted,      RGB(140, 146, 158))

RadThemeCopy("EditorLight", "Light")
RadThemeSetColor("EditorLight", #RadColor_Accent,        RGB(225, 135, 10))
RadThemeSetColor("EditorLight", #RadColor_AccentHover,   RGB(240, 150, 25))
RadThemeSetColor("EditorLight", #RadColor_AccentPressed, RGB(200, 115, 5))
RadThemeSetColor("EditorLight", #RadColor_FocusRing,     RGB(225, 135, 10))

; --- estilos propios ---
RadStyleSetColorRef("Ok", #RadColor_Text, #RadColor_Success)    ; texto verde de estado
CompilerSelect #PB_Compiler_OS
  CompilerCase #PB_OS_Windows : Mono$ = "Consolas"
  CompilerCase #PB_OS_MacOS   : Mono$ = "Menlo"
  CompilerDefault             : Mono$ = "DejaVu Sans Mono"
CompilerEndSelect
RadStyleSetFont("Mono", Mono$)
RadStyleSetValue("Mono", #RadValue_FontSize, 10)

RadSetGlobalTheme("Editor")

OpenWindow(#Win, 0, 0, 760, 560, "Radget " + #Radget_Version$ + " - Estilos", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadTextGadget(#Title, 16, 12, 400, 24, "Molino")
RadTextGadget(#Subtitle, 16, 36, 400, 20, "Entidad · id 9 · en el bloque Pueblo")
RadSetGadgetStyle(#Subtitle, "Muted")

; --- tarjeta 1: transformación ---
RadContainerGadget(#CardT, 16, 66, 350, 190)
  RadSetGadgetStyle(#CardT, "Card")
  RadTextGadget(#CapT, 14, 10, 300, 20, "TRANSFORMACIÓN")
  RadSetGadgetStyle(#CapT, "Caption")
  RadTextGadget(#LblPos, 14, 42, 70, 26, "Posición")
  RadStringGadget(#PosX, 90, 40, 80, 28, "4.00")
  RadStringGadget(#PosY, 176, 40, 80, 28, "0.00")
  RadStringGadget(#PosZ, 262, 40, 80, 28, "-2.00")
  RadSetGadgetStyle(#PosX, "Mono") : RadSetGadgetStyle(#PosY, "Mono") : RadSetGadgetStyle(#PosZ, "Mono")
  RadCheckBoxGadget(#ChkShadow, 14, 82, 250, 24, "Proyecta sombra")
  RadSetGadgetState(#ChkShadow, #True)
  RadOptionGadget(#OptA, 14, 114, 150, 24, "Cuerpo estático")
  RadOptionGadget(#OptB, 170, 114, 150, 24, "Cuerpo dinámico")
  RadSetGadgetState(#OptA, #True)
  RadTextGadget(#PB_Any, 14, 148, 320, 30, "Texto con borde dentro de la tarjeta", #PB_Text_Border)
RadCloseGadgetList()

; --- tarjeta 2: teñida (Card Soft) ---
RadContainerGadget(#CardB, 16, 268, 350, 150)
  RadSetGadgetStyle(#CardB, "Card Soft")
  RadTextGadget(#CapB, 14, 10, 200, 22, "Rotador")
  RadCheckBoxGadget(#ChkActive, 250, 10, 90, 24, "Activo")
  RadSetGadgetState(#ChkActive, #True)
  RadTextGadget(#LblSpeed, 14, 46, 100, 24, "Velocidad °/s")
  RadTrackBarGadget(#Speed, 120, 42, 216, 30, 0, 360)
  RadSetGadgetState(#Speed, 180)
  RadToggleGadget(#Toggle, 14, 90, 200, 30, "Eje Z")
RadCloseGadgetList()

; --- botones ---
RadTextGadget(#Buttons, 390, 66, 350, 20, "BOTONES")
RadSetGadgetStyle(#Buttons, "Caption")
RadButtonGadget(#BtnNormal,  390,  92, 110, 32, "Normal")
RadButtonGadget(#BtnPrimary, 510,  92, 110, 32, "Ejecutar")
RadButtonGadget(#BtnFlat,    630,  92, 110, 32, "Flat")
RadButtonGadget(#BtnSoft,    390, 134, 110, 32, "Soft")
RadButtonGadget(#BtnChip,    510, 134, 110, 28, "Brújula")
RadButtonGadget(#BtnChipSoft,630, 134, 110, 28, "Cuerpo estático", #PB_Button_Toggle)
RadButtonGadget(#BtnDashed,  390, 176, 350, 34, "+  Añadir comportamiento")
RadSetGadgetStyle(#BtnPrimary,  "Primary")
RadSetGadgetStyle(#BtnFlat,     "Flat")
RadSetGadgetStyle(#BtnSoft,     "Soft")
RadSetGadgetStyle(#BtnChip,     "Chip")
RadSetGadgetStyle(#BtnChipSoft, "Chip Soft")
RadSetGadgetStyle(#BtnDashed,   "Dashed Soft")

RadTextGadget(#Status, 390, 222, 350, 22, "● Comportamientos: 10, sin errores")
RadSetGadgetStyle(#Status, "Ok")

; --- panel y scrollarea dentro de una tarjeta ---
Card3 = RadContainerGadget(#PB_Any, 390, 254, 350, 164)
  RadSetGadgetStyle(Card3, "Card")
  RadPanelGadget(#Panel, 10, 10, 160, 144)
    RadAddGadgetItem(#Panel, -1, "Escena")
      RadTextGadget(#PTxt, 8, 8, 140, 22, "Dentro del panel")
      RadCheckBoxGadget(#PChk, 8, 36, 140, 24, "Casilla")
    RadAddGadgetItem(#Panel, -1, "Prefabs")
  RadCloseGadgetList()
  RadScrollAreaGadget(#Scroll, 180, 10, 160, 144, 300, 400, 10)
    For i = 0 To 5
      RadButtonGadget(#PB_Any, 8, 8 + i * 44, 200, 36, "Recurso " + Str(i + 1))
    Next
  RadCloseGadgetList()
RadCloseGadgetList()

; --- controles de la prueba ---
RadButtonGadget(#BtnTheme,   16, 440, 160, 32, "Cambiar tema")
RadButtonGadget(#BtnSquare, 186, 440, 160, 32, "Esquinas rectas", #PB_Button_Toggle)
RadButtonGadget(#BtnDisable,356, 440, 160, 32, "Deshabilitar tarjetas", #PB_Button_Toggle)
RadTextGadget(#PB_Any, 16, 486, 728, 60, "Los estilos solo cambian lo que definen; el resto viene del tema activo. Varios estilos se combinan separándolos con espacios, por ejemplo Chip Soft.")

Repeat
  Event = WaitWindowEvent()
  If Event = #PB_Event_Gadget
    Gadget = EventGadget()
    Type   = RadEventType()
    If Type = #RadEventType_Ignored : Continue : EndIf
    Select Gadget
      Case #BtnTheme
        If RadGetGlobalTheme() = "Editor" : RadSetGlobalTheme("EditorLight") : Else : RadSetGlobalTheme("Editor") : EndIf
        RadApplyThemeToWindow(#Win)
      Case #BtnSquare
        If RadGetGadgetState(#BtnSquare) : i = 0 : Else : i = 5 : EndIf
        RadThemeSetValue("Editor", #RadValue_Radius, i)
        RadThemeSetValue("EditorLight", #RadValue_Radius, i)
      Case #BtnDisable
        RadDisableGadget(#CardT, RadGetGadgetState(#BtnDisable))
        RadDisableGadget(#CardB, RadGetGadgetState(#BtnDisable))
    EndSelect
  EndIf
Until Event = #PB_Event_CloseWindow
