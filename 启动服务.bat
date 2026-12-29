@echo off
chcp 65001 >nul
cd /d "%~dp0"
if not exist venv\Scripts\python.exe (
    echo 尚未配置运行环境，请先双击「配置环境.bat」完成一次依赖安装。
    pause
    exit /b 1
)
if not exist cv_detector\weights\classifier_best.pt (
    echo 未检测到分类器权重，正在从 GitHub Release 下载...
    python scripts\download_cv_weights.py
    if errorlevel 1 (
        venv\Scripts\python.exe scripts\download_cv_weights.py
        if errorlevel 1 (
            echo 权重下载失败，请检查网络或从 Release 手动下载 cv-weights.zip。
            pause
            exit /b 1
        )
    )
)
if "%PORT%"=="" set PORT=8080
if "%HOST%"=="" set HOST=127.0.0.1
echo 正在启动本地推理服务（%HOST%:%PORT%）...
echo 浏览器访问： http://127.0.0.1:%PORT%
echo 如需同一局域网其他设备访问，可先执行 set HOST=0.0.0.0 再启动（仅限可信网络）。
echo.
start "" cmd /c "timeout /t 6 >nul && start http://127.0.0.1:%PORT%"
venv\Scripts\python.exe webapp\app.py --host %HOST% --port %PORT%
pause
