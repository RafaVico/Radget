;==============================================================================
; Radget - RadComboBoxGadget
;------------------------------------------------------------------------------
; RadComboBoxGadget(#Gadget, x, y, Ancho, Alto [, Flags])
;   #PB_ComboBox_Editable    se puede escribir (usa el motor de edición)
;   #PB_ComboBox_UpperCase / #PB_ComboBox_LowerCase  (editable)
;   #PB_ComboBox_Image       muestra el icono del elemento seleccionado
; Elementos: como ListView (AddGadgetItem admite ImageID o número de imagen).
;   Set/GetGadgetItemColor y RadSetGadgetItemThemeColor: colores de elemento en la
;   lista desplegable; el de texto se ve también en el elegido con el combo cerrado.
; Estado: Get/SetGadgetState = elemento seleccionado (-1 = ninguno).
; Texto: GetGadgetText = texto mostrado. SetGadgetText: en editable cambia el
;   texto; si no, selecciona el elemento con ese texto.
;
; La lista desplegable es una ventana sin borde con un RadListViewGadget en modo
; desplegable (la selección sigue al ratón). Se cierra al elegir, con Escape,
; al hacer clic fuera, al mover la ventana o al pasar el foco a otro gadget.
;
; Ratón: clic para abrir/cerrar (en editable, en la flecha); rueda en la lista.
; Teclado (cerrado): flechas / RePág / AvPág / Inicio / Fin cambian la
;   selección; Alt+Abajo o F4 abre; en no editable, letra inicial y Espacio.
; Teclado (abierto): flechas para moverse, Intro elige, Escape cierra.
; Eventos: #PB_EventType_Change (y Focus / LostFocus en editable)
; SetGadgetColor: FrontColor = texto, BackColor = fondo
;==============================================================================

Structure RadComboBox Extends RadGadget
  EditData.RadEdit
  List Items.RadListItem()
  HoverButton.i       ; ratón sobre la flecha (editable)
  ShowIcon.i
  LogicalFocus.i      ; el usuario está en el combo (o en su desplegable)
  ButtonFade.RadFade  ; resaltado de la flecha (editable)
EndStructure

#ComboMaxRows = 8

#RadEvent_PopupCheck = #PB_Event_FirstCustomValue + 60001
#RadEvent_PopupClose = #PB_Event_FirstCustomValue + 60002

; Desplegable abierto (solo puede haber uno)
Global *PopupCombo.RadComboBox, *PopupList.RadListView
Global PopupWindow.i = -1, PopupParent.i = -1, PopupPick.i = -2
Global PopupListGadget.i = -1, PopupClosing.i, PopupOwnerWindow.i = -1
Global PopupClosedCombo.i = -1, PopupClosedTime.i

Declare ComboClose(Picked)

;--- Utilidades ----------------------------------------------------------------

Procedure.i ComboEditable(*g.RadComboBox)
  ProcedureReturn Bool(*g\Flags & #PB_ComboBox_Editable)
EndProcedure

Procedure.i ComboIsOpen(*g.RadComboBox)
  ProcedureReturn Bool(*PopupCombo = *g And *PopupCombo <> 0)
EndProcedure

Procedure.d ComboButtonWidth(*g.RadComboBox)
  ProcedureReturn MinD(MaxD(*g\Height, 20), *g\Width / 2)
EndProcedure

Procedure.s ComboItemText(*g.RadComboBox, Item)
  If Item >= 0 And Item < ListSize(*g\Items()) And SelectElement(*g\Items(), Item)
    ProcedureReturn *g\Items()\Text$
  EndIf
  ProcedureReturn ""
EndProcedure

Procedure.i ComboFindText(*g.RadComboBox, Text$)
  Protected i
  ForEach *g\Items()
    If *g\Items()\Text$ = Text$ : ProcedureReturn i : EndIf
    i + 1
  Next
  ProcedureReturn -1
EndProcedure

; Cambia la selección; en editable copia el texto. Avisa con Change si Notify.
Procedure ComboSelect(*g.RadComboBox, Item, Notify)
  Protected Old = *g\State
  Item = ClampI(Item, -1, ListSize(*g\Items()) - 1)
  *g\State = Item
  If ComboEditable(*g) And Item >= 0
    *g\Text$ = ComboItemText(*g, Item)
    EditReset(*g, @*g\EditData, #True)
    *g\EditData\Anchor = 0           ; texto seleccionado, como el estándar
  EndIf
  Redraw(*g)
  If Notify And (Item <> Old Or ComboEditable(*g))
    PostGadgetEvent(*g, #PB_EventType_Change)
  EndIf
EndProcedure

;--- Dibujo -------------------------------------------------------------------------

; Objetivo de la animación de apertura (flecha y fondo)
Procedure.d ComboOpenValue(*g.RadComboBox)
  ProcedureReturn Bool(ComboIsOpen(*g))
EndProcedure

Procedure ComboDraw(*g.RadComboBox, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected B.d = ComboButtonWidth(*g), bw.d = *t\Value[#RadValue_BorderWidth], BorderWidth.d = bw
  Protected r.d = *t\Value[#RadValue_Radius], PadX.d = *t\Value[#RadValue_PaddingX] * 0.7
  Protected Fill, Border, Arrow, Content, Open = ComboIsOpen(*g), tx.d, IconS.d, hv.d, dn.d, op.d, ba.d

  DrawBackground(ParentBack(*g), Width, Height)
  ; valores animados: ratón encima, pulsado y abierto (#Anim_Value)
  hv = AnimGet(*g, #Anim_Hover)
  op = AnimGet(*g, #Anim_Value)
  dn = MaxD(AnimGet(*g, #Anim_Down), op)

  If *g\Disabled
    Fill    = *t\Color[#RadColor_ControlDisabled]
    Border  = *t\Color[#RadColor_BorderDisabled]
    Content = *t\Color[#RadColor_TextDisabled]
  Else
    If ComboEditable(*g)
      Fill = *t\Color[#RadColor_Field]
    Else
      Fill = ColorLerp(ColorLerp(*t\Color[#RadColor_Control], *t\Color[#RadColor_ControlHover], hv), *t\Color[#RadColor_ControlPressed], dn)
    EndIf
    If *g\BackColor <> -1 : Fill = *g\BackColor : EndIf
    If *g\Focused Or Open
      Border = *t\Color[#RadColor_FocusRing]
      BorderWidth = *t\Value[#RadValue_FocusWidth]
    Else
      Border = ColorLerp(*t\Color[#RadColor_Border], *t\Color[#RadColor_BorderHover], hv)
    EndIf
    Content = GadgetTextColor(*g, *t)
  EndIf
  DrawRoundBox(0, 0, Width, Height, r, Fill, Border, BorderWidth)

  ; zona de la flecha (editable): resaltado al pasar el ratón y al abrir
  If ComboEditable(*g)
    If *g\HoverButton And *g\Disabled = #False : AnimFade(*g, @*g\ButtonFade, 0) : Else : AnimFade(*g, @*g\ButtonFade, -1) : EndIf
    ba = MaxD(AnimFadeOf(@*g\ButtonFade, 0), op)
    If ShapePass() And *g\Disabled = #False And ba > 0.01
      VectorSourceColor(FadeColor(ColorLerp(*t\Color[#RadColor_ControlHover], *t\Color[#RadColor_ControlPressed], op), ba))
      PathRoundBox(Width - B + 2, BorderWidth + 2, B - BorderWidth - 4, Height - 2 * BorderWidth - 4, MinD(r, 3))
      FillPath()
    EndIf
  EndIf
  ; flecha: se voltea al abrir y al cerrar
  If *g\Disabled : Arrow = *t\Color[#RadColor_TextDisabled] : Else : Arrow = *t\Color[#RadColor_Text] : EndIf
  DrawChevronFlip(Width - B / 2, Height / 2, MinD(B * 0.16, 5), op, Arrow)

  ; contenido
  If ComboEditable(*g)
    EditDraw(*g, @*g\EditData, *t, PadX, Width - B, Height, Content)
  Else
    tx = PadX
    ApplyFont(*g, *t)
    If *g\ShowIcon And *g\State >= 0 And SelectElement(*g\Items(), *g\State)
      If *g\Items()\ImageID
        IconS = MinD(16, Height - 8)
        DrawImageFit(*g\Items()\ImageID, *g\Items()\ImageW, *g\Items()\ImageH, tx, (Height - IconS) / 2, IconS, IconS, 255 - 145 * Bool(*g\Disabled))
        tx = tx + IconS + 6
      EndIf
    EndIf
    ; el elemento elegido con su color de texto (si tiene y el combo está habilitado)
    If *g\Disabled = #False And *g\FrontColor = -1 And *g\State >= 0 And SelectElement(*g\Items(), *g\State)
      If ItemColorOf(*g\Items()\Front, *g\Items()\FrontTheme, *t) <> -1 : Content = ItemColorOf(*g\Items()\Front, *g\Items()\FrontTheme, *t) : EndIf
    EndIf
    DrawTextBox(ComboItemText(*g, *g\State), tx, 0, Width - B - tx, Height, #RadAlign_Left, Content)
  EndIf
EndProcedure

;--- Desplegable -----------------------------------------------------------------

; El ListView del desplegable avisa de que se ha elegido un elemento.
; Se cierra de forma aplazada: estamos dentro del evento de la propia lista.
Procedure ComboPick(*g.RadComboBox, Item)
  PopupPick = Item
  PostEvent(#RadEvent_PopupClose)
EndProcedure

Procedure PopupCloseHandler()
  If *PopupCombo
    If PopupPick <> -2
      ComboClose(#True)
    Else
      ComboClose(#False)
    EndIf
  EndIf
EndProcedure

; Tras perder el foco / desactivarse una ventana: cerrar si ya no se usa
Procedure PopupCheckHandler()
  Protected *g.RadComboBox = *PopupCombo, Active
  If *g = 0 : ProcedureReturn : EndIf
  Active = GetActiveWindow()
  If Active = PopupWindow : ProcedureReturn : EndIf
  ; el ratón está sobre el desplegable: se está usando
  If IsWindow(PopupWindow) And WindowMouseX(PopupWindow) >= 0 And WindowMouseY(PopupWindow) >= 0
    ProcedureReturn
  EndIf
  If Active = PopupParent And GetActiveGadget() = *g\Gadget : ProcedureReturn : EndIf
  ComboClose(#False)
EndProcedure

Procedure PopupWindowEvent()
  PostEvent(#RadEvent_PopupCheck)
EndProcedure

; macOS: el primer clic en el desplegable (que no está activo) solo activa su
; ventana; se simula sobre la lista o su barra
Procedure PopupMacFirstClick()
  If *PopupCombo And *PopupList
    PopupFirstClick(PopupWindow, *PopupList, *PopupList\Scroll)
  EndIf
EndProcedure

Procedure PopupParentEvent()
  ; mover/redimensionar la ventana o hacer clic en su fondo cierra el desplegable
  If *PopupCombo
    PopupPick = -2
    PostEvent(#RadEvent_PopupClose)
  EndIf
EndProcedure

; Un poco después de un LostFocus del combo (o de cerrar el desplegable): si el
; foco no ha vuelto al combo ni está en su desplegable, se avisa con LostFocus
Procedure ComboFocusCheck(*g.RadComboBox)
  If *g\Type <> #RadType_ComboBox Or *g\LogicalFocus = #False : ProcedureReturn : EndIf
  If *g\Focused : ProcedureReturn : EndIf
  If *PopupCombo = *g
    If GetActiveWindow() = PopupWindow : ProcedureReturn : EndIf
    If IsWindow(PopupWindow) And WindowMouseX(PopupWindow) >= 0 And WindowMouseY(PopupWindow) >= 0 : ProcedureReturn : EndIf
  EndIf
  *g\LogicalFocus = #False
  PostGadgetEvent(*g, #PB_EventType_LostFocus)
EndProcedure
BindEvent(#RadEvent_PopupCheck, @PopupCheckHandler())
BindEvent(#RadEvent_PopupClose, @PopupCloseHandler())

; Crea (una sola vez por ventana padre) la ventana del desplegable y su lista.
; No se destruyen al cerrar: solo se ocultan.
Procedure.i PopupEnsure(*g.RadComboBox)
  Protected Old, Lv
  If IsWindow(PopupWindow) And PopupOwnerWindow = *g\Window And GetRad(PopupListGadget)
    ProcedureReturn #True
  EndIf
  ; otra ventana padre (o primera vez): crear de nuevo
  If GetRad(PopupListGadget)
    If FindMapElement(Parts(), Str(PopupListGadget)) : DeleteMapElement(Parts()) : EndIf
    RadFreeGadget(PopupListGadget)
  EndIf
  If IsWindow(PopupWindow) : CloseWindow(PopupWindow) : EndIf
  PopupWindow = -1 : PopupListGadget = -1 : *PopupList = 0
  
  PopupWindow = OpenWindow(#PB_Any, 0, 0, 100, 100, "", #PB_Window_BorderLess | #PB_Window_Invisible | #PB_Window_NoActivate, WindowID(*g\Window))
  If PopupWindow = 0 : PopupWindow = -1 : ProcedureReturn #False : EndIf
  PopupOwnerWindow = *g\Window
  
  Old = UseGadgetList(WindowID(PopupWindow))
  Lv  = RadListViewGadget(#PB_Any, 0, 0, 100, 100)
  UseGadgetList(Old)
  *PopupList = GetRad(Lv)
  If *PopupList = 0
    CloseWindow(PopupWindow) : PopupWindow = -1
    ProcedureReturn #False
  EndIf
  PopupListGadget = Lv
  *PopupList\PopupMode = #True
  *PopupList\Pick      = @ComboPick()
  ; sus eventos (y los de su barra) no llegan al programa
  Parts(Str(Lv)) = *PopupList
  If *PopupList\Scroll : Parts(Str(*PopupList\Scroll\Gadget)) = *PopupList\Scroll : EndIf
  ProcedureReturn #True
EndProcedure

Procedure ComboOpen(*g.RadComboBox)
  Protected *t.RadTheme = ThemeOf(*g), n = ListSize(*g\Items())
  Protected Rows, RowH.d, bw.d, w, h, sx, sy, ScreenH.d
  If *g\Window = -1 Or IsWindow(*g\Window) = 0 Or n = 0 : ProcedureReturn : EndIf
  If *PopupCombo : ComboClose(#False) : EndIf
  If PopupEnsure(*g) = #False : ProcedureReturn : EndIf
  
  Rows = MinI(n, #ComboMaxRows)
  RowH = Round(GadgetLineHeight(*g, *t) + 6, #PB_Round_Nearest)
  bw   = MaxD(*t\Value[#RadValue_BorderWidth], 1)
  w    = GadgetWidth(*g\Gadget)
  h    = Round(Rows * RowH + 2 * bw + 3, #PB_Round_Up)
  sx   = GadgetX(*g\Gadget, #PB_Gadget_ScreenCoordinate)
  sy   = GadgetY(*g\Gadget, #PB_Gadget_ScreenCoordinate) + GadgetHeight(*g\Gadget) + 2
  If ExamineDesktops()
    ScreenH = DesktopToLogical(DesktopHeight(0))
    If sy + h > ScreenH
      sy = GadgetY(*g\Gadget, #PB_Gadget_ScreenCoordinate) - h - 2
    EndIf
  EndIf
  
  ; la lista toma el tema y la fuente del combo
  *PopupList\Owner = *g
  ListViewClearItems(*PopupList)
  ForEach *g\Items()
    AddElement(*PopupList\Items())
    *PopupList\Items()\Text$   = *g\Items()\Text$
    *PopupList\Items()\ImageID = *g\Items()\ImageID
    *PopupList\Items()\ImageW  = *g\Items()\ImageW
    *PopupList\Items()\ImageH  = *g\Items()\ImageH
    *PopupList\Items()\Front   = *g\Items()\Front
    *PopupList\Items()\Back    = *g\Items()\Back
    *PopupList\Items()\FrontTheme = *g\Items()\FrontTheme
    *PopupList\Items()\BackTheme  = *g\Items()\BackTheme
  Next
  
  SetWindowColor(PopupWindow, *t\Color[#RadColor_WindowBack] & $FFFFFF)
  ResizeWindow(PopupWindow, sx, sy, w, h)
  ResizeGadget(PopupListGadget, 0, 0, w, h)
  ListViewSetState(*PopupList, *g\State)
  If *g\State < 0 : *PopupList\Focus = -1 : EndIf
  *PopupList\HoverItem = -1
  
  *PopupCombo = *g
  PopupParent = *g\Window
  PopupPick   = -2
  Redraw(*PopupList)
  HideWindow(PopupWindow, #False, #PB_Window_NoActivate)
  
  BindEvent(#PB_Event_DeactivateWindow, @PopupWindowEvent(), PopupWindow)
  BindEvent(#PB_Event_MoveWindow, @PopupParentEvent(), PopupParent)
  BindEvent(#PB_Event_SizeWindow, @PopupParentEvent(), PopupParent)
  BindEvent(#PB_Event_LeftClick, @PopupParentEvent(), PopupParent)
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    BindEvent(#PB_Event_ActivateWindow, @PopupMacFirstClick(), PopupWindow)
    BindEvent(#PB_Event_DeactivateWindow, @PopupMacFirstClick(), PopupParent)
  CompilerEndIf
  Redraw(*g)
EndProcedure

; Cierra (oculta) el desplegable. Picked = #True aplica el elemento elegido.
Procedure ComboClose(Picked)
  Protected *g.RadComboBox = *PopupCombo, Item = PopupPick, ParentActive, WasFocused
  If *g = 0 Or PopupClosing : ProcedureReturn : EndIf
  PopupClosing = #True
  
  UnbindEvent(#PB_Event_DeactivateWindow, @PopupWindowEvent(), PopupWindow)
  UnbindEvent(#PB_Event_MoveWindow, @PopupParentEvent(), PopupParent)
  UnbindEvent(#PB_Event_SizeWindow, @PopupParentEvent(), PopupParent)
  UnbindEvent(#PB_Event_LeftClick, @PopupParentEvent(), PopupParent)
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    UnbindEvent(#PB_Event_ActivateWindow, @PopupMacFirstClick(), PopupWindow)
    UnbindEvent(#PB_Event_DeactivateWindow, @PopupMacFirstClick(), PopupParent)
  CompilerEndIf
  
  *PopupCombo  = 0
  ParentActive = Bool(GetActiveWindow() = PopupWindow)
  WasFocused   = *g\Focused
  
  StopRepeat()                       ; por si se cerró con la barra pulsada
  If IsWindow(PopupWindow) : HideWindow(PopupWindow, #True) : EndIf
  If *PopupList
    *PopupList\Owner = 0
    ListViewClearItems(*PopupList)
  EndIf
  
  PopupPick        = -2
  PopupClosedCombo = *g\Gadget
  PopupClosedTime  = ElapsedMilliseconds()
  
  ; devolver el foco al combo si se estaba usando el desplegable
  If ParentActive Or Picked
    If IsWindow(*g\Window) : SetActiveWindow(*g\Window) : EndIf
    If IsGadget(*g\Gadget) : SetActiveGadget(*g\Gadget) : EndIf
  EndIf
  If Picked And Item >= 0
    ComboSelect(*g, Item, #True)
  Else
    Redraw(*g)
  EndIf
  If *g\LogicalFocus
    CallLater(*g, @ComboFocusCheck(), 120)
  EndIf
  PopupClosing = #False
EndProcedure

Procedure ComboToggle(*g.RadComboBox)
  If ComboIsOpen(*g)
    ComboClose(#False)
  ElseIf PopupClosedCombo <> *g\Gadget Or ElapsedMilliseconds() - PopupClosedTime > 200
    ComboOpen(*g)
  EndIf
EndProcedure

;--- Eventos ------------------------------------------------------------------------

Procedure.i ComboMouseOnPopup()
  If *PopupCombo And IsWindow(PopupWindow)
    ProcedureReturn Bool(WindowMouseX(PopupWindow) >= 0 And WindowMouseY(PopupWindow) >= 0)
  EndIf
  ProcedureReturn #False
EndProcedure

Procedure.i ComboFilter(*g.RadComboBox, Type)
  Select Type
    Case #PB_EventType_Change
      ProcedureReturn Type
    Case #PB_EventType_Focus, #PB_EventType_LostFocus
      ; solo los que envía el propio combo (ver ComboFocusCheck)
      If ComboEditable(*g) And IsRadPosted() : ProcedureReturn Type : EndIf
  EndSelect
  ProcedureReturn #RadEventType_Ignored
EndProcedure

; El usuario ha escrito en un combo editable
Procedure ComboChanged(*g.RadComboBox)
  *g\State = ComboFindText(*g, *g\Text$)
  PostGadgetEvent(*g, #PB_EventType_Change)
EndProcedure

Procedure.i ComboOnButton(*g.RadComboBox)
  ProcedureReturn Bool(MouseInside(*g) And CanvasMouseX(*g) >= *g\Width - ComboButtonWidth(*g))
EndProcedure

Procedure ComboEvent(*g.RadComboBox, Type)
  Protected *e.RadEdit = @*g\EditData, Key, Mods, Alt, Open = ComboIsOpen(*g), n = ListSize(*g\Items())
  Protected Item, i, c, Hb


  Select Type
    Case #PB_EventType_MouseEnter
      *g\Hover = #True : Redraw(*g)

    Case #PB_EventType_MouseLeave
      *g\Hover = #False : *g\HoverButton = #False : Redraw(*g)

    Case #PB_EventType_MouseMove
      If ComboEditable(*g)
        EditUpdateCursor(*g, *e)
        If *e\Dragging
          EditMouseMove(*g, *e)
        Else
          Hb = ComboOnButton(*g)
          If Hb <> *g\HoverButton : *g\HoverButton = Hb : Redraw(*g) : EndIf
        EndIf
      ElseIf *g\Pressed
        Item = MouseInside(*g)
        If Item <> *g\Hover : *g\Hover = Item : Redraw(*g) : EndIf
      EndIf

    Case #PB_EventType_LeftButtonDown
      If ComboEditable(*g) And ComboOnButton(*g) = #False
        EditMouseDown(*g, *e)
      Else
        If *g\Focused = #False : *e\MouseFocus = #True : SetActiveGadget(*g\Gadget) : EndIf
        *g\Pressed = #True
        ComboToggle(*g)
        Redraw(*g)
      EndIf

    Case #PB_EventType_LeftButtonUp
      *g\Pressed = #False
      EditMouseUp(*g, *e)
      Redraw(*g)

    Case #PB_EventType_LeftDoubleClick
      If ComboEditable(*g) And ComboOnButton(*g) = #False : EditDoubleClick(*g, *e) : EndIf
    Case #PB_EventType_MouseWheel
      ; con el desplegable abierto, la rueda mueve su lista: en Windows llega al
      ; combo (tiene el foco) aunque el ratón esté sobre el desplegable
      If Open And *PopupList
        *PopupList\Top = *PopupList\Top - GetGadgetAttribute(*g\Gadget, #PB_Canvas_WheelDelta) * WheelLines
        ListClampTop(*PopupList)
        *PopupList\HoverItem = ListItemAtMouse(*PopupList)
        Redraw(*PopupList)
      EndIf


    Case #PB_EventType_RightClick
      If ComboEditable(*g) And ComboOnButton(*g) = #False : EditContextMenu(*g, *e) : EndIf

    Case #PB_EventType_KeyDown
      Key  = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
      Mods = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Modifiers)
      Alt  = Bool(Mods & #PB_Canvas_Alt)
      If Open And *PopupList
        Select Key
          Case #PB_Shortcut_Up, #PB_Shortcut_Down, #PB_Shortcut_PageUp, #PB_Shortcut_PageDown, #PB_Shortcut_Home, #PB_Shortcut_End
            If Alt And Key = #PB_Shortcut_Up
              ComboClose(#False)
            Else
              Item = *PopupList\Focus
              Select Key
                Case #PB_Shortcut_Up       : Item = Item - 1
                Case #PB_Shortcut_Down     : Item = Item + 1
                Case #PB_Shortcut_PageUp   : Item = Item - #ComboMaxRows + 1
                Case #PB_Shortcut_PageDown : Item = Item + #ComboMaxRows - 1
                Case #PB_Shortcut_Home     : Item = 0
                Case #PB_Shortcut_End      : Item = n - 1
              EndSelect
              If *PopupList\Focus < 0 And Key = #PB_Shortcut_Down : Item = 0 : EndIf
              ListMoveFocus(*PopupList, Item, #False, #False)
            EndIf
          Case #PB_Shortcut_Return
            PopupPick = *PopupList\Focus
            ComboClose(#True)
          Case #PB_Shortcut_Escape, #PB_Shortcut_F4
            ComboClose(#False)
          Default
            If ComboEditable(*g) : EditKeyDown(*g, *e) : EndIf
        EndSelect
      Else
        Select Key
          Case #PB_Shortcut_F4
            ComboOpen(*g)
          Case #PB_Shortcut_Down
            If Alt : ComboOpen(*g) : Else : ComboSelect(*g, MaxI(*g\State + 1, 0), #True) : EndIf
          Case #PB_Shortcut_Up
            If *g\State > 0 : ComboSelect(*g, *g\State - 1, #True) : EndIf
          Case #PB_Shortcut_PageDown
            ComboSelect(*g, MinI(*g\State + #ComboMaxRows - 1, n - 1), #True)
          Case #PB_Shortcut_PageUp
            ComboSelect(*g, MaxI(*g\State - #ComboMaxRows + 1, 0), #True)
          Case #PB_Shortcut_Space
            If ComboEditable(*g) = #False : ComboOpen(*g) : EndIf
          Case #PB_Shortcut_Home
            If ComboEditable(*g) : EditKeyDown(*g, *e) : ElseIf n > 0 : ComboSelect(*g, 0, #True) : EndIf
          Case #PB_Shortcut_End
            If ComboEditable(*g) : EditKeyDown(*g, *e) : ElseIf n > 0 : ComboSelect(*g, n - 1, #True) : EndIf
          Default
            If ComboEditable(*g) : EditKeyDown(*g, *e) : EndIf
        EndSelect
      EndIf

    Case #PB_EventType_Input
      If ComboEditable(*g)
        EditInput(*g, *e)
      Else
        c = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Input)
        If c > 32 And n > 0
          For i = 1 To n
            Item = (MaxI(*g\State, -1) + i) % n
            If LCase(Left(ComboItemText(*g, Item), 1)) = LCase(Chr(c))
              ComboSelect(*g, Item, #True)
              Break
            EndIf
          Next
        EndIf
      EndIf

    Case #PB_EventType_Focus
      If ComboEditable(*g) : EditFocus(*g, *e, #True) : EndIf
      If *g\LogicalFocus = #False
        *g\LogicalFocus = #True
        PostGadgetEvent(*g, #PB_EventType_Focus)
      EndIf

    Case #PB_EventType_LostFocus
      If ComboEditable(*g) : EditFocus(*g, *e, #False) : EndIf
      If Open : PostEvent(#RadEvent_PopupCheck) : EndIf
      ; ¿se ha ido de verdad o solo al desplegable? se comprueba después
      CallLater(*g, @ComboFocusCheck(), 120)
  EndSelect
EndProcedure

;--- Métodos ------------------------------------------------------------------------

Procedure.i ComboAddItem(*g.RadComboBox, Position, Text$, ImageID, Flags)
  Protected n = ListSize(*g\Items()), Index
  If Position < 0 Or Position >= n
    LastElement(*g\Items())
    AddElement(*g\Items())
    Index = n
  Else
    SelectElement(*g\Items(), Position)
    InsertElement(*g\Items())
    Index = Position
    If *g\State >= Position : *g\State = *g\State + 1 : EndIf
  EndIf
  *g\Items()\Text$ = Text$
  *g\Items()\Front = -1 : *g\Items()\Back = -1
  ListItemSetImage(@*g\Items(), ImageID)
  ProcedureReturn Index
EndProcedure

Procedure ComboRemoveItem(*g.RadComboBox, Item)
  If Item >= 0 And Item < ListSize(*g\Items()) And SelectElement(*g\Items(), Item)
    DeleteElement(*g\Items())
    If *g\State = Item
      *g\State = -1
    ElseIf *g\State > Item
      *g\State = *g\State - 1
    EndIf
  EndIf
EndProcedure

Procedure ComboClearItems(*g.RadComboBox)
  If ComboIsOpen(*g) : ComboClose(#False) : EndIf
  ClearList(*g\Items())
  *g\State = -1
EndProcedure

Procedure.i ComboCountItems(*g.RadComboBox)
  ProcedureReturn ListSize(*g\Items())
EndProcedure

Procedure ComboSetItemText(*g.RadComboBox, Item, Text$, Column)
  If Item >= 0 And Item < ListSize(*g\Items()) And SelectElement(*g\Items(), Item)
    *g\Items()\Text$ = Text$
  EndIf
EndProcedure

Procedure.s ComboGetItemText(*g.RadComboBox, Item, Column)
  ProcedureReturn ComboItemText(*g, Item)
EndProcedure

Procedure ComboSetItemData(*g.RadComboBox, Item, Value)
  If Item >= 0 And Item < ListSize(*g\Items()) And SelectElement(*g\Items(), Item)
    *g\Items()\Data = Value
  EndIf
EndProcedure

Procedure.i ComboGetItemData(*g.RadComboBox, Item)
  If Item >= 0 And Item < ListSize(*g\Items()) And SelectElement(*g\Items(), Item)
    ProcedureReturn *g\Items()\Data
  EndIf
  ProcedureReturn 0
EndProcedure

; Colores de elemento (fijos o ligados al tema, como en el ListView): se ven en la
; lista desplegable y, el de texto, en el elemento elegido con el combo cerrado
Procedure ComboSetItemColor(*g.RadComboBox, Item, ColorType, Color, Column)
  If Item >= 0 And Item < ListSize(*g\Items()) And SelectElement(*g\Items(), Item)
    Select ColorType
      Case #PB_Gadget_FrontColor : *g\Items()\Front = Color : *g\Items()\FrontTheme = 0
      Case #PB_Gadget_BackColor  : *g\Items()\Back  = Color : *g\Items()\BackTheme  = 0
      Case #PB_Gadget_FrontColor | #RadItemColor_Theme : *g\Items()\FrontTheme = Color + 1 : *g\Items()\Front = -1
      Case #PB_Gadget_BackColor  | #RadItemColor_Theme : *g\Items()\BackTheme  = Color + 1 : *g\Items()\Back  = -1
    EndSelect
  EndIf
EndProcedure

Procedure.i ComboGetItemColor(*g.RadComboBox, Item, ColorType, Column)
  If Item >= 0 And Item < ListSize(*g\Items()) And SelectElement(*g\Items(), Item)
    Select ColorType
      Case #PB_Gadget_FrontColor : ProcedureReturn ItemColorOf(*g\Items()\Front, *g\Items()\FrontTheme, ThemeOf(*g))
      Case #PB_Gadget_BackColor  : ProcedureReturn ItemColorOf(*g\Items()\Back, *g\Items()\BackTheme, ThemeOf(*g))
      Case #PB_Gadget_FrontColor | #RadItemColor_Theme : ProcedureReturn *g\Items()\FrontTheme - 1
      Case #PB_Gadget_BackColor  | #RadItemColor_Theme : ProcedureReturn *g\Items()\BackTheme - 1
    EndSelect
  EndIf
  ProcedureReturn -1
EndProcedure

Procedure ComboSetState(*g.RadComboBox, State)
  ComboSelect(*g, State, #False)
  If ComboEditable(*g) And State < 0
    *g\Text$ = ""
    EditReset(*g, @*g\EditData)
  EndIf
EndProcedure

Procedure.s ComboGetText(*g.RadComboBox)
  If ComboEditable(*g) : ProcedureReturn *g\Text$ : EndIf
  ProcedureReturn ComboItemText(*g, *g\State)
EndProcedure

Procedure ComboSetText(*g.RadComboBox, Text$)
  If ComboEditable(*g)
    EditReset(*g, @*g\EditData, #True)
    *g\State = ComboFindText(*g, Text$)
  Else
    *g\State = ComboFindText(*g, Text$)
  EndIf
EndProcedure

Procedure ComboFree(*g.RadComboBox)
  If ComboIsOpen(*g) : ComboClose(#False) : EndIf
EndProcedure

Procedure.i RadComboBoxGadget(Gadget, x, y, Width, Height, Flags = 0)
  Protected *g.RadComboBox = AllocateStructure(RadComboBox)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type         = #RadType_ComboBox
  *g\Flags        = Flags
  *g\State        = -1
  *g\Focusable    = #True
  *g\ShowIcon     = Bool(Flags & #PB_ComboBox_Image)
  *g\Edit         = @*g\EditData
  If Flags & #PB_ComboBox_UpperCase : *g\EditData\CaseMode = 1 : EndIf
  If Flags & #PB_ComboBox_LowerCase : *g\EditData\CaseMode = 2 : EndIf
  *g\EditData\Changed = @ComboChanged()
  *g\Draw         = @ComboDraw()
  *g\Animated     = #True
  *g\AnimValue    = @ComboOpenValue()
  *g\OnEvent      = @ComboEvent()
  *g\Filter       = @ComboFilter()
  *g\SetState     = @ComboSetState()
  *g\GetText      = @ComboGetText()
  *g\SetText      = @ComboSetText()
  *g\OnFree       = @ComboFree()
  *g\AddItem      = @ComboAddItem()
  *g\RemoveItem   = @ComboRemoveItem()
  *g\ClearItems   = @ComboClearItems()
  *g\CountItems   = @ComboCountItems()
  *g\SetItemText  = @ComboSetItemText()
  *g\GetItemText  = @ComboGetItemText()
  *g\SetItemData  = @ComboSetItemData()
  *g\GetItemData  = @ComboGetItemData()
  *g\SetItemColor = @ComboSetItemColor()
  *g\GetItemColor = @ComboGetItemColor()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height)
EndProcedure
