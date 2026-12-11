@echo off
REM ==================================================================
REM  FlexBillSoft - uninstall for the current Windows user
REM  Your bills stay safe: they are stored in your FlexBillSoft online
REM  database, not on this PC.
REM ==================================================================
setlocal EnableExtensions
title FlexBillSoft - Uninstall

REM A batch file can't delete the folder it runs from, so continue from a temp copy.
if /i not "%~1"=="run" (
  copy /y "%~f0" "%TEMP%\FlexBillSoft_Uninstall.bat" >nul
  start "FlexBillSoft - Uninstall" cmd /c ""%TEMP%\FlexBillSoft_Uninstall.bat" run"
  exit /b
)

set "DEST=%LOCALAPPDATA%\FlexBillSoft"
if "%LOCALAPPDATA%"=="" set "DEST=%USERPROFILE%\AppData\Local\FlexBillSoft"

echo.
echo   Uninstalling FlexBillSoft ...
echo.
choice /c YN /m "Remove FlexBillSoft from this PC" 2>nul
if errorlevel 2 exit /b 0

taskkill /im FlexBillSoft.exe /f >nul 2>&1
taskkill /im FlexBill.exe /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v FlexBill /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\FlexBill" /f >nul 2>&1
ping -n 2 127.0.0.1 >nul

reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v FlexBillSoft /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\FlexBillSoft" /f >nul 2>&1

set "VBS=%TEMP%\flexbill_unlink.vbs"
> "%VBS%" echo Set sh = CreateObject("WScript.Shell") : Set fs = CreateObject("Scripting.FileSystemObject")
>>"%VBS%" echo On Error Resume Next
>>"%VBS%" echo fs.DeleteFile sh.SpecialFolders("Desktop") ^& "\FlexBillSoft.lnk", True
>>"%VBS%" echo fs.DeleteFolder sh.SpecialFolders("Programs") ^& "\FlexBillSoft", True
cscript //nologo "%VBS%" >nul 2>&1
del "%VBS%" >nul 2>&1

cd /d "%TEMP%"
if exist "%DEST%" rmdir /s /q "%DEST%"

echo.
echo   FlexBillSoft has been removed.
echo   (Log files in %APPDATA%\FlexBillSoft were kept. Delete that folder if you like.)
echo.
pause
(goto) 2>nul & del "%~f0"
