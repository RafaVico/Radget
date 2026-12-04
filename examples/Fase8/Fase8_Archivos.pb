;==============================================================================
; Radget - RadPropertyGadget, paso 3: archivos, carpetas y recursos (fase 8)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Archivo / carpeta: el botón de la carpeta abre el requester del sistema
;     (abrir, guardar en "Exportar a", o carpeta) con la ruta actual; si se
;     cancela no cambia. Escribir la ruta a mano también manda Change.
;  2. Recursos (ocupan dos filas): miniatura, ruta, botón e información debajo
;     ("W × H · tamaño" en imágenes, "EXT · tamaño" en otros archivos,
;     "No encontrado", "Carpeta" o "Ninguno"). Clic en la miniatura = botón.
;  3. Soltar un archivo desde el explorador sobre la miniatura o la ruta de un
;     recurso: solo se acepta si cumple el patrón ("Malla" no acepta un .png).
;  4. "Material" usa una vista previa propia (SetPropertyResourceImage); el
;     botón "Miniatura automática" la quita. Cambiar la ruta también la quita.
;  5. Archivos que no son imagen: icono de hoja con la extensión ("?" si no
;     tiene; "Material" la muestra al quitar su vista previa). "Perdido" informa
;     "No encontrado". Un recurso siempre es un archivo: el botón no elige
;     carpetas y soltar una carpeta no se acepta (si se escribe la ruta de una
;     carpeta, informa "Carpeta").
;  6. Deshabilitar, forma de cajas y tema oscuro.
;  7. Los cambios por código no mandan eventos.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #Props
  #Log
  #BtnSetText
  #BtnAuto
  #BtnDisable
  #BtnRead
  #BtnStyle
  #BtnDark
EndEnumeration

Enumeration Images
  #ImgPreview
EndEnumeration

Define Event, Item, i, x, y
Define Image, Export, Folder, Texture, Mesh, Material

Procedure AddLog(Text$)
  RadAddGadgetItem(#Log, 0, Text$)
EndProcedure

; Vista previa "renderizada" para el material
CreateImage(#ImgPreview, 96, 96, 32)
If StartDrawing(ImageOutput(#ImgPreview))
  For y = 0 To 95
    For x = 0 To 95
      Plot(x, y, RGB(40 + x * 2, 60 + y, 160 - x))
    Next
  Next
  DrawingMode(#PB_2DDrawing_Outlined)
  Circle(48, 48, 30, RGB(255, 255, 255))
  StopDrawing()
EndIf

OpenWindow(#Win, 0, 0, 900, 640, "Radget " + #Radget_Version$ + " - RadPropertyGadget (paso 3)", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadPropertyGadget(#Props, 10, 10, 480, 620)
RadSetGadgetAnchor(#Props, #RadAnchor_Left | #RadAnchor_Top | #RadAnchor_Bottom) ; crece en alto; el ancho lo fija la columna de botones
RadSetPropertyLabelWidth(#Props, 110)

RadAddPropertySeparator(#Props, "Archivos")
Image  = RadAddPropertyFile(#Props, "Imagen", "", "Imágenes|*.png;*.jpg;*.bmp|Todos|*")
Export = RadAddPropertyFile(#Props, "Exportar a", "", "PureBasic (*.pb)|*.pb", #RadProperty_FileSave)
Folder = RadAddPropertyFolder(#Props, "Carpeta", GetHomeDirectory())

RadAddPropertySeparator(#Props, "Recursos")
Texture  = RadAddPropertyResource(#Props, "Textura", #PB_Compiler_Home + "logo.png", "Imágenes|*.png;*.jpg;*.bmp|Todos|*")
Mesh     = RadAddPropertyResource(#Props, "Malla", "", "Mallas|*.obj;*.fbx;*.gltf")
Material = RadAddPropertyResource(#Props, "Material", "Acero.mat")
RadSetPropertyResourceImage(#Props, Material, #ImgPreview)
RadAddPropertyResource(#Props, "Perdido", GetTemporaryDirectory() + "no_existe.png")

RadAddPropertySeparator(#Props, "Otros")
RadAddPropertyText(#Props, "Nombre", "Escena 1")
RadAddPropertyCheckBox(#Props, "Visible", #True)

RadButtonGadget(#BtnSetText, 506, 10, 186, 30, "Textura por código")
RadButtonGadget(#BtnAuto, 702, 10, 186, 30, "Miniatura automática")
RadButtonGadget(#BtnDisable, 506, 48, 186, 30, "Deshabilitar recursos", #PB_Button_Toggle)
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
        Case #BtnSetText
          If RadEventType() = #PB_EventType_LeftClick
            RadSetPropertyText(#Props, Texture, #PB_Compiler_Home + "logo.png")
            AddLog("Textura = " + RadGetPropertyText(#Props, Texture))
          EndIf
        Case #BtnAuto
          If RadEventType() = #PB_EventType_LeftClick
            RadSetPropertyResourceImage(#Props, Material, #PB_Default)
          EndIf
        Case #BtnDisable
          If RadEventType() = #PB_EventType_LeftClick
            RadDisableProperty(#Props, Texture, RadGetGadgetState(#BtnDisable))
            RadDisableProperty(#Props, Mesh, RadGetGadgetState(#BtnDisable))
            RadDisableProperty(#Props, Material, RadGetGadgetState(#BtnDisable))
          EndIf
        Case #BtnRead
          If RadEventType() = #PB_EventType_LeftClick
            For i = 0 To RadCountProperties(#Props) - 1
              AddLog(Str(i) + " " + RadGetPropertyLabel(#Props, i) + " = " + RadGetPropertyText(#Props, i))
            Next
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

; IDE Options = PureBasic 6.50 (Windows - x64)
; CursorPosition = 8
; Folding = -
; EnableXP
; DPIAware