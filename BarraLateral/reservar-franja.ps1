# Reserva la franja derecha de la pantalla principal para la barra lateral.
# Usa el mecanismo oficial de Windows (AppBar), compatible con Windows + flechas.
# El ancho se calcula igual que en BarraLateral.ini (150 px por cada 1152 de alto).
# La franja se reserva solo mientras Rainmeter esta abierto.

$primero = $false
$mutex = New-Object System.Threading.Mutex($true, 'BarraLateral_ReservarFranja', [ref]$primero)
if (-not $primero) { exit }

Add-Type -ReferencedAssemblies System.Windows.Forms, System.Drawing -TypeDefinition @'
using System;
using System.Diagnostics;
using System.Runtime.InteropServices;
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

    const int Nueva = 0, Quitar = 1, Consultar = 2, Ubicar = 3, Derecha = 2;
    readonly int aviso, explorador;
    readonly Timer reloj = new Timer();
    bool registrada, ubicando;

    public Franja()
    {
        ShowInTaskbar = false;
        aviso = RegisterWindowMessage("BarraLateralFranja");
        explorador = RegisterWindowMessage("TaskbarCreated");
        IntPtr h = Handle;                  // crea la ventana sin mostrarla
        reloj.Interval = 2000;
        reloj.Tick += delegate { Revisar(); };
        reloj.Start();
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

    // Cambio la resolucion o el monitor principal: la skin recalcula su tamano.
    void CambioPantalla()
    {
        Colocar();
        foreach (Process x in Process.GetProcessesByName("Rainmeter"))
            using (x)
                try { Process.Start(x.MainModule.FileName, "!Refresh BarraLateral").Dispose(); } catch { }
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
        if (disposing) { reloj.Dispose(); if (IsHandleCreated) Liberar(); }
        base.Dispose(disposing);
    }
}
'@

[void][Franja]::SetProcessDPIAware()
$franja = New-Object Franja
try { [System.Windows.Forms.Application]::Run() }
finally { $franja.Dispose(); $mutex.ReleaseMutex() }
