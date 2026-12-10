@echo off
rem SPDX-License-Identifier: GPL-3.0-or-later
rem Installed runtime is PRIVATE to SeekNSee; never change the user's R setup.
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0" || goto :error
set "R_HOME=%~dp0runtime\R"
set "R_LIBS=%~dp0runtime\library"
set "R_LIBS_USER=%~dp0runtime\library"
set "R_LIBS_SITE=%~dp0runtime\library"
set "R_ENVIRON_USER=NUL"
set "R_PROFILE_USER=NUL"
set "PATH=%R_HOME%\bin;%R_HOME%\bin\x64;%PATH%"
if not exist "%R_HOME%\bin\Rscript.exe" (
  echo Missing bundled R runtime. Please reinstall SeekNSee.
  goto :error
)
"%R_HOME%\bin\Rscript.exe" "launchers\start_seeknsee.R"
set "EXITCODE=%ERRORLEVEL%"
if "%EXITCODE%"=="0" exit /b 0
echo SeekNSee failed to start. Consult docs\INSTALLERS.md.
:error
pause
exit /b 1
