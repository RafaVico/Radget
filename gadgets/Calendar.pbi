;==============================================================================
; Radget - RadCalendarGadget
;------------------------------------------------------------------------------
; RadCalendarGadget(#Gadget, x, y, Ancho, Alto [, Fecha [, Flags]])
;   Fecha: valor de Date() (0 = hoy). #PB_Calendar_Borderless: sin borde.
; Estado: Get/SetGadgetState = fecha elegida (a las 00:00:00).
; Atributos: #PB_Calendar_Minimum, #PB_Calendar_Maximum (0 = sin límite).
; Elementos: SetGadgetItemState(#G, Fecha, #RadCalendar_Marked / #RadCalendar_Normal)
;   marca un día con un punto bajo el número. PureBasic quitó #PB_Calendar_Bold
;   en la 6.1x, así que las constantes son propias: #RadCalendar_Marked / _Normal.
; Ratón: flechas de mes, clic en un día (también de los meses vecinos), rueda
;   cambia de mes.
; Teclado: flechas (día / semana), RePág/AvPág (mes), Inicio/Fin (día 1 / último).
; Eventos: #PB_EventType_Change al elegir un día con el ratón o el teclado.
; Textos: RadSetCalendarText(Meses$, Días$) con listas separadas por comas
;   (días empezando por domingo, como DayOfWeek()). Por defecto en español.
; RadSetCalendarFirstDay(Día): primer día de la semana (0 = domingo, 1 = lunes,
;   por defecto 1).
;==============================================================================

Global Dim CalMonthName$(11)
Global Dim CalDayName$(6)
Global CalFirstDay.i = 1

Procedure CalSetTexts(Months$, Days$)
  Protected i
  For i = 0 To 11
    If StringField(Months$, i + 1, ",") <> "" : CalMonthName$(i) = Trim(StringField(Months$, i + 1, ",")) : EndIf
  Next
  For i = 0 To 6
    If StringField(Days$, i + 1, ",") <> "" : CalDayName$(i) = Trim(StringField(Days$, i + 1, ",")) : EndIf
  Next
EndProcedure

CalSetTexts("Enero,Febrero,Marzo,Abril,Mayo,Junio,Julio,Agosto,Septiembre,Octubre,Noviembre,Diciembre", "D,L,M,X,J,V,S")

Prototype ProtoCalPick(*owner, Date.q)   ; modo desplegable (DateGadget): día elegido

Structure RadCalendar Extends RadGadget
  Sel.q               ; fecha elegida (00:00)
  ViewY.i             ; mes que se ve
  ViewM.i
  MinDate.q           ; 0 = sin límite
  MaxDate.q
  HoverCell.i         ; 0..41, -1 = ninguna
  HoverPart.i         ; 1 = mes anterior, 2 = siguiente
  PressPart.i
  Map Bold.i()        ; Str(fecha) -> marcado
  PopupMode.i
  Pick.ProtoCalPick
EndStructure

Structure CalGeom
  Pad.d
  HeadH.d
  WeekH.d
  CellW.d
  CellH.d
  Top.d               ; y de la primera fila de días
EndStructure

#CalPart_Prev = 1
#CalPart_Next = 2

;--- Fechas ----------------------------------------------------------------------

Procedure.q CalDay(Date.q)
  ProcedureReturn Date(Year(Date), Month(Date), Day(Date), 0, 0, 0)
EndProcedure

Procedure.q CalToday()
  ProcedureReturn CalDay(Date())
EndProcedure

; Fecha de la celda k (0..41) del mes que se ve
Procedure.q CalCellDate(*g.RadCalendar, k)
  Protected First.q = Date(*g\ViewY, *g\ViewM, 1, 0, 0, 0), Offset
  Offset = (DayOfWeek(First) - CalFirstDay + 7) % 7
  ProcedureReturn AddDate(First, #PB_Date_Day, k - Offset)
EndProcedure

Procedure.i CalInRange(*g.RadCalendar, Date.q)
  If *g\MinDate And Date < CalDay(*g\MinDate) : ProcedureReturn #False : EndIf
  If *g\MaxDate And Date > CalDay(*g\MaxDate) : ProcedureReturn #False : EndIf
  ProcedureReturn #True
EndProcedure

Procedure.q CalClamp(*g.RadCalendar, Date.q)
  If *g\MinDate And Date < CalDay(*g\MinDate) : Date = CalDay(*g\MinDate) : EndIf
  If *g\MaxDate And Date > CalDay(*g\MaxDate) : Date = CalDay(*g\MaxDate) : EndIf
  ProcedureReturn Date
EndProcedure

Procedure CalShowMonth(*g.RadCalendar, y, m)
  While m < 1 : m + 12 : y - 1 : Wend
  While m > 12 : m - 12 : y + 1 : Wend
  *g\ViewY = y : *g\ViewM = m
EndProcedure

;--- Geometría y dibujo ----------------------------------------------------------------

Procedure CalGeometry(*g.RadCalendar, *t.RadTheme, *s.CalGeom)
  Protected lh.d = GadgetLineHeight(*g, *t)
  *s\Pad   = 6
  *s\HeadH = Round(lh + 14, #PB_Round_Nearest)
  *s\WeekH = Round(lh + 6, #PB_Round_Nearest)
  *s\CellW = (*g\Width - *s\Pad - *s\Pad) / 7
  *s\Top   = *s\Pad + *s\HeadH + *s\WeekH
  *s\CellH = MaxD((*g\Height - *s\Top - *s\Pad) / 6, 1)
EndProcedure

Procedure CalendarDraw(*g.RadCalendar, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g), s.CalGeom, k, Date.q, Today.q = CalToday()
  Protected bw.d = *t\Value[#RadValue_BorderWidth], BorderWidth.d = bw, r.d = *t\Value[#RadValue_Radius]
  Protected Field, Border, Text, Muted, Accent, Color, x.d, y.d, cx.d, cy.d, rr.d, InMonth, InRange, i, d
  Protected Col, RowN

  If *g\PopupMode : r = 0 : EndIf     ; desplegable: ventana rectangular (no hay transparencia)
  CalGeometry(*g, *t, @s)
  DrawBackground(ParentBack(*g), Width, Height)
  If *g\Disabled
    Field = *t\Color[#RadColor_ControlDisabled] : Border = *t\Color[#RadColor_BorderDisabled]
    Text = *t\Color[#RadColor_TextDisabled] : Muted = Text : Accent = *t\Color[#RadColor_BorderDisabled]
  Else
    Field = *t\Color[#RadColor_Field]
    If *g\BackColor <> -1 : Field = *g\BackColor : EndIf
    If *g\Focused And *g\PopupMode = #False
      Border = *t\Color[#RadColor_FocusRing]
    Else
      Border = *t\Color[#RadColor_Border]
    EndIf
    Text = GadgetTextColor(*g, *t) : Muted = *t\Color[#RadColor_TextMuted] : Accent = *t\Color[#RadColor_Accent]
  EndIf
  If *g\Flags & #PB_Calendar_Borderless
    DrawBackground(Field, Width, Height)
  Else
    DrawRoundBox(0, 0, Width, Height, r, Field, Border, BorderWidth)
  EndIf

  ApplyFont(*g, *t)
  ; cabecera: < Mes Año >
  For i = #CalPart_Prev To #CalPart_Next
    If i = #CalPart_Prev : cx = s\Pad + s\HeadH / 2 : Else : cx = Width - s\Pad - s\HeadH / 2 : EndIf
    cy = s\Pad + s\HeadH / 2
    If ShapePass() And *g\Disabled = #False And (*g\HoverPart = i Or *g\PressPart = i)
      If *g\PressPart = i : VectorSourceColor(*t\Color[#RadColor_ControlPressed]) : Else : VectorSourceColor(*t\Color[#RadColor_ControlHover]) : EndIf
      AddPathCircle(cx, cy, s\HeadH * 0.4)
      FillPath()
    EndIf
    If i = #CalPart_Prev
      DrawChevron(cx, cy, 4, #RadDir_Left, Text)
    Else
      DrawChevron(cx, cy, 4, #RadDir_Right, Text)
    EndIf
  Next
  DrawTextBox(CalMonthName$(*g\ViewM - 1) + " " + Str(*g\ViewY), s\Pad + s\HeadH, s\Pad, Width - 2 * (s\Pad + s\HeadH), s\HeadH, #RadAlign_Center, Text)

  ; días de la semana
  For i = 0 To 6
    d = (CalFirstDay + i) % 7
    DrawTextBox(CalDayName$(d), s\Pad + i * s\CellW, s\Pad + s\HeadH, s\CellW, s\WeekH, #RadAlign_Center, Muted)
  Next

  ; días
  rr = MaxD(MinD(s\CellW, s\CellH) / 2 - 2, 4)
  For k = 0 To 41
    Date = CalCellDate(*g, k)
    Col = k % 7 : RowN = (k - Col) / 7
    x = s\Pad + Col * s\CellW
    y = s\Top + RowN * s\CellH
    cx = x + s\CellW / 2 : cy = y + s\CellH / 2
    InMonth = Bool(Month(Date) = *g\ViewM)
    InRange = CalInRange(*g, Date)
    If ShapePass()
      If Date = *g\Sel
        VectorSourceColor(Accent)
        AddPathCircle(cx, cy, rr) : FillPath()
      Else
        If k = *g\HoverCell And InRange And *g\Disabled = #False
          VectorSourceColor(*t\Color[#RadColor_ControlHover])
          AddPathCircle(cx, cy, rr) : FillPath()
        EndIf
        If Date = Today
          VectorSourceColor(Accent)
          AddPathCircle(cx, cy, rr - 0.75) : StrokePath(1.5)
        EndIf
      EndIf
      If FindMapElement(*g\Bold(), Str(Date)) And InMonth
        If Date = *g\Sel : VectorSourceColor(*t\Color[#RadColor_AccentText]) : Else : VectorSourceColor(Accent) : EndIf
        AddPathCircle(cx, cy + rr * 0.62, 1.6) : FillPath()
      EndIf
    EndIf
    If *g\Disabled Or InRange = #False
      Color = *t\Color[#RadColor_TextDisabled]
    ElseIf Date = *g\Sel
      Color = *t\Color[#RadColor_AccentText]
    ElseIf InMonth
      Color = Text
    Else
      Color = Muted
    EndIf
    DrawTextBox(Str(Day(Date)), x, y, s\CellW, s\CellH, #RadAlign_Center, Color)
  Next
EndProcedure

;--- Eventos -----------------------------------------------------------------------

; Parte bajo el ratón: devuelve #CalPart_* o 0, y la celda en *Cell (-1 si ninguna)
Procedure.i CalHit(*g.RadCalendar, *Cell.Integer)
  Protected *t.RadTheme = ThemeOf(*g), s.CalGeom, mx.d = CanvasMouseX(*g), my.d = CanvasMouseY(*g), c, r
  CalGeometry(*g, *t, @s)
  *Cell\i = -1
  If MouseInside(*g) = #False : ProcedureReturn 0 : EndIf
  If my >= s\Pad And my < s\Pad + s\HeadH
    If mx < s\Pad + s\HeadH : ProcedureReturn #CalPart_Prev : EndIf
    If mx >= *g\Width - s\Pad - s\HeadH : ProcedureReturn #CalPart_Next : EndIf
    ProcedureReturn 0
  EndIf
  If my >= s\Top And mx >= s\Pad
    c = Round((mx - s\Pad) / s\CellW, #PB_Round_Down)
    r = Round((my - s\Top) / s\CellH, #PB_Round_Down)
    If c >= 0 And c < 7 And r >= 0 And r < 6 : *Cell\i = r * 7 + c : EndIf
  EndIf
  ProcedureReturn 0
EndProcedure

; Elige un día; Notify: Change (y Pick en el desplegable)
Procedure CalSelect(*g.RadCalendar, Date.q, Notify)
  Date = CalClamp(*g, CalDay(Date))
  If Year(Date) <> *g\ViewY Or Month(Date) <> *g\ViewM : CalShowMonth(*g, Year(Date), Month(Date)) : EndIf
  If Date <> *g\Sel
    *g\Sel = Date
    *g\State = Date
    If Notify And *g\PopupMode = #False : PostGadgetEvent(*g, #PB_EventType_Change) : EndIf
  EndIf
  Redraw(*g)
EndProcedure

; Teclado (también lo usa el DateGadget con el calendario desplegado)
Procedure CalKey(*g.RadCalendar, Key)
  Protected Date.q = *g\Sel
  If Date = 0 : Date = CalToday() : EndIf
  Select Key
    Case #PB_Shortcut_Left     : CalSelect(*g, AddDate(Date, #PB_Date_Day, -1), #True)
    Case #PB_Shortcut_Right    : CalSelect(*g, AddDate(Date, #PB_Date_Day, 1), #True)
    Case #PB_Shortcut_Up       : CalSelect(*g, AddDate(Date, #PB_Date_Day, -7), #True)
    Case #PB_Shortcut_Down     : CalSelect(*g, AddDate(Date, #PB_Date_Day, 7), #True)
    Case #PB_Shortcut_PageUp   : CalSelect(*g, AddDate(Date, #PB_Date_Month, -1), #True)
    Case #PB_Shortcut_PageDown : CalSelect(*g, AddDate(Date, #PB_Date_Month, 1), #True)
    Case #PB_Shortcut_Home     : CalSelect(*g, Date(Year(Date), Month(Date), 1, 0, 0, 0), #True)
    Case #PB_Shortcut_End      : CalSelect(*g, AddDate(AddDate(Date(Year(Date), Month(Date), 1, 0, 0, 0), #PB_Date_Month, 1), #PB_Date_Day, -1), #True)
    Case #PB_Shortcut_Return, #PB_Shortcut_Space
      If *g\PopupMode And *g\Pick And *g\Owner : *g\Pick(*g\Owner, *g\Sel) : EndIf
  EndSelect
EndProcedure

Procedure.i CalendarFilter(*g.RadCalendar, Type)
  If IsRadPosted() And Type = #PB_EventType_Change : ProcedureReturn Type : EndIf
  ProcedureReturn #RadEventType_Ignored
EndProcedure

Procedure CalendarEvent(*g.RadCalendar, Type)
  Protected Cell.Integer, Part, Date.q
  Select Type
    Case #PB_EventType_MouseMove
      Part = CalHit(*g, @Cell)
      If Part <> *g\HoverPart Or Cell\i <> *g\HoverCell
        *g\HoverPart = Part : *g\HoverCell = Cell\i : Redraw(*g)
      EndIf

    Case #PB_EventType_MouseLeave
      *g\HoverPart = 0 : *g\HoverCell = -1 : Redraw(*g)

    Case #PB_EventType_LeftButtonDown
      If *g\Focused = #False And *g\PopupMode = #False : SetActiveGadget(*g\Gadget) : EndIf
      Part = CalHit(*g, @Cell)
      *g\PressPart = Part
      If Part = #CalPart_Prev
        CalShowMonth(*g, *g\ViewY, *g\ViewM - 1)
      ElseIf Part = #CalPart_Next
        CalShowMonth(*g, *g\ViewY, *g\ViewM + 1)
      ElseIf Cell\i >= 0
        Date = CalCellDate(*g, Cell\i)
        If CalInRange(*g, Date)
          CalSelect(*g, Date, #True)
          If *g\PopupMode And *g\Pick And *g\Owner : *g\Pick(*g\Owner, *g\Sel) : EndIf
        EndIf
      EndIf
      Redraw(*g)

    Case #PB_EventType_LeftButtonUp
      *g\PressPart = 0 : Redraw(*g)

    Case #PB_EventType_MouseWheel
      If GetGadgetAttribute(*g\Gadget, #PB_Canvas_WheelDelta) > 0
        CalShowMonth(*g, *g\ViewY, *g\ViewM - 1)
      Else
        CalShowMonth(*g, *g\ViewY, *g\ViewM + 1)
      EndIf
      CalHit(*g, @Cell) : *g\HoverCell = Cell\i
      Redraw(*g)

    Case #PB_EventType_KeyDown
      CalKey(*g, GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key))
  EndSelect
EndProcedure

;--- Métodos ---------------------------------------------------------------------------

Procedure CalendarSetState(*g.RadCalendar, State)
  Protected Date.q = State
  If Date = 0 : Date = CalToday() : EndIf
  Date = CalClamp(*g, CalDay(Date))
  *g\Sel = Date : *g\State = Date
  CalShowMonth(*g, Year(Date), Month(Date))
EndProcedure

Procedure.i CalendarGetState(*g.RadCalendar)
  ProcedureReturn *g\Sel
EndProcedure

Procedure CalendarSetAttribute(*g.RadCalendar, Attribute, Value)
  Select Attribute
    Case #PB_Calendar_Minimum : *g\MinDate = Value
    Case #PB_Calendar_Maximum : *g\MaxDate = Value
  EndSelect
  CalendarSetState(*g, *g\Sel)
EndProcedure

Procedure.i CalendarGetAttribute(*g.RadCalendar, Attribute)
  Select Attribute
    Case #PB_Calendar_Minimum : ProcedureReturn *g\MinDate
    Case #PB_Calendar_Maximum : ProcedureReturn *g\MaxDate
  EndSelect
  ProcedureReturn 0
EndProcedure

; Item = fecha
Procedure CalendarSetItemState(*g.RadCalendar, Item, State)
  Protected Key$ = Str(CalDay(Item))
  If State & #RadCalendar_Marked
    *g\Bold(Key$) = #True
  ElseIf FindMapElement(*g\Bold(), Key$)
    DeleteMapElement(*g\Bold())
  EndIf
EndProcedure

Procedure.i CalendarGetItemState(*g.RadCalendar, Item)
  If FindMapElement(*g\Bold(), Str(CalDay(Item))) : ProcedureReturn #RadCalendar_Marked : EndIf
  ProcedureReturn #RadCalendar_Normal
EndProcedure

Procedure.s CalendarGetText(*g.RadCalendar)
  ProcedureReturn FormatDate("%dd/%mm/%yyyy", *g\Sel)
EndProcedure

;--- API pública ---------------------------------------------------------------------------

Procedure RadSetCalendarText(Months$, Days$)
  CalSetTexts(Months$, Days$)
  RefreshAll()
EndProcedure

Procedure RadSetCalendarFirstDay(Day)
  CalFirstDay = ClampI(Day, 0, 6)
  RefreshAll()
EndProcedure

Procedure.i NewCalendar(Date.q, Flags)
  Protected *g.RadCalendar = AllocateStructure(RadCalendar)
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type         = #RadType_Calendar
  *g\Flags        = Flags
  *g\HoverCell    = -1
  *g\Focusable    = #True
  *g\Draw         = @CalendarDraw()
  *g\OnEvent      = @CalendarEvent()
  *g\Filter       = @CalendarFilter()
  *g\SetState     = @CalendarSetState()
  *g\GetState     = @CalendarGetState()
  *g\GetText      = @CalendarGetText()
  *g\SetAttribute = @CalendarSetAttribute()
  *g\GetAttribute = @CalendarGetAttribute()
  *g\SetItemState = @CalendarSetItemState()
  *g\GetItemState = @CalendarGetItemState()
  CalendarSetState(*g, Date)
  ProcedureReturn *g
EndProcedure

Procedure.i RadCalendarGadget(Gadget, x, y, Width, Height, Date = 0, Flags = 0)
  Protected *g.RadCalendar = NewCalendar(Date, Flags)
  If *g = 0 : ProcedureReturn 0 : EndIf
  ProcedureReturn CreateRad(*g, Gadget, x, y, Width, Height)
EndProcedure
