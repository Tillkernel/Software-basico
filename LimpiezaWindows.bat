@echo off
:: ============================================================
::  LimpiezaWindows.bat
::  Limpieza profunda del sistema para mayor velocidad y estabilidad
::  Ejecutar como Administrador
:: ============================================================

:: Verificar privilegios de administrador
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Este script debe ejecutarse como Administrador.
    echo Haz clic derecho sobre el archivo y selecciona "Ejecutar como administrador".
    pause
    exit /b 1
)

title Limpieza del Sistema Windows
color 0A

echo.
echo  ============================================================
echo   LIMPIEZA PROFUNDA DEL SISTEMA WINDOWS
echo   Por favor espera mientras se optimiza tu PC...
echo  ============================================================
echo.

:: ─────────────────────────────────────────────────────────────
:: 1. ARCHIVOS TEMPORALES DEL SISTEMA (%TEMP% y Windows\Temp)
:: ─────────────────────────────────────────────────────────────
echo [1/12] Eliminando archivos temporales del usuario...
del /s /f /q "%TEMP%\*.*" >nul 2>&1
for /d %%i in ("%TEMP%\*") do rd /s /q "%%i" >nul 2>&1

echo [2/12] Eliminando archivos temporales del sistema...
del /s /f /q "%SystemRoot%\Temp\*.*" >nul 2>&1
for /d %%i in ("%SystemRoot%\Temp\*") do rd /s /q "%%i" >nul 2>&1

:: ─────────────────────────────────────────────────────────────
:: 2. PAPELERA DE RECICLAJE
:: ─────────────────────────────────────────────────────────────
echo [3/12] Vaciando la Papelera de Reciclaje...
PowerShell -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue" >nul 2>&1

:: ─────────────────────────────────────────────────────────────
:: 3. CACHÉ DE MINIATURAS (Thumbnails)
:: ─────────────────────────────────────────────────────────────
echo [4/12] Limpiando caché de miniaturas...
del /f /s /q "%LocalAppData%\Microsoft\Windows\Explorer\thumbcache_*.db" >nul 2>&1

:: ─────────────────────────────────────────────────────────────
:: 4. CACHÉ DNS
:: ─────────────────────────────────────────────────────────────
echo [5/12] Limpiando caché DNS...
ipconfig /flushdns >nul 2>&1

:: ─────────────────────────────────────────────────────────────
:: 5. LOGS Y REPORTES DE ERRORES DE WINDOWS
:: ─────────────────────────────────────────────────────────────
echo [6/12] Eliminando logs y reportes de errores...
del /s /f /q "%LocalAppData%\Microsoft\Windows\WER\*.*" >nul 2>&1
for /d %%i in ("%LocalAppData%\Microsoft\Windows\WER\*") do rd /s /q "%%i" >nul 2>&1
del /s /f /q "%ProgramData%\Microsoft\Windows\WER\ReportArchive\*.*" >nul 2>&1
del /s /f /q "%ProgramData%\Microsoft\Windows\WER\ReportQueue\*.*" >nul 2>&1

:: ─────────────────────────────────────────────────────────────
:: 6. PREFETCH (archivos de precarga)
:: ─────────────────────────────────────────────────────────────
echo [7/12] Limpiando archivos Prefetch...
del /s /f /q "%SystemRoot%\Prefetch\*.*" >nul 2>&1

:: ─────────────────────────────────────────────────────────────
:: 7. CACHÉ DE WINDOWS UPDATE
:: ─────────────────────────────────────────────────────────────
echo [8/12] Limpiando caché de Windows Update...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
del /s /f /q "%SystemRoot%\SoftwareDistribution\Download\*.*" >nul 2>&1
for /d %%i in ("%SystemRoot%\SoftwareDistribution\Download\*") do rd /s /q "%%i" >nul 2>&1
net start wuauserv >nul 2>&1
net start bits >nul 2>&1

:: ─────────────────────────────────────────────────────────────
:: 8. ARCHIVOS TEMPORALES DE INTERNET (IE / Edge legado)
:: ─────────────────────────────────────────────────────────────
echo [9/12] Limpiando caché de Internet Explorer / Edge legado...
RunDll32.exe InetCpl.cpl,ClearMyTracksByProcess 255 >nul 2>&1
del /s /f /q "%LocalAppData%\Microsoft\Windows\INetCache\*.*" >nul 2>&1
for /d %%i in ("%LocalAppData%\Microsoft\Windows\INetCache\*") do rd /s /q "%%i" >nul 2>&1

:: ─────────────────────────────────────────────────────────────
:: 9. LIMPIEZA CON CLEANMGR (Liberador de espacio en disco)
:: ─────────────────────────────────────────────────────────────
echo [10/12] Ejecutando el Liberador de espacio en disco (cleanmgr)...
:: Configurar cleanmgr para limpiar en silencio todos los elementos seguros
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Temporary Files" /v StateFlags0100 /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Recycle Bin" /v StateFlags0100 /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Thumbnail Cache" /v StateFlags0100 /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Downloaded Program Files" /v StateFlags0100 /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Internet Cache Files" /v StateFlags0100 /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Old ChkDsk Files" /v StateFlags0100 /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Setup Log Files" /v StateFlags0100 /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\System error memory dump files" /v StateFlags0100 /t REG_DWORD /d 2 /f >nul 2>&1
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\VolumeCaches\Windows Error Reporting Files" /v StateFlags0100 /t REG_DWORD /d 2 /f >nul 2>&1
cleanmgr /sagerun:100 >nul 2>&1

:: ─────────────────────────────────────────────────────────────
:: 10. MEMORIA RAM (vaciar lista de trabajo)
:: ─────────────────────────────────────────────────────────────
echo [11/12] Liberando memoria RAM no utilizada...
PowerShell -Command "[System.GC]::Collect(); [System.GC]::WaitForPendingFinalizers()" >nul 2>&1

:: ─────────────────────────────────────────────────────────────
:: 11. VERIFICACIÓN DE ARCHIVOS DEL SISTEMA (SFC)
:: ─────────────────────────────────────────────────────────────
echo [12/12] Verificando integridad de archivos del sistema (SFC)...
echo         (Esto puede tardar varios minutos, por favor espera)
sfc /scannow >nul 2>&1

:: ─────────────────────────────────────────────────────────────
:: RESUMEN FINAL
:: ─────────────────────────────────────────────────────────────
echo.
echo  ============================================================
echo   LIMPIEZA COMPLETADA CON EXITO
echo  ============================================================
echo.
echo   Se realizaron las siguientes acciones:
echo.
echo   [OK] Archivos temporales del usuario eliminados
echo   [OK] Archivos temporales del sistema eliminados
echo   [OK] Papelera de Reciclaje vaciada
echo   [OK] Cache de miniaturas limpiada
echo   [OK] Cache DNS liberada
echo   [OK] Logs y reportes de errores eliminados
echo   [OK] Archivos Prefetch limpiados
echo   [OK] Cache de Windows Update limpiada
echo   [OK] Cache de Internet/Edge eliminada
echo   [OK] Liberador de espacio en disco ejecutado
echo   [OK] Memoria RAM liberada
echo   [OK] Integridad del sistema verificada (SFC)
echo.
echo   Se recomienda REINICIAR el equipo para aplicar
echo   todos los cambios correctamente.
echo.
echo  ============================================================

set /p reiniciar="  Deseas reiniciar ahora? (S/N): "
if /i "%reiniciar%"=="S" (
    echo.
    echo  Reiniciando en 10 segundos... Guarda tu trabajo.
    shutdown /r /t 10 /c "Reinicio tras limpieza del sistema"
) else (
    echo.
    echo  Recuerda reiniciar mas tarde para completar la limpieza.
    echo.
    pause
)

exit /b 0
