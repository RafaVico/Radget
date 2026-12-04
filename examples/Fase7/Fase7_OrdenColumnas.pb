;==============================================================================
; Radget - Reordenar columnas en RadListIconGadget (fase 7)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Arrastrar una cabecera a otro sitio: su silueta sigue al ratón y una marca
;     de acento señala el hueco donde caerá. Al soltar, la columna se mueve.
;     Soltarla en su mismo sitio no hace nada (ni manda ColumnClick).
;  2. Escape mientras se arrastra: cancela.
;  3. Un clic corto en una cabecera sigue siendo un clic (flecha de orden).
;     Arrastrar el borde entre dos cabeceras sigue cambiando el ancho.
;  4. La casilla y el icono se quedan siempre en la primera columna visible, sea
;     cual sea. Sin FullRowSelect, la selección resalta esa primera columna.
;  5. Los números de columna NO cambian: "Leer fila" muestra los textos de la
;     fila elegida por número (0 = Artículo, 1 = Cantidad...), igual que antes de
;     mover nada. El registro muestra cada #RadEventType_ColumnMoved con la
;     columna movida y el orden visible.
;  6. Celdas editables: Tab y las flechas recorren las columnas en el orden en
;     que se ven; el campo de edición aparece sobre la celda correcta.
;  7. Con muchas columnas o la ventana estrecha, al arrastrar cerca de un borde
;     la lista se desplaza en horizontal.
;  8. "Guardar orden" / "Restaurar orden" usan #RadListIcon_ColumnPosition;
;     "Orden original" vuelve a 0, 1, 2...
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #List
  #Log
  #BtnRead
  #BtnSave
  #BtnRestore
  #BtnReset
  #BtnDark
EndEnumeration

Enumeration Images
  #ImgDot
EndEnumeration

#Columns = 6
Global Dim Saved(#Columns - 1)
Define Event, i, c, Row, Text$, SortCol = -1, SortDir

CreateImage(#ImgDot, 32, 32, 32, #PB_Image_Transparent)
If StartVectorDrawing(ImageVectorOutput(#ImgDot))
  VectorSourceColor(RGBA(40, 120, 220, 255))
  AddPathCircle(16, 16, 10)
  FillPath()
  StopVectorDrawing()
EndIf

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

; Orden visible como texto: títulos de izquierda a derecha
Procedure.s OrderText()
  Protected v, c, n = RadGetGadgetAttribute(#List, #PB_ListIcon_ColumnCount), Text$
  For v = 0 To n - 1
    For c = 0 To n - 1
      If RadGetGadgetItemAttribute(#List, 0, #RadListIcon_ColumnPosition, c) = v
        If Text$ <> "" : Text$ = Text$ + " | " : EndIf
        Text$ = Text$ + RadGetGadgetItemText(#List, -1, c)
      EndIf
    Next
  Next
  ProcedureReturn Text$
EndProcedure

OpenWindow(#Win, 0, 0, 820, 520, "Radget " + #Radget_Version$ + " - Reordenar columnas", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadListIconGadget(#List, 16, 16, 540, 420, "Artículo", 150, #PB_ListIcon_HeaderDragDrop | #PB_ListIcon_CheckBoxes | #PB_ListIcon_GridLines)
RadAddGadgetColumn(#List, 1, "Cantidad", 80)
RadAddGadgetColumn(#List, 2, "Precio", 90)
RadAddGadgetColumn(#List, 3, "Código", 100)
RadAddGadgetColumn(#List, 4, "Proveedor", 140)
RadAddGadgetColumn(#List, 5, "Notas", 180)
RadSetGadgetAttribute(#List, #RadListIcon_Editable, #True)
RadSetGadgetItemAttribute(#List, 0, #RadListIcon_CellEdit, #RadCell_Numeric, 1)
RadSetGadgetItemAttribute(#List, 0, #RadListIcon_CellEdit, #RadCell_Numeric, 2)
RadSetGadgetItemAttribute(#List, 0, #RadListIcon_CellEdit, #RadCell_ReadOnly, 3)

For i = 1 To 40
  RadAddGadgetItem(#List, -1, "Artículo " + Str(i) + #LF$ + Str(Random(20, 1)) + #LF$ + StrD(Random(9999, 100) / 100.0, 2) + #LF$ +
                              "C-" + RSet(Str(i), 4, "0") + #LF$ + "Proveedor " + Chr(64 + Random(5, 1)) + #LF$ + "nota " + Str(i), ImageID(#ImgDot))
Next
RadSetGadgetState(#List, 0)
For c = 0 To #Columns - 1 : Saved(c) = c : Next

RadButtonGadget(#BtnRead, 572, 16, 232, 32, "Leer fila (por número)")
RadButtonGadget(#BtnSave, 572, 56, 232, 32, "Guardar orden")
RadButtonGadget(#BtnRestore, 572, 96, 232, 32, "Restaurar orden")
RadButtonGadget(#BtnReset, 572, 136, 232, 32, "Orden original")
RadButtonGadget(#BtnDark, 572, 176, 232, 32, "Tema oscuro", #PB_Button_Toggle)
ListViewGadget(#Log, 572, 220, 232, 284)
i = RadTextGadget(#PB_Any, 16, 446, 540, 60, "Arrastra una cabecera para moverla (Escape cancela). Los números de columna del programa no cambian.")
RadSetGadgetStyle(i, "Muted")

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #List
          Select RadEventType()
            Case #RadEventType_ColumnMoved
              c = RadGetGadgetClickedColumn(#List)
              AddLog("Movida la columna " + Str(c) + " (" + RadGetGadgetItemText(#List, -1, c) + ") a la posición " + Str(RadGetGadgetItemAttribute(#List, 0, #RadListIcon_ColumnPosition, c)))
              AddLog("  " + OrderText())
            Case #RadEventType_ColumnClick
              c = RadGetGadgetClickedColumn(#List)
              If c = SortCol And SortDir = #RadSort_Ascending : SortDir = #RadSort_Descending : Else : SortDir = #RadSort_Ascending : EndIf
              SortCol = c
              RadSetColumnSort(#List, c, SortDir)
              AddLog("ColumnClick: columna " + Str(c))
            Case #RadEventType_CellChanged
              Row = RadGetEditedItem(#List)
              AddLog("Celda " + Str(Row) + ", columna " + Str(RadGetEditedColumn(#List)) + ": " + RadGetGadgetItemText(#List, Row, RadGetEditedColumn(#List)))
          EndSelect
        Case #BtnRead
          If RadEventType() = #PB_EventType_LeftClick
            Row = RadGetGadgetState(#List)
            If Row >= 0
              AddLog("Fila " + Str(Row) + ":")
              For c = 0 To #Columns - 1
                AddLog("  " + Str(c) + " = " + RadGetGadgetItemText(#List, Row, c))
              Next
            EndIf
          EndIf
        Case #BtnSave
          If RadEventType() = #PB_EventType_LeftClick
            For c = 0 To #Columns - 1 : Saved(c) = RadGetGadgetItemAttribute(#List, 0, #RadListIcon_ColumnPosition, c) : Next
            AddLog("Orden guardado: " + OrderText())
          EndIf
        Case #BtnRestore
          If RadEventType() = #PB_EventType_LeftClick
            ; poner cada columna en su posición, de la primera a la última
            For i = 0 To #Columns - 1
              For c = 0 To #Columns - 1
                If Saved(c) = i : RadSetGadgetItemAttribute(#List, 0, #RadListIcon_ColumnPosition, i, c) : EndIf
              Next
            Next
            AddLog("Orden restaurado: " + OrderText())
          EndIf
        Case #BtnReset
          If RadEventType() = #PB_EventType_LeftClick
            For c = 0 To #Columns - 1 : RadSetGadgetItemAttribute(#List, 0, #RadListIcon_ColumnPosition, c, c) : Next
            AddLog("Orden original: " + OrderText())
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
; CursorPosition = 20
; Folding = -
; EnableXP
; DPIAware