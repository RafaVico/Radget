;==============================================================================
; Radget - Motor de edición de texto de una línea (privado)
;------------------------------------------------------------------------------
; Lo usan RadStringGadget y RadSpinGadget (y más adelante ComboBox editable,
; PropertyGadget...). El texto vive en *g\Text$; el estado de edición en una
; estructura RadEdit dentro del gadget (*g\Edit apunta a ella).
;
; Incluye: cursor parpadeante, selección con ratón (arrastre, doble clic) y
; teclado (Mayús+flechas, Ctrl+flechas por palabras, Inicio/Fin), portapapeles,
; deshacer/rehacer, entrada Unicode (#PB_EventType_Input), desplazamiento
; horizontal y menú contextual nativo.
;==============================================================================

Prototype ProtoEditChanged(*g)       ; el usuario ha cambiado el texto

Enumeration EditKind
  #EditKind_None
  #EditKind_Typing
  #EditKind_Delete
  #EditKind_Other
EndEnumeration

Structure RadEditUndo
  Text$
  Caret.i
  Anchor.i
EndStructure

Structure RadEdit
  Caret.i             ; posición del cursor (0 .. Len)
  Anchor.i            ; extremo fijo de la selección (= Caret si no hay)
  ScrollX.d           ; desplazamiento horizontal
  X0.d                ; zona de texto del último dibujado
  X1.d
  MaxLength.i         ; 0 = sin límite
  ReadOnly.i
  Password.i
  Reveal.i            ; contraseña visible
  Numeric.i           ; 0 = no, 1 = solo dígitos, 2 = dígitos y signo menos inicial,
                      ; 3 = como 2 y un punto decimal (la coma se convierte en punto)
  CaseMode.i          ; 0 = normal, 1 = mayúsculas, 2 = minúsculas
  MultiLine.i         ; EditorGadget: se conservan los saltos de línea (como #LF$)
  Dragging.i
  MouseFocus.i        ; el foco llega por un clic (no seleccionar todo)
  IBeam.i             ; cursor del ratón actual es el de texto
  LastKind.i
  LastTime.i
  Placeholder$
  Changed.ProtoEditChanged
  ; caché de posiciones de caracteres
  CacheText$
  CacheFont.i
  CacheSize.d
  Array CharX.d(0)
  List Undo.RadEditUndo()
  List Redo.RadEditUndo()
EndStructure

CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
  #EditCtrlMask = #PB_Canvas_Command
CompilerElse
  #EditCtrlMask = #PB_Canvas_Control
CompilerEndIf

;--- Utilidades ----------------------------------------------------------------

Procedure.i EditSelMin(*e.RadEdit)
  ProcedureReturn MinI(*e\Caret, *e\Anchor)
EndProcedure

Procedure.i EditSelMax(*e.RadEdit)
  ProcedureReturn MaxI(*e\Caret, *e\Anchor)
EndProcedure

Procedure.i EditHasSelection(*e.RadEdit)
  ProcedureReturn Bool(*e\Caret <> *e\Anchor)
EndProcedure

Procedure.s EditDisplayText(*g.RadGadget, *e.RadEdit)
  If *e\Password And *e\Reveal = #False
    ProcedureReturn LSet("", Len(*g\Text$), Chr($25CF))
  EndIf
  ProcedureReturn *g\Text$
EndProcedure

; Se puede copiar el texto (no en una contraseña oculta)
Procedure.i EditCanCopy(*e.RadEdit)
  ProcedureReturn Bool(*e\Password = #False Or *e\Reveal)
EndProcedure

Procedure.i IsWordChar(c)
  ProcedureReturn Bool((c >= '0' And c <= '9') Or (c >= 'A' And c <= 'Z') Or (c >= 'a' And c <= 'z') Or c = '_' Or c >= 128)
EndProcedure

Procedure.i EditWordLeft(*g.RadGadget, *e.RadEdit, Pos)
  If *e\Password : ProcedureReturn 0 : EndIf
  While Pos > 0 And IsWordChar(Asc(Mid(*g\Text$, Pos, 1))) = #False
    Pos - 1
  Wend
  While Pos > 0 And IsWordChar(Asc(Mid(*g\Text$, Pos, 1)))
    Pos - 1
  Wend
  ProcedureReturn Pos
EndProcedure

Procedure.i EditWordRight(*g.RadGadget, *e.RadEdit, Pos)
  Protected n = Len(*g\Text$)
  If *e\Password : ProcedureReturn n : EndIf
  While Pos < n And IsWordChar(Asc(Mid(*g\Text$, Pos + 1, 1)))
    Pos + 1
  Wend
  While Pos < n And IsWordChar(Asc(Mid(*g\Text$, Pos + 1, 1))) = #False
    Pos + 1
  Wend
  ProcedureReturn Pos
EndProcedure

;--- Cambios de texto -------------------------------------------------------------

Procedure EditPushUndo(*g.RadGadget, *e.RadEdit, Kind)
  Protected Now = ElapsedMilliseconds()
  ; las pulsaciones seguidas se agrupan en un solo paso de deshacer
  If Kind = #EditKind_Typing And *e\LastKind = Kind And Now - *e\LastTime < 1000 And ListSize(*e\Undo()) > 0
    *e\LastTime = Now
    ClearList(*e\Redo())
    ProcedureReturn
  EndIf
  LastElement(*e\Undo())
  AddElement(*e\Undo())
  *e\Undo()\Text$  = *g\Text$
  *e\Undo()\Caret  = *e\Caret
  *e\Undo()\Anchor = *e\Anchor
  If ListSize(*e\Undo()) > 100
    FirstElement(*e\Undo())
    DeleteElement(*e\Undo())
  EndIf
  ClearList(*e\Redo())
  *e\LastKind = Kind
  *e\LastTime = Now
EndProcedure

Procedure EditNotify(*g.RadGadget, *e.RadEdit)
  ResetCaretBlink(*g)
  Redraw(*g)
  If *e\Changed : *e\Changed(*g) : EndIf
EndProcedure

; Aplica mayúsculas/minúsculas, solo dígitos y quita saltos de línea.
; RemoveFrom..RemoveTo: parte del texto que se va a sustituir (la selección), que no
; cuenta al comprobar si ya hay signo o punto decimal.
Procedure.s EditFilterText(*g.RadGadget, *e.RadEdit, s$, InsertPos, RemoveFrom = -1, RemoveTo = -1)
  Protected Result$, c$, i, n, Base$ = *g\Text$
  If RemoveFrom >= 0 And RemoveTo >= RemoveFrom
    Base$ = Left(Base$, RemoveFrom) + Mid(Base$, RemoveTo + 1)
  EndIf
  If *e\MultiLine
    s$ = ReplaceString(s$, #CRLF$, #LF$)
    s$ = ReplaceString(s$, #CR$, #LF$)
  Else
    s$ = ReplaceString(s$, #CRLF$, " ")
    s$ = ReplaceString(s$, #LF$, " ")
    s$ = ReplaceString(s$, #CR$, " ")
  EndIf
  Select *e\CaseMode
    Case 1 : s$ = UCase(s$)
    Case 2 : s$ = LCase(s$)
  EndSelect
  If *e\Numeric
    n = Len(s$)
    For i = 1 To n
      c$ = Mid(s$, i, 1)
      If c$ >= "0" And c$ <= "9"
        Result$ = Result$ + c$
      ElseIf c$ = "-" And *e\Numeric >= 2 And InsertPos + Len(Result$) = 0 And Left(Base$, 1) <> "-"
        Result$ = Result$ + c$
      ElseIf (c$ = "." Or c$ = ",") And *e\Numeric = 3 And FindString(Base$ + Result$, ".") = 0
        Result$ = Result$ + "."
      EndIf
    Next
    ProcedureReturn Result$
  EndIf
  ProcedureReturn s$
EndProcedure

; Sustituye la selección por s$ (o inserta en el cursor si no hay selección)
Procedure EditReplace(*g.RadGadget, *e.RadEdit, s$, Kind)
  Protected a = EditSelMin(*e), b = EditSelMax(*e), Room, Typed = Bool(s$ <> "")
  If *e\ReadOnly : ProcedureReturn : EndIf
  s$ = EditFilterText(*g, *e, s$, a, a, b)
  ; algo escrito o pegado que el filtro no acepta (una letra en un campo numérico):
  ; no se toca nada, ni siquiera la selección
  If Typed And s$ = "" : ProcedureReturn : EndIf
  If *e\MaxLength > 0
    Room = MaxI(*e\MaxLength - (Len(*g\Text$) - (b - a)), 0)
    If Len(s$) > Room : s$ = Left(s$, Room) : EndIf
  EndIf
  If s$ = "" And a = b : ProcedureReturn : EndIf
  EditPushUndo(*g, *e, Kind)
  *g\Text$  = Left(*g\Text$, a) + s$ + Mid(*g\Text$, b + 1)
  *e\Caret  = a + Len(s$)
  *e\Anchor = *e\Caret
  EditNotify(*g, *e)
EndProcedure

Procedure EditUndo(*g.RadGadget, *e.RadEdit)
  If *e\ReadOnly Or ListSize(*e\Undo()) = 0 : ProcedureReturn : EndIf
  LastElement(*e\Redo())
  AddElement(*e\Redo())
  *e\Redo()\Text$ = *g\Text$ : *e\Redo()\Caret = *e\Caret : *e\Redo()\Anchor = *e\Anchor
  LastElement(*e\Undo())
  *g\Text$ = *e\Undo()\Text$ : *e\Caret = *e\Undo()\Caret : *e\Anchor = *e\Undo()\Anchor
  DeleteElement(*e\Undo())
  *e\LastKind = #EditKind_None
  EditNotify(*g, *e)
EndProcedure

Procedure EditRedo(*g.RadGadget, *e.RadEdit)
  If *e\ReadOnly Or ListSize(*e\Redo()) = 0 : ProcedureReturn : EndIf
  LastElement(*e\Undo())
  AddElement(*e\Undo())
  *e\Undo()\Text$ = *g\Text$ : *e\Undo()\Caret = *e\Caret : *e\Undo()\Anchor = *e\Anchor
  LastElement(*e\Redo())
  *g\Text$ = *e\Redo()\Text$ : *e\Caret = *e\Redo()\Caret : *e\Anchor = *e\Redo()\Anchor
  DeleteElement(*e\Redo())
  *e\LastKind = #EditKind_None
  EditNotify(*g, *e)
EndProcedure

Procedure EditCopy(*g.RadGadget, *e.RadEdit)
  Protected a = EditSelMin(*e), b = EditSelMax(*e)
  If a <> b And EditCanCopy(*e)
    SetClipboardText(Mid(*g\Text$, a + 1, b - a))
  EndIf
EndProcedure

Procedure EditCut(*g.RadGadget, *e.RadEdit)
  If EditHasSelection(*e) And EditCanCopy(*e) And *e\ReadOnly = #False
    EditCopy(*g, *e)
    EditReplace(*g, *e, "", #EditKind_Other)
  EndIf
EndProcedure

Procedure EditPaste(*g.RadGadget, *e.RadEdit)
  Protected s$ = GetClipboardText()
  If s$ <> "" : EditReplace(*g, *e, s$, #EditKind_Other) : EndIf
EndProcedure

Procedure EditSelectAll(*g.RadGadget, *e.RadEdit)
  *e\Anchor = 0
  *e\Caret  = Len(*g\Text$)
  ResetCaretBlink(*g)
  Redraw(*g)
EndProcedure

; El programa cambia el texto (SetGadgetText...): cursor al principio, sin deshacer
Procedure EditReset(*g.RadGadget, *e.RadEdit, CaretAtEnd = #False)
  If CaretAtEnd : *e\Caret = Len(*g\Text$) : Else : *e\Caret = 0 : EndIf
  *e\Anchor  = *e\Caret
  *e\ScrollX = 0
  ClearList(*e\Undo())
  ClearList(*e\Redo())
  *e\LastKind = #EditKind_None
EndProcedure

;--- Cursor --------------------------------------------------------------------

Procedure EditMoveTo(*g.RadGadget, *e.RadEdit, Pos, Extend)
  *e\Caret = ClampI(Pos, 0, Len(*g\Text$))
  If Extend = #False : *e\Anchor = *e\Caret : EndIf
  *e\LastKind = #EditKind_None
  ResetCaretBlink(*g)
  Redraw(*g)
EndProcedure

; Índice de carácter más cercano a la coordenada X (lógica, del gadget)
Procedure.i EditIndexAt(*g.RadGadget, *e.RadEdit, x.d)
  Protected tx.d = x - *e\X0 + *e\ScrollX, i, n = MinI(ArraySize(*e\CharX()), Len(*g\Text$))
  For i = 0 To n - 1
    If tx < (*e\CharX(i) + *e\CharX(i + 1)) / 2
      ProcedureReturn i
    EndIf
  Next
  ProcedureReturn n
EndProcedure

;--- Dibujo -------------------------------------------------------------------------

; Dibuja el texto en la zona (X0..X1) a toda la altura, con selección y cursor.
; Pasadas: medida -> posiciones de caracteres (caché) y desplazamiento;
;          formas -> fondo de la selección; texto -> texto y cursor.
Procedure EditDraw(*g.RadGadget, *e.RadEdit, *t.RadTheme, X0.d, X1.d, Height.d, TextColor)
  Protected d$ = EditDisplayText(*g, *e), n = Len(d$), i, W.d = X1 - X0
  Protected FontKey, Total.d, cx.d, th.d, ty.d, a, b, Accent, Color
  Protected cl, ct, cw, ch
  
  *e\X0 = X0
  *e\X1 = X1
  If W <= 0 : ProcedureReturn : EndIf
  
  ApplyFont(*g, *t)
  FontKey = CurrentFontID
  
  ; posiciones de los caracteres (solo si cambia el texto o la fuente)
  If DrawPass = #Pass_Measure
    If d$ <> *e\CacheText$ Or FontKey <> *e\CacheFont Or ArraySize(*e\CharX()) <> n Or DrawScale <> *e\CacheSize
      ReDim *e\CharX(n)
      *e\CharX(0) = 0
      For i = 1 To n
        If n <= 400
          *e\CharX(i) = MeasureNow(Left(d$, i))
        Else
          *e\CharX(i) = *e\CharX(i - 1) + MeasureNow(Mid(d$, i, 1))
        EndIf
      Next
      *e\CacheText$ = d$
      *e\CacheFont  = FontKey
      *e\CacheSize  = DrawScale
    EndIf
  EndIf
  If ArraySize(*e\CharX()) < n : ProcedureReturn : EndIf
  
  *e\Caret  = ClampI(*e\Caret, 0, n)
  *e\Anchor = ClampI(*e\Anchor, 0, n)
  Total = *e\CharX(n)
  cx    = *e\CharX(*e\Caret)
  
  ; con el foco, mantener el cursor a la vista; sin él, el texto que no cabe se
  ; ve desde el principio (como los campos del sistema)
  If *g\Focused
    If cx - *e\ScrollX > W - 1 : *e\ScrollX = cx - W + 1 : EndIf
    If cx - *e\ScrollX < 0     : *e\ScrollX = cx         : EndIf
    If Total - *e\ScrollX < W - 1 : *e\ScrollX = MaxD(Total - W + 1, 0) : EndIf
  Else
    *e\ScrollX = 0
  EndIf
  
  th = LineHeight()
  ty = Snap((Height - th) / 2)
  
  Select DrawPass
    Case #Pass_Shapes
      ; selección
      If *g\Focused And EditHasSelection(*e)
        a = EditSelMin(*e) : b = EditSelMax(*e)
        Accent = *t\Color[#RadColor_Accent]
        SaveVectorState()
        AddPathBox(X0, 0, W, Height)
        ClipPath()
        VectorSourceColor(RGBA(Red(Accent), Green(Accent), Blue(Accent), 90))
        AddPathBox(X0 + *e\CharX(a) - *e\ScrollX, ty, *e\CharX(b) - *e\CharX(a), th)
        FillPath()
        RestoreVectorState()
      EndIf
      
    Case #Pass_Text
      cl = ToPixel(X0) : ct = 0
      cw = ToPixel(X1) - cl : ch = ToPixel(Height)
      If cw > 0 And ch > 0
        ClipOutput(cl, ct, cw, ch)
        If n = 0 And *e\Placeholder$ <> ""
          DrawTextAt(*e\Placeholder$, X0, ty, *t\Color[#RadColor_TextDisabled])
        ElseIf n > 0
          DrawTextAt(d$, X0 - *e\ScrollX, ty, TextColor)
        EndIf
        ; cursor
        If *g\Focused And *g\CaretOn And *g\Disabled = #False
          Color = TextColor & $FFFFFF
          Box(MinI(ToPixel(X0 + cx - *e\ScrollX), ToPixel(X1) - 1), ToPixel(ty), MaxI(Round(DrawScale, #PB_Round_Down), 1), ToPixel(th), Color)
        EndIf
        UnclipOutput()
      EndIf
  EndSelect
EndProcedure

;--- Menú contextual (menú emergente de Radget, con el tema del gadget) ----------------

Enumeration EditMenuItem $5AD0
  #EditMenu_Undo
  #EditMenu_Cut
  #EditMenu_Copy
  #EditMenu_Paste
  #EditMenu_Delete
  #EditMenu_SelectAll
EndEnumeration

Global EditMenu.i = -1, EditMenuGadget.i = -1
Global Dim EditMenuLabel.s(5)
EditMenuLabel(0) = "Deshacer"
EditMenuLabel(1) = "Cortar"
EditMenuLabel(2) = "Copiar"
EditMenuLabel(3) = "Pegar"
EditMenuLabel(4) = "Eliminar"
EditMenuLabel(5) = "Seleccionar todo"

; menus/Menu.pbi y menus/MenuPopup.pbi (se incluyen después)
Declare.i MenuSetBuilding(*m)
Declare.i MenuGadgetHasPopup(Gadget)

Procedure EditMenuAction()
  Protected *g.RadGadget = GetRad(EditMenuGadget), *e.RadEdit
  If *g = 0 Or *g\Edit = 0 : ProcedureReturn : EndIf
  *e = *g\Edit
  Select EventMenu()
    Case #EditMenu_Undo      : EditUndo(*g, *e)
    Case #EditMenu_Cut       : EditCut(*g, *e)
    Case #EditMenu_Copy      : EditCopy(*g, *e)
    Case #EditMenu_Paste     : EditPaste(*g, *e)
    Case #EditMenu_Delete    : EditReplace(*g, *e, "", #EditKind_Delete)
    Case #EditMenu_SelectAll : EditSelectAll(*g, *e)
  EndSelect
EndProcedure

Procedure EditContextMenu(*g.RadGadget, *e.RadEdit)
  Protected Sel = EditHasSelection(*e), i, *Old, *t.RadTheme, Ctrl
  If *g\Window = -1 Or IsWindow(*g\Window) = 0 : ProcedureReturn : EndIf
  If MenuGadgetHasPopup(*g\Gadget) : ProcedureReturn : EndIf   ; el programa le ha puesto su menú
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    Ctrl = #PB_Shortcut_Command
  CompilerElse
    Ctrl = #PB_Shortcut_Control
  CompilerEndIf
  If EditMenu = -1 Or RadIsMenu(EditMenu) = 0
    *Old = MenuSetBuilding(0)               ; no cambiar el menú que el programa esté construyendo
    EditMenu = RadCreatePopupImageMenu(#PB_Any, #RadMenu_TintIcons)
    If EditMenu = 0 : EditMenu = -1 : MenuSetBuilding(*Old) : ProcedureReturn : EndIf
    RadMenuItem(#EditMenu_Undo, EditMenuLabel(0), RadSymbolImage(#RadSymbol_Undo))
    RadMenuBar()
    RadMenuItem(#EditMenu_Cut, EditMenuLabel(1), RadSymbolImage(#RadSymbol_Cut))
    RadMenuItem(#EditMenu_Copy, EditMenuLabel(2), RadSymbolImage(#RadSymbol_Copy))
    RadMenuItem(#EditMenu_Paste, EditMenuLabel(3), RadSymbolImage(#RadSymbol_Paste))
    RadMenuItem(#EditMenu_Delete, EditMenuLabel(4), RadSymbolImage(#RadSymbol_Delete))
    RadMenuBar()
    RadMenuItem(#EditMenu_SelectAll, EditMenuLabel(5))
    MenuSetBuilding(*Old)
    ; atajos: solo el texto (las teclas ya las atiende el campo)
    RadSetMenuItemShortcut(EditMenu, #EditMenu_Undo, Ctrl | #PB_Shortcut_Z)
    RadSetMenuItemShortcut(EditMenu, #EditMenu_Cut, Ctrl | #PB_Shortcut_X)
    RadSetMenuItemShortcut(EditMenu, #EditMenu_Copy, Ctrl | #PB_Shortcut_C)
    RadSetMenuItemShortcut(EditMenu, #EditMenu_Paste, Ctrl | #PB_Shortcut_V)
    RadSetMenuItemShortcut(EditMenu, #EditMenu_Delete, #PB_Shortcut_Delete)
    RadSetMenuItemShortcut(EditMenu, #EditMenu_SelectAll, Ctrl | #PB_Shortcut_A)
    For i = #EditMenu_Undo To #EditMenu_SelectAll
      RadBindMenuEvent(EditMenu, i, @EditMenuAction())
    Next
  EndIf
  ; el tema del gadget (el suyo, el de su contenedor o el global)
  *t = ThemeOf(*g)
  RadSetMenuTheme(EditMenu, *t\Name$)
  RadDisableMenuItem(EditMenu, #EditMenu_Undo,      Bool(*e\ReadOnly Or ListSize(*e\Undo()) = 0))
  RadDisableMenuItem(EditMenu, #EditMenu_Cut,       Bool(*e\ReadOnly Or Sel = #False Or EditCanCopy(*e) = #False))
  RadDisableMenuItem(EditMenu, #EditMenu_Copy,      Bool(Sel = #False Or EditCanCopy(*e) = #False))
  RadDisableMenuItem(EditMenu, #EditMenu_Paste,     Bool(*e\ReadOnly))
  RadDisableMenuItem(EditMenu, #EditMenu_Delete,    Bool(*e\ReadOnly Or Sel = #False))
  RadDisableMenuItem(EditMenu, #EditMenu_SelectAll, Bool(Len(*g\Text$) = 0))
  EditMenuGadget = *g\Gadget
  RadDisplayPopupMenu(EditMenu, WindowID(*g\Window))
EndProcedure

;--- Eventos ---------------------------------------------------------------------

Procedure EditMouseDown(*g.RadGadget, *e.RadEdit)
  Protected Shift = Bool(GetGadgetAttribute(*g\Gadget, #PB_Canvas_Modifiers) & #PB_Canvas_Shift)
  If *g\Focused = #False
    *e\MouseFocus = #True
    SetActiveGadget(*g\Gadget)
  EndIf
  *e\Dragging = #True
  EditMoveTo(*g, *e, EditIndexAt(*g, *e, CanvasMouseX(*g)), Shift)
EndProcedure

Procedure EditMouseMove(*g.RadGadget, *e.RadEdit)
  If *e\Dragging
    EditMoveTo(*g, *e, EditIndexAt(*g, *e, CanvasMouseX(*g)), #True)
  EndIf
EndProcedure

Procedure EditMouseUp(*g.RadGadget, *e.RadEdit)
  *e\Dragging = #False
EndProcedure

; Doble clic: selecciona la palabra
Procedure EditDoubleClick(*g.RadGadget, *e.RadEdit)
  Protected Pos = EditIndexAt(*g, *e, CanvasMouseX(*g)), n = Len(*g\Text$), a, b
  If *e\Password Or n = 0
    EditSelectAll(*g, *e)
    ProcedureReturn
  EndIf
  a = Pos : b = Pos
  If Pos < n And IsWordChar(Asc(Mid(*g\Text$, Pos + 1, 1))) = #False And (Pos = 0 Or IsWordChar(Asc(Mid(*g\Text$, Pos, 1))) = #False)
    b = Pos + 1                          ; no es palabra: selecciona el carácter
  Else
    While a > 0 And IsWordChar(Asc(Mid(*g\Text$, a, 1)))
      a - 1
    Wend
    While b < n And IsWordChar(Asc(Mid(*g\Text$, b + 1, 1)))
      b + 1
    Wend
  EndIf
  *e\Dragging = #False
  *e\Anchor = a
  *e\Caret  = b
  ResetCaretBlink(*g)
  Redraw(*g)
EndProcedure

Procedure EditFocus(*g.RadGadget, *e.RadEdit, State)
  If State
    If *e\MouseFocus = #False
      *e\Anchor = 0 : *e\Caret = Len(*g\Text$)      ; con Tab se selecciona todo
    EndIf
    *e\MouseFocus = #False
    StartCaret(*g)
  Else
    *e\Dragging = #False
    StopCaret()
  EndIf
  Redraw(*g)
EndProcedure

;--- Teclas muertas (macOS) -----------------------------------------------------------
; El canvas de macOS no compone las teclas muertas (´ ¨ ` ^ ~): con la tecla muerta
; solo llega un KeyDown con Key = 0 y ningún Input, y la letra siguiente llega sola.
; Radget pregunta a macOS qué carácter era (CocoaMessage y UCKeyTranslate: las únicas
; APIs del motor de edición, aceptadas el 17/11/2026) y lo combina con el siguiente carácter escrito.
; Orden de los eventos en macOS: Input y después KeyDown de la misma tecla; la ñ
; también da Key = 0, pero con su Input antes (EditInputSeen).
Global EditDeadChar.i              ; tecla muerta pendiente (0 = ninguna)
Global *EditDeadGadget.RadGadget   ; gadget donde se pulsó
Global EditInputSeen.i             ; ha llegado un Input desde el último KeyDown

; Carácter compuesto de una tecla muerta y una letra (0 si no se combinan)
Procedure.i EditDeadCompose(Dead, c)
  Protected Base$, Out$, p
  Select Dead
    Case $B4, $301               ; ´ agudo
      Base$ = "aeiouyAEIOUYcCnNsSzZ" : Out$ = "áéíóúýÁÉÍÓÚÝćĆńŃśŚźŹ"
    Case $60, $300               ; ` grave
      Base$ = "aeiouAEIOU" : Out$ = "àèìòùÀÈÌÒÙ"
    Case $5E, $2C6, $302         ; ^ circunflejo
      Base$ = "aeiouAEIOU" : Out$ = "âêîôûÂÊÎÔÛ"
    Case $A8, $308               ; ¨ diéresis
      Base$ = "aeiouyAEIOUY" : Out$ = "äëïöüÿÄËÏÖÜŸ"
    Case $7E, $2DC, $303         ; ~ tilde de la ñ
      Base$ = "anoANO" : Out$ = "ãñõÃÑÕ"
    Case $B8, $327               ; ¸ cedilla
      Base$ = "cC" : Out$ = "çÇ"
    Default
      ProcedureReturn 0
  EndSelect
  If c < 32 : ProcedureReturn 0 : EndIf
  p = FindString(Base$, Chr(c))
  If p : ProcedureReturn Asc(Mid(Out$, p, 1)) : EndIf
  ProcedureReturn 0
EndProcedure

; Toma (y quita) la tecla muerta pendiente de *g; 0 si no hay
Procedure.i EditDeadTake(*g.RadGadget)
  Protected Dead = EditDeadChar
  If *EditDeadGadget <> *g : Dead = 0 : EndIf
  EditDeadChar = 0 : *EditDeadGadget = 0
  ProcedureReturn Dead
EndProcedure

CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
  ; El evento actual de macOS sí es la pulsación de la tecla muerta (con su keyCode),
  ; pero "characters" y "charactersIgnoringModifiers" vienen vacíos (comprobado el
  ; 17/11/2026). El carácter se pide a la distribución de teclado activa con
  ; UCKeyTranslate y la opción "sin teclas muertas", que devuelve el acento suelto.
  ; Las funciones de Carbon se buscan al ejecutar (dlsym): desde macOS 11 los
  ; frameworks no están en el disco y el enlazador no encuentra Carbon por su ruta.
  ImportC ""
    CFDataGetBytePtr(LayoutData)
    CFRelease(Ref)
    dlsym(Handle, Name.p-utf8)
  EndImport
  PrototypeC.i ProtoTISCopyLayout()
  PrototypeC.i ProtoTISGetProperty(Source, PropertyKey)
  PrototypeC.l ProtoUCKeyTranslate(*Layout, VirtualKeyCode.u, KeyAction.u, ModifierKeyState.l, KeyboardType.l, Options.l, *DeadKeyState, MaxLength.i, *ActualLength, *Chars)
  PrototypeC.a ProtoLMGetKbdType()
  Global TISCopyLayout.ProtoTISCopyLayout, TISGetProperty.ProtoTISGetProperty
  Global UCKeyTranslateFn.ProtoUCKeyTranslate, LMGetKbdTypeFn.ProtoLMGetKbdType
  Global EditMacReady.i              ; 0 = sin buscar, 1 = listas, -1 = no disponibles

  Global EditLayoutKey.i             ; kTISPropertyUnicodeKeyLayoutData

  ; Carácter de la tecla muerta del evento de teclado actual (0 si no es una)
  Procedure.i EditMacDeadKey()
    Protected Ev, Chars, KeyCode, Flags, Mods, Source, LayoutData, *Layout, *k, Result
    Protected DeadState.l, Length.i
    Protected Dim Buf.u(7)
    Ev = CocoaMessage(0, CocoaMessage(0, 0, "NSApplication sharedApplication"), "currentEvent")
    If Ev = 0 : ProcedureReturn 0 : EndIf
    If CocoaMessage(0, Ev, "type") <> 10 : ProcedureReturn 0 : EndIf      ; NSEventTypeKeyDown
    Chars = CocoaMessage(0, Ev, "characters")
    If Chars And CocoaMessage(0, Chars, "length") > 0 : ProcedureReturn 0 : EndIf
    KeyCode = CocoaMessage(0, Ev, "keyCode") & $FFFF
    Flags   = CocoaMessage(0, Ev, "modifierFlags")
    If Flags & (1 << 16) : Mods | $0400 : EndIf    ; bloqueo de mayúsculas
    If Flags & (1 << 17) : Mods | $0200 : EndIf    ; Mayús
    If Flags & (1 << 19) : Mods | $0800 : EndIf    ; Opción
    If EditMacReady = 0                              ; -2 = RTLD_DEFAULT
      EditMacReady = -1
      TISCopyLayout    = dlsym(-2, "TISCopyCurrentKeyboardLayoutInputSource")
      TISGetProperty   = dlsym(-2, "TISGetInputSourceProperty")
      UCKeyTranslateFn = dlsym(-2, "UCKeyTranslate")
      LMGetKbdTypeFn   = dlsym(-2, "LMGetKbdType")
      *k = dlsym(-2, "kTISPropertyUnicodeKeyLayoutData")
      If *k : EditLayoutKey = PeekI(*k) : EndIf
      If TISCopyLayout And TISGetProperty And UCKeyTranslateFn And LMGetKbdTypeFn And EditLayoutKey
        EditMacReady = 1
      EndIf
    EndIf
    If EditMacReady <> 1 : ProcedureReturn 0 : EndIf
    Source = TISCopyLayout()
    If Source = 0 : ProcedureReturn 0 : EndIf
    LayoutData = TISGetProperty(Source, EditLayoutKey)
    If LayoutData
      *Layout = CFDataGetBytePtr(LayoutData)
      ; acción 0 = pulsar; opción 1 = kUCKeyTranslateNoDeadKeysMask
      If *Layout And UCKeyTranslateFn(*Layout, KeyCode, 0, (Mods >> 8) & $FF, LMGetKbdTypeFn(), 1, @DeadState, 8, @Length, @Buf(0)) = 0 And Length > 0
        Result = Buf(0)
      EndIf
    EndIf
    CFRelease(Source)
    ProcedureReturn Result
  EndProcedure
CompilerEndIf

; Se llama con cada KeyDown de un campo de texto
Procedure EditDeadKeyDown(*g.RadGadget, *e.RadEdit, Key)
  Protected Seen = EditInputSeen, Dead, Old
  EditInputSeen = #False
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    If Seen : ProcedureReturn : EndIf                ; tecla con texto (también la ñ)
    Select Key
      Case 0
        Dead = EditMacDeadKey()
        If Dead
          Old = EditDeadTake(*g)
          If Old : EditReplace(*g, *e, Chr(Old), #EditKind_Typing) : EndIf   ; dos seguidas: la primera se escribe
          EditDeadChar = Dead : *EditDeadGadget = *g
        EndIf
      Case #PB_Shortcut_Shift, #PB_Shortcut_Control, #PB_Shortcut_Alt, #PB_Shortcut_Command
        ; los modificadores solos no anulan la tecla muerta (Mayús para la mayúscula)
      Default
        EditDeadTake(*g)                             ; flechas, borrar...: se anula
    EndSelect
  CompilerEndIf
EndProcedure

; Devuelve #True si ha procesado la tecla
Procedure.i EditKeyDown(*g.RadGadget, *e.RadEdit)
  Protected Key  = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
  Protected Mods = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Modifiers)
  Protected Shift = Bool(Mods & #PB_Canvas_Shift), Ctrl = Bool(Mods & #EditCtrlMask)
  Protected Pos

  EditDeadKeyDown(*g, *e, Key)

  Select Key
    Case #PB_Shortcut_Left
      If Ctrl
        Pos = EditWordLeft(*g, *e, *e\Caret)
      ElseIf Shift = #False And EditHasSelection(*e)
        Pos = EditSelMin(*e)
      Else
        Pos = *e\Caret - 1
      EndIf
      EditMoveTo(*g, *e, Pos, Shift)

    Case #PB_Shortcut_Right
      If Ctrl
        Pos = EditWordRight(*g, *e, *e\Caret)
      ElseIf Shift = #False And EditHasSelection(*e)
        Pos = EditSelMax(*e)
      Else
        Pos = *e\Caret + 1
      EndIf
      EditMoveTo(*g, *e, Pos, Shift)

    Case #PB_Shortcut_Home : EditMoveTo(*g, *e, 0, Shift)
    Case #PB_Shortcut_End  : EditMoveTo(*g, *e, Len(*g\Text$), Shift)

    Case #PB_Shortcut_Back
      If EditHasSelection(*e) = #False And *e\Caret > 0
        If Ctrl : *e\Anchor = EditWordLeft(*g, *e, *e\Caret) : Else : *e\Anchor = *e\Caret - 1 : EndIf
      EndIf
      EditReplace(*g, *e, "", #EditKind_Delete)

    Case #PB_Shortcut_Delete
      If Shift And EditHasSelection(*e)
        EditCut(*g, *e)
      Else
        If EditHasSelection(*e) = #False And *e\Caret < Len(*g\Text$)
          If Ctrl : *e\Anchor = EditWordRight(*g, *e, *e\Caret) : Else : *e\Anchor = *e\Caret + 1 : EndIf
        EndIf
        EditReplace(*g, *e, "", #EditKind_Delete)
      EndIf

    Case #PB_Shortcut_Insert
      If Ctrl : EditCopy(*g, *e) : ElseIf Shift : EditPaste(*g, *e) : EndIf

    Case #PB_Shortcut_A
      If Ctrl : EditSelectAll(*g, *e) : Else : ProcedureReturn #False : EndIf
    Case #PB_Shortcut_C
      If Ctrl : EditCopy(*g, *e) : Else : ProcedureReturn #False : EndIf
    Case #PB_Shortcut_X
      If Ctrl : EditCut(*g, *e) : Else : ProcedureReturn #False : EndIf
    Case #PB_Shortcut_V
      If Ctrl : EditPaste(*g, *e) : Else : ProcedureReturn #False : EndIf
    Case #PB_Shortcut_Z
      If Ctrl And Shift
        EditRedo(*g, *e)
      ElseIf Ctrl
        EditUndo(*g, *e)
      Else
        ProcedureReturn #False
      EndIf
    Case #PB_Shortcut_Y
      If Ctrl : EditRedo(*g, *e) : Else : ProcedureReturn #False : EndIf

    Default
      ProcedureReturn #False
  EndSelect
  ProcedureReturn #True
EndProcedure

Procedure EditInput(*g.RadGadget, *e.RadEdit)
  Protected c    = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Input)
  Protected Mods = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Modifiers)
  Protected Dead, Composed, Text$
  EditInputSeen = #True
  Dead = EditDeadTake(*g)                  ; tecla muerta pendiente (macOS)
  ; Ctrl+letra son atajos, no texto (Ctrl+Alt = AltGr en Windows, sí es texto)
  If (Mods & #EditCtrlMask) And (Mods & #PB_Canvas_Alt) = 0
    ProcedureReturn
  EndIf
  If c >= 32 And c <> 127
    Text$ = Chr(c)
    If Dead
      Composed = EditDeadCompose(Dead, c)
      If Composed
        Text$ = Chr(Composed)                ; ´ + a = á
      ElseIf c = 32
        Text$ = Chr(Dead)                    ; ´ + espacio = ´
      Else
        Text$ = Chr(Dead) + Chr(c)           ; ´ + x = ´x
      EndIf
    EndIf
    EditReplace(*g, *e, Text$, #EditKind_Typing)
  EndIf
EndProcedure

; Cursor del ratón: de texto dentro de la zona de texto
Procedure EditUpdateCursor(*g.RadGadget, *e.RadEdit)
  Protected x.d = CanvasMouseX(*g), Want = Bool(x >= *e\X0 And x < *e\X1)
  If Want <> *e\IBeam
    *e\IBeam = Want
    If Want
      SetRadCursor(*g, #PB_Cursor_IBeam)
    Else
      SetRadCursor(*g, #PB_Cursor_Default)
    EndIf
  EndIf
EndProcedure

;--- API pública ---------------------------------------------------------------------

; Textos del menú contextual (por defecto en español)
Procedure RadSetEditMenuText(Undo$, Cut$, Copy$, Paste$, Delete$, SelectAll$)
  EditMenuLabel(0) = Undo$
  EditMenuLabel(1) = Cut$
  EditMenuLabel(2) = Copy$
  EditMenuLabel(3) = Paste$
  EditMenuLabel(4) = Delete$
  EditMenuLabel(5) = SelectAll$
  If EditMenu <> -1 And RadIsMenu(EditMenu)
    RadFreeMenu(EditMenu)
  EndIf
  EditMenu = -1
EndProcedure

; Texto de sugerencia que se ve con el campo vacío
Procedure RadSetGadgetPlaceholder(Gadget, Text$)
  Protected *g.RadGadget = GetRad(Gadget), *e.RadEdit
  If *g And *g\Edit
    *e = *g\Edit
    *e\Placeholder$ = Text$
    Redraw(*g)
  EndIf
EndProcedure
