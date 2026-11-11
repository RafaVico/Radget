;==============================================================================
; Radget - Arrastrar y soltar en RadTreeGadget (fase 7)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Arrastrar un elemento: a partir de 4 px empieza el arrastre. Sobre la fila
;     de destino, el cuarto superior marca "antes" (línea encima), el centro
;     "dentro" (recuadro) y el cuarto inferior "después" (línea debajo).
;     Sobre un nodo abierto con hijos, la parte inferior también es "dentro"
;     (justo encima de su primer hijo).
;  2. No se puede soltar en el propio elemento ni dentro de su rama (no se marca).
;  3. Escape mientras se arrastra: cancela. Cerca del borde superior o inferior,
;     la lista se desplaza al mover el ratón.
;  4. Al soltar llega #RadEventType_ItemDrop: el registro muestra origen, destino
;     y posición. Un clic corto sigue siendo un clic (no un arrastre).
;  5. El programa decide: aquí no se puede meter nada DENTRO de un archivo (solo
;     de carpetas). Si se acepta, RadMoveTreeItem mueve la rama entera, con
;     iconos, colores, insignias, casillas y nodos abiertos.
;  6. "Mover al soltar" desactivado: solo se informa, el árbol no cambia.
;  7. "Arrastrar" desactivado (#RadTree_DragDrop = #False): el árbol funciona como
;     antes (arrastrar el ratón no hace nada especial).
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #Tree
  #Log
  #ChkMove
  #ChkDrag
  #BtnDark
EndEnumeration

#Folder = 1
#File   = 0

Define Event, Src, Dst, Pos, NewIndex, Pos$

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Procedure Node(Text$, Level, Kind, Badge$ = "")
  Protected i = RadAddGadgetItem(#Tree, -1, Text$, 0, Level)
  RadSetGadgetItemData(#Tree, i, Kind)
  If Kind = #Folder
    RadSetGadgetItemIcon(#Tree, i, RadSymbolImage(#RadSymbol_Folder), #RadIcon_Tint, RGB(230, 170, 40))
  Else
    RadSetGadgetItemIcon(#Tree, i, RadSymbolImage(#RadSymbol_File), #RadIcon_Tint)
  EndIf
  If Badge$ <> "" : RadSetGadgetItemBadge(#Tree, i, Badge$) : EndIf
EndProcedure

Procedure.s Name(i)
  ProcedureReturn Str(i) + " «" + RadGetGadgetItemText(#Tree, i) + "»"
EndProcedure

OpenWindow(#Win, 0, 0, 720, 520, "Radget " + #Radget_Version$ + " - Arrastrar y soltar en el árbol", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadTreeGadget(#Tree, 16, 16, 320, 488, #PB_Tree_CheckBoxes)
Node("Proyecto", 0, #Folder)
Node("Escenas", 1, #Folder, "3")
Node("nivel1.scn", 2, #File)
Node("nivel2.scn", 2, #File)
Node("menu.scn", 2, #File)
Node("Scripts", 1, #Folder)
Node("jugador.pb", 2, #File)
Node("enemigo.pb", 2, #File)
Node("Comunes", 2, #Folder)
Node("util.pbi", 3, #File)
Node("Texturas", 1, #Folder)
Node("madera.png", 2, #File)
Node("hierba.png", 2, #File)
Node("Sonidos", 1, #Folder)
Node("salto.ogg", 2, #File)
Node("LEEME.txt", 0, #File)
RadSetGadgetItemThemeColor(#Tree, 15, #PB_Gadget_FrontColor, #RadColor_Warning)
RadSetGadgetItemState(#Tree, 6, #PB_Tree_Checked)
Define i
For i = 0 To RadCountGadgetItems(#Tree) - 1 : RadSetGadgetItemState(#Tree, i, #PB_Tree_Expanded) : Next
RadSetGadgetAttribute(#Tree, #RadTree_DragDrop, #True)

RadCheckBoxGadget(#ChkDrag, 352, 16, 352, 24, "Arrastrar (#RadTree_DragDrop)")
RadSetGadgetState(#ChkDrag, #True)
RadCheckBoxGadget(#ChkMove, 352, 44, 352, 24, "Mover al soltar (RadMoveTreeItem)")
RadSetGadgetState(#ChkMove, #True)
RadButtonGadget(#BtnDark, 352, 76, 160, 32, "Tema oscuro", #PB_Button_Toggle)
ListViewGadget(#Log, 352, 120, 352, 384)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #Tree
          Select RadEventType()
            Case #RadEventType_ItemDrop
              Src = RadGetDragItem(#Tree) : Dst = RadGetDropItem(#Tree) : Pos = RadGetDropPosition(#Tree)
              Select Pos
                Case #RadDrop_Before : Pos$ = "antes de"
                Case #RadDrop_Inside : Pos$ = "dentro de"
                Case #RadDrop_After  : Pos$ = "después de"
              EndSelect
              AddLog("Soltar " + Name(Src) + " " + Pos$ + " " + Name(Dst))
              If Pos = #RadDrop_Inside And RadGetGadgetItemData(#Tree, Dst) = #File
                AddLog("  rechazado: un archivo no puede contener nada")
              ElseIf RadGetGadgetState(#ChkMove)
                NewIndex = RadMoveTreeItem(#Tree, Src, Dst, Pos)
                AddLog("  movido: ahora es el elemento " + Str(NewIndex))
              EndIf
            Case #PB_EventType_LeftClick
              AddLog("LeftClick en " + Name(RadGetGadgetState(#Tree)))
          EndSelect
        Case #ChkDrag
          If RadEventType() = #PB_EventType_LeftClick
            RadSetGadgetAttribute(#Tree, #RadTree_DragDrop, RadGetGadgetState(#ChkDrag))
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
