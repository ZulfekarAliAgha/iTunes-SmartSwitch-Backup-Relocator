@echo off
mode con: cols=85 lines=45
setlocal EnableExtensions EnableDelayedExpansion
title iTunes + SmartSwitch Backup Relocator v0.79 [Installer]
color 0F

:: ===================================================================
::                   _____ _____ __    _____ __    __
::                  |__   |  |  |  |  |  _  |  |  |  |
::                  |   __|  |  |  |__|     |  |__|  |
::                  |_____|_____|_____|__|__|_____|__|
::
:: PROJECT: iTunes + SmartSwitch Backup Relocator
:: VERSION: v0.79 by Zulali 12/12/2026
:: ===================================================================

:: Auto-elevate to Administrator
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

cd /d "%~dp0"
for /f %%A in ('"prompt $H &echo on &for %%B in (1) do rem"') do set "BS=%%A"

:WARNING_SCREEN
cls
echo ===================================================================
echo                           WARNING MESSAGE
echo ===================================================================
echo.
echo   Please close Apple iTunes, Apple Devices and Samsung Smart Switch
echo   before continuing. Backup folders cannot be safely modified while
echo   any of them is open.
echo.
echo   Any existing backups will remain preserved in their original
echo   location(s) on the C: drive.
echo.
echo   Any detected existing backup folder will be renamed to:
echo   Backup_C_Drive for Apple iTunes and for Apple Devices or 
echo   SmartSwitch_C_Drive for Samsung Smart Switch. This is required to 
echo   create the new backup location using a folder junction.
echo.
echo   (Note: Auto-increments e.g. Backup_C_Drive_2 or
echo   SmartSwitch_C_Drive_2 if the target rename folder already exists.)
echo.
echo ===================================================================
<nul set /p "=%BS%  Press any key to continue . . . "
:: Scan installed apps while the user reads the warning screen
call :DETECT_APPS
call :READ_KEY
echo.
if "%KEY%"=="ESC" exit /b
goto :MAIN_MENU

:MAIN_MENU
cls
call :HEADER
echo   [1] Apple iTunes                                   %ITUNES_TAG%
echo.
echo   [2] Apple Devices                                  %DEVICES_TAG%
echo.
echo   [3] Samsung Smart Switch                           %SAMSUNG_TAG%
echo.
echo   [4] All Detected Applications
echo.
if "%ANY_FOUND%"=="0" (
    echo   No supported backup apps installed.
    echo.
    echo ===================================================================
    <nul set /p "=%BS%  Press any key to exit . . . "
    call :READ_KEY
    echo.
    exit /b
)
echo   [ESC] Exit
echo.
echo   Note: Please close all backup apps before continuing.
echo.
echo ===================================================================

:MENU_KEY
call :READ_KEY
if "%KEY%"=="ESC" exit /b
if "%KEY%"=="1" if "%ITUNES_FOUND%"=="1" set "SELECTED_MODE=ITUNES" & goto :DRIVE_SELECT
if "%KEY%"=="2" if "%DEVICES_FOUND%"=="1" set "SELECTED_MODE=DEVICES" & goto :DRIVE_SELECT
if "%KEY%"=="3" if "%SAMSUNG_FOUND%"=="1" set "SELECTED_MODE=SAMSUNG" & goto :DRIVE_SELECT
if "%KEY%"=="4" if "%ANY_FOUND%"=="1" set "SELECTED_MODE=ALL" & goto :DRIVE_SELECT
goto :MENU_KEY

:DRIVE_SELECT
call :SCAN_DRIVES
cls
call :HEADER
echo   Select a drive for your phone backups.
echo.
if %DRIVE_COUNT% equ 0 goto :NO_DRIVES

for /L %%i in (1,1,%DRIVE_COUNT%) do echo   !DRIVE_LINE_%%i!
echo.
echo   [ESC] Back
echo.
echo ===================================================================

:DRIVE_KEY
call :READ_KEY
if "%KEY%"=="ESC" goto :MAIN_MENU
for /L %%i in (1,1,%DRIVE_COUNT%) do (
    if "%KEY%"=="%%i" set "TARGET_DRIVE=!DRIVE_LETTER_%%i!" & goto :INSTALL_RUN
)
goto :DRIVE_KEY

:NO_DRIVES
echo   No secondary drives ^(D: - Z:^) found on this PC.
echo.
echo   [ESC] Back
echo.
echo ===================================================================

:NO_DRIVE_KEY
call :READ_KEY
if "%KEY%"=="ESC" goto :MAIN_MENU
goto :NO_DRIVE_KEY

:INSTALL_RUN
cls
call :HEADER
echo   Preserving existing backups and creating new folder junctions...
echo.

set "PRESERVED_LIST="
set "CREATED_COUNT=0"

if "%SELECTED_MODE%"=="ITUNES"  if "%ITUNES_FOUND%"=="1"  call :PROCESS_APP "Apple iTunes" "%ITUNES_TYPE%" "%ITUNES_PATH%" "%TARGET_DRIVE%:\Phone Backups\Apple\Backups" "Backup_C_Drive"
if "%SELECTED_MODE%"=="DEVICES" if "%DEVICES_FOUND%"=="1" call :PROCESS_APP "Apple Devices" "%DEVICES_TYPE%" "%DEVICES_PATH%" "%TARGET_DRIVE%:\Phone Backups\Apple\Backups" "Backup_C_Drive"
if "%SELECTED_MODE%"=="SAMSUNG" if "%SAMSUNG_FOUND%"=="1" call :PROCESS_APP "Samsung Smart Switch" "%SAMSUNG_TYPE%" "%SAMSUNG_PATH%" "%TARGET_DRIVE%:\Phone Backups\Samsung\Backups" "SmartSwitch_C_Drive"
if "%SELECTED_MODE%"=="ALL"     if "%ANY_FOUND%"=="1"     call :PROCESS_ALL

if defined PRESERVED_LIST (
    echo   Existing Backups: Preserved
    for %%P in (%PRESERVED_LIST%) do echo   %%~P
    echo.
)

if %CREATED_COUNT% gtr 0 (
    echo   Folder Junctions: Created
) else (
    echo   Folder Junctions: None Created
)
echo.
echo   Installation sequence completed.
echo.
echo ===================================================================
<nul set /p "=%BS%  Press any key to exit . . . "
call :READ_KEY
echo.
exit /b

:: ----------------------------------------------------------------------------
:: SUBROUTINES
:: ----------------------------------------------------------------------------

:HEADER
echo ===================================================================
echo                   _____ _____ __    _____ __    __
echo                  ^|__   ^|  ^|  ^|  ^|  ^|  _  ^|  ^|  ^|  ^|
echo                  ^|   __^|  ^|  ^|  ^|__^|     ^|  ^|__^|  ^|
echo                  ^|_____^|_____^|_____^|__^|__^|_____^|__^|
echo.
echo   iTunes + SmartSwitch Backup Relocator v0.79 by Zulali 12/12/2026
echo.
echo ===================================================================
echo                        RELOCATOR INSTALLATION
echo ===================================================================
echo.
exit /b

:DETECT_APPS
set "ITUNES_FOUND=0"
set "ITUNES_TYPE=Microsoft Store"
set "ITUNES_PATH=%USERPROFILE%\Apple\MobileSync\Backup"
set "ITUNES_TAG=[Not Detected]"

set "DEVICES_FOUND=0"
set "DEVICES_TYPE=Microsoft Store"
set "DEVICES_PATH=%USERPROFILE%\Apple\MobileSync\Backup"
set "DEVICES_TAG=[Not Detected]"

set "SAMSUNG_FOUND=0"
set "SAMSUNG_TYPE=Website (EXE)"
set "SAMSUNG_PATH=%USERPROFILE%\Documents\Samsung\SmartSwitch"
set "SAMSUNG_TAG=[Not Detected]"

:: Check Microsoft Store packages without parentheses inside FOR /F
for /f "usebackq delims=" %%P in (`powershell.exe -NoProfile -Command "Get-AppxPackage | Select-Object -ExpandProperty Name" 2^>nul`) do (
    if /i "%%P"=="AppleInc.iTunes" (
        set "ITUNES_FOUND=1"
        set "ITUNES_TYPE=Microsoft Store"
        set "ITUNES_PATH=%USERPROFILE%\Apple\MobileSync\Backup"
        set "ITUNES_TAG=    [Detected]"
    )
    if /i "%%P"=="AppleInc.AppleDevices" (
        set "DEVICES_FOUND=1"
        set "DEVICES_TYPE=Microsoft Store"
        set "DEVICES_PATH=%USERPROFILE%\Apple\MobileSync\Backup"
        set "DEVICES_TAG=    [Detected]"
    )
    echo %%P | findstr /i "SmartSwitch" >nul && (
        set "SAMSUNG_FOUND=1"
        set "SAMSUNG_TYPE=Microsoft Store"
        set "SAMSUNG_PATH=%USERPROFILE%\AppData\Roaming\Samsung\SmartSwitchPCtoPC"
        set "SAMSUNG_TAG=    [Detected]"
    )
)

:: Check traditional EXE installations only (ignore leftover backup folders)
if "%ITUNES_FOUND%"=="0" (
    if exist "%ProgramFiles%\iTunes\iTunes.exe" set "ITUNES_FOUND=1"
    if exist "%ProgramFiles(x86)%\iTunes\iTunes.exe" set "ITUNES_FOUND=1"
    if "!ITUNES_FOUND!"=="1" (
        set "ITUNES_TYPE=Apple Website (EXE)"
        set "ITUNES_PATH=%USERPROFILE%\AppData\Roaming\Apple Computer\MobileSync\Backup"
        set "ITUNES_TAG=    [Detected]"
    )
)

if "%SAMSUNG_FOUND%"=="0" (
    if exist "%ProgramFiles(x86)%\Samsung\Smart Switch PC\SmartSwitchPC.exe" set "SAMSUNG_FOUND=1"
    if exist "%ProgramFiles%\Samsung\Smart Switch PC\SmartSwitchPC.exe" set "SAMSUNG_FOUND=1"
    if "!SAMSUNG_FOUND!"=="1" (
        set "SAMSUNG_TYPE=Website (EXE)"
        set "SAMSUNG_PATH=%USERPROFILE%\Documents\Samsung\SmartSwitch"
        set "SAMSUNG_TAG=    [Detected]"
    )
)

set "ANY_FOUND=0"
if "%ITUNES_FOUND%"=="1" set "ANY_FOUND=1"
if "%DEVICES_FOUND%"=="1" set "ANY_FOUND=1"
if "%SAMSUNG_FOUND%"=="1" set "ANY_FOUND=1"
exit /b

:SCAN_DRIVES
set "DRIVE_COUNT=0"
for %%D in (D E F G H I J K L M N O P Q R S T U V W X Y Z) do (
    if exist "%%D:\" (
        set "FREE_GB="
        for /f "usebackq delims=" %%G in (`powershell.exe -NoProfile -Command "[math]::Round((Get-PSDrive -Name '%%D').Free / 1GB, 0)" 2^>nul`) do set "FREE_GB=%%G"
        if defined FREE_GB (
            if !DRIVE_COUNT! lss 9 (
                set /a DRIVE_COUNT+=1
                set "DRIVE_LETTER_!DRIVE_COUNT!=%%D"
                set "PAD=                                       "
                if !FREE_GB! geq 10   set "PAD=                                      "
                if !FREE_GB! geq 100  set "PAD=                                     "
                if !FREE_GB! geq 1000 set "PAD=                                    "
                set "DRIVE_LINE_!DRIVE_COUNT!=[!DRIVE_COUNT!] %%D:\Phone Backups\!PAD!Free Space: !FREE_GB! GB"
            )
        )
    )
)
exit /b

:PROCESS_ALL
if "%ITUNES_FOUND%"=="1" call :PROCESS_APP "Apple iTunes" "%ITUNES_TYPE%" "%ITUNES_PATH%" "%TARGET_DRIVE%:\Phone Backups\Apple\Backups" "Backup_C_Drive"
if "%DEVICES_FOUND%"=="1" (
    if "%ITUNES_FOUND%"=="0" (
        call :PROCESS_APP "Apple Devices" "%DEVICES_TYPE%" "%DEVICES_PATH%" "%TARGET_DRIVE%:\Phone Backups\Apple\Backups" "Backup_C_Drive"
    ) else if /i not "%DEVICES_PATH%"=="%ITUNES_PATH%" (
        call :PROCESS_APP "Apple Devices" "%DEVICES_TYPE%" "%DEVICES_PATH%" "%TARGET_DRIVE%:\Phone Backups\Apple\Backups" "Backup_C_Drive"
    )
)
if "%SAMSUNG_FOUND%"=="1" call :PROCESS_APP "Samsung Smart Switch" "%SAMSUNG_TYPE%" "%SAMSUNG_PATH%" "%TARGET_DRIVE%:\Phone Backups\Samsung\Backups" "SmartSwitch_C_Drive"
exit /b

:PROCESS_APP
set "APP_NAME=%~1"
set "APP_TYPE=%~2"
set "SRC_PATH=%~3"
set "DST_PATH=%~4"
set "RENAME_BASE=%~5"

echo   %APP_NAME% Installation Detected.
if /i "%APP_NAME%"=="Apple iTunes" (
    echo   -----------------------------------
) else if /i "%APP_NAME%"=="Samsung Smart Switch" (
    echo   -------------------------------------------
) else (
    echo   ------------------------------------
)
echo   Installation Type:
echo   %APP_TYPE%
echo.
echo   Current Backup Location:
echo   %SRC_PATH%
echo.
echo   New Backup Location:
echo   %DST_PATH%
echo.

for %%D in ("%SRC_PATH%") do set "SRC_PARENT=%%~dpD"
if "%SRC_PARENT:~-1%"=="\" set "SRC_PARENT=%SRC_PARENT:~0,-1%"
if not exist "%SRC_PARENT%" mkdir "%SRC_PARENT%" >nul 2>&1

if exist "%SRC_PATH%" (
    set "IS_JUNCTION=False"
    for /f "usebackq delims=" %%R in (`powershell.exe -NoProfile -Command "$i=Get-Item -LiteralPath '%SRC_PATH%' -Force; $i.Attributes -band 1024" 2^>nul`) do (
        if not "%%R"=="0" set "IS_JUNCTION=True"
    )
    if /i "!IS_JUNCTION!"=="True" (
        rmdir "%SRC_PATH%" >nul 2>&1
    ) else (
        set "NEW_NAME=%RENAME_BASE%"
        if exist "%SRC_PARENT%\!NEW_NAME!" (
            set "IDX=2"
            :FIND_FREE_NAME
            if exist "%SRC_PARENT%\%RENAME_BASE%_!IDX!" (
                set /a IDX+=1
                goto :FIND_FREE_NAME
            )
            set "NEW_NAME=%RENAME_BASE%_!IDX!"
        )
        ren "%SRC_PATH%" "!NEW_NAME!" >nul 2>&1
        if exist "%SRC_PARENT%\!NEW_NAME!" set "PRESERVED_LIST=!PRESERVED_LIST! "%SRC_PARENT%\!NEW_NAME!""
    )
)

if not exist "%DST_PATH%" mkdir "%DST_PATH%" >nul 2>&1

mklink /J "%SRC_PATH%" "%DST_PATH%" >nul 2>&1
if %errorlevel% equ 0 (
    set /a CREATED_COUNT+=1
    echo   Folder Junction:
    echo   %SRC_PATH%
    echo   +---
    echo   %DST_PATH%
) else (
    echo   Folder Junction:
    echo   Failed to create junction. Close open apps and retry.
)
echo.
echo.
exit /b

:READ_KEY
set "KEY="
for /f "usebackq delims=" %%K in (`powershell.exe -NoProfile -Command "$ign=@(16,160,161,17,162,163,18,164,165); do { $k=[System.Console]::ReadKey($true) } while ($ign -contains [int]$k.Key); if ($k.Key -eq 27) { 'ESC' } else { $k.KeyChar }" 2^>nul`) do (
    set "KEY=%%K"
)
exit /b
