;==============================================================================
; Radget - Prueba de RadListViewGadget (fase 4)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar:
;  1. Lista grande (10 000 elementos): se crea y se desplaza con fluidez
;     (rueda, barra, arrastre de la barra, RePág/AvPág, Inicio/Fin).
;  2. Selección simple: clic, arrastrar, flechas; la fila sigue a la vista.
;  3. Selección múltiple: Ctrl+clic, Mayús+clic, Mayús+flechas, Ctrl+flechas
;     + Espacio, Ctrl+A.
;  4. ClickSelect: cada clic marca/desmarca.
;  5. Teclear una letra salta al siguiente elemento que empieza por ella.
;  6. Iconos en algunos elementos.
;  7. Botones: añadir (en la posición seleccionada), quitar, vaciar, ver
;     selección; la barra aparece/desaparece según haga falta.
;  8. Log: LeftClick / LeftDoubleClick / RightClick solo sobre un elemento;
;     Change al cambiar la selección con el teclado.
;  9. Deshabilitar y cambiar tema.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Images
  #ImgIcon
EndEnumeration

Enumeration Gadgets
  #LblBig
  #ListBig
  #LblMulti
  #ListMulti
  #LblClick
  #ListClick
  #LblNative
  #ListNative
  #BtnAdd
  #BtnRemove
  #BtnClear
  #BtnShow
  #BtnTheme
  #BtnDisable
  #Log
EndEnumeration

Global NewMap Names.s()
Names(Str(#ListBig))   = "Grande"
Names(Str(#ListMulti)) = "Múltiple"
Names(Str(#ListClick)) = "ClickSelect"

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Procedure.s TypeName(Type)
  Select Type
    Case #PB_EventType_LeftClick       : ProcedureReturn "LeftClick"
    Case #PB_EventType_LeftDoubleClick : ProcedureReturn "LeftDoubleClick"
    Case #PB_EventType_RightClick      : ProcedureReturn "RightClick"
    Case #PB_EventType_Change          : ProcedureReturn "Change"
  EndSelect
  ProcedureReturn "Tipo " + Str(Type)
EndProcedure

Procedure.s SelectedItems(Gadget)
  Protected i, n = RadCountGadgetItems(Gadget), s$
  For i = 0 To n - 1
    If RadGetGadgetItemState(Gadget, i)
      If s$ <> "" : s$ = s$ + ", " : EndIf
      s$ = s$ + RadGetGadgetItemText(Gadget, i)
    EndIf
  Next
  ProcedureReturn s$
EndProcedure

; Icono de prueba 16x16
If CreateImage(#ImgIcon, 16, 16, 32, #PB_Image_Transparent)
  If StartVectorDrawing(ImageVectorOutput(#ImgIcon))
    AddPathCircle(8, 8, 7)
    VectorSourceColor(RGBA(230, 120, 30, 255))
    FillPath()
    StopVectorDrawing()
  EndIf
EndIf

Define i, t, Event, Gadget, Type, Name$, Item
Define Fruits$ = "Albaricoque,Arándano,Cereza,Ciruela,Frambuesa,Fresa,Granada,Higo,Kiwi,Limón,Mandarina,Mango,Manzana,Melocotón,Melón,Naranja,Pera,Piña,Plátano,Sandía,Uva"

OpenWindow(#Win, 0, 0, 760, 580, "Radget " + #Radget_Version$ + " - ListView", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadTextGadget(#LblBig, 10, 10, 230, 22, "Simple (10 000 elementos)")
RadListViewGadget(#ListBig, 10, 34, 230, 300)
t = ElapsedMilliseconds()
For i = 0 To 9999
  If i % 7 = 0
    RadAddGadgetItem(#ListBig, -1, "Elemento " + Str(i) + " con icono", ImageID(#ImgIcon))
  Else
    RadAddGadgetItem(#ListBig, -1, "Elemento " + Str(i))
  EndIf
Next
t = ElapsedMilliseconds() - t

RadTextGadget(#LblMulti, 250, 10, 160, 22, "MultiSelect")
RadListViewGadget(#ListMulti, 250, 34, 160, 300, #PB_ListView_MultiSelect)
For i = 1 To CountString(Fruits$, ",") + 1
  RadAddGadgetItem(#ListMulti, -1, StringField(Fruits$, i, ","))
Next

RadTextGadget(#LblClick, 420, 10, 160, 22, "ClickSelect")
RadListViewGadget(#ListClick, 420, 34, 160, 300, #PB_ListView_ClickSelect)
For i = 1 To 8
  RadAddGadgetItem(#ListClick, -1, "Opción " + Str(i))
Next

RadTextGadget(#LblNative, 590, 10, 160, 22, "Nativo")
ListViewGadget(#ListNative, 590, 34, 160, 300)
For i = 1 To CountString(Fruits$, ",") + 1
  AddGadgetItem(#ListNative, -1, StringField(Fruits$, i, ","))
Next

RadButtonGadget(#BtnAdd,     10, 344, 120, 32, "Añadir")
RadButtonGadget(#BtnRemove, 136, 344, 120, 32, "Quitar")
RadButtonGadget(#BtnClear,  262, 344, 120, 32, "Vaciar")
RadButtonGadget(#BtnShow,   388, 344, 120, 32, "Ver selección")
RadButtonGadget(#BtnTheme,  514, 344, 116, 32, "Cambiar tema", #PB_Button_Default)
RadButtonGadget(#BtnDisable, 636, 344, 114, 32, "Deshabilitar", #PB_Button_Toggle)

ListViewGadget(#Log, 10, 386, 740, 184)
AddLog("Escala: " + StrD(DesktopResolutionX(), 2) + " - 10 000 elementos añadidos en " + Str(t) + " ms")
AddLog("Los botones Añadir/Quitar/Vaciar/Ver actúan sobre la lista MultiSelect")

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Gadget = EventGadget()
      Type   = RadEventType()
      If Gadget = #Log Or Gadget = #ListNative Or Type = #RadEventType_Ignored : Continue : EndIf

      Select Gadget
        Case #ListBig, #ListMulti, #ListClick
          Name$ = Names(Str(Gadget))
          AddLog(Name$ + ": " + TypeName(Type) + "  estado = " + Str(RadGetGadgetState(Gadget)) + "  texto = '" + RadGetGadgetText(Gadget) + "'")

        Case #BtnAdd
          Item = RadGetGadgetState(#ListMulti)
          RadAddGadgetItem(#ListMulti, Item, "Nuevo " + FormatDate("%hh:%ii:%ss", Date()), #ImgIcon)
          AddLog("Añadido en la posición " + Str(Item))

        Case #BtnRemove
          For i = RadCountGadgetItems(#ListMulti) - 1 To 0 Step -1
            If RadGetGadgetItemState(#ListMulti, i) : RadRemoveGadgetItem(#ListMulti, i) : EndIf
          Next

        Case #BtnClear
          RadClearGadgetItems(#ListMulti)

        Case #BtnShow
          AddLog("Seleccionados: " + SelectedItems(#ListMulti))

        Case #BtnTheme
          If RadGetGlobalTheme() = "Light" : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
          RadApplyThemeToWindow(#Win)

        Case #BtnDisable
          RadDisableGadget(#ListBig, RadGetGadgetState(#BtnDisable))
          RadDisableGadget(#ListMulti, RadGetGadgetState(#BtnDisable))
          RadDisableGadget(#ListClick, RadGetGadgetState(#BtnDisable))
      EndSelect

    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 (Windows - x64)
; Folding = -
; EnableXP
; DPIAware