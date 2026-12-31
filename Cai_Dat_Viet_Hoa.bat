@echo off
setlocal EnableDelayedExpansion
title CAI DAT VA GO BO VIET HOA SCAVLAND v0.9.23-r1 - By Diiexe

if /i not "%~1"=="--no-elevate" (
    net session >nul 2>&1
    if errorlevel 1 (
        echo [THONG BAO] Dang mo bang quyen Administrator...
        powershell -NoProfile -Command "Start-Process cmd.exe -ArgumentList '/c \"\"%~f0\"\"' -Verb RunAs"
        exit /b 0
    )
)

cd /d "%~dp0"

:MENU
set "MOD_SRC="
if exist "%~dp0files\Mods\ScavlandVietHoa\mod.json" set "MOD_SRC=%~dp0files\Mods\ScavlandVietHoa"
if exist "%~dp0src\mod_source\Mods\ScavlandVietHoa\mod.json" set "MOD_SRC=%~dp0src\mod_source\Mods\ScavlandVietHoa"
if exist "%~dp0..\src\mod_source\Mods\ScavlandVietHoa\mod.json" set "MOD_SRC=%~dp0..\src\mod_source\Mods\ScavlandVietHoa"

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
echo        VIET HOA SCAVLAND v0.9.23-r1  ^|  Game ho tro: Steam v0.9.23
echo       Co che: Native Content Mod (Khong sua bat ky tep goc nao)
echo   [FREE 100%%] Ban dich chia se MIEN PHI 100%% boi Diiexe.
echo   Neu ban phai tra tien mua o bat ky dau thi ban da bi lua dao.
echo ========================================================================
echo.
echo   1. Cai dat ban Viet Hoa vao game
echo   2. Go bo Viet Hoa (Xoa sach mod, khoi phuc nguyen ban)
echo   0. Thoat
echo.
echo ========================================================================
set "CHOICE="
set /p "CHOICE=Nhap lua chon cua ban (1, 2, 0) [Mac dinh la 1]: "

if not defined CHOICE set "CHOICE=1"
if "!CHOICE!"=="0" exit /b 0
if "!CHOICE!"=="1" goto CHON_CAI_DAT
if "!CHOICE!"=="2" goto CHON_GO_BO
goto MENU

:CHON_CAI_DAT
call :DETECT_GAME
if "!USER_CANCEL!"=="1" goto MENU
goto DO_INSTALL

:CHON_GO_BO
call :DETECT_GAME
if "!USER_CANCEL!"=="1" goto MENU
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
echo.
echo ------------------------------------------------------------------------
echo [OK] Da tu dong tim thay thu muc game Scavland tai:
echo      !DETECTED_PATH!
echo ------------------------------------------------------------------------
echo - Nhan Enter de dung thu muc nay.
echo - Hoac nhap 'B' de mo cua so chon file Scavland.exe.
echo - Hoac nhap 'M' / Copy va Dan duong dan thu muc khac vao day.
echo - Hoac nhap '0' de quay lai Menu.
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
echo - Hoac nhap '0' de quay lai Menu.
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

if exist "!CLEAN_PATH!\Scavland_Data\ScriptingAssemblies.json" (
    echo.
    echo ========================================================================
    echo [CANH BAO] Thu muc nay la ban Scavland UNITY CU (truoc v0.9.x).
    echo Ban Viet Hoa v0.9.23-r1 danh cho ban Steam moi (v0.9.23+).
    echo Vui long cap nhat game tren Steam hoac dung ban Viet Hoa v2.0.0 cu.
    echo ========================================================================
    echo.
    pause
    goto MANUAL_INPUT
)

echo.
echo ========================================================================
echo [LOI] Khong tim thay tep shadow.json tai:
echo       !CLEAN_PATH!
echo Vui long kiem tra lai duong dan thu muc chua Scavland.exe.
echo ========================================================================
echo.
pause
goto MANUAL_INPUT


:DO_INSTALL
echo.
echo ========================================================================
echo DANG TIEN HANH CAI DAT VAO:
echo !GAME_DIR!
echo ========================================================================

del /f /q "!GAME_DIR!\.perm_test.tmp" >nul 2>&1
echo test > "!GAME_DIR!\.perm_test.tmp" 2>nul
if not exist "!GAME_DIR!\.perm_test.tmp" (
    echo.
    echo [LOI] Khong co quyen ghi vao thu muc game nay.
    echo Hay nhap chuot phai vao Cai_Dat_Viet_Hoa.bat va chon "Run as Administrator".
    echo.
    pause
    goto MENU
)
del /f /q "!GAME_DIR!\.perm_test.tmp" >nul 2>&1

if not defined MOD_SRC (
    echo.
    echo ========================================================================
    echo [LOI] Khong tim thay du lieu mod tai files\Mods\ScavlandVietHoa.
    echo       Vui long giai nen day du goi .zip truoc khi chay script.
    echo ========================================================================
    echo.
    pause
    goto MENU
)

echo [1/3] Dang kiem tra tuong thich phien ban game...
if not exist "!GAME_DIR!\content\2\Content.pak" (
    echo [LOI] Khong tim thay content\2\Content.pak. Thu muc game khong hop le.
    pause
    goto MENU
)
echo [OK] Phat hien Scavland hop le.

echo [2/3] Dang kiem tra ban Viet Hoa cu...
if not exist "!GAME_DIR!\Mods" mkdir "!GAME_DIR!\Mods"
if not exist "!GAME_DIR!\Mods\ScavlandVietHoa" (
    echo [OK] Chua cai ban Viet Hoa truoc do.
    goto SKIP_REINSTALL
)
echo.
echo ------------------------------------------------------------------------
echo [THONG BAO] Phat hien ban Viet Hoa DA DUOC CAI DAT tai thu muc nay.
echo - Nhap 'Y' de cai de (xoa ban cu va cai moi lai).
echo - Nhap 'N' hoac Enter de huy va quay lai Menu.
echo ------------------------------------------------------------------------
set "REINSTALL_CONFIRM="
set /p "REINSTALL_CONFIRM=Ban co muon cai de khong (Y/N) [Mac dinh N]: "
if /i not "!REINSTALL_CONFIRM!"=="Y" (
    echo [THONG BAO] Da huy cai de. Quay lai Menu...
    pause
    goto MENU
)
rmdir /S /Q "!GAME_DIR!\Mods\ScavlandVietHoa"
if exist "!GAME_DIR!\Mods\backup_goc" rmdir /S /Q "!GAME_DIR!\Mods\backup_goc"
echo [OK] Da xoa sach ban cu, dang cai moi lai...
:SKIP_REINSTALL

echo [3/3] Dang chep goi Viet Hoa v0.9.23-r1 vao Mods\ScavlandVietHoa...
xcopy /E /I /Y /Q "!MOD_SRC!" "!GAME_DIR!\Mods\ScavlandVietHoa" >nul
if not exist "!GAME_DIR!\Mods\ScavlandVietHoa\mod.json" (
    echo [LOI] Chep du lieu mod that bai. Vui long thu lai.
    pause
    goto MENU
)

echo.
echo ========================================================================
echo [HOAN TAT] Da cai dat Viet Hoa Scavland v0.9.23-r1 thanh cong.
echo            Thuc hien boi: Diiexe (https://github.com/diiexe)
echo ========================================================================
echo.
pause
goto MENU

:DO_UNINSTALL
echo.
echo ========================================================================
echo DANG GO BO VIET HOA TAI:
echo !GAME_DIR!
echo ========================================================================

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
goto MENU
