@echo off
chcp 936 >nul
setlocal enabledelayedexpansion
title Antigravity 更新后搬回 D 盘

set "SRC=%LOCALAPPDATA%\Programs\antigravity"
set "DST=D:\Apps\AI\Antigravity"
set "PACK=D:\Apps\AI\antigravity-zh\pkg\antigravity汉化包"

echo ============================================
echo   Antigravity 更新后搬回 D 盘
echo ============================================
echo.

if not exist "%PACK%\win启动\配套程序\node.exe" (
    echo [错误] 找不到汉化包：%PACK%
    echo        汉化包被移动或删除了，请把它放回原位置再运行。
    echo.
    pause
    exit /b 1
)

rem ---- 1. 是否已经是联接 ----
fsutil reparsepoint query "%SRC%" >nul 2>&1
if not errorlevel 1 (
    echo [跳过搬移] C 盘已经是目录联接，程序本体就在 D 盘。
    goto :hanhua
)

if not exist "%SRC%\Antigravity.exe" (
    echo [错误] 找不到 %SRC%\Antigravity.exe
    echo        可能尚未安装或安装位置异常。
    echo.
    pause
    exit /b 1
)

rem ---- 2. 必须完全退出 ----
tasklist /fi "imagename eq Antigravity.exe" 2>nul | findstr /i "Antigravity.exe" >nul
if not errorlevel 1 (
    echo [请先退出] 检测到 Antigravity 正在运行。
    echo             请保存工作后完全退出（含托盘图标），再双击本脚本。
    echo.
    pause
    exit /b 1
)

rem ---- 3. 清掉 D 盘旧版本，把新版本搬过去 ----
echo [1/4] 清理 D 盘旧版本...
if exist "%DST%" rd /s /q "%DST%" >nul 2>&1
if exist "%DST%" (
    echo [错误] 无法删除 %DST%，可能有进程占用。
    echo.
    pause
    exit /b 1
)

echo [2/4] 搬移新版本到 D 盘（约 600 MB）...
robocopy "%SRC%" "%DST%" /MOVE /E /R:1 /W:1 /NFL /NDL /NJH /NJS >nul
if not exist "%DST%\Antigravity.exe" (
    echo [错误] 搬移失败，C 盘原文件可能已被移动。
    echo        请重新安装 Antigravity 后再运行本脚本。
    echo.
    pause
    exit /b 1
)
if exist "%SRC%" rd /s /q "%SRC%" >nul 2>&1

rem ---- 4. 重建联接 ----
echo [3/4] 重建目录联接...
mklink /J "%SRC%" "%DST%" >nul
fsutil reparsepoint query "%SRC%" >nul 2>&1
if errorlevel 1 (
    echo [错误] 目录联接创建失败。
    echo.
    pause
    exit /b 1
)

rem ---- 5. 修正注册表安装位置 ----
echo [4/4] 更新注册表安装位置...
powershell -NoProfile -Command "$k=Get-ChildItem 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall' | ForEach-Object { Get-ItemProperty $_.PSPath } | Where-Object { $_.DisplayName -like 'Antigravity*' }; if($k){ Set-ItemProperty -Path $k.PSPath -Name InstallLocation -Value 'D:\Apps\AI\Antigravity' }" >nul 2>&1
echo        完成。

:hanhua
echo.
echo 正在应用汉化并启动（约 40 秒）...
set "AGY_LANGUAGE_PACK=%PACK%\语言包"
set "AGY_SILENT_LAUNCH=1"
"%PACK%\win启动\配套程序\node.exe" "%PACK%\语言包\核心程序\scripts\start-local.mjs" start
if errorlevel 1 (
    echo.
    echo [提示] 汉化步骤返回异常，可直接双击“启动Antigravity走代理.cmd”打开客户端。
)

echo.
echo ============================================
echo   完成。程序位置：%DST%
echo ============================================
pause
exit /b 0