;==============================================================================
; Radget - RadDateGadget
;------------------------------------------------------------------------------
; RadDateGadget(#Gadget, x, y, Ancho, Alto [, Máscara$ [, Fecha [, Flags]]])
;   Máscara$ como FormatDate(): %yyyy, %yy, %mm, %dd, %hh, %ii, %ss
;   (por defecto "%dd/%mm/%yyyy"). Fecha = 0: ahora.
;   #PB_Date_UpDown    botones arriba/abajo en lugar del calendario desplegable
;   #PB_Date_CheckBox  casilla para dejar la fecha "sin valor"
;                      (GetGadgetState devuelve 0 si está desmarcada)
; Estado: Get/SetGadgetState = fecha. Texto: GetGadgetText = fecha con la máscara;
;   SetGadgetText la lee con la máscara (ParseDate).
; Atributos: #PB_Date_Minimum, #PB_Date_Maximum (0 = sin límite)
; Edición por partes (día, mes, año...): clic en una parte o Izquierda/Derecha
;   para elegirla; Arriba/Abajo y rueda la cambian; se pueden escribir los dígitos.
; Calendario: clic en el botón, Alt+Abajo o F4; en él, flechas / RePág / AvPág,
;   Intro elige, Escape cierra.
; Eventos: #PB_EventType_Change cada vez que cambia la fecha.
; Usa los eventos propios #PB_Event_FirstCustomValue + 60003 y + 60004.
; SetGadgetColor: FrontColor = texto, BackColor = fondo del campo
;==============================================================================

Structure RadDateSeg
  Kind.i              ; 0 = texto fijo; #PB_Date_Year ... (ver DateUnit)
  Text$               ; texto fijo
  Digits.i            ; cifras de la parte
  Short.i             ; %yy
  X.d                 ; posición y ancho (último dibujado)
  W.d
EndStructure

Structure RadDate Extends RadGadget
  Mask$
  Value.q
  MinDate.q
  MaxDate.q
  Checked.i
  List Segs.RadDateSeg()
  Active.i            ; parte activa (índice en Segs), -1 = ninguna
  Typed$              ; cifras escritas en la parte activa
  HoverPart.i         ; 1 = botón / arriba, 2 = abajo, 3 = casilla
  PressPart.i
EndStructure

#DatePart_Button = 1
#DatePart_Down   = 2
#DatePart_Check  = 3

Enumeration DateKind 1
  #DateKind_Year
  #DateKind_Month
  #DateKind_Day
  #DateKind_Hour
  #DateKind_Minute
  #DateKind_Second
EndEnumeration

#RadEvent_DatePopupCheck = #PB_Event_FirstCustomValue + 60003
#RadEvent_DatePopupClose = #PB_Event_FirstCustomValue + 60004

Global *DatePopupOwner.RadDate, *DatePopupCal.RadCalendar
Global DatePopupWindow.i = -1, DatePopupCalGadget.i = -1, DatePopupParent.i = -1
Global DatePopupOwnerWindow.i = -1, DatePopupPicked.q, DatePopupClosing.i
Global DatePopupClosedGadget.i = -1, DatePopupClosedTime.i

; #True si está abierta la lista de un ComboBox o el calendario de un Date
; (ventanas sin borde propias). Sirve al programa para no quitarles el foco,
; por ejemplo capturando el ratón mientras están abiertas.
; Las ventanas de los desplegables no se cierran, solo se ocultan: lo que
; dice si hay uno abierto es su dueño
Procedure.i RadPopupOpen()
  ProcedureReturn Bool(*PopupCombo Or *DatePopupOwner)
EndProcedure

Declare DateClose(Picked)

;--- Máscara y partes -------------------------------------------------------------

Procedure DateParseMask(*g.RadDate)
  Protected m$ = *g\Mask$, i = 1, n = Len(m$), Lit$, Kind, Digits, Short, Tok$
  ClearList(*g\Segs())
  While i <= n
    Kind = 0 : Tok$ = ""
    If Mid(m$, i, 1) = "%"
      Select LCase(Mid(m$, i + 1, 4))
        Case "yyyy" : Kind = #DateKind_Year : Digits = 4 : Short = #False : Tok$ = Mid(m$, i, 5)
      EndSelect
      If Kind = 0
        Select LCase(Mid(m$, i + 1, 2))
          Case "yy" : Kind = #DateKind_Year   : Digits = 2 : Short = #True
          Case "mm" : Kind = #DateKind_Month  : Digits = 2 : Short = #False
          Case "dd" : Kind = #DateKind_Day    : Digits = 2 : Short = #False
          Case "hh" : Kind = #DateKind_Hour   : Digits = 2 : Short = #False
          Case "ii" : Kind = #DateKind_Minute : Digits = 2 : Short = #False
          Case "ss" : Kind = #DateKind_Second : Digits = 2 : Short = #False
        EndSelect
        If Kind : Tok$ = Mid(m$, i, 3) : EndIf
      EndIf
    EndIf
    If Kind
      If Lit$ <> ""
        AddElement(*g\Segs()) : *g\Segs()\Text$ = Lit$ : Lit$ = ""
      EndIf
      AddElement(*g\Segs())
      *g\Segs()\Kind = Kind : *g\Segs()\Digits = Digits : *g\Segs()\Short = Short
      i = i + Len(Tok$)
    Else
      Lit$ = Lit$ + Mid(m$, i, 1)
      i + 1
    EndIf
  Wend
  If Lit$ <> "" : AddElement(*g\Segs()) : *g\Segs()\Text$ = Lit$ : EndIf
EndProcedure

Procedure.i DateFieldValue(Date.q, Kind)
  Select Kind
    Case #DateKind_Year   : ProcedureReturn Year(Date)
    Case #DateKind_Month  : ProcedureReturn Month(Date)
    Case #DateKind_Day    : ProcedureReturn Day(Date)
    Case #DateKind_Hour   : ProcedureReturn Hour(Date)
    Case #DateKind_Minute : ProcedureReturn Minute(Date)
    Case #DateKind_Second : ProcedureReturn Second(Date)
  EndSelect
  ProcedureReturn 0
EndProcedure

Procedure.s DateSegText(*g.RadDate, *s.RadDateSeg)
  Protected v
  If *s\Kind = 0 : ProcedureReturn *s\Text$ : EndIf
  v = DateFieldValue(*g\Value, *s\Kind)
  If *s\Short : v = v % 100 : EndIf
  ProcedureReturn RSet(Str(v), *s\Digits, "0")
EndProcedure

Procedure.i DateUnit(Kind)
  Select Kind
    Case #DateKind_Year   : ProcedureReturn #PB_Date_Year
    Case #DateKind_Month  : ProcedureReturn #PB_Date_Month
    Case #DateKind_Day    : ProcedureReturn #PB_Date_Day
    Case #DateKind_Hour   : ProcedureReturn #PB_Date_Hour
    Case #DateKind_Minute : ProcedureReturn #PB_Date_Minute
  EndSelect
  ProcedureReturn #PB_Date_Second
EndProcedure

Procedure.q DateClamp(*g.RadDate, Date.q)
  If *g\MinDate And Date < *g\MinDate : Date = *g\MinDate : EndIf
  If *g\MaxDate And Date > *g\MaxDate : Date = *g\MaxDate : EndIf
  ProcedureReturn Date
EndProcedure

; Fecha con una parte cambiada (el día se ajusta al último del mes si hace falta)
Procedure.q DateWithField(Date.q, Kind, v)
  Protected y = Year(Date), m = Month(Date), d = Day(Date), h = Hour(Date), i = Minute(Date), s = Second(Date), Last
  Select Kind
    Case #DateKind_Year   : y = ClampI(v, 1601, 9999)
    Case #DateKind_Month  : m = ClampI(v, 1, 12)
    Case #DateKind_Day    : d = ClampI(v, 1, 31)
    Case #DateKind_Hour   : h = ClampI(v, 0, 23)
    Case #DateKind_Minute : i = ClampI(v, 0, 59)
    Case #DateKind_Second : s = ClampI(v, 0, 59)
  EndSelect
  Last = Day(AddDate(AddDate(Date(y, m, 1, 0, 0, 0), #PB_Date_Month, 1), #PB_Date_Day, -1))
  If d > Last : d = Last : EndIf
  ProcedureReturn Date(y, m, d, h, i, s)
EndProcedure

Procedure.i DateFieldMax(Kind)
  Select Kind
    Case #DateKind_Year   : ProcedureReturn 9999
    Case #DateKind_Month  : ProcedureReturn 12
    Case #DateKind_Day    : ProcedureReturn 31
    Case #DateKind_Hour   : ProcedureReturn 23
  EndSelect
  ProcedureReturn 59
EndProcedure

; Cambia el valor; Notify: Change si cambia
Procedure DateSetValue(*g.RadDate, Date.q, Notify)
  Date = DateClamp(*g, Date)
  If Date <> *g\Value
    *g\Value = Date
    If Notify : PostGadgetEvent(*g, #PB_EventType_Change) : EndIf
  EndIf
EndProcedure

; Índice de la parte editable siguiente / anterior a From (-1 si no hay)
Procedure.i DateNextSeg(*g.RadDate, From, Dir)
  Protected i = From + Dir, n = ListSize(*g\Segs())
  While i >= 0 And i < n
    SelectElement(*g\Segs(), i)
    If *g\Segs()\Kind : ProcedureReturn i : EndIf
    i + Dir
  Wend
  ProcedureReturn -1
EndProcedure

Procedure DateActivate(*g.RadDate, Seg)
  If Seg >= 0 : *g\Active = Seg : EndIf
  *g\Typed$ = ""
EndProcedure

Procedure DateStep(*g.RadDate, Dir)
  Protected Kind
  If *g\Active < 0 : *g\Active = DateNextSeg(*g, -1, 1) : EndIf
  If *g\Active < 0 Or SelectElement(*g\Segs(), *g\Active) = 0 : ProcedureReturn : EndIf
  Kind = *g\Segs()\Kind
  *g\Typed$ = ""
  If *g\Checked = #False : *g\Checked = #True : EndIf
  DateSetValue(*g, AddDate(*g\Value, DateUnit(Kind), Dir), #True)
  Redraw(*g)
EndProcedure

; Cifra escrita en la parte activa
Procedure DateTypeDigit(*g.RadDate, c$)
  Protected *s.RadDateSeg, v
  If *g\Active < 0 Or SelectElement(*g\Segs(), *g\Active) = 0 : ProcedureReturn : EndIf
  *s = @*g\Segs()
  *g\Typed$ = *g\Typed$ + c$
  v = Val(*g\Typed$)
  If *s\Short : v = 2000 + v : EndIf
  If *g\Checked = #False : *g\Checked = #True : EndIf
  If *s\Kind = #DateKind_Year And *s\Short = #False And Len(*g\Typed$) < 4
    ; el año se aplica al completar las 4 cifras
  Else
    DateSetValue(*g, DateWithField(*g\Value, *s\Kind, v), #True)
  EndIf
  ; parte completa, o ninguna cifra más cabría: pasar a la siguiente
  If Len(*g\Typed$) >= *s\Digits Or Val(*g\Typed$) * 10 > DateFieldMax(*s\Kind)
    If DateNextSeg(*g, *g\Active, 1) >= 0 : *g\Active = DateNextSeg(*g, *g\Active, 1) : EndIf
    *g\Typed$ = ""
  EndIf
  Redraw(*g)
EndProcedure

;--- Dibujo --------------------------------------------------------------------------

Procedure.d DateButtonWidth(*g.RadDate)
  ProcedureReturn MinD(MaxD(*g\Height, 20), *g\Width / 2)
EndProcedure

Procedure.d DateCheckSize(*g.RadDate, *t.RadTheme)
  ProcedureReturn MinD(Round(GadgetLineHeight(*g, *t) * 0.85, #PB_Round_Nearest), *g\Height - 8)
EndProcedure

Procedure DateDraw(*g.RadDate, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g), B.d = DateButtonWidth(*g), bw.d = *t\Value[#RadValue_BorderWidth], BorderWidth.d = bw
  Protected r.d = *t\Value[#RadValue_Radius], PadX.d = *t\Value[#RadValue_PaddingX] * 0.7
  Protected Field, Border, Text, Arrow, x.d, s$, i, cs.d, Open = Bool(*DatePopupOwner = *g), h2.d, Part, y0.d
  Protected Accent = *t\Color[#RadColor_Accent]

  DrawBackground(ParentBack(*g), Width, Height)
  If *g\Disabled
    Field = *t\Color[#RadColor_ControlDisabled] : Border = *t\Color[#RadColor_BorderDisabled]
    Text = *t\Color[#RadColor_TextDisabled] : Arrow = Text : Accent = Border
  Else
    Field = *t\Color[#RadColor_Field]
    If *g\BackColor <> -1 : Field = *g\BackColor : EndIf
    If *g\Focused Or Open
      Border = *t\Color[#RadColor_FocusRing] : BorderWidth = *t\Value[#RadValue_FocusWidth]
    ElseIf *g\Hover
      Border = *t\Color[#RadColor_BorderHover]
    Else
      Border = *t\Color[#RadColor_Border]
    EndIf
    Text = GadgetTextColor(*g, *t) : Arrow = *t\Color[#RadColor_Text]
    If *g\Checked = #False : Text = *t\Color[#RadColor_TextMuted] : EndIf
  EndIf
  DrawRoundBox(0, 0, Width, Height, r, Field, Border, BorderWidth)

  ; botón: calendario o arriba/abajo
  If *g\Flags & #PB_Date_UpDown
    h2 = (Height - 2 * BorderWidth) / 2
    For i = 1 To 2
      If i = 1 : Part = #DatePart_Button : y0 = BorderWidth : Else : Part = #DatePart_Down : y0 = BorderWidth + h2 : EndIf
      If ShapePass() And *g\Disabled = #False And (*g\PressPart = Part Or *g\HoverPart = Part)
        If *g\PressPart = Part : VectorSourceColor(*t\Color[#RadColor_ControlPressed]) : Else : VectorSourceColor(*t\Color[#RadColor_ControlHover]) : EndIf
        PathRoundBox(Width - B, y0 + 1, B - BorderWidth - 1, h2 - 2, MinD(r, 3))
        FillPath()
      EndIf
      If i = 1
        DrawChevron(Width - B / 2, y0 + h2 / 2 + 0.5, MinD(B * 0.2, h2 * 0.35), #RadDir_Up, Arrow)
      Else
        DrawChevron(Width - B / 2, y0 + h2 / 2 - 0.5, MinD(B * 0.2, h2 * 0.35), #RadDir_Down, Arrow)
      EndIf
    Next
  Else
    If ShapePass() And *g\Disabled = #False And (*g\HoverPart = #DatePart_Button Or Open)
      VectorSourceColor(*t\Color[#RadColor_ControlHover])
      PathRoundBox(Width - B + 2, BorderWidth + 2, B - BorderWidth - 4, Height - 2 * BorderWidth - 4, MinD(r, 4))
      FillPath()
    EndIf
    If Open
      DrawChevron(Width - B / 2, Height / 2, MinD(B * 0.16, 5), #RadDir_Up, Arrow)
    Else
      DrawChevron(Width - B / 2, Height / 2, MinD(B * 0.16, 5), #RadDir_Down, Arrow)
    EndIf
  EndIf

  ; casilla
  x = PadX
  If *g\Flags & #PB_Date_CheckBox
    cs = DateCheckSize(*g, *t)
    If *g\Checked
      DrawRoundBox(x, (Height - cs) / 2, cs, cs, MinD(r, cs / 4), Accent, Accent, 1)
      DrawCheckMark(x, (Height - cs) / 2, cs, *t\Color[#RadColor_AccentText])
    Else
      DrawRoundBox(x, (Height - cs) / 2, cs, cs, MinD(r, cs / 4), Field, *t\Color[#RadColor_BorderHover], 1)
    EndIf
    x = x + cs + 6
  EndIf

  ; partes
  ApplyFont(*g, *t)
  i = 0
  ForEach *g\Segs()
    s$ = DateSegText(*g, @*g\Segs())
    *g\Segs()\X = x
    *g\Segs()\W = TextW(s$)
    If i = *g\Active And *g\Segs()\Kind And *g\Focused And *g\Disabled = #False
      If ShapePass()
        VectorSourceColor(Accent)
        PathRoundBox(x - 1.5, Height / 2 - LineHeight() / 2 - 1, *g\Segs()\W + 3, LineHeight() + 2, 3)
        FillPath()
      EndIf
      DrawTextAt(s$, x, (Height - LineHeight()) / 2, *t\Color[#RadColor_AccentText])
    Else
      DrawTextAt(s$, x, (Height - LineHeight()) / 2, Text)
    EndIf
    x = x + *g\Segs()\W
    i + 1
  Next
EndProcedure

;--- Desplegable (calendario) ---------------------------------------------------------

Procedure DatePick(*g.RadDate, Date.q)
  DatePopupPicked = Date
  PostEvent(#RadEvent_DatePopupClose)
EndProcedure

Procedure DatePopupCloseHandler()
  If *DatePopupOwner
    If DatePopupPicked : DateClose(#True) : Else : DateClose(#False) : EndIf
  EndIf
EndProcedure

Procedure DatePopupCheckHandler()
  Protected *g.RadDate = *DatePopupOwner, Active
  If *g = 0 : ProcedureReturn : EndIf
  Active = GetActiveWindow()
  If Active = DatePopupWindow : ProcedureReturn : EndIf
  If IsWindow(DatePopupWindow) And WindowMouseX(DatePopupWindow) >= 0 And WindowMouseY(DatePopupWindow) >= 0 : ProcedureReturn : EndIf
  If Active = DatePopupParent And GetActiveGadget() = *g\Gadget : ProcedureReturn : EndIf
  DateClose(#False)
EndProcedure

Procedure DatePopupWindowEvent()
  PostEvent(#RadEvent_DatePopupCheck)
EndProcedure

; macOS: el primer clic en el calendario desplegable solo activa su ventana
Procedure DatePopupMacFirstClick()
  If *DatePopupOwner And *DatePopupCal
    PopupFirstClick(DatePopupWindow, *DatePopupCal)
  EndIf
EndProcedure

Procedure DatePopupParentEvent()
  If *DatePopupOwner
    DatePopupPicked = 0
    PostEvent(#RadEvent_DatePopupClose)
  EndIf
EndProcedure

BindEvent(#RadEvent_DatePopupCheck, @DatePopupCheckHandler())
BindEvent(#RadEvent_DatePopupClose, @DatePopupCloseHandler())

; Una sola ventana con un calendario, por ventana padre; se oculta al cerrar
Procedure.i DatePopupEnsure(*g.RadDate)
  Protected Old, Cal
  If IsWindow(DatePopupWindow) And DatePopupOwnerWindow = *g\Window And GetRad(DatePopupCalGadget)
    ProcedureReturn #True
  EndIf
  If GetRad(DatePopupCalGadget)
    If FindMapElement(Parts(), Str(DatePopupCalGadget)) : DeleteMapElement(Parts()) : EndIf
    RadFreeGadget(DatePopupCalGadget)
  EndIf
  If IsWindow(DatePopupWindow) : CloseWindow(DatePopupWindow) : EndIf
  DatePopupWindow = -1 : DatePopupCalGadget = -1 : *DatePopupCal = 0

  DatePopupWindow = OpenWindow(#PB_Any, 0, 0, 100, 100, "", #PB_Window_BorderLess | #PB_Window_Invisible | #PB_Window_NoActivate, WindowID(*g\Window))
  If DatePopupWindow = 0 : DatePopupWindow = -1 : ProcedureReturn #False : EndIf
  DatePopupOwnerWindow = *g\Window
  Old = UseGadgetList(WindowID(DatePopupWindow))
  Cal = RadCalendarGadget(#PB_Any, 0, 0, 100, 100)
  UseGadgetList(Old)
  *DatePopupCal = GetRad(Cal)
  If *DatePopupCal = 0
    CloseWindow(DatePopupWindow) : DatePopupWindow = -1
    ProcedureReturn #False
  EndIf
  DatePopupCalGadget = Cal
  *DatePopupCal\PopupMode = #True
  *DatePopupCal\Pick      = @DatePick()
  Parts(Str(Cal)) = *DatePopupCal
  ProcedureReturn #True
EndProcedure

Procedure DateOpen(*g.RadDate)
  Protected *t.RadTheme = ThemeOf(*g), w, h, sx, sy, ScreenH.d, lh.d
  If *g\Window = -1 Or IsWindow(*g\Window) = 0 : ProcedureReturn : EndIf
  If *DatePopupOwner : DateClose(#False) : EndIf
  If DatePopupEnsure(*g) = #False : ProcedureReturn : EndIf
  lh = GadgetLineHeight(*g, *t)
  w  = MaxI(Round(lh * 15, #PB_Round_Up), GadgetWidth(*g\Gadget))
  h  = Round(lh * 13.5, #PB_Round_Up)
  sx = GadgetX(*g\Gadget, #PB_Gadget_ScreenCoordinate)
  sy = GadgetY(*g\Gadget, #PB_Gadget_ScreenCoordinate) + GadgetHeight(*g\Gadget) + 2
  If ExamineDesktops()
    ScreenH = DesktopHeight(0) / DesktopResolutionY()
    If sy + h > ScreenH : sy = GadgetY(*g\Gadget, #PB_Gadget_ScreenCoordinate) - h - 2 : EndIf
  EndIf
  *DatePopupCal\Owner   = *g                ; tema y fuente del DateGadget
  *DatePopupCal\MinDate = *g\MinDate
  *DatePopupCal\MaxDate = *g\MaxDate
  CalendarSetState(*DatePopupCal, *g\Value)
  *DatePopupCal\HoverCell = -1
  SetWindowColor(DatePopupWindow, *t\Color[#RadColor_WindowBack] & $FFFFFF)
  ResizeWindow(DatePopupWindow, sx, sy, w, h)
  ResizeGadget(DatePopupCalGadget, 0, 0, w, h)

  *DatePopupOwner = *g
  DatePopupParent = *g\Window
  DatePopupPicked = 0
  Redraw(*DatePopupCal)
  HideWindow(DatePopupWindow, #False, #PB_Window_NoActivate)
  BindEvent(#PB_Event_DeactivateWindow, @DatePopupWindowEvent(), DatePopupWindow)
  BindEvent(#PB_Event_MoveWindow, @DatePopupParentEvent(), DatePopupParent)
  BindEvent(#PB_Event_SizeWindow, @DatePopupParentEvent(), DatePopupParent)
  BindEvent(#PB_Event_LeftClick, @DatePopupParentEvent(), DatePopupParent)
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    BindEvent(#PB_Event_ActivateWindow, @DatePopupMacFirstClick(), DatePopupWindow)
    BindEvent(#PB_Event_DeactivateWindow, @DatePopupMacFirstClick(), DatePopupParent)
  CompilerEndIf
  Redraw(*g)
EndProcedure

Procedure DateClose(Picked)
  Protected *g.RadDate = *DatePopupOwner, ParentActive, Date.q = DatePopupPicked
  If *g = 0 Or DatePopupClosing : ProcedureReturn : EndIf
  DatePopupClosing = #True
  UnbindEvent(#PB_Event_DeactivateWindow, @DatePopupWindowEvent(), DatePopupWindow)
  UnbindEvent(#PB_Event_MoveWindow, @DatePopupParentEvent(), DatePopupParent)
  UnbindEvent(#PB_Event_SizeWindow, @DatePopupParentEvent(), DatePopupParent)
  UnbindEvent(#PB_Event_LeftClick, @DatePopupParentEvent(), DatePopupParent)
  CompilerIf #PB_Compiler_OS = #PB_OS_MacOS
    UnbindEvent(#PB_Event_ActivateWindow, @DatePopupMacFirstClick(), DatePopupWindow)
    UnbindEvent(#PB_Event_DeactivateWindow, @DatePopupMacFirstClick(), DatePopupParent)
  CompilerEndIf
  *DatePopupOwner = 0
  ParentActive = Bool(GetActiveWindow() = DatePopupWindow)
  If IsWindow(DatePopupWindow) : HideWindow(DatePopupWindow, #True) : EndIf
  If *DatePopupCal : *DatePopupCal\Owner = 0 : EndIf
  DatePopupPicked = 0
  DatePopupClosedGadget = *g\Gadget
  DatePopupClosedTime   = ElapsedMilliseconds()
  If ParentActive Or Picked
    If IsWindow(*g\Window) : SetActiveWindow(*g\Window) : EndIf
    If IsGadget(*g\Gadget) : SetActiveGadget(*g\Gadget) : EndIf
  EndIf
  If Picked And Date
    ; se conserva la hora de la fecha anterior
    *g\Checked = #True
    DateSetValue(*g, Date(Year(Date), Month(Date), Day(Date), Hour(*g\Value), Minute(*g\Value), Second(*g\Value)), #True)
  EndIf
  Redraw(*g)
  DatePopupClosing = #False
EndProcedure

Procedure DateToggle(*g.RadDate)
  If *DatePopupOwner = *g
    DateClose(#False)
  ElseIf DatePopupClosedGadget <> *g\Gadget Or ElapsedMilliseconds() - DatePopupClosedTime > 200
    DateOpen(*g)
  EndIf
EndProcedure

;--- Eventos --------------------------------------------------------------------------

Procedure.i DateHit(*g.RadDate, *Seg.Integer)
  Protected *t.RadTheme = ThemeOf(*g), mx.d = CanvasMouseX(*g), my.d = CanvasMouseY(*g), B.d = DateButtonWidth(*g), i
  Protected PadX.d = *t\Value[#RadValue_PaddingX] * 0.7
  *Seg\i = -1
  If MouseInside(*g) = #False : ProcedureReturn 0 : EndIf
  If mx >= *g\Width - B
    If (*g\Flags & #PB_Date_UpDown) And my >= *g\Height / 2 : ProcedureReturn #DatePart_Down : EndIf
    ProcedureReturn #DatePart_Button
  EndIf
  If (*g\Flags & #PB_Date_CheckBox) And mx < PadX + DateCheckSize(*g, *t) + 4 : ProcedureReturn #DatePart_Check : EndIf
  ; parte más cercana
  ForEach *g\Segs()
    If *g\Segs()\Kind And mx < *g\Segs()\X + *g\Segs()\W + 2
      *Seg\i = i : ProcedureReturn 0
    EndIf
    i + 1
  Next
  *Seg\i = DateNextSeg(*g, ListSize(*g\Segs()), -1)
  ProcedureReturn 0
EndProcedure

Procedure.i DateFilter(*g.RadDate, Type)
  If IsRadPosted() And Type = #PB_EventType_Change : ProcedureReturn Type : EndIf
  ProcedureReturn #RadEventType_Ignored
EndProcedure

Procedure DateTimer(*g.RadDate)
  If *g\PressPart = #DatePart_Button And (*g\Flags & #PB_Date_UpDown) : DateStep(*g, 1) : EndIf
  If *g\PressPart = #DatePart_Down : DateStep(*g, -1) : EndIf
EndProcedure

Procedure DateEvent(*g.RadDate, Type)
  Protected Seg.Integer, Part, Key, Mods, Alt, c, Open = Bool(*DatePopupOwner = *g), NextSeg
  Select Type
    Case #PB_EventType_MouseEnter
      *g\Hover = #True : Redraw(*g)

    Case #PB_EventType_MouseLeave
      *g\Hover = #False : *g\HoverPart = 0 : Redraw(*g)

    Case #PB_EventType_MouseMove
      Part = DateHit(*g, @Seg)
      If Part <> *g\HoverPart : *g\HoverPart = Part : Redraw(*g) : EndIf

    Case #PB_EventType_LeftButtonDown
      If *g\Focused = #False : SetActiveGadget(*g\Gadget) : EndIf
      Part = DateHit(*g, @Seg)
      *g\PressPart = Part
      Select Part
        Case #DatePart_Button
          If *g\Flags & #PB_Date_UpDown
            DateStep(*g, 1) : StartRepeat(*g)
          Else
            DateToggle(*g)
          EndIf
        Case #DatePart_Down
          DateStep(*g, -1) : StartRepeat(*g)
        Case #DatePart_Check
          *g\Checked = Bool(*g\Checked = #False)
          PostGadgetEvent(*g, #PB_EventType_Change)
        Default
          If Seg\i >= 0 : DateActivate(*g, Seg\i) : EndIf
      EndSelect
      Redraw(*g)

    Case #PB_EventType_LeftButtonUp
      StopRepeat()
      *g\PressPart = 0 : Redraw(*g)

    Case #PB_EventType_MouseWheel
      If Open = #False
        If GetGadgetAttribute(*g\Gadget, #PB_Canvas_WheelDelta) > 0 : DateStep(*g, 1) : Else : DateStep(*g, -1) : EndIf
      EndIf

    Case #PB_EventType_KeyDown
      Key  = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
      Mods = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Modifiers)
      Alt  = Bool(Mods & #PB_Canvas_Alt)
      If Open And *DatePopupCal
        Select Key
          Case #PB_Shortcut_Escape, #PB_Shortcut_F4
            DateClose(#False)
          Case #PB_Shortcut_Up
            If Alt : DateClose(#False) : Else : CalKey(*DatePopupCal, Key) : EndIf
          Default
            CalKey(*DatePopupCal, Key)
        EndSelect
      Else
        Select Key
          Case #PB_Shortcut_Left
            NextSeg = DateNextSeg(*g, *g\Active, -1)
            If NextSeg >= 0 : DateActivate(*g, NextSeg) : Redraw(*g) : EndIf
          Case #PB_Shortcut_Right
            NextSeg = DateNextSeg(*g, *g\Active, 1)
            If NextSeg >= 0 : DateActivate(*g, NextSeg) : Redraw(*g) : EndIf
          Case #PB_Shortcut_Up
            DateStep(*g, 1)
          Case #PB_Shortcut_Down
            If Alt And (*g\Flags & #PB_Date_UpDown) = 0 : DateOpen(*g) : Else : DateStep(*g, -1) : EndIf
          Case #PB_Shortcut_F4
            If (*g\Flags & #PB_Date_UpDown) = 0 : DateOpen(*g) : EndIf
          Case #PB_Shortcut_Home
            DateActivate(*g, DateNextSeg(*g, -1, 1)) : Redraw(*g)
          Case #PB_Shortcut_End
            DateActivate(*g, DateNextSeg(*g, ListSize(*g\Segs()), -1)) : Redraw(*g)
          Case #PB_Shortcut_Space
            If *g\Flags & #PB_Date_CheckBox
              *g\Checked = Bool(*g\Checked = #False)
              PostGadgetEvent(*g, #PB_EventType_Change)
              Redraw(*g)
            EndIf
        EndSelect
      EndIf

    Case #PB_EventType_Input
      c = GetGadgetAttribute(*g\Gadget, #PB_Canvas_Input)
      If c >= '0' And c <= '9' And Open = #False : DateTypeDigit(*g, Chr(c)) : EndIf

    Case #PB_EventType_Focus
      If *g\Active < 0 : *g\Active = DateNextSeg(*g, -1, 1) : EndIf
      *g\Typed$ = ""
      Redraw(*g)

    Case #PB_EventType_LostFocus
      *g\Typed$ = ""
      If Open : PostEvent(#RadEvent_DatePopupCheck) : EndIf
      Redraw(*g)
  EndSelect
EndProcedure

;--- Métodos ---------------------------------------------------------------------------

Procedure DateSetState(*g.RadDate, State)
  If State = 0 And (*g\Flags & #PB_Date_CheckBox)
    *g\Checked = #False
  Else
    *g\Checked = #True
    *g\Value = DateClamp(*g, State)
  EndIf
EndProcedure

Procedure.i DateGetState(*g.RadDate)
  If (*g\Flags & #PB_Date_CheckBox) And *g\Checked = #False : ProcedureReturn 0 : EndIf
  ProcedureReturn *g\Value
EndProcedure

Procedure.s DateGetText(*g.RadDate)
  ProcedureReturn FormatDate(*g\Mask$, *g\Value)
EndProcedure

Procedure DateSetText(*g.RadDate, Text$)
  Protected d.q = ParseDate(*g\Mask$, Text$)
  If d <> -1 : *g\Value = DateClamp(*g, d) : *g\Checked = #True : EndIf
  *g\Text$ = ""
EndProcedure

Procedure DateSetAttribute(*g.RadDate, Attribute, Value)
  Select Attribute
    Case #PB_Date_Minimum : *g\MinDate = Value
    Case #PB_Date_Maximum : *g\MaxDate = Value
  EndSelect
  *g\Value = DateClamp(*g, *g\Value)
EndProcedure

Procedure.i DateGetAttribute(*g.RadDate, Attribute)
  Select Attribute
    Case #PB_Date_Minimum : ProcedureReturn *g\MinDate
    Case #PB_Date_Maximum : ProcedureReturn *g\MaxDate
  EndSelect
  ProcedureReturn 0
EndProcedure

Procedure DateFree(*g.RadDate)
  If *DatePopupOwner = *g : DateClose(#False) : EndIf
EndProcedure

Procedure.i RadDateGadget(Gadget, x, y, Width, Height, Mask$ = "", Date = 0, Flags = 0)
  Protected *g.RadDate = AllocateStructure(RadDate)
  If *g = 0 : ProcedureReturn 0 : EndIf
  If Mask$ = "" : Mask$ = "%dd/%mm/%yyyy" : EndIf
  If Date = 0 : Date = Date() : EndIf
  *g\Type         = #RadType_Date
  *g\Flags        = Flags
  *g\Mask$        = Mask$
  *g\Value        = Date
  *g\Checked      = #True
  *g\Active       = -1
  *g\Focusable    = #True
  DateParseMask(*g)
  *g\Draw         = @DateDraw()
  *g\OnEvent      = @DateEvent()
  *g\OnTimer      = @DateTimer()
  *g\Filter       = @DateFilter()
  *g\SetState     = @DateSetState()
  *g\GetState     = @DateGetState()
  *g\GetText      = @DateGetText()
  *g\SetText      = @DateSetText()
  *g\SetAttribute = @DateSetAttribute()
  *g\GetAttribute = @DateGetAttribute()
  *g\OnFree       = @DateFree()
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height)
EndProcedure
