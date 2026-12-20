# Barra lateral para Rainmeter

Barra de monitoreo vertical, siempre visible en el lado derecho de la pantalla.

![Vista previa](vista-previa.png)

## Qué muestra

- **CPU, RAM, GPU y disco:** medidor circular y gráfico de historial. El círculo se pone rojo desde el 90 %.
- **Red:** velocidad de bajada y de subida, cada una con su gráfico.

## Instalación

1. Instala [Rainmeter](https://www.rainmeter.net/) o ejecuta `winget install Rainmeter.Rainmeter`.
2. Copia la carpeta `BarraLateral` a la carpeta de skins de Rainmeter. Normalmente es `Documentos\Rainmeter\Skins`.
3. Cierra Rainmeter y agrega esto a `%APPDATA%\Rainmeter\Rainmeter.ini`. La línea `DesktopWorkArea` va dentro de la sección `[Rainmeter]` que ya existe:

   ```ini
   [Rainmeter]
   DesktopWorkArea=0,0,1770,1152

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

`DesktopWorkArea` reserva la franja derecha para que las ventanas maximizadas no queden debajo de la barra.

## Otras resoluciones

Los valores están pensados para una pantalla de 1920 × 1200 al 100 % de escala, con una barra de tareas de 48 píxeles. Para otra pantalla:

- `WindowX` = ancho de la pantalla − 150
- `DesktopWorkArea` = `0,0,(ancho − 150),(alto − barra de tareas)`
- El alto de la barra (1152) y la posición de cada panel se cambian en `BarraLateral.ini`.

## Requisitos

Windows 10 u 11 y Rainmeter. Probado con Rainmeter 5.0 en Windows 11.
