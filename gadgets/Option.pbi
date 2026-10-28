;==============================================================================
; Radget - RadOptionGadget
;------------------------------------------------------------------------------
; RadOptionGadget(#Gadget, x, y, Ancho, Alto, Texto$)
;   Como en el estándar, los OptionGadget creados seguidos forman un grupo:
;   crear cualquier otro gadget Radget (o cambiar de lista de gadgets) empieza
;   un grupo nuevo.
;   Nota: un gadget NATIVO creado entre dos RadOptionGadget no corta el grupo
;   (Radget no puede detectarlo).
; Teclado: flechas para moverse dentro del grupo; Tab entra solo en la opción
;   seleccionada.
; Eventos: #PB_EventType_LeftClick (al seleccionar con ratón, Espacio o flechas)
; SetGadgetColor: FrontColor = texto, BackColor = fondo
;==============================================================================

Structure RadOption Extends RadGadget
  Reserved.i
EndStructure

Procedure OptionDraw(*g.RadOption, Width.d, Height.d)
  Protected *t.RadTheme = ThemeOf(*g)
  Protected s.d = IndicatorSize(*g, *t, Height), bx.d = 1, cy.d
  Protected Gap.d = 6, Fill, Border, Mark
  Protected BorderWidth.d = *t\Value[#RadValue_BorderWidth]
  Protected On = Bool(*g\State), f.d

  cy = Height / 2
  DrawBackground(GadgetBackColor(*g, *t), Width, Height)

  IndicatorColors(*g, *t, On, @Fill, @Border, @Mark)
  If *g\Focused And *g\Disabled = #False
    BorderWidth = *t\Value[#RadValue_FocusWidth]
    Border = ColorLerp(*t\Color[#RadColor_FocusRing], *t\Color[#RadColor_Text], AnimGet(*g, #Anim_On))
  EndIf
  DrawCircle(bx + s / 2, cy, s / 2, Fill, Border, BorderWidth)
  ; punto: crece al marcar y encoge al desmarcar
  If *g\Disabled : f = Bool(On) : Else : f = AnimGet(*g, #Anim_On) : EndIf
  If f > 0.01 And ShapePass()
    AddPathCircle(bx + s / 2, cy, s * 0.2 * f)
    VectorSourceColor(Mark)
    FillPath()
  EndIf

  ApplyFont(*g, *t)
  DrawTextBox(*g\Text$, bx + s + Gap, 0, Width - (bx + s + Gap), Height, #RadAlign_Left, GadgetTextColor(*g, *t))
EndProcedure

; Selecciona esta opción y desmarca las demás del grupo
Procedure OptionSelect(*g.RadOption)
  Protected *c.RadGadget
  ForEach Gadgets()
    *c = Gadgets()
    If *c <> *g And *c\Type = #RadType_Option And *c\Group = *g\Group And *c\State
      *c\State = 0
      Redraw(*c)
    EndIf
  Next
  *g\State = 1
EndProcedure

Procedure OptionSetState(*g.RadOption, State)
  If State
    OptionSelect(*g)
  Else
    *g\State = 0
  EndIf
EndProcedure

; Flechas: pasa a la opción anterior/siguiente del grupo y la selecciona
Procedure OptionMove(*g.RadOption, Backward)
  Protected *c.RadGadget, *best.RadGadget = 0, *wrap.RadGadget = 0
  ForEach Gadgets()
    *c = Gadgets()
    If *c <> *g And *c\Type = #RadType_Option And *c\Group = *g\Group And *c\Disabled = #False And *c\Hidden = #False
      If Backward = #False
        If *c\Order > *g\Order And (*best = 0 Or *c\Order < *best\Order) : *best = *c : EndIf
        If *wrap = 0 Or *c\Order < *wrap\Order : *wrap = *c : EndIf
      Else
        If *c\Order < *g\Order And (*best = 0 Or *c\Order > *best\Order) : *best = *c : EndIf
        If *wrap = 0 Or *c\Order > *wrap\Order : *wrap = *c : EndIf
      EndIf
    EndIf
  Next
  If *best = 0 : *best = *wrap : EndIf
  If *best
    OptionSelect(*best)
    *best\Window     = *g\Window
    *best\ClickValid = #True
    Redraw(*best)
    SetActiveGadget(*best\Gadget)
    PostGadgetEvent(*best, #PB_EventType_LeftClick)
  EndIf
EndProcedure

Procedure OptionEvent(*g.RadOption, Type)
  If Type = #PB_EventType_KeyDown
    Select GetGadgetAttribute(*g\Gadget, #PB_Canvas_Key)
      Case #PB_Shortcut_Up, #PB_Shortcut_Left
        OptionMove(*g, #True)
        ProcedureReturn
      Case #PB_Shortcut_Down, #PB_Shortcut_Right
        OptionMove(*g, #False)
        ProcedureReturn
    EndSelect
  EndIf
  ClickableEvent(*g, Type)
EndProcedure

Procedure.i RadOptionGadget(Gadget, x, y, Width, Height, Text$)
  Protected *g.RadOption = AllocateStructure(RadOption)
  Protected PrevType = LastCreatedType, PrevList = LastCreatedList, PrevGroup = LastCreatedGroup, *PrevParent = *LastCreatedParent
  Protected Result
  If *g = 0 : ProcedureReturn 0 : EndIf
  *g\Type      = #RadType_Option
  *g\Text$     = Text$
  *g\Focusable = #True
  *g\Draw      = @OptionDraw()
  *g\OnEvent   = @OptionEvent()
  *g\Activate  = @OptionSelect()
  *g\SetState  = @OptionSetState()
  *g\Filter    = @ClickFilter()
  *g\Animated  = #True
  Result = CreateRad(*g, Gadget, x, y, Width, Height)
  If Result
    If PrevType = #RadType_Option And PrevList = *g\GadgetList And *PrevParent = *g\Parent And PrevGroup
      *g\Group = PrevGroup
    Else
      GroupCounter + 1
      *g\Group = GroupCounter
    EndIf
    LastCreatedGroup = *g\Group
  EndIf
  ProcedureReturn Result
EndProcedure
