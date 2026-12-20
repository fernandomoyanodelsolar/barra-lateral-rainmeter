# Instala la barra lateral en Rainmeter y la deja lista para iniciar con Windows.
#   .\instalar.ps1               espanol
#   .\instalar.ps1 -Idioma en    English
#   .\instalar.ps1 -Quitar       desinstala / uninstall
param([ValidateSet('es', 'en')][string]$Idioma = 'es', [switch]$Quitar)
$ErrorActionPreference = 'Stop'

$rainmeter = @("$env:ProgramFiles\Rainmeter\Rainmeter.exe", "${env:ProgramFiles(x86)}\Rainmeter\Rainmeter.exe") |
    Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $rainmeter) { throw 'Rainmeter no esta instalado / is not installed: winget install Rainmeter.Rainmeter' }

# Carpeta de skins configurada en Rainmeter
$ini = "$env:APPDATA\Rainmeter\Rainmeter.ini"
if (-not (Test-Path $ini)) { throw 'Abre Rainmeter una vez y vuelve a intentarlo / Open Rainmeter once and try again.' }
$linea = Get-Content $ini | Where-Object { $_ -match '^SkinPath=' } | Select-Object -First 1
$skins = if ($linea) { $linea.Substring(9).Trim() } else { Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'Rainmeter\Skins' }
$destino = Join-Path $skins 'BarraLateral'
$inicio = [Environment]::GetFolderPath('Startup')
$franja = Join-Path $inicio 'Barra lateral - reservar franja.lnk'
$powershell = "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe"

# Cierra una copia anterior del script de la franja
Get-CimInstance Win32_Process -Filter "Name='powershell.exe'" |
    Where-Object { $_.CommandLine -like '*-File*reservar-franja.ps1*' -and $_.ProcessId -ne $PID } |
    ForEach-Object { Stop-Process -Id $_.ProcessId }

if (-not (Get-Process Rainmeter -ErrorAction SilentlyContinue)) { Start-Process $rainmeter; Start-Sleep 3 }

if ($Quitar) {
    & $rainmeter !DeactivateConfig BarraLateral
    Remove-Item $franja -ErrorAction SilentlyContinue
    'BarraLateral.ini', 'reservar-franja.ps1', 'textos-es.inc', 'textos-en.inc' |
        ForEach-Object { Remove-Item (Join-Path $destino $_) -ErrorAction SilentlyContinue }
    if ((Test-Path $destino) -and -not (Get-ChildItem $destino)) { Remove-Item $destino }
    Write-Host 'Listo: barra quitada / Done: sidebar removed.'
    return
}

New-Item -ItemType Directory -Force $destino | Out-Null
Copy-Item "$PSScriptRoot\BarraLateral\*" $destino -Force
Get-ChildItem $destino | Unblock-File
$skin = Join-Path $destino 'BarraLateral.ini'
(Get-Content $skin) -replace '^Idioma=.*', "Idioma=$Idioma" | Set-Content $skin -Encoding Ascii

$acceso = (New-Object -ComObject WScript.Shell).CreateShortcut($franja)
$acceso.TargetPath = $powershell
$acceso.Arguments = "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$destino\reservar-franja.ps1`""
$acceso.WindowStyle = 7
$acceso.Save()

& $rainmeter !RefreshApp
Start-Sleep 2
& $rainmeter !ActivateConfig BarraLateral BarraLateral.ini
Start-Sleep 1
& $rainmeter !Refresh BarraLateral
Start-Process $franja
Write-Host 'Listo: la barra esta a la derecha de la pantalla principal / Done: the sidebar is on the right edge of the main display.'