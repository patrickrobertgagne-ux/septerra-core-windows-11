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
del /q "%GAME%\ddraw.dll" "%GAME%\ddraw.ini" "%GAME%\QuickTime.qts" "%GAME%\QuickTime.qtp" 2>nul
del /q "%GAME%\Shaders\interpolation\catmull-rom-bilinear.glsl" 2>nul
rmdir "%GAME%\Shaders\interpolation" 2>nul
rmdir "%GAME%\Shaders" 2>nul
if exist "%GAME%\ddraw.dll" goto failed
echo La patch est enlevée. Le jeu et tes sauvegardes sont intacts.
echo The patch is removed. The game and your saves are untouched.
goto end
:failed
echo Je n'ai pas pu tout enlever. Ferme le jeu, puis recommence.
echo Could not remove everything. Close the game, then try again.
:end
echo.
pause
