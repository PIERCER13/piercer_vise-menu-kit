@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
set "ROOT=%~dp0"

echo ==================================================
echo   Piercer VISE Menu Kit - Instalador (v1.1.0)
echo   Mouse real em HUDs (on_hud) + Menus ImGui VISE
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
if not exist "%RUNNER%\plugins" mkdir "%RUNNER%\plugins"

echo.
echo [1/4] Verificando scripts antigos / conflitantes...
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
echo [2/4] Instalando plugin nativo piercer-mouse-bridge.asi...
if exist "%ROOT%plugins\piercer-mouse-bridge.asi" (
    copy /Y "%ROOT%plugins\piercer-mouse-bridge.asi" "%RUNNER%\plugins\piercer-mouse-bridge.asi" >nul
    echo   - OK: plugins\piercer-mouse-bridge.asi ^(libera mouse, hover e cliques em qualquer HUD Luau sem desativar vise-menu.asi!^)
) else (
    echo   [AVISO] plugins\piercer-mouse-bridge.asi nao encontrado nesta pasta.
)

echo.
echo [3/4] Instalando piercer_menu_kit.luau ^(v1.1.0^)...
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
echo [4/4] Verificando vise.ini...
if exist "%RUNNER%\vise.ini" (
    findstr /I /C:"frame_gen_compat = off" "%RUNNER%\vise.ini" >nul
    if errorlevel 1 (
        echo   [DICA] Se o overlay DX12 nao aparecer no VODKA, coloque "frame_gen_compat = off" no vise.ini.
    ) else (
        echo   - OK: frame_gen_compat = off ja configurado no vise.ini.
    )
)

echo.
echo Pronto! Reinicie o VODKA para carregar o piercer-mouse-bridge.asi.
echo Agora seus menus HUD Luau recebem cliques e hover de mouse mantendo o vise-menu.asi ativo!
echo Discord: https://discord.gg/framezerodevelopment  ^|  Loja: https://framezero.store
pause
