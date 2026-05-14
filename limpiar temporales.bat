@echo off
setlocal
echo Limpiando Archivos Temporales...
:: 1. Carpeta temporal del sistema (C:\Windows\Temp)
if exist "%windir%\Temp" (
    del /f /s /q "%windir%\Temp\." >NUL 2>&1
    for /d %%D in ("%windir%\Temp\*") do rd /s /q "%%D" >NUL 2>&1
)
:: 2. Carpeta temporal del usuario (%TEMP%)
if exist "%TEMP%" (
    del /f /s /q "%TEMP%\." >NUL 2>&1
    for /d %%D in ("%TEMP%\*") do rd /s /q "%%D" >NUL 2>&1
)
:: 3. Vaciar papelera de reciclaje de forma segura
powershell -NoProfile -Command "Clear-RecycleBin -Force -ErrorAction SilentlyContinue" >NUL 2>&1
echo Limpieza completada con exito
echo  =============================================
echo.
echo  Presiona cualquier tecla para cerrar...
pause >nul
endlocal