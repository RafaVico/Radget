;==============================================================================
; Radget - Demo: editor de escenas
;------------------------------------------------------------------------------
; Interfaz de un editor de escenas hecha solo con gadgets Radget (y una vista 3D
; de OGRE). Reproduce la captura de referencia del proyecto.
;
;  - Barra de menú (Radget, con #RadMenu_NoClient: sin contenedor, para no tapar
;    la vista 3D; todo se coloca RadMenuHeight() más abajo). Clic derecho en el
;    árbol: menú contextual (RadSetGadgetPopupMenu).
;  - Barra superior: pestañas de documento (el punto = sin guardar; Ctrl+S
;    guarda), herramientas, Mundo/Local, rejilla, Ejecutar.
;  - Izquierda: escena (búsqueda, árbol con iconos de color e insignias, añadir
;    objeto) y prefabs.
;  - Centro: vista 3D con piezas flotantes rectas (estilo "Square"). Sin OGRE se
;    ve un recuadro en su lugar (#Demo3D = #False para probarlo).
;  - Abajo: recursos, registro y consola.
;  - Derecha: inspector del objeto elegido en el árbol. Posición, rotación y
;    escala mueven el objeto en 3D; el comportamiento "Rotador" lo hace girar
;    (velocidad y eje), y se puede desactivar.
;  - Iconos: los generales son los de Radget (RadSymbolImage); los propios de un
;    editor 3D están dibujados en MakeIcons(). Todos se tiñen con #RadIcon_Tint.
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

#Demo3D = #True                   ; #False: sin vista 3D (no hace falta OGRE)

;--- Constantes ---------------------------------------------------------------------

Enumeration Windows
  #Win
EndEnumeration

Enumeration Menus
  #MenuSave = 1
  #MenuNewLevel
  #MenuQuit
  #MenuDuplicate
  #MenuDelete
  #MenuFocus
  #MenuGrid
  #MenuStats
  #MenuRun
  #MenuAbout
EndEnumeration

Enumeration Images
  #IcoLogo
  #IcoCube
  #IcoLayers
  #IcoBox
  #IcoSound
  #IcoPlayer
  #IcoCamera
  #IcoSun
  #IcoCoin
  #IcoPortal
  #IcoPin
  #IcoMove
  #IcoScale
  #IcoGrid
  #IcoFocus
  #IcoHex
  #IcoMusic
  #IcoFx
  #IcoDotGreen
  #IcoDotYellow
  #ImgWood
  #ImgGrass
  #ImgSphere
  #ImgAxes
EndEnumeration

Enumeration Fonts
  #FontTitle
  #FontBold
  #FontMono
EndEnumeration

#TopH    = 54                     ; barra superior
#StatusH = 28                     ; barra de estado
#LeftW   = 260                    ; columna izquierda (con margen)
#RightW  = 380                    ; inspector
#BottomH = 190                    ; recursos / registro / consola

CompilerSelect #PB_Compiler_OS
  CompilerCase #PB_OS_Windows : #SansFont$ = "Segoe UI"     : #MonoFont$ = "Consolas"
  CompilerCase #PB_OS_MacOS   : #SansFont$ = "Helvetica Neue" : #MonoFont$ = "Menlo"
  CompilerDefault             : #SansFont$ = "Sans"          : #MonoFont$ = "Monospace"
CompilerEndSelect

;--- Datos de la escena --------------------------------------------------------------

Structure SceneObject
  Name$
  Kind$               ; subtítulo del inspector
  Icon.i
  IconColor.i         ; -1 = el del texto
  Badge$
  BadgeColor.i
  Level.i
  Entity.i            ; entidad 3D (-1 = ninguna)
  Pos.d[3]
  Rot.d[3]
  Scl.d[3]
EndStructure

Global Dim Obj.SceneObject(40)
Global ObjCount, Selected = -1, Modified, Running

; gadgets (#PB_Any)
Global gDocs, gAddDoc, gTools, gSpace, gGrid, gSaved, gRun
Global gSide, gSearch, gSceneInfo, gTree, gAddObj, gPrefabs, gKey, gKeyText
Global gChip1, gChip2, gChip3, gAxes, gBar, gBarName, gBarFocus, gBarCopy, gBarDel, gFps, gNoView
Global gBottomTabs, gPath, gAssets, gLog, gConsole
Global gInsp, gHeadIcon, gHeadName, gHeadSub
Global Dim gNum(2, 2)             ; [fila: 0 pos, 1 rot, 2 escala][eje]
Global gRotActive, gRotSpeed, gRotAxis, gMarkActive, gAddBehaviour
Global gStatusLeft, gStatusRight, gStatusVer
Global Use3D, Camera
Global Dim AxisEntity(2)          ; ejes del objeto elegido (X, Y, Z)
Global Syncing
Global gMainMenu, gTreeMenu, gMenuH  ; menús y alto de la barra de menú

;--- Iconos (vectoriales, blancos: se tiñen con #RadIcon_Tint) -----------------------
; Los iconos generales (buscar, añadir, copiar, borrar, ajustes, play/stop, casa...)
; son los de Radget: RadSymbolImage(#RadSymbol_*). Aquí solo los propios de un
; editor 3D (cubo, cámara, sol, moneda, portal, mover, escalar...).

Procedure.i BeginIcon(Image, Size = 32)
  If CreateImage(Image, Size, Size, 32, #PB_Image_Transparent) And StartVectorDrawing(ImageVectorOutput(Image))
    VectorSourceColor(RGBA(255, 255, 255, 255))
    ProcedureReturn #True
  EndIf
  ProcedureReturn #False
EndProcedure

Macro Stroke(w = 2.6)
  StrokePath(w, #PB_Path_RoundEnd | #PB_Path_RoundCorner)
EndMacro

Procedure MakeIcons()
  Protected i
  If BeginIcon(#IcoCube)
    MovePathCursor(16, 5) : AddPathLine(27, 10) : AddPathLine(27, 22) : AddPathLine(16, 27) : AddPathLine(5, 22) : AddPathLine(5, 10) : ClosePath()
    MovePathCursor(5, 10) : AddPathLine(16, 15) : AddPathLine(27, 10) : MovePathCursor(16, 15) : AddPathLine(16, 27)
    Stroke() : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoLayers)
    MovePathCursor(16, 6) : AddPathLine(27, 12) : AddPathLine(16, 18) : AddPathLine(5, 12) : ClosePath()
    MovePathCursor(5, 17) : AddPathLine(16, 23) : AddPathLine(27, 17)
    MovePathCursor(5, 22) : AddPathLine(16, 28) : AddPathLine(27, 22)
    Stroke() : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoBox)
    AddPathBox(7, 7, 18, 18) : Stroke() : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoSound)
    MovePathCursor(6, 12) : AddPathLine(11, 12) : AddPathLine(17, 7) : AddPathLine(17, 25) : AddPathLine(11, 20) : AddPathLine(6, 20) : ClosePath()
    MovePathCursor(22, 12) : AddPathLine(25, 16) : AddPathLine(22, 20)
    Stroke() : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoPlayer)
    AddPathCircle(16, 8, 4) : MovePathCursor(16, 13) : AddPathLine(16, 21) : MovePathCursor(9, 15) : AddPathLine(23, 15)
    MovePathCursor(16, 21) : AddPathLine(11, 28) : MovePathCursor(16, 21) : AddPathLine(21, 28)
    Stroke() : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoCamera)
    AddPathBox(5, 10, 16, 13) : MovePathCursor(21, 14) : AddPathLine(27, 11) : AddPathLine(27, 22) : AddPathLine(21, 19)
    Stroke() : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoSun)
    AddPathCircle(16, 16, 5)
    For i = 0 To 7
      MovePathCursor(16 + Cos(Radian(i * 45)) * 9, 16 + Sin(Radian(i * 45)) * 9)
      AddPathLine(16 + Cos(Radian(i * 45)) * 12, 16 + Sin(Radian(i * 45)) * 12)
    Next
    Stroke(2.4) : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoCoin)
    AddPathCircle(16, 16, 11) : Stroke() : AddPathCircle(16, 16, 5) : FillPath() : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoPortal)
    AddPathEllipse(16, 16, 7, 12) : Stroke() : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoPin)
    AddPathCircle(16, 12, 7) : MovePathCursor(16, 19) : AddPathLine(16, 28) : Stroke() : AddPathCircle(16, 12, 2.5) : FillPath() : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoMove)
    MovePathCursor(16, 4) : AddPathLine(16, 28) : MovePathCursor(4, 16) : AddPathLine(28, 16)
    MovePathCursor(12, 8) : AddPathLine(16, 4) : AddPathLine(20, 8) : MovePathCursor(12, 24) : AddPathLine(16, 28) : AddPathLine(20, 24)
    MovePathCursor(8, 12) : AddPathLine(4, 16) : AddPathLine(8, 20) : MovePathCursor(24, 12) : AddPathLine(28, 16) : AddPathLine(24, 20)
    Stroke() : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoScale)
    AddPathBox(5, 14, 13, 13) : MovePathCursor(15, 17) : AddPathLine(27, 5) : MovePathCursor(19, 5) : AddPathLine(27, 5) : AddPathLine(27, 13)
    Stroke() : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoGrid)
    AddPathBox(5, 5, 22, 22) : MovePathCursor(12, 5) : AddPathLine(12, 27) : MovePathCursor(20, 5) : AddPathLine(20, 27)
    MovePathCursor(5, 12) : AddPathLine(27, 12) : MovePathCursor(5, 20) : AddPathLine(27, 20)
    Stroke(2) : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoFocus)
    MovePathCursor(5, 11) : AddPathLine(5, 5) : AddPathLine(11, 5) : MovePathCursor(21, 5) : AddPathLine(27, 5) : AddPathLine(27, 11)
    MovePathCursor(27, 21) : AddPathLine(27, 27) : AddPathLine(21, 27) : MovePathCursor(11, 27) : AddPathLine(5, 27) : AddPathLine(5, 21)
    Stroke() : AddPathCircle(16, 16, 3) : FillPath() : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoHex)
    For i = 0 To 5
      If i = 0
        MovePathCursor(16 + Cos(Radian(i * 60 - 90)) * 11, 16 + Sin(Radian(i * 60 - 90)) * 11)
      Else
        AddPathLine(16 + Cos(Radian(i * 60 - 90)) * 11, 16 + Sin(Radian(i * 60 - 90)) * 11)
      EndIf
    Next
    ClosePath() : Stroke() : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoMusic)
    AddPathCircle(10, 23, 4) : AddPathCircle(23, 21, 4) : FillPath()
    MovePathCursor(14, 23) : AddPathLine(14, 7) : AddPathLine(27, 5) : AddPathLine(27, 21) : Stroke() : StopVectorDrawing()
  EndIf
  If BeginIcon(#IcoFx)
    AddPathCircle(16, 16, 11) : MovePathCursor(5, 16) : AddPathLine(27, 16) : Stroke() : StopVectorDrawing()
  EndIf
  ; logo: cuadrado naranja con un cubo oscuro
  If CreateImage(#IcoLogo, 64, 64, 32, #PB_Image_Transparent) And StartVectorDrawing(ImageVectorOutput(#IcoLogo))
    VectorSourceColor(RGBA(245, 166, 35, 255))
    AddPathCircle(14, 14, 14) : AddPathCircle(50, 14, 14) : AddPathCircle(14, 50, 14) : AddPathCircle(50, 50, 14)
    AddPathBox(14, 0, 36, 64) : AddPathBox(0, 14, 64, 36) : FillPath()
    VectorSourceColor(RGBA(40, 28, 10, 255))
    MovePathCursor(32, 14) : AddPathLine(48, 22) : AddPathLine(48, 42) : AddPathLine(32, 50) : AddPathLine(16, 42) : AddPathLine(16, 22) : ClosePath()
    MovePathCursor(16, 22) : AddPathLine(32, 30) : AddPathLine(48, 22) : MovePathCursor(32, 30) : AddPathLine(32, 50)
    StrokePath(4, #PB_Path_RoundEnd | #PB_Path_RoundCorner)
    StopVectorDrawing()
  EndIf
  ; puntos de color
  If CreateImage(#IcoDotGreen, 32, 32, 32, #PB_Image_Transparent) And StartVectorDrawing(ImageVectorOutput(#IcoDotGreen))
    VectorSourceColor(RGBA(70, 190, 110, 255)) : AddPathCircle(16, 16, 7) : FillPath() : StopVectorDrawing()
  EndIf
  If CreateImage(#IcoDotYellow, 32, 32, 32, #PB_Image_Transparent) And StartVectorDrawing(ImageVectorOutput(#IcoDotYellow))
    VectorSourceColor(RGBA(250, 205, 70, 255)) : AddPathCircle(16, 16, 13) : FillPath() : StopVectorDrawing()
  EndIf
  ; texturas de los recursos
  If CreateImage(#ImgWood, 96, 96) And StartDrawing(ImageOutput(#ImgWood))
    Box(0, 0, 96, 96, RGB(120, 82, 52))
    For i = 0 To 95 Step 6 : Line(0, i + Random(3), 96, 1, RGB(100, 66, 40)) : Next
    StopDrawing()
  EndIf
  If CreateImage(#ImgGrass, 96, 96) And StartDrawing(ImageOutput(#ImgGrass))
    Box(0, 0, 96, 96, RGB(48, 128, 72))
    For i = 1 To 300 : Plot(Random(95), Random(95), RGB(40 + Random(30), 110 + Random(40), 60)) : Next
    StopDrawing()
  EndIf
  ; esfera del material
  If CreateImage(#ImgSphere, 64, 64, 32, #PB_Image_Transparent) And StartVectorDrawing(ImageVectorOutput(#ImgSphere))
    For i = 28 To 1 Step -1
      VectorSourceColor(RGBA(140 + (28 - i) * 4, 140 + (28 - i) * 4, 150 + (28 - i) * 3, 255))
      AddPathCircle(32 - (28 - i) * 0.35, 32 - (28 - i) * 0.35, i) : FillPath()
    Next
    StopVectorDrawing()
  EndIf
  ; indicador de ejes de la vista
  If CreateImage(#ImgAxes, 96, 96, 32, #PB_Image_Transparent) And StartVectorDrawing(ImageVectorOutput(#ImgAxes))
    VectorSourceColor(RGBA(110, 200, 110, 255)) : MovePathCursor(48, 52) : AddPathLine(48, 18) : StrokePath(5, #PB_Path_RoundEnd)
    VectorSourceColor(RGBA(235, 95, 95, 255))  : MovePathCursor(48, 52) : AddPathLine(78, 66) : StrokePath(5, #PB_Path_RoundEnd)
    VectorSourceColor(RGBA(90, 140, 240, 255)) : MovePathCursor(48, 52) : AddPathLine(22, 70) : StrokePath(5, #PB_Path_RoundEnd)
    VectorSourceColor(RGBA(230, 230, 230, 255)) : AddPathCircle(48, 52, 5) : FillPath()
    StopVectorDrawing()
  EndIf
EndProcedure

;--- Utilidades ------------------------------------------------------------------------

Procedure.i MaxI(a, b)
  If a > b : ProcedureReturn a : EndIf
  ProcedureReturn b
EndProcedure

; Ancho (lógico) de un texto con una fuente (0 = la del sistema), para dar a
; cada gadget el ancho que necesita su texto
Global MeasureImg

Procedure.i TextPx(Text$, FontID = 0)
  Protected w, Scale.d = DesktopResolutionX()
  If MeasureImg = 0 : MeasureImg = CreateImage(#PB_Any, 8, 8) : EndIf
  If FontID = 0 : FontID = GetGadgetFont(#PB_Default) : EndIf
  If StartDrawing(ImageOutput(MeasureImg))
    DrawingFont(FontID)
    w = TextWidth(Text$)
    StopDrawing()
  EndIf
  If Scale <= 0 : Scale = 1 : EndIf
  ProcedureReturn Round(w / Scale, #PB_Round_Up)
EndProcedure

; Imagen ajustada a su recuadro
Procedure.i Img(x, y, w, h, Image)
  Protected g = RadImageGadget(#PB_Any, x, y, w, h, ImageID(Image))
  RadSetGadgetAttribute(g, #RadImage_Fit, #True)
  ProcedureReturn g
EndProcedure

Procedure AddLog(Text$)
  RadAddGadgetItem(gLog, -1, FormatDate("%hh:%ii:%ss", Date()) + "  " + Text$)
  RadFlushRedraws()
  RadSetGadgetState(gLog, RadCountGadgetItems(gLog) - 1)
EndProcedure

Declare PlaceAddDoc()

Procedure SetModified(State)
  Modified = State
  If State
    RadSetGadgetItemBadge(gDocs, RadGetGadgetState(gDocs), "")
    RadSetGadgetText(gSaved, "Sin guardar")
  Else
    RadSetGadgetItemBadge(gDocs, RadGetGadgetState(gDocs), "", #RadBadge_None)
    RadSetGadgetText(gSaved, "Guardado " + FormatDate("%hh:%ii", Date()))
  EndIf
  PlaceAddDoc()                       ; el punto cambia el ancho de la pestaña
EndProcedure

Procedure PlaceAddDoc()
  RadFlushRedraws()
  RadResizeGadget(gAddDoc, GadgetX(gDocs) + RadGetGadgetAttribute(gDocs, #RadSegment_ContentWidth) + 4, gMenuH + 12, 30, 30)
EndProcedure

Procedure.i NewObject(Name$, Kind$, Icon, IconColor, Level, Badge$ = "", BadgeColor = #PB_Default)
  Protected i = ObjCount
  ObjCount = ObjCount + 1
  Obj(i)\Name$ = Name$ : Obj(i)\Kind$ = Kind$ : Obj(i)\Icon = Icon : Obj(i)\IconColor = IconColor
  Obj(i)\Level = Level : Obj(i)\Badge$ = Badge$ : Obj(i)\BadgeColor = BadgeColor : Obj(i)\Entity = -1
  Obj(i)\Scl[0] = 1 : Obj(i)\Scl[1] = 1 : Obj(i)\Scl[2] = 1
  ProcedureReturn i
EndProcedure

Procedure SetTransform(i, px.d, py.d, pz.d, ry.d = 0, sx.d = 1, sy.d = 1, sz.d = 1)
  Obj(i)\Pos[0] = px : Obj(i)\Pos[1] = py : Obj(i)\Pos[2] = pz
  Obj(i)\Rot[1] = ry
  Obj(i)\Scl[0] = sx : Obj(i)\Scl[1] = sy : Obj(i)\Scl[2] = sz
EndProcedure

;--- 3D --------------------------------------------------------------------------------

Procedure.i ColorMaterial(Color)
  Protected Tex = CreateTexture(#PB_Any, 8, 8)
  If Tex And StartDrawing(TextureOutput(Tex))
    Box(0, 0, 8, 8, Color)
    StopDrawing()
  EndIf
  ProcedureReturn CreateMaterial(#PB_Any, TextureID(Tex))
EndProcedure

Procedure ApplyTransform(i)
  Protected e = Obj(i)\Entity
  If Use3D = #False Or e = -1 Or IsEntity(e) = 0 : ProcedureReturn : EndIf
  MoveEntity(e, Obj(i)\Pos[0], Obj(i)\Pos[1], Obj(i)\Pos[2], #PB_Absolute)
  RotateEntity(e, Obj(i)\Rot[0], Obj(i)\Rot[1], Obj(i)\Rot[2], #PB_Absolute)
  ScaleEntity(e, Obj(i)\Scl[0], Obj(i)\Scl[1], Obj(i)\Scl[2], #PB_Absolute)
  If i = Selected
    For e = 0 To 2
      If AxisEntity(e) : MoveEntity(AxisEntity(e), Obj(i)\Pos[0], Obj(i)\Pos[1], Obj(i)\Pos[2], #PB_Absolute) : EndIf
    Next
  EndIf
EndProcedure

Procedure.i AddEntity(i, Mesh, Material)
  Obj(i)\Entity = CreateEntity(#PB_Any, MeshID(Mesh), MaterialID(Material))
  ApplyTransform(i)
  ProcedureReturn Obj(i)\Entity
EndProcedure

Procedure Build3D()
  Protected Cube, Cone, Cyl, Sphere, Torus, Plane, Axis, e, i, z
  Protected MatWall, MatRoof, MatMill, MatPlayer, MatCoin, MatPortal, MatTrunk, MatLeaf, MatGround, Tex
  Cube   = CreateCube(#PB_Any, 1)
  Cone   = CreateCone(#PB_Any, 1, 1, 4, 1)
  Cyl    = CreateCylinder(#PB_Any, 0.5, 1)
  Sphere = CreateSphere(#PB_Any, 0.5)
  Torus  = CreateTorus(#PB_Any, 0.8, 0.12)
  Plane  = CreatePlane(#PB_Any, 40, 40, 1, 1, 20, 20)

  ; suelo con rejilla
  Tex = CreateTexture(#PB_Any, 64, 64)
  If Tex And StartDrawing(TextureOutput(Tex))
    Box(0, 0, 64, 64, RGB(38, 48, 38))
    Line(0, 0, 64, 1, RGB(70, 84, 70)) : Line(0, 0, 1, 64, RGB(70, 84, 70))
    StopDrawing()
  EndIf
  MatGround = CreateMaterial(#PB_Any, TextureID(Tex))
  CreateEntity(#PB_Any, MeshID(Plane), MaterialID(MatGround))

  MatWall   = ColorMaterial(RGB(178, 112, 72))
  MatRoof   = ColorMaterial(RGB(200, 80, 60))
  MatMill   = ColorMaterial(RGB(186, 192, 208))
  MatPlayer = ColorMaterial(RGB(80, 130, 245))
  MatCoin   = ColorMaterial(RGB(245, 200, 60))
  MatPortal = ColorMaterial(RGB(190, 140, 255))
  MatTrunk  = ColorMaterial(RGB(110, 80, 50))
  MatLeaf   = ColorMaterial(RGB(52, 130, 76))

  ; objetos de la escena (las casas llevan un tejado decorativo aparte)
  For i = 0 To ObjCount - 1
    Select Obj(i)\Name$
      Case "Casa", "Casa_2"
        AddEntity(i, Cube, MatWall)
        e = CreateEntity(#PB_Any, MeshID(Cone), MaterialID(MatRoof), Obj(i)\Pos[0], Obj(i)\Pos[1] + Obj(i)\Scl[1] / 2 + 0.6, Obj(i)\Pos[2])
        ScaleEntity(e, Obj(i)\Scl[0] * 0.85, 1.2, Obj(i)\Scl[2] * 0.85, #PB_Absolute)
        RotateEntity(e, 0, 45 + Obj(i)\Rot[1], 0, #PB_Absolute)
      Case "Molino" : AddEntity(i, Cube, MatMill)
      Case "Jugador" : AddEntity(i, Cyl, MatPlayer)
      Case "Moneda" : AddEntity(i, Cyl, MatCoin)
      Case "PortalNivel2" : AddEntity(i, Torus, MatPortal)
    EndSelect
  Next

  ; árboles
  For i = 0 To 3
    z = -8 + (i % 2) * 15                     ; entero aparte: % no vale en una expresión decimal
    CreateEntity(#PB_Any, MeshID(Cyl), MaterialID(MatTrunk), -9 + i * 6, 0.6, z)
    e = CreateEntity(#PB_Any, MeshID(Sphere), MaterialID(MatLeaf), -9 + i * 6, 2, z)
    ScaleEntity(e, 2.4, 2.4, 2.4, #PB_Absolute)
  Next

  ; ejes del objeto elegido (tres líneas que se mueven juntas)
  Axis = CreateLine3D(#PB_Any, 0, 0, 0, RGB(235, 95, 95), 2.5, 0, 0, RGB(235, 95, 95))
  AxisEntity(0) = CreateEntity(#PB_Any, MeshID(Axis), #PB_Material_None)
  Axis = CreateLine3D(#PB_Any, 0, 0, 0, RGB(110, 200, 110), 0, 3, 0, RGB(110, 200, 110))
  AxisEntity(1) = CreateEntity(#PB_Any, MeshID(Axis), #PB_Material_None)
  Axis = CreateLine3D(#PB_Any, 0, 0, 0, RGB(90, 140, 240), 0, 0, 2.5, RGB(90, 140, 240))
  AxisEntity(2) = CreateEntity(#PB_Any, MeshID(Axis), #PB_Material_None)

  CreateLight(#PB_Any, RGB(255, 248, 230), 20, 30, 12)
  AmbientColor(RGB(95, 95, 110))
  Camera = CreateCamera(#PB_Any, 0, 0, 100, 100)
  CameraBackColor(Camera, RGB(42, 46, 72))
  MoveCamera(Camera, 11, 8, 13, #PB_Absolute)
  CameraLookAt(Camera, 0, 0.5, 0)
EndProcedure

;--- Inspector ---------------------------------------------------------------------------

Procedure ShowObject(i)
  Protected r, a, *o.SceneObject
  If i < 0 Or i >= ObjCount : ProcedureReturn : EndIf
  Selected = i
  *o = @Obj(i)
  Syncing = #True
  RadSetGadgetText(gHeadName, *o\Name$)
  RadSetGadgetText(gHeadSub, *o\Kind$ + " · id " + Str(i))
  RadSetGadgetIcon(gHeadIcon, *o\Icon, #RadIcon_Tint, 18)
  If *o\IconColor <> -1 : RadSetGadgetColor(gHeadIcon, #PB_Gadget_FrontColor, *o\IconColor) : Else : RadSetGadgetColor(gHeadIcon, #PB_Gadget_FrontColor, #PB_Default) : EndIf
  For a = 0 To 2
    RadSetGadgetValue(gNum(0, a), *o\Pos[a])
    RadSetGadgetValue(gNum(1, a), *o\Rot[a])
    RadSetGadgetValue(gNum(2, a), *o\Scl[a])
  Next
  For r = 0 To 2
    For a = 0 To 2
      RadDisableGadget(gNum(r, a), Bool(*o\Entity = -1))
    Next
  Next
  RadSetGadgetText(gBarName, *o\Name$)
  Syncing = #False
  If Use3D
    For a = 0 To 2
      If AxisEntity(a)
        HideEntity(AxisEntity(a), Bool(*o\Entity = -1))
        MoveEntity(AxisEntity(a), *o\Pos[0], *o\Pos[1], *o\Pos[2], #PB_Absolute)
      EndIf
    Next
  EndIf
EndProcedure

Procedure NumberChanged(Gadget)
  Protected r, a, v.d
  If Syncing Or Selected < 0 : ProcedureReturn : EndIf
  For r = 0 To 2
    For a = 0 To 2
      If gNum(r, a) = Gadget
        v = RadGetGadgetValue(Gadget)
        Select r
          Case 0 : Obj(Selected)\Pos[a] = v
          Case 1 : Obj(Selected)\Rot[a] = v
          Case 2 : Obj(Selected)\Scl[a] = v
        EndSelect
        ApplyTransform(Selected)
        If Modified = #False : SetModified(#True) : EndIf
        ProcedureReturn
      EndIf
    Next
  Next
EndProcedure

; Crea una tarjeta (Container "Card") y la deja abierta
Procedure.i Card(x, y, w, h)
  Protected g = RadContainerGadget(#PB_Any, x, y, w, h, #PB_Container_Flat)
  RadSetGadgetStyle(g, "Card")
  ProcedureReturn g
EndProcedure

Procedure.i Caption(x, y, w, Text$)
  Protected g = RadTextGadget(#PB_Any, x, y, w, 20, Text$)
  RadSetGadgetStyle(g, "Caption")
  ProcedureReturn g
EndProcedure

; Chip: w = 0 -> el ancho de su texto
Procedure.i Chip(x, y, w, Text$, Style$ = "Chip")
  Protected g
  If w <= 0 : w = TextPx(Text$) + 28 : EndIf
  g = RadButtonGadget(#PB_Any, x, y, w, 26, Text$)
  RadSetGadgetStyle(g, Style$)
  ProcedureReturn g
EndProcedure

; Chip en una fila que pasa a la siguiente si no cabe (*x, *y: posición siguiente)
Procedure FlowChip(Text$, Style$, *x.Integer, *y.Integer, MaxX)
  Protected w = TextPx(Text$) + 28
  If *x\i + w > MaxX And *x\i > 12
    *x\i = 12 : *y\i = *y\i + 32
  EndIf
  Chip(*x\i, *y\i, w, Text$, Style$)
  *x\i = *x\i + w + 6
EndProcedure

Procedure BuildInspector(x, y, w, h)
  Protected Inner = w - 18, r, a, c, g, Row$, yy, xx, lw, cw, cy, card
  Protected Dim AxisColor(2)
  AxisColor(0) = RGB(235, 95, 95) : AxisColor(1) = RGB(110, 200, 110) : AxisColor(2) = RGB(90, 140, 240)

  gInsp = RadScrollAreaGadget(#PB_Any, x, y, w, h, Inner, 720, 30, #PB_ScrollArea_BorderLess)
  RadSetGadgetAnchor(gInsp, #RadAnchor_Top | #RadAnchor_Bottom | #RadAnchor_Right)

  ; cabecera
  gHeadIcon = RadButtonGadget(#PB_Any, 4, 6, 36, 36, "")
  RadSetGadgetStyle(gHeadIcon, "Soft")
  gHeadName = RadTextGadget(#PB_Any, 50, 4, Inner - 54, 22, "")
  RadSetGadgetFont(gHeadName, FontID(#FontTitle))
  gHeadSub = RadTextGadget(#PB_Any, 50, 26, Inner - 54, 20, "")
  RadSetGadgetStyle(gHeadSub, "Muted")

  ; transformación
  Card(0, 56, Inner, 148)
    Caption(12, 10, 200, "TRANSFORMACIÓN")
    For r = 0 To 2
      Select r
        Case 0 : Row$ = "Posición"
        Case 1 : Row$ = "Rotación"
        Case 2 : Row$ = "Escala"
      EndSelect
      RadTextGadget(#PB_Any, 12, 42 + r * 34, 76, 22, Row$)
      For a = 0 To 2
        If r = 2 : c = 2 : Else : c = 1 + Bool(r = 0) : EndIf
        g = RadNumberGadget(#PB_Any, 88 + a * ((Inner - 100) / 3), 36 + r * 34, (Inner - 100) / 3 - 4, 30, -1000, 1000, c)
        RadSetNumberLabel(g, Mid("XYZ", a + 1, 1), AxisColor(a))
        RadSetGadgetFont(g, FontID(#FontMono))
        If r = 1 : RadSetNumberStep(g, 5) : EndIf
        gNum(r, a) = g
      Next
    Next
  RadCloseGadgetList()

  ; aspecto y física (los chips pasan a otra fila si no caben; la tarjeta crece)
  yy = 214
  card = Card(0, yy, Inner, 126)
    Caption(12, 10, 200, "ASPECTO Y FÍSICA")
    Img(12, 38, 40, 40, #ImgSphere)
    cw = TextPx("Cambiar") + 28
    RadButtonGadget(#PB_Any, Inner - 12 - cw, 42, cw, 28, "Cambiar")
    RadTextGadget(#PB_Any, 60, 36, Inner - 12 - cw - 66, 20, "Escena/Piedra")
    g = RadTextGadget(#PB_Any, 60, 56, Inner - 12 - cw - 66, 32, "Primitiva cubo · proyecta sombra")
    RadSetGadgetStyle(g, "Muted")
    xx = 12 : cy = 92
    FlowChip("Cuerpo estático", "Chip Soft", @xx, @cy, Inner - 12)
    FlowChip("Fricción 0.5", "Chip", @xx, @cy, Inner - 12)
    FlowChip("Rebote 0", "Chip", @xx, @cy, Inner - 12)
  RadCloseGadgetList()
  RadResizeGadget(card, 0, yy, Inner, cy + 26 + 12)
  yy = yy + cy + 26 + 12 + 14

  ; comportamientos
  Caption(0, yy, 200, "COMPORTAMIENTOS")
  g = RadTextGadget(#PB_Any, Inner - 40, yy, 40, 20, "2", #PB_Text_Right)
  RadSetGadgetStyle(g, "Muted")
  yy = yy + 26

  Card(0, yy, Inner, 122)
    g = RadButtonGadget(#PB_Any, 10, 10, 28, 28, "")
    RadSetGadgetIcon(g, RadSymbolImage(#RadSymbol_Settings), #RadIcon_Tint, 16)
    RadSetGadgetStyle(g, "Soft")
    g = RadTextGadget(#PB_Any, 46, 14, 120, 22, "Rotador")
    RadSetGadgetFont(g, FontID(#FontBold))
    gRotActive = RadCheckBoxGadget(#PB_Any, Inner - 12 - (TextPx("Activo") + 36), 12, TextPx("Activo") + 36, 24, "Activo")
    RadSetGadgetState(gRotActive, #True)
    lw = MaxI(TextPx("Velocidad °/s"), TextPx("Eje")) + 24
    RadTextGadget(#PB_Any, 12, 52, lw - 12, 22, "Velocidad °/s")
    gRotSpeed = RadTrackBarGadget(#PB_Any, lw, 48, Inner - lw - 12, 28, 0, 360)
    RadSetGadgetAttribute(gRotSpeed, #RadTrackBar_Thin, #True)
    RadSetGadgetAttribute(gRotSpeed, #RadTrackBar_ShowValue, #True)
    RadSetGadgetState(gRotSpeed, 180)
    RadTextGadget(#PB_Any, 12, 88, lw - 12, 22, "Eje")
    gRotAxis = RadSegmentGadget(#PB_Any, lw, 84, Inner - lw - 12, 28, #RadSegment_Subtle)
    RadAddGadgetItem(gRotAxis, -1, "X") : RadAddGadgetItem(gRotAxis, -1, "Y") : RadAddGadgetItem(gRotAxis, -1, "Z")
    RadSetGadgetState(gRotAxis, 1)
  RadCloseGadgetList()
  yy = yy + 122 + 10

  card = Card(0, yy, Inner, 84)
    g = RadButtonGadget(#PB_Any, 10, 10, 28, 28, "")
    RadSetGadgetIcon(g, RadSymbolImage(#RadSymbol_Settings), #RadIcon_Tint, 16)
    RadSetGadgetStyle(g, "Soft")
    g = RadTextGadget(#PB_Any, 46, 14, 120, 22, "Marcador")
    RadSetGadgetFont(g, FontID(#FontBold))
    gMarkActive = RadCheckBoxGadget(#PB_Any, Inner - 12 - (TextPx("Activo") + 36), 12, TextPx("Activo") + 36, 24, "Activo")
    RadSetGadgetState(gMarkActive, #True)
    Img(12, 50, 22, 22, #IcoDotYellow)
    xx = 42 : cy = 48
    FlowChip("Brújula", "Chip", @xx, @cy, Inner - 12)
    FlowChip("Minimapa", "Chip", @xx, @cy, Inner - 12)
  RadCloseGadgetList()
  RadResizeGadget(card, 0, yy, Inner, cy + 26 + 10)
  yy = yy + cy + 26 + 10 + 12

  gAddBehaviour = RadButtonGadget(#PB_Any, 0, yy, Inner, 36, "Añadir comportamiento")
  RadSetGadgetIcon(gAddBehaviour, RadSymbolImage(#RadSymbol_Add), #RadIcon_Tint, 14)
  RadSetGadgetStyle(gAddBehaviour, "Soft Dashed")
  yy = yy + 36 + 12

  RadCloseGadgetList()
  RadSetGadgetAttribute(gInsp, #PB_ScrollArea_InnerHeight, yy)
EndProcedure

;--- Interfaz ---------------------------------------------------------------------------

Procedure ViewRect(*x.Integer, *y.Integer, *w.Integer, *h.Integer)
  *x\i = #LeftW
  *y\i = gMenuH + #TopH
  *w\i = WindowWidth(#Win) - #LeftW - #RightW
  *h\i = WindowHeight(#Win) - gMenuH - #TopH - #StatusH - #BottomH
EndProcedure

; Piezas que flotan sobre la vista 3D (rectas: estilo "Square")
Procedure PlaceOverlays()
  Protected x, y, w, h
  ViewRect(@x, @y, @w, @h)
  RadResizeGadget(gChip1, x + 12, y + 12, 104, 26)
  RadResizeGadget(gChip2, x + 120, y + 12, 92, 26)
  RadResizeGadget(gChip3, x + 216, y + 12, 150, 26)
  RadResizeGadget(gAxes, x + w - 76, y + 12, 64, 64)
  RadResizeGadget(gBar, x + (w - 196) / 2, y + h - 56, 196, 40)
  RadResizeGadget(gFps, x + w - 176, y + h - 44, 164, 26)
  If gNoView : RadResizeGadget(gNoView, x, y, w, h) : EndIf
EndProcedure

Procedure BuildWindow()
  Protected x, y, w, h, g, i, Item, Bottom, PageW, PageH
  Protected RunW, SavedW, GridW, RunX, SavedX, GridX, SpaceX, ToolsX, VerW, StatW

  OpenWindow(#Win, 0, 0, 1320, 840, "SceneBasic - Radget " + #Radget_Version$, #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_MaximizeGadget | #PB_Window_ScreenCentered)
  WindowBounds(#Win, 1180, 720, #PB_Ignore, #PB_Ignore)
  RadApplyThemeToWindow(#Win)

  ;--- barra de menú: sin contenedor (#RadMenu_NoClient), para que no tape la vista
  ; 3D; los gadgets se colocan gMenuH más abajo
  gMainMenu = RadCreateImageMenu(#PB_Any, WindowID(#Win), #RadMenu_NoClient | #RadMenu_TintIcons)
  RadMenuTitle("&Archivo")
  RadMenuItem(#MenuNewLevel, "Nuevo nivel", RadSymbolImage(#RadSymbol_New))
  RadMenuItem(#MenuSave, "Guardar", RadSymbolImage(#RadSymbol_Save))
  RadMenuBar()
  RadMenuItem(#MenuQuit, "Salir", RadSymbolImage(#RadSymbol_Close))
  RadMenuTitle("&Editar")
  RadMenuItem(#MenuDuplicate, "Duplicar", RadSymbolImage(#RadSymbol_Copy))
  RadMenuItem(#MenuDelete, "Borrar", RadSymbolImage(#RadSymbol_Delete))
  RadMenuBar()
  RadMenuItem(#MenuFocus, "Encuadrar", ImageID(#IcoFocus))
  RadMenuTitle("&Ver")
  RadMenuItem(#MenuGrid, "Rejilla")
  RadMenuItem(#MenuStats, "Fotogramas por segundo")
  RadMenuTitle("E&jecutar")
  RadMenuItem(#MenuRun, "Ejecutar / detener", RadSymbolImage(#RadSymbol_Play))
  RadMenuTitle("A&yuda")
  RadMenuItem(#MenuAbout, "Acerca de SceneBasic", RadSymbolImage(#RadSymbol_Info))
  RadSetMenuItemShortcut(gMainMenu, #MenuNewLevel, #RadShortcut_Primary | #PB_Shortcut_N)
  RadSetMenuItemShortcut(gMainMenu, #MenuSave, #RadShortcut_Primary | #PB_Shortcut_S)
  RadSetMenuItemShortcut(gMainMenu, #MenuQuit, #RadShortcut_Primary | #PB_Shortcut_Q)
  RadSetMenuItemShortcut(gMainMenu, #MenuDuplicate, #RadShortcut_Primary | #PB_Shortcut_D)
  RadSetMenuItemShortcut(gMainMenu, #MenuRun, #PB_Shortcut_F5)
  RadSetMenuItemState(gMainMenu, #MenuGrid, 1)
  RadSetMenuItemState(gMainMenu, #MenuStats, 1)
  gMenuH = RadMenuHeight()

  ; menú contextual del árbol (comparte los ID de Editar)
  gTreeMenu = RadCreatePopupImageMenu(#PB_Any, #RadMenu_TintIcons)
  RadMenuItem(#MenuFocus, "Encuadrar", ImageID(#IcoFocus))
  RadMenuItem(#MenuDuplicate, "Duplicar", RadSymbolImage(#RadSymbol_Copy))
  RadMenuBar()
  RadMenuItem(#MenuDelete, "Borrar", RadSymbolImage(#RadSymbol_Delete))
  RadSetMenuItemShortcut(gTreeMenu, #MenuDuplicate, #RadShortcut_Primary | #PB_Shortcut_D)

  ViewRect(@x, @y, @w, @h)

  ; vista 3D (primero: los gadgets que van encima se crean después)
  CompilerIf #Demo3D
    If InitEngine3D() And InitSprite()
      If OpenWindowedScreen(WindowID(#Win), x, y, w, h, #True, #RightW, #StatusH + #BottomH)
        Use3D = #True
      EndIf
    EndIf
  CompilerEndIf

  ;--- barra superior
  Img(16, gMenuH + 11, 32, 32, #IcoLogo)
  g = RadTextGadget(#PB_Any, 56, gMenuH + 8, 110, 20, "SceneBasic")
  RadSetGadgetFont(g, FontID(#FontBold))
  g = RadTextGadget(#PB_Any, 56, gMenuH + 27, 110, 18, "Mi juego")
  RadSetGadgetStyle(g, "Muted")

  gDocs = RadSegmentGadget(#PB_Any, 170, gMenuH + 12, 400, 30, #RadSegment_Plain | #RadSegment_Fit | #RadSegment_Subtle)
  RadAddGadgetItem(gDocs, -1, "Nivel1") : RadAddGadgetItem(gDocs, -1, "Nivel2") : RadAddGadgetItem(gDocs, -1, "Menu")
  RadSetGadgetState(gDocs, 0)
  gAddDoc = RadButtonGadget(#PB_Any, 400, gMenuH + 12, 30, 30, "")
  RadSetGadgetIcon(gAddDoc, RadSymbolImage(#RadSymbol_Add), #RadIcon_Tint, 16)
  RadSetGadgetStyle(gAddDoc, "Flat")
  RadGadgetToolTip(gAddDoc, "Añadir nivel")

  ; de derecha a izquierda, cada pieza a su ancho
  RunW   = TextPx("Ejecutar") + 14 + 6 + 32
  SavedW = TextPx("Guardado hace 2 min") + 4
  GridW  = TextPx("1 m", FontID(#FontMono)) + 14 + 6 + 24
  RunX   = WindowWidth(#Win) - 16 - RunW
  SavedX = RunX - 14 - SavedW
  GridX  = SavedX - 14 - GridW
  SpaceX = GridX - 8 - 130
  ToolsX = SpaceX - 12 - 118
  gTools = RadSegmentGadget(#PB_Any, ToolsX, gMenuH + 9, 118, 36, #RadSegment_Subtle | #RadSegment_Tint)
  RadAddGadgetItem(gTools, -1, "", ImageID(#IcoMove)) : RadAddGadgetItem(gTools, -1, "", RadSymbolImage(#RadSymbol_Refresh)) : RadAddGadgetItem(gTools, -1, "", ImageID(#IcoScale))
  RadSetGadgetState(gTools, 0)
  RadSetGadgetAnchor(gTools, #RadAnchor_Right | #RadAnchor_Top)
  gSpace = RadSegmentGadget(#PB_Any, SpaceX, gMenuH + 9, 130, 36, #RadSegment_Subtle)
  RadAddGadgetItem(gSpace, -1, "Mundo") : RadAddGadgetItem(gSpace, -1, "Local")
  RadSetGadgetState(gSpace, 0)
  RadSetGadgetAnchor(gSpace, #RadAnchor_Right | #RadAnchor_Top)
  gGrid = RadButtonGadget(#PB_Any, GridX, gMenuH + 9, GridW, 36, "1 m")
  RadSetGadgetIcon(gGrid, #IcoGrid, #RadIcon_Tint, 14)
  RadSetGadgetStyle(gGrid, "Flat")
  RadSetGadgetFont(gGrid, FontID(#FontMono))
  RadSetGadgetAnchor(gGrid, #RadAnchor_Right | #RadAnchor_Top)
  gSaved = RadTextGadget(#PB_Any, SavedX, gMenuH + 18, SavedW, 20, "Guardado hace 2 min", #PB_Text_Right)
  RadSetGadgetStyle(gSaved, "Muted")
  RadSetGadgetAnchor(gSaved, #RadAnchor_Right | #RadAnchor_Top)
  gRun = RadButtonGadget(#PB_Any, RunX, gMenuH + 9, RunW, 36, "Ejecutar")
  RadSetGadgetIcon(gRun, RadSymbolImage(#RadSymbol_Play), #RadIcon_Tint, 14)
  RadSetGadgetStyle(gRun, "Primary")
  RadSetGadgetAnchor(gRun, #RadAnchor_Right | #RadAnchor_Top)

  ;--- izquierda: escena y prefabs
  gSide = RadPanelGadget(#PB_Any, 10, gMenuH + #TopH + 8, #LeftW - 20, WindowHeight(#Win) - gMenuH - #TopH - #StatusH - 52)
  RadSetGadgetAttribute(gSide, #RadPanel_TabStyle, #RadTabs_Pills)
  RadSetGadgetAnchor(gSide, #RadAnchor_Left | #RadAnchor_Top | #RadAnchor_Bottom)
  RadAddGadgetItem(gSide, -1, "Escena")
    PageW = RadGetGadgetAttribute(gSide, #PB_Panel_ItemWidth)
    PageH = RadGetGadgetAttribute(gSide, #PB_Panel_ItemHeight)
    gSearch = RadStringGadget(#PB_Any, 8, 8, PageW - 16, 30, "", #RadString_ClearButton)
    RadSetGadgetPlaceholder(gSearch, "Buscar objetos")
    RadSetGadgetIcon(gSearch, RadSymbolImage(#RadSymbol_Search), #RadIcon_Tint, 14)
    RadSetGadgetAnchor(gSearch, #RadAnchor_Left | #RadAnchor_Top | #RadAnchor_Right)
    gSceneInfo = RadTextGadget(#PB_Any, 12, 48, PageW - 24, 20, "Nivel1 · 73 objetos")
    RadSetGadgetIcon(gSceneInfo, #IcoLayers, #RadIcon_Tint, 14)
    RadSetGadgetStyle(gSceneInfo, "Muted")
    gTree = RadTreeGadget(#PB_Any, 0, 72, PageW, PageH - 72 - 54, #RadGadget_BorderLess)
    RadSetGadgetAttribute(gTree, #RadList_SoftSelect, #True)
    RadSetGadgetPopupMenu(gTree, gTreeMenu)  ; clic derecho (o Mayús+F10): menú contextual
    RadSetGadgetAnchor(gTree, #RadAnchor_All)
    For i = 0 To ObjCount - 1
      Item = RadAddGadgetItem(gTree, -1, Obj(i)\Name$, 0, Obj(i)\Level)
      RadSetGadgetItemIcon(gTree, Item, Obj(i)\Icon, #RadIcon_Tint, Obj(i)\IconColor)
      RadSetGadgetItemData(gTree, Item, i)
      If Obj(i)\Badge$ <> "" : RadSetGadgetItemBadge(gTree, Item, Obj(i)\Badge$, Obj(i)\BadgeColor) : EndIf
    Next
    RadSetGadgetItemState(gTree, 0, #PB_Tree_Expanded)
    gAddObj = RadButtonGadget(#PB_Any, 8, PageH - 46, PageW - 16, 36, "Añadir objeto")
    RadSetGadgetIcon(gAddObj, RadSymbolImage(#RadSymbol_Add), #RadIcon_Tint, 14)
    RadSetGadgetStyle(gAddObj, "Dashed")
    RadSetGadgetAnchor(gAddObj, #RadAnchor_Left | #RadAnchor_Right | #RadAnchor_Bottom)
  RadAddGadgetItem(gSide, -1, "Prefabs")
    gPrefabs = RadListViewGadget(#PB_Any, 0, 8, PageW, PageH - 16, #RadGadget_BorderLess)
    RadSetGadgetAnchor(gPrefabs, #RadAnchor_All)
    RadAddGadgetItem(gPrefabs, -1, "Casa", RadSymbolImage(#RadSymbol_Home))
    RadAddGadgetItem(gPrefabs, -1, "Molino", ImageID(#IcoBox))
    RadAddGadgetItem(gPrefabs, -1, "Árbol", ImageID(#IcoCube))
    RadAddGadgetItem(gPrefabs, -1, "Moneda", ImageID(#IcoCoin))
    RadAddGadgetItem(gPrefabs, -1, "Portal", ImageID(#IcoPortal))
  RadCloseGadgetList()

  gKey = RadTextGadget(#PB_Any, 12, WindowHeight(#Win) - #StatusH - 34, 52, 22, "Ctrl B", #PB_Text_Border | #PB_Text_Center)
  RadSetGadgetStyle(gKey, "Key")
  RadSetGadgetAnchor(gKey, #RadAnchor_Left | #RadAnchor_Bottom)
  gKeyText = RadTextGadget(#PB_Any, 72, WindowHeight(#Win) - #StatusH - 32, 160, 20, "crear bloque")
  RadSetGadgetStyle(gKeyText, "Muted")
  RadSetGadgetAnchor(gKeyText, #RadAnchor_Left | #RadAnchor_Bottom)

  ;--- centro: piezas sobre la vista 3D
  If Use3D = #False
    gNoView = RadContainerGadget(#PB_Any, x, y, w, h, #PB_Container_Flat)
    RadSetGadgetStyle(gNoView, "Card Square")
    g = RadTextGadget(#PB_Any, 20, 20, 400, 22, "Vista 3D no disponible (sin OGRE)")
    RadSetGadgetStyle(g, "Muted")
    RadCloseGadgetList()
  EndIf
  gChip1 = Chip(0, 0, 10, "Perspectiva", "Chip Square")
  gChip2 = Chip(0, 0, 10, "Iluminado", "Chip Square")
  gChip3 = Chip(0, 0, 10, "Sombras: aditivas", "Chip Square")
  gAxes = RadContainerGadget(#PB_Any, 0, 0, 64, 64, #PB_Container_Flat)
  RadSetGadgetStyle(gAxes, "Card Square")
    Img(4, 4, 56, 56, #ImgAxes)
  RadCloseGadgetList()
  gBar = RadContainerGadget(#PB_Any, 0, 0, 196, 40, #PB_Container_Flat)
  RadSetGadgetStyle(gBar, "Card Square")
    gBarName = RadTextGadget(#PB_Any, 12, 10, 76, 22, "")
    RadSetGadgetFont(gBarName, FontID(#FontBold))
    gBarFocus = RadButtonGadget(#PB_Any, 90, 5, 30, 30, "")
    RadSetGadgetIcon(gBarFocus, #IcoFocus, #RadIcon_Tint, 16)
    RadSetGadgetStyle(gBarFocus, "Flat Square")
    RadGadgetToolTip(gBarFocus, "Encuadrar")
    gBarCopy = RadButtonGadget(#PB_Any, 124, 5, 30, 30, "")
    RadSetGadgetIcon(gBarCopy, RadSymbolImage(#RadSymbol_Copy), #RadIcon_Tint, 16)
    RadSetGadgetStyle(gBarCopy, "Flat Square")
    RadGadgetToolTip(gBarCopy, "Duplicar")
    gBarDel = RadButtonGadget(#PB_Any, 158, 5, 30, 30, "")
    RadSetGadgetIcon(gBarDel, RadSymbolImage(#RadSymbol_Delete), #RadIcon_Tint, 16)
    RadSetGadgetStyle(gBarDel, "Flat Square")
    RadGadgetToolTip(gBarDel, "Borrar")
  RadCloseGadgetList()
  gFps = RadTextGadget(#PB_Any, 0, 0, 164, 26, "", #PB_Text_Border | #PB_Text_Center)
  RadSetGadgetStyle(gFps, "Key Square")
  PlaceOverlays()

  ;--- abajo: recursos, registro y consola
  Bottom = WindowHeight(#Win) - #StatusH - #BottomH
  gBottomTabs = RadSegmentGadget(#PB_Any, x + 12, Bottom + 10, 400, 30, #RadSegment_Plain | #RadSegment_Fit | #RadSegment_Subtle)
  RadAddGadgetItem(gBottomTabs, -1, "Recursos") : RadAddGadgetItem(gBottomTabs, -1, "Registro") : RadAddGadgetItem(gBottomTabs, -1, "Consola del juego")
  RadSetGadgetState(gBottomTabs, 0)
  RadSetGadgetAnchor(gBottomTabs, #RadAnchor_Left | #RadAnchor_Bottom)
  gPath = RadTextGadget(#PB_Any, x + w - 212, Bottom + 16, 200, 20, "assets / mallas", #PB_Text_Right)
  RadSetGadgetStyle(gPath, "Muted")
  RadSetGadgetAnchor(gPath, #RadAnchor_Right | #RadAnchor_Bottom)

  gAssets = RadListIconGadget(#PB_Any, x + 6, Bottom + 46, w - 12, #BottomH - 52, "Nombre", 120, #RadGadget_BorderLess)
  RadSetGadgetAttribute(gAssets, #PB_ListIcon_DisplayMode, #PB_ListIcon_LargeIcon)
  RadSetGadgetAttribute(gAssets, #RadListIcon_IconSize, 48)
  RadSetGadgetAnchor(gAssets, #RadAnchor_Left | #RadAnchor_Right | #RadAnchor_Bottom)
  RadAddGadgetItem(gAssets, -1, "Sinbad.mesh", ImageID(#IcoCube))
  RadAddGadgetItem(gAssets, -1, "robot.mesh", ImageID(#IcoHex))
  RadAddGadgetItem(gAssets, -1, "madera.jpg", ImageID(#ImgWood))
  RadAddGadgetItem(gAssets, -1, "hierba.png", ImageID(#ImgGrass))
  RadAddGadgetItem(gAssets, -1, "nivel.ogg", ImageID(#IcoMusic))
  RadAddGadgetItem(gAssets, -1, "Efecto/Brillo", ImageID(#IcoFx))

  gLog = RadListViewGadget(#PB_Any, x + 6, Bottom + 46, w - 12, #BottomH - 52, #RadGadget_BorderLess)
  RadSetGadgetAnchor(gLog, #RadAnchor_Left | #RadAnchor_Right | #RadAnchor_Bottom)
  RadHideGadget(gLog, #True)
  gConsole = RadEditorGadget(#PB_Any, x + 6, Bottom + 46, w - 12, #BottomH - 52, #PB_Editor_ReadOnly | #RadGadget_BorderLess)
  RadSetGadgetFont(gConsole, FontID(#FontMono))
  RadSetGadgetText(gConsole, "> Juego detenido." + #LF$ + "> Pulsa Ejecutar para probar el nivel.")
  RadSetGadgetAnchor(gConsole, #RadAnchor_Left | #RadAnchor_Right | #RadAnchor_Bottom)
  RadHideGadget(gConsole, #True)

  ;--- derecha: inspector
  BuildInspector(WindowWidth(#Win) - #RightW + 12, gMenuH + #TopH + 10, #RightW - 22, WindowHeight(#Win) - gMenuH - #TopH - #StatusH - 18)

  ;--- barra de estado
  gStatusLeft = RadTextGadget(#PB_Any, 16, WindowHeight(#Win) - #StatusH + 5, 520, 20, "Inspector: mover, girar y escalar · Clic derecho en el árbol: menú · F10: barra de menú")
  RadSetGadgetStyle(gStatusLeft, "Muted")
  RadSetGadgetAnchor(gStatusLeft, #RadAnchor_Left | #RadAnchor_Bottom)
  VerW  = TextPx("PureBasic 6.50 · OGRE 14", FontID(#FontMono)) + 6
  StatW = TextPx("Comportamientos: 10, sin errores") + 12 + 6 + 6
  gStatusRight = RadTextGadget(#PB_Any, WindowWidth(#Win) - 16 - VerW - 24 - StatW, WindowHeight(#Win) - #StatusH + 5, StatW, 20, "Comportamientos: 10, sin errores")
  RadSetGadgetIcon(gStatusRight, #IcoDotGreen, 0, 12)
  RadSetGadgetStyle(gStatusRight, "Muted")
  RadSetGadgetAnchor(gStatusRight, #RadAnchor_Right | #RadAnchor_Bottom)
  gStatusVer = RadTextGadget(#PB_Any, WindowWidth(#Win) - 16 - VerW, WindowHeight(#Win) - #StatusH + 5, VerW, 20, "PureBasic 6.50 · OGRE 14", #PB_Text_Right)
  RadSetGadgetStyle(gStatusVer, "Muted")
  RadSetGadgetFont(gStatusVer, FontID(#FontMono))
  RadSetGadgetAnchor(gStatusVer, #RadAnchor_Right | #RadAnchor_Bottom)

  PlaceAddDoc()
  SetModified(#True)
  RadSetGadgetText(gSaved, "Guardado hace 2 min")
EndProcedure

;--- Escena de ejemplo ---------------------------------------------------------------------

Procedure BuildScene()
  Protected i
  NewObject("Pueblo", "Bloque", #IcoBox, RGB(245, 166, 35), 0, "bloque")
  i = NewObject("Casa", "Entidad · en el bloque Pueblo", RadSymbolImage(#RadSymbol_Home, 18), -1, 1) : SetTransform(i, -5, 1, 0, 0, 3, 2, 3)
  i = NewObject("Molino", "Entidad · en el bloque Pueblo", #IcoBox, -1, 1, "física", RGB(245, 166, 35)) : SetTransform(i, 4, 2, -2, 45, 1, 4, 1)
  i = NewObject("Casa_2", "Entidad · en el bloque Pueblo", RadSymbolImage(#RadSymbol_Home, 18), -1, 1) : SetTransform(i, -8, 1, -7, 20, 2.5, 2, 2.5)
  NewObject("ZonaMusicaCasa2", "Zona de sonido", #IcoSound, -1, 1)
  i = NewObject("Jugador", "Personaje", #IcoPlayer, RGB(110, 200, 110), 0, "jugador", RGB(110, 200, 110)) : SetTransform(i, 0, 1, 3, 0, 1, 2, 1)
  NewObject("Camara", "Cámara", #IcoCamera, -1, 0)
  NewObject("Sol", "Luz direccional", #IcoSun, RGB(240, 200, 80), 0)
  i = NewObject("Moneda", "Recogible", #IcoCoin, RGB(240, 200, 80), 0) : SetTransform(i, 3, 0.8, 4, 0, 0.8, 0.1, 0.8) : Obj(i)\Rot[0] = 90
  i = NewObject("PortalNivel2", "Portal", #IcoPortal, RGB(190, 140, 255), 0) : SetTransform(i, 9, 1.4, 1, 0, 1, 1.6, 1) : Obj(i)\Rot[0] = 90
  NewObject("Inicial", "Punto de inicio", #IcoPin, -1, 0)
EndProcedure

;--- Programa --------------------------------------------------------------------------------

Define Event, Gadget, Type, Quit, Frames, FpsTime = ElapsedMilliseconds(), Fps, i, Item, Now, Last = ElapsedMilliseconds()
Define dt.d, Angle.d, Text$, Count

MakeIcons()
LoadFont(#FontTitle, #SansFont$, 12, #PB_Font_Bold)
LoadFont(#FontBold, #SansFont$, 10, #PB_Font_Bold)
LoadFont(#FontMono, #MonoFont$, 9)

; tema de la captura
RadThemeCopy("Editor", "Dark")
RadThemeSetColor("Editor", #RadColor_WindowBack,     RGB(20, 22, 26))
RadThemeSetColor("Editor", #RadColor_Surface,        RGB(20, 22, 26))
RadThemeSetColor("Editor", #RadColor_Control,        RGB(30, 33, 39))
RadThemeSetColor("Editor", #RadColor_ControlHover,   RGB(40, 44, 51))
RadThemeSetColor("Editor", #RadColor_ControlPressed, RGB(26, 28, 33))
RadThemeSetColor("Editor", #RadColor_Field,          RGB(24, 26, 31))
RadThemeSetColor("Editor", #RadColor_Border,         RGB(46, 50, 58))
RadThemeSetColor("Editor", #RadColor_BorderHover,    RGB(70, 76, 88))
RadThemeSetColor("Editor", #RadColor_Track,          RGB(46, 50, 58))
RadThemeSetColor("Editor", #RadColor_Accent,         RGB(245, 166, 35))
RadThemeSetColor("Editor", #RadColor_AccentHover,    RGB(250, 184, 70))
RadThemeSetColor("Editor", #RadColor_AccentPressed,  RGB(220, 145, 25))
RadThemeSetColor("Editor", #RadColor_AccentText,     RGB(28, 20, 8))
RadThemeSetColor("Editor", #RadColor_FocusRing,      RGB(245, 166, 35))
RadThemeSetColor("Editor", #RadColor_Text,           RGB(226, 228, 233))
RadThemeSetColor("Editor", #RadColor_TextMuted,      RGB(140, 146, 158))
RadThemeSetValue("Editor", #RadValue_Radius, 6)
RadSetGlobalTheme("Editor")

BuildScene()
BuildWindow()
If Use3D : Build3D() : EndIf

; elegir el Molino
For i = 0 To RadCountGadgetItems(gTree) - 1
  If RadGetGadgetItemText(gTree, i) = "Molino" : RadSetGadgetState(gTree, i) : ShowObject(RadGetGadgetItemData(gTree, i)) : EndIf
Next
AddLog("Nivel1 abierto: " + Str(ObjCount) + " objetos")
If Use3D = #False : AddLog("Sin vista 3D (OGRE no disponible o #Demo3D = #False)") : EndIf

Repeat
  Repeat
    If Use3D : Event = WindowEvent() : Else : Event = WaitWindowEvent(20) : EndIf
    Select Event
      Case #PB_Event_CloseWindow
        Quit = #True
      Case #PB_Event_SizeWindow
        PlaceOverlays()
      Case #PB_Event_Menu
        Select EventMenu()
          Case #MenuSave
            SetModified(#False)
            AddLog("Nivel guardado")
          Case #MenuNewLevel
            Count = RadCountGadgetItems(gDocs) + 1
            RadAddGadgetItem(gDocs, -1, "Nivel" + Str(Count))
            RadSetGadgetState(gDocs, Count - 1)
            RadSetGadgetItemBadge(gDocs, Count - 1, "")
            PlaceAddDoc()
            AddLog("Nuevo documento: Nivel" + Str(Count))
          Case #MenuQuit
            Quit = #True
          Case #MenuFocus, #MenuDuplicate, #MenuDelete
            If Selected >= 0
              Select EventMenu()
                Case #MenuFocus : AddLog("Encuadrar " + Obj(Selected)\Name$)
                  If Use3D : CameraLookAt(Camera, Obj(Selected)\Pos[0], Obj(Selected)\Pos[1], Obj(Selected)\Pos[2]) : EndIf
                Case #MenuDuplicate : AddLog("Duplicar " + Obj(Selected)\Name$ + " (demo)")
                Case #MenuDelete    : AddLog("Borrar " + Obj(Selected)\Name$ + " (demo)")
              EndSelect
            EndIf
          Case #MenuGrid
            RadSetMenuItemState(gMainMenu, #MenuGrid, Bool(RadGetMenuItemState(gMainMenu, #MenuGrid) = 0))
            AddLog("Rejilla: " + Str(RadGetMenuItemState(gMainMenu, #MenuGrid)) + " (demo)")
          Case #MenuStats
            RadSetMenuItemState(gMainMenu, #MenuStats, Bool(RadGetMenuItemState(gMainMenu, #MenuStats) = 0))
            RadHideGadget(gFps, Bool(RadGetMenuItemState(gMainMenu, #MenuStats) = 0))
          Case #MenuRun
            Running = Bool(Running = 0)
            If Running
              RadSetGadgetText(gRun, "Detener") : RadSetGadgetIcon(gRun, RadSymbolImage(#RadSymbol_Stop), #RadIcon_Tint, 14)
              RadSetGadgetText(gConsole, RadGetGadgetText(gConsole) + #LF$ + "> " + FormatDate("%hh:%ii:%ss", Date()) + " Ejecutando Nivel1...")
              AddLog("Ejecutando")
            Else
              RadSetGadgetText(gRun, "Ejecutar") : RadSetGadgetIcon(gRun, RadSymbolImage(#RadSymbol_Play), #RadIcon_Tint, 14)
              RadSetGadgetText(gConsole, RadGetGadgetText(gConsole) + #LF$ + "> " + FormatDate("%hh:%ii:%ss", Date()) + " Detenido.")
              AddLog("Detenido")
            EndIf
          Case #MenuAbout
            AddLog("SceneBasic: demo de Radget " + #Radget_Version$)
        EndSelect
      Case #PB_Event_Gadget
        Gadget = EventGadget()
        Type = RadEventType()
        If Type = #RadEventType_Ignored : Continue : EndIf
        Select Gadget
          Case gTree
            If Type = #PB_EventType_Change Or Type = #PB_EventType_LeftClick
              Item = RadGetGadgetState(gTree)
              If Item >= 0 : ShowObject(RadGetGadgetItemData(gTree, Item)) : EndIf
            EndIf
          Case gSearch
            If Type = #PB_EventType_Change
              Text$ = LCase(RadGetGadgetText(gSearch))
              If Text$ <> ""
                For i = 0 To RadCountGadgetItems(gTree) - 1
                  If FindString(LCase(RadGetGadgetItemText(gTree, i)), Text$)
                    RadSetGadgetState(gTree, i) : ShowObject(RadGetGadgetItemData(gTree, i)) : Break
                  EndIf
                Next
              EndIf
            EndIf
          Case gAddObj
            If Type = #PB_EventType_LeftClick And ObjCount <= ArraySize(Obj())
              i = NewObject("Objeto" + Str(ObjCount), "Entidad vacía", #IcoPin, -1, 0)
              Item = RadAddGadgetItem(gTree, -1, Obj(i)\Name$, 0, 0)
              RadSetGadgetItemIcon(gTree, Item, #IcoPin, #RadIcon_Tint)
              RadSetGadgetItemData(gTree, Item, i)
              RadSetGadgetState(gTree, Item)
              ShowObject(i)
              SetModified(#True)
              AddLog("Añadido " + Obj(i)\Name$)
            EndIf
          Case gDocs
            If Type = #PB_EventType_Change
              AddLog("Documento: " + RadGetGadgetText(gDocs))
              RadSetGadgetText(gSceneInfo, RadGetGadgetText(gDocs) + " · 73 objetos")
            EndIf
          Case gAddDoc
            If Type = #PB_EventType_LeftClick
              Count = RadCountGadgetItems(gDocs) + 1
              RadAddGadgetItem(gDocs, -1, "Nivel" + Str(Count))
              RadSetGadgetState(gDocs, Count - 1)
              RadSetGadgetItemBadge(gDocs, Count - 1, "")
              PlaceAddDoc()
              AddLog("Nuevo documento: Nivel" + Str(Count))
            EndIf
          Case gTools, gSpace
            If Type = #PB_EventType_Change : AddLog("Herramienta / espacio: " + Str(RadGetGadgetState(gTools)) + " / " + RadGetGadgetText(gSpace)) : EndIf
          Case gRun
            If Type = #PB_EventType_LeftClick
              Running = Bool(Running = 0)
              If Running
                RadSetGadgetText(gRun, "Detener") : RadSetGadgetIcon(gRun, RadSymbolImage(#RadSymbol_Stop), #RadIcon_Tint, 14)
                RadSetGadgetText(gConsole, RadGetGadgetText(gConsole) + #LF$ + "> " + FormatDate("%hh:%ii:%ss", Date()) + " Ejecutando Nivel1...")
                AddLog("Ejecutando")
              Else
                RadSetGadgetText(gRun, "Ejecutar") : RadSetGadgetIcon(gRun, RadSymbolImage(#RadSymbol_Play), #RadIcon_Tint, 14)
                RadSetGadgetText(gConsole, RadGetGadgetText(gConsole) + #LF$ + "> " + FormatDate("%hh:%ii:%ss", Date()) + " Detenido.")
                AddLog("Detenido")
              EndIf
            EndIf
          Case gBottomTabs
            If Type = #PB_EventType_Change
              RadHideGadget(gAssets, Bool(RadGetGadgetState(gBottomTabs) <> 0))
              RadHideGadget(gLog, Bool(RadGetGadgetState(gBottomTabs) <> 1))
              RadHideGadget(gConsole, Bool(RadGetGadgetState(gBottomTabs) <> 2))
              RadHideGadget(gPath, Bool(RadGetGadgetState(gBottomTabs) <> 0))
            EndIf
          Case gBarFocus, gBarCopy, gBarDel
            If Type = #PB_EventType_LeftClick And Selected >= 0
              Select Gadget
                Case gBarFocus : AddLog("Encuadrar " + Obj(Selected)\Name$)
                  If Use3D : CameraLookAt(Camera, Obj(Selected)\Pos[0], Obj(Selected)\Pos[1], Obj(Selected)\Pos[2]) : EndIf
                Case gBarCopy  : AddLog("Duplicar " + Obj(Selected)\Name$ + " (demo)")
                Case gBarDel   : AddLog("Borrar " + Obj(Selected)\Name$ + " (demo)")
              EndSelect
            EndIf
          Case gChip1, gChip2, gChip3
            If Type = #PB_EventType_LeftClick : AddLog("Vista: " + RadGetGadgetText(Gadget)) : EndIf
          Case gAddBehaviour
            If Type = #PB_EventType_LeftClick : AddLog("Añadir comportamiento (demo)") : EndIf
          Default
            If Type = #PB_EventType_Change
              For i = 0 To 8
                If gNum(i / 3, i % 3) = Gadget : NumberChanged(Gadget) : Break : EndIf
              Next
            EndIf
        EndSelect
    EndSelect
  Until Event = 0 Or Quit

  ; comportamiento "Rotador" del Molino
  Now = ElapsedMilliseconds()
  dt = (Now - Last) / 1000.0
  Last = Now
  If Use3D
    For i = 0 To ObjCount - 1
      If Obj(i)\Name$ = "Molino" And Obj(i)\Entity <> -1 And RadGetGadgetState(gRotActive)
        Angle = RadGetGadgetState(gRotSpeed) * dt
        Select RadGetGadgetState(gRotAxis)
          Case 0 : RotateEntity(Obj(i)\Entity, Angle, 0, 0, #PB_Relative)
          Case 1 : RotateEntity(Obj(i)\Entity, 0, Angle, 0, #PB_Relative)
          Case 2 : RotateEntity(Obj(i)\Entity, 0, 0, Angle, #PB_Relative)
        EndSelect
      EndIf
    Next
    RenderWorld()
    FlipBuffers()
  EndIf

  Frames = Frames + 1
  If Now - FpsTime >= 500
    Fps = Frames * 1000 / MaxI(Now - FpsTime, 1)
    Frames = 0 : FpsTime = Now
    If Use3D
      RadSetGadgetText(gFps, Str(Fps) + " fps · " + Str(ObjCount) + " objetos")
    Else
      RadSetGadgetText(gFps, Str(ObjCount) + " objetos")
    EndIf
  EndIf
Until Quit


; IDE Options = PureBasic 6.50 (Windows - x64)
; CursorPosition = 11
; Folding = -----
; EnableXP
; DPIAware