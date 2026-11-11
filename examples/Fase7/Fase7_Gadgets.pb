;==============================================================================
; Radget - Prueba de los gadgets que faltaban (fase 7)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar:
;  1. RadImageGadget: a su tamaño (arriba a la izquierda), con borde
;     (#PB_Image_Border) y ajustada (#RadImage_Fit). Log: LeftClick (solo si
;     se suelta dentro), LeftDoubleClick, RightClick. "Cambiar imagen" usa
;     SetGadgetState. Deshabilitada se atenúa.
;  2. RadGadgetToolTip: pasar el ratón por la imagen, el botón, el marco
;     (también sus laterales) y la lista.
;  3. ListIcon en modos de iconos (#PB_ListIcon_DisplayMode): Informe, Iconos
;     grandes (icono y texto debajo, hasta dos líneas), Iconos pequeños y Lista.
;     Clic, Ctrl/Mayús+clic (MultiSelect), flechas por la rejilla, RePág/AvPág,
;     rueda y barra; al redimensionar la ventana cambian las columnas.
;     Iconos pequeños llena por filas y se desplaza en vertical; Lista llena por
;     columnas y se desplaza en horizontal. El deslizador cambia el tamaño de
;     los iconos grandes (#RadListIcon_IconSize).
;  4. Doble clic (imagen y lista): llegan LeftClick y LeftDoubleClick, sin el
;     clic de más al soltar.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Images
  #ImgPhoto
  #ImgPhoto2
  #ImgFile
  #ImgFolder
EndEnumeration

Enumeration Gadgets
  #Img1
  #Img2
  #Img3
  #BtnImg
  #BtnImgDisable
  #Frame
  #Mode
  #LblSize
  #IconSize
  #Icons
  #Log
EndEnumeration

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Procedure.s TypeName(Type)
  Select Type
    Case #PB_EventType_LeftClick        : ProcedureReturn "LeftClick"
    Case #PB_EventType_LeftDoubleClick  : ProcedureReturn "LeftDoubleClick"
    Case #PB_EventType_RightClick       : ProcedureReturn "RightClick"
    Case #PB_EventType_RightDoubleClick : ProcedureReturn "RightDoubleClick"
    Case #PB_EventType_Change           : ProcedureReturn "Change"
  EndSelect
  ProcedureReturn "Tipo " + Str(Type)
EndProcedure

Procedure MakeImages()
  Protected i
  CreateImage(#ImgPhoto, 120, 80, 32)
  If StartVectorDrawing(ImageVectorOutput(#ImgPhoto))
    VectorSourceLinearGradient(0, 0, 0, 80)
    VectorSourceGradientColor(RGBA(90, 150, 230, 255), 0)
    VectorSourceGradientColor(RGBA(250, 200, 120, 255), 1)
    AddPathBox(0, 0, 120, 80) : FillPath()
    VectorSourceColor(RGBA(60, 120, 60, 255))
    MovePathCursor(0, 80) : AddPathLine(40, 40) : AddPathLine(70, 65) : AddPathLine(95, 45) : AddPathLine(120, 80) : ClosePath() : FillPath()
    VectorSourceColor(RGBA(255, 240, 150, 255)) : AddPathCircle(92, 20, 10) : FillPath()
    StopVectorDrawing()
  EndIf
  CreateImage(#ImgPhoto2, 80, 120, 32)
  If StartVectorDrawing(ImageVectorOutput(#ImgPhoto2))
    VectorSourceColor(RGBA(40, 40, 70, 255)) : AddPathBox(0, 0, 80, 120) : FillPath()
    For i = 0 To 20
      VectorSourceColor(RGBA(255, 255, 255, 200)) : AddPathCircle(Random(80), Random(120), 1.2) : FillPath()
    Next
    StopVectorDrawing()
  EndIf
  CreateImage(#ImgFile, 32, 32, 32, #PB_Image_Transparent)
  If StartVectorDrawing(ImageVectorOutput(#ImgFile))
    MovePathCursor(7, 3) : AddPathLine(20, 3) : AddPathLine(26, 9) : AddPathLine(26, 29) : AddPathLine(7, 29) : ClosePath()
    VectorSourceColor(RGBA(235, 238, 245, 255)) : FillPath(#PB_Path_Preserve)
    VectorSourceColor(RGBA(120, 130, 150, 255)) : StrokePath(1.5)
    MovePathCursor(11, 15) : AddPathLine(22, 15) : MovePathCursor(11, 20) : AddPathLine(22, 20) : StrokePath(1.5)
    StopVectorDrawing()
  EndIf
  CreateImage(#ImgFolder, 32, 32, 32, #PB_Image_Transparent)
  If StartVectorDrawing(ImageVectorOutput(#ImgFolder))
    AddPathBox(3, 9, 26, 19) : VectorSourceColor(RGBA(240, 170, 40, 255)) : FillPath()
    AddPathBox(3, 6, 11, 5) : FillPath()
    StopVectorDrawing()
  EndIf
EndProcedure

Define Event, Gadget, Type, i, Swapped

MakeImages()

OpenWindow(#Win, 0, 0, 820, 600, "Radget " + #Radget_Version$ + " - Gadgets", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered)
WindowBounds(#Win, 640, 480, #PB_Ignore, #PB_Ignore)
RadApplyThemeToWindow(#Win)

RadImageGadget(#Img1, 16, 16, 150, 100, ImageID(#ImgPhoto))
RadImageGadget(#Img2, 176, 16, 150, 100, ImageID(#ImgPhoto), #PB_Image_Border)
RadImageGadget(#Img3, 336, 16, 150, 100, ImageID(#ImgPhoto), #PB_Image_Border)
RadSetGadgetAttribute(#Img3, #RadImage_Fit, #True)
RadButtonGadget(#BtnImg, 500, 16, 150, 32, "Cambiar imagen")
RadButtonGadget(#BtnImgDisable, 500, 56, 150, 32, "Deshabilitar", #PB_Button_Toggle)
RadFrameGadget(#Frame, 664, 10, 140, 106, "Marco con ayuda")

RadGadgetToolTip(#Img1, "Imagen a su tamaño")
RadGadgetToolTip(#Img3, "Imagen ajustada (#RadImage_Fit)")
RadGadgetToolTip(#BtnImg, "Cambia la imagen de las tres con SetGadgetState")
RadGadgetToolTip(#Frame, "Ayuda del marco (también en sus laterales)")

RadSegmentGadget(#Mode, 16, 132, 420, 30)
RadAddGadgetItem(#Mode, -1, "Informe")
RadAddGadgetItem(#Mode, -1, "Iconos grandes")
RadAddGadgetItem(#Mode, -1, "Iconos pequeños")
RadAddGadgetItem(#Mode, -1, "Lista")
RadSetGadgetState(#Mode, 1)
RadTextGadget(#LblSize, 452, 136, 150, 24, "Tamaño iconos grandes")
RadTrackBarGadget(#IconSize, 606, 132, 198, 30, 16, 96)
RadSetGadgetAttribute(#IconSize, #RadTrackBar_ShowValue, #True)
RadSetGadgetState(#IconSize, 32)

RadListIconGadget(#Icons, 16, 172, 788, 280, "Nombre", 260, #PB_ListIcon_MultiSelect | #PB_ListIcon_FullRowSelect)
RadAddGadgetColumn(#Icons, 1, "Tipo", 120)
RadAddGadgetColumn(#Icons, 2, "Tamaño", 100)
For i = 1 To 60
  If i % 4 = 0
    RadAddGadgetItem(#Icons, -1, "Carpeta " + Str(i) + #LF$ + "carpeta" + #LF$ + "-", ImageID(#ImgFolder))
  Else
    RadAddGadgetItem(#Icons, -1, "Documento con un nombre largo " + Str(i) + ".txt" + #LF$ + "texto" + #LF$ + Str(i * 3) + " KB", ImageID(#ImgFile))
  EndIf
Next
RadSetGadgetAttribute(#Icons, #PB_ListIcon_DisplayMode, #PB_ListIcon_LargeIcon)
RadGadgetToolTip(#Icons, "Lista de recursos")

ListViewGadget(#Log, 16, 462, 788, 124)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_SizeWindow
      RadResizeGadget(#Icons, 16, 172, WindowWidth(#Win) - 32, WindowHeight(#Win) - 320)
      ResizeGadget(#Log, 16, WindowHeight(#Win) - 138, WindowWidth(#Win) - 32, 124)
    Case #PB_Event_Gadget
      Gadget = EventGadget()
      Type   = RadEventType()
      If Gadget = #Log Or Type = #RadEventType_Ignored : Continue : EndIf
      Select Gadget
        Case #Img1, #Img2, #Img3
          AddLog("Image " + Str(Gadget) + ": " + TypeName(Type))
        Case #BtnImg
          Swapped = 1 - Swapped
          For i = #Img1 To #Img3
            If Swapped : RadSetGadgetState(i, ImageID(#ImgPhoto2)) : Else : RadSetGadgetState(i, ImageID(#ImgPhoto)) : EndIf
          Next
        Case #BtnImgDisable
          For i = #Img1 To #Img3 : RadDisableGadget(i, RadGetGadgetState(#BtnImgDisable)) : Next
        Case #Mode
          Select RadGetGadgetState(#Mode)
            Case 0 : RadSetGadgetAttribute(#Icons, #PB_ListIcon_DisplayMode, #PB_ListIcon_Report)
            Case 1 : RadSetGadgetAttribute(#Icons, #PB_ListIcon_DisplayMode, #PB_ListIcon_LargeIcon)
            Case 2 : RadSetGadgetAttribute(#Icons, #PB_ListIcon_DisplayMode, #PB_ListIcon_SmallIcon)
            Case 3 : RadSetGadgetAttribute(#Icons, #PB_ListIcon_DisplayMode, #PB_ListIcon_List)
          EndSelect
        Case #IconSize
          RadSetGadgetAttribute(#Icons, #RadListIcon_IconSize, RadGetGadgetState(#IconSize))
        Case #Icons
          AddLog("ListIcon: " + TypeName(Type) + "  estado = " + Str(RadGetGadgetState(#Icons)))
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver
