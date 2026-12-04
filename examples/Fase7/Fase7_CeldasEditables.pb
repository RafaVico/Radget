;==============================================================================
; Radget - Celdas editables en RadListIconGadget (fase 7)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Clic en una celda: queda marcada (celda activa). Flechas: se mueve por
;     filas y columnas (la lista se desplaza para que se vea).
;  2. Editar: doble clic, F2, Intro o tecleando (lo tecleado sustituye al texto).
;     Editando: Intro confirma y baja; Tab / Mayús+Tab confirma y pasa de columna;
;     Arriba/Abajo confirma y cambia de fila; Esc cancela; clic fuera confirma.
;  3. "Cantidad" y "Precio" son numéricas (dígitos, signo y punto); "Código" es
;     de solo lectura (no se edita ni con Supr ni con Ctrl+V).
;  4. Supr vacía la celda; Ctrl+C / Ctrl+V copian y pegan el texto de la celda.
;  5. El registro muestra cada #RadEventType_CellChanged con su fila y columna
;     (y el total se recalcula). Solo se avisa si el texto cambia.
;  6. Con casillas e imagen, el campo de la primera columna empieza tras ellas.
;  7. Desplazar con la rueda o las barras mientras se edita confirma la edición.
;  8. Botones: editar una celda desde el programa, añadir fila, activar/desactivar
;     la edición, deshabilitar y cambiar de tema.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #List
  #Log
  #Total
  #BtnEdit
  #BtnAdd
  #BtnEditable
  #BtnDisable
  #BtnDark
EndEnumeration

Enumeration Images
  #ImgDot
EndEnumeration

Define Event, i, Row

CreateImage(#ImgDot, 32, 32, 32, #PB_Image_Transparent)
If StartVectorDrawing(ImageVectorOutput(#ImgDot))
  VectorSourceColor(RGBA(30, 140, 70, 255))
  AddPathCircle(16, 16, 10)
  FillPath()
  StopVectorDrawing()
EndIf

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Procedure UpdateTotal()
  Protected i, Total.d
  For i = 0 To RadCountGadgetItems(#List) - 1
    Total = Total + ValD(RadGetGadgetItemText(#List, i, 1)) * ValD(RadGetGadgetItemText(#List, i, 2))
  Next
  RadSetGadgetText(#Total, "Total: " + StrD(Total, 2))
EndProcedure

Procedure AddRow(Name$, Qty, Price.d)
  Protected Row = RadAddGadgetItem(#List, -1, Name$ + #LF$ + Str(Qty) + #LF$ + StrD(Price, 2) + #LF$ + "C-" + RSet(Str(RadCountGadgetItems(#List) + 1), 4, "0"), ImageID(#ImgDot))
  ProcedureReturn Row
EndProcedure

OpenWindow(#Win, 0, 0, 760, 520, "Radget " + #Radget_Version$ + " - Celdas editables", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadListIconGadget(#List, 16, 16, 500, 380, "Artículo", 190, #PB_ListIcon_CheckBoxes | #PB_ListIcon_GridLines)
RadAddGadgetColumn(#List, 1, "Cantidad", 90)
RadAddGadgetColumn(#List, 2, "Precio", 100)
RadAddGadgetColumn(#List, 3, "Código", 110)
RadSetGadgetAttribute(#List, #RadListIcon_Editable, #True)
RadSetGadgetItemAttribute(#List, 0, #RadListIcon_CellEdit, #RadCell_Numeric, 1)
RadSetGadgetItemAttribute(#List, 0, #RadListIcon_CellEdit, #RadCell_Numeric, 2)
RadSetGadgetItemAttribute(#List, 0, #RadListIcon_CellEdit, #RadCell_ReadOnly, 3)

For i = 1 To 30
  AddRow("Artículo " + Str(i), Random(20, 1), Random(9999, 100) / 100.0)
Next
RadSetGadgetState(#List, 0)

RadTextGadget(#Total, 16, 404, 500, 24, "")
UpdateTotal()

RadButtonGadget(#BtnEdit, 530, 16, 214, 32, "Editar fila 3, Precio")
RadButtonGadget(#BtnAdd, 530, 56, 214, 32, "Añadir fila y editarla")
RadButtonGadget(#BtnEditable, 530, 96, 214, 32, "Celdas editables", #PB_Button_Toggle)
RadSetGadgetState(#BtnEditable, #True)
RadButtonGadget(#BtnDisable, 530, 136, 214, 32, "Deshabilitar", #PB_Button_Toggle)
RadButtonGadget(#BtnDark, 530, 176, 214, 32, "Tema oscuro", #PB_Button_Toggle)
ListViewGadget(#Log, 530, 220, 214, 284)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #List
          Select RadEventType()
            Case #RadEventType_CellChanged
              Row = RadGetEditedItem(#List)
              AddLog("Celda " + Str(Row) + ", " + Str(RadGetEditedColumn(#List)) + ": " + RadGetGadgetItemText(#List, Row, RadGetEditedColumn(#List)))
              UpdateTotal()
            Case #PB_EventType_Change
              AddLog("Change: fila " + Str(RadGetGadgetState(#List)) + ", columna " + Str(RadGetGadgetAttribute(#List, #RadListIcon_Column)))
            Case #PB_EventType_LeftDoubleClick
              AddLog("LeftDoubleClick (no editable)")
          EndSelect
        Case #BtnEdit
          If RadEventType() = #PB_EventType_LeftClick : RadEditGadgetCell(#List, 2, 2) : EndIf
        Case #BtnAdd
          If RadEventType() = #PB_EventType_LeftClick
            Row = AddRow("", 1, 0)
            RadFlushRedraws()
            RadEditGadgetCell(#List, Row, 0)
          EndIf
        Case #BtnEditable
          If RadEventType() = #PB_EventType_LeftClick
            RadSetGadgetAttribute(#List, #RadListIcon_Editable, RadGetGadgetState(#BtnEditable))
          EndIf
        Case #BtnDisable
          If RadEventType() = #PB_EventType_LeftClick : RadDisableGadget(#List, RadGetGadgetState(#BtnDisable)) : EndIf
        Case #BtnDark
          If RadEventType() = #PB_EventType_LeftClick
            If RadGetGadgetState(#BtnDark) : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
          EndIf
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 (Windows - x64)
; CursorPosition = 11
; Folding = -
; EnableXP
; DPIAware