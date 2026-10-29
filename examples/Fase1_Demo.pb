;==============================================================================
; Radget - Demostración de la fase 1
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar:
;  1. Todos los gadgets se ven bien en tema claro y oscuro ("Cambiar tema").
;  2. Tab recorre: botones, casillas, toggles, enlace... En cada grupo de
;     opciones entra solo en la seleccionada; las flechas cambian la opción.
;  3. Los dos grupos de opciones son independientes.
;  4. CheckBox de tres estados: empieza en intermedio; al pulsar pasa a marcado.
;  5. El marco no tapa las opciones que tiene dentro (se pueden pulsar).
;  6. ButtonImage: el de la izquierda recibe el NÚMERO de imagen (se ve a su
;     tamaño); el de la derecha recibe ImageID (se ajusta a un cuadrado).
;  7. "+10 %" hace avanzar las dos barras de progreso.
;  8. "Deshabilitar" deshabilita/habilita todo lo de la columna central.
;  9. El log solo muestra los eventos que daría el gadget estándar.
;==============================================================================

EnableExplicit

XIncludeFile "../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Images
  #ImgIcon
  #ImgIconPressed
EndEnumeration

Enumeration Gadgets
  ; columna izquierda
  #BtnNormal
  #BtnDefault
  #BtnToggle
  #BtnMulti
  #BtnImgNum
  #BtnImgID
  #BtnTheme
  ; columna central
  #FrmOptions
  #OptA
  #OptB
  #OptC
  #TxtSize
  #OptSmall
  #OptBig
  #ChkNormal
  #ChkThree
  #ChkDisabled
  #TglWifi
  #TglLeft
  #BtnDisableAll
  ; columna derecha
  #TxtLong
  #TxtCenter
  #Link
  #Progress
  #ProgressV
  #BtnStep
  #Log
EndEnumeration

Global NewMap Names.s()

Procedure Named(Gadget, Name$)
  Names(Str(Gadget)) = Name$
EndProcedure

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

; Icono de prueba dibujado por código (32x32 con transparencia)
Procedure MakeIcon(Image, Color)
  If CreateImage(Image, 32, 32, 32, #PB_Image_Transparent)
    If StartVectorDrawing(ImageVectorOutput(Image))
      AddPathCircle(16, 16, 14)
      VectorSourceColor(Color)
      FillPath()
      MovePathCursor(9, 17) : AddPathLine(14, 22) : AddPathLine(23, 11)
      VectorSourceColor(RGBA(255, 255, 255, 255))
      StrokePath(3.5, #PB_Path_RoundEnd | #PB_Path_RoundCorner)
      StopVectorDrawing()
    EndIf
  EndIf
EndProcedure

MakeIcon(#ImgIcon,        RGBA(230, 120, 30, 255))
MakeIcon(#ImgIconPressed, RGBA(30, 150, 80, 255))

OpenWindow(#Win, 0, 0, 760, 560, "Radget " + #Radget_Version$ + " - Fase 1", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

;--- Columna izquierda: botones ---------------------------------------------------
RadButtonGadget(#BtnNormal,  10,  10, 220, 32, "Botón normal")                         : Named(#BtnNormal, "Botón normal")
RadButtonGadget(#BtnDefault, 10,  50, 220, 32, "Botón por defecto", #PB_Button_Default) : Named(#BtnDefault, "Botón por defecto")
RadButtonGadget(#BtnToggle,  10,  90, 220, 32, "Toggle", #PB_Button_Toggle)           : Named(#BtnToggle, "Toggle")
RadButtonGadget(#BtnMulti,   10, 130, 220, 52, "Botón multilínea con un texto largo que no cabe en una sola línea", #PB_Button_MultiLine)
Named(#BtnMulti, "Multilínea")
RadButtonImageGadget(#BtnImgNum, 10, 192, 56, 56, #ImgIcon)                            : Named(#BtnImgNum, "Imagen (número)")
RadSetGadgetAttribute(#BtnImgNum, #PB_Button_PressedImage, #ImgIconPressed)
RadButtonImageGadget(#BtnImgID,  76, 192, 56, 56, ImageID(#ImgIcon), #PB_Button_Toggle) : Named(#BtnImgID, "Imagen (ImageID, toggle)")
RadSetGadgetAttribute(#BtnImgID, #PB_Button_PressedImage, ImageID(#ImgIconPressed))
RadButtonGadget(#BtnTheme,   10, 330, 220, 36, "Cambiar tema", #PB_Button_Default)    : Named(#BtnTheme, "Cambiar tema")

;--- Columna central: opciones, casillas, toggles ----------------------------------
RadFrameGadget(#FrmOptions, 250, 10, 240, 118, "Opciones")
RadOptionGadget(#OptA, 262,  36, 216, 26, "Primera opción")                           : Named(#OptA, "Opción A")
RadOptionGadget(#OptB, 262,  64, 216, 26, "Segunda opción")                           : Named(#OptB, "Opción B")
RadOptionGadget(#OptC, 262,  92, 216, 26, "Tercera opción")                           : Named(#OptC, "Opción C")
RadSetGadgetState(#OptB, 1)

RadTextGadget(#TxtSize, 250, 140, 70, 22, "Tamaño:")
RadOptionGadget(#OptSmall, 320, 138, 80, 26, "Pequeño")                               : Named(#OptSmall, "Pequeño")
RadOptionGadget(#OptBig,   400, 138, 90, 26, "Grande")                                : Named(#OptBig, "Grande")
RadSetGadgetState(#OptSmall, 1)

RadCheckBoxGadget(#ChkNormal,   250, 176, 240, 26, "Casilla normal")                  : Named(#ChkNormal, "Casilla normal")
RadCheckBoxGadget(#ChkThree,    250, 204, 240, 26, "Tres estados", #PB_CheckBox_ThreeState) : Named(#ChkThree, "Tres estados")
RadSetGadgetState(#ChkThree, #PB_Checkbox_Inbetween)
RadCheckBoxGadget(#ChkDisabled, 250, 232, 240, 26, "Casilla deshabilitada")
RadSetGadgetState(#ChkDisabled, #PB_Checkbox_Checked)
RadDisableGadget(#ChkDisabled, #True)

RadToggleGadget(#TglWifi, 250, 266, 240, 28, "Wi-Fi")                                 : Named(#TglWifi, "Wi-Fi")
RadSetGadgetState(#TglWifi, 1)
RadToggleGadget(#TglLeft, 250, 298, 240, 28, "Texto a la izquierda", #RadToggle_TextLeft) : Named(#TglLeft, "Toggle izquierda")

RadButtonGadget(#BtnDisableAll, 250, 330, 240, 36, "Deshabilitar", #PB_Button_Toggle) : Named(#BtnDisableAll, "Deshabilitar")

;--- Columna derecha: texto, enlace, progreso -------------------------------------
RadTextGadget(#TxtLong, 510, 10, 240, 96, "Texto con borde que se parte en varias líneas automáticamente." + #LF$ + "Y respeta los saltos de línea.", #PB_Text_Border)
RadTextGadget(#TxtCenter, 510, 114, 240, 22, "Texto centrado", #PB_Text_Center)
RadHyperLinkGadget(#Link, 510, 142, 240, 24, "Enlace (pasa el ratón por encima)", #PB_Default, #PB_HyperLink_Underline)
Named(#Link, "Enlace")
RadProgressBarGadget(#Progress,  510, 180, 200, 20, 0, 100)
RadProgressBarGadget(#ProgressV, 726, 180,  24, 140, 0, 100, #PB_ProgressBar_Vertical)
RadSetGadgetState(#Progress, 30)
RadSetGadgetState(#ProgressV, 30)
RadButtonGadget(#BtnStep, 510, 210, 200, 32, "+10 %")                                 : Named(#BtnStep, "+10 %")

;--- Log --------------------------------------------------------------------------
ListViewGadget(#Log, 10, 380, 740, 170)
AddLog("Escala del escritorio: " + StrD(DesktopResolutionX(), 2) + " - tema: " + RadGetGlobalTheme())

Define Event, Gadget, Type, Value, Name$

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Gadget = EventGadget()
      Type   = RadEventType()
      If Gadget = #Log Or Type = #RadEventType_Ignored : Continue : EndIf

      Name$ = "Gadget " + Str(Gadget)
      If FindMapElement(Names(), Str(Gadget)) : Name$ = Names() : EndIf
      AddLog(Name$ + ": LeftClick, estado = " + Str(RadGetGadgetState(Gadget)))

      Select Gadget
        Case #BtnTheme
          If RadGetGlobalTheme() = "Light"
            RadSetGlobalTheme("Dark")
          Else
            RadSetGlobalTheme("Light")
          EndIf
          RadApplyThemeToWindow(#Win)

        Case #BtnStep
          Value = RadGetGadgetState(#Progress) + 10
          If Value > 100 : Value = 0 : EndIf
          RadSetGadgetState(#Progress, Value)
          RadSetGadgetState(#ProgressV, Value)

        Case #BtnDisableAll
          Value = RadGetGadgetState(#BtnDisableAll)
          RadDisableGadget(#FrmOptions, Value)
          RadDisableGadget(#OptA, Value)
          RadDisableGadget(#OptB, Value)
          RadDisableGadget(#OptC, Value)
          RadDisableGadget(#TxtSize, Value)
          RadDisableGadget(#OptSmall, Value)
          RadDisableGadget(#OptBig, Value)
          RadDisableGadget(#ChkNormal, Value)
          RadDisableGadget(#ChkThree, Value)
          RadDisableGadget(#TglWifi, Value)
          RadDisableGadget(#TglLeft, Value)
          If Value
            RadSetGadgetText(#BtnDisableAll, "Habilitar")
          Else
            RadSetGadgetText(#BtnDisableAll, "Deshabilitar")
          EndIf
      EndSelect

    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver
; IDE Options = PureBasic 6.50 beta 4 - C Backend (MacOS X - arm64)
; Folding = -
; EnableXP
; DPIAware
; Compiler = PureBasic 6.50 beta 4 - C Backend (MacOS X - arm64)