@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion
set "ROOT=%~dp0"

echo ==================================================
echo   Piercer VISE Menu Kit - Instalador (v1.0.2)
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
echo [2/4] Verificando plugins\vise-menu.asi...
if exist "%RUNNER%\plugins\vise-menu.asi" (
    echo   [AVISO] O plugin plugins\vise-menu.asi esta ativo.
    echo   No VISE 0.9.x, quando vise-menu.asi esta carregado, a tecla Insert e entregue
    echo   a ele e os menus Luau clicaveis ^(vise.ui.on_menu^) nao abrem nem recebem cliques.
    set /p "DIS_VM=Desativar plugins\vise-menu.asi ^(renomear para .disabled^) para liberar cliques no Insert? (S/n): "
    if /I not "!DIS_VM!"=="n" (
        move /Y "%RUNNER%\plugins\vise-menu.asi" "%RUNNER%\plugins\vise-menu.asi.disabled" >nul
        echo   - OK: plugins\vise-menu.asi renomeado para vise-menu.asi.disabled
        echo     ^(Para reativar depois, basta renomear de volta para vise-menu.asi.^)
    ) else (
        echo   - Mantido ativo. Use ui.on_hud com teclado/controle enquanto vise-menu.asi estiver ligado.
    )
) else if exist "%RUNNER%\plugins\vise-menu.asi.disabled" (
    echo   - OK: plugins\vise-menu.asi ja esta desativado ^(.disabled^). Cliques no Insert liberados!
) else (
    echo   - plugins\vise-menu.asi nao encontrado ^(sem conflito^).
)

echo.
echo [3/4] Instalando piercer_menu_kit.luau ^(versao principal^)...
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
        echo   [DICA] Se o menu DX12 nao aparecer no VODKA, coloque "frame_gen_compat = off" no vise.ini.
    ) else (
        echo   - OK: frame_gen_compat = off ja configurado no vise.ini.
    )
) else (
    echo   - vise.ini nao encontrado na raiz do runner.
)

echo.
echo Pronto! Reinicie o VODKA e aperte Insert no jogo para abrir o menu clicavel.
echo Evite usar F6 como atalho de HUD no VODKA ^(conflita com o cursor do launcher^; prefira F3^).
echo Discord: https://discord.gg/framezerodevelopment  ^|  Loja: https://framezero.store
pause
