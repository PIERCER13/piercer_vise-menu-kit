@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
set "ROOT=%~dp0"

echo ==================================================
echo   Piercer VISE Menu Kit - Instalador (v1.0.1)
echo ==================================================
echo.
set /p "RUNNER=Cole o caminho da pasta do seu runner VISE / VODKA: "
set "RUNNER=%RUNNER:"=%"

if "%RUNNER%"=="" (
    echo [ERRO] Nenhum caminho informado.
    pause
    exit /b 1
)
if not exist "%RUNNER%" (
    echo [ERRO] Pasta nao encontrada: "%RUNNER%"
    pause
    exit /b 1
)

if not exist "%RUNNER%\scripts\lib" mkdir "%RUNNER%\scripts\lib"

echo.
echo [1/3] Verificando scripts antigos / conflitantes...
set "DISABLED=0"
for %%F in (
    "scripts\fz_menu_kit_demo.luau"
    "scripts\vise_hud_click_fix.luau"
    "scripts\lib\fz_menu_kit_old.luau"
) do (
    if exist "%RUNNER%\%%~F" (
        move /Y "%RUNNER%\%%~F" "%RUNNER%\%%~F.disabled" >nul
        echo   - Desativado: %%~F ^(salvo como .disabled^)
        set /a DISABLED+=1
    )
)
if "!DISABLED!"=="0" echo   - Nenhum conflito encontrado.

echo.
echo [2/3] Instalando piercer_menu_kit.luau (versao principal)...
copy /Y "%ROOT%scripts\lib\piercer_menu_kit.luau" "%RUNNER%\scripts\lib\piercer_menu_kit.luau" >nul
echo   - OK: scripts\lib\piercer_menu_kit.luau

set /p "SHIM=Instalar tambem o redirecionador fz_menu_kit.luau para scripts antigos? (S/n): "
if /I not "%SHIM%"=="n" (
    copy /Y "%ROOT%scripts\lib\fz_menu_kit.luau" "%RUNNER%\scripts\lib\fz_menu_kit.luau" >nul
    echo   - OK: scripts\lib\fz_menu_kit.luau ^(redireciona automaticamente para piercer_menu_kit^)
)

set /p "DEMO=Instalar o script de exemplo em scripts\? (s/N): "
if /I "%DEMO%"=="s" (
    copy /Y "%ROOT%scripts\examples\piercer_menu_kit_demo.luau" "%RUNNER%\scripts\piercer_menu_kit_demo.luau" >nul
    echo   - OK: scripts\piercer_menu_kit_demo.luau
)

echo.
echo [3/3] Dica importante:
echo   - Mantenha sempre apenas o piercer_menu_kit.luau como biblioteca ativa.
echo   - Se o menu DX12 nao aparecer no VODKA, coloque "frame_gen_compat = off" no vise.ini.
echo.
echo Pronto! No jogo, aperte Insert ou F4 para abrir o menu clicavel.
echo Discord: https://discord.gg/framezerodevelopment  ^|  Loja: https://framezero.store
pause
