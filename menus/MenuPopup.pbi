;==============================================================================
; Radget - Menús emergentes propios (fase 9, subfase 9.2)
;------------------------------------------------------------------------------
; RadDisplayPopupMenu() de un menú Radget abre una ventana sin borde por nivel
; (el menú y cada submenú abierto). Dentro hay un canvas Radget (RadMenuView,
; registrado como parte: sus eventos no llegan al programa) que se dibuja con
; el tema, el DPI y las animaciones de Radget. Esquinas rectas (una ventana no
; puede tener esquinas transparentes sin APIs).
;
; Teclado: la ventana del primer nivel se activa (así recibe las teclas sin poner
; atajos en la ventana del programa). Los submenús se abren sin activarse; las
; teclas las atiende siempre el nivel "de teclado" (MenuKeyLevel), venga de la
; ventana que venga.
;   Arriba/Abajo, Inicio/Fin, Derecha/Intro/Espacio abren un submenú, Izquierda
;   lo cierra, Escape cierra un nivel, Intro/Espacio eligen; una letra elige el
;   elemento con esa letra marcada con & (o recorre los que empiezan por ella).
; Ratón: pasar por un submenú lo abre (250 ms); camino en diagonal hacia el
;   submenú abierto sin cerrarlo; clic (o soltar el botón tras arrastrar) elige;
;   rueda y flechas si el menú no cabe en la pantalla.
; Se cierra al elegir, con Escape, al hacer clic fuera (la ventana del menú se
; desactiva) o al mover o redimensionar la ventana del programa.
;
; Al elegir se envía #PB_Event_Menu a la ventana del programa con el ID del
; elemento (EventMenu()), marcado con #RadEventTag + 2 en EventData(), y se
; llaman los RadBindMenuEvent de ese menú.
;
; Las ventanas de los niveles no se destruyen: al cerrar se ocultan y se
; reutilizan (una por nivel), como el desplegable del ComboBox.
;==============================================================================

#RadType_MenuView = 1000          ; fuera de la enumeración RadType (no es un gadget)

#RadEvent_MenuCheck  = #PB_Event_FirstCustomValue + 60006
#RadTimer_MenuHover  = $5AD00006
#RadTimer_MenuScroll = $5AD00007
; #RadMenuEventTag (= #RadEventTag + 2) es pública: ver Radget.pbi

#MenuMaxLevels  = 16
#MenuHoverDelay = 250             ; ms parado sobre un submenú antes de abrirlo
#MenuPadY       = 4               ; margen interior arriba y abajo (además del borde)
#MenuPadX       = 4               ; margen del resaltado a los lados
#MenuArrowH     = 18              ; zonas de desplazamiento (menú más alto que la pantalla)
#MenuLeadX      = 12              ; columna de marcas e iconos
#MenuLeadW      = 16
#MenuMinWidth   = 150

Structure RadMenuRow
  *Entry.RadMenuEntry
  Index.i                         ; posición de la entrada en el menú
  Kind.i                          ; #MenuKind_Item / _Sub / _Bar
  Y.d                             ; posición en el contenido (sin desplazar)
  H.d
  Disp$                           ; texto sin los &
  Mnemonic.i                      ; posición (1..) de la letra marcada con & (0 = ninguna)
  MnemonicChar$                   ; esa letra en minúsculas
EndStructure

Structure RadMenuView Extends RadGadget
  *Menu.RadMenu
  Level.i                         ; 0 = primer nivel
  Win.i                           ; ventana emergente
  *ParentView.RadMenuView
  ParentRow.i                     ; fila del nivel anterior que lo abrió
  ParentIndex.i                   ; entrada cuyos hijos muestra (-1 = raíz)
  OverflowFrom.i                  ; barra: títulos que no caben, desde este (-1 = no)
  List Rows.RadMenuRow()
  Hot.i                           ; fila resaltada (-1 = ninguna)
  Fade.RadFade
  SubRow.i                        ; fila cuyo submenú está abierto (-1 = ninguna)
  ScrollY.d
  ContentH.d
  Scrollable.i
  HasLead.i                       ; columna de marcas / iconos
  HasSub.i                        ; alguna fila abre un submenú
  KeyW.d                          ; ancho de la columna de atajos
  RowH.d
  WinX.d                          ; posición y tamaño de la ventana (pantalla, lógicos)
  WinY.d
  WinW.d
  WinH.d
  PoolOwner.i                     ; ventana del programa para la que se creó
  OpenT.d                         ; progreso de la aparición (0..1)
EndStructure

Prototype MenuCallbackProto()

Global Dim MenuLv.i(#MenuMaxLevels)   ; *RadMenuView abiertos por nivel
Global MenuDepth.i                    ; niveles abiertos (0 = ninguno)
Global *MenuOpen.RadMenu              ; menú abierto
Global MenuOwner.i = -1               ; ventana del programa
Global MenuPrevGadget.i = -1          ; gadget activo al abrir (se le devuelve el foco)
Global MenuOpenTime.i, MenuPressed.i, MenuKeyLevel.i, MenuShowMnemonics.i
Global MenuMouseX.d, MenuMouseY.d     ; última posición del ratón (pantalla)
Global MenuHoverWin.i = -1, *MenuHoverView.RadMenuView
Global MenuScrollWin.i = -1, *MenuScrollView.RadMenuView, MenuScrollDir.i
Global Dim MenuPool.i(#MenuMaxLevels) ; ventana (vista) de cada nivel, reutilizada
Global MenuPickedNumber.i = -1, MenuPickedID.i
Global MenuSubClosedTime.i            ; cuándo se cerró un submenú (ver MenuCheckHandler)
Global MenuNextOverflow.i = -1        ; MenuOpenLevel: vista de títulos que no caben
Global MenuSwitching.i                ; cambiando de título en la barra (sin animación)
Global *MenuBarOpen                   ; barra (RadMenuBarView) cuyo menú está abierto
Global MenuBarOpenTitle.i = -1        ; título abierto de esa barra

; Barra de menú (menus/MenuBar.pbi)
Declare MenuBarClosed()
Declare MenuBarStep(Dir)
Declare MenuBarEscape()
Declare.i MenuBarHasMouse()

Declare MenuCloseAll(Refocus)

; Devuelve el foco a un gadget tras cerrar un menú. Un campo de texto que recibe el
; foco sin un clic lo selecciona todo (como con Tab); aquí no: conserva la selección
; (si no, "Cortar" del menú contextual cortaría todo el texto).
Procedure MenuRefocusGadget(Gadget)
  Protected *g.RadGadget, *e.RadEdit
  If Gadget = -1 Or IsGadget(Gadget) = 0 : ProcedureReturn : EndIf
  *g = GetRad(Gadget)
  If *g And *g\Edit
    *e = *g\Edit
    *e\MouseFocus = #True
  EndIf
  SetActiveGadget(Gadget)
EndProcedure

;--- Utilidades -------------------------------------------------------------------

; Texto sin los & de las letras de acceso ("&&" = "&"); *Pos = letra marcada (1..)
Procedure.s MenuStripMnemonic(Text$, *Pos.Integer)
  Protected i = 1, n = Len(Text$), c$, r$, Pos
  While i <= n
    c$ = Mid(Text$, i, 1)
    If c$ = "&" And i < n
      i + 1
      c$ = Mid(Text$, i, 1)
      If c$ <> "&" And Pos = 0 : Pos = Len(r$) + 1 : EndIf
    EndIf
    r$ + c$
    i + 1
  Wend
  *Pos\i = Pos
  ProcedureReturn r$
EndProcedure

; Pantalla (lógica) que contiene el punto (x, y)
Procedure MenuDesktopAt(x.d, y.d, *r.RadRect)
  Protected n, i, dx.d, dy.d, dw.d, dh.d
  *r\x = 0 : *r\y = 0 : *r\w = 1920 : *r\h = 1080
  n = ExamineDesktops()
  For i = 0 To n - 1
    dx = DesktopToLogical(DesktopX(i)) : dy = DesktopToLogical(DesktopY(i))
    dw = DesktopToLogical(DesktopWidth(i)) : dh = DesktopToLogical(DesktopHeight(i))
    If i = 0                                   ; por defecto, la principal
      *r\x = dx : *r\y = dy : *r\w = dw : *r\h = dh
    EndIf
    If x >= dx And x < dx + dw And y >= dy And y < dy + dh
      *r\x = dx : *r\y = dy : *r\w = dw : *r\h = dh
      Break
    EndIf
  Next
EndProcedure

Procedure.d MenuScreenMouseX()
  ProcedureReturn DesktopToLogical(DesktopMouseX())
EndProcedure

Procedure.d MenuScreenMouseY()
  ProcedureReturn DesktopToLogical(DesktopMouseY())
EndProcedure

; ¿Está el punto P dentro del triángulo ABC?
Procedure.i MenuInTriangle(px.d, py.d, ax.d, ay.d, bx.d, by.d, cx.d, cy.d)
  Protected d1.d = (px - bx) * (ay - by) - (ax - bx) * (py - by)
  Protected d2.d = (px - cx) * (by - cy) - (bx - cx) * (py - cy)
  Protected d3.d = (px - ax) * (cy - ay) - (cx - ax) * (py - ay)
  Protected Neg = Bool(d1 < 0 Or d2 < 0 Or d3 < 0)
  Protected Pos = Bool(d1 > 0 Or d2 > 0 Or d3 > 0)
  ProcedureReturn Bool(Not (Neg And Pos))
EndProcedure

Procedure.i MenuIsOpenView(*v.RadMenuView)
  Protected i
  If *v = 0 : ProcedureReturn #False : EndIf
  For i = 0 To MenuDepth - 1
    If MenuLv(i) = *v : ProcedureReturn #True : EndIf
  Next
  ProcedureReturn #False
EndProcedure

;--- Medidas y colocación -----------------------------------------------------------

; Filas de una vista: los hijos directos de ParentIndex (o el primer nivel)
Procedure MenuViewBuild(*v.RadMenuView)
  Protected *m.RadMenu = *v\Menu, Idx, Lvl, *e.RadMenuEntry
  ClearList(*v\Rows())
  ; títulos de la barra que no caben: cada uno, como un submenú
  If *v\OverflowFrom >= 0
    ForEach *m\Entries()
      If *m\Entries()\Kind = #MenuKind_Title
        If Lvl >= *v\OverflowFrom
          LastElement(*v\Rows())
          AddElement(*v\Rows())
          *v\Rows()\Entry = @*m\Entries()
          *v\Rows()\Index = ListIndex(*m\Entries())
          *v\Rows()\Kind  = #MenuKind_Sub
        EndIf
        Lvl + 1
      EndIf
    Next
    ProcedureReturn
  EndIf
  If *v\ParentIndex >= 0
    If SelectElement(*m\Entries(), *v\ParentIndex) = 0 : ProcedureReturn : EndIf
    Lvl = *m\Entries()\Level + 1
    Idx = *v\ParentIndex + 1
  Else
    Lvl = 0
    Idx = 0
  EndIf
  If SelectElement(*m\Entries(), Idx)
    Repeat
      *e = @*m\Entries()
      If *e\Level < Lvl : Break : EndIf                 ; fin de la rama
      If *e\Level = Lvl And *e\Kind <> #MenuKind_Title
        LastElement(*v\Rows())
        AddElement(*v\Rows())
        *v\Rows()\Entry = *e
        *v\Rows()\Index = Idx
        *v\Rows()\Kind  = *e\Kind
      EndIf
      Idx + 1
    Until NextElement(*m\Entries()) = 0
  EndIf
EndProcedure

; Tamaños de las filas y de la ventana (fuera del dibujo: mide con una imagen)
Procedure MenuViewLayout(*v.RadMenuView)
  Protected *t.RadTheme = ThemeOf(*v), Font = GadgetFontID(*v, *t), lh.d, y.d, s.d = DpiScale()
  Protected TextMax.d, KeyMax.d, w.d, Pos, *e.RadMenuEntry, Measure
  lh = FontLineHeight(Font)
  ; alto de fila según el margen vertical del tema (4 por defecto; estilo Compact: 2)
  *v\RowH = Round(lh + 2 * *t\Value[#RadValue_PaddingY] + 2, #PB_Round_Nearest)
  *v\HasLead = #False : *v\HasSub = #False
  If MeasureImage = 0 : MeasureImage = CreateImage(#PB_Any, 8, 8) : EndIf
  If MeasureImage And StartDrawing(ImageOutput(MeasureImage))
    DrawingFont(Font)
    Measure = #True
  EndIf
  y = 1 + #MenuPadY
  ForEach *v\Rows()
    *e = *v\Rows()\Entry
    *v\Rows()\Y = y
    If *v\Rows()\Kind = #MenuKind_Bar
      *v\Rows()\H = 9
    Else
      *v\Rows()\H = *v\RowH
      *v\Rows()\Disp$ = MenuStripMnemonic(*e\Text$, @Pos)
      *v\Rows()\Mnemonic = Pos
      *v\Rows()\MnemonicChar$ = ""
      If Pos : *v\Rows()\MnemonicChar$ = LCase(Mid(*v\Rows()\Disp$, Pos, 1)) : EndIf
      If Measure
        TextMax = MaxD(TextMax, TextWidth(*v\Rows()\Disp$) / s)
        If *e\Key$ <> "" : KeyMax = MaxD(KeyMax, TextWidth(*e\Key$) / s) : EndIf
      EndIf
      If (*v\Menu\ImageMenu And *e\ImageID) Or *e\State Or *e\Group : *v\HasLead = #True : EndIf
      If *v\Rows()\Kind = #MenuKind_Sub : *v\HasSub = #True : EndIf
    EndIf
    y + *v\Rows()\H
  Next
  If Measure : StopDrawing() : EndIf
  *v\ContentH = y + #MenuPadY + 1
  *v\KeyW = Round(KeyMax + 1, #PB_Round_Up)
  If *v\HasLead
    w = #MenuLeadX + #MenuLeadW + 10
  Else
    w = 16
  EndIf
  w + TextMax + 2
  If KeyMax > 0 : w + 32 + *v\KeyW : EndIf
  If *v\HasSub : w + 22 : EndIf
  w + 14
  *v\WinW = Round(MaxD(w, #MenuMinWidth), #PB_Round_Up)
  *v\WinH = Round(*v\ContentH, #PB_Round_Up)
EndProcedure

Procedure.d MenuTextX(*v.RadMenuView)
  If *v\HasLead : ProcedureReturn #MenuLeadX + #MenuLeadW + 10 : EndIf
  ProcedureReturn 16
EndProcedure

; Coloca la ventana en (x, y) dentro de la pantalla. Si no cabe a la derecha se
; abre hacia la izquierda con el borde derecho en LeftX; si no cabe abajo, hacia
; arriba con el borde inferior en UpY (UpY < 0: se sube lo justo).
Procedure MenuPlace(*v.RadMenuView, x.d, y.d, LeftX.d, UpY.d)
  Protected r.RadRect, w.d = *v\WinW, h.d = Round(*v\ContentH, #PB_Round_Up)
  MenuDesktopAt(x, y, @r)
  If h > r\h : h = r\h : EndIf
  If x + w > r\x + r\w : x = LeftX - w : EndIf
  If x < r\x : x = r\x : EndIf
  If y + h > r\y + r\h
    If UpY >= 0 And UpY - h >= r\y
      y = UpY - h
    Else
      y = r\y + r\h - h
    EndIf
  EndIf
  If y < r\y : y = r\y : EndIf
  *v\WinX = Round(x, #PB_Round_Nearest)
  *v\WinY = Round(y, #PB_Round_Nearest)
  *v\WinH = Round(h, #PB_Round_Down)
  *v\Scrollable = Bool(*v\WinH < *v\ContentH - 0.5)
  *v\ScrollY = 0
EndProcedure

;--- Desplazamiento ---------------------------------------------------------------------

Procedure.d MenuOff(*v.RadMenuView)
  If *v\Scrollable : ProcedureReturn #MenuArrowH : EndIf
  ProcedureReturn 0
EndProcedure

Procedure.d MenuMaxScroll(*v.RadMenuView)
  If *v\Scrollable = #False : ProcedureReturn 0 : EndIf
  ProcedureReturn MaxD(*v\ContentH - (*v\WinH - 2 * #MenuArrowH), 0)
EndProcedure

Procedure MenuScrollTo(*v.RadMenuView, y.d)
  y = ClampD(y, 0, MenuMaxScroll(*v))
  If y <> *v\ScrollY
    *v\ScrollY = y
    RedrawMain(*v)
  EndIf
EndProcedure

; Fila bajo una y del canvas: índice, -1 = ninguna (o separador), -2 / -3 =
; flecha de subir / bajar
Procedure.i MenuRowAt(*v.RadMenuView, y.d)
  Protected Off.d = MenuOff(*v), i, Top.d
  If *v\Scrollable
    If y < Off : ProcedureReturn -2 : EndIf
    If y >= *v\WinH - Off : ProcedureReturn -3 : EndIf
  EndIf
  ForEach *v\Rows()
    Top = *v\Rows()\Y - *v\ScrollY + Off
    If y >= Top And y < Top + *v\Rows()\H
      If *v\Rows()\Kind = #MenuKind_Bar : ProcedureReturn -1 : EndIf
      ProcedureReturn i
    EndIf
    i + 1
  Next
  ProcedureReturn -1
EndProcedure

Procedure.d MenuRowTop(*v.RadMenuView, Row)
  If SelectElement(*v\Rows(), Row)
    ProcedureReturn *v\Rows()\Y - *v\ScrollY + MenuOff(*v)
  EndIf
  ProcedureReturn 0
EndProcedure

Procedure MenuEnsureVisible(*v.RadMenuView, Row)
  Protected Top.d, Off.d = MenuOff(*v)
  If *v\Scrollable = #False Or SelectElement(*v\Rows(), Row) = 0 : ProcedureReturn : EndIf
  Top = *v\Rows()\Y - *v\ScrollY + Off
  If Top < Off
    MenuScrollTo(*v, *v\ScrollY - (Off - Top))
  ElseIf Top + *v\Rows()\H > *v\WinH - Off
    MenuScrollTo(*v, *v\ScrollY + (Top + *v\Rows()\H - (*v\WinH - Off)))
  EndIf
EndProcedure

Procedure MenuStopScroll()
  If MenuScrollWin <> -1 And IsWindow(MenuScrollWin) : RemoveWindowTimer(MenuScrollWin, #RadTimer_MenuScroll) : EndIf
  MenuScrollWin = -1 : *MenuScrollView = 0 : MenuScrollDir = 0
EndProcedure

Procedure MenuStartScroll(*v.RadMenuView, Dir)
  If *MenuScrollView = *v And MenuScrollDir = Dir : ProcedureReturn : EndIf
  MenuStopScroll()
  *MenuScrollView = *v : MenuScrollDir = Dir : MenuScrollWin = *v\Win
  AddWindowTimer(*v\Win, #RadTimer_MenuScroll, 30)
EndProcedure

;--- Dibujo -------------------------------------------------------------------------------

Procedure MenuViewDraw(*v.RadMenuView, W.d, H.d)
  Protected *t.RadTheme = ThemeOf(*v), *e.RadMenuEntry, i, a.d, y.d, rh.d
  Protected Off.d = MenuOff(*v), Top.d, Bottom.d, lh.d, r.d, TextX.d, KeyX.d, Avail.d, tw.d, ux.d, uw.d
  Protected Fill, TextCol, MutedCol, Disabled, cy.d, ImgW.d, ImgH.d, Accent = *t\Color[#RadColor_Accent]
  Protected Bg = *t\Color[#RadColor_Surface], e.d, dy.d, IconCol

  DrawRoundBox(0, 0, W, H, 0, *t\Color[#RadColor_Surface], *t\Color[#RadColor_Border], 1)
  ApplyFont(*v, *t)
  lh = LineHeight()
  AnimFade(*v, @*v\Fade, *v\Hot)
  ; aparición: el contenido baja un poco y aparece sobre el fondo (la ventana no
  ; puede ser semitransparente sin APIs). El progreso avanza en la pasada de medida.
  If DrawPass = #Pass_Measure Or DrawPass = #Pass_None
    If AnimEnabled = #False Or AnimTime <= 0 : *v\OpenT = 1 : EndIf
    If *v\OpenT < 1
      *v\OpenT = MinD(*v\OpenT + AnimStepOf(*v) * 1.4, 1)
      If *v\OpenT < 1 : *v\AnimBusy = #True : EndIf
    EndIf
  EndIf
  e  = 1 - Pow(1 - *v\OpenT, 3)
  dy = -6 * (1 - e)
  r = MinD(*t\Value[#RadValue_Radius], 4)
  TextX = MenuTextX(*v)
  KeyX = W - 14 - *v\KeyW
  If *v\HasSub : KeyX - 22 : EndIf

  ; contenido (recortado entre las flechas si el menú no cabe)
  Top = MaxD(Off, 1) : Bottom = H - MaxD(Off, 1)
  If ShapePass()
    SaveVectorState()
    AddPathBox(0, Top, W, Bottom - Top)
    ClipPath()
  ElseIf DrawPass = #Pass_Text
    ClipOutput(0, ToPixel(Top), ToPixel(W), ToPixel(Bottom - Top))
  EndIf

  ForEach *v\Rows()
    y  = *v\Rows()\Y - *v\ScrollY + Off + dy
    rh = *v\Rows()\H
    If y + rh >= Top And y <= Bottom
      *e = *v\Rows()\Entry
      If *v\Rows()\Kind = #MenuKind_Bar
        If ShapePass()
          VectorSourceColor(ColorLerp(Bg, *t\Color[#RadColor_Border], e))
          AddPathBox(10, Snap(y + rh / 2 - 0.5), W - 20, 1)
          FillPath()
        EndIf
      Else
        Disabled = *e\Disabled
        a = AnimFadeOf(@*v\Fade, i)
        If i = *v\SubRow : a = 1 : EndIf
        ; resaltado
        If a > 0.01
          If Disabled
            Fill = FadeColor(*t\Color[#RadColor_ControlHover], a * e)
          Else
            Fill = FadeColor(Accent, a * e)
          EndIf
          DrawRoundBox(#MenuPadX, y, W - 2 * #MenuPadX, rh, r, Fill, 0, 0)
        EndIf
        If Disabled
          TextCol  = *t\Color[#RadColor_TextDisabled]
          MutedCol = TextCol
        Else
          TextCol  = ColorLerp(*t\Color[#RadColor_Text], *t\Color[#RadColor_AccentText], a)
          MutedCol = ColorLerp(*t\Color[#RadColor_TextMuted], *t\Color[#RadColor_AccentText], a)
        EndIf
        ; color del icono teñido: el suyo (o el del texto); sobre el resaltado, el del texto
        If Disabled
          IconCol = TextCol
        ElseIf *e\IconColorSet
          IconCol = ColorLerp(*e\IconColor, *t\Color[#RadColor_AccentText], a)
        Else
          IconCol = TextCol
        EndIf
        TextCol  = ColorLerp(Bg, TextCol, e)
        MutedCol = ColorLerp(Bg, MutedCol, e)
        IconCol  = ColorLerp(Bg, IconCol, e)
        ; marca o icono
        cy = y + (rh - #MenuLeadW) / 2
        If *v\Menu\ImageMenu And *e\ImageID
          If *e\State And ShapePass()
            ; marcado con icono: el icono sobre un fondo de acento suave
            VectorSourceColor(FadeColor(ColorLerp(Accent, *t\Color[#RadColor_AccentText], a), 0.28 * e))
            PathRoundBox(#MenuLeadX - 3, cy - 3, #MenuLeadW + 6, #MenuLeadW + 6, MinD(r, 3))
            FillPath()
          EndIf
          If (*e\Icon\Flags & #RadIcon_Tint) And *e\Icon\W > 0
            DrawIcon(@*e\Icon, #MenuLeadX, cy, #MenuLeadW, IconCol, Disabled)
          Else
            ImgW = 0 : ImgH = 0
            If *e\Image <> -1 And IsImage(*e\Image) : ImgW = ImageWidth(*e\Image) : ImgH = ImageHeight(*e\Image) : EndIf
            DrawImageFit(*e\ImageID, ImgW, ImgH, #MenuLeadX, cy, #MenuLeadW, #MenuLeadW, (255 - 145 * Bool(Disabled)) * e)
          EndIf
        ElseIf *e\State
          If *e\Group
            DrawCircle(#MenuLeadX + #MenuLeadW / 2, cy + #MenuLeadW / 2, 3.5, TextCol, 0, 0)
          Else
            DrawCheckMark(#MenuLeadX, cy, #MenuLeadW, TextCol)
          EndIf
        EndIf
        ; texto
        If *e\Key$ <> ""
          Avail = KeyX - 16 - TextX
        ElseIf *v\HasSub
          Avail = W - 36 - TextX
        Else
          Avail = W - 14 - TextX
        EndIf
        tw = DrawTextBox(*v\Rows()\Disp$, TextX, y, Avail, rh, #RadAlign_Left, TextCol)
        If MenuShowMnemonics And *v\Rows()\Mnemonic > 0
          ux = TextW(Left(*v\Rows()\Disp$, *v\Rows()\Mnemonic - 1))
          uw = TextW(Mid(*v\Rows()\Disp$, *v\Rows()\Mnemonic, 1))
          If ShapePass() And ux + uw <= tw + 0.5
            VectorSourceColor(TextCol)
            AddPathBox(TextX + ux, Snap(y + (rh - lh) / 2 + lh - 1), uw, 1)
            FillPath()
          EndIf
        EndIf
        ; atajo y flecha de submenú
        If *e\Key$ <> ""
          DrawTextBox(*e\Key$, KeyX, y, *v\KeyW, rh, #RadAlign_Right, MutedCol)
        EndIf
        If *v\Rows()\Kind = #MenuKind_Sub
          DrawChevron(W - 16, y + rh / 2, 3.5, #RadDir_Right, TextCol)
        EndIf
      EndIf
    EndIf
    i + 1
  Next

  If ShapePass()
    RestoreVectorState()
  ElseIf DrawPass = #Pass_Text
    UnclipOutput()
  EndIf

  ; flechas de desplazamiento
  If *v\Scrollable
    If *v\ScrollY > 0 : Fill = *t\Color[#RadColor_Text] : Else : Fill = *t\Color[#RadColor_TextDisabled] : EndIf
    DrawChevron(W / 2, Off / 2 + 1, 4, #RadDir_Up, Fill)
    If *v\ScrollY < MenuMaxScroll(*v) : Fill = *t\Color[#RadColor_Text] : Else : Fill = *t\Color[#RadColor_TextDisabled] : EndIf
    DrawChevron(W / 2, H - Off / 2 - 1, 4, #RadDir_Down, Fill)
  EndIf
EndProcedure

;--- Abrir y cerrar niveles ------------------------------------------------------------------

Declare MenuViewEvent(*v.RadMenuView, Type)
Declare MenuDeactivated()
Declare MenuMacFirstClick()

Procedure.i MenuTabHook(*g.RadGadget, Backward)
  ProcedureReturn #True                ; Tab no hace nada dentro de un menú
EndProcedure

; Ventanas de los niveles: no se destruyen al cerrar el menú, se ocultan y se
; reutilizan (una por nivel), como el desplegable del ComboBox. Solo se crean de
; nuevo si cambia la ventana del programa.
Procedure MenuPoolDestroy(Level)
  Protected *v.RadMenuView = MenuPool(Level), Win
  MenuPool(Level) = 0
  If *v = 0 : ProcedureReturn : EndIf
  Win = *v\Win
  If FindMapElement(Parts(), Str(*v\Gadget)) : DeleteMapElement(Parts()) : EndIf
  If GetRad(*v\Gadget) = *v : ReleaseRad(*v) : EndIf
  If IsWindow(Win) : CloseWindow(Win) : EndIf
  If FindMapElement(AnimWindows(), Str(Win)) : DeleteMapElement(AnimWindows()) : EndIf
EndProcedure

; Prepara (oculta) la ventana de un nivel. x, y, LeftX, UpY: ver MenuPlace. Si el
; nivel ya está a la vista (cambiar de título en la barra), se rehace en su sitio
; sin ocultarlo, así no pierde el foco.
Procedure.i MenuOpenLevel(*m.RadMenu, ParentIndex, Level, *pv.RadMenuView, ParentRow, x.d, y.d, LeftX.d, UpY.d)
  Protected *v.RadMenuView, Win, Old, G, *t.RadTheme, Fresh
  If Level >= #MenuMaxLevels Or IsWindow(MenuOwner) = 0 : ProcedureReturn 0 : EndIf
  *v = MenuPool(Level)
  If *v
    If IsWindow(*v\Win) = 0 Or *v\PoolOwner <> MenuOwner Or GetRad(*v\Gadget) <> *v
      If MenuLv(Level) = *v : ProcedureReturn 0 : EndIf   ; no debería pasar
      MenuPoolDestroy(Level)
      *v = 0
    EndIf
  EndIf
  If *v = 0
    *v = AllocateStructure(RadMenuView)
    If *v = 0 : ProcedureReturn 0 : EndIf
    Fresh = #True
  EndIf
  *v\Menu = *m : *v\ParentIndex = ParentIndex : *v\Level = Level
  *v\ParentView = *pv : *v\ParentRow = ParentRow
  *v\Hot = -1 : *v\SubRow = -1 : *v\ScrollY = 0
  *v\OverflowFrom = MenuNextOverflow : MenuNextOverflow = -1
  *v\Fade\Init = #False : *v\AnimReady = #False      ; el primer dibujado no se anima
  *v\OpenT = Bool(MenuSwitching)                     ; ...salvo la aparición (no al cambiar de título)
  *v\Theme$ = *m\Theme$ : *v\Style$ = *m\Style$
  *t = ThemeOf(*v)
  MenuViewBuild(*v)
  If ListSize(*v\Rows()) = 0
    If Fresh : FreeStructure(*v) : EndIf
    ProcedureReturn 0
  EndIf
  MenuViewLayout(*v)
  MenuPlace(*v, x, y, LeftX, UpY)

  If Fresh
    Win = OpenWindow(#PB_Any, *v\WinX, *v\WinY, *v\WinW, *v\WinH, "", #PB_Window_BorderLess | #PB_Window_Invisible | #PB_Window_NoActivate, WindowID(MenuOwner))
    If Win = 0 : FreeStructure(*v) : ProcedureReturn 0 : EndIf
    *v\Type      = #RadType_MenuView
    *v\Draw      = @MenuViewDraw()
    *v\OnEvent   = @MenuViewEvent()
    *v\Animated  = #True
    *v\AnimOwn   = #True
    *v\TabHook   = @MenuTabHook()
    Old = UseGadgetList(WindowID(Win))
    G = CreateRad(*v, #PB_Any, 0, 0, *v\WinW, *v\WinH)
    If Old : UseGadgetList(Old) : EndIf
    If G = 0 : CloseWindow(Win) : ProcedureReturn 0 : EndIf   ; CreateRad ya ha liberado *v
    *v\Win       = Win
    *v\Window    = Win
    *v\PoolOwner = MenuOwner
    Parts(Str(*v\Gadget)) = *v         ; sus eventos no llegan al programa
    MenuPool(Level) = *v
  Else
    Win = *v\Win
    ; primero el contenido nuevo y después la ventana (así no se ve un fotograma
    ; con el contenido anterior en el sitio nuevo)
    ResizeGadget(*v\Gadget, 0, 0, *v\WinW, *v\WinH)
    Redraw(*v)
    ResizeWindow(Win, *v\WinX, *v\WinY, *v\WinW, *v\WinH)
    UnbindEvent(#PB_Event_DeactivateWindow, @MenuDeactivated(), Win)
    CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
      UnbindEvent(#PB_Event_ActivateWindow, @MenuMacFirstClick(), Win)
    CompilerEndIf
  EndIf
  SetWindowColor(Win, *t\Color[#RadColor_Surface] & $FFFFFF)
  MenuLv(Level) = *v
  MenuDepth = Level + 1
  BindEvent(#PB_Event_DeactivateWindow, @MenuDeactivated(), Win)
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    If Level > 0 : BindEvent(#PB_Event_ActivateWindow, @MenuMacFirstClick(), Win) : EndIf
  CompilerEndIf
  Redraw(*v)
  ProcedureReturn *v
EndProcedure

; El primer nivel recupera el foco (el teclado) si lo ha perdido
Procedure MenuRefocusRoot()
  Protected *r.RadMenuView = MenuLv(0)
  If MenuDepth = 0 Or *r = 0 Or IsWindow(*r\Win) = 0 : ProcedureReturn : EndIf
  If GetActiveWindow() <> *r\Win : SetActiveWindow(*r\Win) : EndIf
  If IsGadget(*r\Gadget) And GetActiveGadget() <> *r\Gadget : SetActiveGadget(*r\Gadget) : EndIf
EndProcedure

; Oculta los niveles desde Level (se liberan después, fuera de sus eventos)
Procedure MenuCloseFrom(Level)
  Protected i, *v.RadMenuView, *pv.RadMenuView
  If Level < 0 : Level = 0 : EndIf
  For i = MenuDepth - 1 To Level Step -1
    *v = MenuLv(i)
    If *v
      UnbindEvent(#PB_Event_DeactivateWindow, @MenuDeactivated(), *v\Win)
      CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
        UnbindEvent(#PB_Event_ActivateWindow, @MenuMacFirstClick(), *v\Win)
      CompilerEndIf
      If *MenuHoverView = *v
        If IsWindow(MenuHoverWin) : RemoveWindowTimer(MenuHoverWin, #RadTimer_MenuHover) : EndIf
        MenuHoverWin = -1 : *MenuHoverView = 0
      EndIf
      If *MenuScrollView = *v : MenuStopScroll() : EndIf
      AnimStop(*v)
      If IsWindow(*v\Win) : HideWindow(*v\Win, #True) : EndIf
      MenuLv(i) = 0                       ; la ventana se queda (oculta) para la próxima vez
    EndIf
  Next
  If Level < MenuDepth : MenuDepth = Level : EndIf
  If Level > 0
    *pv = MenuLv(Level - 1)
    If *pv And *pv\SubRow <> -1
      *pv\SubRow = -1
      RedrawMain(*pv)
    EndIf
  EndIf
  If MenuKeyLevel > MenuDepth - 1 : MenuKeyLevel = MaxI(MenuDepth - 1, 0) : EndIf
  ; cerrar solo un submenú: si su ventana tenía el foco, el sistema puede dárselo a
  ; la ventana del programa (y parecería un clic fuera); el primer nivel lo recupera
  If Level > 0 And MenuDepth > 0
    MenuSubClosedTime = ElapsedMilliseconds()
    MenuRefocusRoot()
  EndIf
EndProcedure


Procedure MenuOwnerMoved()
  MenuCloseAll(#False)
EndProcedure

; Una ventana del menú se ha desactivado (o se ha activado la del programa):
; comprobar después a dónde ha ido el foco
Procedure MenuDeactivated()
  PostEvent(#RadEvent_MenuCheck)
EndProcedure

Procedure MenuCheckHandler()
  Protected i, Active, *v.RadMenuView
  If MenuDepth = 0 : ProcedureReturn : EndIf
  Active = GetActiveWindow()
  For i = 0 To MenuDepth - 1
    *v = MenuLv(i)
    If *v And *v\Win = Active : ProcedureReturn : EndIf
  Next
  ; el ratón está sobre un nivel: se está usando (la activación aún no ha llegado)
  For i = 0 To MenuDepth - 1
    *v = MenuLv(i)
    If *v And IsWindow(*v\Win) And WindowMouseX(*v\Win) >= 0 And WindowMouseY(*v\Win) >= 0 And Active = -1
      ProcedureReturn
    EndIf
  Next
  ; clic en la barra con su menú abierto: lo atiende la barra (cerrar o cambiar)
  If *MenuBarOpen And MenuBarHasMouse() : ProcedureReturn : EndIf
  ; menú recién abierto (al cambiar de título se cierra uno y se abre otro)
  If ElapsedMilliseconds() - MenuOpenTime < 300
    MenuRefocusRoot()
    ProcedureReturn
  EndIf
  ; justo después de cerrar un submenú nosotros: no es un clic fuera
  If ElapsedMilliseconds() - MenuSubClosedTime < 400
    MenuRefocusRoot()
    ProcedureReturn
  EndIf
  MenuCloseAll(#False)
EndProcedure
BindEvent(#RadEvent_MenuCheck, @MenuCheckHandler())

; macOS: el primer clic en un submenú (ventana no activa) solo la activa
Procedure MenuMacFirstClick()
  Protected i, *v.RadMenuView
  For i = 1 To MenuDepth - 1
    *v = MenuLv(i)
    If *v And *v\Win = EventWindow() : PopupFirstClick(*v\Win, *v) : Break : EndIf
  Next
EndProcedure

; Cierra todo. Refocus = #True devuelve el foco a la ventana y al gadget de antes
; (al elegir o con Escape; no al hacer clic fuera).
Procedure MenuCloseAll(Refocus)
  Protected Owner = MenuOwner
  If *MenuOpen = 0 And MenuDepth = 0 : ProcedureReturn : EndIf
  MenuCloseFrom(0)
  If IsWindow(Owner)
    UnbindEvent(#PB_Event_MoveWindow, @MenuOwnerMoved(), Owner)
    UnbindEvent(#PB_Event_SizeWindow, @MenuOwnerMoved(), Owner)
    UnbindEvent(#PB_Event_ActivateWindow, @MenuDeactivated(), Owner)
  EndIf
  If Refocus And IsWindow(Owner)
    SetActiveWindow(Owner)
    MenuRefocusGadget(MenuPrevGadget)
  EndIf
  *MenuOpen = 0
  MenuOwner = -1
  MenuPrevGadget = -1
  MenuShowMnemonics = #False
  MenuBarClosed()                      ; la barra deja de resaltar el título
EndProcedure

;--- Acciones ----------------------------------------------------------------------------------

; Elige un elemento: cierra todo y envía el evento de menú
Procedure MenuPick(*v.RadMenuView, Row)
  Protected *e.RadMenuEntry, ID, Owner = MenuOwner, Number
  If SelectElement(*v\Rows(), Row) = 0 : ProcedureReturn : EndIf
  *e = *v\Rows()\Entry
  If *v\Rows()\Kind <> #MenuKind_Item Or *e\Disabled : ProcedureReturn : EndIf
  ID = *e\ID
  Number = *v\Menu\Menu
  MenuCloseAll(#True)
  MenuPickedNumber = Number
  MenuPickedID     = ID
  If IsWindow(Owner)
    PostEvent(#PB_Event_Menu, Owner, ID, 0, #RadMenuEventTag)
  EndIf
EndProcedure

; Llama a los RadBindMenuEvent del menú cuando llega el evento enviado al elegir
Procedure MenuBindDispatch()
  Protected *m.RadMenu, ID = EventMenu(), cb.MenuCallbackProto
  Protected NewList Calls.i()
  If MenuPickedNumber = -1 Or EventData() <> #RadMenuEventTag Or ID <> MenuPickedID : ProcedureReturn : EndIf
  *m = MenuGet(MenuPickedNumber)
  MenuPickedNumber = -1
  If *m = 0 : ProcedureReturn : EndIf
  ForEach *m\Binds()
    If *m\Binds()\ID = ID : AddElement(Calls()) : Calls() = *m\Binds()\Proc : EndIf
  Next
  ForEach Calls()
    cb = Calls()
    cb()
  Next
EndProcedure
BindEvent(#PB_Event_Menu, @MenuBindDispatch())

Procedure MenuSetHot(*v.RadMenuView, Row)
  If Row <> *v\Hot
    *v\Hot = Row
    RedrawMain(*v)
  EndIf
EndProcedure

Declare MenuMoveHot(*v.RadMenuView, Dir)

; Abre el submenú de la fila Row. SelectFirst: elige su primera fila (teclado).
Procedure MenuOpenSub(*v.RadMenuView, Row, SelectFirst)
  Protected *sv.RadMenuView, x.d, y.d, Index
  If *v\SubRow = Row And *v\Level + 1 < MenuDepth
    *sv = MenuLv(*v\Level + 1)
    If SelectFirst And *sv
      *sv\Hot = -1
      MenuMoveHot(*sv, 1)
      MenuKeyLevel = *sv\Level
    EndIf
    ProcedureReturn
  EndIf
  MenuCloseFrom(*v\Level + 1)
  If SelectElement(*v\Rows(), Row) = 0 : ProcedureReturn : EndIf
  If *v\Rows()\Kind <> #MenuKind_Sub Or *v\Rows()\Entry\Disabled : ProcedureReturn : EndIf
  Index = *v\Rows()\Index
  ; un submenú vacío (RadClearSubMenu) no se abre
  If *v\OverflowFrom < 0
    If SelectElement(*v\Menu\Entries(), Index + 1) = 0 : ProcedureReturn : EndIf
    If *v\Menu\Entries()\Level <= *v\Rows()\Entry\Level : ProcedureReturn : EndIf
  EndIf
  x = *v\WinX + *v\WinW - 2
  y = *v\WinY + MenuRowTop(*v, Row) - 1 - #MenuPadY
  *sv = MenuOpenLevel(*v\Menu, Index, *v\Level + 1, *v, Row, x, y, *v\WinX + 2, -1)
  If *sv = 0 : ProcedureReturn : EndIf
  *v\SubRow = Row
  *v\Hot    = Row
  HideWindow(*sv\Win, #False, #PB_Window_NoActivate)
  If SelectFirst
    MenuMoveHot(*sv, 1)
    MenuKeyLevel = *sv\Level
  EndIf
  RedrawMain(*v)
EndProcedure

; Fila resaltada por teclado: cierra el submenú de otra fila y la hace visible
Procedure MenuSetHotKey(*v.RadMenuView, Row)
  If *v\SubRow <> -1 And Row <> *v\SubRow : MenuCloseFrom(*v\Level + 1) : EndIf
  *v\Hot = Row
  MenuEnsureVisible(*v, Row)
  RedrawMain(*v)
EndProcedure

Procedure MenuMoveHot(*v.RadMenuView, Dir)
  Protected n = ListSize(*v\Rows()), i, k
  If n = 0 : ProcedureReturn : EndIf
  i = *v\Hot
  If i < 0
    If Dir > 0 : i = -1 : Else : i = n : EndIf
  EndIf
  For k = 1 To n
    i + Dir
    If i >= n : i = 0 : ElseIf i < 0 : i = n - 1 : EndIf
    SelectElement(*v\Rows(), i)
    If *v\Rows()\Kind <> #MenuKind_Bar And *v\Rows()\Entry\Disabled = #False
      MenuSetHotKey(*v, i)
      ProcedureReturn
    EndIf
  Next
EndProcedure

; Intro / Espacio / clic sobre una fila
Procedure MenuActivateRow(*v.RadMenuView, Row, ByKey)
  If SelectElement(*v\Rows(), Row) = 0 : ProcedureReturn : EndIf
  If *v\Rows()\Entry\Disabled : ProcedureReturn : EndIf
  Select *v\Rows()\Kind
    Case #MenuKind_Sub  : MenuOpenSub(*v, Row, ByKey)
    Case #MenuKind_Item : MenuPick(*v, Row)
  EndSelect
EndProcedure

Procedure MenuRedrawAll()
  Protected i
  For i = 0 To MenuDepth - 1
    If MenuLv(i) : RedrawMain(MenuLv(i)) : EndIf
  Next
EndProcedure

Procedure MenuKey(Key)
  Protected *v.RadMenuView = MenuLv(MenuKeyLevel), *pv.RadMenuView
  If *v = 0 : ProcedureReturn : EndIf
  If MenuShowMnemonics = #False
    MenuShowMnemonics = #True
    MenuRedrawAll()
  EndIf
  Select Key
    Case #PB_Shortcut_Down : MenuMoveHot(*v, 1)
    Case #PB_Shortcut_Up   : MenuMoveHot(*v, -1)
    Case #PB_Shortcut_Home : *v\Hot = -1 : MenuMoveHot(*v, 1)
    Case #PB_Shortcut_End  : *v\Hot = -1 : MenuMoveHot(*v, -1)
    Case #PB_Shortcut_PageDown
      MenuScrollTo(*v, *v\ScrollY + *v\WinH * 0.8)
    Case #PB_Shortcut_PageUp
      MenuScrollTo(*v, *v\ScrollY - *v\WinH * 0.8)
    Case #PB_Shortcut_Right
      If *v\Hot >= 0 And SelectElement(*v\Rows(), *v\Hot) And *v\Rows()\Kind = #MenuKind_Sub And *v\Rows()\Entry\Disabled = #False
        MenuOpenSub(*v, *v\Hot, #True)
      ElseIf *MenuBarOpen
        MenuBarStep(1)                     ; menú de la barra: el título siguiente
      EndIf
    Case #PB_Shortcut_Left
      If *v\Level > 0
        *pv = *v\ParentView
        MenuCloseFrom(*v\Level)
        MenuKeyLevel = *v\Level - 1
      ElseIf *MenuBarOpen
        MenuBarStep(-1)                    ; el título anterior
      EndIf
    Case #PB_Shortcut_Escape
      If *v\Level > 0
        MenuCloseFrom(*v\Level)
        MenuKeyLevel = *v\Level - 1
      ElseIf *MenuBarOpen
        MenuBarEscape()                    ; vuelve a la barra (con el título resaltado)
      Else
        MenuCloseAll(#True)
      EndIf
    Case #PB_Shortcut_Return, #PB_Shortcut_Space
      If *v\Hot >= 0 : MenuActivateRow(*v, *v\Hot, #True) : EndIf
  EndSelect
EndProcedure

; Una letra: la marcada con & (si solo hay una, la elige) o la inicial (recorre)
Procedure MenuChar(c)
  Protected *v.RadMenuView = MenuLv(MenuKeyLevel), ch$, n, i, Found = -1, Count, Start, k
  If *v = 0 Or c <= 32 : ProcedureReturn : EndIf
  ch$ = LCase(Chr(c))
  n = ListSize(*v\Rows())
  ; letras marcadas con &
  ForEach *v\Rows()
    If *v\Rows()\Kind <> #MenuKind_Bar And *v\Rows()\Entry\Disabled = #False And *v\Rows()\MnemonicChar$ = ch$
      Count + 1
      If Found = -1 : Found = ListIndex(*v\Rows()) : EndIf
    EndIf
  Next
  If Count = 1
    MenuSetHotKey(*v, Found)
    MenuActivateRow(*v, Found, #True)
    ProcedureReturn
  EndIf
  ; varias con la misma letra o ninguna: recorrer las que la tienen o empiezan por ella
  Start = *v\Hot
  For k = 1 To n
    i = (Start + k + n) % n
    If i < 0 : i + n : EndIf
    SelectElement(*v\Rows(), i)
    If *v\Rows()\Kind <> #MenuKind_Bar And *v\Rows()\Entry\Disabled = #False
      If (Count > 1 And *v\Rows()\MnemonicChar$ = ch$) Or (Count = 0 And LCase(Left(*v\Rows()\Disp$, 1)) = ch$)
        MenuSetHotKey(*v, i)
        ProcedureReturn
      EndIf
    EndIf
  Next
EndProcedure

;--- Ratón ---------------------------------------------------------------------------------------

; Programa una comprobación de la fila bajo el ratón (abrir o cerrar submenús)
Procedure MenuHoverLater(*v.RadMenuView, Ms)
  If MenuHoverWin <> -1 And IsWindow(MenuHoverWin) : RemoveWindowTimer(MenuHoverWin, #RadTimer_MenuHover) : EndIf
  MenuHoverWin = *v\Win : *MenuHoverView = *v
  AddWindowTimer(*v\Win, #RadTimer_MenuHover, Ms)
EndProcedure

Procedure MenuHoverCancel()
  If MenuHoverWin <> -1 And IsWindow(MenuHoverWin) : RemoveWindowTimer(MenuHoverWin, #RadTimer_MenuHover) : EndIf
  MenuHoverWin = -1 : *MenuHoverView = 0
EndProcedure

; El ratón se ha parado: lo que haya bajo él en este nivel manda
Procedure MenuHoverResolve(*v.RadMenuView)
  Protected Row
  If MenuIsOpenView(*v) = #False Or IsWindow(*v\Win) = 0 : ProcedureReturn : EndIf
  If WindowMouseX(*v\Win) < 0 Or WindowMouseY(*v\Win) < 0 : ProcedureReturn : EndIf   ; está en otro nivel
  ; fuera de un evento del canvas: en Windows #PB_Canvas_MouseY es la posición
  ; del último evento, no la actual (el canvas ocupa toda la ventana del nivel)
  Row = MenuRowAt(*v, WindowMouseY(*v\Win))
  If Row >= 0
    MenuSetHot(*v, Row)
    SelectElement(*v\Rows(), Row)
    If *v\Rows()\Kind = #MenuKind_Sub And *v\Rows()\Entry\Disabled = #False
      If Row <> *v\SubRow : MenuOpenSub(*v, Row, #False) : EndIf
    ElseIf *v\SubRow <> -1
      MenuCloseFrom(*v\Level + 1)
    EndIf
  ElseIf Row = -1 And *v\SubRow <> -1
    MenuCloseFrom(*v\Level + 1)
  EndIf
EndProcedure

Procedure MenuTimerHandler()
  Protected *v.RadMenuView
  Select EventTimer()
    Case #RadTimer_MenuHover
      *v = *MenuHoverView
      MenuHoverCancel()
      If *v : MenuHoverResolve(*v) : EndIf
    Case #RadTimer_MenuScroll
      *v = *MenuScrollView
      If MenuIsOpenView(*v) = #False : MenuStopScroll() : ProcedureReturn : EndIf
      If WindowMouseX(*v\Win) < 0 Or MenuRowAt(*v, WindowMouseY(*v\Win)) <> -2 - Bool(MenuScrollDir > 0)
        MenuStopScroll()
      Else
        MenuScrollTo(*v, *v\ScrollY + MenuScrollDir * 6)
      EndIf
  EndSelect
EndProcedure
BindEvent(#PB_Event_Timer, @MenuTimerHandler())

; y: posición en el canvas de la vista (también cuando el ratón lo tiene otro
; canvas: al arrastrar desde un título de la barra)
Procedure MenuViewMouseMoveAt(*v.RadMenuView, y.d)
  Protected sx.d = MenuScreenMouseX(), sy.d = MenuScreenMouseY(), Row, Old, *sv.RadMenuView, *a.RadMenuView, ex.d
  Row = MenuRowAt(*v, y)
  If Row = -2 : MenuStartScroll(*v, -1) : ElseIf Row = -3 : MenuStartScroll(*v, 1) : Else : MenuStopScroll() : EndIf
  If Row < 0 : Row = -1 : EndIf
  MenuKeyLevel = *v\Level
  ; en un submenú: los niveles anteriores resaltan la fila que lo abrió y no
  ; deben cerrarlo por una comprobación pendiente
  If *MenuHoverView And *MenuHoverView\Level < *v\Level : MenuHoverCancel() : EndIf
  *a = *v\ParentView
  While *a
    If *a\Hot <> *a\SubRow : *a\Hot = *a\SubRow : RedrawMain(*a) : EndIf
    *a = *a\ParentView
  Wend
  ; camino hacia el submenú abierto: no cambiar de fila mientras se va hacia él
  If *v\SubRow <> -1 And Row <> *v\SubRow And *v\Level + 1 < MenuDepth
    *sv = MenuLv(*v\Level + 1)
    If *sv
      If *sv\WinX >= *v\WinX + *v\WinW / 2 : ex = *sv\WinX : Else : ex = *sv\WinX + *sv\WinW : EndIf
      If (sx <> MenuMouseX Or sy <> MenuMouseY) And MenuInTriangle(sx, sy, MenuMouseX, MenuMouseY, ex, *sv\WinY - 4, ex, *sv\WinY + *sv\WinH + 4)
        MenuMouseX = sx : MenuMouseY = sy
        MenuHoverLater(*v, 120)          ; si se para aquí, se vuelve a mirar
        ProcedureReturn
      EndIf
    EndIf
  EndIf
  MenuMouseX = sx : MenuMouseY = sy
  Old = *v\Hot
  MenuSetHot(*v, Row)
  ; al cambiar de fila (no en cada movimiento dentro de la misma)
  If Row <> Old Or (*MenuHoverView = 0 And Row <> *v\SubRow)
    If Row >= 0 And Row <> *v\SubRow
      MenuHoverLater(*v, #MenuHoverDelay)  ; abrir su submenú o cerrar el de otra fila
    ElseIf Row = -1 And *v\SubRow <> -1
      MenuHoverLater(*v, #MenuHoverDelay)
    EndIf
  EndIf
EndProcedure

Procedure MenuViewEvent(*v.RadMenuView, Type)
  Protected Row, Delta
  If MenuIsOpenView(*v) = #False : ProcedureReturn : EndIf
  Select Type
    Case #PB_EventType_MouseMove
      MenuViewMouseMoveAt(*v, CanvasMouseY(*v))

    Case #PB_EventType_MouseLeave
      MenuStopScroll()
      If *v\SubRow = -1 : MenuSetHot(*v, -1) : Else : MenuSetHot(*v, *v\SubRow) : EndIf

    Case #PB_EventType_LeftButtonDown, #PB_EventType_RightButtonDown
      MenuPressed = #True
      Row = MenuRowAt(*v, CanvasMouseY(*v))
      If Row = -2 Or Row = -3
        MenuScrollTo(*v, *v\ScrollY + (Row * -2 - 5) * *v\RowH)   ; -2 -> -1 fila, -3 -> +1
      ElseIf Row >= 0 And SelectElement(*v\Rows(), Row) And *v\Rows()\Kind = #MenuKind_Sub
        MenuOpenSub(*v, Row, #False)
      EndIf

    Case #PB_EventType_LeftButtonUp, #PB_EventType_RightButtonUp
      Row = MenuRowAt(*v, CanvasMouseY(*v))
      ; soltar sin haber pulsado dentro del menú solo cuenta si ha pasado un rato
      ; (botón soltado tras abrirlo arrastrando)
      If Row >= 0 And (MenuPressed Or ElapsedMilliseconds() - MenuOpenTime > 300)
        If SelectElement(*v\Rows(), Row) And *v\Rows()\Kind = #MenuKind_Item
          MenuPressed = #False
          MenuPick(*v, Row)
          ProcedureReturn
        EndIf
      EndIf
      MenuPressed = #False

    Case #PB_EventType_MouseWheel
      If *v\Scrollable
        Delta = GetGadgetAttribute(*v\Gadget, #PB_Canvas_WheelDelta)
        MenuScrollTo(*v, *v\ScrollY - Delta * *v\RowH * 2)
      EndIf

    Case #PB_EventType_KeyDown
      MenuKey(GetGadgetAttribute(*v\Gadget, #PB_Canvas_Key))

    Case #PB_EventType_Input
      MenuChar(GetGadgetAttribute(*v\Gadget, #PB_Canvas_Input))
  EndSelect
EndProcedure

;--- Desde el resto de la librería -------------------------------------------------------------

; Abre el primer nivel de un menú (ya cerrado el anterior). ParentIndex: título de
; la barra cuyos elementos se muestran (-1 = menú emergente). x, y, LeftX, UpY:
; ver MenuPlace. Prev: gadget al que devolver el foco al cerrar.
Procedure.i MenuPopupStart(*m.RadMenu, Owner, ParentIndex, x.d, y.d, LeftX.d, UpY.d, Prev)
  Protected *v.RadMenuView
  If Owner = -1 Or IsWindow(Owner) = 0 : ProcedureReturn 0 : EndIf
  MenuOwner         = Owner
  MenuPrevGadget    = Prev
  *MenuOpen         = *m
  MenuOpenTime      = ElapsedMilliseconds()
  MenuPressed       = #False
  MenuKeyLevel      = 0
  MenuShowMnemonics = #False
  MenuMouseX = MenuScreenMouseX() : MenuMouseY = MenuScreenMouseY()
  *v = MenuOpenLevel(*m, ParentIndex, 0, 0, -1, x, y, LeftX, UpY)
  If *v = 0
    *MenuOpen = 0 : MenuOwner = -1 : MenuPrevGadget = -1
    ProcedureReturn 0
  EndIf
  BindEvent(#PB_Event_MoveWindow, @MenuOwnerMoved(), Owner)
  BindEvent(#PB_Event_SizeWindow, @MenuOwnerMoved(), Owner)
  BindEvent(#PB_Event_ActivateWindow, @MenuDeactivated(), Owner)
  HideWindow(*v\Win, #False)
  SetActiveWindow(*v\Win)
  SetActiveGadget(*v\Gadget)
  ProcedureReturn *v
EndProcedure

; Barra: con un menú suyo abierto, otro título se muestra en la misma ventana del
; primer nivel (sin ocultarla: así no pierde el foco del teclado)
Procedure.i MenuPopupSwitch(ParentIndex, x.d, y.d, LeftX.d, UpY.d)
  Protected *m.RadMenu = *MenuOpen, *v.RadMenuView
  If *m = 0 Or MenuDepth = 0 : ProcedureReturn 0 : EndIf
  MenuCloseFrom(1)
  MenuOpenTime = ElapsedMilliseconds()
  MenuKeyLevel = 0
  MenuPressed  = #False
  MenuSwitching = #True
  *v = MenuOpenLevel(*m, ParentIndex, 0, 0, -1, x, y, LeftX, UpY)
  MenuSwitching = #False
  If *v
    MenuRefocusRoot()
  EndIf
  ProcedureReturn *v
EndProcedure

; RadDisplayPopupMenu de un menú propio. x, y: pantalla (#PB_Ignore = ratón).
Procedure MenuPopupShow(*m.RadMenu, WinID, x, y)
  Protected Owner, px.d, py.d, Prev
  Prev = GetActiveGadget()
  MenuCloseAll(#False)
  Owner = MenuWindowFromID(WinID)
  If Owner = -1 : Owner = GetActiveWindow() : EndIf
  If Owner = -1 Or IsWindow(Owner) = 0 : ProcedureReturn : EndIf
  If x = #PB_Ignore Or y = #PB_Ignore
    px = MenuScreenMouseX() : py = MenuScreenMouseY()
  Else
    px = x : py = y
  EndIf
  MenuPopupStart(*m, Owner, -1, px + 1, py + 1, px, py, Prev)
EndProcedure

; Vista abierta bajo un punto de la pantalla (0 = ninguna); *y = y en su canvas
Procedure.i MenuViewAtScreen(sx.d, sy.d, *y.Double)
  Protected i, *v.RadMenuView
  For i = MenuDepth - 1 To 0 Step -1
    *v = MenuLv(i)
    If *v And sx >= *v\WinX And sx < *v\WinX + *v\WinW And sy >= *v\WinY And sy < *v\WinY + *v\WinH
      *y\d = sy - *v\WinY
      ProcedureReturn *v
    EndIf
  Next
  ProcedureReturn 0
EndProcedure

; El menú se va a liberar: cerrar sus ventanas si está abierto
Procedure MenuPopupForget(*m.RadMenu)
  Protected Level, *v.RadMenuView
  If *MenuOpen = *m : MenuCloseAll(#False) : EndIf
  ; las ventanas del montón se quedan (ocultas) con filas que apuntan a las
  ; entradas del menú: fuera, porque se van a quitar o a liberar (un dibujado
  ; pendiente, como el desvanecido del resaltado, las leería ya borradas)
  For Level = 0 To #MenuMaxLevels
    *v = MenuPool(Level)
    If *v And *v\Menu = *m
      ClearList(*v\Rows())
      *v\Hot = -1 : *v\SubRow = -1
    EndIf
  Next
EndProcedure

; Cambios desde el programa (texto, estado, deshabilitado) con el menú abierto
Procedure MenuPopupRefresh(*m.RadMenu)
  If *MenuOpen = *m And MenuDepth > 0 : MenuRedrawAll() : EndIf
EndProcedure

;--- Menú emergente de un gadget (RadSetGadgetPopupMenu) ----------------------------------------

Global NewMap GadgetPopups.i()        ; Str(gadget) -> número de menú

Procedure.i MenuGadgetHasPopup(Gadget)
  ProcedureReturn Bool(FindMapElement(GadgetPopups(), Str(Gadget)) <> 0)
EndProcedure

; Clic derecho, tecla Menú o Mayús+F10 sobre el gadget
Procedure MenuGadgetPopupEvent()
  Protected G = EventGadget(), Menu, Key, Mods, x, y, Show
  If FindMapElement(GadgetPopups(), Str(G)) = 0 Or IsRadPosted() : ProcedureReturn : EndIf
  Menu = GadgetPopups()
  If RadIsMenu(Menu) = 0 Or IsWindow(EventWindow()) = 0 : ProcedureReturn : EndIf
  Select EventType()
    Case #PB_EventType_RightClick
      RadDisplayPopupMenu(Menu, WindowID(EventWindow()))
    Case #PB_EventType_KeyDown
      If GadgetType(G) <> #PB_GadgetType_Canvas : ProcedureReturn : EndIf
      Key  = GetGadgetAttribute(G, #PB_Canvas_Key)
      Mods = GetGadgetAttribute(G, #PB_Canvas_Modifiers)
      If Key = #PB_Shortcut_F10 And (Mods & #PB_Canvas_Shift) : Show = #True : EndIf
      CompilerIf Defined(PB_Shortcut_Apps, #PB_Constant)
        ; en macOS #PB_Shortcut_Apps vale 0, el mismo Key que las teclas muertas y la ñ
        If Key = #PB_Shortcut_Apps And Key <> 0 : Show = #True : EndIf
      CompilerEndIf
      If Show
        ; con el teclado: junto a la esquina del gadget
        x = GadgetX(G, #PB_Gadget_ScreenCoordinate) + 8
        y = GadgetY(G, #PB_Gadget_ScreenCoordinate) + MinI(GadgetHeight(G), 24)
        RadDisplayPopupMenu(Menu, WindowID(EventWindow()), x, y)
      EndIf
  EndSelect
EndProcedure

; Menú que se abre solo con el clic derecho (o la tecla Menú / Mayús+F10 en un
; gadget Radget) sobre el gadget. Vale para gadgets Radget y nativos, y para menús
; Radget y nativos. Menu = #PB_Default (o -1) lo quita. En los campos de texto
; sustituye al menú de edición.
Procedure RadSetGadgetPopupMenu(Gadget, Menu)
  If Menu = #PB_Default
    If FindMapElement(GadgetPopups(), Str(Gadget))
      DeleteMapElement(GadgetPopups())
      If IsGadget(Gadget) : UnbindGadgetEvent(Gadget, @MenuGadgetPopupEvent()) : EndIf
    EndIf
    ProcedureReturn
  EndIf
  If IsGadget(Gadget) = 0 : ProcedureReturn : EndIf
  If FindMapElement(GadgetPopups(), Str(Gadget)) = 0
    BindGadgetEvent(Gadget, @MenuGadgetPopupEvent())
  EndIf
  GadgetPopups(Str(Gadget)) = Menu
EndProcedure

Procedure.i RadGetGadgetPopupMenu(Gadget)
  If FindMapElement(GadgetPopups(), Str(Gadget)) : ProcedureReturn GadgetPopups() : EndIf
  ProcedureReturn #PB_Default
EndProcedure
