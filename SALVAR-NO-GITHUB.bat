@echo off
rem Salva o jogo num repositorio PRIVADO do GitHub. Na primeira vez pede o login no navegador.
cd /d "%~dp0"
set GH=tools\gh\bin\gh.exe
"%GH%" auth status >nul 2>&1 || "%GH%" auth login --hostname github.com --git-protocol https --web
git config --local --replace-all credential.https://github.com.helper ""
git config --local --add credential.https://github.com.helper "!tools/gh/bin/gh.exe auth git-credential"
git add -A
git commit -m "Ponto salvo" >nul 2>&1
git remote get-url origin >nul 2>&1
if errorlevel 1 (
  "%GH%" repo create rpg-medieval --private --source . --push
) else (
  git push -u origin HEAD
)
echo.
pause
