;==============================================================================
; Radget - Menús (fase 9): modelo y API
;------------------------------------------------------------------------------
; Mismas funciones que la librería Menu de PureBasic, con el prefijo Rad y los
; mismos parámetros, IDs y eventos (#PB_Event_Menu + EventMenu()):
;   RadCreateMenu / RadCreateImageMenu / RadCreatePopupMenu / RadCreatePopupImageMenu
;   RadMenuTitle, RadMenuItem, RadMenuBar, RadOpenSubMenu, RadCloseSubMenu
;   RadSet/GetMenuItemState, RadSet/GetMenuItemText, RadSet/GetMenuTitleText,
;   RadDisableMenuItem, RadHideMenu, RadFreeMenu, RadIsMenu, RadMenuID,
;   RadMenuHeight, RadDisplayPopupMenu, RadBindMenuEvent, RadUnbindMenuEvent
; Con RadgetMacros.pbi y #RadgetMenus = #True, también con los nombres nativos.
;
; Cada menú guarda su propio modelo (lista plana en orden, con el nivel de cada
; entrada, como el Tree). Mientras Radget no dibuje un tipo de menú, el modelo
; se refleja en un menú nativo con el mismo número (Native = #True): así el
; programa funciona ya igual que con los menús nativos.
;   - Subfase 9.1: todos los menús eran nativos. Desde la 9.2 los emergentes los
;     dibuja Radget (menus/MenuPopup.pbi) y desde la 9.4 también la barra
;     (menus/MenuBar.pbi): barra arriba + contenedor abierto debajo.
;   - En macOS la barra sigue siendo nativa por defecto (#RadMenu_Radget la
;     fuerza propia); #RadMenu_Native fuerza un menú nativo en cualquier caso.
;
; Imágenes: número de imagen o ImageID (como en el resto de Radget). 0 = sin
; imagen, como en el nativo: la imagen número 0 se pasa con ImageID(0).
;
; Mejoras (opcionales):
;   RadSetMenuItemGroup(#Menu, ID, Grupo): opciones excluyentes. Al elegir una
;     (ratón, teclado o atajo) se marca y se desmarcan las demás del grupo; con
;     RadSetMenuItemState(..., 1) también.
;   RadSetMenuItemShortcut(#Menu, ID, Atajo [, Ventana]): escribe el texto del
;     atajo (tras #TAB$) y hace el AddKeyboardShortcut en la ventana del menú
;     (en un menú emergente, en la ventana indicada). 0 quita el atajo.
;   RadMenuShortcutText(Atajo), RadSetMenuKeyNames(Ctrl$, Mayús$, Alt$, Cmd$),
;   RadSetMenuKeyName(Tecla, Nombre$) (Intro, Supr, Inicio... por defecto en español)
;   Cambiar un menú ya creado (archivos recientes, listas que cambian):
;     RadOpenSubMenu(Texto$, Imagen, IDSubmenú): el tercer parámetro (opcional)
;       da un número al submenú para poder cambiarlo después (no manda eventos;
;       usar un número que no tenga ningún elemento).
;     RadClearSubMenu(#Menu, IDSubmenú): vacía el submenú.
;     RadEditSubMenu(#Menu, IDSubmenú) ... RadCloseSubMenu(): las RadMenuItem,
;       RadMenuBar y RadOpenSubMenu de en medio se añaden al final del submenú.
;     RadRemoveMenuItem(#Menu, ID): quita un elemento.
;     RadDisableMenuItem(#Menu, IDSubmenú, #True) deshabilita el submenú entero
;       (un submenú vacío no se abre). En un menú nativo (barra de macOS) los
;       cambios rehacen el menú nativo a partir del modelo.
;==============================================================================

; Qué dibuja ya Radget (las subfases las irán activando)
#RadMenuPopupReady = #True      ; 9.2: menús emergentes propios (menus/MenuPopup.pbi)
#RadMenuBarReady   = #True      ; 9.4: barra de menú propia (menus/MenuBar.pbi)

Enumeration MenuKind
  #MenuKind_Title               ; título de la barra (MenuTitle)
  #MenuKind_Item                ; elemento (MenuItem)
  #MenuKind_Bar                 ; separador (MenuBar)
  #MenuKind_Sub                 ; submenú (OpenSubMenu): sus entradas van detrás con un nivel más
EndEnumeration

Structure RadMenuEntry
  Kind.i                        ; #MenuKind_*
  ID.i                          ; elemento: su número (-1 en los demás)
  Level.i                       ; 0 = títulos (o primer nivel de un emergente)
  Text$                         ; texto sin el atajo
  Key$                          ; texto del atajo (lo que va tras #TAB$)
  Image.i                       ; número de imagen (-1 = ninguna o desconocida)
  ImageID.i                     ; ImageID (0 = sin imagen)
  State.i                       ; marcado
  Disabled.i
  Group.i                       ; grupo de opciones excluyentes (0 = ninguno)
  Shortcut.i                    ; atajo puesto con RadSetMenuItemShortcut (0 = ninguno)
  ShortcutWindow.i              ; ventana donde se puso (-1 = solo el texto)
  Icon.RadIcon                  ; icono para dibujarlo (teñido con #RadIcon_Tint)
  IconColor.i                   ; color propio del icono teñido (si IconColorSet)
  IconColorSet.i
EndStructure

Structure RadMenuBind
  ID.i
  *Proc
EndStructure

Structure RadMenu
  Menu.i                        ; número del menú
  Native.i                      ; #True: lo muestra un menú nativo con el mismo número
  Popup.i                       ; menú emergente (no tiene ventana)
  ImageMenu.i                   ; creado con Create(Popup)ImageMenu
  Flags.i
  WinID.i                       ; barra: ventana a la que pertenece
  Window.i                      ; su número (-1 = aún no se conoce)
  Hidden.i
  Level.i                       ; nivel de las entradas que se van añadiendo
  BaseLevel.i                   ; 1 si tiene títulos, 0 si no
  List Entries.RadMenuEntry()
  List Binds.RadMenuBind()      ; RadBindMenuEvent (para cuando el menú sea propio)
  *BarView                      ; barra propia (*RadMenuBarView; 0 = ninguna)
  BarGadget.i                   ; su canvas (-1 = ninguno)
  Client.i                      ; contenedor bajo la barra (-1 = ninguno)
  Theme$                        ; tema propio ("" = global) y estilos
  Style$
  NativeNo.i                    ; número del menú nativo (= Menu salvo al rehacerlo con #PB_Any)
  NativeAny.i                   ; el nativo se creó con #PB_Any
  Editing.i                     ; RadEditSubMenu en curso
  *EditAfter                    ; entrada tras la que se añade la siguiente
  EditLevel.i                   ; nivel de las entradas del submenú que se edita
  EditSavedLevel.i
  *EditSavedBuild
EndStructure

Global NewMap Menus.i()         ; Str(número de menú) -> *RadMenu
Global *BuildMenu.RadMenu       ; menú al que se añaden las entradas (el último creado)
Global MenuGroups.i             ; elementos con grupo (0 = no mirar los eventos)

; Menús emergentes propios (menus/MenuPopup.pbi)
Declare MenuPopupShow(*m.RadMenu, WinID, x, y)
Declare MenuPopupForget(*m.RadMenu)
Declare MenuPopupRefresh(*m.RadMenu)
; Barra de menú propia (menus/MenuBar.pbi)
Declare.i MenuBarCreate(*m.RadMenu)
Declare MenuBarChanged(*m.RadMenu)
Declare MenuBarHide(*m.RadMenu, State)
Declare MenuBarFree(*m.RadMenu)
Declare.i MenuBarHeightNow()
Declare MenuBarStyleChanged(*m.RadMenu)

;--- Ventanas e imágenes --------------------------------------------------------------

; Número de ventana de un WinID: primero las ventanas que Radget conoce, después
; los números estáticos y la ventana activa (-1 si no se encuentra)
Procedure.i MenuWindowFromID(ID)
  Protected w, Found = -1
  If ID = 0 : ProcedureReturn -1 : EndIf
  PushMapPosition(KnownLists())
  ForEach KnownLists()
    w = KnownLists()
    If IsWindow(w) And WindowID(w) = ID : Found = w : Break : EndIf
  Next
  PopMapPosition(KnownLists())
  If Found <> -1 : ProcedureReturn Found : EndIf
  PushMapPosition(ThemedWindows())
  ForEach ThemedWindows()
    w = Val(MapKey(ThemedWindows()))
    If IsWindow(w) And WindowID(w) = ID : Found = w : Break : EndIf
  Next
  PopMapPosition(ThemedWindows())
  If Found <> -1 : ProcedureReturn Found : EndIf
  For w = 0 To 1023
    If IsWindow(w) And WindowID(w) = ID : ProcedureReturn w : EndIf
  Next
  w = GetActiveWindow()
  If w <> -1 And IsWindow(w) And WindowID(w) = ID : ProcedureReturn w : EndIf
  ProcedureReturn -1
EndProcedure

; Ventana de una barra de menú (se vuelve a buscar si aún no se conocía)
Procedure.i MenuWindow(*m.RadMenu)
  If *m\Popup : ProcedureReturn -1 : EndIf
  If *m\Window = -1 Or IsWindow(*m\Window) = 0
    *m\Window = MenuWindowFromID(*m\WinID)
  EndIf
  ProcedureReturn *m\Window
EndProcedure

; ImageID de un número de imagen o ImageID (0 = sin imagen)
Procedure.i MenuImageID(Image)
  If Image = 0 Or Image = #PB_Default : ProcedureReturn 0 : EndIf
  If IsImage(Image) : ProcedureReturn ImageID(Image) : EndIf
  ProcedureReturn Image
EndProcedure

Procedure MenuSetImage(*e.RadMenuEntry, Image)
  *e\Image = -1 : *e\ImageID = 0
  If Image = 0 Or Image = #PB_Default : ProcedureReturn : EndIf
  If IsImage(Image)
    *e\Image = Image : *e\ImageID = ImageID(Image)
  Else
    *e\ImageID = Image
    *e\Image = ImageNumberFromID(Image)       ; -1 si es de una imagen #PB_Any
  EndIf
EndProcedure

;--- Textos ------------------------------------------------------------------------------

; "Guardar" + #TAB$ + "Ctrl+S" -> Text$ = "Guardar", Key$ = "Ctrl+S"
Procedure MenuSetText(*e.RadMenuEntry, Text$)
  Protected p = FindString(Text$, #TAB$)
  If p
    *e\Text$ = Left(Text$, p - 1)
    *e\Key$  = Mid(Text$, p + 1)
  Else
    *e\Text$ = Text$
    *e\Key$  = ""
  EndIf
EndProcedure

Procedure.s MenuFullText(*e.RadMenuEntry)
  If *e\Key$ <> "" : ProcedureReturn *e\Text$ + #TAB$ + *e\Key$ : EndIf
  ProcedureReturn *e\Text$
EndProcedure

; Nombres de las teclas para el texto de los atajos
Global NewMap MenuKeyNames.s()
CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
  Global MenuKeyCtrl$ = "⌃", MenuKeyShift$ = "⇧", MenuKeyAlt$ = "⌥", MenuKeyCmd$ = "⌘", MenuKeyJoin$ = ""
CompilerElse
  Global MenuKeyCtrl$ = "Ctrl", MenuKeyShift$ = "Mayús", MenuKeyAlt$ = "Alt", MenuKeyCmd$ = "Cmd", MenuKeyJoin$ = "+"
CompilerEndIf

; Solo las teclas cuya constante existe en esta plataforma
Macro MenuKeyName(Name, Value, Text)
  CompilerIf Defined(Name, #PB_Constant)
    MenuKeyNames(Str(Value)) = Text
  CompilerEndIf
EndMacro

Procedure MenuInitKeyNames()
  If MapSize(MenuKeyNames()) : ProcedureReturn : EndIf
  MenuKeyName(PB_Shortcut_A, #PB_Shortcut_A, "A")
  MenuKeyName(PB_Shortcut_B, #PB_Shortcut_B, "B")
  MenuKeyName(PB_Shortcut_C, #PB_Shortcut_C, "C")
  MenuKeyName(PB_Shortcut_D, #PB_Shortcut_D, "D")
  MenuKeyName(PB_Shortcut_E, #PB_Shortcut_E, "E")
  MenuKeyName(PB_Shortcut_F, #PB_Shortcut_F, "F")
  MenuKeyName(PB_Shortcut_G, #PB_Shortcut_G, "G")
  MenuKeyName(PB_Shortcut_H, #PB_Shortcut_H, "H")
  MenuKeyName(PB_Shortcut_I, #PB_Shortcut_I, "I")
  MenuKeyName(PB_Shortcut_J, #PB_Shortcut_J, "J")
  MenuKeyName(PB_Shortcut_K, #PB_Shortcut_K, "K")
  MenuKeyName(PB_Shortcut_L, #PB_Shortcut_L, "L")
  MenuKeyName(PB_Shortcut_M, #PB_Shortcut_M, "M")
  MenuKeyName(PB_Shortcut_N, #PB_Shortcut_N, "N")
  MenuKeyName(PB_Shortcut_O, #PB_Shortcut_O, "O")
  MenuKeyName(PB_Shortcut_P, #PB_Shortcut_P, "P")
  MenuKeyName(PB_Shortcut_Q, #PB_Shortcut_Q, "Q")
  MenuKeyName(PB_Shortcut_R, #PB_Shortcut_R, "R")
  MenuKeyName(PB_Shortcut_S, #PB_Shortcut_S, "S")
  MenuKeyName(PB_Shortcut_T, #PB_Shortcut_T, "T")
  MenuKeyName(PB_Shortcut_U, #PB_Shortcut_U, "U")
  MenuKeyName(PB_Shortcut_V, #PB_Shortcut_V, "V")
  MenuKeyName(PB_Shortcut_W, #PB_Shortcut_W, "W")
  MenuKeyName(PB_Shortcut_X, #PB_Shortcut_X, "X")
  MenuKeyName(PB_Shortcut_Y, #PB_Shortcut_Y, "Y")
  MenuKeyName(PB_Shortcut_Z, #PB_Shortcut_Z, "Z")
  MenuKeyName(PB_Shortcut_0, #PB_Shortcut_0, "0")
  MenuKeyName(PB_Shortcut_1, #PB_Shortcut_1, "1")
  MenuKeyName(PB_Shortcut_2, #PB_Shortcut_2, "2")
  MenuKeyName(PB_Shortcut_3, #PB_Shortcut_3, "3")
  MenuKeyName(PB_Shortcut_4, #PB_Shortcut_4, "4")
  MenuKeyName(PB_Shortcut_5, #PB_Shortcut_5, "5")
  MenuKeyName(PB_Shortcut_6, #PB_Shortcut_6, "6")
  MenuKeyName(PB_Shortcut_7, #PB_Shortcut_7, "7")
  MenuKeyName(PB_Shortcut_8, #PB_Shortcut_8, "8")
  MenuKeyName(PB_Shortcut_9, #PB_Shortcut_9, "9")
  MenuKeyName(PB_Shortcut_F1, #PB_Shortcut_F1, "F1")
  MenuKeyName(PB_Shortcut_F2, #PB_Shortcut_F2, "F2")
  MenuKeyName(PB_Shortcut_F3, #PB_Shortcut_F3, "F3")
  MenuKeyName(PB_Shortcut_F4, #PB_Shortcut_F4, "F4")
  MenuKeyName(PB_Shortcut_F5, #PB_Shortcut_F5, "F5")
  MenuKeyName(PB_Shortcut_F6, #PB_Shortcut_F6, "F6")
  MenuKeyName(PB_Shortcut_F7, #PB_Shortcut_F7, "F7")
  MenuKeyName(PB_Shortcut_F8, #PB_Shortcut_F8, "F8")
  MenuKeyName(PB_Shortcut_F9, #PB_Shortcut_F9, "F9")
  MenuKeyName(PB_Shortcut_F10, #PB_Shortcut_F10, "F10")
  MenuKeyName(PB_Shortcut_F11, #PB_Shortcut_F11, "F11")
  MenuKeyName(PB_Shortcut_F12, #PB_Shortcut_F12, "F12")
  MenuKeyName(PB_Shortcut_Return, #PB_Shortcut_Return, "Intro")
  MenuKeyName(PB_Shortcut_Escape, #PB_Shortcut_Escape, "Esc")
  MenuKeyName(PB_Shortcut_Space, #PB_Shortcut_Space, "Espacio")
  MenuKeyName(PB_Shortcut_Tab, #PB_Shortcut_Tab, "Tab")
  MenuKeyName(PB_Shortcut_Back, #PB_Shortcut_Back, "Retroceso")
  MenuKeyName(PB_Shortcut_Delete, #PB_Shortcut_Delete, "Supr")
  MenuKeyName(PB_Shortcut_Insert, #PB_Shortcut_Insert, "Insert")
  MenuKeyName(PB_Shortcut_Home, #PB_Shortcut_Home, "Inicio")
  MenuKeyName(PB_Shortcut_End, #PB_Shortcut_End, "Fin")
  MenuKeyName(PB_Shortcut_PageUp, #PB_Shortcut_PageUp, "RePág")
  MenuKeyName(PB_Shortcut_PageDown, #PB_Shortcut_PageDown, "AvPág")
  MenuKeyName(PB_Shortcut_Left, #PB_Shortcut_Left, "Izquierda")
  MenuKeyName(PB_Shortcut_Right, #PB_Shortcut_Right, "Derecha")
  MenuKeyName(PB_Shortcut_Up, #PB_Shortcut_Up, "Arriba")
  MenuKeyName(PB_Shortcut_Down, #PB_Shortcut_Down, "Abajo")
  MenuKeyName(PB_Shortcut_Add, #PB_Shortcut_Add, "+")
  MenuKeyName(PB_Shortcut_Subtract, #PB_Shortcut_Subtract, "-")
  MenuKeyName(PB_Shortcut_Multiply, #PB_Shortcut_Multiply, "*")
  MenuKeyName(PB_Shortcut_Divide, #PB_Shortcut_Divide, "/")
EndProcedure

;--- Registro ----------------------------------------------------------------------------

Procedure MenuCountGroups()
  Protected *m.RadMenu
  MenuGroups = 0
  PushMapPosition(Menus())
  ForEach Menus()
    *m = Menus()
    ForEach *m\Entries()
      If *m\Entries()\Group : MenuGroups + 1 : EndIf
    Next
  Next
  PopMapPosition(Menus())
EndProcedure

; Quita el menú del registro (no libera el nativo: ver RadFreeMenu)
Procedure MenuRelease(*m.RadMenu)
  Protected HadGroups
  If *m = 0 : ProcedureReturn : EndIf
  MenuPopupForget(*m)                       ; cerrar sus ventanas si está abierto
  MenuBarFree(*m)                           ; su barra propia (el contenedor se queda)
  ForEach *m\Entries()
    If *m\Entries()\Icon\TintImg And IsImage(*m\Entries()\Icon\TintImg) : FreeImage(*m\Entries()\Icon\TintImg) : EndIf
    If *m\Entries()\Group : HadGroups = #True : EndIf
    If *m\Entries()\Shortcut And *m\Entries()\ShortcutWindow <> -1 And IsWindow(*m\Entries()\ShortcutWindow)
      RemoveKeyboardShortcut(*m\Entries()\ShortcutWindow, *m\Entries()\Shortcut)
    EndIf
  Next
  If FindMapElement(Menus(), Str(*m\Menu)) And Menus() = *m
    DeleteMapElement(Menus())
  EndIf
  If *BuildMenu = *m : *BuildMenu = 0 : EndIf
  FreeStructure(*m)
  If HadGroups : MenuCountGroups() : EndIf
EndProcedure

; *RadMenu de un número de menú (0 = no es un menú Radget)
Procedure.i MenuGet(Menu)
  Protected *m.RadMenu
  If FindMapElement(Menus(), Str(Menu)) = 0 : ProcedureReturn 0 : EndIf
  *m = Menus()
  ; barra de una ventana ya cerrada: el menú nativo se ha ido con ella
  If *m\Popup = #False And *m\Window <> -1 And IsWindow(*m\Window) = 0
    MenuRelease(*m)
    ProcedureReturn 0
  EndIf
  ProcedureReturn *m
EndProcedure

; ¿Se muestra este menú con un menú nativo?
Procedure.i MenuUsesNative(Popup, Flags)
  If Flags & #RadMenu_Native : ProcedureReturn #True : EndIf
  If Popup
    ProcedureReturn Bool(#RadMenuPopupReady = #False)
  EndIf
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    If Flags & #RadMenu_Radget = 0 : ProcedureReturn #True : EndIf
  CompilerEndIf
  ProcedureReturn Bool(#RadMenuBarReady = #False)
EndProcedure

Procedure.i MenuCreate(Menu, WinID, Popup, ImageMenu, Flags)
  Protected *m.RadMenu, *old.RadMenu, Native = MenuUsesNative(Popup, Flags), Result, Number
  Protected NativeFlags = Flags & ~(#RadMenu_Native | #RadMenu_Radget | #RadMenu_TintIcons | #RadMenu_NoClient)

  ; barra propia: hace falta conocer el número de la ventana; si no, la nativa
  If Popup = #False And Native = #False And MenuWindowFromID(WinID) = -1 : Native = #True : EndIf

  ; como en el nativo, crear con un número ya usado sustituye al anterior
  If Menu <> #PB_Any
    *old = MenuGet(Menu)
    If *old : MenuRelease(*old) : EndIf
  EndIf
  *m = AllocateStructure(RadMenu)
  If *m = 0 : ProcedureReturn 0 : EndIf

  If Native
    If Popup
      If ImageMenu
        Result = CreatePopupImageMenu(Menu, NativeFlags)
      Else
        Result = CreatePopupMenu(Menu)
      EndIf
    Else
      If ImageMenu
        Result = CreateImageMenu(Menu, WinID, NativeFlags)
      Else
        Result = CreateMenu(Menu, WinID)
      EndIf
    EndIf
    If Result = 0 : FreeStructure(*m) : ProcedureReturn 0 : EndIf
    If Menu = #PB_Any : Number = Result : Else : Number = Menu : EndIf
  Else
    Result = *m
    If Menu = #PB_Any : Number = *m : Else : Number = Menu : EndIf
  EndIf

  ; un número #PB_Any reutilizado por el sistema: fuera el registro viejo
  If FindMapElement(Menus(), Str(Number)) And Menus() <> *m
    MenuRelease(Menus())
  EndIf

  *m\Menu      = Number
  *m\NativeNo  = Number
  *m\NativeAny = Bool(Menu = #PB_Any)
  *m\Native    = Native
  *m\Popup     = Popup
  *m\ImageMenu = ImageMenu
  *m\Flags     = Flags
  *m\Window    = -1
  *m\BarGadget = -1
  *m\Client    = -1
  If Popup = #False
    *m\WinID = WinID
    *m\Window   = MenuWindowFromID(WinID)
  EndIf
  Menus(Str(Number)) = *m
  *BuildMenu = *m
  If Popup = #False And Native = #False
    MenuBarCreate(*m)                       ; barra arriba y contenedor abierto debajo
  EndIf
  ProcedureReturn Result
EndProcedure

; Añade una entrada al final del menú que se está construyendo
Procedure.i MenuAddEntry(*m.RadMenu, Kind, ID, Text$, Image)
  If *m\Editing And *m\EditAfter
    ChangeCurrentElement(*m\Entries(), *m\EditAfter)   ; RadEditSubMenu: tras la última del submenú
  Else
    LastElement(*m\Entries())
  EndIf
  AddElement(*m\Entries())
  If *m\Editing : *m\EditAfter = @*m\Entries() : EndIf
  *m\Entries()\Kind  = Kind
  *m\Entries()\ID    = ID
  *m\Entries()\Level = *m\Level
  *m\Entries()\Image = -1
  *m\Entries()\ShortcutWindow = -1
  If Kind = #MenuKind_Item
    MenuSetText(@*m\Entries(), Text$)
  Else
    *m\Entries()\Text$ = Text$
  EndIf
  MenuSetImage(@*m\Entries(), Image)
  If *m\Entries()\ImageID
    IconSet(@*m\Entries()\Icon, Image, #RadIcon_Tint * Bool(*m\Flags & #RadMenu_TintIcons), 0)
  EndIf
  ProcedureReturn @*m\Entries()
EndProcedure

; Primera entrada de elemento con ese ID (0 si no hay)
Procedure.i MenuFindItem(*m.RadMenu, ID)
  ForEach *m\Entries()
    If *m\Entries()\Kind = #MenuKind_Item And *m\Entries()\ID = ID
      ProcedureReturn @*m\Entries()
    EndIf
  Next
  ProcedureReturn 0
EndProcedure

; Título número Index (0 si no hay)
Procedure.i MenuFindTitle(*m.RadMenu, Index)
  Protected n
  ForEach *m\Entries()
    If *m\Entries()\Kind = #MenuKind_Title
      If n = Index : ProcedureReturn @*m\Entries() : EndIf
      n + 1
    EndIf
  Next
  ProcedureReturn 0
EndProcedure

; Marca o desmarca un elemento (todas las entradas con ese ID). Si se marca uno
; con grupo, se desmarcan los demás de su grupo.
Procedure MenuSetState(*m.RadMenu, ID, State)
  Protected Group
  ForEach *m\Entries()
    If *m\Entries()\Kind = #MenuKind_Item And *m\Entries()\ID = ID
      *m\Entries()\State = State
      If State And *m\Entries()\Group : Group = *m\Entries()\Group : EndIf
    EndIf
  Next
  If *m\Native : SetMenuItemState(*m\NativeNo, ID, State) : EndIf
  If Group
    ForEach *m\Entries()
      If *m\Entries()\Kind = #MenuKind_Item And *m\Entries()\Group = Group And *m\Entries()\ID <> ID
        If *m\Entries()\State
          *m\Entries()\State = 0
          If *m\Native : SetMenuItemState(*m\NativeNo, *m\Entries()\ID, 0) : EndIf
        EndIf
      EndIf
    Next
  EndIf
EndProcedure

;--- Creación ----------------------------------------------------------------------------

; Cambia el menú que se está construyendo (devuelve el anterior). Lo usa el menú
; contextual de los campos de texto para no tocar el del programa.
Procedure.i MenuSetBuilding(*m)
  Protected *Old = *BuildMenu
  *BuildMenu = *m
  ProcedureReturn *Old
EndProcedure

Procedure.i RadCreateMenu(Menu, WinID, Flags = 0)
  ProcedureReturn MenuCreate(Menu, WinID, #False, #False, Flags)
EndProcedure

Procedure.i RadCreateImageMenu(Menu, WinID, Flags = 0)
  ProcedureReturn MenuCreate(Menu, WinID, #False, #True, Flags)
EndProcedure

Procedure.i RadCreatePopupMenu(Menu, Flags = 0)
  ProcedureReturn MenuCreate(Menu, 0, #True, #False, Flags)
EndProcedure

Procedure.i RadCreatePopupImageMenu(Menu, Flags = 0)
  ProcedureReturn MenuCreate(Menu, 0, #True, #True, Flags)
EndProcedure

; Las funciones de construcción trabajan sobre el último menú creado con Rad*. Si
; no hay ninguno, llaman a la nativa (menú nativo creado por el programa).

Procedure.i RadMenuTitle(Title$)
  Protected *m.RadMenu = *BuildMenu
  If *m = 0 : ProcedureReturn MenuTitle(Title$) : EndIf
  *m\Level = 0
  MenuAddEntry(*m, #MenuKind_Title, -1, Title$, 0)
  *m\Level = 1 : *m\BaseLevel = 1
  MenuBarChanged(*m)
  If *m\Native : ProcedureReturn MenuTitle(Title$) : EndIf
  ProcedureReturn #True
EndProcedure

; macOS: la barra nativa toma el texto tras #TAB$ como atajo de verdad
; (PureBasic lo convierte en el equivalente de teclado del elemento) y solo lo
; entiende escrito como "Shift+Cmd+S". Con los símbolos (⇧⌘S) o con nombres
; traducidos enseña solo el primer carácter. Devuelve "" si la tecla no se
; puede escribir así (entonces el atajo va con AddKeyboardShortcut y no se ve).
CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
Procedure.s MenuMacKey(Shortcut)
  Protected Key, Name$, Text$
  If Shortcut = 0 : ProcedureReturn "" : EndIf
  Key = Shortcut & ~(#PB_Shortcut_Shift | #PB_Shortcut_Control | #PB_Shortcut_Alt | #PB_Shortcut_Command)
  MenuInitKeyNames()
  If FindMapElement(MenuKeyNames(), Str(Key)) : Name$ = MenuKeyNames() : EndIf
  If Len(Name$) = 1
    If Asc(Name$) < 33 Or Asc(Name$) > 126 Or Name$ = "+" : ProcedureReturn "" : EndIf
  ElseIf Left(Name$, 1) <> "F" Or Val(Mid(Name$, 2)) < 1 Or Str(Val(Mid(Name$, 2))) <> Mid(Name$, 2)
    ProcedureReturn ""            ; solo letras, números, signos y F1, F2...
  EndIf
  If Shortcut & #PB_Shortcut_Control : Text$ + "Ctrl+" : EndIf
  If Shortcut & #PB_Shortcut_Alt     : Text$ + "Alt+" : EndIf
  If Shortcut & #PB_Shortcut_Shift   : Text$ + "Shift+" : EndIf
  If Shortcut & #PB_Shortcut_Command : Text$ + "Cmd+" : EndIf
  ProcedureReturn Text$ + Name$
EndProcedure
CompilerEndIf

; ¿El atajo lo atiende el propio menú nativo? (macOS, si se puede escribir)
Procedure.i MenuNativeKey(*m.RadMenu, Shortcut)
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    If *m\Native And *m\Popup = #False And MenuMacKey(Shortcut) <> "" : ProcedureReturn #True : EndIf
  CompilerEndIf
  ProcedureReturn #False
EndProcedure

; Texto de un elemento para el menú nativo. En macOS solo lleva atajo si es uno
; puesto con RadSetMenuItemShortcut (un atajo escrito en el texto sería también
; de verdad y les quitaría las teclas a los campos de texto).
Procedure.s MenuNativeText(*m.RadMenu, *e.RadMenuEntry)
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    Protected k$
    If *m\Popup = #False
      If *e\Shortcut : k$ = MenuMacKey(*e\Shortcut) : EndIf
      If k$ <> "" : ProcedureReturn *e\Text$ + #TAB$ + k$ : EndIf
      ProcedureReturn *e\Text$
    EndIf
  CompilerEndIf
  ProcedureReturn MenuFullText(*e)
EndProcedure

Procedure.i RadMenuItem(MenuItemID, Text$, Image = 0)
  Protected *m.RadMenu = *BuildMenu, *e.RadMenuEntry
  If *m = 0 : ProcedureReturn MenuItem(MenuItemID, Text$, MenuImageID(Image)) : EndIf
  *e = MenuAddEntry(*m, #MenuKind_Item, MenuItemID, Text$, Image)
  If *m\Native And *m\Editing = #False : ProcedureReturn MenuItem(MenuItemID, MenuNativeText(*m, *e), *e\ImageID) : EndIf
  ProcedureReturn #True
EndProcedure

Procedure.i RadMenuBar()
  Protected *m.RadMenu = *BuildMenu
  If *m = 0 : ProcedureReturn MenuBar() : EndIf
  MenuAddEntry(*m, #MenuKind_Bar, -1, "", 0)
  If *m\Native And *m\Editing = #False : ProcedureReturn MenuBar() : EndIf
  ProcedureReturn #True
EndProcedure

; SubMenuID (mejora, opcional): número del submenú para RadClearSubMenu,
; RadEditSubMenu y RadDisableMenuItem (-1 = sin número)
Procedure.i RadOpenSubMenu(Text$, Image = 0, SubMenuID = -1)
  Protected *m.RadMenu = *BuildMenu, *e.RadMenuEntry
  If *m = 0 : ProcedureReturn OpenSubMenu(Text$, MenuImageID(Image)) : EndIf
  *e = MenuAddEntry(*m, #MenuKind_Sub, SubMenuID, Text$, Image)
  *m\Level + 1
  If *m\Native And *m\Editing = #False : ProcedureReturn OpenSubMenu(Text$, *e\ImageID) : EndIf
  ProcedureReturn #True
EndProcedure

Declare MenuEditEnd(*m.RadMenu)

Procedure RadCloseSubMenu()
  Protected *m.RadMenu = *BuildMenu
  If *m = 0 : CloseSubMenu() : ProcedureReturn : EndIf
  If *m\Editing
    ; fin de RadEditSubMenu al cerrar el submenú que se editaba
    If *m\Level <= *m\EditLevel : MenuEditEnd(*m) : ProcedureReturn : EndIf
    *m\Level - 1
    ProcedureReturn
  EndIf
  If *m\Level > *m\BaseLevel : *m\Level - 1 : EndIf
  If *m\Native : CloseSubMenu() : EndIf
EndProcedure

;--- Consulta y cambio -------------------------------------------------------------------
; Con un número de menú que no es de Radget llaman a la función nativa.

Procedure RadSetMenuItemState(Menu, ItemID, State)
  Protected *m.RadMenu = MenuGet(Menu)
  If *m = 0 : SetMenuItemState(Menu, ItemID, State) : ProcedureReturn : EndIf
  MenuSetState(*m, ItemID, State)
  MenuPopupRefresh(*m)
EndProcedure

Procedure.i RadGetMenuItemState(Menu, ItemID)
  Protected *m.RadMenu = MenuGet(Menu), *e.RadMenuEntry, State
  If *m = 0 : ProcedureReturn GetMenuItemState(Menu, ItemID) : EndIf
  *e = MenuFindItem(*m, ItemID)
  If *e = 0 : ProcedureReturn 0 : EndIf
  If *m\Native
    ; el sistema puede cambiar la marca al elegirlo (GTK): manda el nativo
    State = GetMenuItemState(*m\NativeNo, ItemID)
    *e\State = State
  EndIf
  ProcedureReturn *e\State
EndProcedure

Procedure RadSetMenuItemText(Menu, ItemID, Text$)
  Protected *m.RadMenu = MenuGet(Menu)
  If *m = 0 : SetMenuItemText(Menu, ItemID, Text$) : ProcedureReturn : EndIf
  ForEach *m\Entries()
    If *m\Entries()\Kind = #MenuKind_Item And *m\Entries()\ID = ItemID
      MenuSetText(@*m\Entries(), Text$)
      If *m\Native : SetMenuItemText(*m\NativeNo, ItemID, MenuNativeText(*m, @*m\Entries())) : EndIf
    EndIf
  Next
  MenuPopupRefresh(*m)
EndProcedure

Procedure.s RadGetMenuItemText(Menu, ItemID)
  Protected *m.RadMenu = MenuGet(Menu), *e.RadMenuEntry
  If *m = 0 : ProcedureReturn GetMenuItemText(Menu, ItemID) : EndIf
  *e = MenuFindItem(*m, ItemID)
  If *e = 0 : ProcedureReturn "" : EndIf
  ProcedureReturn MenuFullText(*e)
EndProcedure

Procedure RadSetMenuTitleText(Menu, Index, Text$)
  Protected *m.RadMenu = MenuGet(Menu), *e.RadMenuEntry
  If *m = 0 : SetMenuTitleText(Menu, Index, Text$) : ProcedureReturn : EndIf
  *e = MenuFindTitle(*m, Index)
  If *e = 0 : ProcedureReturn : EndIf
  *e\Text$ = Text$
  If *m\Native : SetMenuTitleText(*m\NativeNo, Index, Text$) : EndIf
  MenuBarChanged(*m)
EndProcedure

Procedure.s RadGetMenuTitleText(Menu, Index)
  Protected *m.RadMenu = MenuGet(Menu), *e.RadMenuEntry
  If *m = 0 : ProcedureReturn GetMenuTitleText(Menu, Index) : EndIf
  *e = MenuFindTitle(*m, Index)
  If *e = 0 : ProcedureReturn "" : EndIf
  ProcedureReturn *e\Text$
EndProcedure

Procedure RadDisableMenuItem(Menu, ItemID, State)
  Protected *m.RadMenu = MenuGet(Menu), IsItem
  If *m = 0 : DisableMenuItem(Menu, ItemID, State) : ProcedureReturn : EndIf
  ForEach *m\Entries()
    If (*m\Entries()\Kind = #MenuKind_Item Or *m\Entries()\Kind = #MenuKind_Sub) And *m\Entries()\ID = ItemID
      *m\Entries()\Disabled = Bool(State)
      If *m\Entries()\Kind = #MenuKind_Item : IsItem = #True : EndIf
    EndIf
  Next
  ; (un submenú nativo no se puede deshabilitar: solo cambia el modelo)
  If *m\Native And IsItem : DisableMenuItem(*m\NativeNo, ItemID, State) : EndIf
  MenuPopupRefresh(*m)
EndProcedure

Procedure RadHideMenu(Menu, State)
  Protected *m.RadMenu = MenuGet(Menu)
  If *m = 0 : HideMenu(Menu, State) : ProcedureReturn : EndIf
  *m\Hidden = Bool(State)
  If *m\Native : HideMenu(*m\NativeNo, State) : Else : MenuBarHide(*m, State) : EndIf
EndProcedure

Procedure RadFreeMenu(Menu)
  Protected *m.RadMenu = MenuGet(Menu)
  If *m = 0 : FreeMenu(Menu) : ProcedureReturn : EndIf
  If *m\Native And IsMenu(*m\NativeNo) : FreeMenu(*m\NativeNo) : EndIf
  MenuRelease(*m)
EndProcedure

Procedure.i RadIsMenu(Menu)
  Protected *m.RadMenu = MenuGet(Menu)
  If *m = 0 : ProcedureReturn IsMenu(Menu) : EndIf
  If *m\Native : ProcedureReturn IsMenu(*m\NativeNo) : EndIf
  ProcedureReturn #True
EndProcedure

Procedure.i RadMenuID(Menu)
  Protected *m.RadMenu = MenuGet(Menu)
  If *m = 0 : ProcedureReturn MenuID(Menu) : EndIf
  If *m\Native : ProcedureReturn MenuID(*m\NativeNo) : EndIf
  ProcedureReturn *m
EndProcedure

; Alto de la barra de menú (como MenuHeight()): el de la barra propia si hay alguna
Procedure.i RadMenuHeight()
  ProcedureReturn MenuBarHeightNow()
EndProcedure

; x, y: posición en la pantalla (#PB_Ignore = donde está el ratón), como el nativo
Procedure RadDisplayPopupMenu(Menu, WinID, x = #PB_Ignore, y = #PB_Ignore)
  Protected *m.RadMenu = MenuGet(Menu), Native = Menu
  If *m : Native = *m\NativeNo : EndIf
  If *m = 0 Or *m\Native
    If x = #PB_Ignore Or y = #PB_Ignore
      DisplayPopupMenu(Native, WinID)
    Else
      DisplayPopupMenu(Native, WinID, x, y)
    EndIf
  Else
    MenuPopupShow(*m, WinID, x, y)          ; menú propio
  EndIf
EndProcedure

Procedure RadBindMenuEvent(Menu, ItemID, *Callback)
  Protected *m.RadMenu = MenuGet(Menu)
  If *m = 0 : BindMenuEvent(Menu, ItemID, *Callback) : ProcedureReturn : EndIf
  ForEach *m\Binds()
    If *m\Binds()\ID = ItemID And *m\Binds()\Proc = *Callback : ProcedureReturn : EndIf
  Next
  LastElement(*m\Binds())
  AddElement(*m\Binds())
  *m\Binds()\ID = ItemID : *m\Binds()\Proc = *Callback
  If *m\Native : BindMenuEvent(*m\NativeNo, ItemID, *Callback) : EndIf
EndProcedure

Procedure RadUnbindMenuEvent(Menu, ItemID, *Callback)
  Protected *m.RadMenu = MenuGet(Menu)
  If *m = 0 : UnbindMenuEvent(Menu, ItemID, *Callback) : ProcedureReturn : EndIf
  ForEach *m\Binds()
    If *m\Binds()\ID = ItemID And *m\Binds()\Proc = *Callback
      DeleteElement(*m\Binds())
    EndIf
  Next
  If *m\Native : UnbindMenuEvent(*m\NativeNo, ItemID, *Callback) : EndIf
EndProcedure

;--- Mejoras: grupos de opciones ------------------------------------------------------------

Procedure RadSetMenuItemGroup(Menu, ItemID, Group)
  Protected *m.RadMenu = MenuGet(Menu), Checked
  If *m = 0 : ProcedureReturn : EndIf
  ForEach *m\Entries()
    If *m\Entries()\Kind = #MenuKind_Item And *m\Entries()\ID = ItemID
      *m\Entries()\Group = Group
      If *m\Entries()\State : Checked = #True : EndIf
    EndIf
  Next
  MenuCountGroups()
  If Checked And Group : MenuSetState(*m, ItemID, 1) : EndIf   ; deja uno solo marcado
  MenuPopupRefresh(*m)
EndProcedure

Procedure.i RadGetMenuItemGroup(Menu, ItemID)
  Protected *m.RadMenu = MenuGet(Menu), *e.RadMenuEntry
  If *m = 0 : ProcedureReturn 0 : EndIf
  *e = MenuFindItem(*m, ItemID)
  If *e = 0 : ProcedureReturn 0 : EndIf
  ProcedureReturn *e\Group
EndProcedure

; Al elegir un elemento con grupo (ratón, teclado o atajo) se marca él solo
Procedure RadMenuGroupEvent()
  Protected ID, *m.RadMenu, Hit
  If MenuGroups = 0 : ProcedureReturn : EndIf
  ID = EventMenu()
  PushMapPosition(Menus())
  ForEach Menus()
    *m = Menus()
    Hit = #False
    ForEach *m\Entries()
      If *m\Entries()\Kind = #MenuKind_Item And *m\Entries()\ID = ID And *m\Entries()\Group
        Hit = #True : Break
      EndIf
    Next
    If Hit : MenuSetState(*m, ID, 1) : EndIf
  Next
  PopMapPosition(Menus())
EndProcedure

BindEvent(#PB_Event_Menu, @RadMenuGroupEvent())

;--- Mejoras: atajos de teclado ----------------------------------------------------------------

Procedure RadSetMenuKeyNames(Control$, Shift$, Alt$, Command$ = "")
  MenuKeyCtrl$  = Control$
  MenuKeyShift$ = Shift$
  MenuKeyAlt$   = Alt$
  If Command$ <> "" : MenuKeyCmd$ = Command$ : EndIf
EndProcedure

; Nombre de una tecla en el texto de los atajos: RadSetMenuKeyName(#PB_Shortcut_Delete, "Del").
; Nombre$ = "" vuelve al nombre por defecto. No cambia los atajos ya escritos en los menús.
Procedure RadSetMenuKeyName(Key, Name$)
  Protected NewMap Keep.s(), k$ = Str(Key)
  MenuInitKeyNames()
  If Name$ <> "" : MenuKeyNames(k$) = Name$ : ProcedureReturn : EndIf
  CopyMap(MenuKeyNames(), Keep())
  ClearMap(MenuKeyNames())
  MenuInitKeyNames()                                ; nombres por defecto
  If FindMapElement(MenuKeyNames(), k$)
    Keep(k$) = MenuKeyNames()
  ElseIf FindMapElement(Keep(), k$)
    DeleteMapElement(Keep())
  EndIf
  CopyMap(Keep(), MenuKeyNames())
EndProcedure

; Texto de un atajo (#PB_Shortcut_*): "Ctrl+Mayús+S" (en macOS "⇧⌘S")
Procedure.s RadMenuShortcutText(Shortcut)
  Protected Mods, Key, Text$, Name$
  If Shortcut = 0 : ProcedureReturn "" : EndIf
  MenuInitKeyNames()
  Mods = #PB_Shortcut_Shift | #PB_Shortcut_Control | #PB_Shortcut_Alt
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    Mods | #PB_Shortcut_Command
  CompilerEndIf
  Key = Shortcut & ~Mods
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    If Shortcut & #PB_Shortcut_Control : Text$ + MenuKeyCtrl$ + MenuKeyJoin$ : EndIf
    If Shortcut & #PB_Shortcut_Alt     : Text$ + MenuKeyAlt$ + MenuKeyJoin$ : EndIf
    If Shortcut & #PB_Shortcut_Shift   : Text$ + MenuKeyShift$ + MenuKeyJoin$ : EndIf
    If Shortcut & #PB_Shortcut_Command : Text$ + MenuKeyCmd$ + MenuKeyJoin$ : EndIf
  CompilerElse
    If Shortcut & #PB_Shortcut_Control : Text$ + MenuKeyCtrl$ + MenuKeyJoin$ : EndIf
    If Shortcut & #PB_Shortcut_Alt     : Text$ + MenuKeyAlt$ + MenuKeyJoin$ : EndIf
    If Shortcut & #PB_Shortcut_Shift   : Text$ + MenuKeyShift$ + MenuKeyJoin$ : EndIf
  CompilerEndIf
  If FindMapElement(MenuKeyNames(), Str(Key))
    Name$ = MenuKeyNames()
  ElseIf Key >= 32 And Key < 127
    Name$ = UCase(Chr(Key))
  Else
    Name$ = "#" + Str(Key)
  EndIf
  ProcedureReturn Text$ + Name$
EndProcedure

; Pone el atajo: texto tras #TAB$ y AddKeyboardShortcut en la ventana de la barra
; (Window = ventana para un menú emergente; -1 = la del menú). 0 = quitarlo.
Procedure RadSetMenuItemShortcut(Menu, ItemID, Shortcut, Window = -1)
  Protected *m.RadMenu = MenuGet(Menu), w = Window, Key$, Done
  If *m = 0 : ProcedureReturn : EndIf
  If w = -1 : w = MenuWindow(*m) : EndIf
  If w <> -1 And IsWindow(w) = 0 : w = -1 : EndIf
  Key$ = RadMenuShortcutText(Shortcut)
  ForEach *m\Entries()
    If *m\Entries()\Kind = #MenuKind_Item And *m\Entries()\ID = ItemID
      With *m\Entries()
        If \Shortcut And \ShortcutWindow <> -1 And IsWindow(\ShortcutWindow)
          RemoveKeyboardShortcut(\ShortcutWindow, \Shortcut)
        EndIf
        \Shortcut = Shortcut
        \ShortcutWindow = -1
        \Key$ = Key$
        ; en macOS, si lo atiende el menú nativo, no se pone también en la
        ; ventana (llegaría dos veces)
        If Shortcut And w <> -1 And Done = #False And MenuNativeKey(*m, Shortcut) = #False
          AddKeyboardShortcut(w, Shortcut, ItemID)
          \ShortcutWindow = w
          Done = #True
        EndIf
        If *m\Native : SetMenuItemText(*m\NativeNo, ItemID, MenuNativeText(*m, @*m\Entries())) : EndIf
      EndWith
    EndIf
  Next
EndProcedure

Procedure.i RadGetMenuItemShortcut(Menu, ItemID)
  Protected *m.RadMenu = MenuGet(Menu), *e.RadMenuEntry
  If *m = 0 : ProcedureReturn 0 : EndIf
  *e = MenuFindItem(*m, ItemID)
  If *e = 0 : ProcedureReturn 0 : EndIf
  ProcedureReturn *e\Shortcut
EndProcedure

;--- Recorrido del modelo (para comprobar y para los menús propios) -------------------------

; Número de entradas del menú (títulos, elementos, separadores y submenús)
Procedure.i RadCountMenuEntries(Menu)
  Protected *m.RadMenu = MenuGet(Menu)
  If *m = 0 : ProcedureReturn 0 : EndIf
  ProcedureReturn ListSize(*m\Entries())
EndProcedure

; Descripción de la entrada Index: "Nivel|Tipo|ID|Texto|Atajo|Estado|Deshabilitado|Grupo"
; (Tipo: Title, Item, Bar, Sub)
Procedure.s RadGetMenuEntryInfo(Menu, Index)
  Protected *m.RadMenu = MenuGet(Menu), Kind$, Info$
  If *m = 0 Or Index < 0 Or Index >= ListSize(*m\Entries()) : ProcedureReturn "" : EndIf
  SelectElement(*m\Entries(), Index)
  With *m\Entries()
    Select \Kind
      Case #MenuKind_Title : Kind$ = "Title"
      Case #MenuKind_Item  : Kind$ = "Item"
      Case #MenuKind_Bar   : Kind$ = "Bar"
      Case #MenuKind_Sub   : Kind$ = "Sub"
    EndSelect
    Info$ = Str(\Level) + "|" + Kind$ + "|" + Str(\ID) + "|" + \Text$ + "|" + \Key$ + "|" + Str(\State) + "|" + Str(\Disabled) + "|" + Str(\Group)
  EndWith
  ProcedureReturn Info$
EndProcedure

;--- Mejoras: iconos, tema y estilo ----------------------------------------------------------

; Icono de un elemento (número de imagen o ImageID; #PB_Default lo quita).
; #RadIcon_Tint: del color del texto (sigue al tema, al resaltado y al deshabilitado);
; Color: color propio del icono teñido (como los iconos de color del Tree).
; En un menú nativo (barra de macOS) no cambia el icono que ya muestra el sistema.
Procedure RadSetMenuItemIcon(Menu, ItemID, Image, Flags = #RadIcon_Tint, Color = #PB_Default)
  Protected *m.RadMenu = MenuGet(Menu)
  If *m = 0 : ProcedureReturn : EndIf
  ForEach *m\Entries()
    If *m\Entries()\Kind = #MenuKind_Item And *m\Entries()\ID = ItemID
      With *m\Entries()
        If \Icon\TintImg And IsImage(\Icon\TintImg) : FreeImage(\Icon\TintImg) : EndIf
        \Icon\TintImg = 0
        MenuSetImage(@*m\Entries(), Image)
        If \ImageID
          IconSet(@\Icon, Image, Flags, 0)
        Else
          IconSet(@\Icon, #PB_Default, 0, 0)
        EndIf
        \IconColorSet = Bool(Color <> #PB_Default)
        \IconColor    = ToRGBA(Color)
      EndWith
    EndIf
  Next
  MenuPopupRefresh(*m)
EndProcedure

; Tema propio del menú ("" = el global) y estilos ("Compact", "Subtle", "Square"...)
Procedure RadSetMenuTheme(Menu, Theme$)
  Protected *m.RadMenu = MenuGet(Menu)
  If *m = 0 : ProcedureReturn : EndIf
  *m\Theme$ = Theme$
  MenuBarStyleChanged(*m)
EndProcedure

Procedure.s RadGetMenuTheme(Menu)
  Protected *m.RadMenu = MenuGet(Menu)
  If *m : ProcedureReturn *m\Theme$ : EndIf
  ProcedureReturn ""
EndProcedure

Procedure RadSetMenuStyle(Menu, Style$)
  Protected *m.RadMenu = MenuGet(Menu)
  If *m = 0 : ProcedureReturn : EndIf
  *m\Style$ = Style$
  MenuBarStyleChanged(*m)
EndProcedure

Procedure.s RadGetMenuStyle(Menu)
  Protected *m.RadMenu = MenuGet(Menu)
  If *m : ProcedureReturn *m\Style$ : EndIf
  ProcedureReturn ""
EndProcedure

;--- Mejoras: cambiar un menú ya creado ------------------------------------------------------

; Rehace el menú nativo a partir del modelo (menú nativo: barra de macOS, #RadMenu_Native)
Procedure MenuNativeRebuild(*m.RadMenu)
  Protected NativeFlags = *m\Flags & ~(#RadMenu_Native | #RadMenu_Radget | #RadMenu_TintIcons | #RadMenu_NoClient)
  Protected Lvl, No, Result
  If *m\Native = #False : ProcedureReturn : EndIf
  If *m\NativeAny
    If IsMenu(*m\NativeNo) : FreeMenu(*m\NativeNo) : EndIf
    No = #PB_Any
  Else
    No = *m\NativeNo                          ; con el mismo número sustituye al anterior
  EndIf
  If *m\Popup
    If *m\ImageMenu : Result = CreatePopupImageMenu(No, NativeFlags) : Else : Result = CreatePopupMenu(No) : EndIf
  Else
    If *m\ImageMenu : Result = CreateImageMenu(No, *m\WinID, NativeFlags) : Else : Result = CreateMenu(No, *m\WinID) : EndIf
  EndIf
  If Result = 0 : ProcedureReturn : EndIf
  If *m\NativeAny : *m\NativeNo = Result : EndIf
  Lvl = *m\BaseLevel
  ForEach *m\Entries()
    With *m\Entries()
      While Lvl > \Level And Lvl > *m\BaseLevel : CloseSubMenu() : Lvl - 1 : Wend
      Select \Kind
        Case #MenuKind_Title
          MenuTitle(\Text$) : Lvl = *m\BaseLevel
        Case #MenuKind_Item
          MenuItem(\ID, MenuNativeText(*m, @*m\Entries()), \ImageID)
          If \State : SetMenuItemState(*m\NativeNo, \ID, \State) : EndIf
          If \Disabled : DisableMenuItem(*m\NativeNo, \ID, #True) : EndIf
        Case #MenuKind_Bar
          MenuBar()
        Case #MenuKind_Sub
          OpenSubMenu(\Text$, \ImageID) : Lvl + 1
      EndSelect
    EndWith
  Next
  While Lvl > *m\BaseLevel : CloseSubMenu() : Lvl - 1 : Wend
  ForEach *m\Binds() : BindMenuEvent(*m\NativeNo, *m\Binds()\ID, *m\Binds()\Proc) : Next
  If *m\Hidden And *m\Popup = #False : HideMenu(*m\NativeNo, #True) : EndIf
EndProcedure

; Libera lo que tiene una entrada (icono teñido, atajo) antes de quitarla
Procedure MenuFreeEntry(*e.RadMenuEntry)
  If *e\Icon\TintImg And IsImage(*e\Icon\TintImg) : FreeImage(*e\Icon\TintImg) : EndIf
  If *e\Shortcut And *e\ShortcutWindow <> -1 And IsWindow(*e\ShortcutWindow)
    RemoveKeyboardShortcut(*e\ShortcutWindow, *e\Shortcut)
  EndIf
EndProcedure

; Submenú con ese número (0 si no hay); deja la lista en él
Procedure.i MenuFindSub(*m.RadMenu, SubMenuID)
  If SubMenuID = -1 : ProcedureReturn 0 : EndIf
  ForEach *m\Entries()
    If *m\Entries()\Kind = #MenuKind_Sub And *m\Entries()\ID = SubMenuID
      ProcedureReturn @*m\Entries()
    EndIf
  Next
  ProcedureReturn 0
EndProcedure

; Tras un cambio de estructura: el nativo se rehace; el propio se dibuja al abrirlo
Procedure MenuStructureChanged(*m.RadMenu)
  MenuCountGroups()
  MenuNativeRebuild(*m)
EndProcedure

; Quita todo lo que hay dentro de un submenú
Procedure RadClearSubMenu(Menu, SubMenuID)
  Protected *m.RadMenu = MenuGet(Menu), *s.RadMenuEntry, Lvl
  If *m = 0 Or *m\Editing : ProcedureReturn : EndIf
  *s = MenuFindSub(*m, SubMenuID)
  If *s = 0 : ProcedureReturn : EndIf
  MenuPopupForget(*m)                        ; cerrado si estaba abierto
  Lvl = *s\Level
  ChangeCurrentElement(*m\Entries(), *s)
  While NextElement(*m\Entries())
    If *m\Entries()\Level <= Lvl : Break : EndIf
    MenuFreeEntry(@*m\Entries())
    DeleteElement(*m\Entries())             ; vuelve a la anterior: NextElement sigue
  Wend
  MenuStructureChanged(*m)
EndProcedure

; Empieza a añadir entradas al final de un submenú; termina con RadCloseSubMenu()
Procedure.i RadEditSubMenu(Menu, SubMenuID)
  Protected *m.RadMenu = MenuGet(Menu), *s.RadMenuEntry, Lvl
  If *m = 0 Or *m\Editing : ProcedureReturn #False : EndIf
  *s = MenuFindSub(*m, SubMenuID)
  If *s = 0 : ProcedureReturn #False : EndIf
  MenuPopupForget(*m)
  Lvl = *s\Level
  *m\EditAfter = *s
  ChangeCurrentElement(*m\Entries(), *s)
  While NextElement(*m\Entries())
    If *m\Entries()\Level <= Lvl : Break : EndIf
    *m\EditAfter = @*m\Entries()           ; última entrada de la rama
  Wend
  *m\Editing        = #True
  *m\EditLevel      = Lvl + 1
  *m\EditSavedLevel = *m\Level
  *m\EditSavedBuild = *BuildMenu
  *m\Level          = Lvl + 1
  *BuildMenu         = *m
  ProcedureReturn #True
EndProcedure

Procedure MenuEditEnd(*m.RadMenu)
  *m\Editing   = #False
  *m\EditAfter = 0
  *m\Level     = *m\EditSavedLevel
  *BuildMenu    = *m\EditSavedBuild
  If *BuildMenu And FindMapElement(Menus(), Str(*BuildMenu\Menu)) = 0 : *BuildMenu = 0 : EndIf
  MenuStructureChanged(*m)
EndProcedure

; Quita un elemento (todas las entradas con ese ID)
Procedure RadRemoveMenuItem(Menu, ItemID)
  Protected *m.RadMenu = MenuGet(Menu), Found
  If *m = 0 Or *m\Editing : ProcedureReturn : EndIf
  ForEach *m\Entries()
    If *m\Entries()\Kind = #MenuKind_Item And *m\Entries()\ID = ItemID
      If Found = #False : MenuPopupForget(*m) : Found = #True : EndIf
      MenuFreeEntry(@*m\Entries())
      DeleteElement(*m\Entries())
    EndIf
  Next
  If Found : MenuStructureChanged(*m) : EndIf
EndProcedure
