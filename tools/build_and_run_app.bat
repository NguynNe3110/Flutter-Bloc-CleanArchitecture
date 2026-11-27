@echo off
setlocal
set "env_path=%~dp0..\env\%1.env"
if not exist "%env_path%" (
    echo Missing environment file. Run tools\setup.ps1 from the repository root.
    exit /b 1
)
pushd "%~dp0..\app"
call flutter %2 %3 %4 -t lib\main.dart --flavor %1 --dart-define-from-file="%env_path%"
set "task_exit_code=%errorlevel%"
popd
exit /b %task_exit_code%
