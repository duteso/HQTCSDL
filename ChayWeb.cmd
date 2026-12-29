@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0qldiem66"
set "PHP=C:\xampp\php\php.exe"
if not exist "%PHP%" set "PHP=php"
"%SystemRoot%\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /nowarn:0649 /codepage:65001 /r:System.Web.Extensions.dll /out:tools\SqlBridge.exe tools\SqlBridge.cs
if errorlevel 1 goto end
"%PHP%" tools\install.php
if errorlevel 1 goto end
echo http://127.0.0.1:8066/
"%PHP%" -d display_errors=0 -S 127.0.0.1:8066 -t public
:end
pause
