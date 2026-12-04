@echo off
title HyperOS 4 Global / EEA + EVONIX 4.6.1 - POCO X7 Pro
cd /d "%~dp0"

:choose_lang
cls
echo ========================================================================
echo   HyperOS 4 Global / EEA (OS4.0.2.0 / OS4.0.1.0, Android 17) + EVONIX 4.6.1
echo ========================================================================
echo.
echo   Select language / Selecciona el idioma:
echo.
echo     1) Espanol
echo     2) English
echo     0) Exit / Salir
echo.
set "LANG_CHOICE="
set /p "LANG_CHOICE=Choice / Opcion [1-2, 0]: "
if "%LANG_CHOICE%"=="1" goto lang_es
if "%LANG_CHOICE%"=="2" goto lang_en
if "%LANG_CHOICE%"=="0" exit /b 0
echo.
echo   Invalid option / Opcion no valida.
timeout /t 1 /nobreak >nul
goto choose_lang

:lang_es
set "MENU_LANG=es"
title HyperOS 4 Global / EEA + EVONIX 4.6.1 - Menu Interactivo (POCO X7 Pro)
goto run_menu

:lang_en
set "MENU_LANG=en"
title HyperOS 4 Global / EEA + EVONIX 4.6.1 - Interactive Menu (POCO X7 Pro)
goto run_menu

:run_menu
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\00_menu_hos4_eea_evonix.ps1" -Lang %MENU_LANG%
if errorlevel 1 (
    echo.
    if "%MENU_LANG%"=="en" (
        echo An error occurred while running the menu.
    ) else (
        echo Ocurrio un error al ejecutar el menu.
    )
    pause
)
