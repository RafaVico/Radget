;==============================================================================
; Radget - RadPanelGadget
;------------------------------------------------------------------------------
; RadPanelGadget(#Gadget, x, y, Ancho, Alto)
;   Como el estándar:
;     RadPanelGadget(#Panel, ...)
;       RadAddGadgetItem(#Panel, -1, "Pestaña 1")   ; abre la lista de la pestaña
;         ...gadgets...
;       RadAddGadgetItem(#Panel, -1, "Pestaña 2")   ; cierra la anterior y abre esta
;         ...gadgets...
;     RadCloseGadgetList()                           ; uno solo al final (CloseGadgetList() con las macros)
;   Para añadir gadgets después: RadOpenGadgetList(#Panel, Pestaña) ... RadCloseGadgetList()
;   (o RadAddGadgetItem(#Panel, -1, "Nueva") ... RadCloseGadgetList())
; Estado: Get/SetGadgetState = pestaña activa.
; Elementos: Count/Remove/ClearGadgetItems, Get/SetGadgetItemText.
; Atributos (Get): #PB_Panel_ItemWidth, #PB_Panel_ItemHeight, #PB_Panel_TabHeight
; Teclado (con foco en las pestañas): Izquierda/Derecha, Inicio/Fin.
; Eventos: #PB_EventType_Change al cambiar de pestaña.
;
; Cada pestaña es un contenedor (canvas) colocado sobre la zona de contenido;
; las inactivas están ocultas. Mover/ocultar el panel con las funciones Rad*.
;==============================================================================

Structure RadPanelTab
  Title$
  *Box.RadContainer
  X.d                 ; posición y ancho de la pestaña (del último dibujado)
  W.d
EndStructure

Structure RadPanel Extends RadGadget
  List Tabs.RadPanelTab()
  HoverTab.i
  OpenBox.i           ; contenedor de la pestaña cuya lista se abrió al añadirla
EndStructure

Procedure.d PanelTabHeight(*g.RadPanel, *t.RadTheme)
  ProcedureReturn Round(GadgetLineHeight(*g, *t) + 12, #PB_Round_Nearest)
EndProcedure

; Margen entre el borde del panel y la zona de contenido (evita las esquinas redondeadas)
Procedure.i PanelInset(*t.RadTheme)
  ProcedureReturn Round(MaxD(*t\Value[#RadValue_BorderWidth], 1), #PB_Round_Up) + 1 + Round(*t\Value[#RadValue_Radius] * 0.3, #PB_Round_Down)
EndProcedure

Procedure PanelTabDraw(*g.RadContainer, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  If ShapePass() : DrawBackground(*t\Color[#RadColor_WindowBack], Width, Height) : EndIf
EndProcedure

; Coloca los contenedores de las pestañas y muestra solo la activa
Procedure PanelLayout(*g.RadPanel)
  Protected *t.RadTheme = ThemeOf(*g), m = PanelInset(*t)
  Protected th = Round(PanelTabHeight(*g, *t), #PB_Round_Up), i, Hide
  Protected gx = GadgetX(*g\Gadget), gy = GadgetY(*g\Gadget), gw = GadgetWidth(*g\Gadget), gh = GadgetHeight(*g\Gadget)
  ForEach *g\Tabs()
    If *g\Tabs()\Box
      PlaceGadget(*g\Tabs()\Box\Gadget, gx + m, gy + th + m - 1, gw - 2 * m, gh - th - 2 * m + 1)
      Hide = Bool(i <> *g\State Or *g\Hidden)
      If *g\Tabs()\Box\Hidden <> Hide
        *g\Tabs()\Box\Hidden = Hide
        HideGadget(*g\Tabs()\Box\Gadget, Hide)
      EndIf
    EndIf
    i + 1
  Next
EndProcedure

Procedure PanelDraw(*g.RadPanel, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected bw.d = MaxD(*t\Value[#RadValue_BorderWidth], 1), r.d = *t\Value[#RadValue_Radius]
  Protected th.d = PanelTabHeight(*g, *t), x.d, w.d, Total.d, Avail.d, k.d, i, Fill, Border, Color, Active
  Protected PadX.d = 12

  DrawBackground(*t\Color[#RadColor_WindowBack], Width, Height)
  If *g\Disabled : Border = *t\Color[#RadColor_BorderDisabled] : Else : Border = *t\Color[#RadColor_Border] : EndIf
  ; marco del contenido
  DrawRoundBox(0, th - bw, Width, Height - th + bw, r, *t\Color[#RadColor_WindowBack], Border, bw)

  ApplyFont(*g, *t)
  ; anchos de las pestañas (se ajustan si no caben)
  ForEach *g\Tabs()
    *g\Tabs()\W = MaxD(TextW(*g\Tabs()\Title$) + 2 * PadX, 40)
    Total = Total + *g\Tabs()\W
  Next
  Avail = Width - 8
  k = 1
  If Total > Avail And Total > 0 : k = Avail / Total : EndIf
  x = 4
  ForEach *g\Tabs()
    *g\Tabs()\X = x
    *g\Tabs()\W = Round(*g\Tabs()\W * k, #PB_Round_Down)
    x = x + *g\Tabs()\W
  Next

  i = 0
  ForEach *g\Tabs()
    x = *g\Tabs()\X : w = *g\Tabs()\W
    Active = Bool(i = *g\State)
    If ShapePass()
      If Active
        Fill = *t\Color[#RadColor_WindowBack]
      ElseIf i = *g\HoverTab And *g\Disabled = #False
        Fill = *t\Color[#RadColor_ControlHover]
      Else
        Fill = *t\Color[#RadColor_Control]
      EndIf
      ; pestaña con las esquinas superiores redondeadas
      MovePathCursor(x + bw / 2, th)
      AddPathLine(x + bw / 2, MinD(r, 6) + bw / 2 + 2)
      AddPathArc(x + bw / 2, 2 + bw / 2, x + w - bw / 2, 2 + bw / 2, MinD(r, 6))
      AddPathArc(x + w - bw / 2, 2 + bw / 2, x + w - bw / 2, th, MinD(r, 6))
      AddPathLine(x + w - bw / 2, th)
      VectorSourceColor(Fill)
      FillPath(#PB_Path_Preserve)
      VectorSourceColor(Border)
      StrokePath(bw)
      If Active
        ; une la pestaña activa con el contenido (tapa la línea del marco)
        VectorSourceColor(*t\Color[#RadColor_WindowBack])
        AddPathBox(x + bw, th - bw - 0.5, w - 2 * bw, bw + 1)
        FillPath()
        If *g\Focused And *g\Disabled = #False
          VectorSourceColor(*t\Color[#RadColor_FocusRing])
          AddPathBox(x + 4, 3, w - 8, 2)
          FillPath()
        EndIf
      EndIf
    EndIf
    Color = GadgetTextColor(*g, *t)
    DrawTextBox(*g\Tabs()\Title$, x + 6, 2, w - 12, th - 2, #RadAlign_Center, Color)
    i + 1
  Next
EndProcedure

Procedure.i PanelTabAtMouse(*g.RadPanel)
  Protected *t.RadTheme = ThemeOf(*g), mx.d = CanvasMouseX(*g), my.d = CanvasMouseY(*g), i
  If my < 0 Or my >= PanelTabHeight(*g, *t) : ProcedureReturn -1 : EndIf
  ForEach *g\Tabs()
    If mx >= *g\Tabs()\X And mx < *g\Tabs()\X + *g\Tabs()\W : ProcedureReturn i : EndIf
    i + 1
  Next
  ProcedureReturn -1
EndProcedure

Procedure PanelSelect(*g.RadPanel, Tab, Notify)
  If Tab < 0 Or Tab >= ListSize(*g\Tabs()) Or Tab = *g\State : ProcedureReturn : EndIf
  *g\State = Tab
  Redraw(*g)
  If Notify : PostGadgetEvent(*g, #PB_EventType_Change) : EndIf
EndProcedure

Procedure.i PanelFilter(*g.RadPanel, Type)
  If IsRadPosted() And Type = #PB_EventType_Change : ProcedureReturn Type : EndIf
  ProcedureReturn #RadEventType_Ignored
EndProcedure

Procedure PanelEvent(*g.RadPanel, Type)
  Protected Tab
  Select Type
    Case #PB_EventType_MouseMove
      Tab = PanelTabAtMouse(*g)
      If Tab <> *g\HoverTab : *g\HoverTab = Tab : Redraw(*g) : EndIf
    Case #PB_EventType_MouseLeave
      *g\HoverTab = -1 : Redraw(*g)
    Case #PB_EventType_LeftButtonDown
      Tab = PanelTabAtMouse(*g)
      If Tab <> -1
        If *g\Focused = #False : SetActiveGadget(*g\Gadget) : EndIf
        PanelSelect(*g, Tab, #True)
      EndIf
    Case #PB_EventType_KeyDown
      Select GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
        Case #PB_Shortcut_Left  : PanelSelect(*g, *g\State - 1, #True)
        Case #PB_Shortcut_Right : PanelSelect(*g, *g\State + 1, #True)
        Case #PB_Shortcut_Home  : PanelSelect(*g, 0, #True)
        Case #PB_Shortcut_End   : PanelSelect(*g, ListSize(*g\Tabs()) - 1, #True)
      EndSelect
  EndSelect
EndProcedure

;--- Métodos ------------------------------------------------------------------------

Procedure.i PanelAddItem(*g.RadPanel, Position, Text$, ImageID, Flags)
  Protected *box.RadContainer, n = ListSize(*g\Tabs()), Index, *open.RadGadget

  ; si la lista actual es la de una pestaña (la anterior, que sigue abierta, o
  ; una abierta con OpenGadgetList), cerrarla: la nueva se crea junto al panel
  *open = CurrentContainer()
  If *open And *open\Type = #RadType_PanelTab And *open\Owner = *g
    RadCloseGadgetList()
  EndIf
  *g\OpenBox = -1

  *box = AllocateStructure(RadContainer)
  If *box = 0 : ProcedureReturn -1 : EndIf
  *box\Type   = #RadType_PanelTab
  *box\Draw   = @PanelTabDraw()
  *box\Filter = @NoEventFilter()
  If CreateRad(*box, #PB_Any, GadgetX(*g\Gadget), GadgetY(*g\Gadget), 10, 10, #PB_Canvas_Container, #False) = 0
    ProcedureReturn -1
  EndIf
  ; la pestaña pertenece al panel (tema, deshabilitar, ocultar, liberar)
  *box\Parent   = *g
  *box\RootList = *g\RootList
  AttachPart(*g, *box)
  Parts(Str(*box\Gadget)) = *box
  If *g\Disabled : *box\Disabled = #True : DisableGadget(*box\Gadget, #True) : EndIf

  If Position < 0 Or Position >= n
    LastElement(*g\Tabs()) : AddElement(*g\Tabs()) : Index = n
  Else
    SelectElement(*g\Tabs(), Position) : InsertElement(*g\Tabs()) : Index = Position
    If *g\State >= Position : *g\State = *g\State + 1 : EndIf
  EndIf
  *g\Tabs()\Title$ = Text$
  *g\Tabs()\Box    = *box
  If *g\State < 0 : *g\State = 0 : EndIf
  *g\OpenBox = *box\Gadget       ; su lista queda abierta (como el estándar)
  ; ocultar ya las pestañas inactivas
  *box\Hidden = Bool(Index <> *g\State)
  HideGadget(*box\Gadget, *box\Hidden)
  ProcedureReturn Index
EndProcedure

Procedure PanelRemoveItem(*g.RadPanel, Item)
  Protected *box.RadContainer, Num
  If Item < 0 Or Item >= ListSize(*g\Tabs()) : ProcedureReturn : EndIf
  SelectElement(*g\Tabs(), Item)
  *box = *g\Tabs()\Box
  DeleteElement(*g\Tabs())
  If *box
    Num = *box\Gadget
    DetachPart(*g, *box)
    RadFreeGadget(Num)
  EndIf
  If *g\State >= ListSize(*g\Tabs()) : *g\State = ListSize(*g\Tabs()) - 1 : EndIf
EndProcedure

Procedure PanelClearItems(*g.RadPanel)
  While ListSize(*g\Tabs()) > 0
    PanelRemoveItem(*g, 0)
  Wend
  *g\State = -1
EndProcedure

Procedure.i PanelCountItems(*g.RadPanel)
  ProcedureReturn ListSize(*g\Tabs())
EndProcedure

Procedure PanelSetItemText(*g.RadPanel, Item, Text$, Column)
  If Item >= 0 And Item < ListSize(*g\Tabs()) And SelectElement(*g\Tabs(), Item) : *g\Tabs()\Title$ = Text$ : EndIf
EndProcedure

Procedure.s PanelGetItemText(*g.RadPanel, Item, Column)
  If Item >= 0 And Item < ListSize(*g\Tabs()) And SelectElement(*g\Tabs(), Item) : ProcedureReturn *g\Tabs()\Title$ : EndIf
  ProcedureReturn ""
EndProcedure

Procedure PanelSetState(*g.RadPanel, State)
  If State >= 0 And State < ListSize(*g\Tabs()) : *g\State = State : EndIf
EndProcedure

Procedure.i PanelGetAttribute(*g.RadPanel, Attribute)
  Protected *t.RadTheme = ThemeOf(*g), m = PanelInset(*t)
  Protected th = Round(PanelTabHeight(*g, *t), #PB_Round_Up)
  Select Attribute
    Case #PB_Panel_ItemWidth  : ProcedureReturn GadgetWidth(*g\Gadget) - 2 * m
    Case #PB_Panel_ItemHeight : ProcedureReturn GadgetHeight(*g\Gadget) - th - 2 * m + 1
    Case #PB_Panel_TabHeight  : ProcedureReturn th
  EndSelect
  ProcedureReturn 0
EndProcedure

; Lista de gadgets de una pestaña (Item = -1: la activa)
Procedure.i PanelOpenList(*g.RadPanel, Item)
  If Item = -1 : Item = *g\State : EndIf
  If Item >= 0 And Item < ListSize(*g\Tabs()) And SelectElement(*g\Tabs(), Item)
    If *g\Tabs()\Box : ProcedureReturn *g\Tabs()\Box\Gadget : EndIf
  EndIf
  ProcedureReturn -1
EndProcedure

Procedure.i RadPanelGadget(Gadget, x, y, Width, Height)
  Protected *g.RadPanel = AllocateStructure(RadPanel)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type         = #RadType_Panel
  *g\State        = -1
  *g\HoverTab     = -1
  *g\OpenBox      = -1
  *g\Focusable    = #True
  *g\Draw         = @PanelDraw()
  *g\Layout       = @PanelLayout()
  *g\OnEvent      = @PanelEvent()
  *g\Filter       = @PanelFilter()
  *g\SetState     = @PanelSetState()
  *g\GetAttribute = @PanelGetAttribute()
  *g\AddItem      = @PanelAddItem()
  *g\RemoveItem   = @PanelRemoveItem()
  *g\ClearItems   = @PanelClearItems()
  *g\CountItems   = @PanelCountItems()
  *g\SetItemText  = @PanelSetItemText()
  *g\GetItemText  = @PanelGetItemText()
  *g\OpenList     = @PanelOpenList()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height)
EndProcedure
