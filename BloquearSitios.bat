@echo off
:: =============================================
:: BLOQUEADOR DE SITIOS - Archivo HOSTS
:: Ejecutar como Administrador
:: =============================================

:: Verificar permisos de administrador
net session >nul 2>&1
if %errorLevel% NEQ 0 (
    echo.
    echo  [ERROR] Este script necesita permisos de Administrador.
    echo  Haz clic derecho en el archivo y selecciona:
    echo  "Ejecutar como administrador"
    echo.
    pause
    exit /b 1
)

set HOSTS=%SystemRoot%\System32\drivers\etc\hosts
set MARKER=# BLOQUEO-SITIOS-INSTALADO

:: Verificar si ya fue instalado
findstr /c:"%MARKER%" "%HOSTS%" >nul 2>&1
if %errorLevel% EQU 0 (
    echo.
    echo  [AVISO] El bloqueo ya esta instalado en el archivo hosts.
    echo  Para reinstalar, ejecuta primero el desinstalador o
    echo  elimina manualmente las entradas del archivo hosts.
    echo.
    pause
    exit /b 0
)

echo.
echo  =============================================
echo   INSTALANDO BLOQUEO DE SITIOS...
echo  =============================================
echo.

:: Hacer backup del archivo hosts
copy "%HOSTS%" "%HOSTS%.bak" >nul
echo  [OK] Backup creado: %HOSTS%.bak

:: Agregar bloqueos al archivo hosts
(
echo.
echo %MARKER%
echo # =============================================
echo # BLOQUEO DE SITIOS - Windows Hosts
echo # Fecha: %date%
echo # Para desinstalar: ejecuta BloquearSitios_DESINSTALAR.bat
echo # =============================================
echo.
echo # === ROBLOX ===
echo 0.0.0.0 roblox.com
echo 0.0.0.0 www.roblox.com
echo 0.0.0.0 m.roblox.com
echo 0.0.0.0 web.roblox.com
echo 0.0.0.0 assetgame.roblox.com
echo 0.0.0.0 apis.roblox.com
echo 0.0.0.0 api.roblox.com
echo 0.0.0.0 clientsettings.roblox.com
echo 0.0.0.0 auth.roblox.com
echo 0.0.0.0 thumbnails.roblox.com
echo 0.0.0.0 setup.roblox.com
echo 0.0.0.0 rbxcdn.com
echo 0.0.0.0 www.rbxcdn.com
echo 0.0.0.0 robloxlabs.com
echo 0.0.0.0 www.robloxlabs.com
echo.
echo # === JUEGOS EN LINEA ===
echo 0.0.0.0 friv.com
echo 0.0.0.0 www.friv.com
echo 0.0.0.0 poki.com
echo 0.0.0.0 www.poki.com
echo 0.0.0.0 coolmathgames.com
echo 0.0.0.0 www.coolmathgames.com
echo 0.0.0.0 miniclip.com
echo 0.0.0.0 www.miniclip.com
echo 0.0.0.0 y8.com
echo 0.0.0.0 www.y8.com
echo 0.0.0.0 addictinggames.com
echo 0.0.0.0 www.addictinggames.com
echo 0.0.0.0 kongregate.com
echo 0.0.0.0 www.kongregate.com
echo 0.0.0.0 armorgames.com
echo 0.0.0.0 www.armorgames.com
echo 0.0.0.0 newgrounds.com
echo 0.0.0.0 www.newgrounds.com
echo 0.0.0.0 silvergames.com
echo 0.0.0.0 www.silvergames.com
echo 0.0.0.0 kizi.com
echo 0.0.0.0 www.kizi.com
echo 0.0.0.0 crazygames.com
echo 0.0.0.0 www.crazygames.com
echo 0.0.0.0 gamaverse.com
echo 0.0.0.0 www.gamaverse.com
echo 0.0.0.0 gamesfreak.net
echo 0.0.0.0 www.gamesfreak.net
echo 0.0.0.0 1001juegos.com
echo 0.0.0.0 www.1001juegos.com
echo 0.0.0.0 juegosjuegos.com
echo 0.0.0.0 www.juegosjuegos.com
echo 0.0.0.0 juegosdiarios.com
echo 0.0.0.0 www.juegosdiarios.com
echo.
echo # === CONTENIDO ADULTO ===
echo 0.0.0.0 pornhub.com
echo 0.0.0.0 www.pornhub.com
echo 0.0.0.0 xvideos.com
echo 0.0.0.0 www.xvideos.com
echo 0.0.0.0 xhamster.com
echo 0.0.0.0 www.xhamster.com
echo 0.0.0.0 redtube.com
echo 0.0.0.0 www.redtube.com
echo 0.0.0.0 youporn.com
echo 0.0.0.0 www.youporn.com
echo 0.0.0.0 tube8.com
echo 0.0.0.0 www.tube8.com
echo 0.0.0.0 spankbang.com
echo 0.0.0.0 www.spankbang.com
echo 0.0.0.0 xnxx.com
echo 0.0.0.0 www.xnxx.com
echo 0.0.0.0 onlyfans.com
echo 0.0.0.0 www.onlyfans.com
echo 0.0.0.0 chaturbate.com
echo 0.0.0.0 www.chaturbate.com
echo 0.0.0.0 livejasmin.com
echo 0.0.0.0 www.livejasmin.com
echo 0.0.0.0 cam4.com
echo 0.0.0.0 www.cam4.com
echo 0.0.0.0 stripchat.com
echo 0.0.0.0 www.stripchat.com
echo 0.0.0.0 bongacams.com
echo 0.0.0.0 www.bongacams.com
echo 0.0.0.0 myfreecams.com
echo 0.0.0.0 www.myfreecams.com
echo 0.0.0.0 brazzers.com
echo 0.0.0.0 www.brazzers.com
echo 0.0.0.0 realitykings.com
echo 0.0.0.0 www.realitykings.com
echo.
echo # === VIOLENCIA Y CONTENIDO EXTREMO ===
echo 0.0.0.0 bestgore.com
echo 0.0.0.0 www.bestgore.com
echo 0.0.0.0 liveleak.com
echo 0.0.0.0 www.liveleak.com
echo 0.0.0.0 goregrish.com
echo 0.0.0.0 www.goregrish.com
echo 0.0.0.0 kaotic.com
echo 0.0.0.0 www.kaotic.com
echo 0.0.0.0 theync.com
echo 0.0.0.0 www.theync.com
echo 0.0.0.0 cartel.tube
echo 0.0.0.0 documentingreality.com
echo 0.0.0.0 www.documentingreality.com
echo 0.0.0.0 rotten.com
echo 0.0.0.0 www.rotten.com
echo 0.0.0.0 shockgore.com
echo 0.0.0.0 www.shockgore.com
echo 0.0.0.0 elblogdelnarco.com
echo 0.0.0.0 www.elblogdelnarco.com
echo.
echo # === APUESTAS Y CASINOS ===
echo 0.0.0.0 bet365.com
echo 0.0.0.0 www.bet365.com
echo 0.0.0.0 pokerstars.com
echo 0.0.0.0 www.pokerstars.com
echo 0.0.0.0 888casino.com
echo 0.0.0.0 www.888casino.com
echo 0.0.0.0 bovada.lv
echo 0.0.0.0 www.bovada.lv
echo 0.0.0.0 betway.com
echo 0.0.0.0 www.betway.com
echo 0.0.0.0 unibet.com
echo 0.0.0.0 www.unibet.com
echo 0.0.0.0 williamhill.com
echo 0.0.0.0 www.williamhill.com
echo 0.0.0.0 bwin.com
echo 0.0.0.0 www.bwin.com
echo 0.0.0.0 draftkings.com
echo 0.0.0.0 www.draftkings.com
echo 0.0.0.0 fanduel.com
echo 0.0.0.0 www.fanduel.com
echo 0.0.0.0 casumo.com
echo 0.0.0.0 www.casumo.com
echo 0.0.0.0 leovegas.com
echo 0.0.0.0 www.leovegas.com
echo 0.0.0.0 codere.com
echo 0.0.0.0 www.codere.com
echo 0.0.0.0 betsson.com
echo 0.0.0.0 www.betsson.com
echo.
echo # === REDES SOCIALES ===
echo 0.0.0.0 facebook.com
echo 0.0.0.0 www.facebook.com
echo 0.0.0.0 m.facebook.com
echo 0.0.0.0 es-la.facebook.com
echo 0.0.0.0 web.facebook.com
echo 0.0.0.0 messenger.com
echo 0.0.0.0 www.messenger.com
echo 0.0.0.0 instagram.com
echo 0.0.0.0 www.instagram.com
echo 0.0.0.0 i.instagram.com
echo 0.0.0.0 twitter.com
echo 0.0.0.0 www.twitter.com
echo 0.0.0.0 x.com
echo 0.0.0.0 www.x.com
echo 0.0.0.0 mobile.twitter.com
echo 0.0.0.0 tiktok.com
echo 0.0.0.0 www.tiktok.com
echo 0.0.0.0 m.tiktok.com
echo 0.0.0.0 vm.tiktok.com
echo 0.0.0.0 snapchat.com
echo 0.0.0.0 www.snapchat.com
echo 0.0.0.0 reddit.com
echo 0.0.0.0 www.reddit.com
echo 0.0.0.0 old.reddit.com
echo 0.0.0.0 discord.com
echo 0.0.0.0 www.discord.com
echo 0.0.0.0 discordapp.com
echo 0.0.0.0 twitch.tv
echo 0.0.0.0 www.twitch.tv
echo 0.0.0.0 kick.com
echo 0.0.0.0 www.kick.com
echo 0.0.0.0 pinterest.com
echo 0.0.0.0 www.pinterest.com
echo 0.0.0.0 cl.pinterest.com
echo 0.0.0.0 tumblr.com
echo 0.0.0.0 www.tumblr.com
echo 0.0.0.0 threads.net
echo 0.0.0.0 www.threads.net
echo 0.0.0.0 bereal.com
echo 0.0.0.0 www.bereal.com
echo 0.0.0.0 vk.com
echo 0.0.0.0 www.vk.com
echo 0.0.0.0 whatsapp.com
echo 0.0.0.0 www.whatsapp.com
echo 0.0.0.0 web.whatsapp.com
echo.
echo # === FIN DEL BLOQUEO ===
echo # FIN-BLOQUEO-SITIOS
) >> "%HOSTS%"

:: Limpiar cache DNS
ipconfig /flushdns >nul 2>&1

echo  [OK] Bloqueos aplicados correctamente
echo  [OK] Cache DNS limpiado
echo.
echo  =============================================
echo   BLOQUEO INSTALADO EXITOSAMENTE
echo   Se bloquearon sitios en las categorias:
echo   - Roblox
echo   - Juegos en linea
echo   - Contenido adulto
echo   - Violencia y contenido extremo
echo   - Apuestas y casinos
echo   - Redes sociales (sin YouTube)
echo  =============================================
echo.
echo  Presiona cualquier tecla para cerrar...
pause >nul
exit /b 0
