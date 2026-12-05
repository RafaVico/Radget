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

;--- Ventanas ------------------------------------------------------------------

; Con el fondo del tema y mostrándose ya pintada (ver RadOpenWindow)
Macro OpenWindow(Window, x, y, Width, Height, Title, Flags = #PB_Window_SystemMenu, ParentID = 0)
  Radget::RadOpenWindow(Window, x, y, Width, Height, Title, Flags, ParentID)
EndMacro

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

;--- PropertyGadget ---------------------------------------------------------------
; Con los nombres del PropertyGadget nativo (aunque esté instalado, mandan estas).
; Las constantes #Property_* solo se definen si no existen (residente del nativo).

CompilerIf Defined(Property_Separator, #PB_Constant) = #False
  #Property_Separator = Radget::#RadProperty_Separator
CompilerEndIf
CompilerIf Defined(Property_Text, #PB_Constant) = #False
  #Property_Text = Radget::#RadProperty_Text
CompilerEndIf
CompilerIf Defined(Property_Number, #PB_Constant) = #False
  #Property_Number = Radget::#RadProperty_Number
CompilerEndIf
CompilerIf Defined(Property_Combo, #PB_Constant) = #False
  #Property_Combo = Radget::#RadProperty_Combo
CompilerEndIf
CompilerIf Defined(Property_Slider, #PB_Constant) = #False
  #Property_Slider = Radget::#RadProperty_Slider
CompilerEndIf
CompilerIf Defined(Property_Color, #PB_Constant) = #False
  #Property_Color = Radget::#RadProperty_Color
CompilerEndIf
CompilerIf Defined(Property_CheckBox, #PB_Constant) = #False
  #Property_CheckBox = Radget::#RadProperty_CheckBox
CompilerEndIf
CompilerIf Defined(Property_Float, #PB_Constant) = #False
  #Property_Float = Radget::#RadProperty_Float
CompilerEndIf
CompilerIf Defined(Property_Button, #PB_Constant) = #False
  #Property_Button = Radget::#RadProperty_Button
CompilerEndIf
CompilerIf Defined(Property_File, #PB_Constant) = #False
  #Property_File = Radget::#RadProperty_File
CompilerEndIf
CompilerIf Defined(Property_Folder, #PB_Constant) = #False
  #Property_Folder = Radget::#RadProperty_Folder
CompilerEndIf
CompilerIf Defined(Property_Vector3, #PB_Constant) = #False
  #Property_Vector3 = Radget::#RadProperty_Vector3
CompilerEndIf
CompilerIf Defined(Property_Vector2, #PB_Constant) = #False
  #Property_Vector2 = Radget::#RadProperty_Vector2
CompilerEndIf
CompilerIf Defined(Property_SliderFloat, #PB_Constant) = #False
  #Property_SliderFloat = Radget::#RadProperty_SliderFloat
CompilerEndIf
CompilerIf Defined(Property_ColorAlpha, #PB_Constant) = #False
  #Property_ColorAlpha = Radget::#RadProperty_ColorAlpha
CompilerEndIf
CompilerIf Defined(Property_Info, #PB_Constant) = #False
  #Property_Info = Radget::#RadProperty_Info
CompilerEndIf
CompilerIf Defined(Property_Vector4, #PB_Constant) = #False
  #Property_Vector4 = Radget::#RadProperty_Vector4
CompilerEndIf
CompilerIf Defined(Property_Resource, #PB_Constant) = #False
  #Property_Resource = Radget::#RadProperty_Resource
CompilerEndIf
CompilerIf Defined(Property_X, #PB_Constant) = #False
  #Property_X = Radget::#RadProperty_X
CompilerEndIf
CompilerIf Defined(Property_Y, #PB_Constant) = #False
  #Property_Y = Radget::#RadProperty_Y
CompilerEndIf
CompilerIf Defined(Property_Z, #PB_Constant) = #False
  #Property_Z = Radget::#RadProperty_Z
CompilerEndIf
CompilerIf Defined(Property_W, #PB_Constant) = #False
  #Property_W = Radget::#RadProperty_W
CompilerEndIf
CompilerIf Defined(Property_FileSave, #PB_Constant) = #False
  #Property_FileSave = Radget::#RadProperty_FileSave
CompilerEndIf
CompilerIf Defined(Property_Lockable, #PB_Constant) = #False
  #Property_Lockable = Radget::#RadProperty_Lockable
CompilerEndIf
CompilerIf Defined(Property_Locked, #PB_Constant) = #False
  #Property_Locked = Radget::#RadProperty_Locked
CompilerEndIf

Macro PropertyGadget(Gadget, x, y, Width, Height, Flags = 0)
  Radget::RadPropertyGadget(Gadget, x, y, Width, Height, Flags)
EndMacro

Macro FreePropertyGadget(Gadget)
  Radget::RadFreePropertyGadget(Gadget)
EndMacro

Macro ResizePropertyGadget(Gadget, x, y, Width, Height)
  Radget::RadResizePropertyGadget(Gadget, x, y, Width, Height)
EndMacro

Macro AddPropertySeparator(Gadget, Text)
  Radget::RadAddPropertySeparator(Gadget, Text)
EndMacro

Macro AddPropertyText(Gadget, Label, Text)
  Radget::RadAddPropertyText(Gadget, Label, Text)
EndMacro

Macro AddPropertyInfo(Gadget, Label, Text)
  Radget::RadAddPropertyInfo(Gadget, Label, Text)
EndMacro

Macro AddPropertyNumber(Gadget, Label, Value, Min, Max)
  Radget::RadAddPropertyNumber(Gadget, Label, Value, Min, Max)
EndMacro

Macro AddPropertyFloat(Gadget, Label, Value, Min, Max, Decimals = 2)
  Radget::RadAddPropertyFloat(Gadget, Label, Value, Min, Max, Decimals)
EndMacro

Macro AddPropertyCombo(Gadget, Label, Items, Selected)
  Radget::RadAddPropertyCombo(Gadget, Label, Items, Selected)
EndMacro

Macro AddPropertyCheckBox(Gadget, Label, State)
  Radget::RadAddPropertyCheckBox(Gadget, Label, State)
EndMacro

Macro AddPropertyButton(Gadget, Label, Text)
  Radget::RadAddPropertyButton(Gadget, Label, Text)
EndMacro

Macro CountProperties(Gadget)
  Radget::RadCountProperties(Gadget)
EndMacro

Macro GetPropertyType(Gadget, Index)
  Radget::RadGetPropertyType(Gadget, Index)
EndMacro

Macro PropertyEventItem(Gadget)
  Radget::RadPropertyEventItem(Gadget)
EndMacro

Macro GetPropertyValue(Gadget, Index)
  Radget::RadGetPropertyValue(Gadget, Index)
EndMacro

Macro SetPropertyValue(Gadget, Index, Value)
  Radget::RadSetPropertyValue(Gadget, Index, Value)
EndMacro

Macro GetPropertyFloat(Gadget, Index)
  Radget::RadGetPropertyFloat(Gadget, Index)
EndMacro

Macro SetPropertyFloat(Gadget, Index, Value)
  Radget::RadSetPropertyFloat(Gadget, Index, Value)
EndMacro

Macro GetPropertyText(Gadget, Index)
  Radget::RadGetPropertyText(Gadget, Index)
EndMacro

Macro SetPropertyText(Gadget, Index, Text)
  Radget::RadSetPropertyText(Gadget, Index, Text)
EndMacro

Macro GetPropertyLabel(Gadget, Index)
  Radget::RadGetPropertyLabel(Gadget, Index)
EndMacro

Macro SetPropertyLabel(Gadget, Index, Label)
  Radget::RadSetPropertyLabel(Gadget, Index, Label)
EndMacro

Macro SetPropertyCollapsed(Gadget, Index, State)
  Radget::RadSetPropertyCollapsed(Gadget, Index, State)
EndMacro

Macro GetPropertyCollapsed(Gadget, Index)
  Radget::RadGetPropertyCollapsed(Gadget, Index)
EndMacro

Macro DisableProperty(Gadget, Index, State)
  Radget::RadDisableProperty(Gadget, Index, State)
EndMacro

Macro RemoveProperty(Gadget, Index)
  Radget::RadRemoveProperty(Gadget, Index)
EndMacro

Macro ClearProperties(Gadget)
  Radget::RadClearProperties(Gadget)
EndMacro

Macro SetPropertyLabelWidth(Gadget, Width)
  Radget::RadSetPropertyLabelWidth(Gadget, Width)
EndMacro

Macro SetPropertyRowHeight(Gadget, Height)
  Radget::RadSetPropertyRowHeight(Gadget, Height)
EndMacro

Macro SetPropertySeparatorColor(Gadget, FrontColor, BackColor)
  Radget::RadSetPropertySeparatorColor(Gadget, FrontColor, BackColor)
EndMacro

Macro AddPropertySlider(Gadget, Label, Value, Min, Max)
  Radget::RadAddPropertySlider(Gadget, Label, Value, Min, Max)
EndMacro

Macro AddPropertySliderFloat(Gadget, Label, Value, Min, Max, Decimals = 2)
  Radget::RadAddPropertySliderFloat(Gadget, Label, Value, Min, Max, Decimals)
EndMacro

Macro AddPropertyColor(Gadget, Label, Color)
  Radget::RadAddPropertyColor(Gadget, Label, Color)
EndMacro

Macro AddPropertyColorAlpha(Gadget, Label, Color)
  Radget::RadAddPropertyColorAlpha(Gadget, Label, Color)
EndMacro

Macro AddPropertyVector2(Gadget, Label, x, y, Decimals = 2, Flags = 0)
  Radget::RadAddPropertyVector2(Gadget, Label, x, y, Decimals, Flags)
EndMacro

Macro AddPropertyVector3(Gadget, Label, x, y, z, Decimals = 2, Flags = 0)
  Radget::RadAddPropertyVector3(Gadget, Label, x, y, z, Decimals, Flags)
EndMacro

Macro AddPropertyVector4(Gadget, Label, x, y, z, w, Decimals = 2, Flags = 0)
  Radget::RadAddPropertyVector4(Gadget, Label, x, y, z, w, Decimals, Flags)
EndMacro

Macro GetPropertyVector(Gadget, Index, Component)
  Radget::RadGetPropertyVector(Gadget, Index, Component)
EndMacro

Macro SetPropertyVector2(Gadget, Index, x, y)
  Radget::RadSetPropertyVector2(Gadget, Index, x, y)
EndMacro

Macro SetPropertyVector3(Gadget, Index, x, y, z)
  Radget::RadSetPropertyVector3(Gadget, Index, x, y, z)
EndMacro

Macro SetPropertyVector4(Gadget, Index, x, y, z, w)
  Radget::RadSetPropertyVector4(Gadget, Index, x, y, z, w)
EndMacro

Macro SetPropertyVectorNames(Gadget, Index, Names)
  Radget::RadSetPropertyVectorNames(Gadget, Index, Names)
EndMacro

Macro SetPropertyVectorLock(Gadget, Index, State)
  Radget::RadSetPropertyVectorLock(Gadget, Index, State)
EndMacro

Macro GetPropertyVectorLock(Gadget, Index)
  Radget::RadGetPropertyVectorLock(Gadget, Index)
EndMacro

Macro AddPropertyFile(Gadget, Label, Path, Pattern = "", Flags = 0)
  Radget::RadAddPropertyFile(Gadget, Label, Path, Pattern, Flags)
EndMacro

Macro AddPropertyFolder(Gadget, Label, Path)
  Radget::RadAddPropertyFolder(Gadget, Label, Path)
EndMacro

Macro AddPropertyResource(Gadget, Label, Path, Pattern = "")
  Radget::RadAddPropertyResource(Gadget, Label, Path, Pattern)
EndMacro

Macro SetPropertyResourceImage(Gadget, Index, Image)
  Radget::RadSetPropertyResourceImage(Gadget, Index, Image)
EndMacro


;--- Menús (opcional) ----------------------------------------------------------------
; Solo si se define la constante #RadgetMenus = #True ANTES de incluir este archivo:
;
;   #RadgetMenus = #True
;   XIncludeFile "RadgetMacros.pbi"
;
; Sin ella, los menús siguen siendo los nativos aunque se usen las demás macros.

CompilerIf Defined(RadgetMenus, #PB_Constant)
  CompilerIf #RadgetMenus

    Macro CreateMenu(Menu, WinID)
      Radget::RadCreateMenu(Menu, WinID)
    EndMacro

    Macro CreateImageMenu(Menu, WinID, Flags = 0)
      Radget::RadCreateImageMenu(Menu, WinID, Flags)
    EndMacro

    Macro CreatePopupMenu(Menu)
      Radget::RadCreatePopupMenu(Menu)
    EndMacro

    Macro CreatePopupImageMenu(Menu, Flags = 0)
      Radget::RadCreatePopupImageMenu(Menu, Flags)
    EndMacro

    Macro MenuTitle(Title)
      Radget::RadMenuTitle(Title)
    EndMacro

    Macro MenuItem(MenuItemID, Text, Image = 0)
      Radget::RadMenuItem(MenuItemID, Text, Image)
    EndMacro

    Macro MenuBar()
      Radget::RadMenuBar()
    EndMacro

    Macro OpenSubMenu(Text, Image = 0)
      Radget::RadOpenSubMenu(Text, Image)
    EndMacro

    Macro CloseSubMenu()
      Radget::RadCloseSubMenu()
    EndMacro

    Macro SetMenuItemState(Menu, ItemID, State)
      Radget::RadSetMenuItemState(Menu, ItemID, State)
    EndMacro

    Macro GetMenuItemState(Menu, ItemID)
      Radget::RadGetMenuItemState(Menu, ItemID)
    EndMacro

    Macro SetMenuItemText(Menu, ItemID, Text)
      Radget::RadSetMenuItemText(Menu, ItemID, Text)
    EndMacro

    Macro GetMenuItemText(Menu, ItemID)
      Radget::RadGetMenuItemText(Menu, ItemID)
    EndMacro

    Macro SetMenuTitleText(Menu, Index, Text)
      Radget::RadSetMenuTitleText(Menu, Index, Text)
    EndMacro

    Macro GetMenuTitleText(Menu, Index)
      Radget::RadGetMenuTitleText(Menu, Index)
    EndMacro

    Macro DisableMenuItem(Menu, ItemID, State)
      Radget::RadDisableMenuItem(Menu, ItemID, State)
    EndMacro

    Macro HideMenu(Menu, State)
      Radget::RadHideMenu(Menu, State)
    EndMacro

    Macro FreeMenu(Menu)
      Radget::RadFreeMenu(Menu)
    EndMacro

    Macro IsMenu(Menu)
      Radget::RadIsMenu(Menu)
    EndMacro

    Macro MenuID(Menu)
      Radget::RadMenuID(Menu)
    EndMacro

    Macro MenuHeight()
      Radget::RadMenuHeight()
    EndMacro

    Macro DisplayPopupMenu(Menu, WinID, x = #PB_Ignore, y = #PB_Ignore)
      Radget::RadDisplayPopupMenu(Menu, WinID, x, y)
    EndMacro

    Macro BindMenuEvent(Menu, ItemID, Callback)
      Radget::RadBindMenuEvent(Menu, ItemID, Callback)
    EndMacro

    Macro UnbindMenuEvent(Menu, ItemID, Callback)
      Radget::RadUnbindMenuEvent(Menu, ItemID, Callback)
    EndMacro

  CompilerEndIf
CompilerEndIf
