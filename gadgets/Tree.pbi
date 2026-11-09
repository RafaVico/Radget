;==============================================================================
; Radget - RadTreeGadget
;------------------------------------------------------------------------------
; RadTreeGadget(#Gadget, x, y, Ancho, Alto [, Flags])
;   #PB_Tree_NoLines           sin líneas de guía de los niveles
;   #PB_Tree_NoButtons         sin flechas de desplegar (doble clic despliega)
;   #PB_Tree_CheckBoxes        casilla en cada elemento
;   #PB_Tree_ThreeState        las casillas admiten estado intermedio (por código)
;   #PB_Tree_AlwaysShowSelection (se acepta: la selección se ve siempre)
; Elementos: AddGadgetItem(#G, Posición, Texto$ [, ImageID [, Nivel]])
;   como el estándar: el último parámetro es el nivel (0 = raíz). Los índices
;   cuentan todos los elementos, también los ocultos en nodos cerrados.
;   RemoveGadgetItem quita también los hijos. ClearGadgetItems, CountGadgetItems,
;   Get/SetGadgetItemText, Get/SetGadgetItemData, SetGadgetItemImage,
;   Set/GetGadgetItemColor (#PB_Gadget_FrontColor / #PB_Gadget_BackColor).
;   Get/SetGadgetItemState: #PB_Tree_Selected, #PB_Tree_Expanded,
;     #PB_Tree_Collapsed, #PB_Tree_Checked, #PB_Tree_Inbetween. Como el
;     nativo, la casilla queda como dice el estado: sin #PB_Tree_Checked ni
;     #PB_Tree_Inbetween se desmarca (también con _Expanded o _Selected).
;   GetGadgetItemAttribute(#G, Elemento, #PB_Tree_SubLevel): nivel.
; Estado: Get/SetGadgetState = elemento seleccionado (-1 = ninguno);
;   SetGadgetState abre los nodos necesarios para que se vea.
; GetGadgetText: texto del seleccionado.
; Ratón: clic (en la flecha despliega), doble clic despliega, rueda, barra.
; Teclado: flechas (Derecha abre / baja al hijo, Izquierda cierra / sube al
;   padre), RePág/AvPág, Inicio/Fin, + / - / *, Espacio (casilla), letra inicial.
; Eventos: #PB_EventType_LeftClick, #PB_EventType_LeftDoubleClick,
;   #PB_EventType_RightClick sobre un elemento; #PB_EventType_Change cuando
;   cambia la selección (ratón o teclado) o una casilla.
; Mejoras de Radget:
;   RadSetGadgetItemBadge(#G, Elemento, Texto$ [, Color])  etiqueta a la derecha
;   RadSetGadgetItemIcon(#G, Elemento, Imagen [, Flags [, Color]])  icono; con #RadIcon_Tint
;     se tiñe con Color (o, sin él, con el color del texto del elemento)
;     (toma el color del texto del elemento)
;   Atributo #RadList_SoftSelect: selección con tono suave y borde de acento.
;   Arrastrar y soltar: SetGadgetAttribute(#G, #RadTree_DragDrop, #True). Se arrastra
;     un elemento a otro: antes (cuarto superior de la fila), dentro (centro: primer
;     hijo) o después (cuarto inferior); una línea o un recuadro de acento lo marca.
;     Escape cancela. Al soltar se manda #RadEventType_ItemDrop; RadGetDragItem(),
;     RadGetDropItem() y RadGetDropPosition() (#RadDrop_Before / _Inside / _After)
;     dicen qué y dónde. Radget no mueve nada: el programa decide, y
;     RadMoveTreeItem(#G, Elemento, Destino, Posición) mueve la rama entera.
;   Botones de elemento: como en el ListView (ver gadgets/ListView.pbi):
;     RadAddGadgetItemButton, RadSetGadgetItemButtonState... y
;     #RadEventType_ItemButton. Van a la derecha (antes de la insignia) o, con el
;     atributo #RadListView_ButtonsLeft, al principio de la fila (antes de la
;     sangría). Pulsarlos no selecciona, no despliega ni empieza un arrastre.
;     Los elementos se cuentan como siempre (todos, también los ocultos).
; SetGadgetColor: FrontColor = texto, BackColor = fondo
;==============================================================================

Structure RadTreeItem
  Text$
  Level.i
  Expanded.i
  Checked.i           ; 0, 1, 2 = intermedio
  Icon.RadIcon
  Data.i
  Front.i             ; -1 = el del tema
  Back.i
  FrontTheme.i        ; RadSetGadgetItemThemeColor: #RadColor_* + 1 (0 = ninguno)
  BackTheme.i
  Badge$
  BadgeColor.i        ; -1 = texto secundario
  IconColor.i         ; color del icono teñido (-1 = el del texto)
  Index.i             ; posición (se recalcula)
  Row.i               ; fila visible (-1 = oculto)
  HasKids.i
  BtnOn.i             ; botones de elemento: un bit por botón (1 = encendido)
  BtnHidden.i         ;   (1 = esta fila no lo tiene). Seguidos, como en RadListItem
EndStructure

Structure RadTree Extends RadGadget
  List Items.RadTreeItem()
  Array All.i(0)      ; *RadTreeItem de todos los elementos, en orden
  Array Vis.i(0)      ; *RadTreeItem de las filas visibles
  AllCount.i
  VisCount.i
  Dirty.i             ; hay que rehacer la estructura (añadir / quitar)
  VisDirty.i          ; hay que rehacer las filas visibles (abrir / cerrar)
  Top.i               ; primera fila visible
  HoverRow.i
  Fade.RadFade        ; resaltado bajo el ratón (aparece y se desvanece)
  ClickPart.i
  DoubleValid.i
  SoftSelect.i
  *Scroll.RadScrollBar
  ScrollW.i
  ScrollVisible.i
  ; arrastrar y soltar (#RadTree_DragDrop)
  DragDrop.i
  DragArmed.i         ; botón pulsado sobre un elemento (aún sin arrastrar)
  Dragging.i
  DragSrc.i           ; elemento que se arrastra
  PressX.d
  PressY.d
  DropTarget.i        ; elemento bajo el ratón (-1 = no se puede soltar ahí)
  DropPos.i           ; #RadDrop_*
  DragItem.i          ; último #RadEventType_ItemDrop: origen, destino y posición
  DropItem.i
  DropItemPos.i
  ; botones de elemento (como en el ListView)
  List Buttons.RadItemButton()
  HoverBtn.i          ; botón bajo el ratón (-1 = ninguno), en la fila HoverRow
  PressBtn.i          ; botón pulsado y su elemento
  PressBtnItem.i
  ClickedItem.i       ; último botón pulsado (#RadEventType_ItemButton)
  ClickedButton.i
  ButtonsLeft.i       ; #RadListView_ButtonsLeft: botones al principio de la fila
EndStructure

Enumeration TreePart
  #TreePart_None
  #TreePart_Expander
  #TreePart_Check
  #TreePart_Item
  #TreePart_Button    ; botón de elemento
EndEnumeration

#TreeIndent = 16

;--- Estructura interna ------------------------------------------------------------

; Estructura (tras añadir o quitar elementos): orden, índices e hijos
Procedure TreeRebuildStruct(*g.RadTree)
  Protected n = ListSize(*g\Items()), i, *it.RadTreeItem, *nx.RadTreeItem
  ReDim *g\All(MaxI(n, 1))
  ReDim *g\Vis(MaxI(n, 1))
  ForEach *g\Items()
    *g\All(i) = @*g\Items()
    *g\Items()\Index = i
    i + 1
  Next
  *g\AllCount = n
  For i = 0 To n - 1
    *it = *g\All(i)
    *it\HasKids = #False
    If i + 1 < n
      *nx = *g\All(i + 1)
      If *nx\Level > *it\Level : *it\HasKids = #True : EndIf
    EndIf
  Next
  *g\Dirty = #False
  *g\VisDirty = #True
EndProcedure

Declare.i TreeParent(*g.RadTree, Index)

; Filas visibles (tras abrir o cerrar nodos)
Procedure TreeRebuildVis(*g.RadTree)
  Protected n = *g\AllCount, i, HideLevel = -1, *it.RadTreeItem, *sel.RadTreeItem
  *g\VisCount = 0
  For i = 0 To n - 1
    *it = *g\All(i)
    If HideLevel >= 0 And *it\Level > HideLevel
      *it\Row = -1
    Else
      HideLevel = -1
      *it\Row = *g\VisCount
      *g\Vis(*g\VisCount) = *it
      *g\VisCount = *g\VisCount + 1
      If *it\HasKids And *it\Expanded = #False : HideLevel = *it\Level : EndIf
    EndIf
  Next
  *g\VisDirty = #False
  ; si la selección ha quedado dentro de un nodo cerrado, pasa a ese nodo
  If *g\State >= 0 And *g\State < n
    *sel = *g\All(*g\State)
    While *sel\Row < 0 And *g\State >= 0
      *g\State = TreeParent(*g, *g\State)
      If *g\State >= 0 : *sel = *g\All(*g\State) : EndIf
    Wend
  EndIf
EndProcedure

Procedure TreeEnsure(*g.RadTree)
  If *g\Dirty : TreeRebuildStruct(*g) : EndIf
  If *g\VisDirty : TreeRebuildVis(*g) : EndIf
EndProcedure

; Elemento por índice (solo necesita la estructura, no las filas visibles)
Procedure.i TreeItem(*g.RadTree, Index)
  If *g\Dirty : TreeRebuildStruct(*g) : EndIf
  If Index >= 0 And Index < *g\AllCount : ProcedureReturn *g\All(Index) : EndIf
  ProcedureReturn 0
EndProcedure

Procedure.i TreeParent(*g.RadTree, Index)
  Protected *it.RadTreeItem = TreeItem(*g, Index), i, *p.RadTreeItem
  If *it = 0 Or *it\Level = 0 : ProcedureReturn -1 : EndIf
  For i = Index - 1 To 0 Step -1
    *p = *g\All(i)
    If *p\Level < *it\Level : ProcedureReturn i : EndIf
  Next
  ProcedureReturn -1
EndProcedure

; Índice siguiente a la rama de Index (el elemento y todos sus descendientes)
Procedure.i TreeBranchEnd(*g.RadTree, Index)
  Protected *it.RadTreeItem = TreeItem(*g, Index), i, *nx.RadTreeItem
  If *it = 0 : ProcedureReturn Index : EndIf
  For i = Index + 1 To *g\AllCount - 1
    *nx = *g\All(i)
    If *nx\Level <= *it\Level : ProcedureReturn i : EndIf
  Next
  ProcedureReturn *g\AllCount
EndProcedure

; ¿Está Index en la rama de Branch (el propio elemento o un descendiente)?
Procedure.i TreeInBranch(*g.RadTree, Branch, Index)
  ProcedureReturn Bool(Index >= Branch And Index < TreeBranchEnd(*g, Branch))
EndProcedure

Procedure.d TreeRowHeight(*g.RadTree, *t.RadTheme)
  ProcedureReturn Round(GadgetLineHeight(*g, *t) + 8, #PB_Round_Nearest)
EndProcedure

Procedure.d TreeBorder(*g.RadGadget, *t.RadTheme)
  If *g\Flags & #RadGadget_BorderLess : ProcedureReturn 0 : EndIf
  ProcedureReturn MaxD(*t\Value[#RadValue_BorderWidth], 1)
EndProcedure

Procedure.i TreeVisibleRows(*g.RadTree)
  Protected *t.RadTheme = ThemeOf(*g), h.d = GadgetHeight(*g\Gadget) - 2 * TreeBorder(*g, *t) - 2
  ProcedureReturn MaxI(Round(h / TreeRowHeight(*g, *t), #PB_Round_Down), 1)
EndProcedure

Procedure TreeClampTop(*g.RadTree)
  TreeEnsure(*g)
  *g\Top = ClampI(*g\Top, 0, MaxI(*g\VisCount - TreeVisibleRows(*g), 0))
EndProcedure

Procedure TreeEnsureVisible(*g.RadTree, Index)
  Protected *it.RadTreeItem = TreeItem(*g, Index), Rows = TreeVisibleRows(*g)
  If *it = 0 Or *it\Row < 0 : ProcedureReturn : EndIf
  If *it\Row < *g\Top : *g\Top = *it\Row : EndIf
  If *it\Row >= *g\Top + Rows : *g\Top = *it\Row - Rows + 1 : EndIf
  TreeClampTop(*g)
EndProcedure

; Abre los nodos que contienen a Index
Procedure TreeReveal(*g.RadTree, Index)
  Protected p = TreeParent(*g, Index), *it.RadTreeItem
  While p >= 0
    *it = TreeItem(*g, p)
    If *it\Expanded = #False : *it\Expanded = #True : *g\VisDirty = #True : EndIf
    p = TreeParent(*g, p)
  Wend
  TreeEnsure(*g)
EndProcedure

Procedure TreeSetExpanded(*g.RadTree, Index, State)
  Protected *it.RadTreeItem = TreeItem(*g, Index)
  If *it = 0 : ProcedureReturn : EndIf
  If *it\Expanded <> Bool(State)
    *it\Expanded = Bool(State)
    *g\VisDirty = #True               ; las filas se recalculan una vez, al usarlas
  EndIf
EndProcedure

;--- Geometría de una fila ------------------------------------------------------------

; Espacio de los botones de elemento al principio de la fila (#RadListView_ButtonsLeft)
Procedure.d TreeBtnLead(*g.RadTree)
  If *g\ButtonsLeft And ListSize(*g\Buttons()) : ProcedureReturn ListSize(*g\Buttons()) * #ListBtnW + 2 : EndIf
  ProcedureReturn 0
EndProcedure

Procedure.d TreeContentX(*g.RadTree, *t.RadTheme, *it.RadTreeItem)
  ProcedureReturn TreeBorder(*g, *t) + 4 + TreeBtnLead(*g) + *it\Level * #TreeIndent
EndProcedure

; x del botón b (de n) en una fila que va de x0 a x1
Procedure.d TreeButtonX(*g.RadTree, b, n, x0.d, x1.d)
  If *g\ButtonsLeft : ProcedureReturn x0 + 2 + b * #ListBtnW : EndIf
  ProcedureReturn x1 - 3 - (n - b) * #ListBtnW
EndProcedure

; Botón bajo el ratón en la fila visible Row (-1 = ninguno o ese elemento no lo tiene)
Procedure.i TreeButtonAtMouse(*g.RadTree, Row)
  Protected *t.RadTheme = ThemeOf(*g), n = ListSize(*g\Buttons()), x0.d, x1.d, b, bx.d, mx.d = CanvasMouseX(*g)
  Protected *it.RadTreeItem, bw.d
  If n = 0 Or Row < 0 Or Row >= *g\VisCount : ProcedureReturn -1 : EndIf
  *it = *g\Vis(Row)
  bw = TreeBorder(*g, *t)
  x0 = bw + 1
  x1 = *g\Width - bw - 1
  If *g\ScrollVisible : x1 = x1 - *g\ScrollW : EndIf
  For b = 0 To n - 1
    bx = TreeButtonX(*g, b, n, x0, x1)
    If mx >= bx And mx < bx + #ListBtnW
      If *it\BtnHidden & (1 << b) : ProcedureReturn -1 : EndIf
      ProcedureReturn b
    EndIf
  Next
  ProcedureReturn -1
EndProcedure

Procedure.d TreeCheckSize(*g.RadTree, *t.RadTheme)
  ProcedureReturn MinD(Round(GadgetLineHeight(*g, *t) * 0.85, #PB_Round_Nearest), 16)
EndProcedure

; Parte de la fila bajo el ratón y fila (-1 = ninguna)
Procedure.i TreeHit(*g.RadTree, *Row.Integer)
  Protected *t.RadTheme = ThemeOf(*g), RowH.d = TreeRowHeight(*g, *t), bw.d = TreeBorder(*g, *t)
  Protected mx.d = CanvasMouseX(*g), my.d = CanvasMouseY(*g) - bw - 1, Row, *it.RadTreeItem, x.d
  *Row\i = -1
  TreeEnsure(*g)
  If MouseInside(*g) = #False Or my < 0 : ProcedureReturn #TreePart_None : EndIf
  If *g\ScrollVisible And mx >= *g\Width - *g\ScrollW - bw : ProcedureReturn #TreePart_None : EndIf
  Row = *g\Top + Round(my / RowH, #PB_Round_Down)
  If Row >= *g\VisCount : ProcedureReturn #TreePart_None : EndIf
  *Row\i = Row
  *it = *g\Vis(Row)
  If TreeButtonAtMouse(*g, Row) <> -1 : ProcedureReturn #TreePart_Button : EndIf
  x = TreeContentX(*g, *t, *it)
  If mx >= x And mx < x + #TreeIndent And *it\HasKids And (*g\Flags & #PB_Tree_NoButtons) = 0
    ProcedureReturn #TreePart_Expander
  EndIf
  x = x + #TreeIndent
  If *g\Flags & #PB_Tree_CheckBoxes
    If mx >= x And mx < x + TreeCheckSize(*g, *t) + 4 : ProcedureReturn #TreePart_Check : EndIf
  EndIf
  ProcedureReturn #TreePart_Item
EndProcedure

;--- Barra de desplazamiento -------------------------------------------------------------

Procedure TreeScrollNotify(*g.RadTree, State)
  *g\Top = State
  TreeClampTop(*g)
  DrawOne(*g)
EndProcedure

Procedure TreeLayout(*g.RadTree)
  Protected *t.RadTheme = ThemeOf(*g), bw = Round(TreeBorder(*g, *t), #PB_Round_Up), Rows, Need, Inset
  Protected gx = GadgetX(*g\Gadget), gy = GadgetY(*g\Gadget), gw = GadgetWidth(*g\Gadget), gh = GadgetHeight(*g\Gadget)
  TreeEnsure(*g)
  If *g\Scroll = 0 : ProcedureReturn : EndIf
  Rows = TreeVisibleRows(*g)
  TreeClampTop(*g)
  Need = Bool(*g\VisCount > Rows)
  *g\ScrollVisible = Need
  *g\Scroll\Minimum    = 0
  *g\Scroll\Maximum    = MaxI(*g\VisCount - 1, 0)
  *g\Scroll\PageLength = Rows
  *g\Scroll\State      = *g\Top
  Inset = BarInset(*g, *t, bw, gw, gh)
  PlaceGadget(*g\Scroll\Gadget, gx + gw - bw - *g\ScrollW, gy + bw + Inset, *g\ScrollW, gh - 2 * bw - 2 * Inset)
  If *g\Scroll\Hidden <> Bool(Need = #False Or *g\Hidden)
    *g\Scroll\Hidden = Bool(Need = #False Or *g\Hidden)
    HideGadget(*g\Scroll\Gadget, *g\Scroll\Hidden)
  EndIf
EndProcedure

;--- Arrastrar y soltar ------------------------------------------------------------------
; Con #RadTree_DragDrop se arrastra un elemento (a partir de 4 px). La posición del
; ratón en la fila de destino decide dónde caería: cuarto superior = antes, centro
; = dentro (primer hijo), cuarto inferior = después (tras toda su rama). "Después"
; de un nodo abierto con hijos se ve justo encima de su primer hijo: cuenta como
; "dentro". No se puede soltar en el propio elemento ni dentro de su rama. Al
; soltar se manda #RadEventType_ItemDrop; Radget no mueve nada (RadMoveTreeItem).

Procedure TreeDropCalc(*g.RadTree)
  Protected *t.RadTheme = ThemeOf(*g), RowH.d = TreeRowHeight(*g, *t), bw.d = TreeBorder(*g, *t)
  Protected my.d = CanvasMouseY(*g) - bw - 1, f.d, Row, *it.RadTreeItem, Pos
  *g\DropTarget = -1
  TreeEnsure(*g)
  If *g\VisCount = 0 : ProcedureReturn : EndIf
  If my < 0 : my = 0 : EndIf
  Row = *g\Top + Round(my / RowH, #PB_Round_Down)
  f = my / RowH - Round(my / RowH, #PB_Round_Down)
  If Row >= *g\VisCount : Row = *g\VisCount - 1 : f = 1 : EndIf
  *it = *g\Vis(Row)
  If f < 0.25
    Pos = #RadDrop_Before
  ElseIf f > 0.75
    Pos = #RadDrop_After
  Else
    Pos = #RadDrop_Inside
  EndIf
  If Pos = #RadDrop_After And *it\HasKids And *it\Expanded : Pos = #RadDrop_Inside : EndIf
  If TreeInBranch(*g, *g\DragSrc, *it\Index) : ProcedureReturn : EndIf
  *g\DropTarget = *it\Index
  *g\DropPos = Pos
EndProcedure

Procedure TreeDragEnd(*g.RadTree, Drop)
  If *g\Dragging And Drop And *g\DropTarget >= 0
    *g\DragItem = *g\DragSrc : *g\DropItem = *g\DropTarget : *g\DropItemPos = *g\DropPos
    PostGadgetEvent(*g, #RadEventType_ItemDrop)
  EndIf
  *g\Dragging = #False : *g\DragArmed = #False : *g\DropTarget = -1
  Redraw(*g)
EndProcedure

; Mueve la rama de Item junto a Target (#RadDrop_*). Devuelve el nuevo índice de
; Item, o -1 si no se puede (Target dentro de la rama de Item, índices no válidos).
Procedure.i TreeMoveItem(*g.RadTree, Item, Target, Position)
  Protected *src.RadTreeItem, *dst.RadTreeItem, *sel.RadTreeItem, *it.RadTreeItem, *rel, SrcEnd, Idx, NewLevel, Delta, i, n
  TreeEnsure(*g)
  *src = TreeItem(*g, Item) : *dst = TreeItem(*g, Target)
  If *src = 0 Or *dst = 0 Or TreeInBranch(*g, Item, Target) : ProcedureReturn -1 : EndIf
  SrcEnd = TreeBranchEnd(*g, Item)
  n = SrcEnd - Item
  Select Position
    Case #RadDrop_Before : Idx = Target                     : NewLevel = *dst\Level
    Case #RadDrop_Inside : Idx = Target + 1                 : NewLevel = *dst\Level + 1
    Case #RadDrop_After  : Idx = TreeBranchEnd(*g, Target)  : NewLevel = *dst\Level
    Default : ProcedureReturn -1
  EndSelect
  *sel = TreeItem(*g, *g\State)
  Delta = NewLevel - *src\Level
  Protected Dim Block.i(n - 1)
  For i = 0 To n - 1 : Block(i) = *g\All(Item + i) : Next
  ; posición: si el hueco está dentro o junto a la rama, no se mueve (solo el nivel)
  If Idx < Item Or Idx > SrcEnd
    If Idx < *g\AllCount : *rel = *g\All(Idx) : Else : *rel = 0 : EndIf
    For i = 0 To n - 1
      ChangeCurrentElement(*g\Items(), Block(i))
      If *rel : MoveElement(*g\Items(), #PB_List_Before, *rel) : Else : MoveElement(*g\Items(), #PB_List_Last) : EndIf
    Next
  EndIf
  For i = 0 To n - 1
    *it = Block(i) : *it\Level = *it\Level + Delta
  Next
  If Position = #RadDrop_Inside : *dst\Expanded = #True : EndIf
  TreeRebuildStruct(*g)
  If *sel : *g\State = *sel\Index : EndIf
  TreeEnsure(*g)
  ProcedureReturn *src\Index
EndProcedure

;--- Dibujo -------------------------------------------------------------------------------

Procedure TreeDraw(*g.RadTree, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected bw.d = TreeBorder(*g, *t), r.d = *t\Value[#RadValue_Radius], Field, Border, BorderWidth.d
  Protected RowH.d = TreeRowHeight(*g, *t), x0.d, y0.d, x1.d, y1.d, y.d, Row, *it.RadTreeItem
  Protected x.d, k, Fill, Color, TextColor, Selected, Active, cs.d, IconS.d, tx.d, Avail.d
  Protected bwid.d, bx.d, BadgeColor, Guide, Accent, ha.d
  Protected nBtn = ListSize(*g\Buttons()), b, On, Role, BtnColor, BtnS.d, xr.d, Lead.d = TreeBtnLead(*g)
  If *g\Disabled : AnimFade(*g, @*g\Fade, -1) : Else : AnimFade(*g, @*g\Fade, *g\HoverRow) : EndIf

  TreeEnsure(*g)
  DrawBackground(ParentBack(*g), Width, Height)
  BorderWidth = bw
  If *g\Disabled
    Field = *t\Color[#RadColor_ControlDisabled] : Border = *t\Color[#RadColor_BorderDisabled]
    TextColor = *t\Color[#RadColor_TextDisabled]
  Else
    Field = *t\Color[#RadColor_Field]
    If *g\BackColor <> -1 : Field = *g\BackColor : EndIf
    If *g\Focused
      Border = *t\Color[#RadColor_FocusRing]
    ElseIf *g\Hover
      Border = *t\Color[#RadColor_BorderHover]
    Else
      Border = *t\Color[#RadColor_Border]
    EndIf
    TextColor = GadgetTextColor(*g, *t)
  EndIf
  If *g\Flags & #RadGadget_BorderLess
    DrawRoundBox(0, 0, Width, Height, 0, Field, Field, 0)      ; sin borde
  Else
    DrawRoundBox(0, 0, Width, Height, r, Field, Border, BorderWidth)
  EndIf

  x0 = bw + 1 : y0 = bw + 1
  x1 = Width - bw - 1
  If *g\ScrollVisible : x1 = Width - bw - *g\ScrollW - 1 : EndIf
  y1 = Height - bw - 1
  If x1 <= x0 Or y1 <= y0 : ProcedureReturn : EndIf

  If ShapePass()
    SaveVectorState()
    If (*g\Flags & #RadGadget_BorderLess) = 0 : ClipInnerRound(Width, Height, bw, r) : EndIf
    AddPathBox(x0, y0, x1 - x0, y1 - y0)
    ClipPath()
  ElseIf DrawPass = #Pass_Text
    ClipOutput(ToPixel(x0), ToPixel(y0), ToPixel(x1) - ToPixel(x0), ToPixel(y1) - ToPixel(y0))
  EndIf

  ApplyFont(*g, *t)
  IconS = MinD(16, RowH - 6)
  BtnS  = MinD(16, RowH - 6)
  cs = TreeCheckSize(*g, *t)
  xr = x1                                   ; fin del contenido (antes de los botones)
  If nBtn And *g\ButtonsLeft = #False : xr = x1 - 3 - nBtn * #ListBtnW : EndIf
  Active = Bool(*g\Focused And *g\Disabled = #False)
  Guide = MixColors(*t\Color[#RadColor_Text], Field, 14)
  Accent = *t\Color[#RadColor_Accent]
  If *g\Disabled : Accent = *t\Color[#RadColor_BorderDisabled] : EndIf

  y = y0
  For Row = *g\Top To *g\VisCount - 1
    If y >= y1 : Break : EndIf
    *it = *g\Vis(Row)
    Selected = Bool(*it\Index = *g\State)

    ; fondo de la fila
    If ShapePass()
      Fill = -1
      If Selected
        If *g\SoftSelect
          Fill = MixColors(Accent, Field, 18)
        ElseIf Active
          Fill = Accent
        Else
          Fill = *t\Color[#RadColor_ControlPressed]
        EndIf
      ElseIf ItemColorOf(*it\Back, *it\BackTheme, *t) <> -1
        Fill = ItemColorOf(*it\Back, *it\BackTheme, *t)
        If *g\Disabled : Fill = MixColors(Fill, Field, 25) : EndIf
      EndIf
      ha = 0
      If Selected = #False
        ha = AnimFadeOf(@*g\Fade, Row)
        If ha > 0.01
          If Fill = -1 : Fill = FadeColor(*t\Color[#RadColor_ControlHover], ha) : Else : Fill = ColorLerp(Fill, *t\Color[#RadColor_ControlHover], ha) : EndIf
        EndIf
      EndIf
      If Fill <> -1
        VectorSourceColor(Fill)
        PathRoundBox(x0 + 2, y + 1, x1 - x0 - 4, RowH - 2, MinD(r, 5))
        FillPath()
      EndIf
      If Selected And *g\SoftSelect
        VectorSourceColor(Accent)
        PathRoundBox(x0 + 2.5, y + 1.5, x1 - x0 - 5, RowH - 3, MinD(r, 5))
        StrokePath(1)
      EndIf
      ; guías de los niveles
      If (*g\Flags & #PB_Tree_NoLines) = 0 And *it\Level > 0
        VectorSourceColor(Guide)
        For k = 0 To *it\Level - 1
          x = Snap(bw + 4 + Lead + k * #TreeIndent + #TreeIndent / 2) + 0.5
          MovePathCursor(x, y) : AddPathLine(x, y + RowH)
        Next
        StrokePath(1)
      EndIf
    EndIf

    ; color del texto
    If *g\Disabled
      Color = TextColor
    ElseIf Selected And Active And *g\SoftSelect = #False
      Color = *t\Color[#RadColor_AccentText]
    ElseIf ItemColorOf(*it\Front, *it\FrontTheme, *t) <> -1
      Color = ItemColorOf(*it\Front, *it\FrontTheme, *t)
    Else
      Color = TextColor
    EndIf

    ; flecha
    x = TreeContentX(*g, *t, *it)
    If *it\HasKids And (*g\Flags & #PB_Tree_NoButtons) = 0
      If *it\Expanded
        DrawChevron(x + #TreeIndent / 2, y + RowH / 2, 3.5, #RadDir_Down, Color)
      Else
        DrawChevron(x + #TreeIndent / 2, y + RowH / 2, 3.5, #RadDir_Right, Color)
      EndIf
    EndIf
    x = x + #TreeIndent

    ; casilla
    If *g\Flags & #PB_Tree_CheckBoxes
      If *it\Checked
        DrawRoundBox(x, y + (RowH - cs) / 2, cs, cs, MinD(r, cs / 4), Accent, Accent, 1)
        If *it\Checked = 1
          DrawCheckMark(x, y + (RowH - cs) / 2, cs, *t\Color[#RadColor_AccentText])
        ElseIf ShapePass()
          MovePathCursor(x + cs * 0.27, y + RowH / 2) : AddPathLine(x + cs * 0.73, y + RowH / 2)
          VectorSourceColor(*t\Color[#RadColor_AccentText])
          StrokePath(MaxD(cs * 0.13, 1.5), #PB_Path_RoundEnd)
        EndIf
      Else
        DrawRoundBox(x, y + (RowH - cs) / 2, cs, cs, MinD(r, cs / 4), Field, *t\Color[#RadColor_BorderHover], 1)
      EndIf
      x = x + cs + 6
    EndIf

    ; icono (con color propio, salvo deshabilitado o sobre la selección de acento)
    If *it\Icon\ID
      If *it\IconColor <> -1 And *g\Disabled = #False And (Selected = #False Or Active = #False Or *g\SoftSelect)
        DrawIcon(@*it\Icon, x, y + (RowH - IconS) / 2, IconS, *it\IconColor, *g\Disabled)
      Else
        DrawIcon(@*it\Icon, x, y + (RowH - IconS) / 2, IconS, Color, *g\Disabled)
      EndIf
      x = x + IconS + 6
    EndIf

    ; insignia a la derecha
    Avail = xr - 6 - x
    If *it\Badge$ <> ""
      bwid = TextW(*it\Badge$) + 12
      bx = xr - 6 - bwid
      If *g\Disabled
        BadgeColor = *t\Color[#RadColor_TextDisabled]
      ElseIf *it\BadgeColor <> -1
        BadgeColor = *it\BadgeColor
      Else
        BadgeColor = *t\Color[#RadColor_TextMuted]
      EndIf
      If ShapePass()
        VectorSourceColor(MixColors(BadgeColor, Field, 18))
        PathRoundBox(bx, y + 4, bwid, RowH - 8, (RowH - 8) / 2)
        FillPath()
      EndIf
      DrawTextBox(*it\Badge$, bx, y, bwid, RowH, #RadAlign_Center, BadgeColor)
      Avail = bx - 6 - x
    EndIf

    DrawTextBox(*it\Text$, x, y, Avail, RowH, #RadAlign_Left, Color)

    ; botones de elemento
    If nBtn
      b = 0
      ForEach *g\Buttons()
        If (*it\BtnHidden & (1 << b)) = 0
          bx = TreeButtonX(*g, b, nBtn, x0, x1)
          On = Bool(*it\BtnOn & (1 << b))
          ; resaltado bajo el ratón
          If ShapePass() And Row = *g\HoverRow And b = *g\HoverBtn And *g\Disabled = #False
            If Selected And Active And *g\SoftSelect = #False
              VectorSourceColor(FadeColor(*t\Color[#RadColor_AccentText], 0.18))
            Else
              VectorSourceColor(*t\Color[#RadColor_ControlHover])
            EndIf
            PathRoundBox(bx + 1, y + 3, #ListBtnW - 2, RowH - 6, MinD(r, 4))
            FillPath()
          EndIf
          ; color: encendido = texto; apagado = tenue; sobre la selección de acento, el de su texto
          If *g\Disabled
            Role = 0 : BtnColor = *t\Color[#RadColor_TextDisabled]
          ElseIf Selected And Active And *g\SoftSelect = #False
            Role = 2 : BtnColor = *t\Color[#RadColor_AccentText]
            If On = #False : BtnColor = FadeColor(BtnColor, 0.6) : EndIf
          ElseIf On
            Role = 0 : BtnColor = TextColor
          Else
            Role = 1 : BtnColor = *t\Color[#RadColor_TextMuted]
          EndIf
          DrawItemButtonIcon(@*g\Buttons(), On, Role, BtnColor, bx, y, RowH, BtnS, *g\Disabled)
        EndIf
        b + 1
      Next
    EndIf

    y = y + RowH
  Next

  ; arrastrando: dónde caería (línea antes / después, recuadro dentro)
  If ShapePass() And *g\Dragging And *g\DropTarget >= 0
    *it = TreeItem(*g, *g\DropTarget)
    If *it And *it\Row >= *g\Top
      y = y0 + (*it\Row - *g\Top) * RowH
      VectorSourceColor(*t\Color[#RadColor_Accent])
      If *g\DropPos = #RadDrop_Inside
        PathRoundBox(x0 + 2, y + 1, x1 - x0 - 4, RowH - 2, MinD(r, 5))
        StrokePath(2)
      Else
        If *g\DropPos = #RadDrop_After : y = y + RowH : EndIf
        y = MinD(MaxD(y, y0 + 3), y1 - 3)
        x = TreeContentX(*g, *t, *it) + #TreeIndent - 2
        AddPathCircle(x, y, 3)
        StrokePath(2)
        MovePathCursor(x + 3, y) : AddPathLine(xr - 4, y)
        StrokePath(2, #PB_Path_RoundEnd)
      EndIf
    EndIf
  EndIf

  If ShapePass()
    RestoreVectorState()
  ElseIf DrawPass = #Pass_Text
    UnclipOutput()
  EndIf
EndProcedure

;--- Selección y eventos -------------------------------------------------------------------

Procedure TreeSelect(*g.RadTree, Index, Notify)
  If Index = *g\State Or TreeItem(*g, Index) = 0 : ProcedureReturn : EndIf
  *g\State = Index
  TreeEnsureVisible(*g, Index)
  Redraw(*g)
  If Notify : PostGadgetEvent(*g, #PB_EventType_Change) : EndIf
EndProcedure

Procedure TreeSelectRow(*g.RadTree, Row, Notify)
  Protected *it.RadTreeItem
  TreeEnsure(*g)
  If *g\VisCount = 0 : ProcedureReturn : EndIf
  Row = ClampI(Row, 0, *g\VisCount - 1)
  *it = *g\Vis(Row)
  TreeSelect(*g, *it\Index, Notify)
EndProcedure

Procedure TreeToggleCheck(*g.RadTree, Index)
  Protected *it.RadTreeItem = TreeItem(*g, Index)
  If *it = 0 : ProcedureReturn : EndIf
  If *it\Checked = 1 : *it\Checked = 0 : Else : *it\Checked = 1 : EndIf
  Redraw(*g)
  PostGadgetEvent(*g, #PB_EventType_Change)
EndProcedure

Procedure.i TreeFindChar(*g.RadTree, c$)
  Protected Start = 0, i, Row, *cur.RadTreeItem = TreeItem(*g, *g\State), *it.RadTreeItem
  TreeEnsure(*g)
  If *g\VisCount = 0 : ProcedureReturn -1 : EndIf
  If *cur And *cur\Row >= 0 : Start = *cur\Row : EndIf
  c$ = LCase(c$)
  For i = 1 To *g\VisCount
    Row = (Start + i) % *g\VisCount
    *it = *g\Vis(Row)
    If LCase(Left(*it\Text$, 1)) = c$ : ProcedureReturn Row : EndIf
  Next
  ProcedureReturn -1
EndProcedure

Procedure.i TreeFilter(*g.RadTree, Type)
  Protected Row.Integer
  Select Type
    Case #PB_EventType_LeftClick
      If *g\ClickValid : ProcedureReturn Type : EndIf
    Case #PB_EventType_LeftDoubleClick
      If *g\DoubleValid : ProcedureReturn Type : EndIf
    Case #PB_EventType_RightClick
      If TreeHit(*g, @Row) <> #TreePart_None : ProcedureReturn Type : EndIf
    Case #PB_EventType_Change, #RadEventType_ItemDrop, #RadEventType_ItemButton
      If IsRadPosted() : ProcedureReturn Type : EndIf
  EndSelect
  ProcedureReturn #RadEventType_Ignored
EndProcedure

Procedure TreeEvent(*g.RadTree, Type)
  Protected Row.Integer, Part, *it.RadTreeItem, Key, Rows, c, p, *cur.RadTreeItem, CurRow, my.d, RowH.d
  TreeEnsure(*g)
  Select Type
    Case #PB_EventType_MouseEnter
      *g\Hover = #True : RedrawMain(*g)

    Case #PB_EventType_MouseLeave
      *g\Hover = #False : *g\HoverRow = -1 : *g\HoverBtn = -1 : RedrawMain(*g)

    Case #PB_EventType_MouseMove
      If *g\DragArmed And *g\Dragging = #False
        If Abs(CanvasMouseX(*g) - *g\PressX) > 4 Or Abs(CanvasMouseY(*g) - *g\PressY) > 4
          *g\Dragging = #True
          *g\ClickValid = #False             ; al soltar no es un clic
          *g\HoverRow = -1
        EndIf
      EndIf
      If *g\Dragging
        ; cerca de los bordes, desplazar
        my = CanvasMouseY(*g)
        RowH = TreeRowHeight(*g, ThemeOf(*g))
        If my < RowH / 2
          *g\Top = *g\Top - 1 : TreeClampTop(*g)
        ElseIf my > *g\Height - RowH / 2
          *g\Top = *g\Top + 1 : TreeClampTop(*g)
        EndIf
        TreeDropCalc(*g)
        Redraw(*g)
      Else
        TreeHit(*g, @Row)
        p = TreeButtonAtMouse(*g, Row\i)
        If Row\i <> *g\HoverRow Or p <> *g\HoverBtn : *g\HoverRow = Row\i : *g\HoverBtn = p : RedrawMain(*g) : EndIf
      EndIf

    Case #PB_EventType_LeftButtonUp
      If *g\PressBtn <> -1
        TreeHit(*g, @Row)
        If Row\i >= 0 And TreeButtonAtMouse(*g, Row\i) = *g\PressBtn
          *it = *g\Vis(Row\i)
          If *it\Index = *g\PressBtnItem
            *it\BtnOn = *it\BtnOn ! (1 << *g\PressBtn)   ; cambia de estado
            *g\ClickedItem   = *it\Index
            *g\ClickedButton = *g\PressBtn
            RedrawMain(*g)
            PostGadgetEvent(*g, #RadEventType_ItemButton)
          EndIf
        EndIf
        *g\PressBtn = -1
        ProcedureReturn
      EndIf
      If *g\Dragging
        TreeDragEnd(*g, #True)
      Else
        *g\DragArmed = #False
      EndIf

    Case #PB_EventType_LeftButtonDown, #PB_EventType_RightButtonDown
      If *g\Focused = #False : SetActiveGadget(*g\Gadget) : EndIf
      Part = TreeHit(*g, @Row)
      ; botón de elemento: no selecciona, no despliega ni arrastra, no manda clic
      If Part = #TreePart_Button And Type = #PB_EventType_LeftButtonDown
        *g\ClickValid = #False
        *it = *g\Vis(Row\i)
        *g\PressBtn = TreeButtonAtMouse(*g, Row\i)
        *g\PressBtnItem = *it\Index
        ProcedureReturn
      EndIf
      If Part = #TreePart_Button : Part = #TreePart_Item : EndIf   ; clic derecho: como en la fila
      *g\ClickValid = Bool(Part = #TreePart_Item Or Part = #TreePart_Check)
      If Row\i >= 0
        *it = *g\Vis(Row\i)
        If Part = #TreePart_Expander And Type = #PB_EventType_LeftButtonDown
          TreeSetExpanded(*g, *it\Index, Bool(*it\Expanded = #False))
          Redraw(*g)
        Else
          TreeSelect(*g, *it\Index, #True)
          If Part = #TreePart_Check And Type = #PB_EventType_LeftButtonDown : TreeToggleCheck(*g, *it\Index) : EndIf
          If Part = #TreePart_Item And Type = #PB_EventType_LeftButtonDown And *g\DragDrop And *g\Disabled = #False
            *g\DragArmed = #True : *g\DragSrc = *it\Index
            *g\PressX = CanvasMouseX(*g) : *g\PressY = CanvasMouseY(*g)
          EndIf
        EndIf
      EndIf

    Case #PB_EventType_LeftDoubleClick
      Part = TreeHit(*g, @Row)
      *g\DoubleValid = Bool(Part = #TreePart_Item)
      If Part = #TreePart_Item
        *it = *g\Vis(Row\i)
        If *it\HasKids : TreeSetExpanded(*g, *it\Index, Bool(*it\Expanded = #False)) : Redraw(*g) : EndIf
      EndIf

    Case #PB_EventType_MouseWheel
      *g\Top = *g\Top - GetGadgetAttribute(*g\Gadget, #PB_Canvas_WheelDelta) * WheelLines
      TreeClampTop(*g)
      TreeHit(*g, @Row) : *g\HoverRow = Row\i : *g\HoverBtn = TreeButtonAtMouse(*g, Row\i)
      Redraw(*g)

    Case #PB_EventType_KeyDown
      Key  = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
      If *g\Dragging
        If Key = #PB_Shortcut_Escape : TreeDragEnd(*g, #False) : EndIf
        ProcedureReturn
      EndIf
      Rows = TreeVisibleRows(*g)
      *cur = TreeItem(*g, *g\State)
      CurRow = -1
      If *cur : CurRow = *cur\Row : EndIf
      Select Key
        Case #PB_Shortcut_Up       : TreeSelectRow(*g, CurRow - 1, #True)
        Case #PB_Shortcut_Down     : TreeSelectRow(*g, CurRow + 1, #True)
        Case #PB_Shortcut_PageUp   : TreeSelectRow(*g, CurRow - Rows + 1, #True)
        Case #PB_Shortcut_PageDown : TreeSelectRow(*g, CurRow + Rows - 1, #True)
        Case #PB_Shortcut_Home     : TreeSelectRow(*g, 0, #True)
        Case #PB_Shortcut_End      : TreeSelectRow(*g, *g\VisCount - 1, #True)
        Case #PB_Shortcut_Right, #PB_Shortcut_Add
          If *cur And *cur\HasKids
            If *cur\Expanded = #False
              TreeSetExpanded(*g, *cur\Index, #True) : Redraw(*g)
            ElseIf Key = #PB_Shortcut_Right
              TreeSelect(*g, *cur\Index + 1, #True)
            EndIf
          EndIf
        Case #PB_Shortcut_Left, #PB_Shortcut_Subtract
          If *cur
            If *cur\HasKids And *cur\Expanded
              TreeSetExpanded(*g, *cur\Index, #False) : Redraw(*g)
            ElseIf Key = #PB_Shortcut_Left
              p = TreeParent(*g, *cur\Index)
              If p >= 0 : TreeSelect(*g, p, #True) : EndIf
            EndIf
          EndIf
        Case #PB_Shortcut_Space
          If *cur And (*g\Flags & #PB_Tree_CheckBoxes) : TreeToggleCheck(*g, *cur\Index) : EndIf
      EndSelect

    Case #PB_EventType_Input
      c = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Input)
      If c = '*'
        ; abre todo el nodo seleccionado
        *cur = TreeItem(*g, *g\State)
        If *cur
          ForEach *g\Items()
            If *g\Items()\Index >= *cur\Index
              If *g\Items()\Index > *cur\Index And *g\Items()\Level <= *cur\Level : Break : EndIf
              *g\Items()\Expanded = #True
            EndIf
          Next
          *g\VisDirty = #True : Redraw(*g)
        EndIf
      ElseIf c > 32 And c <> '+' And c <> '-'
        Row\i = TreeFindChar(*g, Chr(c))
        If Row\i >= 0 : TreeSelectRow(*g, Row\i, #True) : EndIf
      EndIf
  EndSelect
EndProcedure

;--- Métodos -----------------------------------------------------------------------------

; Estado de los botones en un elemento nuevo
Procedure.i TreeBtnDefaults(*g.RadTree)
  Protected Bits, b
  ForEach *g\Buttons()
    If *g\Buttons()\Default : Bits = Bits | (1 << b) : EndIf
    b + 1
  Next
  ProcedureReturn Bits
EndProcedure

Procedure.i TreeAddItem(*g.RadTree, Position, Text$, ImageID, Flags)
  Protected n = ListSize(*g\Items()), Index
  If Position < 0 Or Position >= n
    LastElement(*g\Items()) : AddElement(*g\Items()) : Index = n
  Else
    SelectElement(*g\Items(), Position) : InsertElement(*g\Items()) : Index = Position
    If *g\State >= Position : *g\State = *g\State + 1 : EndIf
  EndIf
  *g\Items()\Text$      = Text$
  *g\Items()\Level      = MaxI(Flags, 0)
  *g\Items()\Front      = -1
  *g\Items()\Back       = -1
  *g\Items()\BadgeColor = -1
  *g\Items()\IconColor  = -1
  If ImageID : IconSet(@*g\Items()\Icon, ImageID, 0, 0) : EndIf
  *g\Items()\BtnOn    = TreeBtnDefaults(*g)
  *g\Dirty = #True
  ProcedureReturn Index
EndProcedure

Procedure TreeFreeIcon(*it.RadTreeItem)
  If *it\Icon\TintImg And IsImage(*it\Icon\TintImg) : FreeImage(*it\Icon\TintImg) : EndIf
EndProcedure

; Quita el elemento y sus hijos
Procedure TreeRemoveItem(*g.RadTree, Item)
  Protected *it.RadTreeItem = TreeItem(*g, Item), Level, Count = 1, i, *nx.RadTreeItem
  If *it = 0 : ProcedureReturn : EndIf
  *g\Dragging = #False : *g\DragArmed = #False : *g\DropTarget = -1
  Level = *it\Level
  While Item + Count < *g\AllCount
    *nx = *g\All(Item + Count)
    If *nx\Level <= Level : Break : EndIf
    Count + 1
  Wend
  SelectElement(*g\Items(), Item)
  For i = 1 To Count
    TreeFreeIcon(@*g\Items())
    DeleteElement(*g\Items(), #True)
    If i < Count And ListIndex(*g\Items()) <> Item : SelectElement(*g\Items(), Item) : EndIf
  Next
  If *g\State >= Item And *g\State < Item + Count
    *g\State = -1
  ElseIf *g\State >= Item + Count
    *g\State = *g\State - Count
  EndIf
  *g\Dirty = #True
EndProcedure

Procedure TreeClearItems(*g.RadTree)
  *g\Dragging = #False : *g\DragArmed = #False : *g\DropTarget = -1
  ForEach *g\Items() : TreeFreeIcon(@*g\Items()) : Next
  ClearList(*g\Items())
  *g\State = -1 : *g\Top = 0
  *g\Dirty = #True
EndProcedure

Procedure.i TreeCountItems(*g.RadTree)
  ProcedureReturn ListSize(*g\Items())
EndProcedure

Procedure TreeSetItemText(*g.RadTree, Item, Text$, Column)
  Protected *it.RadTreeItem = TreeItem(*g, Item)
  If *it : *it\Text$ = Text$ : EndIf
EndProcedure

Procedure.s TreeGetItemText(*g.RadTree, Item, Column)
  Protected *it.RadTreeItem = TreeItem(*g, Item)
  If *it : ProcedureReturn *it\Text$ : EndIf
  ProcedureReturn ""
EndProcedure

Procedure TreeSetItemState(*g.RadTree, Item, State)
  Protected *it.RadTreeItem = TreeItem(*g, Item)
  If *it = 0 : ProcedureReturn : EndIf
  If State & #PB_Tree_Expanded  : TreeSetExpanded(*g, Item, #True)  : EndIf
  If State & #PB_Tree_Collapsed : TreeSetExpanded(*g, Item, #False) : EndIf
  ; La casilla, como en el nativo: siempre la que dice el estado
  If State & #PB_Tree_Inbetween
    *it\Checked = 2
  ElseIf State & #PB_Tree_Checked
    *it\Checked = 1
  Else
    *it\Checked = 0
  EndIf
  If State & #PB_Tree_Selected
    TreeReveal(*g, Item)
    *g\State = Item
    TreeEnsureVisible(*g, Item)
  ElseIf *g\State = Item And (State & (#PB_Tree_Expanded | #PB_Tree_Collapsed)) = 0
    *g\State = -1
  EndIf
EndProcedure

Procedure.i TreeGetItemState(*g.RadTree, Item)
  Protected *it.RadTreeItem = TreeItem(*g, Item), State
  If *it = 0 : ProcedureReturn 0 : EndIf
  If *g\State = Item : State = State | #PB_Tree_Selected : EndIf
  If *it\HasKids
    If *it\Expanded : State = State | #PB_Tree_Expanded : Else : State = State | #PB_Tree_Collapsed : EndIf
  EndIf
  If *it\Checked = 1 : State = State | #PB_Tree_Checked : EndIf
  If *it\Checked = 2 : State = State | #PB_Tree_Inbetween : EndIf
  ProcedureReturn State
EndProcedure

Procedure.i TreeGetItemAttribute(*g.RadTree, Item, Attribute, Column)
  Protected *it.RadTreeItem = TreeItem(*g, Item)
  If *it And Attribute = #PB_Tree_SubLevel : ProcedureReturn *it\Level : EndIf
  ProcedureReturn 0
EndProcedure

Procedure TreeSetItemData(*g.RadTree, Item, Value)
  Protected *it.RadTreeItem = TreeItem(*g, Item)
  If *it : *it\Data = Value : EndIf
EndProcedure

Procedure.i TreeGetItemData(*g.RadTree, Item)
  Protected *it.RadTreeItem = TreeItem(*g, Item)
  If *it : ProcedureReturn *it\Data : EndIf
  ProcedureReturn 0
EndProcedure

Procedure TreeSetItemImage(*g.RadTree, Item, ImageID)
  Protected *it.RadTreeItem = TreeItem(*g, Item)
  If *it
    If ImageID : IconSet(@*it\Icon, ImageID, 0, 0) : Else : IconSet(@*it\Icon, #PB_Default, 0, 0) : EndIf
  EndIf
EndProcedure

Procedure TreeSetItemColor(*g.RadTree, Item, ColorType, Color, Column)
  Protected *it.RadTreeItem = TreeItem(*g, Item)
  If *it
    Select ColorType
      Case #PB_Gadget_FrontColor : *it\Front = Color : *it\FrontTheme = 0
      Case #PB_Gadget_BackColor  : *it\Back  = Color : *it\BackTheme  = 0
      Case #PB_Gadget_FrontColor | #RadItemColor_Theme : *it\FrontTheme = Color + 1 : *it\Front = -1
      Case #PB_Gadget_BackColor  | #RadItemColor_Theme : *it\BackTheme  = Color + 1 : *it\Back  = -1
    EndSelect
  EndIf
EndProcedure

Procedure.i TreeGetItemColor(*g.RadTree, Item, ColorType, Column)
  Protected *it.RadTreeItem = TreeItem(*g, Item)
  If *it
    Select ColorType
      Case #PB_Gadget_FrontColor : ProcedureReturn ItemColorOf(*it\Front, *it\FrontTheme, ThemeOf(*g))
      Case #PB_Gadget_BackColor  : ProcedureReturn ItemColorOf(*it\Back, *it\BackTheme, ThemeOf(*g))
      Case #PB_Gadget_FrontColor | #RadItemColor_Theme : ProcedureReturn *it\FrontTheme - 1
      Case #PB_Gadget_BackColor  | #RadItemColor_Theme : ProcedureReturn *it\BackTheme - 1
    EndSelect
  EndIf
  ProcedureReturn -1
EndProcedure

Procedure TreeSetState(*g.RadTree, State)
  If TreeItem(*g, State)
    TreeReveal(*g, State)
    *g\State = State
    TreeEnsureVisible(*g, State)
  Else
    *g\State = -1
  EndIf
EndProcedure

Procedure.s TreeGetText(*g.RadTree)
  ProcedureReturn TreeGetItemText(*g, *g\State, 0)
EndProcedure

Procedure TreeSetAttribute(*g.RadTree, Attribute, Value)
  If Attribute = #RadList_SoftSelect : *g\SoftSelect = Bool(Value) : EndIf
  If Attribute = #RadListView_ButtonsLeft : *g\ButtonsLeft = Bool(Value) : EndIf
  If Attribute = #RadTree_DragDrop
    *g\DragDrop = Bool(Value)
    If *g\DragDrop = #False And (*g\Dragging Or *g\DragArmed) : TreeDragEnd(*g, #False) : EndIf
  EndIf
EndProcedure

Procedure.i TreeGetAttribute(*g.RadTree, Attribute)
  If Attribute = #RadList_SoftSelect : ProcedureReturn *g\SoftSelect : EndIf
  If Attribute = #RadTree_DragDrop : ProcedureReturn *g\DragDrop : EndIf
  If Attribute = #RadListView_ButtonsLeft : ProcedureReturn *g\ButtonsLeft : EndIf
  ProcedureReturn 0
EndProcedure

Procedure TreeFree(*g.RadTree)
  ForEach *g\Items() : TreeFreeIcon(@*g\Items()) : Next
  ForEach *g\Buttons() : ItemButtonFree(@*g\Buttons()) : Next
  ClearList(*g\Buttons())
EndProcedure

;--- API pública propia ---------------------------------------------------------------------

Procedure RadSetGadgetItemBadge(Gadget, Item, Text$, Color = #PB_Default)
  Protected *g.RadTree = GetRad(Gadget), *it.RadTreeItem
  If *g And *g\Type = #RadType_Segment : SegmentSetBadge(*g, Item, Text$, Color) : ProcedureReturn : EndIf
  If *g = 0 Or *g\Type <> #RadType_Tree : ProcedureReturn : EndIf
  *it = TreeItem(*g, Item)
  If *it
    *it\Badge$ = Text$
    If Color = #PB_Default : *it\BadgeColor = -1 : Else : *it\BadgeColor = ToRGBA(Color) : EndIf
    RedrawLater(*g)
  EndIf
EndProcedure

Procedure RadSetGadgetItemIcon(Gadget, Item, Image, Flags = 0, Color = #PB_Default)
  Protected *g.RadTree = GetRad(Gadget), *it.RadTreeItem
  If *g = 0 Or *g\Type <> #RadType_Tree : ProcedureReturn : EndIf
  *it = TreeItem(*g, Item)
  If *it
    IconSet(@*it\Icon, Image, Flags, 0)
    If Color = #PB_Default : *it\IconColor = -1 : Else : *it\IconColor = ToRGBA(Color) : EndIf
    RedrawLater(*g)
  EndIf
EndProcedure

; Último #RadEventType_ItemDrop: elemento arrastrado, elemento de destino y posición
Procedure.i RadGetDragItem(Gadget)
  Protected *g.RadTree = GetRad(Gadget)
  If *g And *g\Type = #RadType_Tree : ProcedureReturn *g\DragItem : EndIf
  ProcedureReturn -1
EndProcedure

Procedure.i RadGetDropItem(Gadget)
  Protected *g.RadTree = GetRad(Gadget)
  If *g And *g\Type = #RadType_Tree : ProcedureReturn *g\DropItem : EndIf
  ProcedureReturn -1
EndProcedure

Procedure.i RadGetDropPosition(Gadget)
  Protected *g.RadTree = GetRad(Gadget)
  If *g And *g\Type = #RadType_Tree : ProcedureReturn *g\DropItemPos : EndIf
  ProcedureReturn -1
EndProcedure

; Mueve un elemento con toda su rama (texto, iconos, colores, datos, casillas,
; insignias y nodos abiertos) antes, dentro (primer hijo) o después de Target.
; Devuelve su nuevo índice, o -1 si no se puede (Target en la rama de Item).
Procedure.i RadMoveTreeItem(Gadget, Item, Target, Position)
  Protected *g.RadTree = GetRad(Gadget), Result = -1
  If *g And *g\Type = #RadType_Tree
    Result = TreeMoveItem(*g, Item, Target, Position)
    If Result >= 0 : TreeEnsureVisible(*g, Result) : RedrawLater(*g) : EndIf
  EndIf
  ProcedureReturn Result
EndProcedure

Procedure.i RadTreeGadget(Gadget, x, y, Width, Height, Flags = 0)
  Protected *g.RadTree = AllocateStructure(RadTree), Result, Sb
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type             = #RadType_Tree
  *g\DoubleAware = #True
  *g\Flags            = Flags
  *g\State            = -1
  *g\HoverRow         = -1
  *g\DragSrc          = -1
  *g\DropTarget       = -1
  *g\DragItem         = -1
  *g\DropItem         = -1
  *g\DropItemPos      = -1
  *g\HoverBtn         = -1
  *g\PressBtn         = -1
  *g\ClickedItem      = -1
  *g\ClickedButton    = -1
  *g\Focusable        = #True
  *g\Dirty            = #True
  *g\Draw             = @TreeDraw()
  *g\Animated         = #True
  *g\AnimOwn         = #True
  *g\OnEvent          = @TreeEvent()
  *g\Layout           = @TreeLayout()
  *g\Filter           = @TreeFilter()
  *g\SetState         = @TreeSetState()
  *g\GetText          = @TreeGetText()
  *g\AddItem          = @TreeAddItem()
  *g\RemoveItem       = @TreeRemoveItem()
  *g\ClearItems       = @TreeClearItems()
  *g\CountItems       = @TreeCountItems()
  *g\SetItemText      = @TreeSetItemText()
  *g\GetItemText      = @TreeGetItemText()
  *g\SetItemState     = @TreeSetItemState()
  *g\GetItemState     = @TreeGetItemState()
  *g\GetItemAttribute = @TreeGetItemAttribute()
  *g\SetItemData      = @TreeSetItemData()
  *g\GetItemData      = @TreeGetItemData()
  *g\SetItemImage     = @TreeSetItemImage()
  *g\SetItemColor     = @TreeSetItemColor()
  *g\GetItemColor     = @TreeGetItemColor()
  *g\SetAttribute     = @TreeSetAttribute()
  *g\GetAttribute     = @TreeGetAttribute()
  *g\OnFree           = @TreeFree()
  Result = CreateRad(*g, Gadget, x, y, Width, Height)
  If Result
    *g\ScrollW = 14
    Sb = RadScrollBarGadget(#PB_Any, x, y, *g\ScrollW, Height, 0, 0, 1, #PB_ScrollBar_Vertical)
    *g\Scroll = GetRad(Sb)
    If *g\Scroll
      *g\Scroll\Notify = @TreeScrollNotify()
      AttachPart(*g, *g\Scroll)
    EndIf
    Redraw(*g)
  EndIf
  ProcedureReturn Result
EndProcedure

;--- Botones de elemento (ListView y Tree) ---------------------------------------------------

Procedure.i TreeAddItemButton(*g.RadTree, Image, ImageOff, State, Flags)
  Protected b
  If ListSize(*g\Buttons()) >= #ListBtnMax : ProcedureReturn -1 : EndIf
  b = ListSize(*g\Buttons())
  LastElement(*g\Buttons())
  AddElement(*g\Buttons())
  ItemButtonInit(@*g\Buttons(), Image, ImageOff, State, Flags)
  ForEach *g\Items()
    If State
      *g\Items()\BtnOn = *g\Items()\BtnOn | (1 << b)
    Else
      *g\Items()\BtnOn = *g\Items()\BtnOn & ~(1 << b)
    EndIf
    *g\Items()\BtnHidden = *g\Items()\BtnHidden & ~(1 << b)
  Next
  RedrawLater(*g)
  ProcedureReturn b
EndProcedure

Procedure TreeClearItemButtons(*g.RadTree)
  ForEach *g\Buttons() : ItemButtonFree(@*g\Buttons()) : Next
  ClearList(*g\Buttons())
  ForEach *g\Items() : *g\Items()\BtnOn = 0 : *g\Items()\BtnHidden = 0 : Next
  *g\HoverBtn = -1 : *g\PressBtn = -1
  RedrawLater(*g)
EndProcedure

; Bits del elemento Item (BtnOn y BtnHidden seguidos) o 0
Procedure.i TreeItemBtnBits(*g.RadTree, Item)
  Protected *it.RadTreeItem = TreeItem(*g, Item)
  If *it : ProcedureReturn @*it\BtnOn : EndIf
  ProcedureReturn 0
EndProcedure

; Botones y bits de un ListView o un Tree
Structure RadItemBtnBits
  BtnOn.i
  BtnHidden.i
EndStructure

Procedure.i ItemButtonCountOf(*g.RadGadget)
  Protected *lv.RadListView = *g, *tr.RadTree = *g
  If *g = 0 : ProcedureReturn -1 : EndIf
  Select *g\Type
    Case #RadType_ListView : ProcedureReturn ListSize(*lv\Buttons())
    Case #RadType_Tree     : ProcedureReturn ListSize(*tr\Buttons())
  EndSelect
  ProcedureReturn -1                      ; no admite botones
EndProcedure

Procedure.i ItemBtnBitsOf(*g.RadGadget, Item)
  Select *g\Type
    Case #RadType_ListView : ProcedureReturn ListItemBtnBits(*g, Item)
    Case #RadType_Tree     : ProcedureReturn TreeItemBtnBits(*g, Item)
  EndSelect
  ProcedureReturn 0
EndProcedure

; Añade un botón a todas las filas (también a las que se añadan después). Image:
; estado #True; ImageOff: estado #False (#PB_Default = la misma, más tenue). State:
; el de las filas (las que ya hay y las nuevas). Devuelve su número o -1.
Procedure.i RadAddGadgetItemButton(Gadget, Image, ImageOff = #PB_Default, State = #True, Flags = #RadIcon_Tint)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    Select *g\Type
      Case #RadType_ListView : ProcedureReturn ListAddItemButton(*g, Image, ImageOff, State, Flags)
      Case #RadType_Tree     : ProcedureReturn TreeAddItemButton(*g, Image, ImageOff, State, Flags)
    EndSelect
  EndIf
  ProcedureReturn -1
EndProcedure

Procedure RadClearGadgetItemButtons(Gadget)
  Protected *g.RadGadget = GetRad(Gadget)
  If *g
    Select *g\Type
      Case #RadType_ListView : ListClearItemButtons(*g)
      Case #RadType_Tree     : TreeClearItemButtons(*g)
    EndSelect
  EndIf
EndProcedure

Procedure.i RadCountGadgetItemButtons(Gadget)
  ProcedureReturn MaxI(ItemButtonCountOf(GetRad(Gadget)), 0)
EndProcedure

; State: #True, #False o #RadItemButton_Hidden (esa fila no tiene el botón)
Procedure RadSetGadgetItemButtonState(Gadget, Item, Button, State)
  Protected *g.RadGadget = GetRad(Gadget), *bits.RadItemBtnBits
  If Button < 0 Or Button >= ItemButtonCountOf(*g) : ProcedureReturn : EndIf
  *bits = ItemBtnBitsOf(*g, Item)
  If *bits = 0 : ProcedureReturn : EndIf
  If State = #RadItemButton_Hidden
    *bits\BtnHidden = *bits\BtnHidden | (1 << Button)
  Else
    *bits\BtnHidden = *bits\BtnHidden & ~(1 << Button)
    If State
      *bits\BtnOn = *bits\BtnOn | (1 << Button)
    Else
      *bits\BtnOn = *bits\BtnOn & ~(1 << Button)
    EndIf
  EndIf
  RedrawLater(*g)
EndProcedure

Procedure.i RadGetGadgetItemButtonState(Gadget, Item, Button)
  Protected *g.RadGadget = GetRad(Gadget), *bits.RadItemBtnBits
  If Button < 0 Or Button >= ItemButtonCountOf(*g) : ProcedureReturn #False : EndIf
  *bits = ItemBtnBitsOf(*g, Item)
  If *bits = 0 : ProcedureReturn #False : EndIf
  If *bits\BtnHidden & (1 << Button) : ProcedureReturn #RadItemButton_Hidden : EndIf
  ProcedureReturn Bool(*bits\BtnOn & (1 << Button))
EndProcedure

; Elemento y botón de la última pulsación (#RadEventType_ItemButton)
Procedure.i RadGetGadgetClickedItem(Gadget)
  Protected *g.RadGadget = GetRad(Gadget), *lv.RadListView = *g, *tr.RadTree = *g
  If *g
    Select *g\Type
      Case #RadType_ListView : ProcedureReturn *lv\ClickedItem
      Case #RadType_Tree     : ProcedureReturn *tr\ClickedItem
    EndSelect
  EndIf
  ProcedureReturn -1
EndProcedure

Procedure.i RadGetGadgetClickedButton(Gadget)
  Protected *g.RadGadget = GetRad(Gadget), *lv.RadListView = *g, *tr.RadTree = *g
  If *g
    Select *g\Type
      Case #RadType_ListView : ProcedureReturn *lv\ClickedButton
      Case #RadType_Tree     : ProcedureReturn *tr\ClickedButton
    EndSelect
  EndIf
  ProcedureReturn -1
EndProcedure
