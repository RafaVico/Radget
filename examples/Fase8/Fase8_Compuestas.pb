;==============================================================================
; Radget - RadPropertyGadget, paso 2: filas compuestas (fase 8)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Sliders: mover el slider cambia el valor de al lado y al revés (escribir el
;     valor y pulsar Intro, o arrastrarlo); en el decimal, el valor sale con sus
;     decimales. Cada cambio llega como Change.
;  2. Colores: la muestra (sobre damero si hay transparencia), el hexadecimal y,
;     en RGBA, el alfa. Clic en la muestra o en "…": selector del sistema (si se
;     cancela no cambia; el alfa se conserva). Escribir un hexadecimal válido
;     cambia el color; uno a medias no; al salir del campo se normaliza.
;  3. Vectores: cada componente con su nombre arrastrable (Mayús: más fino; Ctrl:
;     más rápido). "Rectángulo" usa los nombres X|Y|W|H.
;  4. Proporciones bloqueadas ("Escala 3D", empieza bloqueada; candado): al
;     cambiar un componente los demás se escalan. Escribir "0.5" en uno (pasando
;     por 0) no pierde las proporciones. Si el componente valía 0, los demás no
;     cambian.
;  5. Botones de prueba: SetPropertyText con "1,5; 2; 3" (coma decimal) y con
;     "1.5, 2, 3"; cambiar colores por texto; leer todo (GetPropertyText).
;  6. Los cambios por código no mandan eventos.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #Props
  #Log
  #BtnText1
  #BtnText2
  #BtnColors
  #BtnRead
  #BtnStyle
  #BtnDark
EndEnumeration

Define Event, Item, i
Define Opacity, Rough, Front, Tint, Pos2, Pos3, Scale3, Quat, Rect

Procedure AddLog(Text$)
  RadAddGadgetItem(#Log, 0, Text$)
EndProcedure

OpenWindow(#Win, 0, 0, 900, 640, "Radget " + #Radget_Version$ + " - RadPropertyGadget (paso 2)", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadPropertyGadget(#Props, 10, 10, 480, 620)
RadSetGadgetAnchor(#Props, #RadAnchor_Left | #RadAnchor_Top | #RadAnchor_Bottom) ; crece en alto; el ancho lo fija la columna de botones
RadSetPropertyLabelWidth(#Props, 120)

RadAddPropertySeparator(#Props, "Sliders")
Opacity = RadAddPropertySlider(#Props, "Opacidad", 80, 0, 100)
Rough   = RadAddPropertySliderFloat(#Props, "Rugosidad", 0.5, 0.0, 1.0)
RadAddPropertySliderFloat(#Props, "Exposición", 0.0, -5.0, 5.0, 1)

RadAddPropertySeparator(#Props, "Colores")
Front = RadAddPropertyColor(#Props, "Texto", RGB(20, 20, 20))
RadAddPropertyColor(#Props, "Fondo", RGB(255, 200, 80))
Tint  = RadAddPropertyColorAlpha(#Props, "Tinte", RGBA(80, 160, 255, 128))

RadAddPropertySeparator(#Props, "Vectores")
Pos2   = RadAddPropertyVector2(#Props, "Posición 2D", 100, 50, 0)
Pos3   = RadAddPropertyVector3(#Props, "Posición 3D", 0.0, 1.5, -2.0)
Scale3 = RadAddPropertyVector3(#Props, "Escala 3D", 1, 2, 4, 2, #RadProperty_Locked)
RadAddPropertyVector3(#Props, "Rotación", 0, 90, 0, 1, #RadProperty_Lockable)
Quat   = RadAddPropertyVector4(#Props, "Cuaternión", 0, 0, 0, 1, 3)
Rect   = RadAddPropertyVector4(#Props, "Rectángulo", 0, 0, 640, 480, 0)
RadSetPropertyVectorNames(#Props, Rect, "X|Y|W|H")

RadButtonGadget(#BtnText1, 506, 10, 186, 30, "Posición 3D: «1,5; 2; 3»")
RadButtonGadget(#BtnText2, 702, 10, 186, 30, "Posición 3D: «1.5, 2, 3»")
RadButtonGadget(#BtnColors, 506, 48, 186, 30, "Colores por texto")
RadButtonGadget(#BtnRead, 702, 48, 186, 30, "Leer todo")
RadButtonGadget(#BtnStyle, 506, 86, 186, 30, "Forma: cajas", #PB_Button_Toggle)
RadButtonGadget(#BtnDark, 702, 86, 186, 30, "Tema oscuro", #PB_Button_Toggle)
RadListViewGadget(#Log, 506, 130, 382, 500)
RadSetGadgetAnchor(#Log, #RadAnchor_All)
WindowBounds(#Win, 900, 400, #PB_Ignore, #PB_Ignore)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #Props
          If RadEventType() = #PB_EventType_Change
            Item = RadPropertyEventItem(#Props)
            AddLog("Change " + Str(Item) + ": " + RadGetPropertyLabel(#Props, Item) + " = " + RadGetPropertyText(#Props, Item))
          EndIf
        Case #BtnText1
          If RadEventType() = #PB_EventType_LeftClick
            RadSetPropertyText(#Props, Pos3, "1,5; 2; 3")
            AddLog("Posición 3D = " + RadGetPropertyText(#Props, Pos3))
          EndIf
        Case #BtnText2
          If RadEventType() = #PB_EventType_LeftClick
            RadSetPropertyText(#Props, Pos3, "1.5, 2, 3")
            AddLog("Posición 3D = " + RadGetPropertyText(#Props, Pos3))
          EndIf
        Case #BtnColors
          If RadEventType() = #PB_EventType_LeftClick
            RadSetPropertyText(#Props, Front, "#3060C0")
            RadSetPropertyText(#Props, Tint, "#FF000040")
            AddLog("Texto = " + RadGetPropertyText(#Props, Front) + ", Tinte = " + RadGetPropertyText(#Props, Tint))
          EndIf
        Case #BtnRead
          If RadEventType() = #PB_EventType_LeftClick
            For i = 0 To RadCountProperties(#Props) - 1
              AddLog(Str(i) + " " + RadGetPropertyLabel(#Props, i) + " = " + RadGetPropertyText(#Props, i))
            Next
            AddLog("Escala 3D bloqueada: " + Str(RadGetPropertyVectorLock(#Props, Scale3)) + ", Y = " + StrD(RadGetPropertyVector(#Props, Scale3, #RadProperty_Y), 2))
          EndIf
        Case #BtnStyle
          If RadEventType() = #PB_EventType_LeftClick
            If RadGetGadgetState(#BtnStyle)
              RadSetGadgetAttribute(#Props, #RadProperty_SeparatorStyle, #RadSeparator_Box)
            Else
              RadSetGadgetAttribute(#Props, #RadProperty_SeparatorStyle, #RadSeparator_Classic)
            EndIf
          EndIf
        Case #BtnDark
          If RadEventType() = #PB_EventType_LeftClick
            If RadGetGadgetState(#BtnDark) : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
            RadApplyThemeToWindow(#Win)
          EndIf
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 beta 4 (Linux - x64)
; Folding = -
; EnableXP
; DPIAware