# Reserva la franja derecha de la pantalla principal para la barra lateral.
# Usa el mecanismo oficial de Windows (AppBar), compatible con Windows + flechas.
# El ancho se calcula igual que en BarraLateral.ini (150 px por cada 1152 de alto).
# La franja se reserva solo mientras Rainmeter esta abierto.
# Tambien oculta la barra mientras una ventana ocupa toda la pantalla principal
# (presentacion de PowerPoint, video, juego) y la vuelve a mostrar al terminar.

$primero = $false
$mutex = New-Object System.Threading.Mutex($true, 'BarraLateral_ReservarFranja', [ref]$primero)
if (-not $primero) { exit }

Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @'
using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;
using System.Windows.Forms;

public class Franja : Form
{
    [StructLayout(LayoutKind.Sequential)]
    struct RECT { public int Left, Top, Right, Bottom; }

    [StructLayout(LayoutKind.Sequential)]
    struct APPBARDATA
    {
        public int cbSize; public IntPtr hWnd; public int uCallbackMessage;
        public int uEdge; public RECT rc; public IntPtr lParam;
    }

    [DllImport("shell32.dll")] static extern UIntPtr SHAppBarMessage(int msg, ref APPBARDATA data);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int RegisterWindowMessage(string s);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();

    delegate bool Visitar(IntPtr h, IntPtr l);
    [DllImport("user32.dll")] static extern bool EnumWindows(Visitar f, IntPtr l);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")] static extern bool GetWindowRect(IntPtr h, out RECT r);
    [DllImport("user32.dll")] static extern int GetWindowLong(IntPtr h, int indice);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetClassName(IntPtr h, StringBuilder s, int max);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowText(IntPtr h, StringBuilder s, int max);
    [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr h, int atributo, out int valor, int largo);

    const int Nueva = 0, Quitar = 1, Consultar = 2, Ubicar = 3, Derecha = 2;
    readonly int aviso, explorador;
    readonly Timer reloj = new Timer(), relojCompleta = new Timer();
    bool registrada, ubicando, oculta;

    public Franja()
    {
        ShowInTaskbar = false;
        aviso = RegisterWindowMessage("BarraLateralFranja");
        explorador = RegisterWindowMessage("TaskbarCreated");
        IntPtr h = Handle;                  // crea la ventana sin mostrarla
        reloj.Interval = 2000;
        reloj.Tick += delegate { Revisar(); };
        reloj.Start();
        relojCompleta.Interval = 400;
        relojCompleta.Tick += delegate { RevisarPantallaCompleta(); };
        relojCompleta.Start();
        Revisar();
    }

    protected override void SetVisibleCore(bool value) { base.SetVisibleCore(false); }

    APPBARDATA Datos()
    {
        var d = new APPBARDATA();
        d.cbSize = Marshal.SizeOf(typeof(APPBARDATA));
        d.hWnd = Handle; d.uCallbackMessage = aviso; d.uEdge = Derecha;
        return d;
    }

    void Revisar()
    {
        Process[] p = Process.GetProcessesByName("Rainmeter");
        bool abierto = p.Length > 0;
        foreach (Process x in p) x.Dispose();
        if (abierto && !registrada) Reservar();
        else if (!abierto && registrada) Liberar();
    }

    void Reservar()
    {
        var d = Datos();
        registrada = SHAppBarMessage(Nueva, ref d) != UIntPtr.Zero;
        Colocar();
    }

    void Liberar()
    {
        if (!registrada) return;
        var d = Datos();
        SHAppBarMessage(Quitar, ref d);
        registrada = false;
    }

    void Colocar()
    {
        if (!registrada || ubicando) return;
        ubicando = true;
        try
        {
            var b = Screen.PrimaryScreen.Bounds;
            int ancho = (int)Math.Round(150.0 * Screen.PrimaryScreen.WorkingArea.Height / 1152);
            var d = Datos();
            d.rc.Left = b.Right - ancho; d.rc.Top = b.Top; d.rc.Right = b.Right; d.rc.Bottom = b.Bottom;
            SHAppBarMessage(Consultar, ref d);
            d.rc.Left = d.rc.Right - ancho;
            SHAppBarMessage(Ubicar, ref d);
        }
        finally { ubicando = false; }
    }

    static string Clase(IntPtr h)
    {
        var s = new StringBuilder(256);
        GetClassName(h, s, s.Capacity);
        return s.ToString();
    }

    // Las ventanas maximizadas respetan la franja: solo una a pantalla completa cubre todo.
    static bool HayPantallaCompleta()
    {
        var b = Screen.PrimaryScreen.Bounds;
        bool hay = false;
        EnumWindows(delegate(IntPtr h, IntPtr l)
        {
            RECT r;
            if (!IsWindowVisible(h) || IsIconic(h) || !GetWindowRect(h, out r)) return true;
            if (r.Left > b.Left || r.Top > b.Top || r.Right < b.Right || r.Bottom < b.Bottom) return true;
            // Descarta capas auxiliares: transparentes al mouse, herramientas o que no se activan
            if ((GetWindowLong(h, -20) & (0x20 | 0x80 | 0x08000000)) != 0) return true;
            int invisible;                  // ventanas ocultas por Windows (otro escritorio, apps suspendidas)
            if (DwmGetWindowAttribute(h, 14, out invisible, 4) == 0 && invisible != 0) return true;
            string c = Clase(h);
            if (c == "Progman" || c == "WorkerW" || c == "Windows.UI.Core.CoreWindow"
                || c == "XamlExplorerHostIslandWindow") return true;   // escritorio, Inicio, Alt + Tab
            hay = true;
            return false;
        }, IntPtr.Zero);
        return hay;
    }

    static bool BarraVisible()
    {
        bool visible = false;
        EnumWindows(delegate(IntPtr h, IntPtr l)
        {
            if (!IsWindowVisible(h) || Clase(h) != "RainmeterMeterWindow") return true;
            var s = new StringBuilder(1024);
            GetWindowText(h, s, s.Capacity);
            if (s.ToString().IndexOf(@"\BarraLateral\", StringComparison.OrdinalIgnoreCase) < 0) return true;
            visible = true;
            return false;
        }, IntPtr.Zero);
        return visible;
    }

    void RevisarPantallaCompleta()
    {
        if (HayPantallaCompleta())
        {
            // Se comprueba siempre: la skin reaparece sola si se actualiza
            if (BarraVisible()) { oculta = true; Rainmeter("!Hide BarraLateral"); }
        }
        else if (oculta) { oculta = false; Rainmeter("!Show BarraLateral"); }
    }

    static void Rainmeter(string orden)
    {
        foreach (Process x in Process.GetProcessesByName("Rainmeter"))
            using (x)
                try { Process.Start(x.MainModule.FileName, orden).Dispose(); } catch { }
    }

    // Cambio la resolucion o el monitor principal: la skin recalcula su tamano.
    void CambioPantalla()
    {
        Colocar();
        Rainmeter("!Refresh BarraLateral");
    }

    protected override void WndProc(ref Message m)
    {
        if (aviso != 0 && m.Msg == aviso) { if (m.WParam.ToInt64() == 1) Colocar(); return; }
        if (explorador != 0 && m.Msg == explorador) { registrada = false; Revisar(); }   // se reinicio el Explorador
        base.WndProc(ref m);
        if (m.Msg == 0x7E && IsHandleCreated) BeginInvoke(new MethodInvoker(CambioPantalla));
    }

    protected override void Dispose(bool disposing)
    {
        if (disposing) { reloj.Dispose(); relojCompleta.Dispose(); if (oculta) Rainmeter("!Show BarraLateral"); if (IsHandleCreated) Liberar(); }
        base.Dispose(disposing);
    }
}
'@

[void][Franja]::SetProcessDPIAware()
$franja = New-Object Franja
try { [System.Windows.Forms.Application]::Run() }
finally { $franja.Dispose(); $mutex.ReleaseMutex() }
