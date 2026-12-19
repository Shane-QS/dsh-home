@echo off
chcp 936 >nul
setlocal enabledelayedexpansion

set "APP=%LOCALAPPDATA%\Programs\antigravity\Antigravity.exe"
set "PORTS=10808 10809 10810 7890 7897"
set "PORT="
set "PROBEONLY="
if /i "%~1"=="--probe-only" set "PROBEONLY=1"

echo ============================================
echo   启动 Antigravity（走本地代理）
echo ============================================
echo.

if not exist "%APP%" (
    echo [错误] 找不到 Antigravity.exe：%APP%
    echo.
    pause
    exit /b 1
)

rem ---- 0. 单实例检查：已在运行时启动参数会被忽略 ----
if not defined PROBEONLY (
    tasklist /fi "imagename eq Antigravity.exe" 2>nul | findstr /i "Antigravity.exe" >nul
    if not errorlevel 1 (
        echo [提示] 检测到 Antigravity 已在运行。
        echo        Electron 是单实例的，此时再启动不会再读新的代理参数。
        echo        请先完全退出（含托盘图标），再运行本脚本。
        echo.
        pause
        exit /b 1
    )
)

rem ---- 1. 端口探测：监听之外还要真实连通性校验 ----
echo [1/4] 探测本地代理端口并校验连通性...
for %%P in (%PORTS%) do (
    if not defined PORT (
        netstat -ano | findstr /c:"127.0.0.1:%%P " | findstr /i "LISTENING" >nul 2>&1
        if not errorlevel 1 (
            curl.exe -x http://127.0.0.1:%%P -s -o NUL --max-time 6 https://www.gstatic.com/generate_204
            if not errorlevel 1 (
                set "PORT=%%P"
                echo        端口 %%P：监听中，代理连通性正常
            ) else (
                echo        端口 %%P：在监听但代理不通，跳过
            )
        )
    )
)

if not defined PORT (
    echo.
    echo [错误] 没有可用的本地代理端口，请先启动 v2rayN 并确认已连接。
    echo        已尝试：%PORTS%
    echo.
    pause
    exit /b 1
)

if not "!PORT!"=="10808" if not "!PORT!"=="10809" if not "!PORT!"=="10810" (
    echo        [提示] 命中的不是 v2rayN 默认端口，可能来自其他代理工具，请确认。
)

echo.
echo [2/4] 设置代理环境变量（仅本进程有效，不影响系统）
set "HTTP_PROXY=http://127.0.0.1:!PORT!"
set "HTTPS_PROXY=http://127.0.0.1:!PORT!"
set "ALL_PROXY=http://127.0.0.1:!PORT!"
set "NO_PROXY=localhost,127.0.0.1,::1,192.168.0.0/16,10.0.0.0/8,172.16.0.0/12"
set "http_proxy=!HTTP_PROXY!"
set "https_proxy=!HTTPS_PROXY!"
set "all_proxy=!ALL_PROXY!"
set "no_proxy=!NO_PROXY!"

echo        HTTP_PROXY  = !HTTP_PROXY!
echo        HTTPS_PROXY = !HTTPS_PROXY!
echo        NO_PROXY    = !NO_PROXY!
echo.

rem ---- 3. 外网连通性与延迟 ----
echo [3/4] 测试外网连通性与延迟...
where curl.exe >nul 2>&1
if errorlevel 1 (
    echo        [跳过] 系统没有 curl.exe
) else (
    curl.exe -x "!HTTP_PROXY!" -s -o NUL --max-time 8 -w "        google.com  -> HTTP %%{http_code}  耗时 %%{time_total}s" https://www.google.com/generate_204
    echo.
    curl.exe -x "!HTTP_PROXY!" -s -o NUL --max-time 8 -w "        github.com  -> HTTP %%{http_code}  耗时 %%{time_total}s" https://github.com
    echo.
)
echo.

if defined PROBEONLY (
    echo [探测模式] 已完成检查，不启动 Antigravity。
    exit /b 0
)

rem ---- 4. 脱离控制台启动，否则应用日志会占据本窗口导致不自动关闭 ----
echo [4/4] 正在启动 Antigravity...
powershell -NoProfile -WindowStyle Hidden -Command "Start-Process -FilePath $env:APP -ArgumentList '--proxy-server=http://127.0.0.1:!PORT!'"
ping -n 6 127.0.0.1 >nul

tasklist /fi "imagename eq Antigravity.exe" 2>nul | findstr /i "Antigravity.exe" >nul
if errorlevel 1 (
    echo        [警告] 5 秒内未检测到 Antigravity 进程；若窗口已弹出请忽略此行。
) else (
    echo        已启动，代理参数：--proxy-server=http://127.0.0.1:!PORT!
)

echo.
echo 完成。本窗口 3 秒后自动关闭。
ping -n 4 127.0.0.1 >nul
exit /b 0