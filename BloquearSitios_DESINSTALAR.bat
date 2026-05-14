@echo off
:: =============================================
:: DESINSTALADOR DE BLOQUEOS - Archivo HOSTS
:: Ejecutar como Administrador
:: =============================================

net session >nul 2>&1
if %errorLevel% NEQ 0 (
    echo.
    echo  [ERROR] Este script necesita permisos de Administrador.
    echo  Haz clic derecho y selecciona "Ejecutar como administrador"
    echo.
    pause
    exit /b 1
)

set HOSTS=%SystemRoot%\System32\drivers\etc\hosts
set MARKER=# BLOQUEO-SITIOS-INSTALADO

findstr /c:"%MARKER%" "%HOSTS%" >nul 2>&1
if %errorLevel% NEQ 0 (
    echo.
    echo  [AVISO] No se encontro ningun bloqueo instalado.
    echo.
    pause
    exit /b 0
)

echo.
echo  Eliminando bloqueos del archivo hosts...

:: Crear archivo temporal sin las lineas del bloqueo
set TEMP_FILE=%TEMP%\hosts_temp_%RANDOM%.txt

:: Copiar solo las lineas antes del marcador
set "writing=1"
for /f "usebackq delims=" %%L in ("%HOSTS%") do (
    if "%%L"=="%MARKER%" set "writing=0"
    if "!writing!"=="1" echo(%%L>> "%TEMP_FILE%"
)

:: Activar delayed expansion para la variable writing
setlocal enabledelayedexpansion
set "writing=1"
del "%TEMP_FILE%" >nul 2>&1

for /f "usebackq delims=" %%L in ("%HOSTS%") do (
    if "%%L"=="%MARKER%" set "writing=0"
    if "!writing!"=="1" (
        echo(%%L>> "%TEMP_FILE%"
    )
)

:: Reemplazar el archivo hosts
copy /y "%TEMP_FILE%" "%HOSTS%" >nul
del "%TEMP_FILE%" >nul 2>&1

ipconfig /flushdns >nul 2>&1

echo  [OK] Bloqueos eliminados correctamente
echo  [OK] Cache DNS limpiado
echo.
echo  =============================================
echo   BLOQUEO DESINSTALADO EXITOSAMENTE
echo  =============================================
echo.
pause
exit /b 0
