;==============================================================================
; Radget - RadStringGadget
;------------------------------------------------------------------------------
; RadStringGadget(#Gadget, x, y, Ancho, Alto, Texto$ [, Flags])
;   #PB_String_Password    texto oculto
;   #PB_String_ReadOnly    solo lectura (se puede seleccionar y copiar)
;   #PB_String_Numeric     solo dígitos
;   #PB_String_UpperCase   convierte a mayúsculas
;   #PB_String_LowerCase   convierte a minúsculas
;   #PB_String_BorderLess  sin borde
;   Mejoras de Radget:
;   #RadString_ClearButton     botón × para borrar el contenido
;   #RadString_PasswordToggle  botón para ver/ocultar la contraseña
;   RadSetGadgetPlaceholder()  texto de sugerencia con el campo vacío
;   RadSetGadgetIcon()         icono a la izquierda (con #RadIcon_Tint toma el
;                              color del texto secundario)
; Atributos: #PB_String_MaximumLength
; Eventos: #PB_EventType_Change, #PB_EventType_Focus, #PB_EventType_LostFocus
; SetGadgetColor: FrontColor = texto, BackColor = fondo del campo
;==============================================================================

Structure RadString Extends RadGadget
  EditData.RadEdit
  HoverPart.i         ; 0 = texto, 1 = botón borrar, 2 = botón contraseña
  PressPart.i
EndStructure

#StringPart_Text   = 0
#StringPart_Clear  = 1
#StringPart_Reveal = 2

Procedure.d StringButtonSize(*g.RadString)
  ProcedureReturn MinD(*g\Height, 26)
EndProcedure

Procedure.i StringShowClear(*g.RadString)
  ProcedureReturn Bool((*g\Flags & #RadString_ClearButton) And *g\Text$ <> "" And *g\EditData\ReadOnly = #False And *g\Disabled = #False)
EndProcedure

Procedure.i StringShowReveal(*g.RadString)
  ProcedureReturn Bool((*g\Flags & #RadString_PasswordToggle) And *g\EditData\Password)
EndProcedure

; Posición X del botón (0 = no visible)
Procedure.d StringButtonX(*g.RadString, Part)
  Protected B.d = StringButtonSize(*g), x.d = *g\Width - 2
  If StringShowReveal(*g)
    x - B
    If Part = #StringPart_Reveal : ProcedureReturn x : EndIf
  EndIf
  If StringShowClear(*g)
    x - B
    If Part = #StringPart_Clear : ProcedureReturn x : EndIf
  EndIf
  If Part = #StringPart_Text : ProcedureReturn x : EndIf   ; fin de la zona de texto
  ProcedureReturn 0
EndProcedure

Procedure.i StringHitTest(*g.RadString)
  Protected mx.d = CanvasMouseX(*g), B.d = StringButtonSize(*g), x.d
  If MouseInside(*g) = #False : ProcedureReturn -1 : EndIf
  x = StringButtonX(*g, #StringPart_Clear)
  If x > 0 And mx >= x And mx < x + B : ProcedureReturn #StringPart_Clear : EndIf
  x = StringButtonX(*g, #StringPart_Reveal)
  If x > 0 And mx >= x And mx < x + B : ProcedureReturn #StringPart_Reveal : EndIf
  ProcedureReturn #StringPart_Text
EndProcedure

Procedure StringDrawButton(*g.RadString, *t.RadTheme, Part, x.d, Height.d)
  Protected B.d = StringButtonSize(*g), cx.d = x + B / 2, cy.d = Height / 2, s.d = B * 0.18
  Protected Color = *t\Color[#RadColor_TextDisabled]
  If ShapePass() = #False : ProcedureReturn : EndIf
  If *g\HoverPart = Part Or *g\PressPart = Part
    If *g\PressPart = Part
      VectorSourceColor(*t\Color[#RadColor_ControlPressed])
    Else
      VectorSourceColor(*t\Color[#RadColor_ControlHover])
    EndIf
    AddPathCircle(cx, cy, B * 0.36)
    FillPath()
    Color = *t\Color[#RadColor_Text]
  EndIf
  VectorSourceColor(Color)
  If Part = #StringPart_Clear
    MovePathCursor(cx - s, cy - s) : AddPathLine(cx + s, cy + s)
    MovePathCursor(cx + s, cy - s) : AddPathLine(cx - s, cy + s)
    StrokePath(1.6, #PB_Path_RoundEnd)
  Else
    AddPathEllipse(cx, cy, s * 1.6, s * 1.0)
    StrokePath(1.4)
    AddPathCircle(cx, cy, s * 0.5)
    FillPath()
    If *g\EditData\Reveal
      MovePathCursor(cx - s * 1.6, cy + s * 1.3) : AddPathLine(cx + s * 1.6, cy - s * 1.3)
      StrokePath(1.4, #PB_Path_RoundEnd)
    EndIf
  EndIf
EndProcedure

Procedure StringDraw(*g.RadString, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected bw.d = *t\Value[#RadValue_BorderWidth], BorderWidth.d = bw, r.d = *t\Value[#RadValue_Radius]
  Protected PadX.d = *t\Value[#RadValue_PaddingX] * 0.7, Field, Border, x.d, s.d, IconColor
  Protected BorderLess = Bool(*g\Flags & #PB_String_BorderLess)

  DrawBackground(ParentBack(*g), Width, Height)

  If *g\Disabled
    Field  = *t\Color[#RadColor_ControlDisabled]
    Border = *t\Color[#RadColor_BorderDisabled]
  Else
    Field = *t\Color[#RadColor_Field]
    If *g\EditData\ReadOnly : Field = *t\Color[#RadColor_ControlDisabled] : EndIf
    If *g\BackColor <> -1 : Field = *g\BackColor : EndIf
    If *g\Focused
      Border = *t\Color[#RadColor_FocusRing]
      BorderWidth = *t\Value[#RadValue_FocusWidth]
    ElseIf *g\Hover
      Border = *t\Color[#RadColor_BorderHover]
    Else
      Border = *t\Color[#RadColor_Border]
    EndIf
  EndIf
  If BorderLess
    DrawRoundBox(0, 0, Width, Height, 0, Field, Field, 0)
    PadX = 2
  Else
    DrawRoundBox(0, 0, Width, Height, r, Field, Border, BorderWidth)
  EndIf

  x = StringButtonX(*g, #StringPart_Clear)
  If x > 0 : StringDrawButton(*g, *t, #StringPart_Clear, x, Height) : EndIf
  x = StringButtonX(*g, #StringPart_Reveal)
  If x > 0 : StringDrawButton(*g, *t, #StringPart_Reveal, x, Height) : EndIf

  ; icono a la izquierda (lupa, etc.)
  s = IconSize(*g, @*g\Icon, *t)
  If s > 0
    If *g\Disabled : IconColor = *t\Color[#RadColor_TextDisabled] : Else : IconColor = *t\Color[#RadColor_TextMuted] : EndIf
    DrawIcon(@*g\Icon, PadX, (Height - s) / 2, s, IconColor, *g\Disabled)
    PadX = PadX + s + 6
  EndIf

  x = StringButtonX(*g, #StringPart_Text)
  If x >= Width - 2 : x = Width - *t\Value[#RadValue_PaddingX] * 0.7 : EndIf
  EditDraw(*g, @*g\EditData, *t, PadX, x, Height, GadgetTextColor(*g, *t))
EndProcedure

Procedure StringChanged(*g.RadString)
  PostGadgetEvent(*g, #PB_EventType_Change)
EndProcedure

Procedure StringEvent(*g.RadString, Type)
  Protected *e.RadEdit = @*g\EditData, Part
  Select Type
    Case #PB_EventType_MouseEnter
      *g\Hover = #True : Redraw(*g)

    Case #PB_EventType_MouseLeave
      *g\Hover = #False
      If *g\PressPart = -1 : *g\HoverPart = -1 : EndIf
      Redraw(*g)

    Case #PB_EventType_MouseMove
      EditUpdateCursor(*g, *e)
      If *e\Dragging
        EditMouseMove(*g, *e)
      ElseIf *g\PressPart = -1
        Part = StringHitTest(*g)
        If Part = #StringPart_Text : Part = -1 : EndIf
        If Part <> *g\HoverPart : *g\HoverPart = Part : Redraw(*g) : EndIf
      EndIf

    Case #PB_EventType_LeftButtonDown
      Part = StringHitTest(*g)
      If Part = #StringPart_Clear Or Part = #StringPart_Reveal
        *g\PressPart = Part
        If *g\Focused = #False : *e\MouseFocus = #True : SetActiveGadget(*g\Gadget) : EndIf
        Redraw(*g)
      Else
        EditMouseDown(*g, *e)
      EndIf

    Case #PB_EventType_LeftButtonUp
      If *g\PressPart <> -1
        If StringHitTest(*g) = *g\PressPart
          If *g\PressPart = #StringPart_Clear
            EditSelectAll(*g, *e)
            EditReplace(*g, *e, "", #EditKind_Other)
          Else
            *e\Reveal = Bool(*e\Reveal = 0)
          EndIf
        EndIf
        *g\PressPart = -1
        Redraw(*g)
      EndIf
      EditMouseUp(*g, *e)

    Case #PB_EventType_LeftDoubleClick
      If StringHitTest(*g) = #StringPart_Text : EditDoubleClick(*g, *e) : EndIf

    Case #PB_EventType_RightClick
      If StringHitTest(*g) = #StringPart_Text
        If *g\Focused = #False : *e\MouseFocus = #True : SetActiveGadget(*g\Gadget) : EndIf
        EditContextMenu(*g, *e)
      EndIf

    Case #PB_EventType_KeyDown : EditKeyDown(*g, *e)
    Case #PB_EventType_Input   : EditInput(*g, *e)
    Case #PB_EventType_Focus   : EditFocus(*g, *e, #True)
    Case #PB_EventType_LostFocus
      EditFocus(*g, *e, #False)
  EndSelect
EndProcedure

Procedure StringSetText(*g.RadString, Text$)
  EditReset(*g, @*g\EditData)
EndProcedure

Procedure StringSetAttribute(*g.RadString, Attribute, Value)
  If Attribute = #PB_String_MaximumLength
    *g\EditData\MaxLength = MaxI(Value, 0)
  EndIf
EndProcedure

Procedure.i StringGetAttribute(*g.RadString, Attribute)
  If Attribute = #PB_String_MaximumLength
    ProcedureReturn *g\EditData\MaxLength
  EndIf
  ProcedureReturn 0
EndProcedure

Procedure.i RadStringGadget(Gadget, x, y, Width, Height, Text$, Flags = 0)
  Protected *g.RadString = AllocateStructure(RadString), Result
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type      = #RadType_String
  *g\Text$     = Text$
  *g\Flags     = Flags
  *g\Focusable = #True
  *g\HoverPart = -1
  *g\PressPart = -1
  *g\Edit      = @*g\EditData
  *g\EditData\ReadOnly = Bool(Flags & #PB_String_ReadOnly)
  *g\EditData\Password = Bool(Flags & #PB_String_Password)
  If Flags & #PB_String_Numeric   : *g\EditData\Numeric  = 1 : EndIf
  If Flags & #PB_String_UpperCase : *g\EditData\CaseMode = 1 : EndIf
  If Flags & #PB_String_LowerCase : *g\EditData\CaseMode = 2 : EndIf
  *g\EditData\Changed = @StringChanged()
  *g\Draw         = @StringDraw()
  *g\OnEvent      = @StringEvent()
  *g\SetText      = @StringSetText()
  *g\SetAttribute = @StringSetAttribute()
  *g\GetAttribute = @StringGetAttribute()
  *g\Filter       = @EditEventFilter()
  Result = CreateRad(*g, Gadget, x, y, Width, Height)
  ProcedureReturn Result
EndProcedure
