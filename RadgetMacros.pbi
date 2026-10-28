;==============================================================================
; Radget - Macros opcionales de sustitución de comandos estándar
;------------------------------------------------------------------------------
; Incluir DESPUÉS de Radget.pbi:
;
;   XIncludeFile "Radget.pbi"
;   XIncludeFile "RadgetMacros.pbi"
;
; A partir de aquí ButtonGadget(), SetGadgetText(), etc. usan Radget.
; Las funciones genéricas detectan si el gadget es Radget; si no lo es llaman
; al comando nativo, así que se pueden mezclar gadgets estándar y Radget.
;
; Se irán añadiendo macros según se implementen los gadgets.
;==============================================================================

;--- Gadgets -------------------------------------------------------------------

Macro ButtonGadget(Gadget, x, y, Width, Height, Text, Flags = 0)
  Radget::RadButtonGadget(Gadget, x, y, Width, Height, Text, Flags)
EndMacro

Macro ButtonImageGadget(Gadget, x, y, Width, Height, Image, Flags = 0)
  Radget::RadButtonImageGadget(Gadget, x, y, Width, Height, Image, Flags)
EndMacro

Macro CheckBoxGadget(Gadget, x, y, Width, Height, Text, Flags = 0)
  Radget::RadCheckBoxGadget(Gadget, x, y, Width, Height, Text, Flags)
EndMacro

Macro OptionGadget(Gadget, x, y, Width, Height, Text)
  Radget::RadOptionGadget(Gadget, x, y, Width, Height, Text)
EndMacro

Macro TextGadget(Gadget, x, y, Width, Height, Text, Flags = 0)
  Radget::RadTextGadget(Gadget, x, y, Width, Height, Text, Flags)
EndMacro

Macro FrameGadget(Gadget, x, y, Width, Height, Text, Flags = 0)
  Radget::RadFrameGadget(Gadget, x, y, Width, Height, Text, Flags)
EndMacro

Macro HyperLinkGadget(Gadget, x, y, Width, Height, Text, Color, Flags = 0)
  Radget::RadHyperLinkGadget(Gadget, x, y, Width, Height, Text, Color, Flags)
EndMacro

Macro ProgressBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags = 0)
  Radget::RadProgressBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags)
EndMacro

Macro ScrollBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, PageLength, Flags = 0)
  Radget::RadScrollBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, PageLength, Flags)
EndMacro

Macro TrackBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags = 0)
  Radget::RadTrackBarGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags)
EndMacro

Macro SpinGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags = 0)
  Radget::RadSpinGadget(Gadget, x, y, Width, Height, Minimum, Maximum, Flags)
EndMacro

Macro StringGadget(Gadget, x, y, Width, Height, Text, Flags = 0)
  Radget::RadStringGadget(Gadget, x, y, Width, Height, Text, Flags)
EndMacro

Macro ListViewGadget(Gadget, x, y, Width, Height, Flags = 0)
  Radget::RadListViewGadget(Gadget, x, y, Width, Height, Flags)
EndMacro

Macro ComboBoxGadget(Gadget, x, y, Width, Height, Flags = 0)
  Radget::RadComboBoxGadget(Gadget, x, y, Width, Height, Flags)
EndMacro

Macro TreeGadget(Gadget, x, y, Width, Height, Flags = 0)
  Radget::RadTreeGadget(Gadget, x, y, Width, Height, Flags)
EndMacro

Macro CalendarGadget(Gadget, x, y, Width, Height, DateValue = 0, Flags = 0)
  Radget::RadCalendarGadget(Gadget, x, y, Width, Height, DateValue, Flags)
EndMacro

Macro DateGadget(Gadget, x, y, Width, Height, Mask = "", DateValue = 0, Flags = 0)
  Radget::RadDateGadget(Gadget, x, y, Width, Height, Mask, DateValue, Flags)
EndMacro

Macro EditorGadget(Gadget, x, y, Width, Height, Flags = 0)
  Radget::RadEditorGadget(Gadget, x, y, Width, Height, Flags)
EndMacro

Macro ImageGadget(Gadget, x, y, Width, Height, Image, Flags = 0)
  Radget::RadImageGadget(Gadget, x, y, Width, Height, Image, Flags)
EndMacro

Macro GadgetToolTip(Gadget, Text)
  Radget::RadGadgetToolTip(Gadget, Text)
EndMacro

Macro ListIconGadget(Gadget, x, y, Width, Height, Title, TitleWidth, Flags = 0)
  Radget::RadListIconGadget(Gadget, x, y, Width, Height, Title, TitleWidth, Flags)
EndMacro

Macro ContainerGadget(Gadget, x, y, Width, Height, Flags = 0)
  Radget::RadContainerGadget(Gadget, x, y, Width, Height, Flags)
EndMacro

Macro PanelGadget(Gadget, x, y, Width, Height)
  Radget::RadPanelGadget(Gadget, x, y, Width, Height)
EndMacro

Macro ScrollAreaGadget(Gadget, x, y, Width, Height, InnerWidth, InnerHeight, ScrollStep = 10, Flags = 0)
  Radget::RadScrollAreaGadget(Gadget, x, y, Width, Height, InnerWidth, InnerHeight, ScrollStep, Flags)
EndMacro

Macro SplitterGadget(Gadget, x, y, Width, Height, Gadget1, Gadget2, Flags = 0)
  Radget::RadSplitterGadget(Gadget, x, y, Width, Height, Gadget1, Gadget2, Flags)
EndMacro

;--- Eventos -------------------------------------------------------------------

Macro EventType()
  Radget::RadEventType()
EndMacro

;--- Funciones genéricas -------------------------------------------------------

Macro SetGadgetText(Gadget, Text)
  Radget::RadSetGadgetText(Gadget, Text)
EndMacro

Macro GetGadgetText(Gadget)
  Radget::RadGetGadgetText(Gadget)
EndMacro

Macro SetGadgetState(Gadget, State)
  Radget::RadSetGadgetState(Gadget, State)
EndMacro

Macro GetGadgetState(Gadget)
  Radget::RadGetGadgetState(Gadget)
EndMacro

Macro SetGadgetAttribute(Gadget, Attribute, Value)
  Radget::RadSetGadgetAttribute(Gadget, Attribute, Value)
EndMacro

Macro GetGadgetAttribute(Gadget, Attribute)
  Radget::RadGetGadgetAttribute(Gadget, Attribute)
EndMacro

Macro AddGadgetItem(Gadget, Position, Text, Image = 0, Flags = 0)
  Radget::RadAddGadgetItem(Gadget, Position, Text, Image, Flags)
EndMacro

Macro RemoveGadgetItem(Gadget, Item)
  Radget::RadRemoveGadgetItem(Gadget, Item)
EndMacro

Macro ClearGadgetItems(Gadget)
  Radget::RadClearGadgetItems(Gadget)
EndMacro

Macro CountGadgetItems(Gadget)
  Radget::RadCountGadgetItems(Gadget)
EndMacro

Macro SetGadgetItemText(Gadget, Item, Text, Column = 0)
  Radget::RadSetGadgetItemText(Gadget, Item, Text, Column)
EndMacro

Macro GetGadgetItemText(Gadget, Item, Column = 0)
  Radget::RadGetGadgetItemText(Gadget, Item, Column)
EndMacro

Macro SetGadgetItemState(Gadget, Item, State)
  Radget::RadSetGadgetItemState(Gadget, Item, State)
EndMacro

Macro GetGadgetItemState(Gadget, Item)
  Radget::RadGetGadgetItemState(Gadget, Item)
EndMacro

Macro SetGadgetItemData(Gadget, Item, Value)
  Radget::RadSetGadgetItemData(Gadget, Item, Value)
EndMacro

Macro GetGadgetItemData(Gadget, Item)
  Radget::RadGetGadgetItemData(Gadget, Item)
EndMacro

Macro SetGadgetItemAttribute(Gadget, Item, Attribute, Value, Column = 0)
  Radget::RadSetGadgetItemAttribute(Gadget, Item, Attribute, Value, Column)
EndMacro

Macro GetGadgetItemAttribute(Gadget, Item, Attribute, Column = 0)
  Radget::RadGetGadgetItemAttribute(Gadget, Item, Attribute, Column)
EndMacro

Macro SetGadgetItemImage(Gadget, Item, ImageID)
  Radget::RadSetGadgetItemImage(Gadget, Item, ImageID)
EndMacro

Macro SetGadgetItemColor(Gadget, Item, ColorType, Color, Column = 0)
  Radget::RadSetGadgetItemColor(Gadget, Item, ColorType, Color, Column)
EndMacro

Macro GetGadgetItemColor(Gadget, Item, ColorType, Column = 0)
  Radget::RadGetGadgetItemColor(Gadget, Item, ColorType, Column)
EndMacro

Macro AddGadgetColumn(Gadget, Position, Title, Width)
  Radget::RadAddGadgetColumn(Gadget, Position, Title, Width)
EndMacro

Macro RemoveGadgetColumn(Gadget, Column)
  Radget::RadRemoveGadgetColumn(Gadget, Column)
EndMacro

Macro DisableGadget(Gadget, State)
  Radget::RadDisableGadget(Gadget, State)
EndMacro

Macro HideGadget(Gadget, State)
  Radget::RadHideGadget(Gadget, State)
EndMacro

Macro ResizeGadget(Gadget, x, y, Width, Height)
  Radget::RadResizeGadget(Gadget, x, y, Width, Height)
EndMacro

Macro SetGadgetFont(Gadget, FontID)
  Radget::RadSetGadgetFont(Gadget, FontID)
EndMacro

Macro GetGadgetFont(Gadget)
  Radget::RadGetGadgetFont(Gadget)
EndMacro

Macro SetGadgetColor(Gadget, ColorType, Color)
  Radget::RadSetGadgetColor(Gadget, ColorType, Color)
EndMacro

Macro GetGadgetColor(Gadget, ColorType)
  Radget::RadGetGadgetColor(Gadget, ColorType)
EndMacro

Macro OpenGadgetList(Gadget, Item = -1)
  Radget::RadOpenGadgetList(Gadget, Item)
EndMacro

Macro CloseGadgetList()
  Radget::RadCloseGadgetList()
EndMacro

Macro FreeGadget(Gadget)
  Radget::RadFreeGadget(Gadget)
EndMacro
