@echo off
setlocal
title larp 1.2.3 - pack GTX10 (cartes GTX 10 / Pascal)
rem Lanceur du pack GTX10. A placer dans le dossier Larp (a cote de bin\).
rem Premier lancement : demande le dossier du jeu, le clavier (AZERTY / QWERTY) et la langue (FR / EN),
rem puis les garde dans config-gtx10.cmd (a modifier a la main ou a supprimer pour reposer les questions).
rem "precompile" en argument : compile seulement les pipelines deja vus puis quitte.
rem "dred" en argument : diagnostic de plantage GPU (log plus detaille, ~25 %% d'img/s en moins).
set "LARP_ROOT=%~dp0"
if "%LARP_ROOT:~-1%"=="\" set "LARP_ROOT=%LARP_ROOT:~0,-1%"
if not exist "%LARP_ROOT%\config-gtx10.cmd" call :configurer || exit /b 1
call "%LARP_ROOT%\config-gtx10.cmd"
set "LARP_GAME_EXE=%GTX10_JEU%\game_scarlett_master.exe"
if not exist "%LARP_GAME_EXE%" ( echo Jeu introuvable : %LARP_GAME_EXE% & echo Corrige GTX10_JEU dans config-gtx10.cmd ou supprime ce fichier. & pause & exit /b 1 )
if not exist "%LARP_ROOT%\bin\larp.exe" ( echo bin\larp.exe introuvable : extraire le pack dans le dossier Larp. & pause & exit /b 1 )

rem Carte : une partie de son nom (GTX 10 par defaut ; "1080", "1070"... si deux cartes GTX 10).
set "LARP_ADAPTER=%GTX10_CARTE%"
rem Langue de larp (menu F10, panneau, messages) : fr ou en.
set "LARP_LANGUAGE=%GTX10_LANGUE%"
rem Clavier : controls-azerty.ini (ZQSD) ou controls-qwerty.ini (WASD).
set "LARP_CONTROLS=mnk"
set "LARP_CONTROLS_INI=%LARP_ROOT%\controls-%GTX10_CLAVIER%.ini"
set "LARP_PROMPTS=keys"
set "LARP_MOUSE_CAMERA=direct"
set "LARP_KEYBOARD_DRIVING=1"
set "LARP_VEHICLE_AUTO_CENTER=0"
set "LARP_DISPLAY_MODE=borderless"

rem Sortie 1920x1080 : jamais 1280x720 (le FSR4 du jeu exige 1920x1080 et le jeu plante).
set "LARP_RESOLUTION=1920x1080"
rem 34 programmes mesh les plus lourds ecartes (arbres, traces, leurs ombres restent).
set "LARP_LEAVE_OUT=731a39171b568298,0689ff63c4110813,0bd4d80ad23b106b,0f50af1be3633c5d,0f879447719307b5,1b452f915a65af31,1da5c48360826443,1fa93fcea4869fa8,21bd00836e1dfae5,2261729d62078bd2,2eae3bf926b79044,42b6510162772158,43f1eb1e02831859,45f081396c2c59ba,5611868d96681884,65f77591e75b781c,66516eaaae261850,89a622617919c92a,93b71ecaee341239,969b0dc13fe4d6a0,99f5de5ca3f68845,adc5c689b0552cc2,b70dfc8aaa0649f6,cf9a75aeef0b1088,d1851dbae229da40,d62bc405f614313a,d9b6b0349db3f236,e448056c76f7cba9,e4bb2bfc0f37588a,f607be37ee4fba77,f9c79a2d484bd75a,fca4fd326dbece4d,fcb7cd662bb7c0fb,ff2afa5e9a460ff0"
rem Upscaler FSR 3.1 d'AMD (bin\fsr) a la place du FSR4 du jeu (image noire). Echelle : F10 > Image > Upscaler mode.
set "LARP_FSR_PATH=%LARP_ROOT%\bin\fsr"
set "LARP_UPSCALER=fsr"
set "LARP_SHARPENING=0.5"
rem Sans ray tracing materiel : chaque rayon rate (pas de taches arc-en-ciel).
set "LARP_RT_MISS=1"
rem 3 programmes d'eclairage indirect qui parcourent des structures RT que rien ne construit (grain blanc en interieur).
set "LARP_SKIP_PIPELINES=f22a76fcb967ee59,b58eb3ca6ee46427,f607780aa8e502d0"
set "LARP_CACHE_DIR=%LARP_ROOT%\cache"
set "LARP_DATA_DIR=%LARP_ROOT%\data"
set "LARP_SHADER_REPLACE=%LARP_ROOT%\bin\shader-replace"
rem Panneau de performance (F9 le masque / le remet).
set "LARP_PERF_OVERLAY=1"
set "LARP_PERF_OVERLAY_CORNER=tr"
set "LARP_PANEL_CORNER=top-right"
set "LARP_PERF_OVERLAY_COMPACT=1"
rem 2 threads de compilation : au-dela, le pilote des GTX 10 plante parfois (nvwgf2umx.dll).
set "LARP_PRELOAD_THREADS=2"
rem Un pipeline mesh neuf ne fige plus l'image : l'objet apparait quelques images plus tard.
set "LARP_ASYNC_MESH=20"
if /i "%~1"=="precompile" set "LARP_PRELOAD=1"
if /i "%~1"=="dred" set "LARP_D3D12_DRED=1"
rem Lumiere indirecte de substitution (sans RT materiel, les interieurs seraient noirs). Reglages en direct dans
rem ambient-live.txt (relu quand il change, sans relancer) : voir docs\REGLAGES.md.
set "LARP_AMBIENT=0.8"
set "LARP_AMBIENT_ASIDE=1"
set "LARP_AMBIENT_LIVE=%LARP_ROOT%\ambient-live.txt"
if not exist "%LARP_ROOT%\ambient-live.txt" copy /y "%LARP_ROOT%\ambient-live-defaut.txt" "%LARP_ROOT%\ambient-live.txt" >nul
rem Reglages graphiques conseilles pour une GTX 10, poses seulement s'il n'y a pas encore de settings.ini.
if not exist "%LARP_ROOT%\data\7952987A\settings.ini" (
  mkdir "%LARP_ROOT%\data\7952987A" 2>nul
  copy /y "%LARP_ROOT%\settings-gtx10.ini" "%LARP_ROOT%\data\7952987A\settings.ini" >nul
)
if not exist "%LARP_ROOT%\logs" mkdir "%LARP_ROOT%\logs"
rem Paires mesh vues aux parties precedentes converties en voie rapide "corner" (quelques secondes).
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%LARP_ROOT%\bin\meshemu-corner-maj.ps1"
pushd "%LARP_ROOT%"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$log = Join-Path $env:LARP_ROOT ('logs\larp-{0:yyyyMMdd-HHmmss}.log' -f (Get-Date)); Write-Host ('Log : ' + $log); & (Join-Path $env:LARP_ROOT 'bin\larp.exe') run $env:LARP_GAME_EXE --console series-s --execute 2>&1 | Tee-Object -FilePath $log; exit $LASTEXITCODE"
set "RC=%ERRORLEVEL%"
popd
if not "%RC%"=="0" pause
exit /b %RC%

:configurer
echo.
echo  === Pack GTX10 : premiere configuration ===
echo.
set "JEU="
set /p "JEU=Dossier du jeu (celui qui contient game_scarlett_master.exe) : "
if not defined JEU ( echo Aucun dossier donne. & pause & exit /b 1 )
set "JEU=%JEU:"=%"
if "%JEU:~-1%"=="\" set "JEU=%JEU:~0,-1%"
if not exist "%JEU%\game_scarlett_master.exe" ( echo game_scarlett_master.exe introuvable dans %JEU% & pause & exit /b 1 )
echo.
choice /c AQ /t 15 /d A /m "Clavier : [A]ZERTY ou [Q]WERTY (AZERTY dans 15 s)"
if errorlevel 2 ( set "CLAVIER=qwerty" ) else ( set "CLAVIER=azerty" )
choice /c FE /t 15 /d F /m "Langue / language : [F]rancais ou [E]nglish (francais dans 15 s)"
if errorlevel 2 ( set "LANGUE=en" ) else ( set "LANGUE=fr" )
> "%LARP_ROOT%\config-gtx10.cmd" (
  echo rem Configuration du pack GTX10 ^(supprimer ce fichier pour reposer les questions^).
  echo set "GTX10_JEU=%JEU%"
  echo set "GTX10_CLAVIER=%CLAVIER%"
  echo set "GTX10_LANGUE=%LANGUE%"
  echo set "GTX10_CARTE=GTX 10"
)
echo Configuration gardee dans config-gtx10.cmd
exit /b 0
