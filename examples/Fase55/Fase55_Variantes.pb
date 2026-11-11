;==============================================================================
; Radget - Prueba de las variantes (fase 5.5, parte C)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar:
;  1. RadSegmentGadget (botones agrupados):
;     - "Mundo | Local" con #RadSegment_Subtle (elegido con tono suave).
;     - Herramientas solo con icono (#RadSegment_Tint | #RadSegment_Fit).
;     - "Recursos | Registro | Consola" con el acento (por defecto).
;     Clic, y con el foco (Tab) flechas Izquierda/Derecha, Inicio/Fin. Change en el log.
;  2. Panel con pestañas en forma de pastilla y de subrayado ("Forma de pestañas"
;     cambia entre las tres). Las inactivas, con texto secundario.
;  3. RadNumberGadget X / Y / Z con etiqueta de color y fuente monoespaciada:
;     - escribir un valor y pulsar Intro o salir (Change); Escape lo deshace;
;     - arrastrar la etiqueta X/Y/Z en horizontal (Mayús: x0.1, Ctrl: x10);
;     - rueda y flechas arriba/abajo;
;     - límites: X entre -100 y 100.
;  4. TrackBar fino con el valor a la derecha (#RadTrackBar_Thin, _ShowValue).
;  5. "Deshabilitar" y "Cambiar tema".
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Images
  #ImgMove
  #ImgRotate
  #ImgScale
EndEnumeration

Enumeration Gadgets
  #SegSpace
  #SegTools
  #SegTabs
  #Panel
  #BtnTabStyle
  #CapT
  #LblPos
  #PosX
  #PosY
  #PosZ
  #LblRot
  #RotY
  #LblSpeed
  #Speed
  #BtnDisable
  #BtnTheme
  #Log
EndEnumeration

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Procedure MakeIcons()
  Protected White = RGBA(255, 255, 255, 255)
  CreateImage(#ImgMove, 32, 32, 32, #PB_Image_Transparent)
  If StartVectorDrawing(ImageVectorOutput(#ImgMove))
    VectorSourceColor(White)
    MovePathCursor(16, 4) : AddPathLine(16, 28) : MovePathCursor(4, 16) : AddPathLine(28, 16)
    StrokePath(3, #PB_Path_RoundEnd)
    MovePathCursor(16, 2) : AddPathLine(11, 8) : AddPathLine(21, 8) : ClosePath()
    MovePathCursor(16, 30) : AddPathLine(11, 24) : AddPathLine(21, 24) : ClosePath()
    MovePathCursor(2, 16) : AddPathLine(8, 11) : AddPathLine(8, 21) : ClosePath()
    MovePathCursor(30, 16) : AddPathLine(24, 11) : AddPathLine(24, 21) : ClosePath()
    FillPath()
    StopVectorDrawing()
  EndIf
  CreateImage(#ImgRotate, 32, 32, 32, #PB_Image_Transparent)
  If StartVectorDrawing(ImageVectorOutput(#ImgRotate))
    VectorSourceColor(White)
    AddPathCircle(16, 16, 10, 40, 330) : StrokePath(3.5, #PB_Path_RoundEnd)
    MovePathCursor(27, 6) : AddPathLine(27, 15) : AddPathLine(18, 13) : ClosePath() : FillPath()
    StopVectorDrawing()
  EndIf
  CreateImage(#ImgScale, 32, 32, 32, #PB_Image_Transparent)
  If StartVectorDrawing(ImageVectorOutput(#ImgScale))
    VectorSourceColor(White)
    AddPathBox(5, 13, 14, 14) : StrokePath(3)
    MovePathCursor(15, 17) : AddPathLine(26, 6) : StrokePath(3, #PB_Path_RoundEnd)
    MovePathCursor(18, 5) : AddPathLine(27, 5) : AddPathLine(27, 14) : StrokePath(3, #PB_Path_RoundEnd | #PB_Path_RoundCorner)
    StopVectorDrawing()
  EndIf
EndProcedure

Define Event, Gadget, Type, i, Mono$, TabStyle

MakeIcons()

RadThemeCopy("Editor", "Dark")
RadThemeSetColor("Editor", #RadColor_WindowBack, RGB(22, 24, 28))
RadThemeSetColor("Editor", #RadColor_Surface,    RGB(22, 24, 28))
RadThemeSetColor("Editor", #RadColor_Control,    RGB(33, 36, 42))
RadThemeSetColor("Editor", #RadColor_Field,      RGB(26, 28, 33))
RadThemeSetColor("Editor", #RadColor_Border,     RGB(48, 52, 60))
RadThemeSetColor("Editor", #RadColor_Accent,     RGB(245, 166, 35))
RadThemeSetColor("Editor", #RadColor_AccentHover, RGB(250, 184, 70))
RadThemeSetColor("Editor", #RadColor_AccentPressed, RGB(220, 145, 25))
RadThemeSetColor("Editor", #RadColor_AccentText, RGB(25, 20, 10))
RadThemeSetColor("Editor", #RadColor_FocusRing,  RGB(245, 166, 35))
RadSetGlobalTheme("Editor")

CompilerSelect #PB_Compiler_OS
  CompilerCase #PB_OS_Windows : Mono$ = "Consolas"
  CompilerCase #PB_OS_MacOS   : Mono$ = "Menlo"
  CompilerDefault             : Mono$ = "DejaVu Sans Mono"
CompilerEndSelect
RadStyleSetFont("Mono", Mono$)
RadStyleSetValue("Mono", #RadValue_FontSize, 10)

OpenWindow(#Win, 0, 0, 760, 560, "Radget " + #Radget_Version$ + " - Variantes", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

; botones agrupados
RadSegmentGadget(#SegSpace, 16, 16, 150, 30, #RadSegment_Subtle)
RadAddGadgetItem(#SegSpace, -1, "Mundo")
RadAddGadgetItem(#SegSpace, -1, "Local")
RadSetGadgetState(#SegSpace, 0)

RadSegmentGadget(#SegTools, 180, 16, 110, 30, #RadSegment_Tint | #RadSegment_Subtle)
RadAddGadgetItem(#SegTools, -1, "", ImageID(#ImgMove))
RadAddGadgetItem(#SegTools, -1, "", ImageID(#ImgRotate))
RadAddGadgetItem(#SegTools, -1, "", ImageID(#ImgScale))
RadSetGadgetState(#SegTools, 0)

RadSegmentGadget(#SegTabs, 304, 16, 300, 30, #RadSegment_Fit)
RadAddGadgetItem(#SegTabs, -1, "Recursos")
RadAddGadgetItem(#SegTabs, -1, "Registro")
RadAddGadgetItem(#SegTabs, -1, "Consola del juego")
RadSetGadgetState(#SegTabs, 0)

; panel con otras formas de pestaña
RadPanelGadget(#Panel, 16, 64, 300, 170)
  RadAddGadgetItem(#Panel, -1, "Escena")
    RadTextGadget(#PB_Any, 10, 10, 260, 22, "Contenido de Escena")
  RadAddGadgetItem(#Panel, -1, "Prefabs")
    RadTextGadget(#PB_Any, 10, 10, 260, 22, "Contenido de Prefabs")
RadCloseGadgetList()
RadSetGadgetAttribute(#Panel, #RadPanel_TabStyle, #RadTabs_Pills)
TabStyle = #RadTabs_Pills
RadButtonGadget(#BtnTabStyle, 16, 242, 300, 32, "Forma de pestañas: pastillas")

; campos numéricos
RadTextGadget(#CapT, 340, 64, 400, 20, "TRANSFORMACIÓN")
RadSetGadgetStyle(#CapT, "Caption")
RadTextGadget(#LblPos, 340, 94, 70, 28, "Posición")
RadNumberGadget(#PosX, 412, 92, 106, 28, -100, 100, 2)
RadNumberGadget(#PosY, 524, 92, 106, 28, -1000, 1000, 2)
RadNumberGadget(#PosZ, 636, 92, 106, 28, -1000, 1000, 2)
RadSetNumberLabel(#PosX, "X", RGB(240, 90, 90))
RadSetNumberLabel(#PosY, "Y", RGB(110, 200, 110))
RadSetNumberLabel(#PosZ, "Z", RGB(100, 150, 240))
RadSetGadgetValue(#PosX, 4) : RadSetGadgetValue(#PosZ, -2)
RadTextGadget(#LblRot, 340, 130, 70, 28, "Rotación")
RadNumberGadget(#RotY, 412, 128, 106, 28, 0, 360, 1)
RadSetNumberLabel(#RotY, "Y", RGB(110, 200, 110))
RadSetNumberStep(#RotY, 1)
RadSetGadgetValue(#RotY, 45)
For i = #PosX To #RotY
  If i <> #LblRot : RadSetGadgetStyle(i, "Mono") : EndIf
Next

RadTextGadget(#LblSpeed, 340, 172, 110, 28, "Velocidad °/s")
RadTrackBarGadget(#Speed, 452, 168, 290, 30, 0, 360)
RadSetGadgetAttribute(#Speed, #RadTrackBar_Thin, #True)
RadSetGadgetAttribute(#Speed, #RadTrackBar_ShowValue, #True)
RadSetGadgetState(#Speed, 180)

RadButtonGadget(#BtnDisable, 340, 242, 190, 32, "Deshabilitar", #PB_Button_Toggle)
RadButtonGadget(#BtnTheme,   540, 242, 202, 32, "Cambiar tema")

ListViewGadget(#Log, 16, 290, 728, 254)

Repeat
  Event = WaitWindowEvent()
  If Event = #PB_Event_Gadget
    Gadget = EventGadget()
    Type   = RadEventType()
    If Gadget = #Log Or Type = #RadEventType_Ignored : Continue : EndIf
    Select Gadget
      Case #SegSpace, #SegTools, #SegTabs
        AddLog("Segment " + Str(Gadget) + ": Change  estado = " + Str(RadGetGadgetState(Gadget)) + "  texto = '" + RadGetGadgetText(Gadget) + "'")
      Case #Panel
        AddLog("Panel: Change  pestaña = " + Str(RadGetGadgetState(#Panel)))
      Case #PosX, #PosY, #PosZ, #RotY
        Select Type
          Case #PB_EventType_Change    : AddLog("Número " + Str(Gadget) + ": Change  valor = " + StrD(RadGetGadgetValue(Gadget), 2) + "  estado = " + Str(RadGetGadgetState(Gadget)))
          Case #PB_EventType_Focus     : AddLog("Número " + Str(Gadget) + ": Focus")
          Case #PB_EventType_LostFocus : AddLog("Número " + Str(Gadget) + ": LostFocus")
        EndSelect
      Case #Speed
        AddLog("TrackBar: Change  " + Str(RadGetGadgetState(#Speed)))
      Case #BtnTabStyle
        TabStyle = (TabStyle + 1) % 3
        RadSetGadgetAttribute(#Panel, #RadPanel_TabStyle, TabStyle)
        Select TabStyle
          Case #RadTabs_Classic   : RadSetGadgetText(#BtnTabStyle, "Forma de pestañas: clásica")
          Case #RadTabs_Pills     : RadSetGadgetText(#BtnTabStyle, "Forma de pestañas: pastillas")
          Case #RadTabs_Underline : RadSetGadgetText(#BtnTabStyle, "Forma de pestañas: subrayado")
        EndSelect
      Case #BtnDisable
        For i = #SegSpace To #Speed
          If i <> #BtnTabStyle : RadDisableGadget(i, RadGetGadgetState(#BtnDisable)) : EndIf
        Next
      Case #BtnTheme
        If RadGetGlobalTheme() = "Editor" : RadSetGlobalTheme("Light") : Else : RadSetGlobalTheme("Editor") : EndIf
        RadApplyThemeToWindow(#Win)
    EndSelect
  EndIf
Until Event = #PB_Event_CloseWindow
