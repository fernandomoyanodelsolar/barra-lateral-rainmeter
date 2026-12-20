# Barra lateral para Rainmeter

Barra de monitoreo vertical, siempre visible en el lado derecho de la pantalla.

![Vista previa](vista-previa.png)

## Qué muestra

- **CPU, RAM y gráficos (GPU):** porcentaje de uso, con medidor circular y gráfico de historial.
- **Espacio en disco:** porcentaje ocupado de la unidad C:, con los GB usados y libres.
- El círculo se pone rojo desde el 90 %.
- **Red:** velocidad de bajada y de subida, cada una con su gráfico.

## Instalación

1. Instala [Rainmeter](https://www.rainmeter.net/) o ejecuta `winget install Rainmeter.Rainmeter`.
2. Copia la carpeta `BarraLateral` a la carpeta de skins de Rainmeter. Normalmente es `Documentos\Rainmeter\Skins`.
3. Cierra Rainmeter y agrega esto a `%APPDATA%\Rainmeter\Rainmeter.ini`:

   ```ini
   [BarraLateral]
   Active=1
   WindowX=1770
   WindowY=0
   AlwaysOnTop=1
   Draggable=0
   SnapEdges=0
   KeepOnScreen=1
   ```

4. Abre Rainmeter.
5. Ejecuta `reservar-franja.ps1` para que las ventanas no queden debajo de la barra:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "RUTA\BarraLateral\reservar-franja.ps1"
   ```

   Para que se abra con Windows, crea un acceso directo con ese comando en la carpeta que se abre con `shell:startup`.

El script queda en segundo plano y reserva la franja mientras Rainmeter está abierto. No uses la opción `DesktopWorkArea` de Rainmeter para esto: en Windows 11 impide acoplar ventanas con Windows + flechas.

## Otras resoluciones

Los valores están pensados para una pantalla de 1920 × 1200 al 100 % de escala, con una barra de tareas de 48 píxeles. Para otra pantalla:

- `WindowX` = ancho de la pantalla − 150
- El alto de la barra (1152) y la posición de cada panel se cambian en `BarraLateral.ini`.

## Requisitos

Windows 10 u 11 y Rainmeter. Probado con Rainmeter 5.0 en Windows 11.
