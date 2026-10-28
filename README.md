# Radget

Gadgets personalizables para PureBasic, construidos sobre `CanvasGadget`.

- Colores, bordes redondeados o rectos, temas claro, oscuro o personalizados.
- Se usan igual que los gadgets estándar (mismos parámetros, flags y eventos).
- Compatibles con DPI.
- Sin librerías ni APIs externas: solo comandos de PureBasic.
- Linux, Windows y macOS.

**Estado:** fase 0 (núcleo + `RadButtonGadget`). Ver la hoja de ruta en el proyecto.

## Requisitos

- PureBasic **6.50** o superior.
- Los archivos fuente están en UTF-8 con BOM (necesario para que el IDE y el compilador lean bien los acentos).
- Recomendado: activar *Enable DPI aware executable* en las opciones del compilador.

## Uso

```purebasic
XIncludeFile "Radget.pbi"

OpenWindow(0, 0, 0, 300, 100, "Radget", #PB_Window_SystemMenu | #PB_Window_ScreenCentered)
RadApplyThemeToWindow(0)
RadButtonGadget(0, 10, 10, 150, 32, "Aceptar", #PB_Button_Default)

Repeat
  Event = WaitWindowEvent()
  If Event = #PB_Event_Gadget And EventGadget() = 0 And RadEventType() = #PB_EventType_LeftClick
    Debug "Pulsado"
  EndIf
Until Event = #PB_Event_CloseWindow
```

### Usar los nombres estándar

Incluyendo además `RadgetMacros.pbi`, el código existente pasa a usar Radget sin cambios:

```purebasic
XIncludeFile "Radget.pbi"
XIncludeFile "RadgetMacros.pbi"

ButtonGadget(0, 10, 10, 150, 32, "Aceptar")   ; ahora es un RadButtonGadget
```

Las funciones genéricas (`SetGadgetText`, `DisableGadget`, …) detectan si el gadget es Radget y, si no lo es, llaman al comando nativo.

### Temas

```purebasic
RadSetGlobalTheme("Dark")                      ; "Light" (por defecto) o "Dark"
RadApplyThemeToWindow(0)                       ; color de fondo de la ventana

RadThemeCopy("MiTema", "Light")                ; tema propio a partir de otro
RadThemeSetValue("MiTema", #RadValue_Radius, 0)
RadThemeSetColor("MiTema", #RadColor_Accent, RGB(30, 140, 70))
RadSetGadgetTheme(0, "MiTema")                 ; solo para ese gadget

RadSetGadgetColor(0, #PB_Gadget_BackColor, RGB(255, 230, 150))  ; como SetGadgetColor
```

## Estructura

```
Radget.pbi          punto de entrada (módulo Radget)
RadgetMacros.pbi    macros opcionales con los nombres estándar
core/               núcleo: utilidades, DPI, temas, registro y eventos, dibujo
gadgets/            un archivo por gadget
examples/           programas de prueba
```

## Diferencias conocidas con los gadgets estándar

- El canvas manda eventos que el gadget estándar no mandaría (`MouseMove`, `MouseEnter`, `KeyDown`, un `LeftClick` al soltar fuera del botón…). Usando `RadEventType()` en lugar de `EventType()` se reciben solo los del gadget estándar; el resto llegan como `#RadEventType_Ignored`. Con `RadgetMacros.pbi`, `EventType()` ya hace esto. `RadSetEventFilter(#False)` desactiva el filtro.
- `SetGadgetFont()` admite un tercer parámetro opcional con el tamaño en píxeles lógicos.
- Al cerrar una ventana conviene liberar los gadgets con `RadFreeGadget()` (o `FreeGadget()` con las macros) para liberar su memoria interna.

## Licencia

MIT. Ver [LICENSE](LICENSE).
