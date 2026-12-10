@echo off
chcp 65001 >nul
cd /d "%~dp0"
set GODOT=tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe
echo Preparando...
"%GODOT%" --headless --path . --import >nul 2>&1
echo Testando (demora cerca de um minuto)...
"%GODOT%" --headless --fixed-fps 60 --path . --script res://tests/teste_jogo.gd
pause
