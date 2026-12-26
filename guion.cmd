@echo off
setlocal
pushd "%~dp0" || exit /b 1
if exist "python\python.exe" (
    set "interprete=python\python.exe"
    goto iniciar
)
py -3 -c "import sys; sys.exit(sys.version_info < (3, 9))" >nul 2>&1
if not errorlevel 1 (
    set "interprete=py -3"
    goto iniciar
)
python -c "import sys; sys.exit(sys.version_info < (3, 9))" >nul 2>&1
if not errorlevel 1 (
    set "interprete=python"
    goto iniciar
)
echo Hace falta Python 3.9 o posterior. Instala Python desde https://www.python.org/downloads/
echo Tambien podes usar el ZIP del editor para Windows, que ya incluye Python.
popd
pause
exit /b 1

:iniciar
%interprete% -X utf8 herramientas\editor\servidor.py %*
set "resultado=%errorlevel%"
popd
if not "%resultado%"=="0" pause
exit /b %resultado%
