@echo off
title Zil Sistemi - Masaustu Kisayolu Olustur
cd /d "%~dp0"
set "ZIL_DIR=%~dp0"

if not exist "zil-baslat.bat" (
    echo [HATA] zil-baslat.bat bulunamadi! Bu dosyayi zil klasorunun icinden calistirin.
    pause & exit /b 1
)
if not exist "zil.ico" (
    echo [HATA] zil.ico bulunamadi! Simge dosyasi zil klasorunde olmali.
    pause & exit /b 1
)

:: Masaustune "Zil Sistemi" kisayolu olusturur (simge: zil.ico). OneDrive masaustu de desteklenir.
powershell -NoProfile -NonInteractive -Command "$d=[Environment]::GetFolderPath('Desktop'); $s=(New-Object -ComObject WScript.Shell).CreateShortcut($d+'\Zil Sistemi.lnk'); $s.TargetPath=$env:ZIL_DIR+'zil-baslat.bat'; $s.WorkingDirectory=$env:ZIL_DIR; $s.IconLocation=$env:ZIL_DIR+'zil.ico'; $s.WindowStyle=7; $s.Description='Zil Sistemi'; $s.Save(); Write-Host ('Kisayol olusturuldu: '+$d+'\Zil Sistemi.lnk')"
if errorlevel 1 (
    echo [HATA] Kisayol olusturulamadi.
    pause & exit /b 1
)
echo.
echo Masaustundeki "Zil Sistemi" simgesine cift tiklayarak programi baslatabilirsiniz.
echo (Bu zil klasorunu baska yere tasirsaniz bu dosyayi yeniden calistirin.)
timeout /t 5 >nul
