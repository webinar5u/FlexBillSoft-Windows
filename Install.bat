@echo off
REM ==================================================================
REM  FlexBillSoft - Windows setup  (Windows 7 SP1 / 8 / 8.1 / 10 / 11)
REM  Installs for the current Windows user. No administrator rights.
REM ==================================================================
setlocal EnableExtensions
cd /d "%~dp0"
title FlexBillSoft - Setup

set "APPVER=2.5.0"
set "DEST=%LOCALAPPDATA%\FlexBillSoft"
if "%LOCALAPPDATA%"=="" set "DEST=%USERPROFILE%\AppData\Local\FlexBillSoft"
set "EXE=%DEST%\FlexBillSoft.exe"
set "URL=http://127.0.0.1:17777/"

echo.
echo   ==================================================
echo      FlexBillSoft %APPVER%  -  Billing ^& Receipt Printing
echo      Printer: Real Pros 80mm (ESC/POS)
echo   ==================================================
echo.

REM ---- 0. Must be run from an unzipped folder -------------------------
if not exist "FlexBillSoft.exe" goto :notunzipped
if not exist "www\index.html" goto :notunzipped

REM ---- 1. .NET Framework 4.x -----------------------------------------
set "NETOK="
reg query "HKLM\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full" /v Install >nul 2>&1 && set "NETOK=1"
if not defined NETOK reg query "HKLM\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Client" /v Install >nul 2>&1 && set "NETOK=1"
if not defined NETOK (
  echo [X] .NET Framework 4 is not installed on this PC.
  echo     Windows 7: install ".NET Framework 4.8", restart the PC,
  echo     then run Install.bat again. Opening the download page...
  start "" "https://dotnet.microsoft.com/download/dotnet-framework/net48"
  echo.
  pause
  exit /b 1
)
echo [OK] .NET Framework 4 found

REM ---- 2. Browser (Internet Explorer cannot run FlexBillSoft) -------------
set "BROWSER="
for %%B in (chrome.exe msedge.exe firefox.exe) do (
  if not defined BROWSER reg query "HKCU\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\%%B" >nul 2>&1 && set "BROWSER=%%B"
  if not defined BROWSER reg query "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\%%B" >nul 2>&1 && set "BROWSER=%%B"
)
if not defined BROWSER if exist "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" set "BROWSER=msedge.exe"
if not defined BROWSER if exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" set "BROWSER=chrome.exe"
if not defined BROWSER if exist "%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe" set "BROWSER=chrome.exe"
if defined BROWSER (
  echo [OK] Browser found: %BROWSER%
) else (
  echo [!] Chrome, Edge or Firefox was not found.
  echo     FlexBillSoft needs one of them. Internet Explorer will NOT work.
  echo     Windows 7: install Google Chrome 109 or Firefox ESR 115.
  echo     Setup will continue - install a browser afterwards.
)

REM ---- 3. Stop an older copy ------------------------------------------
taskkill /im FlexBillSoft.exe /f >nul 2>&1
taskkill /im FlexBillPrintAgent.exe /f >nul 2>&1

REM ---- 3b. Upgrade from the earlier name "Flex Bill" --------------------
REM Settings and bills are kept: they live in the online database and in the
REM browser profile for http://127.0.0.1:17777, which does not change.
taskkill /im FlexBill.exe /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v FlexBill /f >nul 2>&1
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\FlexBill" /f >nul 2>&1
if exist "%LOCALAPPDATA%\FlexBill\FlexBill.exe" rmdir /s /q "%LOCALAPPDATA%\FlexBill" >nul 2>&1
ping -n 2 127.0.0.1 >nul

REM ---- 4. Copy files ----------------------------------------------------
if not exist "%DEST%" mkdir "%DEST%"
if exist "%DEST%\www" rmdir /s /q "%DEST%\www"
copy /y "FlexBillSoft.exe" "%DEST%\" >nul || goto :copyfail
copy /y "FlexBillSoft.exe.config" "%DEST%\" >nul
copy /y "FlexBillSoft.ico" "%DEST%\" >nul
copy /y "Uninstall.bat" "%DEST%\" >nul
copy /y "README.txt" "%DEST%\" >nul
xcopy "www" "%DEST%\www\" /e /i /y /q >nul || goto :copyfail
REM Clear the "downloaded from the internet" mark so Windows doesn't block the program.
type nul > "%DEST%\FlexBillSoft.exe:Zone.Identifier" 2>nul
echo [OK] Installed to %DEST%

REM ---- 5. Start with Windows ------------------------------------------
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v FlexBillSoft /t REG_SZ /d "\"%EXE%\" --silent" /f >nul
REM remove the old stand-alone print agent if it was installed
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v FlexBillPrintAgent /f >nul 2>&1
echo [OK] FlexBillSoft will start automatically with Windows

REM ---- 6. Shortcuts (VBScript works on every Windows version) -----------
set "VBS=%TEMP%\flexbill_shortcuts.vbs"
> "%VBS%" echo Set sh = CreateObject("WScript.Shell")
>>"%VBS%" echo Set fs = CreateObject("Scripting.FileSystemObject")
>>"%VBS%" echo exe = "%EXE%" : dest = "%DEST%"
>>"%VBS%" echo On Error Resume Next
>>"%VBS%" echo fs.DeleteFile sh.SpecialFolders("Desktop") ^& "\Flex Bill.lnk", True
>>"%VBS%" echo fs.DeleteFolder sh.SpecialFolders("Programs") ^& "\Flex Bill", True
>>"%VBS%" echo On Error GoTo 0
>>"%VBS%" echo progs = sh.SpecialFolders("Programs") ^& "\FlexBillSoft"
>>"%VBS%" echo If Not fs.FolderExists(progs) Then fs.CreateFolder(progs)
>>"%VBS%" echo For Each f In Array(sh.SpecialFolders("Desktop") ^& "\FlexBillSoft.lnk", progs ^& "\FlexBillSoft.lnk")
>>"%VBS%" echo   Set s = sh.CreateShortcut(f) : s.TargetPath = exe : s.Arguments = "--open"
>>"%VBS%" echo   s.WorkingDirectory = dest : s.IconLocation = exe ^& ",0" : s.Description = "FlexBillSoft billing software" : s.Save
>>"%VBS%" echo Next
>>"%VBS%" echo Set s = sh.CreateShortcut(progs ^& "\Uninstall FlexBillSoft.lnk")
>>"%VBS%" echo s.TargetPath = dest ^& "\Uninstall.bat" : s.WorkingDirectory = dest : s.IconLocation = "shell32.dll,31" : s.Save
cscript //nologo "%VBS%" >nul 2>&1 && echo [OK] Desktop and Start menu shortcuts "FlexBillSoft" created
del "%VBS%" >nul 2>&1
if exist "%USERPROFILE%\Desktop\Flex Bill AI.url" del "%USERPROFILE%\Desktop\Flex Bill AI.url" >nul 2>&1

REM ---- 7. Programs and Features entry (per user) ---------------------
set "ARP=HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\FlexBillSoft"
reg add "%ARP%" /v DisplayName /t REG_SZ /d "FlexBillSoft" /f >nul
reg add "%ARP%" /v DisplayVersion /t REG_SZ /d "%APPVER%" /f >nul
reg add "%ARP%" /v Publisher /t REG_SZ /d "FlexBillSoft (flexbillsoft.com)" /f >nul
reg add "%ARP%" /v URLInfoAbout /t REG_SZ /d "https://flexbillsoft.com" /f >nul
reg add "%ARP%" /v HelpLink /t REG_SZ /d "https://flexbillsoft.com" /f >nul
reg add "%ARP%" /v DisplayIcon /t REG_SZ /d "%EXE%" /f >nul
reg add "%ARP%" /v InstallLocation /t REG_SZ /d "%DEST%" /f >nul
reg add "%ARP%" /v UninstallString /t REG_SZ /d "\"%DEST%\Uninstall.bat\"" /f >nul
reg add "%ARP%" /v NoModify /t REG_DWORD /d 1 /f >nul
reg add "%ARP%" /v NoRepair /t REG_DWORD /d 1 /f >nul
reg add "%ARP%" /v EstimatedSize /t REG_DWORD /d 3000 /f >nul
echo [OK] Added to Programs and Features

REM ---- 8. Printer check --------------------------------------------------
echo.
echo Printers installed in Windows:
set "PLIST=%TEMP%\flexbill_printers.txt"
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-WmiObject Win32_Printer | ForEach-Object { $_.Name }" > "%PLIST%" 2>nul
set "PSIZE=0"
if exist "%PLIST%" for %%A in ("%PLIST%") do set "PSIZE=%%~zA"
if not "%PSIZE%"=="0" goto :haveprinters
wmic printer get name 2>nul | more +1 > "%PLIST%"
:haveprinters
for /f "usebackq delims=" %%P in ("%PLIST%") do echo     %%P
findstr /i /c:"Real Pros" "%PLIST%" >nul 2>&1
if errorlevel 1 (
  echo.
  echo [!] No printer named "Real Pros" was found.
  echo     Install the Real Pros driver, then rename the 80mm printer to
  echo     "Real Pros" in Control Panel ^> Devices and Printers - or pick
  echo     your printer later in FlexBillSoft ^> Print Queue ^> Receipt Printer.
) else (
  echo [OK] "Real Pros" printer found
)
del "%PLIST%" >nul 2>&1

REM ---- 9. Launch ----------------------------------------------------------
start "" "%EXE%" --open
echo.
echo  ==================================================================
echo   Setup complete!
echo    - FlexBillSoft is opening in its own window.
echo    - Next time, use the "FlexBillSoft" icon on the desktop.
echo    - A blue receipt icon near the clock means it is running.
echo      Right-click it ^> "Print test receipt" to check the printer.
echo    - FlexBillSoft needs an internet connection for your bills data.
echo    - Help and updates: flexbillsoft.com
echo  ==================================================================
echo.
pause
exit /b 0

:notunzipped
echo [X] Please UNZIP the FlexBillSoft setup first.
echo     Right-click FlexBillSoft-Windows.zip ^> "Extract All...", open the
echo     extracted folder and double-click Install.bat there.
echo.
pause
exit /b 1

:copyfail
echo [X] Could not copy files to %DEST%
echo     Close FlexBillSoft if it is open and run Install.bat again.
echo.
pause
exit /b 1
