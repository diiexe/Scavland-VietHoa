@echo off
setlocal EnableDelayedExpansion
title GO BO VIET HOA SCAVLAND v0.9.23-r1 - By Diiexe

if /i not "%~1"=="--no-elevate" (
    net session >nul 2>&1
    if errorlevel 1 (
        echo [THONG BAO] Dang mo bang quyen Administrator...
        powershell -NoProfile -Command "Start-Process cmd.exe -ArgumentList '/c \"\"%~f0\"\"' -Verb RunAs"
        exit /b 0
    )
)

cd /d "%~dp0"

cls
echo ========================================================================
echo                    .___.__ .__
echo                  __^| _/^|__^|^|__^|  ____  ___  ___  ____
echo                 / __ ^| ^|  ^|^|  ^|_/ __ \ \  \/  /_/ __ \
echo                / /_/ ^| ^|  ^|^|  ^|\  ___/  ^>    ^< \  ___/
echo                \____ ^| ^|__^|^|__^| \___  ^>/__/\_ \ \___  ^>
echo                     \/              \/       \/     \/
echo                 Thuc hien boi: Diiexe (https://github.com/diiexe)
echo ------------------------------------------------------------------------
echo            GO CAI DAT VIET HOA ^& KHOI PHUC GAME: SCAVLAND
echo   [FREE 100%%] Ban dich chia se MIEN PHI 100%% boi Diiexe.
echo   Neu ban phai tra tien mua o bat ky dau thi ban da bi lua dao.
echo ========================================================================
echo.

call :DETECT_GAME
if "!USER_CANCEL!"=="1" exit /b 0
goto DO_UNINSTALL

:DETECT_GAME
set "USER_CANCEL=0"
set "GAME_DIR="
set "DETECTED_PATH="

for %%P in (
    "C:\Program Files (x86)\Steam\steamapps\common\Scavland"
    "D:\SteamLibrary\steamapps\common\Scavland"
    "E:\SteamLibrary\steamapps\common\Scavland"
    "F:\SteamLibrary\steamapps\common\Scavland"
    "D:\Games\Scavland"
    "%~dp0.."
    "%~dp0"
) do (
    if not defined DETECTED_PATH (
        if exist "%%~P\shadow.json" set "DETECTED_PATH=%%~P"
    )
)

if defined DETECTED_PATH goto FOUND_AUTO
goto MANUAL_INPUT

:FOUND_AUTO
echo ------------------------------------------------------------------------
echo [OK] Da tu dong tim thay thu muc game tai:
echo      !DETECTED_PATH!
echo ------------------------------------------------------------------------
echo - Nhan Enter de GO VIET HOA tai thu muc nay.
echo - Hoac nhap 'B' de mo cua so chon file Scavland.exe.
echo - Hoac nhap 'M' / Copy va Dan duong dan thu muc khac vao day.
echo - Hoac nhap '0' de Huy va Thoat.
set "AUTO_CONFIRM="
set /p "AUTO_CONFIRM=> "
if not defined AUTO_CONFIRM (
    set "GAME_DIR=!DETECTED_PATH!"
    exit /b 0
)
if "!AUTO_CONFIRM!"=="0" (
    set "USER_CANCEL=1"
    exit /b 0
)
if /i "!AUTO_CONFIRM!"=="B" goto BROWSE_EXE
if /i "!AUTO_CONFIRM!"=="M" goto MANUAL_INPUT
set "RAW_PATH=!AUTO_CONFIRM!"
goto VALIDATE_RAW_PATH

:MANUAL_INPUT
echo.
echo ========================================================================
echo - Nhap 'B' de mo cua so chon truc tiep file Scavland.exe (Khuyen dung).
echo - Hoac Copy va Dan duong dan thu muc chua Scavland.exe vao day:
echo   Vi du: C:\Program Files (x86)\Steam\steamapps\common\Scavland
echo   (Tren Steam: Chuot phai Scavland -^> Manage -^> Browse local files)
echo - Hoac nhap '0' de Thoat.
echo ========================================================================
set "RAW_PATH="
set /p "RAW_PATH=Nhap B hoac Dan duong dan: "

if not defined RAW_PATH goto MANUAL_INPUT
if "!RAW_PATH!"=="0" (
    set "USER_CANCEL=1"
    exit /b 0
)
if /i "!RAW_PATH!"=="B" goto BROWSE_EXE
goto VALIDATE_RAW_PATH

:BROWSE_EXE
echo.
echo [THONG BAO] Dang mo cua so chon file Scavland.exe...
set "PICKED_EXE="
for /f "usebackq delims=" %%F in (`powershell -NoProfile -STA -Command "Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.OpenFileDialog; $f.Title = 'Chon file Scavland.exe trong thu muc game'; $f.Filter = 'Scavland.exe|Scavland.exe|Executable (*.exe)|*.exe'; $f.Multiselect = $false; if ($f.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) { Write-Output $f.FileName }"`) do set "PICKED_EXE=%%F"
if not defined PICKED_EXE (
    echo [THONG BAO] Ban da huy chon file.
    goto MANUAL_INPUT
)
set "RAW_PATH=!PICKED_EXE!"

:VALIDATE_RAW_PATH
set "CLEAN_PATH=!RAW_PATH:"=!"
if not defined CLEAN_PATH goto MANUAL_INPUT
:TRIM_LEAD
if "!CLEAN_PATH:~0,1!"==" " (
    set "CLEAN_PATH=!CLEAN_PATH:~1!"
    goto TRIM_LEAD
)
:TRIM_TRAIL
if not defined CLEAN_PATH goto MANUAL_INPUT
if "!CLEAN_PATH:~-1!"==" " (
    set "CLEAN_PATH=!CLEAN_PATH:~0,-1!"
    goto TRIM_TRAIL
)
if "!CLEAN_PATH:~-1!"=="\" (
    set "CLEAN_PATH=!CLEAN_PATH:~0,-1!"
    goto TRIM_TRAIL
)

if exist "!CLEAN_PATH!\shadow.json" (
    set "GAME_DIR=!CLEAN_PATH!"
    exit /b 0
)

set "PARENT_DIR="
for %%I in ("!CLEAN_PATH!") do set "PARENT_DIR=%%~dpI"
if defined PARENT_DIR (
    if "!PARENT_DIR:~-1!"=="\" set "PARENT_DIR=!PARENT_DIR:~0,-1!"
    if exist "!PARENT_DIR!\shadow.json" (
        set "GAME_DIR=!PARENT_DIR!"
        exit /b 0
    )
)

echo.
echo [LOI] Khong tim thay tep shadow.json tai: !CLEAN_PATH!
echo Vui long kiem tra lai duong dan thu muc chua Scavland.exe.
echo.
pause
goto MANUAL_INPUT


:DO_UNINSTALL
echo.
echo ========================================================================
echo DANG GO BO VIET HOA TAI:
echo !GAME_DIR!
echo ========================================================================

del /f /q "!GAME_DIR!\.perm_test.tmp" >nul 2>&1
echo test > "!GAME_DIR!\.perm_test.tmp" 2>nul
if not exist "!GAME_DIR!\.perm_test.tmp" (
    echo [LOI] Khong co quyen ghi/xoa trong thu muc game nay.
    echo Hay nhap chuot phai vao Go_Cai_Dat.bat va chon "Run as Administrator".
    pause
    exit /b 1
)
del /f /q "!GAME_DIR!\.perm_test.tmp" >nul 2>&1

if exist "!GAME_DIR!\Mods\ScavlandVietHoa" (
    rmdir /S /Q "!GAME_DIR!\Mods\ScavlandVietHoa"
    echo [OK] Da xoa sach thu muc Mods\ScavlandVietHoa.
) else (
    echo [THONG BAO] Khong tim thay thu muc Mods\ScavlandVietHoa tai day.
)
if exist "!GAME_DIR!\Mods\backup_goc" (
    rmdir /S /Q "!GAME_DIR!\Mods\backup_goc"
    echo [OK] Da don sach thu muc Mods\backup_goc.
)

echo.
echo ========================================================================
echo [HOAN TAT] Game da duoc khoi phuc ve nguyen ban Tieng Anh 100%%.
echo            Thuc hien boi: Diiexe (https://github.com/diiexe)
echo ========================================================================
echo.
pause
exit /b 0
