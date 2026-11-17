; Prueba temporal (Linux): ¿compone el canvas las teclas muertas (´ ¨ ` ^)?
; Sin Radget. En macOS no las compone (Radget lo arregla en core/TextEdit.pbi).
; Haz clic en el canvas y escribe: ´a  ¨u  `a  ^e  ´ espacio  ñ
; Compara con el StringGadget nativo de abajo. Borrar al terminar.
EnableExplicit

Enumeration
  #Win
  #Canvas
  #Native
  #Log
  #BtnClear
EndEnumeration

Define Event, c

Procedure AddLine(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Procedure CanvasEvents()
  Protected c
  Select EventType()
    Case #PB_EventType_KeyDown
      AddLine("KeyDown  Key=" + Str(GetGadgetAttribute(#Canvas, #PB_Canvas_Key)) + "  Modif=" + Str(GetGadgetAttribute(#Canvas, #PB_Canvas_Modifiers)))
    Case #PB_EventType_Input
      c = GetGadgetAttribute(#Canvas, #PB_Canvas_Input)
      AddLine("Input    " + Str(c) + " = «" + Chr(c) + "»")
  EndSelect
EndProcedure

OpenWindow(#Win, 0, 0, 560, 520, "Teclas muertas en el canvas", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
CanvasGadget(#Canvas, 10, 10, 540, 60, #PB_Canvas_Keyboard)
If StartDrawing(CanvasOutput(#Canvas))
  Box(0, 0, OutputWidth(), OutputHeight(), RGB(210, 235, 255))
  DrawingMode(#PB_2DDrawing_Transparent)
  DrawText(10, 10, "Clic aquí y escribe: ´a  ¨u  `a  ^e  ´espacio  ñ", RGB(0, 0, 0))
  StopDrawing()
EndIf
StringGadget(#Native, 10, 80, 540, 26, "")
ListViewGadget(#Log, 10, 116, 540, 360)
ButtonGadget(#BtnClear, 10, 484, 120, 26, "Vaciar")
BindGadgetEvent(#Canvas, @CanvasEvents())
SetActiveGadget(#Canvas)

Repeat
  Event = WaitWindowEvent()
  If Event = #PB_Event_Gadget And EventGadget() = #BtnClear : ClearGadgetItems(#Log) : EndIf
Until Event = #PB_Event_CloseWindow
