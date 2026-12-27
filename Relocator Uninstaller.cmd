@echo off
mode con: cols=85 lines=45
setlocal EnableExtensions EnableDelayedExpansion
title iTunes + SmartSwitch Backup Relocator v0.79 [Uninstaller]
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

set "P1=%USERPROFILE%\Apple\MobileSync\Backup"
set "P2=%USERPROFILE%\AppData\Roaming\Apple Computer\MobileSync\Backup"
set "P3=%USERPROFILE%\AppData\Roaming\Samsung\SmartSwitchPCtoPC"
set "P4=%USERPROFILE%\Documents\Samsung\SmartSwitch"

call :CHECK_JUNCTIONS
if "%FOUND_JUNCTIONS%"=="0" (
    cls
    call :HEADER
    echo   No backup folder junctions found.
    echo.
    echo ===================================================================
    <nul set /p "=%BS%  Press any key to exit . . . "
    call :READ_KEY
    echo.
    exit /b
)

:CONFIRM_UNINSTALL
cls
call :HEADER
echo   Do you want to uninstall backup folder junctions?
echo.
echo   [Y] Yes
echo.
echo   [N] No
echo.
echo   [ESC] Exit
echo.
echo ===================================================================

:CONFIRM_KEY
call :READ_KEY
if "%KEY%"=="ESC" exit /b
if /i "%KEY%"=="N" exit /b
if /i "%KEY%"=="Y" goto :RUN_UNINSTALL
goto :CONFIRM_KEY

:RUN_UNINSTALL
set "REMOVED_COUNT=0"
set "TARGET_LIST="
set "OLDER_LIST="

:: Remove only paths confirmed as ReparsePoints (junctions); never delete real folders
for %%P in ("%P1%" "%P2%" "%P3%" "%P4%") do (
    if exist "%%~P" (
        set "IS_JUNCTION=False"
        for /f "usebackq delims=" %%R in (`powershell.exe -NoProfile -Command "$i=Get-Item -LiteralPath '%%~P' -Force; $i.Attributes -band 1024" 2^>nul`) do (
            if not "%%R"=="0" set "IS_JUNCTION=True"
        )
        if /i "!IS_JUNCTION!"=="True" (
            set "J_TARGET="
            for /f "usebackq delims=" %%T in (`powershell.exe -NoProfile -Command "(Get-Item -LiteralPath '%%~P' -Force).Target[0]" 2^>nul`) do set "J_TARGET=%%T"
            rmdir "%%~P" >nul 2>&1
            if not exist "%%~P" (
                set /a REMOVED_COUNT+=1
                if defined J_TARGET (
                    echo !TARGET_LIST! | findstr /i /c:"!J_TARGET!" >nul || set "TARGET_LIST=!TARGET_LIST! "!J_TARGET!""
                )
            )
        )
    )
)

:: Record preserved renamed backup folders on C: for summary output
for %%D in (
    "%USERPROFILE%\Apple\MobileSync"
    "%USERPROFILE%\AppData\Roaming\Apple Computer\MobileSync"
    "%USERPROFILE%\AppData\Roaming\Samsung"
    "%USERPROFILE%\Documents\Samsung"
) do (
    if exist "%%~D" (
        for /f "delims=" %%F in ('dir /b /ad "%%~D\Backup_C_Drive*" "%%~D\SmartSwitch_C_Drive*" 2^>nul') do (
            echo !OLDER_LIST! | findstr /i /c:"%%~D\%%F" >nul || set "OLDER_LIST=!OLDER_LIST! "%%~D\%%F""
        )
    )
)

cls
call :HEADER

if %REMOVED_COUNT% equ 0 (
    echo   No backup folder junctions found.
    echo.
    echo ===================================================================
    <nul set /p "=%BS%  Press any key to exit . . . "
    call :READ_KEY
    echo.
    exit /b
)

echo   Preserving existing backups and removing folder junctions...
echo.
if defined TARGET_LIST (
    echo   Existing Backups: Preserved
    for %%T in (%TARGET_LIST%) do (
        echo   %%~T
    )
    echo.
)
if defined OLDER_LIST (
    echo   Older Backups: Preserved ^(if any^)
    for %%O in (%OLDER_LIST%) do (
        echo   %%~O
    )
    echo.
)
echo   Folder Junctions: Removed
echo.
echo   Uninstallation sequence completed.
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
echo                       RELOCATOR UNINSTALLATION
echo ===================================================================
echo.
exit /b

:CHECK_JUNCTIONS
set "FOUND_JUNCTIONS=0"
for %%P in ("%P1%" "%P2%" "%P3%" "%P4%") do (
    if exist "%%~P" (
        for /f "usebackq delims=" %%R in (`powershell.exe -NoProfile -Command "$i=Get-Item -LiteralPath '%%~P' -Force; $i.Attributes -band 1024" 2^>nul`) do (
            if not "%%R"=="0" set /a FOUND_JUNCTIONS+=1
        )
    )
)
exit /b

:READ_KEY
set "KEY="
for /f "usebackq delims=" %%K in (`powershell.exe -NoProfile -Command "$ign=@(16,160,161,17,162,163,18,164,165); do { $k=[System.Console]::ReadKey($true) } while ($ign -contains [int]$k.Key); if ($k.Key -eq 27) { 'ESC' } else { $k.KeyChar }" 2^>nul`) do (
    set "KEY=%%K"
)
exit /b
