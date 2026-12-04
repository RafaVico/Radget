;==============================================================================
; Radget - RadPropertyGadget, paso 1: base (fase 8)
;------------------------------------------------------------------------------
; Qué comprobar:
;  1. Filas de texto, información, número, decimal, combo, casilla y botón, con
;     sus etiquetas alineadas y los editores ocupando el resto del ancho.
;  2. Separadores: un clic (o Espacio/Intro con el foco; Izquierda/Derecha)
;     pliega o despliega el grupo con animación; la flecha gira. El grupo
;     "Archivos" empieza plegado.
;  3. "Forma": cambia entre la banda clásica y cajas con esquinas redondeadas.
;  4. Arrastrar en horizontal la etiqueta "Ancho", "Escala"...: cambia el valor
;     (Mayús: más fino; Ctrl: más rápido). Cada cambio llega como Change.
;  5. Las filas de información largas ocupan varias líneas; al estrechar la
;     ventana crecen en alto.
;  6. Tab recorre las filas en orden; no entra en las de un grupo plegado.
;  7. El registro muestra cada Change / LeftClick con la fila y su valor
;     (GetPropertyText). Los cambios por código ("Restablecer") no avisan, y
;     desplazar el inspector tampoco.
;  8. Botones de prueba: quitar una fila, quitar el separador "Material" (sus
;     filas pasan a "Geometría" con sus valores), deshabilitar una fila, tema
;     oscuro, y redimensionar la ventana (el inspector está anclado).
;==============================================================================

EnableExplicit

XIncludeFile "../../Radget.pbi"

Enumeration Windows
  #Win
EndEnumeration

Enumeration Gadgets
  #Props
  #Log
  #BtnStyle
  #BtnDark
  #BtnRemoveRow
  #BtnRemoveSep
  #BtnDisable
EndEnumeration

Define Event, Item, Type
Define Name, Visible, Align, Width, Height, Scale, Angle, Info1, Info2, Reset, Material, Rough, Files

Procedure AddLog(Text$)
  RadAddGadgetItem(#Log, 0, Text$)
EndProcedure

; Índice de una fila por su etiqueta (los índices cambian al quitar filas)
Procedure.i Row(Label$)
  Protected i
  For i = 0 To RadCountProperties(#Props) - 1
    If RadGetPropertyLabel(#Props, i) = Label$ : ProcedureReturn i : EndIf
  Next
  ProcedureReturn -1
EndProcedure

OpenWindow(#Win, 0, 0, 860, 640, "Radget " + #Radget_Version$ + " - RadPropertyGadget (paso 1)", #PB_Window_SystemMenu | #PB_Window_SizeGadget | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(#Win)

RadPropertyGadget(#Props, 10, 10, 440, 620)
RadSetGadgetAnchor(#Props, #RadAnchor_Left | #RadAnchor_Top | #RadAnchor_Bottom) ; crece en alto; el ancho lo fija la columna de botones
RadSetPropertyLabelWidth(#Props, 130)

RadAddPropertySeparator(#Props, "General")
Name    = RadAddPropertyText(#Props, "Nombre", "Ventana principal")
Visible = RadAddPropertyCheckBox(#Props, "Visible", #True)
Align   = RadAddPropertyCombo(#Props, "Alineación", "Izquierda|Centro|Derecha", 1)

RadAddPropertySeparator(#Props, "Geometría")
Width   = RadAddPropertyNumber(#Props, "Ancho", 640, 0, 4096)
Height  = RadAddPropertyNumber(#Props, "Alto", 480, 0, 4096)
Scale   = RadAddPropertyFloat(#Props, "Escala", 1.0, 0.1, 10.0)
Angle   = RadAddPropertyFloat(#Props, "Rotación", 0.0, -360.0, 360.0, 1)

Material = RadAddPropertySeparator(#Props, "Material")
Rough    = RadAddPropertyFloat(#Props, "Rugosidad", 0.5, 0.0, 1.0, 3)
RadAddPropertyCheckBox(#Props, "Doble cara", #False)

RadAddPropertySeparator(#Props, "Estadísticas")
RadAddPropertyInfo(#Props, "Vértices", "24")
Info1 = RadAddPropertyInfo(#Props, "Origen", "Importado de modelos/casa_rustica_con_tejado_de_madera_y_chimenea.obj el 31/10/2026 a las 16:20")
Info2 = RadAddPropertyInfo(#Props, "Notas", "Primera línea." + #LF$ + "Segunda línea, que es bastante más larga y tendrá que partirse si el inspector es estrecho.")

Files = RadAddPropertySeparator(#Props, "Archivos")
RadAddPropertyText(#Props, "Ruta", "/home/usuario/proyecto")
Reset = RadAddPropertyButton(#Props, "Valores", "Restablecer")
RadSetPropertyCollapsed(#Props, Files, #True)

RadButtonGadget(#BtnStyle, 466, 10, 180, 30, "Forma: cajas", #PB_Button_Toggle)
RadButtonGadget(#BtnDark, 656, 10, 190, 30, "Tema oscuro", #PB_Button_Toggle)
RadButtonGadget(#BtnRemoveRow, 466, 48, 180, 30, "Quitar «Alto»")
RadButtonGadget(#BtnRemoveSep, 656, 48, 190, 30, "Quitar separador Material")
RadButtonGadget(#BtnDisable, 466, 86, 180, 30, "Deshabilitar «Nombre»", #PB_Button_Toggle)
RadListViewGadget(#Log, 466, 130, 380, 500)
RadSetGadgetAnchor(#Log, #RadAnchor_All)
WindowBounds(#Win, 860, 400, #PB_Ignore, #PB_Ignore)

Repeat
  Event = WaitWindowEvent()
  Select Event
    Case #PB_Event_Gadget
      Select EventGadget()
        Case #Props
          Type = RadEventType()
          Item = RadPropertyEventItem(#Props)
          Select Type
            Case #PB_EventType_Change
              AddLog("Change " + Str(Item) + ": " + RadGetPropertyLabel(#Props, Item) + " = " + RadGetPropertyText(#Props, Item))
            Case #PB_EventType_LeftClick
              AddLog("LeftClick " + Str(Item) + ": " + RadGetPropertyLabel(#Props, Item))
              If Item = Row("Valores")
                RadSetPropertyText(#Props, Row("Nombre"), "Ventana principal")
                RadSetPropertyValue(#Props, Row("Visible"), #True)
                RadSetPropertyText(#Props, Row("Alineación"), "Centro")
                RadSetPropertyValue(#Props, Row("Ancho"), 640)
                RadSetPropertyFloat(#Props, Row("Escala"), 1.0)
                RadSetPropertyFloat(#Props, Row("Rotación"), 0)
                AddLog("  valores restablecidos (sin eventos)")
              EndIf
          EndSelect
        Case #BtnStyle
          If RadEventType() = #PB_EventType_LeftClick
            If RadGetGadgetState(#BtnStyle)
              RadSetGadgetAttribute(#Props, #RadProperty_SeparatorStyle, #RadSeparator_Box)
            Else
              RadSetGadgetAttribute(#Props, #RadProperty_SeparatorStyle, #RadSeparator_Classic)
            EndIf
          EndIf
        Case #BtnDark
          If RadEventType() = #PB_EventType_LeftClick
            If RadGetGadgetState(#BtnDark) : RadSetGlobalTheme("Dark") : Else : RadSetGlobalTheme("Light") : EndIf
            RadApplyThemeToWindow(#Win)
          EndIf
        Case #BtnRemoveRow
          If RadEventType() = #PB_EventType_LeftClick And Row("Alto") >= 0
            Item = Row("Alto")
            RadRemoveProperty(#Props, Item)
            AddLog("Quitada la fila " + Str(Item) + " (las siguientes bajan un índice)")
            RadDisableGadget(#BtnRemoveRow, #True)
          EndIf
        Case #BtnRemoveSep
          If RadEventType() = #PB_EventType_LeftClick
            Item = Row("Material")
            If Item >= 0
              RadRemoveProperty(#Props, Item)
              AddLog("Quitado el separador Material: sus filas pasan a Geometría")
              RadDisableGadget(#BtnRemoveSep, #True)
            EndIf
          EndIf
        Case #BtnDisable
          If RadEventType() = #PB_EventType_LeftClick
            RadDisableProperty(#Props, Row("Nombre"), RadGetGadgetState(#BtnDisable))
          EndIf
      EndSelect
    Case #PB_Event_CloseWindow
      Break
  EndSelect
ForEver

; IDE Options = PureBasic 6.50 (Windows - x64)
; CursorPosition = 13
; Folding = -
; EnableXP
; DPIAware