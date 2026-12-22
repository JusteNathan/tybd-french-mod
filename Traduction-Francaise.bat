@echo off
rem Lanceur Windows de la traduction francaise de Thank You Bus Driver.
rem Double-clic : menu interactif. Arguments : install | uninstall | status [--path DOSSIER_PAKS]
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Traduction-Francaise.ps1" %*
if errorlevel 1 pause
