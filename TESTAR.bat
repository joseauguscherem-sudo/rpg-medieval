@echo off
chcp 65001 >nul
cd /d "%~dp0"
set GODOT=tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe
echo Conferindo arquivos (referencias quebradas, orfaos)...
where python >nul 2>nul && python tools\auditar_projeto.py --verificar
echo Preparando...
"%GODOT%" --headless --path . --import >nul 2>&1
echo Testando (demora cerca de um minuto)...
rem esconde so os avisos de memoria que aparecem quando o teste fecha
"%GODOT%" --headless --fixed-fps 60 --path . --script res://tests/teste_jogo.gd 2>&1 | findstr /V /C:"ObjectDB instances" /C:"resources still in use" /C:"core/object/object.cpp" /C:"core/io/resource.cpp"
pause
