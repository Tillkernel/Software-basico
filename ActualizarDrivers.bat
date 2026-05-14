@echo off
setlocal EnableDelayedExpansion
:: ============================================================
::  ActualizarDrivers.bat
::  Detecta hardware, busca drivers en paginas OFICIALES
::  y los actualiza automaticamente via Windows Update / pnputil
::  Ejecutar como Administrador
:: ============================================================

net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Ejecuta este archivo como Administrador.
    echo Clic derecho ^> "Ejecutar como administrador"
    pause
    exit /b 1
)

title Actualizador Oficial de Drivers
color 0E

echo.
echo  ============================================================
echo   ACTUALIZADOR OFICIAL DE DRIVERS
echo   Detecta tu hardware y busca en las paginas oficiales
echo  ============================================================
echo.
echo  [*] Analizando hardware del sistema, por favor espera...
echo.

:: ─────────────────────────────────────────────────────────────
:: RECOPILAR INFORMACION DEL SISTEMA
:: ─────────────────────────────────────────────────────────────
set REPORT_FILE=%TEMP%\drivers_report.txt
set HTML_FILE=%TEMP%\drivers_report.html

:: GPU
for /f "tokens=* delims=" %%i in ('wmic path win32_VideoController get Name /value 2^>nul ^| findstr "Name="') do (
    set "GPU_LINE=%%i"
    set "GPU=!GPU_LINE:Name=!"
    set "GPU=!GPU:~1!"
)

:: CPU
for /f "tokens=* delims=" %%i in ('wmic cpu get Name /value 2^>nul ^| findstr "Name="') do (
    set "CPU_LINE=%%i"
    set "CPU=!CPU_LINE:Name=!"
    set "CPU=!CPU:~1!"
)

:: Fabricante placa madre / sistema
for /f "tokens=* delims=" %%i in ('wmic computersystem get Manufacturer /value 2^>nul ^| findstr "Manufacturer="') do (
    set "MB_MFG_LINE=%%i"
    set "MB_MFG=!MB_MFG_LINE:Manufacturer=!"
    set "MB_MFG=!MB_MFG:~1!"
)
for /f "tokens=* delims=" %%i in ('wmic computersystem get Model /value 2^>nul ^| findstr "Model="') do (
    set "MB_MODEL_LINE=%%i"
    set "MB_MODEL=!MB_MODEL_LINE:Model=!"
    set "MB_MODEL=!MB_MODEL:~1!"
)

:: Placa madre (board)
for /f "tokens=* delims=" %%i in ('wmic baseboard get Manufacturer /value 2^>nul ^| findstr "Manufacturer="') do (
    set "BOARD_MFG_LINE=%%i"
    set "BOARD_MFG=!BOARD_MFG_LINE:Manufacturer=!"
    set "BOARD_MFG=!BOARD_MFG:~1!"
)
for /f "tokens=* delims=" %%i in ('wmic baseboard get Product /value 2^>nul ^| findstr "Product="') do (
    set "BOARD_MODEL_LINE=%%i"
    set "BOARD_MODEL=!BOARD_MODEL_LINE:Product=!"
    set "BOARD_MODEL=!BOARD_MODEL:~1!"
)

:: Red / Ethernet / WiFi
for /f "tokens=* delims=" %%i in ('wmic path Win32_NetworkAdapter where "PhysicalAdapter=TRUE" get Name /value 2^>nul ^| findstr "Name="') do (
    set "NET_LINE=%%i"
    set "NET=!NET_LINE:Name=!"
    set "NET=!NET:~1!"
)

:: Audio
for /f "tokens=* delims=" %%i in ('wmic path Win32_SoundDevice get Name /value 2^>nul ^| findstr "Name="') do (
    set "AUDIO_LINE=%%i"
    set "AUDIO=!AUDIO_LINE:Name=!"
    set "AUDIO=!AUDIO:~1!"
)

:: Version de Windows
for /f "tokens=* delims=" %%i in ('wmic os get Caption /value 2^>nul ^| findstr "Caption="') do (
    set "OS_LINE=%%i"
    set "OS_NAME=!OS_LINE:Caption=!"
    set "OS_NAME=!OS_NAME:~1!"
)
for /f "tokens=* delims=" %%i in ('wmic os get Version /value 2^>nul ^| findstr "Version="') do (
    set "OS_VER_LINE=%%i"
    set "OS_VER=!OS_VER_LINE:Version=!"
    set "OS_VER=!OS_VER:~1!"
)
for /f "tokens=* delims=" %%i in ('wmic os get OSArchitecture /value 2^>nul ^| findstr "OSArchitecture="') do (
    set "ARCH_LINE=%%i"
    set "ARCH=!ARCH_LINE:OSArchitecture=!"
    set "ARCH=!ARCH:~1!"
)

:: ─────────────────────────────────────────────────────────────
:: DETECTAR MARCA GPU PARA URL OFICIAL
:: ─────────────────────────────────────────────────────────────
set GPU_URL=https://www.google.com/search?q=drivers+oficiales+GPU
set GPU_BRAND=Desconocida

echo !GPU! | findstr /i "NVIDIA" >nul 2>&1
if !errorLevel! equ 0 (
    set GPU_BRAND=NVIDIA
    set GPU_URL=https://www.nvidia.com/es-la/drivers/
)
echo !GPU! | findstr /i "AMD Radeon\|Advanced Micro\|ATI" >nul 2>&1
if !errorLevel! equ 0 (
    set GPU_BRAND=AMD
    set GPU_URL=https://www.amd.com/es/support/download/drivers.html
)
echo !GPU! | findstr /i "Intel" >nul 2>&1
if !errorLevel! equ 0 (
    set GPU_BRAND=Intel
    set GPU_URL=https://www.intel.com/content/www/us/en/download-center/home.html
)

:: ─────────────────────────────────────────────────────────────
:: DETECTAR MARCA CPU PARA CHIPSET
:: ─────────────────────────────────────────────────────────────
set CPU_URL=https://www.google.com/search?q=drivers+chipset+oficiales
set CPU_BRAND=Desconocida

echo !CPU! | findstr /i "Intel" >nul 2>&1
if !errorLevel! equ 0 (
    set CPU_BRAND=Intel
    set CPU_URL=https://www.intel.com/content/www/us/en/download-center/home.html
)
echo !CPU! | findstr /i "AMD Ryzen\|AMD Athlon\|AMD FX" >nul 2>&1
if !errorLevel! equ 0 (
    set CPU_BRAND=AMD
    set CPU_URL=https://www.amd.com/es/support/download/drivers.html
)

:: ─────────────────────────────────────────────────────────────
:: DETECTAR MARCA PLACA MADRE PARA URL OFICIAL
:: ─────────────────────────────────────────────────────────────
set MB_URL=https://www.google.com/search?q=!BOARD_MFG!+!BOARD_MODEL!+drivers+oficiales
set MB_BRAND=Desconocida

echo !BOARD_MFG! | findstr /i "ASUSTeK\|ASUS" >nul 2>&1
if !errorLevel! equ 0 (
    set MB_BRAND=ASUS
    set MB_URL=https://www.asus.com/support/
)
echo !BOARD_MFG! | findstr /i "MSI\|Micro-Star" >nul 2>&1
if !errorLevel! equ 0 (
    set MB_BRAND=MSI
    set MB_URL=https://es.msi.com/support/
)
echo !BOARD_MFG! | findstr /i "Gigabyte" >nul 2>&1
if !errorLevel! equ 0 (
    set MB_BRAND=Gigabyte
    set MB_URL=https://www.gigabyte.com/support
)
echo !BOARD_MFG! | findstr /i "ASRock" >nul 2>&1
if !errorLevel! equ 0 (
    set MB_BRAND=ASRock
    set MB_URL=https://www.asrock.com/support/index.asp
)
echo !BOARD_MFG! | findstr /i "Biostar" >nul 2>&1
if !errorLevel! equ 0 (
    set MB_BRAND=Biostar
    set MB_URL=https://www.biostar.com.tw/app/en/support/index.php
)

:: ─────────────────────────────────────────────────────────────
:: URL OFICIAL DEL FABRICANTE DEL EQUIPO (laptops/PCs de marca)
:: ─────────────────────────────────────────────────────────────
set OEM_URL=
set OEM_BRAND=

echo !MB_MFG! | findstr /i "Dell" >nul 2>&1
if !errorLevel! equ 0 (
    set OEM_BRAND=Dell
    set OEM_URL=https://www.dell.com/support/home/es-es
)
echo !MB_MFG! | findstr /i "HP\|Hewlett" >nul 2>&1
if !errorLevel! equ 0 (
    set OEM_BRAND=HP
    set OEM_URL=https://support.hp.com/us-en/drivers
)
echo !MB_MFG! | findstr /i "Lenovo" >nul 2>&1
if !errorLevel! equ 0 (
    set OEM_BRAND=Lenovo
    set OEM_URL=https://support.lenovo.com/us/en/
)
echo !MB_MFG! | findstr /i "Acer" >nul 2>&1
if !errorLevel! equ 0 (
    set OEM_BRAND=Acer
    set OEM_URL=https://www.acer.com/us-en/support
)
echo !MB_MFG! | findstr /i "ASUS\|ASUSTeK" >nul 2>&1
if !errorLevel! equ 0 (
    set OEM_BRAND=ASUS
    set OEM_URL=https://www.asus.com/support/
)
echo !MB_MFG! | findstr /i "Toshiba\|Dynabook" >nul 2>&1
if !errorLevel! equ 0 (
    set OEM_BRAND=Toshiba/Dynabook
    set OEM_URL=https://support.dynabook.com/support/
)
echo !MB_MFG! | findstr /i "Samsung" >nul 2>&1
if !errorLevel! equ 0 (
    set OEM_BRAND=Samsung
    set OEM_URL=https://www.samsung.com/global/galaxy/apps/samsung-update/
)
echo !MB_MFG! | findstr /i "Microsoft" >nul 2>&1
if !errorLevel! equ 0 (
    set OEM_BRAND=Microsoft Surface
    set OEM_URL=https://support.microsoft.com/es-es/surface/download-drivers-and-firmware-for-surface-09bb2e09-2a4b-cb69-0951-078a7739e120
)

:: ─────────────────────────────────────────────────────────────
:: MOSTRAR RESUMEN EN CONSOLA
:: ─────────────────────────────────────────────────────────────
echo  ============================================================
echo   HARDWARE DETECTADO EN TU SISTEMA
echo  ============================================================
echo.
echo   Sistema Operativo : !OS_NAME!
echo   Version           : !OS_VER! ^(!ARCH!^)
echo   Procesador ^(CPU^)  : !CPU!
echo   Tarjeta Grafica   : !GPU!
echo   Placa Madre       : !BOARD_MFG! !BOARD_MODEL!
echo   Fabricante Equipo : !MB_MFG! !MB_MODEL!
echo   Red / WiFi        : !NET!
echo   Audio             : !AUDIO!
echo.
echo  ============================================================
echo   FUENTES OFICIALES DETECTADAS
echo  ============================================================
echo.
echo   GPU  ^(!GPU_BRAND!^) : !GPU_URL!
echo   CPU/Chipset ^(!CPU_BRAND!^) : !CPU_URL!
echo   Placa Madre ^(!MB_BRAND!^) : !MB_URL!
if not "!OEM_URL!"=="" (
echo   Soporte OEM ^(!OEM_BRAND!^) : !OEM_URL!
)
echo   Windows Update    : https://support.microsoft.com/windowsupdate
echo.

:: ─────────────────────────────────────────────────────────────
:: GENERAR REPORTE HTML CON LINKS CLICKEABLES
:: ─────────────────────────────────────────────────────────────
echo [*] Generando reporte HTML con links oficiales...

(
echo ^<!DOCTYPE html^>
echo ^<html lang="es"^>
echo ^<head^>
echo ^<meta charset="UTF-8"^>
echo ^<title^>Reporte de Drivers - !MB_MFG! !MB_MODEL!^</title^>
echo ^<style^>
echo   body { font-family: Segoe UI, sans-serif; background: #0d1117; color: #e6edf3; margin: 0; padding: 30px; }
echo   h1 { color: #58a6ff; border-bottom: 2px solid #30363d; padding-bottom: 10px; }
echo   h2 { color: #79c0ff; margin-top: 30px; }
echo   .card { background: #161b22; border: 1px solid #30363d; border-radius: 10px; padding: 20px; margin: 15px 0; }
echo   .row { display: flex; justify-content: space-between; padding: 8px 0; border-bottom: 1px solid #21262d; }
echo   .label { color: #8b949e; font-size: 0.9em; }
echo   .value { color: #f0f6fc; font-weight: 500; }
echo   .btn { display: inline-block; background: #238636; color: white; padding: 10px 20px; border-radius: 6px; text-decoration: none; margin: 5px; font-weight: bold; }
echo   .btn:hover { background: #2ea043; }
echo   .btn.blue { background: #1f6feb; } .btn.blue:hover { background: #388bfd; }
echo   .btn.orange { background: #b45309; } .btn.orange:hover { background: #d97706; }
echo   .btn.red { background: #b91c1c; } .btn.red:hover { background: #dc2626; }
echo   .btn.purple { background: #6d28d9; } .btn.purple:hover { background: #7c3aed; }
echo   .tag { display:inline-block; background:#21262d; border:1px solid #30363d; padding:2px 8px; border-radius:4px; font-size:0.8em; margin-left:8px; }
echo   .warn { color: #f0883e; font-size: 0.85em; margin-top: 10px; }
echo ^</style^>
echo ^</head^>
echo ^<body^>
echo ^<h1^>&#x1F4BB; Reporte de Drivers del Sistema^</h1^>
echo ^<p style="color:#8b949e"^>Generado el: ^<script^>document.write(new Date().toLocaleString('es-ES'))^</script^>^</p^>
echo.
echo ^<div class="card"^>
echo ^<h2^>&#x1F527; Hardware Detectado^</h2^>
echo ^<div class="row"^>^<span class="label"^>Sistema Operativo^</span^>^<span class="value"^>!OS_NAME! ^(!ARCH!^)^</span^>^</div^>
echo ^<div class="row"^>^<span class="label"^>Version Windows^</span^>^<span class="value"^>!OS_VER!^</span^>^</div^>
echo ^<div class="row"^>^<span class="label"^>Procesador (CPU)^</span^>^<span class="value"^>!CPU!^</span^>^</div^>
echo ^<div class="row"^>^<span class="label"^>Tarjeta Grafica (GPU)^</span^>^<span class="value"^>!GPU! ^<span class="tag"^>!GPU_BRAND!^</span^>^</span^>^</div^>
echo ^<div class="row"^>^<span class="label"^>Placa Madre^</span^>^<span class="value"^>!BOARD_MFG! !BOARD_MODEL!^</span^>^</div^>
echo ^<div class="row"^>^<span class="label"^>Fabricante del Equipo^</span^>^<span class="value"^>!MB_MFG! !MB_MODEL!^</span^>^</div^>
echo ^<div class="row"^>^<span class="label"^>Red / WiFi^</span^>^<span class="value"^>!NET!^</span^>^</div^>
echo ^<div class="row"^>^<span class="label"^>Audio^</span^>^<span class="value"^>!AUDIO!^</span^>^</div^>
echo ^</div^>
echo.
echo ^<div class="card"^>
echo ^<h2^>&#x1F517; Paginas Oficiales de Drivers^</h2^>
echo ^<p style="color:#8b949e"^>Haz clic en cada boton para ir directamente a la seccion de drivers del fabricante oficial:^</p^>
echo.
if "!GPU_BRAND!"=="NVIDIA" (
echo ^<a href="https://www.nvidia.com/es-la/drivers/" class="btn" target="_blank"^>&#x1F5A5; NVIDIA - Drivers GPU^</a^>
)
if "!GPU_BRAND!"=="AMD" (
echo ^<a href="https://www.amd.com/es/support/download/drivers.html" class="btn orange" target="_blank"^>&#x1F5A5; AMD - Drivers GPU/CPU^</a^>
)
if "!GPU_BRAND!"=="Intel" (
echo ^<a href="https://www.intel.com/content/www/us/en/download-center/home.html" class="btn blue" target="_blank"^>&#x1F5A5; Intel - Driver ^& Support Assistant^</a^>
)
if "!CPU_BRAND!"=="Intel" (
echo ^<a href="https://www.intel.com/content/www/us/en/download-center/home.html" class="btn blue" target="_blank"^>&#x26A1; Intel - Chipset/CPU Drivers^</a^>
)
if "!MB_BRAND!"=="ASUS" (
echo ^<a href="https://www.asus.com/support/" class="btn red" target="_blank"^>&#x1F527; ASUS - Soporte Placa Madre^</a^>
)
if "!MB_BRAND!"=="MSI" (
echo ^<a href="https://es.msi.com/support/" class="btn red" target="_blank"^>&#x1F527; MSI - Soporte Placa Madre^</a^>
)
if "!MB_BRAND!"=="Gigabyte" (
echo ^<a href="https://www.gigabyte.com/support" class="btn red" target="_blank"^>&#x1F527; Gigabyte - Soporte Placa Madre^</a^>
)
if "!MB_BRAND!"=="ASRock" (
echo ^<a href="https://www.asrock.com/support/index.asp" class="btn red" target="_blank"^>&#x1F527; ASRock - Soporte Placa Madre^</a^>
)
if not "!OEM_URL!"=="" (
echo ^<a href="!OEM_URL!" class="btn purple" target="_blank"^>&#x1F4BB; !OEM_BRAND! - Soporte del Equipo^</a^>
)
echo ^<a href="https://support.microsoft.com/es-es/windows/actualizar-controladores-manualmente-en-windows-ec62f46c-ff14-c91d-eead-d7126dc1f7b6" class="btn" target="_blank" style="background:#0078d4"^>&#x1FA9F; Windows Update - Drivers^</a^>
echo ^<a href="https://www.realtek.com/en/downloads" class="btn" target="_blank" style="background:#444"^>&#x1F50A; Realtek - Audio/Red^</a^>
echo ^</div^>
echo.
echo ^<div class="card"^>
echo ^<h2^>&#x26A0; Instrucciones de Uso^</h2^>
echo ^<ol style="color:#e6edf3; line-height:2"^>
echo ^<li^>Haz clic en el boton correspondiente a tu fabricante de GPU, CPU o placa madre.^</li^>
echo ^<li^>En la pagina oficial busca tu modelo exacto (aparece arriba en este reporte).^</li^>
echo ^<li^>Descarga el driver mas reciente compatible con tu version de Windows: ^<strong^>!OS_NAME!^</strong^>^</li^>
echo ^<li^>Ejecuta el instalador descargado y sigue los pasos.^</li^>
echo ^<li^>Reinicia el equipo al finalizar.^</li^>
echo ^</ol^>
echo ^<p class="warn"^>&#x26A0; Siempre descarga drivers SOLO desde las paginas oficiales listadas aqui. Evita sitios de terceros.^</p^>
echo ^</div^>
echo ^</body^>
echo ^</html^>
) > "%HTML_FILE%"

echo [OK] Reporte HTML generado.
echo.

:: ─────────────────────────────────────────────────────────────
:: MENU DE OPCIONES
:: ─────────────────────────────────────────────────────────────
echo  ============================================================
echo   QUE DESEAS HACER?
echo  ============================================================
echo.
echo   [1] Actualizar drivers via Windows Update (automatico)
echo   [2] Abrir paginas OFICIALES en el navegador + reporte HTML
echo   [3] Actualizar drivers via Windows Update Y abrir paginas oficiales
echo   [4] Listar todos los drivers instalados actualmente
echo   [5] Buscar drivers con problemas (con signo de exclamacion)
echo   [6] Salir
echo.
set /p opcion="  Elige una opcion (1-6): "

if "%opcion%"=="1" goto UpdateWindows
if "%opcion%"=="2" goto AbrirPaginas
if "%opcion%"=="3" goto Todo
if "%opcion%"=="4" goto ListarDrivers
if "%opcion%"=="5" goto DriversFallidos
if "%opcion%"=="6" goto Salir
echo Opcion no valida.
pause
goto Salir

:: ─────────────────────────────────────────────────────────────
:UpdateWindows
echo.
echo  ============================================================
echo   ACTUALIZANDO DRIVERS VIA WINDOWS UPDATE...
echo  ============================================================
echo.
echo [*] Iniciando busqueda de actualizaciones de drivers...
echo     (Esto puede tardar varios minutos)
echo.

:: Usar PowerShell para Windows Update drivers
PowerShell -Command "& {
    Write-Host '[*] Instalando modulo PSWindowsUpdate si no existe...' -ForegroundColor Yellow
    if (-not (Get-Module -ListAvailable -Name PSWindowsUpdate)) {
        Install-PackageProvider -Name NuGet -Force -Scope CurrentUser | Out-Null
        Install-Module PSWindowsUpdate -Force -Scope CurrentUser -SkipPublisherCheck | Out-Null
        Write-Host '[OK] Modulo instalado.' -ForegroundColor Green
    } else {
        Write-Host '[OK] Modulo ya disponible.' -ForegroundColor Green
    }
    Import-Module PSWindowsUpdate -ErrorAction SilentlyContinue
    Write-Host '[*] Buscando actualizaciones de drivers...' -ForegroundColor Yellow
    try {
        $updates = Get-WindowsUpdate -Category 'Drivers' -ErrorAction Stop
        if ($updates.Count -eq 0) {
            Write-Host '[OK] No hay actualizaciones de drivers pendientes. Todo al dia.' -ForegroundColor Green
        } else {
            Write-Host \"[!] Se encontraron $($updates.Count) actualizacion(es) de drivers:\" -ForegroundColor Cyan
            $updates | Select-Object Title, Size | Format-Table -AutoSize
            Write-Host '[*] Instalando actualizaciones...' -ForegroundColor Yellow
            Install-WindowsUpdate -Category 'Drivers' -AcceptAll -AutoReboot:$false | Out-Null
            Write-Host '[OK] Drivers actualizados correctamente.' -ForegroundColor Green
        }
    } catch {
        Write-Host '[!] Usando metodo alternativo con usoclient...' -ForegroundColor Yellow
    }
}"

:: Forzar Windows Update como respaldo
echo.
echo [*] Forzando busqueda adicional con Windows Update...
PowerShell -Command "Start-Process ms-settings:windowsupdate-action" >nul 2>&1
usoclient StartScan >nul 2>&1
usoclient StartDownload >nul 2>&1
usoclient StartInstall >nul 2>&1

echo.
echo [OK] Proceso de actualizacion de drivers completado.
echo      Abre Windows Update para ver el estado final.
echo.
if "%opcion%"=="1" goto FinUpdate
goto AbrirPaginas

:FinUpdate
goto Reiniciar

:: ─────────────────────────────────────────────────────────────
:AbrirPaginas
echo.
echo  ============================================================
echo   ABRIENDO REPORTE Y PAGINAS OFICIALES...
echo  ============================================================
echo.
echo [*] Abriendo reporte HTML con links oficiales...
start "" "%HTML_FILE%"
timeout /t 2 >nul

echo [*] Abriendo paginas oficiales de drivers en el navegador...
echo.

if not "!GPU_URL!"=="" (
    echo     Abriendo driver GPU ^(!GPU_BRAND!^)...
    start "" "!GPU_URL!"
    timeout /t 2 >nul
)

if not "!OEM_URL!"=="" (
    echo     Abriendo soporte OEM ^(!OEM_BRAND!^)...
    start "" "!OEM_URL!"
    timeout /t 2 >nul
) else (
    if not "!MB_URL!"=="" (
        echo     Abriendo soporte placa madre ^(!MB_BRAND!^)...
        start "" "!MB_URL!"
        timeout /t 2 >nul
    )
)

echo     Abriendo Windows Update para drivers adicionales...
start "" "ms-settings:windowsupdate"
timeout /t 1 >nul

echo.
echo [OK] Paginas abiertas en tu navegador.
echo      El reporte HTML tambien se abrio con todos los detalles.
echo.
goto Reiniciar

:: ─────────────────────────────────────────────────────────────
:Todo
set opcion=3
goto UpdateWindows

:: ─────────────────────────────────────────────────────────────
:ListarDrivers
echo.
echo  ============================================================
echo   DRIVERS INSTALADOS ACTUALMENTE EN EL SISTEMA
echo  ============================================================
echo.
PowerShell -Command "Get-WmiObject Win32_PnPSignedDriver | Where-Object {$_.DeviceName -ne $null} | Select-Object DeviceName, DriverVersion, DriverDate, Manufacturer | Sort-Object DeviceName | Format-Table -AutoSize -Wrap" 2>nul
echo.
set /p volver="  Presiona ENTER para volver al menu..."
goto Salir

:: ─────────────────────────────────────────────────────────────
:DriversFallidos
echo.
echo  ============================================================
echo   DISPOSITIVOS CON PROBLEMAS DE DRIVER (! amarillo)
echo  ============================================================
echo.
PowerShell -Command "Get-WmiObject Win32_PnPEntity | Where-Object {$_.ConfigManagerErrorCode -ne 0} | Select-Object Name, ConfigManagerErrorCode, Description | Format-Table -AutoSize -Wrap" 2>nul
echo.
echo  Si ves dispositivos en esta lista, ve a las paginas oficiales
echo  usando la opcion [2] para descargar los drivers correctos.
echo.
set /p volver="  Presiona ENTER para continuar..."
goto Salir

:: ─────────────────────────────────────────────────────────────
:Reiniciar
echo  ============================================================
echo.
echo   Algunos drivers requieren reiniciar para activarse.
echo.
set /p reiniciar="  Deseas reiniciar el equipo ahora? (S/N): "
if /i "%reiniciar%"=="S" (
    echo.
    echo  Reiniciando en 15 segundos... Guarda tu trabajo.
    shutdown /r /t 15 /c "Reinicio tras actualizacion de drivers"
) else (
    echo.
    echo  Recuerda reiniciar mas tarde para que los drivers surtan efecto.
    echo.
    pause
)
exit /b 0

:: ─────────────────────────────────────────────────────────────
:Salir
echo.
echo  Hasta luego.
pause
exit /b 0
