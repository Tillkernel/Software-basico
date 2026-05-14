@echo off
setlocal EnableDelayedExpansion
:: ============================================================
::  ActualizarProgramas.bat  v2.0
::  Selector visual con checkboxes para elegir que actualizar
::  Powered by Windows Package Manager (winget)
::  Ejecutar como Administrador
:: ============================================================

net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Este script debe ejecutarse como Administrador.
    echo Clic derecho ^> "Ejecutar como administrador"
    pause
    exit /b 1
)

title Actualizador de Programas v2.0
color 0B

echo.
echo  ============================================================
echo   ACTUALIZADOR DE PROGRAMAS - Selector Visual
echo   Powered by Windows Package Manager (winget)
echo  ============================================================
echo.

:: ── Verificar winget ─────────────────────────────────────────
echo [*] Verificando winget...
winget --version >nul 2>&1
if %errorLevel% neq 0 (
    echo.
    echo [ERROR] winget no esta disponible.
    echo  Abre Microsoft Store ^> busca "Instalador de aplicaciones"
    echo  o descargalo en: https://aka.ms/getwinget
    echo.
    pause
    exit /b 1
)
for /f "tokens=*" %%v in ('winget --version 2^>^&1') do set WINGET_VER=%%v
echo [OK] winget %WINGET_VER% detectado.
echo.

:: ── Actualizar fuentes ───────────────────────────────────────
echo [*] Actualizando fuentes de paquetes...
winget source update >nul 2>&1
echo [OK] Fuentes listas.
echo.

:: ── Obtener lista de actualizaciones disponibles ─────────────
echo [*] Buscando actualizaciones disponibles, por favor espera...
echo.

set TEMP_LIST=%TEMP%\winget_upgrades.txt
set TEMP_SELECTED=%TEMP%\winget_selected.txt

if exist "%TEMP_SELECTED%" del "%TEMP_SELECTED%"

winget upgrade --accept-source-agreements > "%TEMP_LIST%" 2>nul

:: Verificar si hay actualizaciones
findstr /v /r "^-\|^Name\|actualizacion\|upgrade\|^$" "%TEMP_LIST%" >nul 2>&1
if %errorLevel% neq 0 (
    echo  ============================================================
    echo   Todo esta al dia. No hay actualizaciones disponibles.
    echo  ============================================================
    echo.
    pause
    exit /b 0
)

echo [OK] Lista obtenida. Abriendo selector visual...
echo.

:: ── Lanzar GUI con checkboxes en PowerShell ──────────────────
PowerShell -NoProfile -ExecutionPolicy Bypass -Command ^
"
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Colores del tema oscuro
$bg1    = [System.Drawing.Color]::FromArgb(13, 17, 23)
$bg2    = [System.Drawing.Color]::FromArgb(22, 27, 34)
$bg3    = [System.Drawing.Color]::FromArgb(33, 38, 45)
$fg     = [System.Drawing.Color]::FromArgb(230, 237, 243)
$fgDim  = [System.Drawing.Color]::FromArgb(139, 148, 158)
$blue   = [System.Drawing.Color]::FromArgb(88, 166, 255)
$green  = [System.Drawing.Color]::FromArgb(63, 185, 80)
$red    = [System.Drawing.Color]::FromArgb(185, 28, 28)

# Parsear lista de winget
$rawLines = Get-Content '$env:TEMP\winget_upgrades.txt' -ErrorAction SilentlyContinue
$packages = @()
$started  = $false

foreach ($line in $rawLines) {
    if ($line -match '^-{3,}') { $started = $true; continue }
    if (-not $started) { continue }
    $t = $line.Trim()
    if ($t -eq '' -or $t -match '^\d+') { continue }
    $parts = $t -split '\s{2,}'
    if ($parts.Count -ge 2) {
        $n = $parts[0].Trim(); $i = $parts[1].Trim()
        $v = if ($parts.Count -ge 3) { $parts[2].Trim() } else { '?' }
        $u = if ($parts.Count -ge 4) { $parts[3].Trim() } else { '?' }
        if ($n -ne '' -and $i -ne '' -and $i -ne 'Id' -and $n -ne 'Name') {
            $packages += [PSCustomObject]@{ Name=$n; Id=$i; Version=$v; NewVersion=$u }
        }
    }
}

if ($packages.Count -eq 0) {
    [System.Windows.Forms.MessageBox]::Show('No se encontraron actualizaciones o no se pudo leer la lista.', 'Sin resultados', 'OK', 'Information')
    exit
}

# ── FORMULARIO ────────────────────────────────────────────────
$form = New-Object System.Windows.Forms.Form
$form.Text            = '  Actualizador de Programas  —  Selecciona que deseas actualizar'
$form.Size            = New-Object System.Drawing.Size(880, 640)
$form.StartPosition   = 'CenterScreen'
$form.BackColor       = $bg1
$form.ForeColor       = $fg
$form.Font            = New-Object System.Drawing.Font('Segoe UI', 9)
$form.FormBorderStyle = 'FixedSingle'
$form.MaximizeBox     = $false
$form.Icon            = [System.Drawing.SystemIcons]::Application

# Banner superior
$banner = New-Object System.Windows.Forms.Panel
$banner.Dock      = 'Top'
$banner.Height    = 56
$banner.BackColor = $bg2
$form.Controls.Add($banner)

$lblTitle = New-Object System.Windows.Forms.Label
$lblTitle.Text      = '  Selecciona los programas que deseas actualizar'
$lblTitle.Dock      = 'Top'
$lblTitle.Height    = 34
$lblTitle.Font      = New-Object System.Drawing.Font('Segoe UI', 12, [System.Drawing.FontStyle]::Bold)
$lblTitle.ForeColor = $blue
$lblTitle.TextAlign = 'MiddleLeft'
$banner.Controls.Add($lblTitle)

$lblSub = New-Object System.Windows.Forms.Label
$lblSub.Text      = "  $($packages.Count) actualizaciones encontradas   |   Marca o desmarca los programas segun tu preferencia"
$lblSub.Dock      = 'Bottom'
$lblSub.Height    = 22
$lblSub.ForeColor = $fgDim
$lblSub.TextAlign = 'MiddleLeft'
$banner.Controls.Add($lblSub)

# Cabecera de columnas
$lblHeader = New-Object System.Windows.Forms.Panel
$lblHeader.Location  = New-Object System.Drawing.Point(10, 62)
$lblHeader.Size      = New-Object System.Drawing.Size(850, 24)
$lblHeader.BackColor = $bg3
$form.Controls.Add($lblHeader)

foreach ($col in @(
    @{T='  Programa';          X=0;   W=285},
    @{T='Version actual';      X=290; W=140},
    @{T='Nueva version';       X=435; W=140},
    @{T='ID del paquete';      X=580; W=265}
)) {
    $lh = New-Object System.Windows.Forms.Label
    $lh.Text      = $col.T
    $lh.Location  = New-Object System.Drawing.Point($col.X, 3)
    $lh.Size      = New-Object System.Drawing.Size($col.W, 18)
    $lh.ForeColor = $fgDim
    $lh.Font      = New-Object System.Drawing.Font('Segoe UI', 8, [System.Drawing.FontStyle]::Bold)
    $lblHeader.Controls.Add($lh)
}

# Panel scrollable
$panel = New-Object System.Windows.Forms.Panel
$panel.Location    = New-Object System.Drawing.Point(10, 86)
$panel.Size        = New-Object System.Drawing.Size(850, 430)
$panel.BackColor   = $bg1
$panel.AutoScroll  = $true
$panel.BorderStyle = 'FixedSingle'
$form.Controls.Add($panel)

$checkboxes = @()
$yPos = 2

foreach ($pkg in $packages) {
    $rowBg = if ($yPos % 60 -lt 30) { $bg1 } else { [System.Drawing.Color]::FromArgb(18, 22, 30) }

    $row = New-Object System.Windows.Forms.Panel
    $row.Location  = New-Object System.Drawing.Point(0, $yPos)
    $row.Size      = New-Object System.Drawing.Size(845, 29)
    $row.BackColor = $rowBg
    $panel.Controls.Add($row)

    # Checkbox con nombre del programa
    $cb = New-Object System.Windows.Forms.CheckBox
    $cb.Text      = $pkg.Name
    $cb.Location  = New-Object System.Drawing.Point(6, 5)
    $cb.Size      = New-Object System.Drawing.Size(278, 20)
    $cb.Checked   = $true
    $cb.BackColor = $rowBg
    $cb.ForeColor = $fg
    $cb.Tag       = $pkg.Id
    $cb.Cursor    = 'Hand'
    $row.Controls.Add($cb)
    $checkboxes += $cb

    # Version actual (gris)
    $lv = New-Object System.Windows.Forms.Label
    $lv.Text      = $pkg.Version
    $lv.Location  = New-Object System.Drawing.Point(290, 7)
    $lv.Size      = New-Object System.Drawing.Size(138, 16)
    $lv.ForeColor = $fgDim
    $lv.BackColor = $rowBg
    $row.Controls.Add($lv)

    # Nueva version (verde)
    $ln = New-Object System.Windows.Forms.Label
    $ln.Text      = $pkg.NewVersion
    $ln.Location  = New-Object System.Drawing.Point(435, 7)
    $ln.Size      = New-Object System.Drawing.Size(138, 16)
    $ln.ForeColor = $green
    $ln.BackColor = $rowBg
    $row.Controls.Add($ln)

    # ID del paquete (azul, monospace)
    $li = New-Object System.Windows.Forms.Label
    $li.Text      = $pkg.Id
    $li.Location  = New-Object System.Drawing.Point(580, 7)
    $li.Size      = New-Object System.Drawing.Size(258, 16)
    $li.ForeColor = $blue
    $li.BackColor = $rowBg
    $li.Font      = New-Object System.Drawing.Font('Consolas', 7.5)
    $row.Controls.Add($li)

    $yPos += 30
}

# ── Barra de herramientas inferior ────────────────────────────
$toolbar = New-Object System.Windows.Forms.Panel
$toolbar.Location  = New-Object System.Drawing.Point(0, 522)
$toolbar.Size      = New-Object System.Drawing.Size(880, 80)
$toolbar.BackColor = $bg2
$form.Controls.Add($toolbar)

# Label de estado
$lblStatus = New-Object System.Windows.Forms.Label
$lblStatus.Location  = New-Object System.Drawing.Point(10, 8)
$lblStatus.Size      = New-Object System.Drawing.Size(860, 20)
$lblStatus.ForeColor = $fgDim
$lblStatus.Text      = "  Todos los programas marcados. Desmarca los que NO quieras actualizar."
$toolbar.Controls.Add($lblStatus)

# Funcion actualizar contador
$updateStatus = {
    $sel = ($checkboxes | Where-Object { $_.Checked }).Count
    $tot = $checkboxes.Count
    $lblStatus.Text = "  $sel de $tot programas seleccionados para actualizar."
    $btnUpdate.Text = "ACTUALIZAR $sel PROGRAMA$(if($sel -ne 1){'S'})"
    $btnUpdate.Enabled = $sel -gt 0
}

# Botones de seleccion rapida
$btnStyleFlat = 'Flat'
foreach ($btnDef in @(
    @{T='Marcar todos';     X=10;  W=120; Action={ foreach($cb in $checkboxes){ $cb.Checked=$true  } }},
    @{T='Desmarcar todos';  X=140; W=130; Action={ foreach($cb in $checkboxes){ $cb.Checked=$false } }},
    @{T='Invertir seleccion'; X=280; W=150; Action={ foreach($cb in $checkboxes){ $cb.Checked=-not $cb.Checked } }}
)) {
    $b = New-Object System.Windows.Forms.Button
    $b.Text      = $btnDef.T
    $b.Location  = New-Object System.Drawing.Point($btnDef.X, 34)
    $b.Size      = New-Object System.Drawing.Size($btnDef.W, 30)
    $b.BackColor = $bg3
    $b.ForeColor = $fg
    $b.FlatStyle = $btnStyleFlat
    $b.Cursor    = 'Hand'
    $action      = $btnDef.Action
    $b.Add_Click({ & $action; & $updateStatus })
    $toolbar.Controls.Add($b)
}

# Boton ACTUALIZAR
$btnUpdate = New-Object System.Windows.Forms.Button
$btnUpdate.Text      = "ACTUALIZAR $($packages.Count) PROGRAMAS"
$btnUpdate.Location  = New-Object System.Drawing.Point(510, 30)
$btnUpdate.Size      = New-Object System.Drawing.Size(240, 38)
$btnUpdate.BackColor = [System.Drawing.Color]::FromArgb(35, 134, 54)
$btnUpdate.ForeColor = [System.Drawing.Color]::White
$btnUpdate.FlatStyle = 'Flat'
$btnUpdate.Font      = New-Object System.Drawing.Font('Segoe UI', 9, [System.Drawing.FontStyle]::Bold)
$btnUpdate.Cursor    = 'Hand'
$toolbar.Controls.Add($btnUpdate)

# Boton CANCELAR
$btnCancel = New-Object System.Windows.Forms.Button
$btnCancel.Text      = 'Cancelar'
$btnCancel.Location  = New-Object System.Drawing.Point(762, 34)
$btnCancel.Size      = New-Object System.Drawing.Size(100, 30)
$btnCancel.BackColor = $red
$btnCancel.ForeColor = [System.Drawing.Color]::White
$btnCancel.FlatStyle = 'Flat'
$btnCancel.Cursor    = 'Hand'
$btnCancel.Add_Click({ $form.Tag = 'cancel'; $form.Close() })
$toolbar.Controls.Add($btnCancel)

# Registrar eventos de checkbox
foreach ($cb in $checkboxes) {
    $cb.Add_CheckedChanged($updateStatus)
}
& $updateStatus

# Accion boton ACTUALIZAR
$btnUpdate.Add_Click({
    $selected = $checkboxes | Where-Object { $_.Checked }
    if ($selected.Count -eq 0) {
        [System.Windows.Forms.MessageBox]::Show('No has seleccionado ningun programa.', 'Sin seleccion', 'OK', 'Warning')
        return
    }
    $ids = $selected | ForEach-Object { $_.Tag }
    $ids | Set-Content '$env:TEMP\winget_selected.txt' -Encoding UTF8
    $form.Tag = 'ok'
    $form.Close()
})

[void]$form.ShowDialog()
"

:: ── Verificar si el usuario cancelo ─────────────────────────
if not exist "%TEMP_SELECTED%" (
    echo.
    echo  Operacion cancelada. No se realizo ninguna actualizacion.
    echo.
    pause
    exit /b 0
)

:: ── Leer IDs y actualizar en secuencia ───────────────────────
echo.
echo  ============================================================
echo   ACTUALIZANDO PROGRAMAS SELECCIONADOS...
echo  ============================================================
echo.

set TOTAL=0
set OK=0
set FAIL=0

for /f "usebackq delims=" %%i in ("%TEMP_SELECTED%") do set /a TOTAL+=1
echo  Total a actualizar: %TOTAL% programa(s)
echo  ─────────────────────────────────────────────────────────
echo.

set NUM=0
for /f "usebackq delims=" %%i in ("%TEMP_SELECTED%") do (
    set /a NUM+=1
    set PKG=%%i
    echo  [!NUM!/%TOTAL%] !PKG!
    echo         Actualizando, por favor espera...
    winget upgrade --id "!PKG!" --silent --accept-source-agreements --accept-package-agreements >nul 2>&1
    if !errorLevel! equ 0 (
        echo         [OK] Listo.
        set /a OK+=1
    ) else (
        echo         [!] Sin cambios o ya estaba actualizado.
        set /a FAIL+=1
    )
    echo.
)

:: ── Limpiar temporales ───────────────────────────────────────
del "%TEMP_LIST%"     >nul 2>&1
del "%TEMP_SELECTED%" >nul 2>&1

:: ── Resumen ──────────────────────────────────────────────────
echo  ============================================================
echo   RESUMEN
echo  ============================================================
echo.
echo   Seleccionados          : %TOTAL%
echo   Actualizados con exito : %OK%
echo   Sin cambios / error    : %FAIL%
echo.
echo  ============================================================
echo.

set /p reiniciar="  Deseas reiniciar el equipo ahora? (S/N): "
if /i "%reiniciar%"=="S" (
    echo.
    echo  Reiniciando en 15 segundos... Guarda tu trabajo.
    shutdown /r /t 15 /c "Reinicio tras actualizacion de programas"
) else (
    echo.
    echo  Recuerda reiniciar mas tarde si algun programa lo requiere.
    echo.
    pause
)
exit /b 0
