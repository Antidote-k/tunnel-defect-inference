@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo ============================================================
echo   地铁隧道病害智能巡检 — 轻量推理版环境配置
echo ============================================================
where python >nul 2>nul
if errorlevel 1 (
    echo [错误] 未检测到 Python。请安装 Python 3.10~3.13（64 位），并勾选 "Add python.exe to PATH"。
    pause
    exit /b 1
)
if not exist venv (
    python -m venv venv
)
echo [1/3] 安装 CPU 版 PyTorch（避免拉取数 GB 的 CUDA 组件）...
venv\Scripts\python.exe -m pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu
if errorlevel 1 goto :fail
echo [2/3] 安装其余依赖...
venv\Scripts\python.exe -m pip install -r requirements.txt
if errorlevel 1 goto :fail
echo [3/3] 校验依赖导入并检查权重...
venv\Scripts\python.exe -c "import torch, torchvision, ultralytics, flask, cv2, numpy, yaml, PIL; print('ALL_IMPORTS_OK')"
if errorlevel 1 goto :fail
if not exist cv_detector\weights\classifier_best.pt (
    echo 本地无权重，正在下载 cv-weights.zip...
    venv\Scripts\python.exe scripts\download_cv_weights.py
    if errorlevel 1 goto :fail
)
echo 配置完成！双击「启动服务.bat」即可打开 http://127.0.0.1:8080
pause
exit /b 0
:fail
echo 配置失败：请检查网络连接后重新双击本脚本。
pause
exit /b 1
