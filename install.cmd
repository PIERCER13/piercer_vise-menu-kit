@echo off
chcp 65001 >nul
setlocal
set "ROOT=%~dp0"

echo ==================================================
echo   Piercer VISE Menu Kit - Installer (v1.0.0)
echo ==================================================
echo.
set /p "RUNNER=Paste your VISE / VODKA runner folder path: "
set "RUNNER=%RUNNER:"=%"

if "%RUNNER%"=="" (
    echo [ERROR] No folder provided.
    pause
    exit /b 1
)
if not exist "%RUNNER%" (
    echo [ERROR] Folder not found: "%RUNNER%"
    pause
    exit /b 1
)

if not exist "%RUNNER%\scripts\lib" mkdir "%RUNNER%\scripts\lib"
copy /Y "%ROOT%scripts\lib\piercer_menu_kit.luau" "%RUNNER%\scripts\lib\piercer_menu_kit.luau" >nul
echo [OK] Installed scripts\lib\piercer_menu_kit.luau

set /p "DEMO=Also install the demo script into scripts\? (y/N): "
if /I "%DEMO%"=="y" (
    copy /Y "%ROOT%scripts\examples\piercer_menu_kit_demo.luau" "%RUNNER%\scripts\piercer_menu_kit_demo.luau" >nul
    echo [OK] Installed scripts\piercer_menu_kit_demo.luau
)

echo.
echo Pronto! No jogo, aperte Insert ou F4 para abrir o menu clicavel do VISE.
echo Duvidas ou atualizacoes: https://discord.gg/framezerodevelopment
pause
