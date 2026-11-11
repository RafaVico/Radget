;==============================================================================
; Radget - Piezas para una interfaz de editor (fase 7)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Pestañas de documento: RadSegmentGadget con #RadSegment_Plain | _Fit |
;     _Subtle (sin caja, cada pestaña a su ancho, la elegida con tono suave).
;     "Nivel1" lleva un punto de "sin guardar" (RadSetGadgetItemBadge con texto
;     ""). El "+" se coloca justo detrás con #RadSegment_ContentWidth y añade una
;     pestaña. "Guardar" quita el punto de la pestaña elegida.
;  2. Herramientas: Segment normal (con caja) de iconos, y "Mundo | Local".
;  3. Árbol: el icono de algunos elementos tiene su propio color y el texto el
;     normal (RadSetGadgetItemIcon(..., #RadIcon_Tint, Color)). Al elegir uno
;     (selección suave) el icono conserva su color.
;  4. Tecla "Ctrl B": RadTextGadget con #PB_Text_Border y el estilo "Key".
;  5. Separación de las pestañas: el control "Separación" cambia #RadSegment_Gap.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #Docs
  #AddDoc
  #Tools
  #Space
  #Save
  #Tree
  #Key
  #KeyText
  #GapNum
  #Info
EndEnumeration

Enumeration Images
  #ImgMove
  #ImgRotate
  #ImgScale
  #ImgBox
  #ImgPlayer
  #ImgCoin
  #ImgPortal
  #ImgPlus
EndEnumeration

Define Event, Docs = 3

; iconos sencillos (blancos: se tiñen con #RadIcon_Tint)
Procedure.i NewIcon(Image)
  If CreateImage(Image, 32, 32, 32, #PB_Image_Transparent) And StartVectorDrawing(ImageVectorOutput(Image))
    VectorSourceColor(RGBA(255, 255, 255, 255))
    ProcedureReturn #True
  EndIf
  ProcedureReturn #False
EndProcedure

Procedure MakeIcons()
  If NewIcon(#ImgMove)
    MovePathCursor(16, 4) : AddPathLine(16, 28) : MovePathCursor(4, 16) : AddPathLine(28, 16)
    StrokePath(3, #PB_Path_RoundEnd) : StopVectorDrawing()
  EndIf
  If NewIcon(#ImgRotate)
    AddPathCircle(16, 16, 10, 30, 330) : StrokePath(3, #PB_Path_RoundEnd) : StopVectorDrawing()
  EndIf
  If NewIcon(#ImgScale)
    AddPathBox(5, 13, 14, 14) : StrokePath(3) : MovePathCursor(17, 15) : AddPathLine(27, 5)
    StrokePath(3, #PB_Path_RoundEnd) : StopVectorDrawing()
  EndIf
  If NewIcon(#ImgBox)
    AddPathBox(7, 7, 18, 18) : StrokePath(3) : StopVectorDrawing()
  EndIf
  If NewIcon(#ImgPlayer)
    AddPathCircle(16, 9, 5) : FillPath() : MovePathCursor(16, 14) : AddPathLine(16, 27)
    StrokePath(3, #PB_Path_RoundEnd) : StopVectorDrawing()
  EndIf
  If NewIcon(#ImgCoin)
    AddPathCircle(16, 16, 11) : StrokePath(3) : AddPathCircle(16, 16, 5) : FillPath() : StopVectorDrawing()
  EndIf
  If NewIcon(#ImgPortal)
    AddPathEllipse(16, 16, 7, 12) : StrokePath(3) : StopVectorDrawing()
  EndIf
  If NewIcon(#ImgPlus)
    MovePathCursor(16, 7) : AddPathLine(16, 25) : MovePathCursor(7, 16) : AddPathLine(25, 16)
    StrokePath(3, #PB_Path_RoundEnd) : StopVectorDrawing()
  EndIf
EndProcedure

Procedure PlaceAddButton()
  ; el "+" justo detrás de la última pestaña
  RadFlushRedraws()
  RadResizeGadget(#AddDoc, 16 + RadGetGadgetAttribute(#Docs, #RadSegment_ContentWidth) + 4, 14, 30, 30)
EndProcedure

Procedure AddTreeItem(Text$, Image, Level, IconColor = #PB_Default, Badge$ = "", BadgeColor = #PB_Default)
  Protected Item = RadAddGadgetItem(#Tree, -1, Text$, 0, Level)
  RadSetGadgetItemIcon(#Tree, Item, Image, #RadIcon_Tint, IconColor)
  If Badge$ <> "" : RadSetGadgetItemBadge(#Tree, Item, Badge$, BadgeColor) : EndIf
EndProcedure

MakeIcons()

; tema de la captura de referencia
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

OpenWindow(#Win, 0, 0, 760, 500, "Radget " + #Radget_Version$ + " - Piezas", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

; 1. pestañas de documento
RadSegmentGadget(#Docs, 16, 14, 330, 30, #RadSegment_Plain | #RadSegment_Fit | #RadSegment_Subtle)
RadAddGadgetItem(#Docs, -1, "Nivel1")
RadAddGadgetItem(#Docs, -1, "Nivel2")
RadAddGadgetItem(#Docs, -1, "Menu")
RadSetGadgetState(#Docs, 0)
RadSetGadgetItemBadge(#Docs, 0, "")                       ; punto de "sin guardar" (acento)
RadButtonImageGadget(#AddDoc, 300, 14, 30, 30, ImageID(#ImgPlus))
RadSetGadgetStyle(#AddDoc, "Flat")
RadGadgetToolTip(#AddDoc, "Añadir nivel")

; 2. herramientas
RadSegmentGadget(#Tools, 400, 12, 120, 34, #RadSegment_Subtle | #RadSegment_Tint)
RadAddGadgetItem(#Tools, -1, "", ImageID(#ImgMove))
RadAddGadgetItem(#Tools, -1, "", ImageID(#ImgRotate))
RadAddGadgetItem(#Tools, -1, "", ImageID(#ImgScale))
RadSetGadgetState(#Tools, 0)
RadSegmentGadget(#Space, 530, 12, 120, 34, #RadSegment_Subtle)
RadAddGadgetItem(#Space, -1, "Mundo")
RadAddGadgetItem(#Space, -1, "Local")
RadSetGadgetState(#Space, 0)
RadButtonGadget(#Save, 660, 12, 84, 34, "Guardar")
RadSetGadgetStyle(#Save, "Primary")

; 3. árbol con iconos de color
RadTreeGadget(#Tree, 16, 64, 300, 330)
RadSetGadgetAttribute(#Tree, #RadList_SoftSelect, #True)
AddTreeItem("Pueblo", #ImgBox, 0, RGB(245, 166, 35), "bloque")
AddTreeItem("Casa", #ImgBox, 1)
AddTreeItem("Molino", #ImgBox, 1, #PB_Default, "física", RGB(245, 166, 35))
AddTreeItem("Jugador", #ImgPlayer, 0, RGB(110, 200, 110), "jugador", RGB(110, 200, 110))
AddTreeItem("Moneda", #ImgCoin, 0, RGB(240, 200, 80))
AddTreeItem("PortalNivel2", #ImgPortal, 0, RGB(190, 140, 255))
RadSetGadgetItemState(#Tree, 0, #PB_Tree_Expanded)
RadSetGadgetState(#Tree, 2)

; 4. tecla de un atajo
RadTextGadget(#Key, 16, 410, 56, 22, "Ctrl B", #PB_Text_Border | #PB_Text_Center)
RadSetGadgetStyle(#Key, "Key")
RadTextGadget(#KeyText, 80, 412, 200, 22, "crear bloque")
RadSetGadgetStyle(#KeyText, "Muted")

; 5. separación de las pestañas
RadNumberGadget(#GapNum, 340, 64, 200, 30, 0, 30, 0)
RadSetNumberLabel(#GapNum, "Separación")
RadSetGadgetValue(#GapNum, RadGetGadgetAttribute(#Docs, #RadSegment_Gap))

RadTextGadget(#Info, 340, 110, 400, 80, "")
RadSetGadgetStyle(#Info, "Muted")

PlaceAddButton()

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #AddDoc
          If RadEventType() = #PB_EventType_LeftClick
            Docs = Docs + 1
            RadAddGadgetItem(#Docs, -1, "Nivel" + Str(Docs))
            RadSetGadgetState(#Docs, RadCountGadgetItems(#Docs) - 1)
            RadSetGadgetItemBadge(#Docs, RadCountGadgetItems(#Docs) - 1, "")
            PlaceAddButton()
          EndIf
        Case #Save
          If RadEventType() = #PB_EventType_LeftClick
            RadSetGadgetItemBadge(#Docs, RadGetGadgetState(#Docs), "", #RadBadge_None)
            PlaceAddButton()
          EndIf
        Case #Docs
          If RadEventType() = #PB_EventType_Change
            RadSetGadgetText(#Info, "Pestaña: " + RadGetGadgetText(#Docs))
          EndIf
        Case #GapNum
          If RadEventType() = #PB_EventType_Change
            RadSetGadgetAttribute(#Docs, #RadSegment_Gap, RadGetGadgetValue(#GapNum))
            PlaceAddButton()
          EndIf
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver
