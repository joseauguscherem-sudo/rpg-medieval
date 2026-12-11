@echo off
cd /d "%~dp0"
set "GODOT_EXE=tools\godot-4.7.2\Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT_EXE%" (
    where godot.exe >nul 2>nul
    if errorlevel 1 (
        echo Abra esta pasta no Godot 4.7.2. Para a Forja, passe -- --forja ao iniciar pelo terminal.
        pause
        exit /b 1
    )
    set "GODOT_EXE=godot.exe"
)
"%GODOT_EXE%" --path . -- --forja
