@echo off
rem SPDX-License-Identifier: GPL-3.0-or-later
setlocal EnableExtensions DisableDelayedExpansion
rem Double-click to start SeekNSee from source on Windows x64.
rem Does not install R, download anything, or change scientific code.
cd /d "%~dp0.." || goto :folder_error

set "RSCRIPT="
for /f "delims=" %%I in ('where Rscript.exe 2^>nul') do if not defined RSCRIPT set "RSCRIPT=%%I"
if not defined RSCRIPT call :find_registry "HKCU\Software\R-core\R"
if not defined RSCRIPT call :find_registry "HKLM\Software\R-core\R"
if not defined RSCRIPT call :find_registry "HKLM\Software\WOW6432Node\R-core\R"
if not defined RSCRIPT call :find_installed

if not defined RSCRIPT (
  echo.
  echo SeekNSee needs R installed on this Windows computer.
  echo Install R from https://cran.r-project.org/bin/windows/base/
  echo Then read docs\LAUNCHERS.md and double-click this file again.
  pause
  exit /b 2
)

echo.
echo Starting SeekNSee using: "%RSCRIPT%"
echo Keep this window open while the application is running.
echo.
"%RSCRIPT%" "launchers\start_seeknsee.R"
set "STATUS=%ERRORLEVEL%"
if not "%STATUS%"=="3" goto :finished
choice /C YN /M "Some R packages are missing. Install them from CRAN now?"
if errorlevel 2 goto :finished
"%RSCRIPT%" "launchers\setup_dependencies.R" --install-missing-from-cran
if errorlevel 1 goto :setup_failed
"%RSCRIPT%" "launchers\start_seeknsee.R"
set "STATUS=%ERRORLEVEL%"
goto :finished

:setup_failed
set "STATUS=3"

:finished
if not "%STATUS%"=="0" (
  echo.
  echo SeekNSee could not start. Error code: %STATUS%.
  echo Please read docs\LAUNCHERS.md and docs\TROUBLESHOOTING.md.
)
echo.
echo Press any key to close this window.
pause >nul
exit /b %STATUS%

:find_registry
for /f "tokens=2,*" %%A in ('reg query "%~1" /v InstallPath 2^>nul') do if /I "%%A"=="REG_SZ" (
  if exist "%%B\bin\Rscript.exe" set "RSCRIPT=%%B\bin\Rscript.exe"
)
exit /b

:find_installed
for /d %%D in ("%ProgramFiles%\R\R-*") do if exist "%%~fD\bin\Rscript.exe" set "RSCRIPT=%%~fD\bin\Rscript.exe"
exit /b

:folder_error
echo SeekNSee could not find its repository folder.
pause
exit /b 2
