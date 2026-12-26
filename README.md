# Barra lateral para Rainmeter

<img src="vista-previa.png" align="right" width="150" alt="Vista previa / Preview">

**[English below](#english)**

Barra de monitoreo vertical para Windows, siempre visible en el borde derecho de la pantalla. **No tapa tus ventanas y respeta Windows + flechas.**

### Qué muestra

- **CPU, RAM y GPU:** porcentaje de uso, con medidor circular e historial.
- **Espacio en disco:** porcentaje ocupado, con los GB usados y libres.
- **Red:** velocidad de bajada y de subida, con historial.
- Los círculos se ponen rojos desde el 90 %.

### Instalación

1. Instala [Rainmeter](https://www.rainmeter.net/) (`winget install Rainmeter.Rainmeter`) y ábrelo una vez.
2. Descarga este proyecto (**Code > Download ZIP**) y descomprímelo.
3. Abre PowerShell en esa carpeta y ejecuta:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\instalar.ps1
   ```

Para quitarla, agrega `-Quitar` al mismo comando.

### Cómo funciona

- La barra se adapta al alto de la pantalla principal. El diseño base es de 150 × 1152 píxeles.
- `reservar-franja.ps1` queda en segundo plano y reserva el espacio con el mecanismo oficial de Windows (AppBar). La opción `DesktopWorkArea` de Rainmeter también reserva espacio, pero en mis pruebas con Windows 11 impedía acoplar ventanas con Windows + flechas.
- La barra se oculta sola mientras una ventana ocupa toda la pantalla principal (presentaciones, videos, juegos) y reaparece al terminar.
- El instalador crea un acceso directo para que ese script se abra con Windows. No necesita permisos de administrador.
- Para que la barra aparezca al encender el equipo, Rainmeter también debe iniciarse con Windows.
- El idioma y la unidad de disco se cambian al inicio de `BarraLateral.ini`.

Probada con Rainmeter 5.0 en Windows 11, con la barra de tareas abajo y escala del 100 %.

---

## English

A vertical system monitor for Windows that stays visible on the right edge of your screen. **It doesn't cover your windows, and Win + arrow snapping keeps working.**

### What it shows

- **CPU, RAM and GPU:** usage percentage with a ring gauge and history.
- **Disk space:** percentage used, plus GB used and free.
- **Network:** download and upload speed with history.
- Rings turn red at 90%.

### Install

1. Install [Rainmeter](https://www.rainmeter.net/) (`winget install Rainmeter.Rainmeter`) and open it once.
2. Download this project (**Code > Download ZIP**) and unzip it.
3. Open PowerShell in that folder and run:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\instalar.ps1 -Idioma en
   ```

To uninstall, run `powershell -ExecutionPolicy Bypass -File .\instalar.ps1 -Quitar`.

### How it works

- The bar scales to the height of your main display. The base design is 150 × 1152 pixels.
- `reservar-franja.ps1` runs in the background and reserves the space using the official Windows AppBar mechanism. Rainmeter's own `DesktopWorkArea` option also reserves space, but in my Windows 11 tests it broke Win + arrow snapping.
- The bar hides itself while a window fills the whole main display (slideshows, videos, games) and comes back afterwards.
- The installer adds a startup shortcut for that script. No administrator rights needed.
- For the bar to appear when you turn on your PC, Rainmeter must also start with Windows.
- Language and disk drive are set at the top of `BarraLateral.ini`.

Tested with Rainmeter 5.0 on Windows 11, with the taskbar at the bottom and 100% scaling.

## Licencia / License

[MIT](LICENSE)
