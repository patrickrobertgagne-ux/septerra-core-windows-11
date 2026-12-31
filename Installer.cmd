@echo off
setlocal DisableDelayedExpansion
chcp 65001 >nul
title Septerra Core - Windows 11
set "HERE=%~dp0"
set "SYS=%SystemRoot%\System32"
set "GAME="
if exist "%HERE%..\septerra.exe" set "GAME=%HERE%.."
if exist "%HERE%septerra.exe" set "GAME=%HERE%."
if defined GAME goto found
for /f "tokens=2,*" %%A in ('%SYS%\reg.exe query "HKLM\SOFTWARE\Valkyrie Studios\Septerra Core" /v InstallPath /reg:32 2^>nul ^| %SYS%\find.exe "REG_SZ"') do set "GAME=%%B"
if not defined GAME goto usual
if exist "%GAME%\septerra.exe" goto found
:usual
set "GAME=%ProgramFiles(x86)%\Steam\steamapps\common\Septerra Core"
if exist "%GAME%\septerra.exe" goto found
echo.
echo Je ne trouve pas le jeu. Colle ici le chemin de son dossier
echo (dans Steam : clic droit sur le jeu, Manage, Browse local files).
echo Game not found. Paste the path of its folder here
echo (in Steam: right-click the game, Manage, Browse local files).
echo.
set "GAME="
set /p "GAME=> "
if not defined GAME goto nogame
set "GAME=%GAME:"=%"
if not defined GAME goto nogame
if exist "%GAME%\septerra.exe" goto found
:nogame
echo.
echo septerra.exe est introuvable. Rien n'a été changé.
echo septerra.exe was not found. Nothing was changed.
goto end
:found
echo.
echo Septerra Core : "%GAME%"
echo.
if not exist "%HERE%files\ddraw.dll" goto unzip
if not exist "%GAME%\qt\QuickTime.qts" goto noqt
if not exist "%GAME%\qt\QuickTime.qtp" goto noqt
copy /y "%HERE%files\ddraw.dll" "%GAME%\ddraw.dll" >nul
if errorlevel 1 goto failed
copy /y "%HERE%files\ddraw.ini" "%GAME%\ddraw.ini" >nul
if errorlevel 1 goto failed
if not exist "%GAME%\Shaders\interpolation\" mkdir "%GAME%\Shaders\interpolation"
copy /y "%HERE%files\Shaders\interpolation\catmull-rom-bilinear.glsl" "%GAME%\Shaders\interpolation\" >nul
if errorlevel 1 goto failed
copy /y "%GAME%\qt\QuickTime.qts" "%GAME%\QuickTime.qts" >nul
if errorlevel 1 goto failed
copy /y "%GAME%\qt\QuickTime.qtp" "%GAME%\QuickTime.qtp" >nul
if errorlevel 1 goto failed
echo C'est fait ! Lance le jeu à partir de Steam, comme d'habitude.
echo Done! Start the game from Steam, as usual.
goto end
:unzip
echo Extrais d'abord tout le zip (clic droit, Extract All), puis recommence.
echo Extract the whole zip first (right-click, Extract All), then try again.
goto end
:noqt
echo Le dossier "qt" du jeu est incomplet. Dans Steam : clic droit sur le jeu,
echo Properties, Installed Files, Verify integrity of game files.
echo The game's "qt" folder is incomplete. In Steam: right-click the game,
echo Properties, Installed Files, Verify integrity of game files.
goto end
:failed
echo La copie n'a pas fonctionné. Ferme le jeu, puis recommence.
echo The copy did not work. Close the game, then try again.
:end
echo.
pause
