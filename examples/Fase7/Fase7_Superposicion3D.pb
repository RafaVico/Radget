;==============================================================================
; Radget - Prueba: gadgets encima de una vista 3D (OGRE, OpenWindowedScreen)
;------------------------------------------------------------------------------
; Compilar con el motor 3D (OGRE) disponible. Una vista 3D (cubo girando sobre
; un suelo) ocupa la parte izquierda de la ventana y encima hay gadgets Radget,
; como las piezas flotantes de un editor de escenas.
;
; Qué comprobar:
;  1. ¿Se ven los gadgets encima de la vista 3D? (chips de arriba, barra flotante
;     de abajo, contador de fps, los dos recuadros de la derecha). ¿O quedan
;     debajo, o aparecen y desaparecen (parpadeo) mientras la escena se redibuja?
;  2. El botón NATIVO "Nativo" (arriba a la derecha de la vista): ¿se ve? Sirve
;     para saber si el problema (si lo hay) es de los canvas o de cualquier gadget.
;  3. Esquinas: todo lo que flota sobre el 3D usa el estilo "Square" (esquinas
;     rectas). El recuadro "Redondeado" es la comparación: sus esquinas no pueden
;     ser transparentes y se ven del color de fondo.
;  4. El contador de fps se redibuja cada medio segundo: ¿se actualiza bien?
;  5. Panel de la derecha: ocultar / mostrar las superposiciones, moverlas, y
;     "Redibujar en cada fotograma" (redibuja los chips 60 veces por segundo):
;     ¿afecta a los fps o produce parpadeo?
;  6. Pasar el ratón por encima de los chips y botones: animaciones y clics.
;  7. Redimensionar la ventana (la vista 3D se estira; los gadgets anclados).
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  ; encima de la vista 3D
  #Chip1
  #Chip2
  #Chip3
  #Bar
  #BarName
  #BarFocus
  #BarCopy
  #BarDelete
  #Fps
  #Square
  #Rounded
  #Native
  ; panel lateral
  #Side
  #ShowOverlays
  #MoveOverlays
  #EveryFrame
  #Spin3D
  #Log
EndEnumeration

Enumeration Meshes
  #MeshCube
  #MeshPlane
EndEnumeration

Enumeration Textures
  #TexCube
  #TexPlane
EndEnumeration

Enumeration Materials
  #MatCube
  #MatPlane
EndEnumeration

#Cam   = 0
#Light = 0
#Cube  = 0
#Plane = 1

#ViewX = 0
#ViewY = 0
#SideW = 260                      ; ancho del panel lateral

Define Event, Frames, LastFps = ElapsedMilliseconds(), Fps, Quit, Moved, i
Define OverlayDX

Procedure AddLog(Text$)
  AddGadgetItem(#Log, -1, Text$)
  SetGadgetState(#Log, CountGadgetItems(#Log) - 1)
EndProcedure

Procedure.i ColorTexture(Texture, Color, Grid)
  Protected i
  If CreateTexture(Texture, 64, 64) And StartDrawing(TextureOutput(Texture))
    Box(0, 0, 64, 64, Color)
    If Grid
      For i = 0 To 63 Step 16
        Line(i, 0, 1, 64, RGB(70, 80, 70)) : Line(0, i, 64, 1, RGB(70, 80, 70))
      Next
    EndIf
    StopDrawing()
    ProcedureReturn #True
  EndIf
  ProcedureReturn #False
EndProcedure

Procedure PlaceOverlays(dx)
  Protected w = WindowWidth(#Win) - #SideW, h = WindowHeight(#Win)
  RadResizeGadget(#Chip1, 12 + dx, 12, 116, 26)
  RadResizeGadget(#Chip2, 134 + dx, 12, 100, 26)
  RadResizeGadget(#Chip3, 240 + dx, 12, 160, 26)
  RadResizeGadget(#Bar, (w - 200) / 2 + dx, h - 64, 200, 40)
  RadResizeGadget(#Fps, w - 170 + dx, h - 50, 150, 26)
  RadResizeGadget(#Square, w - 130 + dx, 60, 110, 60)
  RadResizeGadget(#Rounded, w - 130 + dx, 130, 110, 60)
  ResizeGadget(#Native, w - 130 + dx, 12, 110, 32)
EndProcedure

;--- 3D ------------------------------------------------------------------------------

If InitEngine3D() = 0
  MessageRequester("Radget", "No se ha podido iniciar el motor 3D (OGRE).")
  End
EndIf
InitSprite()

; tema oscuro como el de la captura de referencia
RadThemeCopy("Editor", "Dark")
RadThemeSetColor("Editor", #RadColor_WindowBack, RGB(22, 24, 28))
RadThemeSetColor("Editor", #RadColor_Surface,    RGB(22, 24, 28))
RadThemeSetColor("Editor", #RadColor_Control,    RGB(33, 36, 42))
RadThemeSetColor("Editor", #RadColor_Field,      RGB(26, 28, 33))
RadThemeSetColor("Editor", #RadColor_Border,     RGB(48, 52, 60))
RadThemeSetColor("Editor", #RadColor_Accent,     RGB(245, 166, 35))
RadThemeSetColor("Editor", #RadColor_AccentText, RGB(25, 20, 10))
RadThemeSetColor("Editor", #RadColor_FocusRing,  RGB(245, 166, 35))
RadThemeSetValue("Editor", #RadValue_Radius, 8)
RadSetGlobalTheme("Editor")

OpenWindow(#Win, 0, 0, 1100, 680, "Radget " + #Radget_Version$ + " - Gadgets sobre 3D", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered)
WindowBounds(#Win, 800, 500, #PB_Ignore, #PB_Ignore)
RadApplyThemeToWindow(#Win)

; vista 3D: toda la ventana salvo el panel lateral (se estira con la ventana)
If OpenWindowedScreen(WindowID(#Win), #ViewX, #ViewY, WindowWidth(#Win) - #SideW, WindowHeight(#Win), #True, #SideW, 0) = 0
  MessageRequester("Radget", "No se ha podido abrir la pantalla 3D.")
  End
EndIf

ColorTexture(#TexCube, RGB(190, 196, 210), #False)
ColorTexture(#TexPlane, RGB(40, 52, 40), #True)
CreateMaterial(#MatCube, TextureID(#TexCube))
CreateMaterial(#MatPlane, TextureID(#TexPlane))
CreateCube(#MeshCube, 2)
CreatePlane(#MeshPlane, 30, 30, 1, 1, 8, 8)
CreateEntity(#Cube, MeshID(#MeshCube), MaterialID(#MatCube), 0, 1.2, 0)
CreateEntity(#Plane, MeshID(#MeshPlane), MaterialID(#MatPlane))
CreateLight(#Light, RGB(255, 255, 240), 10, 20, 10)
AmbientColor(RGB(90, 90, 100))
CreateCamera(#Cam, 0, 0, 100, 100)
CameraBackColor(#Cam, RGB(44, 48, 70))
MoveCamera(#Cam, 6, 5, 8, #PB_Absolute)
CameraLookAt(#Cam, 0, 1, 0)

;--- gadgets encima de la vista 3D (creados después de la pantalla) ----------------

RadButtonGadget(#Chip1, 0, 0, 10, 10, "Perspectiva")
RadSetGadgetStyle(#Chip1, "Chip Square")
RadButtonGadget(#Chip2, 0, 0, 10, 10, "Iluminado")
RadSetGadgetStyle(#Chip2, "Chip Square")
RadButtonGadget(#Chip3, 0, 0, 10, 10, "Sombras: aditivas")
RadSetGadgetStyle(#Chip3, "Chip Square")

RadContainerGadget(#Bar, 0, 0, 10, 10, #PB_Container_Flat)
RadSetGadgetStyle(#Bar, "Card Square")
  RadTextGadget(#BarName, 12, 10, 70, 22, "Molino")
  RadButtonGadget(#BarFocus, 86, 5, 34, 30, "◎")
  RadSetGadgetStyle(#BarFocus, "Flat")
  RadButtonGadget(#BarCopy, 122, 5, 34, 30, "⧉")
  RadSetGadgetStyle(#BarCopy, "Flat")
  RadButtonGadget(#BarDelete, 158, 5, 34, 30, "✕")
  RadSetGadgetStyle(#BarDelete, "Flat")
RadCloseGadgetList()

RadTextGadget(#Fps, 0, 0, 10, 10, "", #PB_Text_Border | #PB_Text_Center)
RadSetGadgetStyle(#Fps, "Key Square")

RadContainerGadget(#Square, 0, 0, 10, 10, #PB_Container_Flat)
RadSetGadgetStyle(#Square, "Card")
  RadTextGadget(#PB_Any, 10, 18, 90, 22, "Recto", #PB_Text_Center)
RadCloseGadgetList()
RadSetGadgetStyle(#Square, "Card Square")

RadContainerGadget(#Rounded, 0, 0, 10, 10, #PB_Container_Flat)
RadSetGadgetStyle(#Rounded, "Card")
  RadTextGadget(#PB_Any, 10, 18, 90, 22, "Redondeado", #PB_Text_Center)
RadCloseGadgetList()

ButtonGadget(#Native, 0, 0, 10, 10, "Nativo")

;--- panel lateral (fuera de la vista 3D) -------------------------------------------

RadContainerGadget(#Side, WindowWidth(#Win) - #SideW, 0, #SideW, WindowHeight(#Win))
RadSetGadgetAnchor(#Side, #RadAnchor_Top | #RadAnchor_Bottom | #RadAnchor_Right)
  RadCheckBoxGadget(#ShowOverlays, 16, 16, 228, 26, "Mostrar superposiciones")
  RadSetGadgetState(#ShowOverlays, #True)
  RadCheckBoxGadget(#MoveOverlays, 16, 48, 228, 26, "Moverlas (vaivén)")
  RadCheckBoxGadget(#EveryFrame, 16, 80, 228, 26, "Redibujar en cada fotograma")
  RadCheckBoxGadget(#Spin3D, 16, 112, 228, 26, "Girar el cubo")
  RadSetGadgetState(#Spin3D, #True)
  ListViewGadget(#Log, 16, 152, 228, 400)
RadCloseGadgetList()

PlaceOverlays(0)
AddLog("Vista 3D abierta")

;--- bucle -------------------------------------------------------------------------

Repeat
  Repeat
    Event = WindowEvent()
    Select Event
      Case #PB_Event_CloseWindow
        Quit = #True
      Case #PB_Event_SizeWindow
        PlaceOverlays(OverlayDX)
      Case #PB_Event_Gadget
        Select EventGadget()
          Case #Chip1, #Chip2, #Chip3, #BarFocus, #BarCopy, #BarDelete
            If RadEventType() = #PB_EventType_LeftClick
              AddLog("Clic: " + RadGetGadgetText(EventGadget()))
            EndIf
          Case #Native
            AddLog("Clic: botón nativo")
          Case #ShowOverlays
            If RadEventType() = #PB_EventType_LeftClick
              For i = #Chip1 To #Rounded
                If i <> #BarName And i <> #BarFocus And i <> #BarCopy And i <> #BarDelete
                  RadHideGadget(i, Bool(RadGetGadgetState(#ShowOverlays) = 0))
                EndIf
              Next
              HideGadget(#Native, Bool(RadGetGadgetState(#ShowOverlays) = 0))
            EndIf
        EndSelect
    EndSelect
  Until Event = 0

  If RadGetGadgetState(#Spin3D) : RotateEntity(#Cube, 0, 0.6, 0, #PB_Relative) : EndIf

  If RadGetGadgetState(#MoveOverlays)
    OverlayDX = Round(Sin(ElapsedMilliseconds() / 600.0) * 40, #PB_Round_Nearest)
    PlaceOverlays(OverlayDX)
    Moved = #True
  ElseIf Moved
    OverlayDX = 0 : PlaceOverlays(0) : Moved = #False
  EndIf

  If RadGetGadgetState(#EveryFrame)
    RadRefreshGadget(#Chip1) : RadRefreshGadget(#Chip2) : RadRefreshGadget(#Chip3)
  EndIf

  RenderWorld()
  FlipBuffers()

  Frames + 1
  If ElapsedMilliseconds() - LastFps >= 500
    Fps = Frames * 1000 / (ElapsedMilliseconds() - LastFps)
    Frames = 0 : LastFps = ElapsedMilliseconds()
    RadSetGadgetText(#Fps, Str(Fps) + " fps · 2 objetos")
  EndIf
Until Quit

; IDE Options = PureBasic 6.50 (Windows - x64)
; CursorPosition = 29
; Folding = -
; EnableXP
; DPIAware