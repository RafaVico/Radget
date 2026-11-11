;==============================================================================
; Radget - Colores de elemento ligados al tema (fase 7)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. En las tres listas (ListView, ListIcon y Tree), los elementos marcados
;     "(tema)" usan colores del tema: Danger, Warning, Success, TextMuted, Track.
;     Los marcados "(fijo)" usan RGB fijos.
;  2. "Tema oscuro": los colores "(tema)" cambian con el tema; los "(fijo)" no.
;  3. "Leer colores": muestra, para el elemento elegido en cada lista, el color
;     que se ve (GetGadgetItemColor, ya resuelto con el tema actual) y el color
;     de tema asignado (RadGetGadgetItemThemeColor, -1 si no tiene).
;  4. "Fijo ↔ tema" en el elemento 1: alterna entre un color fijo y uno de tema;
;     el último que se pone es el que vale (el registro lo confirma).
;  5. "Quitar colores" (#PB_Default) en el elemento 1: vuelve al color normal,
;     tanto si tenía color fijo como de tema.
;  6. Seleccionado, el elemento se ve con los colores de selección, como antes.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #View
  #Icons
  #Tree
  #Log
  #BtnDark
  #BtnRead
  #BtnSwap
  #BtnClear
  #CmbOpt
EndEnumeration

Define Event, g, Swop

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Procedure.s ColorText(Color)
  If Color = -1 : ProcedureReturn "ninguno" : EndIf
  ProcedureReturn "#" + RSet(Hex(Red(Color)), 2, "0") + RSet(Hex(Green(Color)), 2, "0") + RSet(Hex(Blue(Color)), 2, "0")
EndProcedure

Procedure.s ThemeText(Ref)
  If Ref = -1 : ProcedureReturn "-1" : EndIf
  ProcedureReturn RadThemeColorName(Ref)
EndProcedure

; Los mismos colores en las tres listas (elementos 0 a 5)
Procedure Paint(g)
  RadSetGadgetItemThemeColor(g, 0, #PB_Gadget_FrontColor, #RadColor_Danger)
  RadSetGadgetItemThemeColor(g, 1, #PB_Gadget_FrontColor, #RadColor_Warning)
  RadSetGadgetItemThemeColor(g, 2, #PB_Gadget_FrontColor, #RadColor_Success)
  RadSetGadgetItemThemeColor(g, 3, #PB_Gadget_FrontColor, #RadColor_TextMuted)
  RadSetGadgetItemThemeColor(g, 3, #PB_Gadget_BackColor, #RadColor_Track)
  RadSetGadgetItemColor(g, 4, #PB_Gadget_FrontColor, RGB(200, 0, 0))
  RadSetGadgetItemColor(g, 5, #PB_Gadget_BackColor, RGB(255, 240, 180))
EndProcedure

Procedure.s Label(i)
  Select i
    Case 0 : ProcedureReturn "Error (tema: Danger)"
    Case 1 : ProcedureReturn "Aviso (tema: Warning)"
    Case 2 : ProcedureReturn "Correcto (tema: Success)"
    Case 3 : ProcedureReturn "Nota (tema: TextMuted sobre Track)"
    Case 4 : ProcedureReturn "Rojo (fijo)"
    Case 5 : ProcedureReturn "Fondo amarillo (fijo)"
  EndSelect
  ProcedureReturn "Normal " + Str(i)
EndProcedure

Procedure ReadColors(g, Name$)
  Protected Item = RadGetGadgetState(g)
  If Item < 0 : AddLog(Name$ + ": nada elegido") : ProcedureReturn : EndIf
  AddLog(Name$ + " " + Str(Item) + ": texto " + ColorText(RadGetGadgetItemColor(g, Item, #PB_Gadget_FrontColor)) +
         " (" + ThemeText(RadGetGadgetItemThemeColor(g, Item, #PB_Gadget_FrontColor)) + "), fondo " +
         ColorText(RadGetGadgetItemColor(g, Item, #PB_Gadget_BackColor)) +
         " (" + ThemeText(RadGetGadgetItemThemeColor(g, Item, #PB_Gadget_BackColor)) + ")")
EndProcedure

OpenWindow(#Win, 0, 0, 900, 560, "Radget " + #Radget_Version$ + " - Colores ligados al tema", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

Define i
RadListViewGadget(#View, 16, 16, 270, 260)
RadListIconGadget(#Icons, 302, 16, 300, 260, "Elemento", 200, #PB_ListIcon_FullRowSelect)
RadAddGadgetColumn(#Icons, 1, "Nº", 60)
RadTreeGadget(#Tree, 618, 16, 266, 260)
For i = 0 To 9
  RadAddGadgetItem(#View, -1, Label(i))
  RadAddGadgetItem(#Icons, -1, Label(i) + #LF$ + Str(i))
  RadAddGadgetItem(#Tree, -1, Label(i), 0, Bool(i > 0))
Next
RadSetGadgetItemState(#Tree, 0, #PB_Tree_Expanded)

RadComboBoxgadget(#CmbOpt,696,292,180,32)
For i = 0 To 9
  RadAddGadgetItem(#CmbOpt, -1, "Opcion "+Str(i+1))
Next

Paint(#View) : Paint(#Icons) : Paint(#Tree) : Paint(#CmbOpt)

RadButtonGadget(#BtnDark, 16, 292, 120, 32, "Tema oscuro", #PB_Button_Toggle)
RadButtonGadget(#BtnRead, 146, 292, 120, 32, "Leer colores")
RadButtonGadget(#BtnSwap, 276, 292, 200, 32, "Elemento 1: fijo ↔ tema")
RadButtonGadget(#BtnClear, 486, 292, 200, 32, "Elemento 1: quitar colores")
ListViewGadget(#Log, 16, 340, 868, 204)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #BtnDark
          If RadEventType() = #PB_EventType_LeftClick
            If RadGetGadgetState(#BtnDark) : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
            RadApplyThemeToWindow(#Win)
          EndIf
        Case #BtnRead
          If RadEventType() = #PB_EventType_LeftClick
            ReadColors(#View, "ListView") : ReadColors(#Icons, "ListIcon") : ReadColors(#Tree, "Tree")
          EndIf
        Case #BtnSwap
          If RadEventType() = #PB_EventType_LeftClick
            Swop = Bool(Swop = #False)
            For g = #View To #Tree
              If Swop
                RadSetGadgetItemColor(g, 1, #PB_Gadget_FrontColor, RGB(0, 90, 220))
              Else
                RadSetGadgetItemThemeColor(g, 1, #PB_Gadget_FrontColor, #RadColor_Warning)
              EndIf
            Next
            AddLog("Elemento 1: color de tema = " + ThemeText(RadGetGadgetItemThemeColor(#View, 1, #PB_Gadget_FrontColor)) +
                   ", se ve " + ColorText(RadGetGadgetItemColor(#View, 1, #PB_Gadget_FrontColor)))
          EndIf
        Case #BtnClear
          If RadEventType() = #PB_EventType_LeftClick
            For g = #View To #Tree
              RadSetGadgetItemColor(g, 1, #PB_Gadget_FrontColor, #PB_Default)
              RadSetGadgetItemColor(g, 1, #PB_Gadget_BackColor, #PB_Default)
            Next
            AddLog("Elemento 1 sin colores: tema = " + ThemeText(RadGetGadgetItemThemeColor(#View, 1, #PB_Gadget_FrontColor)) +
                   ", se ve " + ColorText(RadGetGadgetItemColor(#View, 1, #PB_Gadget_FrontColor)))
          EndIf
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 beta 4 (Linux - x64)
; CursorPosition = 107
; FirstLine = 87
; Folding = --
; EnableXP
; DPIAware