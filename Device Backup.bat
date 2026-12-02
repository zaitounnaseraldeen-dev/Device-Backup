@echo off
setlocal EnableExtensions EnableDelayedExpansion

title USB Backup Utility V2
color 0A

:: ==========================================
::          USB BACKUP UTILITY V2
:: ==========================================

:: Get the exact folder where this BAT file is located
set "SCRIPT_DIR=%~dp0"

:: Get the drive letter where this BAT file is located
set "THIS_DRIVE=%~d0"

:: Backup folder will always be created next to this BAT file
set "BACKUP_ROOT=%SCRIPT_DIR%Backup"

echo.
echo ==========================================
echo           USB BACKUP UTILITY V2
echo ==========================================
echo.
echo Script Location:
echo %SCRIPT_DIR%
echo.
echo Backup Location:
echo %BACKUP_ROOT%
echo.

if not exist "%SCRIPT_DIR%" (
    echo [ERROR] Script directory was not found.
    pause
    exit /b 1
)

echo Select backup type:
echo.
echo [1] Desktop
echo [2] Documents
echo [3] Downloads
echo [4] Videos
echo [5] All User Folders
echo [6] All User Folders + Other Drives
echo [0] Exit
echo.

set /p "CHOICE=Enter your choice: "

if "%CHOICE%"=="0" exit /b 0
if "%CHOICE%"=="1" goto BACKUP_DESKTOP
if "%CHOICE%"=="2" goto BACKUP_DOCUMENTS
if "%CHOICE%"=="3" goto BACKUP_DOWNLOADS
if "%CHOICE%"=="4" goto BACKUP_VIDEOS
if "%CHOICE%"=="5" goto BACKUP_USER
if "%CHOICE%"=="6" goto BACKUP_ALL

echo.
echo [ERROR] Invalid choice.
pause
exit /b 1


:: ==========================================
:: CREATE BACKUP FOLDER
:: ==========================================

:START_BACKUP

for /f "tokens=1-3 delims=/ " %%a in ("%date%") do (
    set "DATE_FOLDER=%%c-%%b-%%a"
)

set "TIME_FOLDER=%time:~0,2%-%time:~3,2%-%time:~6,2%"
set "TIME_FOLDER=%TIME_FOLDER: =0%"

set "BACKUP_FOLDER=%BACKUP_ROOT%\Backup_%DATE_FOLDER%_%TIME_FOLDER%"

mkdir "%BACKUP_FOLDER%" >nul 2>&1

if not exist "%BACKUP_FOLDER%\" (
    echo.
    echo [ERROR] Failed to create backup folder.
    pause
    exit /b 1
)

set "LOG_FILE=%BACKUP_FOLDER%\backup.log"

echo ========================================== > "%LOG_FILE%"
echo USB Backup Utility V2 >> "%LOG_FILE%"
echo Script Location: %SCRIPT_DIR% >> "%LOG_FILE%"
echo Backup started: %date% %time% >> "%LOG_FILE%"
echo ========================================== >> "%LOG_FILE%"
echo. >> "%LOG_FILE%"

echo.
echo Backup folder created:
echo %BACKUP_FOLDER%
echo.

goto :eof


:: ==========================================
:: DESKTOP
:: ==========================================

:BACKUP_DESKTOP

call :START_BACKUP
call :COPY_FOLDER "%USERPROFILE%\Desktop" "%BACKUP_FOLDER%\Desktop" "Desktop"
goto FINISH


:: ==========================================
:: DOCUMENTS
:: ==========================================

:BACKUP_DOCUMENTS

call :START_BACKUP
call :COPY_FOLDER "%USERPROFILE%\Documents" "%BACKUP_FOLDER%\Documents" "Documents"
goto FINISH


:: ==========================================
:: DOWNLOADS
:: ==========================================

:BACKUP_DOWNLOADS

call :START_BACKUP
call :COPY_FOLDER "%USERPROFILE%\Downloads" "%BACKUP_FOLDER%\Downloads" "Downloads"
goto FINISH


:: ==========================================
:: VIDEOS
:: ==========================================

:BACKUP_VIDEOS

call :START_BACKUP
call :COPY_FOLDER "%USERPROFILE%\Videos" "%BACKUP_FOLDER%\Videos" "Videos"
goto FINISH


:: ==========================================
:: ALL USER FOLDERS
:: ==========================================

:BACKUP_USER

call :START_BACKUP

call :COPY_FOLDER "%USERPROFILE%\Desktop" "%BACKUP_FOLDER%\Desktop" "Desktop"
call :COPY_FOLDER "%USERPROFILE%\Documents" "%BACKUP_FOLDER%\Documents" "Documents"
call :COPY_FOLDER "%USERPROFILE%\Downloads" "%BACKUP_FOLDER%\Downloads" "Downloads"
call :COPY_FOLDER "%USERPROFILE%\Videos" "%BACKUP_FOLDER%\Videos" "Videos"

goto FINISH


:: ==========================================
:: ALL USER FOLDERS + OTHER DRIVES
:: ==========================================

:BACKUP_ALL

call :START_BACKUP

call :COPY_FOLDER "%USERPROFILE%\Desktop" "%BACKUP_FOLDER%\Desktop" "Desktop"
call :COPY_FOLDER "%USERPROFILE%\Documents" "%BACKUP_FOLDER%\Documents" "Documents"
call :COPY_FOLDER "%USERPROFILE%\Downloads" "%BACKUP_FOLDER%\Downloads" "Downloads"
call :COPY_FOLDER "%USERPROFILE%\Videos" "%BACKUP_FOLDER%\Videos" "Videos"

echo.
set /p "OTHER_DRIVES=Do you want to backup other drives? [Y/N]: "

if /I not "%OTHER_DRIVES%"=="Y" goto FINISH

for %%D in (D E F G H I J K L M N O P Q R S T U V W X Y Z) do (

    if /I not "%%D:"=="%THIS_DRIVE%" (

        if exist "%%D:\" (
            echo.
            echo [*] Backing up drive %%D:\
            call :COPY_DRIVE "%%D:"
        )

    )

)

goto FINISH


:: ==========================================
:: COPY USER FOLDER
:: ==========================================

:COPY_FOLDER

set "SOURCE=%~1"
set "DEST=%~2"
set "NAME=%~3"

echo.
echo [*] Backing up %NAME%...
echo [*] Source: %SOURCE%
echo [*] Destination: %DEST%

if not exist "%SOURCE%\" (
    echo [!] Folder does not exist.
    echo [ERROR] %NAME%: Folder does not exist. >> "%LOG_FILE%"
    goto :eof
)

mkdir "%DEST%" >nul 2>&1

xcopy "%SOURCE%\*" "%DEST%\" /E /I /H /C /Y >nul

if errorlevel 1 (
    echo [!] Failed to backup %NAME%.
    echo [ERROR] %NAME%: Backup failed. >> "%LOG_FILE%"
) else (
    echo [+] %NAME% backed up successfully.
    echo [OK] %NAME%: Backup completed successfully. >> "%LOG_FILE%"
)

goto :eof


:: ==========================================
:: COPY OTHER DRIVE
:: ==========================================

:COPY_DRIVE

set "DRIVE=%~1"
set "DRIVE_NAME=%DRIVE::=%"

mkdir "%BACKUP_FOLDER%\Other_Drives\%DRIVE_NAME%" >nul 2>&1

echo [*] Backing up %DRIVE%\ ...
echo [*] %DRIVE%: Backup started. >> "%LOG_FILE%"

xcopy "%DRIVE%\*" "%BACKUP_FOLDER%\Other_Drives\%DRIVE_NAME%\" /E /I /H /C /Y >nul

if errorlevel 1 (
    echo [!] Failed to backup %DRIVE%.
    echo [ERROR] %DRIVE%: Backup failed. >> "%LOG_FILE%"
) else (
    echo [+] %DRIVE% backed up successfully.
    echo [OK] %DRIVE%: Backup completed successfully. >> "%LOG_FILE%"
)

goto :eof


:: ==========================================
:: FINISH
:: ==========================================

:FINISH

echo.
echo ==========================================
echo             BACKUP FINISHED
echo ==========================================
echo.
echo Backup saved to:
echo %BACKUP_FOLDER%
echo.
echo Log file:
echo %LOG_FILE%
echo.
echo Press any key to exit...
pause >nul

endlocal
exit /b 0