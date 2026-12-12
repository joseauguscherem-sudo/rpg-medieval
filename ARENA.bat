@echo off
cd /d "%~dp0"
rem Arena de desenvolvimento: testa arma, habilidade e inimigo sem mexer no save. F2 abre o painel.
start "" "tools\godot-4.7.2\Godot_v4.7.2-stable_win64.exe" --path "%~dp0." -- --arena
