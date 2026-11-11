;==============================================================================
; Radget - Prueba de RadEditorGadget (fase 6)
;------------------------------------------------------------------------------
; Compilar con "Enable DPI aware executable" activado.
;
; Qué comprobar:
;  1. Editor sin ajuste (izquierda): barra horizontal con las líneas largas;
;     con ajuste (derecha, #PB_Editor_WordWrap): las líneas se parten por
;     palabras y se vuelven a partir al cambiar el tamaño de la ventana.
;  2. Escribir, acentos, Intro, Retroceso/Supr (Ctrl: palabra), selección con
;     ratón (arrastre, doble clic = palabra) y con Mayús+teclas.
;  3. Teclado: flechas (arriba/abajo conservan la columna), Ctrl+flechas,
;     Inicio/Fin (de la fila), Ctrl+Inicio/Fin, RePág/AvPág.
;  4. Ctrl+A/C/X/V, Ctrl+Z / Ctrl+Y, menú contextual (clic derecho).
;  5. Rueda (Mayús: horizontal) y barras; el cursor siempre a la vista.
;  6. "Texto grande": 2 000 líneas; ver que escribir y desplazarse va fluido.
;  7. Líneas (AddGadgetItem / RemoveGadgetItem / CountGadgetItems /
;     GetGadgetItemText), solo lectura (atributo #PB_Editor_ReadOnly),
;     deshabilitar, tema, comparar con el nativo.
;  8. Log: Change (contados), Focus, LostFocus.
;  9. "Números de línea" (#RadEditor_LineNumbers, en los dos editores): margen a
;     la izquierda que crece con las cifras ("Texto grande": 4 cifras); con
;     ajuste, el número solo en la primera fila de cada línea; el de la línea
;     del cursor, más marcado. Clic en el margen: línea entera; arrastrar: varias;
;     Mayús+clic: desde la línea del cursor. Sobre el margen, cursor de flecha.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #EdNoWrap
  #EdWrap
  #Native
  #BtnBig
  #BtnAdd
  #BtnRemove
  #BtnInfo
  #BtnRead
  #BtnDisable
  #BtnTheme
  #BtnNumbers
  #Log
EndEnumeration

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Procedure LayoutWindow()
  Protected w = WindowWidth(#Win), h = WindowHeight(#Win), half = (w - 48) / 2, bw = half - 320
  If bw < 100 : bw = 100 : EndIf
  RadResizeGadget(#EdNoWrap, 16, 16, half, h - 260)
  RadResizeGadget(#EdWrap, 32 + half, 16, half, h - 260)
  ResizeGadget(#Native, 16, h - 236, half, 90)
  ResizeGadget(#Log, 32 + half, h - 236, half, 220)
  RadResizeGadget(#BtnBig,     16, h - 138, 150, 32)
  RadResizeGadget(#BtnAdd,    176, h - 138, 150, 32)
  RadResizeGadget(#BtnRemove, 336, h - 138, bw, 32)
  RadResizeGadget(#BtnInfo,    16, h - 98, 150, 32)
  RadResizeGadget(#BtnRead,   176, h - 98, 150, 32)
  RadResizeGadget(#BtnDisable, 336, h - 98, bw, 32)
  RadResizeGadget(#BtnTheme,   16, h - 58, 150, 32)
  RadResizeGadget(#BtnNumbers, 176, h - 58, half - 160, 32)
EndProcedure

Define Event, Gadget, Type, i, t, Text$, Changes, Sample$

Sample$ = "Radget: editor multilínea sobre CanvasGadget." + #LF$
Sample$ = Sample$ + "Segunda línea con acentos: áéíóú ñ ü ¿? ¡!" + #LF$ + #LF$
Sample$ = Sample$ + "Una línea muy larga para probar el desplazamiento horizontal y el ajuste de línea por palabras: lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua." + #LF$
Sample$ = Sample$ + "Última línea."

OpenWindow(#Win, 0, 0, 900, 640, "Radget " + #Radget_Version$ + " - Editor", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered)
WindowBounds(#Win, 700, 500, #PB_Ignore, #PB_Ignore)
RadApplyThemeToWindow(#Win)

RadEditorGadget(#EdNoWrap, 0, 0, 100, 100)
RadSetGadgetText(#EdNoWrap, Sample$)
RadEditorGadget(#EdWrap, 0, 0, 100, 100, #PB_Editor_WordWrap)
RadSetGadgetText(#EdWrap, Sample$)
RadSetGadgetPlaceholder(#EdWrap, "Escribe aquí…")
EditorGadget(#Native, 0, 0, 100, 100, #PB_Editor_WordWrap)
SetGadgetText(#Native, Sample$)

RadButtonGadget(#BtnBig,     0, 0, 10, 10, "Texto grande")
RadButtonGadget(#BtnAdd,     0, 0, 10, 10, "Añadir línea 2")
RadButtonGadget(#BtnRemove,  0, 0, 10, 10, "Quitar línea 1")
RadButtonGadget(#BtnInfo,    0, 0, 10, 10, "Información")
RadButtonGadget(#BtnRead,    0, 0, 10, 10, "Solo lectura", #PB_Button_Toggle)
RadButtonGadget(#BtnDisable, 0, 0, 10, 10, "Deshabilitar", #PB_Button_Toggle)
RadButtonGadget(#BtnTheme,   0, 0, 10, 10, "Cambiar tema")
RadButtonGadget(#BtnNumbers, 0, 0, 10, 10, "Números de línea", #PB_Button_Toggle)
ListViewGadget(#Log, 0, 0, 10, 10)
LayoutWindow()
AddLog("Los botones actúan sobre el editor de la izquierda")

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_SizeWindow
      LayoutWindow()
    Case #PB_Event_Gadget
      Gadget = EventGadget()
      Type   = RadEventType()
      If Gadget = #Log Or Gadget = #Native Or Type = #RadEventType_Ignored : Continue : EndIf
      Select Gadget
        Case #EdNoWrap, #EdWrap
          Select Type
            Case #PB_EventType_Change
              Changes + 1
              If Changes % 10 = 1 : AddLog("Editor " + Str(Gadget) + ": Change (" + Str(Changes) + " en total)") : EndIf
            Case #PB_EventType_Focus     : AddLog("Editor " + Str(Gadget) + ": Focus")
            Case #PB_EventType_LostFocus : AddLog("Editor " + Str(Gadget) + ": LostFocus")
          EndSelect
        Case #BtnBig
          t = ElapsedMilliseconds()
          Text$ = ""
          For i = 1 To 2000
            Text$ = Text$ + "Línea " + Str(i) + ": el veloz murciélago hindú comía feliz cardillo y kiwi." + #LF$
          Next
          RadSetGadgetText(#EdNoWrap, Text$)
          RadSetGadgetText(#EdWrap, Text$)
          AddLog("2 000 líneas puestas en " + Str(ElapsedMilliseconds() - t) + " ms (el dibujo se hace después)")
        Case #BtnAdd
          RadAddGadgetItem(#EdNoWrap, 1, "Línea añadida " + FormatDate("%hh:%ii:%ss", Date()))
        Case #BtnRemove
          RadRemoveGadgetItem(#EdNoWrap, 0)
        Case #BtnInfo
          AddLog("Líneas: " + Str(RadCountGadgetItems(#EdNoWrap)) + "  primera: '" + RadGetGadgetItemText(#EdNoWrap, 0) + "'  caracteres: " + Str(Len(RadGetGadgetText(#EdNoWrap))))
        Case #BtnRead
          RadSetGadgetAttribute(#EdNoWrap, #PB_Editor_ReadOnly, RadGetGadgetState(#BtnRead))
        Case #BtnDisable
          RadDisableGadget(#EdNoWrap, RadGetGadgetState(#BtnDisable))
          RadDisableGadget(#EdWrap, RadGetGadgetState(#BtnDisable))
        Case #BtnNumbers
          RadSetGadgetAttribute(#EdNoWrap, #RadEditor_LineNumbers, RadGetGadgetState(#BtnNumbers))
          RadSetGadgetAttribute(#EdWrap, #RadEditor_LineNumbers, RadGetGadgetState(#BtnNumbers))
        Case #BtnTheme
          If RadGetGlobalTheme() = "Light" : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
          RadApplyThemeToWindow(#Win)
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 beta 4 (Linux - x64)
; CursorPosition = 83
; FirstLine = 60
; Folding = -
; EnableXP
; DPIAware