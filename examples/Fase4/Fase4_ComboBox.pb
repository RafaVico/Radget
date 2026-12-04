;==============================================================================
; Radget - Prueba de RadComboBoxGadget (fase 4)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar:
;  1. Clic abre el desplegable justo debajo (o encima si no cabe) con el mismo
;     ancho; otro clic en el combo lo cierra.
;  2. En el desplegable la selección sigue al ratón; clic elige y cierra.
;     Más de 8 elementos: aparece la barra y funciona la rueda.
;  3. Se cierra con Escape, al hacer clic fuera (en la ventana o en otra
;     aplicación), al mover la ventana y al pasar con Tab a otro gadget.
;  4. Con el teclado: cerrado, flechas cambian la selección (Change en el log);
;     Alt+Abajo / F4 (y Espacio en no editable) abre; abierto, flechas mueven,
;     Intro elige, Escape cancela. En no editable, una letra salta al elemento.
;  5. Editable: se puede escribir; al elegir un elemento se copia su texto;
;     el estado es -1 si el texto no coincide con ningún elemento.
;  6. Combo con iconos (#PB_ComboBox_Image).
;  7. Después de elegir, el foco vuelve al combo.
;  8. Cambiar tema: el desplegable usa el tema; deshabilitar.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Images
  #ImgRed
  #ImgGreen
  #ImgBlue
EndEnumeration

Enumeration Gadgets
  #LblFixed
  #CmbFixed
  #LblEdit
  #CmbEdit
  #LblIcons
  #CmbIcons
  #LblShort
  #CmbShort
  #LblNative
  #CmbNative
  #BtnTheme
  #BtnDisable
  #BtnSet
  #Log
EndEnumeration

Global NewMap Names.s()
Names(Str(#CmbFixed)) = "No editable"
Names(Str(#CmbEdit))  = "Editable"
Names(Str(#CmbIcons)) = "Con iconos"
Names(Str(#CmbShort)) = "Corto"

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Procedure.s TypeName(Type)
  Select Type
    Case #PB_EventType_Change    : ProcedureReturn "Change"
    Case #PB_EventType_Focus     : ProcedureReturn "Focus"
    Case #PB_EventType_LostFocus : ProcedureReturn "LostFocus"
  EndSelect
  ProcedureReturn "Tipo " + Str(Type)
EndProcedure

Procedure MakeIcon(Image, Color)
  If CreateImage(Image, 16, 16, 32, #PB_Image_Transparent)
    If StartVectorDrawing(ImageVectorOutput(Image))
      AddPathCircle(8, 8, 7)
      VectorSourceColor(Color)
      FillPath()
      StopVectorDrawing()
    EndIf
  EndIf
EndProcedure

MakeIcon(#ImgRed,   RGBA(220, 60, 50, 255))
MakeIcon(#ImgGreen, RGBA(40, 160, 80, 255))
MakeIcon(#ImgBlue,  RGBA(40, 110, 220, 255))

Define i, Event, Gadget, Type
Define Countries$ = "Alemania,Argentina,Bélgica,Brasil,Canadá,Chile,China,Colombia,Dinamarca,Egipto,España,Estados Unidos,Francia,Grecia,India,Irlanda,Italia,Japón,México,Noruega,Países Bajos,Perú,Portugal,Reino Unido,Suecia,Suiza,Uruguay"

OpenWindow(#Win, 0, 0, 560, 480, "Radget " + #Radget_Version$ + " - ComboBox", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadTextGadget(#LblFixed, 10, 16, 120, 22, "No editable:")
RadComboBoxGadget(#CmbFixed, 130, 10, 220, 30)
For i = 1 To CountString(Countries$, ",") + 1
  RadAddGadgetItem(#CmbFixed, -1, StringField(Countries$, i, ","))
Next
RadSetGadgetState(#CmbFixed, 10)

RadTextGadget(#LblEdit, 10, 56, 120, 22, "Editable:")
RadComboBoxGadget(#CmbEdit, 130, 50, 220, 30, #PB_ComboBox_Editable)
For i = 1 To CountString(Countries$, ",") + 1
  RadAddGadgetItem(#CmbEdit, -1, StringField(Countries$, i, ","))
Next
RadSetGadgetPlaceholder(#CmbEdit, "Escribe o elige un país")

RadTextGadget(#LblIcons, 10, 96, 120, 22, "Con iconos:")
RadComboBoxGadget(#CmbIcons, 130, 90, 220, 30, #PB_ComboBox_Image)
RadAddGadgetItem(#CmbIcons, -1, "Rojo", ImageID(#ImgRed))
RadAddGadgetItem(#CmbIcons, -1, "Verde", ImageID(#ImgGreen))
RadAddGadgetItem(#CmbIcons, -1, "Azul", ImageID(#ImgBlue))
RadSetGadgetState(#CmbIcons, 1)

RadTextGadget(#LblShort, 10, 136, 120, 22, "Pocos elementos:")
RadComboBoxGadget(#CmbShort, 130, 130, 220, 30)
RadAddGadgetItem(#CmbShort, -1, "Sí")
RadAddGadgetItem(#CmbShort, -1, "No")
RadAddGadgetItem(#CmbShort, -1, "Quizá")

RadTextGadget(#LblNative, 10, 176, 120, 22, "Nativo:")
ComboBoxGadget(#CmbNative, 130, 170, 220, 30)
For i = 1 To CountString(Countries$, ",") + 1
  AddGadgetItem(#CmbNative, -1, StringField(Countries$, i, ","))
Next
SetGadgetState(#CmbNative, 10)

RadButtonGadget(#BtnTheme,   370, 10, 170, 32, "Cambiar tema", #PB_Button_Default)
RadButtonGadget(#BtnDisable, 370, 50, 170, 32, "Deshabilitar", #PB_Button_Toggle)
RadButtonGadget(#BtnSet,     370, 90, 170, 32, "Elegir 'Japón'")

ListViewGadget(#Log, 10, 220, 540, 250)
AddLog("Escala del escritorio: " + StrD(DesktopResolutionX(), 2))

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Gadget = EventGadget()
      Type   = RadEventType()
      If Gadget = #Log Or Gadget = #CmbNative Or Type = #RadEventType_Ignored : Continue : EndIf

      Select Gadget
        Case #CmbFixed, #CmbEdit, #CmbIcons, #CmbShort
          AddLog(Names(Str(Gadget)) + ": " + TypeName(Type) + "  estado = " + Str(RadGetGadgetState(Gadget)) + "  texto = '" + RadGetGadgetText(Gadget) + "'")

        Case #BtnTheme
          If RadGetGlobalTheme() = "Light" : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
          RadApplyThemeToWindow(#Win)

        Case #BtnDisable
          For i = #CmbFixed To #CmbShort Step 2
            RadDisableGadget(i, RadGetGadgetState(#BtnDisable))
          Next

        Case #BtnSet
          RadSetGadgetText(#CmbFixed, "Japón")
          RadSetGadgetText(#CmbEdit, "Japón")
          AddLog("SetGadgetText 'Japón' -> estados " + Str(RadGetGadgetState(#CmbFixed)) + " / " + Str(RadGetGadgetState(#CmbEdit)))
      EndSelect

    Case #PB_Event_CloseWindow
      If EventWindow() = #Win : Break : EndIf
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 (Windows - x64)
; Folding = -
; EnableXP
; DPIAware