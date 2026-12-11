==================================================================
  FLEXBILLSOFT 2.5  -  Billing and Thermal Receipt Printing
  Windows 7 SP1 / 8 / 8.1 / 10 / 11
  Receipt printer: Real Pros, 80mm paper, ESC/POS
  Official website: flexbillsoft.com
==================================================================

WHAT IS IN THIS FOLDER
  Install.bat               One-click setup. No administrator rights needed.
  Uninstall.bat             Removes FlexBillSoft (also in Programs and Features).
  FlexBillSoft.exe          FlexBillSoft program: runs the app on this PC and
                            prints receipts straight to the thermal printer.
  FlexBillSoft.exe.config   Tells Windows to use .NET Framework 4.
  FlexBillSoft.ico          Program icon.
  www\                      The FlexBillSoft app itself.
  source\                   Program source + build.bat (optional rebuild).


BEFORE YOU START - WHAT EACH PC NEEDS
  Windows 10 / 11 : nothing extra (Edge and .NET 4.8 are built in).
  Windows 7 SP1   : 1. .NET Framework 4.8  (free, from Microsoft)
                    2. Google Chrome 109 or Firefox ESR 115
                       (the last versions made for Windows 7).
                       Internet Explorer can NOT run FlexBillSoft.
  All PCs         : an internet connection. Your bills, customers and
                    payments are kept in your FlexBillSoft online database,
                    so every PC you install on sees the same data.


STEP 1 - INSTALL THE PRINTER IN WINDOWS
  1. Connect the Real Pros printer by USB and switch it on.
  2. Install the driver that came with the printer (CD / vendor site).
     No driver? Use Windows' own "Generic / Text Only" driver:
       Control Panel > Devices and Printers > Add a printer >
       "The printer that I want isn't listed" > Add a local printer >
       port USB001 > Manufacturer "Generic" > "Generic / Text Only".
  3. Rename the printer to exactly:   Real Pros
       Right-click the printer > Printer properties > General tab.
     (Another name also works - choose it inside FlexBillSoft later.)


STEP 2 - INSTALL FLEXBILLSOFT
  1. Right-click FlexBillSoft-Windows.zip > "Extract All..." > Extract.
     (Do not run Install.bat from inside the zip.)
  2. Open the extracted folder and double-click Install.bat.
     If Windows shows "Windows protected your PC" or a security
     warning, click "More info" > "Run anyway" (or "Run").
  3. Setup will:
       - copy FlexBillSoft to  %LOCALAPPDATA%\FlexBillSoft
       - start it automatically with Windows
       - add a "FlexBillSoft" icon on the desktop and in the Start menu
       - add FlexBillSoft to Programs and Features
       - check your browser, .NET and printers
       - open FlexBillSoft in its own window


STEP 3 - FIRST RUN
  1. In FlexBillSoft open  Print Queue  (left menu).
  2. Receipt Printer:
       Connection        : USB (Print Agent)
       Windows printer   : Real Pros
       Paper width       : 80mm
       Characters/line   : 48  (choose 42 if the right edge is cut off)
  3. Click "Test Print". Then open any bill and click "Print Receipt".


DAILY USE
  - Double-click the "FlexBillSoft" desktop icon. It opens like a normal
    program window (Chrome/Edge app mode).
  - The blue receipt icon near the clock means FlexBillSoft is running.
    Right-click it for: Open FlexBillSoft, Print test receipt, printers,
    Start with Windows on/off, log file, Exit.


OTHER PRINTER CONNECTIONS (Print Queue > Receipt Printer)
  LAN / Wi-Fi    : enter the printer IP address, port 9100.
  COM / Bluetooth: pair the printer in Windows, then choose its
                   "Outgoing" COM port (Device Manager > Ports).
  Browser print  : uses the normal Windows print dialog. Choose
                   Real Pros, paper 80mm, margins None.


TROUBLESHOOTING
  Window is blank / does not open
      Install Chrome (Windows 7: Chrome 109) or Edge, then use the
      desktop icon again. Address of the app: http://127.0.0.1:17777
  "The FlexBillSoft agent stopped"
      Start menu > FlexBillSoft > FlexBillSoft   (starts it again).
  "Printer 'Real Pros' is not installed"
      Rename the printer, or pick the right one in Print Queue.
  Nothing prints / job stuck
      Open the printer queue (tray icon > Open printer folder). Make
      sure the printer is not Offline or Paused, and has paper.
  Strange symbols or Chinese characters
      Printer properties > Advanced > untick "Enable advanced printing
      features", or use the "Generic / Text Only" driver.
  Paper is not cut
      Your model may have no cutter: untick "Auto-cut paper".
  Data does not load
      Check the internet connection.
  Port 17777 is used by another program
      Close that program, or contact support.
  Log file
      %APPDATA%\FlexBillSoft\agent.log  (tray icon > Open log file)


UNINSTALL
  Start menu > FlexBillSoft > Uninstall FlexBillSoft
  or Control Panel > Programs and Features > FlexBillSoft > Uninstall.
  Your bills are not deleted (they are in the online database).


HELP AND UPDATES
  flexbillsoft.com
