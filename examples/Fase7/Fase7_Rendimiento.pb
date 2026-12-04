;==============================================================================
; Radget - Pruebas de rendimiento (fase 7)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Pulsar "Ejecutar pruebas": se abre una ventana auxiliar y en la tabla
;     aparecen, por prueba, el tiempo total, los canvas dibujados y el tiempo
;     dibujando (RadGetDrawCount / RadGetDrawTime).
;  2. "Copiar resultados" deja la tabla en el portapapeles para comparar entre
;     versiones o plataformas.
;  3. Referencias: "20 colores de tema seguidos" debe dibujar cada gadget una sola
;     vez (no 20); "Crear 300 gadgets" ~300 dibujados (uno por gadget aunque se
;     les cambie texto y estado tras crearlos).
; Compilar sin depurador para medir tiempos reales.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
  #Bench
EndEnumeration

Enumeration Gadgets
  #Results
  #Run
  #Copy
EndEnumeration

Global NewList Created.i()
Global T0

Procedure Pump()
  While WindowEvent() : Wend
  RadFlushRedraws()
EndProcedure

Procedure Track(Gadget)
  AddElement(Created()) : Created() = Gadget
  ProcedureReturn Gadget
EndProcedure

Procedure StartTest()
  Pump()
  RadResetDrawStats()
  T0 = ElapsedMilliseconds()
EndProcedure

Procedure EndTest(Name$)
  Protected ms
  Pump()
  ms = ElapsedMilliseconds() - T0
  AddGadgetItem(#Results, -1, Name$ + #LF$ + Str(ms) + #LF$ + Str(RadGetDrawCount()) + #LF$ + Str(RadGetDrawTime()))
  SetGadgetState(#Results, CountGadgetItems(#Results) - 1)
  While WindowEvent() : Wend
EndProcedure

Procedure OpenBench(Title$)
  OpenWindow(#Bench, 40, 40, 1000, 700, Title$, #PB_Window_SystemMenu)
  RadApplyThemeToWindow(#Bench)
EndProcedure

Procedure CloseBench()
  ForEach Created()
    RadFreeGadget(Created())
  Next
  ClearList(Created())
  CloseWindow(#Bench)
  Pump()
EndProcedure

Procedure RunAll()
  Protected i, x, y, g, Text$, c

  ClearGadgetItems(#Results)
  AddGadgetItem(#Results, -1, "Radget " + #Radget_Version$ + " (" + Str(Int(DesktopResolutionX() * 100 + 0.5)) + " %)")

  ;--- 0. Referencia: crear canvas nativos (lo que cuesta el sistema) ---
  OpenBench("Referencia")
  StartTest()
  For i = 0 To 299
    g = CanvasGadget(#PB_Any, 10 + (i % 10) * 98, 10 + (i / 10) * 22, 92, 20, #PB_Canvas_Keyboard)
    If StartDrawing(CanvasOutput(g))
      Box(0, 0, OutputWidth(), OutputHeight(), RGB(220, 220, 220))
      DrawText(4, 2, "Canvas " + Str(i), 0, RGB(220, 220, 220))
      StopDrawing()
    EndIf
  Next
  EndTest("Referencia: 300 CanvasGadget nativos (sin Radget)")
  CloseWindow(#Bench)
  Pump()

  ;--- 1. Crear gadgets sencillos y configurarlos ---
  OpenBench("Gadgets sencillos")
  StartTest()
  For i = 0 To 299
    x = 10 + (i % 10) * 98
    y = 10 + (i / 10) * 22
    Select i % 3
      Case 0 : g = Track(RadButtonGadget(#PB_Any, x, y, 92, 20, "Botón"))
      Case 1 : g = Track(RadCheckBoxGadget(#PB_Any, x, y, 92, 20, "Casilla"))
      Case 2 : g = Track(RadStringGadget(#PB_Any, x, y, 92, 20, ""))
    EndSelect
    RadSetGadgetText(g, "Gadget " + Str(i))
    If i % 3 = 1 : RadSetGadgetState(g, #True) : EndIf
  Next
  EndTest("Crear 300 gadgets (+ texto y estado)")

  ;--- 2. Cambiar el tema global ---
  StartTest()
  For i = 1 To 6
    If i % 2 : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
    Pump()
  Next
  EndTest("Cambiar de tema x6 (300 gadgets)")

  ;--- 3. Muchos colores de un tema seguidos ---
  RadThemeCopy("Bench", "Light")
  RadSetGlobalTheme("Bench")
  StartTest()
  For c = 0 To 19
    RadThemeSetColor("Bench", c, RGB(200 + Random(55), 200 + Random(55), 200 + Random(55)))
  Next
  EndTest("20 colores de tema seguidos")
  RadSetGlobalTheme("Light")

  ;--- 4. Repintar sin cambios ---
  StartTest()
  For i = 1 To 5
    ForEach Created() : RadRefreshGadget(Created()) : Next
  Next
  EndTest("Repintar 300 gadgets x5")
  CloseBench()

  ;--- 4b. Gadgets de solo formas (una pasada) ---
  OpenBench("Solo formas")
  For i = 0 To 99
    Track(RadProgressBarGadget(#PB_Any, 10 + (i % 5) * 196, 10 + (i / 5) * 30, 186, 20, 0, 100))
  Next
  For i = 0 To 99
    Track(RadScrollBarGadget(#PB_Any, 10 + (i % 5) * 196, 640 - 30 - (i / 5) * 18, 186, 14, 0, 100, 10))
  Next
  StartTest()
  For i = 1 To 5
    ForEach Created() : RadRefreshGadget(Created()) : Next
  Next
  EndTest("Repintar 100 ProgressBar + 100 ScrollBar x5")
  CloseBench()

  ;--- 5. ListView grande ---
  OpenBench("ListView")
  g = Track(RadListViewGadget(#PB_Any, 10, 10, 300, 600))
  StartTest()
  For i = 1 To 20000
    RadAddGadgetItem(g, -1, "Elemento número " + Str(i))
  Next
  EndTest("ListView: añadir 20 000")
  StartTest()
  For i = 0 To 299
    RadSetGadgetState(g, i * 50)
    Pump()
  Next
  EndTest("ListView: 300 selecciones (con desplazamiento)")
  CloseBench()

  ;--- 6. ListIcon con textos que no caben ---
  OpenBench("ListIcon")
  g = Track(RadListIconGadget(#PB_Any, 10, 10, 960, 640, "Nombre", 120, #PB_ListIcon_FullRowSelect | #PB_ListIcon_GridLines))
  For c = 1 To 4 : RadAddGadgetColumn(g, c, "Columna " + Str(c), 120) : Next
  Text$ = "Un texto bastante largo que no cabe en la columna y hay que recortar"
  StartTest()
  For i = 1 To 5000
    RadAddGadgetItem(g, -1, Str(i) + " " + Text$ + #LF$ + Text$ + #LF$ + Text$ + #LF$ + Text$ + #LF$ + Text$)
  Next
  EndTest("ListIcon: añadir 5000 filas x5 columnas")
  StartTest()
  For i = 1 To 50 : RadRefreshGadget(g) : Next
  EndTest("ListIcon: repintar x50 (textos recortados)")
  CloseBench()

  ;--- 7. Tree ---
  OpenBench("Tree")
  g = Track(RadTreeGadget(#PB_Any, 10, 10, 400, 640))
  StartTest()
  For i = 1 To 300
    RadAddGadgetItem(g, -1, "Carpeta " + Str(i), 0, 0)
    For c = 1 To 9
      RadAddGadgetItem(g, -1, "Archivo " + Str(i) + "." + Str(c), 0, 1)
    Next
  Next
  EndTest("Tree: añadir 3000 nodos")
  StartTest()
  For i = 0 To RadCountGadgetItems(g) - 1 Step 10
    RadSetGadgetItemState(g, i, #PB_Tree_Expanded)
  Next
  EndTest("Tree: abrir 300 carpetas")
  StartTest()
  For i = 1 To 50 : RadRefreshGadget(g) : Next
  EndTest("Tree: repintar x50")
  CloseBench()

  ;--- 8. Editor ---
  OpenBench("Editor")
  g = Track(RadEditorGadget(#PB_Any, 10, 10, 600, 640, #PB_Editor_WordWrap))
  Text$ = ""
  For i = 1 To 5000
    Text$ = Text$ + "Línea " + Str(i) + " con algo de texto para que el ajuste de línea tenga trabajo de verdad." + #LF$
  Next
  StartTest()
  RadSetGadgetText(g, Text$)
  EndTest("Editor: poner 5000 líneas (ajuste)")
  StartTest()
  For i = 1 To 50 : RadRefreshGadget(g) : Next
  EndTest("Editor: repintar x50")
  StartTest()
  For i = 1 To 50
    RadSetGadgetItemText(g, 2500, "Línea cambiada " + Str(i) + " con algo de texto para que el ajuste de línea tenga trabajo.")
    Pump()
  Next
  EndTest("Editor: cambiar una línea x50 (como al escribir)")
  StartTest()
  For i = 1 To 10
    RadResizeGadget(g, 10, 10, 600 - i * 20, 640)
    Pump()
  Next
  EndTest("Editor: cambiar el ancho x10 (reajuste)")
  CloseBench()

  AddGadgetItem(#Results, -1, "Fin")
EndProcedure

Procedure.s ResultsText()
  Protected i, c, Line$, All$
  For i = 0 To CountGadgetItems(#Results) - 1
    Line$ = ""
    For c = 0 To 3
      If c : Line$ = Line$ + #TAB$ : EndIf
      Line$ = Line$ + GetGadgetItemText(#Results, i, c)
    Next
    All$ = All$ + Line$ + #LF$
  Next
  ProcedureReturn All$
EndProcedure

OpenWindow(#Win, 0, 0, 640, 460, "Radget " + #Radget_Version$ + " - Rendimiento", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
ListIconGadget(#Results, 10, 10, 620, 390, "Prueba", 330, #PB_ListIcon_FullRowSelect | #PB_ListIcon_GridLines)
AddGadgetColumn(#Results, 1, "ms", 70)
AddGadgetColumn(#Results, 2, "Dibujados", 90)
AddGadgetColumn(#Results, 3, "ms dibujando", 110)
ButtonGadget(#Run, 10, 412, 180, 34, "Ejecutar pruebas")
ButtonGadget(#Copy, 200, 412, 180, 34, "Copiar resultados")

Define Event
Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #Run
          DisableGadget(#Run, #True)
          RunAll()
          DisableGadget(#Run, #False)
        Case #Copy
          SetClipboardText(ResultsText())
      EndSelect
    Case #PB_Event_CloseWindow
      If EventWindow() = #Win : Break : EndIf
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 (Windows - x64)
; CursorPosition = 23
; Folding = --
; EnableXP
; DPIAware