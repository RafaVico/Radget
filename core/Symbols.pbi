;==============================================================================
; Radget - Iconos vectoriales propios (#RadSymbol_*)
;------------------------------------------------------------------------------
; RadSymbolImage(Símbolo [, Tamaño [, Color]]) dibuja un icono en una imagen
; normal (fondo transparente) y devuelve su número, para usarla en todo lo que
; acepta imágenes: RadSetGadgetIcon, AddGadgetItem, SetGadgetItemImage, Panel,
; Segment, gadgets nativos, menús...
;   Tamaño: unidades lógicas (16 por defecto). La imagen se crea al tamaño real
;     de la pantalla (16 a 200 % = 32 píxeles), así que se ve nítida donde
;     Radget ajusta la imagen a un tamaño lógico (iconos de Button, String, Text,
;     listas, árbol, pestañas, Segment).
;   Color: #PB_Default = texto del tema global en ese momento. Para que siga al
;     tema y a los estados (deshabilitado, ratón encima...), usar #RadIcon_Tint
;     donde existe (RadSetGadgetIcon, RadSetGadgetItemIcon, #RadSegment_Tint).
; Las imágenes se guardan en caché (mismo símbolo, tamaño y color = misma
; imagen) y son de Radget: no liberarlas con FreeImage.
; Diseño: rejilla de 24x24, trazo de 2, extremos y esquinas redondeados.
; Los trazos salen de una definición única que también genera la vista previa.
;==============================================================================

Global NewMap SymbolImages.i()

Procedure SymStroke()
  StrokePath(2, #PB_Path_RoundEnd | #PB_Path_RoundCorner)
EndProcedure

; Caja redondeada (sin depender de la pasada de dibujo de un canvas)
Procedure SymRoundBox(x.d, y.d, w.d, h.d, r.d)
  MovePathCursor(x + r, y)
  AddPathArc(x + w, y,     x + w, y + h, r)
  AddPathArc(x + w, y + h, x,     y + h, r)
  AddPathArc(x,     y + h, x,     y,     r)
  AddPathArc(x,     y,     x + w, y,     r)
  ClosePath()
EndProcedure

; Dibuja el símbolo en la salida vectorial actual, en coordenadas 0..24
Procedure SymbolDraw(Symbol)
  Select Symbol
    Case #RadSymbol_File
      MovePathCursor(6, 3) : AddPathLine(14, 3) : AddPathLine(19, 8) : AddPathLine(19, 21) : AddPathLine(6, 21) : ClosePath() : SymStroke()
      MovePathCursor(14, 3) : AddPathLine(14, 8) : AddPathLine(19, 8) : SymStroke()
    Case #RadSymbol_New
      MovePathCursor(6, 3) : AddPathLine(14, 3) : AddPathLine(19, 8) : AddPathLine(19, 21) : AddPathLine(6, 21) : ClosePath() : SymStroke()
      MovePathCursor(14, 3) : AddPathLine(14, 8) : AddPathLine(19, 8) : SymStroke()
      MovePathCursor(12.5, 11) : AddPathLine(12.5, 17) : SymStroke()
      MovePathCursor(9.5, 14) : AddPathLine(15.5, 14) : SymStroke()
    Case #RadSymbol_Folder
      MovePathCursor(3, 6) : AddPathLine(9, 6) : AddPathLine(11, 8.5) : AddPathLine(21, 8.5) : AddPathLine(21, 19) : AddPathLine(3, 19) : ClosePath() : SymStroke()
    Case #RadSymbol_Open
      MovePathCursor(19, 11) : AddPathLine(19, 8.5) : AddPathLine(11, 8.5) : AddPathLine(9, 6) : AddPathLine(3, 6) : AddPathLine(3, 19) : AddPathLine(19, 19) : AddPathLine(22, 11) : AddPathLine(6.5, 11) : AddPathLine(3, 19) : SymStroke()
    Case #RadSymbol_Save
      MovePathCursor(4, 4) : AddPathLine(16, 4) : AddPathLine(20, 8) : AddPathLine(20, 20) : AddPathLine(4, 20) : ClosePath() : SymStroke()
      MovePathCursor(7, 20) : AddPathLine(7, 14) : AddPathLine(17, 14) : AddPathLine(17, 20) : SymStroke()
      MovePathCursor(8, 4) : AddPathLine(8, 8) : AddPathLine(15, 8) : AddPathLine(15, 4) : SymStroke()
    Case #RadSymbol_Cut
      AddPathCircle(6.5, 18, 3) : SymStroke()
      AddPathCircle(17.5, 18, 3) : SymStroke()
      MovePathCursor(8.6, 15.8) : AddPathLine(16.5, 4) : SymStroke()
      MovePathCursor(15.4, 15.8) : AddPathLine(7.5, 4) : SymStroke()
    Case #RadSymbol_Copy
      SymRoundBox(9, 9, 11, 11, 2) : SymStroke()
      MovePathCursor(9, 15) : AddPathLine(5, 15) : AddPathLine(4, 14) : AddPathLine(4, 5) : AddPathLine(5, 4) : AddPathLine(14, 4) : AddPathLine(15, 5) : AddPathLine(15, 9) : SymStroke()
    Case #RadSymbol_Paste
      MovePathCursor(9, 5) : AddPathLine(6, 5) : AddPathLine(5, 6) : AddPathLine(5, 20) : AddPathLine(6, 21) : AddPathLine(18, 21) : AddPathLine(19, 20) : AddPathLine(19, 6) : AddPathLine(18, 5) : AddPathLine(15, 5) : SymStroke()
      SymRoundBox(9, 3, 6, 4, 1) : SymStroke()
    Case #RadSymbol_Undo
      MovePathCursor(10, 20) : AddPathLine(14, 20) : AddPathCircle(14, 14.5, 5.5, 90, -90, #PB_Path_Connected | #PB_Path_CounterClockwise) : AddPathLine(4, 9) : SymStroke()
      MovePathCursor(7.45, 6.11) : AddPathLine(4, 9) : AddPathLine(7.45, 11.89) : SymStroke()
    Case #RadSymbol_Redo
      MovePathCursor(14, 20) : AddPathLine(10, 20) : AddPathCircle(10, 14.5, 5.5, 90, 270, #PB_Path_Connected) : AddPathLine(20, 9) : SymStroke()
      MovePathCursor(16.55, 11.89) : AddPathLine(20, 9) : AddPathLine(16.55, 6.11) : SymStroke()
    Case #RadSymbol_Delete
      MovePathCursor(3, 6) : AddPathLine(21, 6) : SymStroke()
      MovePathCursor(9, 6) : AddPathLine(9, 3.5) : AddPathLine(15, 3.5) : AddPathLine(15, 6) : SymStroke()
      MovePathCursor(5, 6) : AddPathLine(6, 21) : AddPathLine(18, 21) : AddPathLine(19, 6) : SymStroke()
      MovePathCursor(10, 10.5) : AddPathLine(10, 16.5) : SymStroke()
      MovePathCursor(14, 10.5) : AddPathLine(14, 16.5) : SymStroke()
    Case #RadSymbol_Add
      MovePathCursor(12, 5) : AddPathLine(12, 19) : SymStroke()
      MovePathCursor(5, 12) : AddPathLine(19, 12) : SymStroke()
    Case #RadSymbol_Remove
      MovePathCursor(5, 12) : AddPathLine(19, 12) : SymStroke()
    Case #RadSymbol_Close
      MovePathCursor(6, 6) : AddPathLine(18, 18) : SymStroke()
      MovePathCursor(18, 6) : AddPathLine(6, 18) : SymStroke()
    Case #RadSymbol_Check
      MovePathCursor(4, 12.5) : AddPathLine(9.5, 18) : AddPathLine(20, 6) : SymStroke()
    Case #RadSymbol_Search
      AddPathCircle(10.5, 10.5, 6.5) : SymStroke()
      MovePathCursor(15.3, 15.3) : AddPathLine(20.5, 20.5) : SymStroke()
    Case #RadSymbol_Edit
      MovePathCursor(4, 20) : AddPathLine(5, 15.5) : AddPathLine(15.5, 5) : AddPathLine(19, 8.5) : AddPathLine(8.5, 19) : ClosePath() : SymStroke()
      MovePathCursor(13, 7.5) : AddPathLine(16.5, 11) : SymStroke()
    Case #RadSymbol_Refresh
      AddPathCircle(12, 12, 8, 30, 330) : SymStroke()
      MovePathCursor(14.1, 6.71) : AddPathLine(18.93, 8) : AddPathLine(20.22, 3.17) : SymStroke()
    Case #RadSymbol_ArrowUp
      MovePathCursor(12, 19) : AddPathLine(12, 5) : SymStroke()
      MovePathCursor(6, 11) : AddPathLine(12, 5) : AddPathLine(18, 11) : SymStroke()
    Case #RadSymbol_ArrowDown
      MovePathCursor(12, 5) : AddPathLine(12, 19) : SymStroke()
      MovePathCursor(6, 13) : AddPathLine(12, 19) : AddPathLine(18, 13) : SymStroke()
    Case #RadSymbol_ArrowLeft
      MovePathCursor(19, 12) : AddPathLine(5, 12) : SymStroke()
      MovePathCursor(11, 6) : AddPathLine(5, 12) : AddPathLine(11, 18) : SymStroke()
    Case #RadSymbol_ArrowRight
      MovePathCursor(5, 12) : AddPathLine(19, 12) : SymStroke()
      MovePathCursor(13, 6) : AddPathLine(19, 12) : AddPathLine(13, 18) : SymStroke()
    Case #RadSymbol_ChevronUp
      MovePathCursor(6, 15) : AddPathLine(12, 9) : AddPathLine(18, 15) : SymStroke()
    Case #RadSymbol_ChevronDown
      MovePathCursor(6, 9) : AddPathLine(12, 15) : AddPathLine(18, 9) : SymStroke()
    Case #RadSymbol_ChevronLeft
      MovePathCursor(15, 6) : AddPathLine(9, 12) : AddPathLine(15, 18) : SymStroke()
    Case #RadSymbol_ChevronRight
      MovePathCursor(9, 6) : AddPathLine(15, 12) : AddPathLine(9, 18) : SymStroke()
    Case #RadSymbol_Home
      MovePathCursor(3, 11) : AddPathLine(12, 3) : AddPathLine(21, 11) : SymStroke()
      MovePathCursor(5.5, 9) : AddPathLine(5.5, 21) : AddPathLine(18.5, 21) : AddPathLine(18.5, 9) : SymStroke()
      MovePathCursor(10, 21) : AddPathLine(10, 15) : AddPathLine(14, 15) : AddPathLine(14, 21) : SymStroke()
    Case #RadSymbol_Info
      AddPathCircle(12, 12, 9) : SymStroke()
      MovePathCursor(12, 11) : AddPathLine(12, 16.5) : SymStroke()
      AddPathCircle(12, 7.8, 1.25) : FillPath()
    Case #RadSymbol_Warning
      MovePathCursor(12, 3.5) : AddPathLine(21.5, 20) : AddPathLine(2.5, 20) : ClosePath() : SymStroke()
      MovePathCursor(12, 9.5) : AddPathLine(12, 14) : SymStroke()
      AddPathCircle(12, 17, 1.25) : FillPath()
    Case #RadSymbol_Error
      AddPathCircle(12, 12, 9) : SymStroke()
      MovePathCursor(9, 9) : AddPathLine(15, 15) : SymStroke()
      MovePathCursor(15, 9) : AddPathLine(9, 15) : SymStroke()
    Case #RadSymbol_Help
      AddPathCircle(12, 12, 9) : SymStroke()
      AddPathCircle(12, 9.5, 2.8, -180, 30) : AddPathLine(12, 13.3) : SymStroke()
      AddPathCircle(12, 16.8, 1.25) : FillPath()
    Case #RadSymbol_Settings
      MovePathCursor(18.82, 10.43) : AddPathLine(21.51, 10.66) : AddPathLine(21.51, 13.34) : AddPathLine(18.82, 13.57) : AddPathLine(17.94, 15.71) : AddPathLine(19.67, 17.78) : AddPathLine(17.78, 19.67) : AddPathLine(15.71, 17.94) : AddPathLine(13.57, 18.82) : AddPathLine(13.34, 21.51) : AddPathLine(10.66, 21.51) : AddPathLine(10.43, 18.82) : AddPathLine(8.29, 17.94) : AddPathLine(6.22, 19.67) : AddPathLine(4.33, 17.78) : AddPathLine(6.06, 15.71) : AddPathLine(5.18, 13.57) : AddPathLine(2.49, 13.34) : AddPathLine(2.49, 10.66) : AddPathLine(5.18, 10.43) : AddPathLine(6.06, 8.29) : AddPathLine(4.33, 6.22) : AddPathLine(6.22, 4.33) : AddPathLine(8.29, 6.06) : AddPathLine(10.43, 5.18) : AddPathLine(10.66, 2.49) : AddPathLine(13.34, 2.49) : AddPathLine(13.57, 5.18) : AddPathLine(15.71, 6.06) : AddPathLine(17.78, 4.33) : AddPathLine(19.67, 6.22) : AddPathLine(17.94, 8.29) : ClosePath() : SymStroke()
      AddPathCircle(12, 12, 3) : SymStroke()
    Case #RadSymbol_Menu
      MovePathCursor(4, 6) : AddPathLine(20, 6) : SymStroke()
      MovePathCursor(4, 12) : AddPathLine(20, 12) : SymStroke()
      MovePathCursor(4, 18) : AddPathLine(20, 18) : SymStroke()
    Case #RadSymbol_Eye
      MovePathCursor(2, 12) : AddPathCurve(5.5, 5.5, 18.5, 5.5, 22, 12) : AddPathCurve(18.5, 18.5, 5.5, 18.5, 2, 12) : ClosePath() : SymStroke()
      AddPathCircle(12, 12, 3) : SymStroke()
    Case #RadSymbol_EyeOff
      MovePathCursor(2, 12) : AddPathCurve(5.5, 5.5, 18.5, 5.5, 22, 12) : AddPathCurve(18.5, 18.5, 5.5, 18.5, 2, 12) : ClosePath() : SymStroke()
      AddPathCircle(12, 12, 3) : SymStroke()
      MovePathCursor(4, 4) : AddPathLine(20, 20) : SymStroke()
    Case #RadSymbol_Lock
      SymRoundBox(5, 11, 14, 10, 2) : SymStroke()
      MovePathCursor(8, 11) : AddPathLine(8, 8) : AddPathCircle(12, 8, 4, 180, 360, #PB_Path_Connected) : AddPathLine(16, 11) : SymStroke()
      AddPathCircle(12, 16, 1.25) : FillPath()
    Case #RadSymbol_Play
      MovePathCursor(7, 4.5) : AddPathLine(19.5, 12) : AddPathLine(7, 19.5) : ClosePath() : FillPath(#PB_Path_Preserve) : SymStroke()
    Case #RadSymbol_Pause
      SymRoundBox(6, 5, 4, 14, 1) : FillPath(#PB_Path_Preserve) : SymStroke()
      SymRoundBox(14, 5, 4, 14, 1) : FillPath(#PB_Path_Preserve) : SymStroke()
    Case #RadSymbol_Stop
      SymRoundBox(6, 6, 12, 12, 2) : FillPath(#PB_Path_Preserve) : SymStroke()
    Case #RadSymbol_LockOpen
      SymRoundBox(5, 11, 14, 10, 2) : SymStroke()
      MovePathCursor(8, 11) : AddPathLine(8, 7) : AddPathCircle(12, 7, 4, 180, 360, #PB_Path_Connected) : AddPathLine(16, 8) : SymStroke()
      AddPathCircle(12, 16, 1.25) : FillPath()
    Case #RadSymbol_More
      AddPathCircle(5, 12, 1.75) : FillPath()
      AddPathCircle(12, 12, 1.75) : FillPath()
      AddPathCircle(19, 12, 1.75) : FillPath()
  EndSelect
EndProcedure

;--- API pública ---------------------------------------------------------------------

Procedure.i RadSymbolImage(Symbol, Size = 16, Color = #PB_Default)
  Protected Px, Key$, Img, *t.RadTheme
  If Symbol < 0 Or Symbol >= #RadSymbol_Count : ProcedureReturn 0 : EndIf
  If Size <= 0 : Size = 16 : EndIf
  If Color = #PB_Default
    *t = ThemePtr(GlobalThemeName$)
    If *t : Color = *t\Color[#RadColor_Text] : Else : Color = RGBA(0, 0, 0, 255) : EndIf
  Else
    Color = ToRGBA(Color)
  EndIf
  Px = MaxI(Round(Size * DpiScale(), #PB_Round_Up), 1)
  Key$ = Str(Symbol) + "|" + Str(Px) + "|" + Str(Color)
  If FindMapElement(SymbolImages(), Key$) And IsImage(SymbolImages())
    ProcedureReturn SymbolImages()
  EndIf
  Img = CreateImage(#PB_Any, Px, Px, 32, #PB_Image_Transparent)
  If Img = 0 : ProcedureReturn 0 : EndIf
  If StartVectorDrawing(ImageVectorOutput(Img))
    ScaleCoordinates(Px / 24.0, Px / 24.0)
    VectorSourceColor(Color)
    SymbolDraw(Symbol)
    StopVectorDrawing()
  EndIf
  SymbolImages(Key$) = Img
  ProcedureReturn Img
EndProcedure

; Nombre del símbolo ("Folder" para #RadSymbol_Folder...), "" si no existe
Procedure.s RadSymbolName(Symbol)
  Protected i, Name$
  If Symbol < 0 Or Symbol >= #RadSymbol_Count : ProcedureReturn "" : EndIf
  Restore RadSymbolNames
  For i = 0 To Symbol
    Read.s Name$
  Next
  ProcedureReturn Name$
EndProcedure

DataSection
  RadSymbolNames:
  Data.s "File", "New", "Folder", "Open", "Save", "Cut"
  Data.s "Copy", "Paste", "Undo", "Redo", "Delete", "Add"
  Data.s "Remove", "Close", "Check", "Search", "Edit", "Refresh"
  Data.s "ArrowUp", "ArrowDown", "ArrowLeft", "ArrowRight", "ChevronUp", "ChevronDown"
  Data.s "ChevronLeft", "ChevronRight", "Home", "Info", "Warning", "Error"
  Data.s "Help", "Settings", "Menu", "Eye", "EyeOff", "Lock"
  Data.s "Play", "Pause", "Stop", "LockOpen", "More"
EndDataSection
