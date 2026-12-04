;==============================================================================
; Radget - Prueba de RadListIconGadget (fase 4)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar:
;  1. Cabecera: arrastrar el borde entre columnas cambia el ancho (cursor de
;     redimensionar); clic en una cabecera ordena por esa columna (lo hace este
;     programa) y la flecha cambia de sentido en cada clic.
;  2. Barras vertical y horizontal (aparecen solo si hacen falta); rueda y
;     Mayús+rueda; flechas izquierda/derecha desplazan en horizontal.
;  3. Lista de la izquierda: casillas (clic en la casilla o Espacio), fila
;     completa, rejilla, selección múltiple (Ctrl/Mayús).
;  4. Lista de la derecha: selección simple, sin rejilla; solo la primera
;     columna se resalta.
;  5. Log: LeftClick / LeftDoubleClick / RightClick sobre una fila; Change al
;     cambiar la selección con el teclado o una casilla; ColumnClick.
;  6. Botones: añadir columna, quitar columna, marcar todo, cambiar tema.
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
  #List
  #ListSimple
  #BtnAddCol
  #BtnDelCol
  #BtnCheckAll
  #BtnTheme
  #Log
EndEnumeration

Structure Person
  Name$
  City$
  Age.i
  Job$
EndStructure

Global NewList People.Person()
Global SortColumn = 0, SortDir = #RadSort_Ascending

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
    Case #RadEventType_ColumnClick     : ProcedureReturn "ColumnClick"
  EndSelect
  ProcedureReturn "Tipo " + Str(Type)
EndProcedure

; El programa ordena sus datos y vuelve a llenar la lista
Procedure FillList(Gadget)
  Protected Options
  If SortDir = #RadSort_Descending : Options = #PB_Sort_Descending : Else : Options = #PB_Sort_Ascending : EndIf
  Select SortColumn
    Case 0 : SortStructuredList(People(), Options | #PB_Sort_NoCase, OffsetOf(Person\Name$), #PB_String)
    Case 1 : SortStructuredList(People(), Options | #PB_Sort_NoCase, OffsetOf(Person\City$), #PB_String)
    Case 2 : SortStructuredList(People(), Options, OffsetOf(Person\Age), #PB_Integer)
    Case 3 : SortStructuredList(People(), Options | #PB_Sort_NoCase, OffsetOf(Person\Job$), #PB_String)
  EndSelect
  RadClearGadgetItems(Gadget)
  ForEach People()
    RadAddGadgetItem(Gadget, -1, People()\Name$ + #LF$ + People()\City$ + #LF$ + Str(People()\Age) + #LF$ + People()\Job$, ImageID(#ImgIcon))
  Next
  RadSetColumnSort(Gadget, SortColumn, SortDir)
EndProcedure

If CreateImage(#ImgIcon, 16, 16, 32, #PB_Image_Transparent)
  If StartVectorDrawing(ImageVectorOutput(#ImgIcon))
    AddPathCircle(8, 6, 3.5) : VectorSourceColor(RGBA(60, 120, 200, 255)) : FillPath()
    AddPathEllipse(8, 14, 6, 4) : FillPath()
    StopVectorDrawing()
  EndIf
EndIf

Define i, Event, Gadget, Type, Names$, Cities$, Jobs$, Col, Count
Names$  = "Ana,Luis,Marta,Jorge,Lucía,Pablo,Elena,Diego,Sara,Hugo,Carmen,Iván,Nuria,Raúl,Paula,Óscar,Irene,Mario,Laura,Andrés,Teresa,Víctor,Rosa,Adrián,Clara"
Cities$ = "Madrid,Sevilla,Valencia,Bilbao,Zaragoza,Málaga,Murcia,Vigo,Gijón,Granada"
Jobs$   = "Programadora,Diseñador,Profesora,Médico,Arquitecta,Fontanero,Abogada,Cocinero,Ingeniera,Músico"
RandomSeed(7)
For i = 1 To CountString(Names$, ",") + 1
  AddElement(People())
  People()\Name$ = StringField(Names$, i, ",")
  People()\City$ = StringField(Cities$, Random(9) + 1, ",")
  People()\Age   = 20 + Random(45)
  People()\Job$  = StringField(Jobs$, Random(9) + 1, ",")
Next

OpenWindow(#Win, 0, 0, 820, 600, "Radget " + #Radget_Version$ + " - ListIcon", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadListIconGadget(#List, 10, 10, 470, 330, "Nombre", 150, #PB_ListIcon_CheckBoxes | #PB_ListIcon_FullRowSelect | #PB_ListIcon_GridLines | #PB_ListIcon_MultiSelect)
RadAddGadgetColumn(#List, 1, "Ciudad", 120)
RadAddGadgetColumn(#List, 2, "Edad", 60)
RadAddGadgetColumn(#List, 3, "Profesión", 160)
FillList(#List)

RadListIconGadget(#ListSimple, 490, 10, 320, 330, "Columna 1", 120)
RadAddGadgetColumn(#ListSimple, 1, "Columna 2", 100)
RadAddGadgetColumn(#ListSimple, 2, "Columna 3", 100)
For i = 0 To 9
  RadAddGadgetItem(#ListSimple, -1, "Fila " + Str(i) + #LF$ + "B" + Str(i) + #LF$ + "C" + Str(i))
Next
RadSetGadgetItemText(#ListSimple, -1, "Título cambiado", 2)

RadButtonGadget(#BtnAddCol,   10, 350, 150, 32, "Añadir columna")
RadButtonGadget(#BtnDelCol,  166, 350, 150, 32, "Quitar columna")
RadButtonGadget(#BtnCheckAll, 322, 350, 150, 32, "Marcar todo")
RadButtonGadget(#BtnTheme,   490, 350, 160, 32, "Cambiar tema", #PB_Button_Default)

ListViewGadget(#Log, 10, 392, 800, 198)
AddLog("Escala del escritorio: " + StrD(DesktopResolutionX(), 2) + " - columnas: " + Str(RadGetGadgetAttribute(#List, #PB_ListIcon_ColumnCount)))

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Gadget = EventGadget()
      Type   = RadEventType()
      If Gadget = #Log Or Type = #RadEventType_Ignored : Continue : EndIf

      Select Gadget
        Case #List
          If Type = #RadEventType_ColumnClick
            Col = RadGetGadgetClickedColumn(#List)
            If Col = SortColumn
              If SortDir = #RadSort_Ascending : SortDir = #RadSort_Descending : Else : SortDir = #RadSort_Ascending : EndIf
            Else
              SortColumn = Col : SortDir = #RadSort_Ascending
            EndIf
            If SortColumn <= 3 : FillList(#List) : EndIf
            AddLog("Lista: ColumnClick en la columna " + Str(Col))
          Else
            i = RadGetGadgetState(#List)
            AddLog("Lista: " + TypeName(Type) + "  estado = " + Str(i) + "  '" + RadGetGadgetItemText(#List, i, 0) + "'  marcado = " + Str(Bool(RadGetGadgetItemState(#List, i) & #PB_ListIcon_Checked)))
          EndIf

        Case #ListSimple
          If Type = #RadEventType_ColumnClick
            AddLog("Simple: ColumnClick en la columna " + Str(RadGetGadgetClickedColumn(#ListSimple)))
          Else
            AddLog("Simple: " + TypeName(Type) + "  estado = " + Str(RadGetGadgetState(#ListSimple)))
          EndIf

        Case #BtnAddCol
          Count = RadGetGadgetAttribute(#ListSimple, #PB_ListIcon_ColumnCount)
          RadAddGadgetColumn(#ListSimple, Count, "Nueva " + Str(Count + 1), 90)
          For i = 0 To RadCountGadgetItems(#ListSimple) - 1
            RadSetGadgetItemText(#ListSimple, i, "x" + Str(i), Count)
          Next

        Case #BtnDelCol
          Count = RadGetGadgetAttribute(#ListSimple, #PB_ListIcon_ColumnCount)
          If Count > 1 : RadRemoveGadgetColumn(#ListSimple, Count - 1) : EndIf

        Case #BtnCheckAll
          For i = 0 To RadCountGadgetItems(#List) - 1
            RadSetGadgetItemState(#List, i, RadGetGadgetItemState(#List, i) | #PB_ListIcon_Checked)
          Next

        Case #BtnTheme
          If RadGetGlobalTheme() = "Light" : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
          RadApplyThemeToWindow(#Win)
      EndSelect

    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 (Windows - x64)
; CursorPosition = 7
; Folding = -
; EnableXP
; DPIAware