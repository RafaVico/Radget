;==============================================================================
; Radget - Barra de menú propia (fase 9, subfase 9.4)
;------------------------------------------------------------------------------
; RadCreateMenu / RadCreateImageMenu (salvo en macOS, donde por defecto la barra
; es la del sistema) crean en la ventana:
;   - la barra: un canvas Radget (RadMenuBarView) arriba, de lado a lado;
;   - debajo, un RadContainerGadget sin borde que ocupa el resto de la ventana y
;     queda ABIERTO: los gadgets que el programa cree después caen dentro, con
;     y = 0 justo debajo de la barra (como con el menú nativo).
; Los dos se anclan a la ventana. RadMenuHeight() = alto de la barra, así que el
; código habitual WindowHeight() - MenuHeight() da el alto del contenedor.
; Crear el menú antes que los gadgets (como se hace siempre).
;
; Ratón: clic en un título abre su menú debajo (otro clic lo cierra); con un menú
;   abierto, pasar por otro título lo cambia; pulsar en un título, arrastrar y
;   soltar sobre un elemento lo elige.
; Teclado: F10 entra en la barra (Izquierda/Derecha, Abajo/Intro/Espacio abre,
;   una letra con & abre ese título, Escape sale); Alt+letra abre el título con
;   esa letra marcada con &. Con un menú de la barra abierto, Izquierda/Derecha
;   pasan al título anterior/siguiente y Escape vuelve a la barra.
;   F10 y Alt+letra son atajos de la ventana (menús $5AE0..$5AFF).
; Los clics en el fondo del contenedor llegan a la ventana como #PB_Event_LeftClick
; y #PB_Event_RightClick (como si no hubiera contenedor).
; Si los títulos no caben, los que sobran pasan a un botón "»" al final.
;==============================================================================

#RadType_MenuBar     = 1001
#RadMenu_BarF10      = $5AE0      ; atajo F10; $5AE1 + n = Alt+letra del título n
#MenuBarMaxKeys      = 30
#MenuBarPadX         = 10         ; margen del texto de cada título
#MenuBarOverflow     = 1000       ; "título" del botón » (títulos que no caben)
#MenuBarOverflowW    = 30

Structure RadMenuBarTitle
  Index.i                         ; entrada del título en el menú
  X.d
  W.d
  Disp$                           ; texto sin los &
  Mnemonic.i
  MnemonicChar$
EndStructure

Structure RadMenuBarView Extends RadGadget
  *Menu.RadMenu
  List Titles.RadMenuBarTitle()
  Hot.i                           ; título resaltado (ratón o teclado; -1 = ninguno)
  Fade.RadFade
  Overflow.i                      ; primer título que no cabe (-1 = caben todos)
  OverX.d                         ; posición del botón »
  KeyMode.i                       ; se está moviendo por la barra con el teclado
  PrevGadget.i                    ; gadget que tenía el foco antes (se le devuelve)
  BarPressed.i                    ; botón pulsado sobre la barra (arrastrar a un elemento)
  ClosedTitle.i                   ; título cuyo menú se acaba de cerrar, y cuándo
  ClosedTime.i
  KeysWin.i                       ; ventana con los atajos de la barra
  List Keys.i()                   ; atajos puestos (#PB_Shortcut_*)
  Slide.RadSlide                  ; resaltado del título abierto (se desliza al cambiar)
  Resizing.i                      ; cambiando su alto (ver MenuBarLayout)
EndStructure

Global NewMap MenuClients.i()     ; Str(ventana) -> contenedor bajo la barra
Global MenuBarCount.i             ; barras propias que existen

; Alto de la barra (lógico) con un tema y estilos: una línea de texto más el margen
; vertical del tema (4 por defecto -> +12; estilo Compact: 2 -> +8)
Procedure.i MenuBarHeightFor(Theme$, Style$)
  Protected *t.RadTheme = 0
  If Theme$ <> "" : *t = ThemePtr(Theme$) : EndIf
  If *t = 0 : *t = GlobalTheme() : EndIf
  If Style$ <> "" : *t = ResolvedTheme(*t, Style$) : EndIf
  ProcedureReturn Round(FontLineHeight(ThemeFontID(*t)) + 2 * *t\Value[#RadValue_PaddingY] + 4, #PB_Round_Nearest)
EndProcedure

Procedure.i MenuBarHeightOf(*m.RadMenu)
  ProcedureReturn MenuBarHeightFor(*m\Theme$, *m\Style$)
EndProcedure

;--- Títulos y atajos ----------------------------------------------------------------

; Número de títulos que se ven (más el botón », si hay)
Procedure.i MenuBarVisibleCount(*b.RadMenuBarView)
  If *b\Overflow >= 0 : ProcedureReturn *b\Overflow + 1 : EndIf
  ProcedureReturn ListSize(*b\Titles())
EndProcedure

; Posición p (0..) entre los visibles -> título (o #MenuBarOverflow)
Procedure.i MenuBarTitleOfPos(*b.RadMenuBarView, p)
  If *b\Overflow >= 0 And p >= *b\Overflow : ProcedureReturn #MenuBarOverflow : EndIf
  ProcedureReturn p
EndProcedure

Procedure.i MenuBarPosOfTitle(*b.RadMenuBarView, Title)
  If Title = #MenuBarOverflow : ProcedureReturn *b\Overflow : EndIf
  ProcedureReturn Title
EndProcedure

; Quita los atajos de la barra de su ventana
Procedure MenuBarClearKeys(*b.RadMenuBarView)
  If *b\KeysWin <> -1 And IsWindow(*b\KeysWin)
    ForEach *b\Keys()
      RemoveKeyboardShortcut(*b\KeysWin, *b\Keys())
    Next
  EndIf
  ClearList(*b\Keys())
  *b\KeysWin = -1
EndProcedure

; Constante #PB_Shortcut_* de una letra o cifra (0 si no hay)
Procedure.i MenuBarKeyOfChar(c$)
  MenuInitKeyNames()
  c$ = UCase(c$)
  ForEach MenuKeyNames()
    If MenuKeyNames() = c$ And Len(c$) = 1 : ProcedureReturn Val(MapKey(MenuKeyNames())) : EndIf
  Next
  ProcedureReturn 0
EndProcedure

; F10 y Alt+letra de cada título con & en la ventana de la barra
Procedure MenuBarSyncKeys(*b.RadMenuBarView)
  Protected Win = MenuWindow(*b\Menu), Key, n
  MenuBarClearKeys(*b)
  If Win = -1 Or IsWindow(Win) = 0 : ProcedureReturn : EndIf
  *b\KeysWin = Win
  AddKeyboardShortcut(Win, #PB_Shortcut_F10, #RadMenu_BarF10)
  AddElement(*b\Keys()) : *b\Keys() = #PB_Shortcut_F10
  ForEach *b\Titles()
    If n < #MenuBarMaxKeys And *b\Titles()\MnemonicChar$ <> ""
      Key = MenuBarKeyOfChar(*b\Titles()\MnemonicChar$)
      If Key
        AddKeyboardShortcut(Win, #PB_Shortcut_Alt | Key, #RadMenu_BarF10 + 1 + n)
        AddElement(*b\Keys()) : *b\Keys() = #PB_Shortcut_Alt | Key
      EndIf
    EndIf
    n + 1
  Next
EndProcedure

Declare MenuBarPlaceClient(*m.RadMenu, Full)

; Títulos del menú, sus anchos y posiciones, y cuáles no caben. Se llama antes de
; dibujar (Layout) cuando cambian los títulos o el tamaño.
Procedure MenuBarLayout(*b.RadMenuBarView)
  Protected *m.RadMenu = *b\Menu, *t.RadTheme = ThemeOf(*b), Font, s.d = DpiScale(), Pos, x.d, w.d, Width.d
  Protected Measure, Keys$, Old$
  If IsGadget(*b\Gadget) = 0 : ProcedureReturn : EndIf
  ; otro tema, estilo o fuente: la barra cambia de alto y el contenedor se recoloca
  If *b\Resizing = #False And GadgetHeight(*b\Gadget) <> MenuBarHeightOf(*m)
    *b\Resizing = #True
    RadResizeGadget(*b\Gadget, 0, 0, GadgetWidth(*b\Gadget), MenuBarHeightOf(*m))
    If *b\Hidden = #False : MenuBarPlaceClient(*m, #False) : EndIf
    *b\Resizing = #False
  EndIf
  Font = GadgetFontID(*b, *t)
  Width = GadgetWidth(*b\Gadget)
  ForEach *b\Titles() : Old$ + *b\Titles()\MnemonicChar$ + "|" : Next
  ClearList(*b\Titles())
  If MeasureImage = 0 : MeasureImage = CreateImage(#PB_Any, 8, 8) : EndIf
  If MeasureImage And StartDrawing(ImageOutput(MeasureImage))
    DrawingFont(Font)
    Measure = #True
  EndIf
  x = 4
  ForEach *m\Entries()
    If *m\Entries()\Kind = #MenuKind_Title
      AddElement(*b\Titles())
      *b\Titles()\Index = ListIndex(*m\Entries())
      *b\Titles()\Disp$ = MenuStripMnemonic(*m\Entries()\Text$, @Pos)
      *b\Titles()\Mnemonic = Pos
      If Pos : *b\Titles()\MnemonicChar$ = LCase(Mid(*b\Titles()\Disp$, Pos, 1)) : EndIf
      w = 2 * #MenuBarPadX
      If Measure : w + TextWidth(*b\Titles()\Disp$) / s : EndIf
      *b\Titles()\X = x
      *b\Titles()\W = Round(w, #PB_Round_Up)
      x + *b\Titles()\W
      Keys$ + *b\Titles()\MnemonicChar$ + "|"
    EndIf
  Next
  If Measure : StopDrawing() : EndIf
  ; ¿caben? si no, los que pasan del ancho (dejando sitio para ») van al botón
  *b\Overflow = -1
  If x > Width - 4
    ForEach *b\Titles()
      If *b\Titles()\X + *b\Titles()\W > Width - 4 - #MenuBarOverflowW
        *b\Overflow = ListIndex(*b\Titles())
        *b\OverX = *b\Titles()\X
        Break
      EndIf
    Next
    If *b\Overflow = 0 : *b\OverX = 4 : EndIf
  EndIf
  ; atajos: solo si han cambiado los títulos (o aún no están puestos)
  If Keys$ <> Old$ Or *b\KeysWin = -1 : MenuBarSyncKeys(*b) : EndIf
EndProcedure

; Título bajo un punto del canvas (-1 = ninguno)
Procedure.i MenuBarTitleAt(*b.RadMenuBarView, x.d)
  If *b\Overflow >= 0 And x >= *b\OverX And x < *b\OverX + #MenuBarOverflowW : ProcedureReturn #MenuBarOverflow : EndIf
  ForEach *b\Titles()
    If *b\Overflow >= 0 And ListIndex(*b\Titles()) >= *b\Overflow : Break : EndIf
    If x >= *b\Titles()\X And x < *b\Titles()\X + *b\Titles()\W
      ProcedureReturn ListIndex(*b\Titles())
    EndIf
  Next
  ProcedureReturn -1
EndProcedure

; Posición x y ancho de un título (o del botón »)
Procedure MenuBarTitleRect(*b.RadMenuBarView, Title, *x.Double, *w.Double)
  If Title = #MenuBarOverflow
    *x\d = *b\OverX : *w\d = #MenuBarOverflowW
  ElseIf SelectElement(*b\Titles(), Title)
    *x\d = *b\Titles()\X : *w\d = *b\Titles()\W
  EndIf
EndProcedure

;--- Dibujo ---------------------------------------------------------------------------

Procedure MenuBarDraw(*b.RadMenuBarView, W.d, H.d)
  Protected *t.RadTheme = ThemeOf(*b), lh.d, r.d, a.d, i, Open, Key, x.d, tw.d, ux.d, uw.d, ty.d
  Protected Fill, TextCol, Underline, ox.d, ow.d, Cover.d
  DrawBackground(*t\Color[#RadColor_Surface], W, H)
  If ShapePass()
    VectorSourceColor(*t\Color[#RadColor_Border])
    AddPathBox(0, H - 1, W, 1)
    FillPath()
  EndIf
  ApplyFont(*b, *t)
  lh = LineHeight()
  r = MinD(*t\Value[#RadValue_Radius], 4)
  ; ratón / teclado: resaltado suave que aparece y se desvanece. Título abierto: caja
  ; de acento que se desliza de un título a otro al cambiar
  If *MenuBarOpen = *b : Key = -1 : Else : Key = *b\Hot : EndIf
  AnimFade(*b, @*b\Fade, Key)
  Underline = Bool(*b\KeyMode Or (*MenuBarOpen = *b And MenuShowMnemonics))
  If *MenuBarOpen = *b
    MenuBarTitleRect(*b, MenuBarOpenTitle, @ox, @ow)
    AnimSlide(*b, @*b\Slide, MenuBarOpenTitle, ox, ow)
    DrawRoundBox(*b\Slide\CurX, 3, *b\Slide\CurW, H - 7, r, *t\Color[#RadColor_Accent], 0, 0)
  Else
    *b\Slide\Key = -1                      ; al volver a abrir, aparece sin deslizarse
  EndIf

  ForEach *b\Titles()
    i = ListIndex(*b\Titles())
    If *b\Overflow >= 0 And i >= *b\Overflow : Break : EndIf
    a = AnimFadeOf(@*b\Fade, i)
    If *MenuBarOpen = *b
      ; el texto cambia de color según lo cubre la caja de acento
      Cover = MaxD(0, MinD(*b\Slide\CurX + *b\Slide\CurW, *b\Titles()\X + *b\Titles()\W) - MaxD(*b\Slide\CurX, *b\Titles()\X)) / MaxD(*b\Titles()\W, 1)
      TextCol = ColorLerp(*t\Color[#RadColor_Text], *t\Color[#RadColor_AccentText], Cover)
    Else
      If a > 0.01
        DrawRoundBox(*b\Titles()\X, 3, *b\Titles()\W, H - 7, r, FadeColor(*t\Color[#RadColor_ControlHover], a), 0, 0)
      EndIf
      TextCol = *t\Color[#RadColor_Text]
    EndIf
    tw = DrawTextBox(*b\Titles()\Disp$, *b\Titles()\X, 0, *b\Titles()\W, H - 1, #RadAlign_Center, TextCol)
    If Underline And *b\Titles()\Mnemonic > 0
      ux = TextW(Left(*b\Titles()\Disp$, *b\Titles()\Mnemonic - 1))
      uw = TextW(Mid(*b\Titles()\Disp$, *b\Titles()\Mnemonic, 1))
      If ShapePass()
        x  = *b\Titles()\X + (*b\Titles()\W - tw) / 2
        ty = (H - 1 - lh) / 2 + lh - 1
        VectorSourceColor(TextCol)
        AddPathBox(x + ux, Snap(ty), uw, 1)
        FillPath()
      EndIf
    EndIf
  Next

  ; botón » con los títulos que no caben
  If *b\Overflow >= 0
    a = AnimFadeOf(@*b\Fade, #MenuBarOverflow)
    If *MenuBarOpen = *b
      Cover = MaxD(0, MinD(*b\Slide\CurX + *b\Slide\CurW, *b\OverX + #MenuBarOverflowW) - MaxD(*b\Slide\CurX, *b\OverX)) / #MenuBarOverflowW
      TextCol = ColorLerp(*t\Color[#RadColor_Text], *t\Color[#RadColor_AccentText], Cover)
    Else
      If a > 0.01
        DrawRoundBox(*b\OverX, 3, #MenuBarOverflowW, H - 7, r, FadeColor(*t\Color[#RadColor_ControlHover], a), 0, 0)
      EndIf
      TextCol = *t\Color[#RadColor_Text]
    EndIf
    DrawChevron(*b\OverX + #MenuBarOverflowW / 2 - 2.5, H / 2 - 0.5, 3.5, #RadDir_Right, TextCol)
    DrawChevron(*b\OverX + #MenuBarOverflowW / 2 + 2.5, H / 2 - 0.5, 3.5, #RadDir_Right, TextCol)
  EndIf
EndProcedure

;--- Abrir, cerrar y teclado -----------------------------------------------------------

; Abre el menú del título (o del botón »). SelectFirst: con el primer elemento
; elegido (teclado).
Procedure MenuBarOpen(*b.RadMenuBarView, Title, SelectFirst)
  Protected *m.RadMenu = *b\Menu, Win = MenuWindow(*m), Index = -1, Prev, *v.RadMenuView
  Protected tx.d, tw.d, sx.d, sy.d, Top.d
  If Win = -1 Or IsGadget(*b\Gadget) = 0 : ProcedureReturn : EndIf
  If Title = #MenuBarOverflow
    If *b\Overflow < 0 : ProcedureReturn : EndIf
    MenuNextOverflow = *b\Overflow
  ElseIf SelectElement(*b\Titles(), Title)
    Index = *b\Titles()\Index
  Else
    ProcedureReturn
  EndIf
  ; gadget al que volver al cerrar: el de antes de entrar en la barra
  If *MenuBarOpen = *b
    Prev = MenuPrevGadget
  ElseIf GetActiveGadget() = *b\Gadget Or *b\KeyMode
    Prev = *b\PrevGadget
  Else
    Prev = GetActiveGadget()
  EndIf
  MenuBarTitleRect(*b, Title, @tx, @tw)
  Top = GadgetY(*b\Gadget, #PB_Gadget_ScreenCoordinate)
  sx  = GadgetX(*b\Gadget, #PB_Gadget_ScreenCoordinate) + tx
  sy  = Top + GadgetHeight(*b\Gadget) - 1
  *b\KeyMode = #False
  If *MenuBarOpen = *b And *MenuOpen = *m And MenuDepth > 0
    ; cambiar de título: la misma ventana, sin ocultarla (no pierde el foco)
    *v = MenuPopupSwitch(Index, sx, sy, sx + tw, Top)
    MenuNextOverflow = -1
    If *v = 0 : MenuCloseAll(#True) : ProcedureReturn : EndIf
  Else
    If *MenuOpen : MenuCloseAll(#False) : EndIf
    *v = MenuPopupStart(*m, Win, Index, sx, sy, sx + tw, Top, Prev)
    MenuNextOverflow = -1
    If *v = 0
      *b\Hot = Title
      RedrawMain(*b)
      ProcedureReturn
    EndIf
  EndIf
  *MenuBarOpen = *b
  MenuBarOpenTitle = Title
  *b\Hot = Title
  If SelectFirst
    MenuShowMnemonics = #True
    MenuMoveHot(*v, 1)
  EndIf
  RedrawMain(*b)
EndProcedure

; Teclado en la barra (F10 o Escape desde un menú suyo)
Procedure MenuBarEnterKeys(*b.RadMenuBarView, Title, Prev)
  Protected Win = MenuWindow(*b\Menu)
  If Win = -1 Or IsGadget(*b\Gadget) = 0 : ProcedureReturn : EndIf
  *b\KeyMode = #True
  If Prev <> *b\Gadget : *b\PrevGadget = Prev : EndIf
  If Title < 0 : Title = MenuBarTitleOfPos(*b, 0) : EndIf
  *b\Hot = Title
  If GetActiveWindow() <> Win : SetActiveWindow(Win) : EndIf
  SetActiveGadget(*b\Gadget)
  RedrawMain(*b)
EndProcedure

Procedure MenuBarLeaveKeys(*b.RadMenuBarView, Refocus)
  *b\KeyMode = #False
  *b\Hot = -1
  If Refocus : MenuRefocusGadget(*b\PrevGadget) : EndIf
  RedrawMain(*b)
EndProcedure

; MenuCloseAll: la barra deja de mostrar su título abierto
Procedure MenuBarClosed()
  Protected *b.RadMenuBarView = *MenuBarOpen
  If *b = 0 : ProcedureReturn : EndIf
  *MenuBarOpen = 0
  *b\ClosedTitle = MenuBarOpenTitle
  *b\ClosedTime  = ElapsedMilliseconds()
  MenuBarOpenTitle = -1
  *b\KeyMode = #False
  *b\Hot = -1
  If IsGadget(*b\Gadget)
    If GetGadgetAttribute(*b\Gadget, #PB_Canvas_MouseX) >= 0 : *b\Hot = MenuBarTitleAt(*b, CanvasMouseX(*b)) : EndIf
    RedrawMain(*b)
  EndIf
EndProcedure

; Izquierda / Derecha con un menú de la barra abierto
Procedure MenuBarStep(Dir)
  Protected *b.RadMenuBarView = *MenuBarOpen, n, p
  If *b = 0 : ProcedureReturn : EndIf
  n = MenuBarVisibleCount(*b)
  If n < 2 : ProcedureReturn : EndIf
  p = (MenuBarPosOfTitle(*b, MenuBarOpenTitle) + Dir + n) % n
  MenuBarOpen(*b, MenuBarTitleOfPos(*b, p), #True)
EndProcedure

; Escape en el primer nivel de un menú de la barra: volver a la barra
Procedure MenuBarEscape()
  Protected *b.RadMenuBarView = *MenuBarOpen, Title = MenuBarOpenTitle, Prev = MenuPrevGadget
  If *b = 0 : MenuCloseAll(#True) : ProcedureReturn : EndIf
  MenuCloseAll(#False)
  MenuBarEnterKeys(*b, Title, Prev)
EndProcedure

; ¿Está el ratón sobre un título (o el botón ») de la barra cuyo menú está abierto?
; (un clic ahí lo atiende la barra: cerrar o cambiar de menú)
Procedure.i MenuBarHasMouse()
  Protected *b.RadMenuBarView = *MenuBarOpen, w, x, y
  If *b = 0 Or IsGadget(*b\Gadget) = 0 Or IsWindow(MenuOwner) = 0 : ProcedureReturn #False : EndIf
  w = MenuOwner
  x = WindowMouseX(w) - GadgetX(*b\Gadget, #PB_Gadget_WindowCoordinate)
  y = WindowMouseY(w) - GadgetY(*b\Gadget, #PB_Gadget_WindowCoordinate)
  If WindowMouseX(w) < 0 Or x < 0 Or y < 0 Or x >= GadgetWidth(*b\Gadget) Or y >= GadgetHeight(*b\Gadget) : ProcedureReturn #False : EndIf
  ProcedureReturn Bool(MenuBarTitleAt(*b, x) <> -1)
EndProcedure

; Título con esa letra marcada con & (-1 = ninguno)
Procedure.i MenuBarTitleOfChar(*b.RadMenuBarView, c$)
  c$ = LCase(c$)
  ForEach *b\Titles()
    If *b\Titles()\MnemonicChar$ = c$ : ProcedureReturn ListIndex(*b\Titles()) : EndIf
  Next
  ProcedureReturn -1
EndProcedure

;--- Eventos ----------------------------------------------------------------------------

Procedure MenuBarEvent(*b.RadMenuBarView, Type)
  Protected Title, sx.d, sy.d, ly.d, *v.RadMenuView, Row, n, p, Key, c
  Select Type
    Case #PB_EventType_MouseMove
      Title = MenuBarTitleAt(*b, CanvasMouseX(*b))
      If CanvasMouseY(*b) < 0 Or CanvasMouseY(*b) >= *b\Height : Title = -1 : EndIf
      ; arrastrando desde un título: el ratón va por el menú abierto
      If *b\BarPressed And *MenuBarOpen = *b
        sx = MenuScreenMouseX() : sy = MenuScreenMouseY()
        *v = MenuViewAtScreen(sx, sy, @ly)
        If *v : MenuViewMouseMoveAt(*v, ly) : ProcedureReturn : EndIf
      EndIf
      If *MenuBarOpen = *b
        If Title <> -1 And Title <> MenuBarOpenTitle : MenuBarOpen(*b, Title, #False) : EndIf
      ElseIf *b\KeyMode = #False And Title <> *b\Hot
        *b\Hot = Title
        RedrawMain(*b)
      EndIf

    Case #PB_EventType_MouseLeave
      If *MenuBarOpen <> *b And *b\KeyMode = #False And *b\Hot <> -1
        *b\Hot = -1
        RedrawMain(*b)
      EndIf

    Case #PB_EventType_LeftButtonDown
      *b\BarPressed = #True
      Title = MenuBarTitleAt(*b, CanvasMouseX(*b))
      If Title = -1
        ; zona vacía de la barra: cierra el menú abierto (como un clic fuera)
        *b\BarPressed = #False
        If *MenuBarOpen = *b : MenuCloseAll(#True) : EndIf
        ProcedureReturn
      EndIf
      If *MenuBarOpen = *b And MenuBarOpenTitle = Title
        *b\BarPressed = #False
        MenuCloseAll(#True)                       ; segundo clic: cerrar
      ElseIf *b\ClosedTitle = Title And ElapsedMilliseconds() - *b\ClosedTime < 250
        *b\BarPressed = #False                    ; ese clic acaba de cerrarlo (clic fuera)
      Else
        MenuBarOpen(*b, Title, #False)
      EndIf

    Case #PB_EventType_LeftButtonUp
      If *b\BarPressed And *MenuBarOpen = *b
        *v = MenuViewAtScreen(MenuScreenMouseX(), MenuScreenMouseY(), @ly)
        If *v
          Row = MenuRowAt(*v, ly)
          If Row >= 0 And SelectElement(*v\Rows(), Row) And *v\Rows()\Kind = #MenuKind_Item
            *b\BarPressed = #False
            MenuPick(*v, Row)                     ; soltar sobre un elemento lo elige
            ProcedureReturn
          EndIf
        EndIf
      EndIf
      *b\BarPressed = #False

    Case #PB_EventType_KeyDown
      ; su menú está abierto pero las teclas llegan aquí: son del menú
      If *MenuBarOpen = *b
        MenuKey(GetGadgetAttribute(*b\Gadget, #PB_Canvas_Key))
        MenuRefocusRoot()
        ProcedureReturn
      EndIf
      If *b\KeyMode
        Key = GetGadgetAttribute(*b\Gadget, #PB_Canvas_Key)
        n = MenuBarVisibleCount(*b)
        Select Key
          Case #PB_Shortcut_Left, #PB_Shortcut_Right
            If n > 0
              p = MenuBarPosOfTitle(*b, *b\Hot)
              If p < 0 : p = 0 : EndIf
              If Key = #PB_Shortcut_Left : p = (p - 1 + n) % n : Else : p = (p + 1) % n : EndIf
              *b\Hot = MenuBarTitleOfPos(*b, p)
              RedrawMain(*b)
            EndIf
          Case #PB_Shortcut_Down, #PB_Shortcut_Up, #PB_Shortcut_Return, #PB_Shortcut_Space
            If *b\Hot <> -1 : MenuBarOpen(*b, *b\Hot, #True) : EndIf
          Case #PB_Shortcut_Escape, #PB_Shortcut_F10
            MenuBarLeaveKeys(*b, #True)
        EndSelect
      EndIf

    Case #PB_EventType_Input
      If *MenuBarOpen = *b
        MenuChar(GetGadgetAttribute(*b\Gadget, #PB_Canvas_Input))
        ProcedureReturn
      EndIf
      If *b\KeyMode
        c = GetGadgetAttribute(*b\Gadget, #PB_Canvas_Input)
        Title = MenuBarTitleOfChar(*b, Chr(c))
        If Title <> -1 And (*b\Overflow < 0 Or Title < *b\Overflow) : MenuBarOpen(*b, Title, #True) : EndIf
      EndIf

    Case #PB_EventType_LostFocus
      If *b\KeyMode And *MenuBarOpen <> *b : MenuBarLeaveKeys(*b, #False) : EndIf
  EndSelect
EndProcedure

; Atajos F10 y Alt+letra de una barra
Procedure MenuBarShortcutEvent()
  Protected ID = EventMenu(), Win = EventWindow(), *m.RadMenu, *b.RadMenuBarView, Title
  If ID < #RadMenu_BarF10 Or ID > #RadMenu_BarF10 + #MenuBarMaxKeys : ProcedureReturn : EndIf
  PushMapPosition(Menus())
  ForEach Menus()
    *m = Menus()
    If *m\BarView And *m\Hidden = #False And MenuWindow(*m) = Win : *b = *m\BarView : Break : EndIf
  Next
  PopMapPosition(Menus())
  If *b = 0 Or IsGadget(*b\Gadget) = 0 : ProcedureReturn : EndIf
  If ID = #RadMenu_BarF10
    If *b\KeyMode
      MenuBarLeaveKeys(*b, #True)
    Else
      MenuBarEnterKeys(*b, -1, GetActiveGadget())
    EndIf
  Else
    Title = ID - #RadMenu_BarF10 - 1
    If *b\Overflow >= 0 And Title >= *b\Overflow : Title = #MenuBarOverflow : EndIf
    MenuBarOpen(*b, Title, #True)
  EndIf
EndProcedure
BindEvent(#PB_Event_Menu, @MenuBarShortcutEvent())

;--- Desde el modelo (menus/Menu.pbi) ------------------------------------------------------

; Clics en el fondo del contenedor: llegan a la ventana como #PB_Event_LeftClick /
; #PB_Event_RightClick, igual que sin contenedor (el fondo era la ventana)
Procedure MenuClientClick()
  Protected Win = -1
  ForEach MenuClients()
    If MenuClients() = EventGadget() : Win = Val(MapKey(MenuClients())) : Break : EndIf
  Next
  If Win = -1 Or IsWindow(Win) = 0 Or IsRadPosted() : ProcedureReturn : EndIf
  Select EventType()
    Case #PB_EventType_LeftClick  : PostEvent(#PB_Event_LeftClick, Win, 0)
    Case #PB_EventType_RightClick : PostEvent(#PB_Event_RightClick, Win, 0)
  EndSelect
EndProcedure

; Crea la barra y el contenedor de debajo en la ventana del menú
Procedure.i MenuBarCreate(*m.RadMenu)
  Protected Win = MenuWindow(*m), W, H, BarH = MenuBarHeightOf(*m), *b.RadMenuBarView, G, Client, *c.RadGadget
  If Win = -1 Or IsWindow(Win) = 0 : ProcedureReturn #False : EndIf
  W = WindowWidth(Win) : H = WindowHeight(Win)
  UseGadgetList(WindowID(Win))                ; la barra y el contenedor, en la ventana
  *b = AllocateStructure(RadMenuBarView)
  If *b = 0 : ProcedureReturn #False : EndIf
  *b\Type        = #RadType_MenuBar
  *b\Menu        = *m
  *b\Hot         = -1
  *b\Overflow    = -1
  *b\ClosedTitle = -1
  *b\KeysWin     = -1
  *b\PrevGadget  = -1
  *b\Draw        = @MenuBarDraw()
  *b\OnEvent     = @MenuBarEvent()
  *b\Layout      = @MenuBarLayout()
  *b\Animated    = #True
  *b\AnimOwn     = #True
  *b\TabHook     = @MenuTabHook()
  *b\Theme$      = *m\Theme$
  *b\Style$      = *m\Style$
  G = CreateRad(*b, #PB_Any, 0, 0, W, BarH)
  If G = 0 : ProcedureReturn #False : EndIf    ; CreateRad ya ha liberado *b
  *b\Window = Win
  Parts(Str(*b\Gadget)) = *b                   ; sus eventos no llegan al programa
  RadSetGadgetAnchor(*b\Gadget, #RadAnchor_Left | #RadAnchor_Top | #RadAnchor_Right)
  *m\BarView   = *b
  *m\BarGadget = *b\Gadget
  MenuBarCount + 1

  ; contenedor de debajo: se reutiliza si la ventana ya tenía uno (menú sustituido).
  ; Con #RadMenu_NoClient no hay: el programa coloca sus gadgets bajo la barra.
  Client = -1
  If *m\Flags & #RadMenu_NoClient
    *m\Client = -1
    ProcedureReturn #True
  EndIf
  If FindMapElement(MenuClients(), Str(Win))
    Client = MenuClients()
    If IsGadget(Client) = 0 Or GetRad(Client) = 0 : Client = -1 : EndIf
  EndIf
  If Client <> -1
    RadResizeGadget(Client, 0, BarH, W, MaxI(H - BarH, 1))
  Else
    Client = RadContainerGadget(#PB_Any, 0, BarH, W, MaxI(H - BarH, 1))   ; queda abierto
    If Client
      *c = GetRad(Client)
      If *c : *c\Window = Win : EndIf
      RadSetGadgetAnchor(Client, #RadAnchor_All)
      MenuClients(Str(Win)) = Client
      BindGadgetEvent(Client, @MenuClientClick())
    EndIf
  EndIf
  *m\Client = Client
  ProcedureReturn #True
EndProcedure

; Cambian los títulos: recolocar y dibujar la barra
Procedure MenuBarChanged(*m.RadMenu)
  Protected *b.RadMenuBarView = *m\BarView
  If *b And IsGadget(*b\Gadget) : RedrawLater(*b) : EndIf
EndProcedure

; El contenedor de debajo ocupa la ventana entera (Full) o deja sitio a la barra
Procedure MenuBarPlaceClient(*m.RadMenu, Full)
  Protected Win = MenuWindow(*m), BarH
  If Win = -1 Or *m\Client = -1 Or IsGadget(*m\Client) = 0 : ProcedureReturn : EndIf
  If *m\BarGadget <> -1 And IsGadget(*m\BarGadget) : BarH = GadgetHeight(*m\BarGadget) : Else : BarH = MenuBarHeightOf(*m) : EndIf
  If Full : BarH = 0 : EndIf
  RadResizeGadget(*m\Client, 0, BarH, WindowWidth(Win), MaxI(WindowHeight(Win) - BarH, 1))
EndProcedure

Procedure MenuBarHide(*m.RadMenu, State)
  Protected *b.RadMenuBarView = *m\BarView
  If *b = 0 Or IsGadget(*b\Gadget) = 0 : ProcedureReturn : EndIf
  If State And *MenuBarOpen = *b : MenuCloseAll(#False) : EndIf
  If State And *b\KeyMode : MenuBarLeaveKeys(*b, #True) : EndIf
  RadHideGadget(*b\Gadget, State)
  If State : MenuBarClearKeys(*b) : Else : MenuBarSyncKeys(*b) : EndIf
  MenuBarPlaceClient(*m, State)
EndProcedure

; Libera la barra (FreeMenu, otro menú con el mismo número, ventana cerrada). Los
; gadgets del contenedor no se tocan: pasa a ocupar la ventana entera.
Procedure MenuBarFree(*m.RadMenu)
  Protected *b.RadMenuBarView = *m\BarView, G
  If *b = 0 : ProcedureReturn : EndIf
  If *MenuBarOpen = *b : MenuCloseAll(#False) : EndIf
  MenuBarClearKeys(*b)
  G = *m\BarGadget
  *m\BarView = 0 : *m\BarGadget = -1
  MenuBarCount - 1
  If FindMapElement(Parts(), Str(G)) : DeleteMapElement(Parts()) : EndIf
  If IsGadget(G)
    RadFreeGadget(G)
    MenuBarPlaceClient(*m, #True)
  ElseIf GetRad(G) = *b
    ReleaseRad(*b)                             ; ventana ya cerrada
  EndIf
EndProcedure

; RadMenuHeight(): alto de la barra propia (o el del menú nativo si no hay)
; (la de la ventana activa; si no, la de cualquier barra)
Procedure.i MenuBarHeightNow()
  Protected *m.RadMenu, h = -1, Active = GetActiveWindow()
  If MenuBarCount > 0
    PushMapPosition(Menus())
    ForEach Menus()
      *m = Menus()
      If *m\BarView And *m\BarGadget <> -1 And IsGadget(*m\BarGadget)
        If h = -1 Or MenuWindow(*m) = Active : h = GadgetHeight(*m\BarGadget) : EndIf
        If MenuWindow(*m) = Active : Break : EndIf
      EndIf
    Next
    PopMapPosition(Menus())
    If h <> -1 : ProcedureReturn h : EndIf
  EndIf
  ProcedureReturn MenuHeight()
EndProcedure

; Otro tema o estilo del menú: la barra los toma (y cambia de alto si hace falta)
Procedure MenuBarStyleChanged(*m.RadMenu)
  Protected *b.RadMenuBarView = *m\BarView
  If *b = 0 Or IsGadget(*b\Gadget) = 0 : ProcedureReturn : EndIf
  RadSetGadgetTheme(*b\Gadget, *m\Theme$)
  RadSetGadgetStyle(*b\Gadget, *m\Style$)
  Redraw(*b)                                   ; Layout ajusta el alto ya
EndProcedure
