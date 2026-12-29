# 地铁隧道病害智能巡检系统（轻量推理与演示版）

[![License: AGPL-3.0](https://img.shields.io/badge/License-AGPL%203.0-blue.svg)](./LICENSE)
[![Release](https://img.shields.io/badge/release-v1.0.0-blue)](https://github.com/Antidote-k/tunnel-defect-inference/releases/tag/v1.0.0)

本仓库是地铁隧道病害巡检系统的**轻量推理与演示版**，面向不需要训练模型、只想在 Windows 电脑或服务器上快速跑通 Web 检测演示的用户。

它与完整工程仓库的分工：

- **本仓库 `tunnel-defect-inference`**：只提供图片、视频、摄像头推理与 CV 权重安装；隐藏并禁用训练接口；Release 附带**已内置权重、解压即可配置运行的便携包**。
- **[`tunnel-defect-inspection`](https://github.com/Antidote-k/tunnel-defect-inspection)**：完整工程与实验训练版，保留数据集分析、TDDNet 微调实验代码和 Codespaces 配置。

> 历史说明：本仓库最初以中文名创建仓库失败，GitHub 将仓库名保留成了单个短横线 `-`，一直处于空仓库状态。2026-12-29 经仓库所有者授权重命名为 `tunnel-defect-inference` 并正式开源。

## 1. 模型与功能

- **后端**：Flask + OpenCV，支持上传图片检测、视频批处理、本地摄像头与 OpenMV 网络流预览。
- **CV 推理后端**：ResNet18 二分类门（判断整张图是否有病害）+ YOLOv8n（8 类病害框定位）。分类门阈值 `0.3118`；YOLO 最高框置信度达到 `0.50` 时也可独立触发定位告警。
- **OOD 画质闸门**：拦截纯黑（过暗）、纯白（过曝）、无纹理纯色、随机噪点输入。被拦截时界面明确显示“无效帧 / 已拦截无效输入”，不把它当成“正常无病害”。
- **8 个细分病害类别**：扣件松动歪斜、扣件断裂、扣件缺失、异物入侵、管线支架松脱、管片破损掉块、裂缝、渗漏水。顺序已与权重文件 `model.names` 核对一致。

![系统首页与模型状态](docs/images/ui-overview.png)

## 2. 最快上手（Windows 零命令行）

### 第一步：下载便携包

打开本仓库 [Releases](https://github.com/Antidote-k/tunnel-defect-inference/releases)，下载：

`tunnel-defect-inference-portable.zip`（约 49 MB，**已包含两个模型权重文件**）

解压到一个普通目录（路径尽量用英文或纯中文，勿放在需要管理员权限的系统目录内）。

### 第二步：准备 Python

安装 Python **3.10~3.13（64 位）**，安装界面务必勾选 **Add python.exe to PATH**。

### 第三步：配置环境（每台电脑只需一次）

双击解压目录里的 **`配置环境.bat`**：

- 自动创建隔离环境 `venv`；
- 优先安装 CPU 版 PyTorch，再安装 Flask、Ultralytics 等依赖；
- 自动校验关键库能正常导入并检查本地权重是否存在（若权重丢失会自动下载）。

> 便携包内置了模型权重，但**第一次安装 Python 依赖仍需联网**，耗时通常为数分钟。完全离线电脑需预先准备离线 wheel 包。

### 第四步：启动与停止

双击 **`启动服务.bat`**，几秒后浏览器自动打开 `http://127.0.0.1:8080`。

- 停止服务：关闭黑色命令窗口或按 `Ctrl + C`。
- 默认仅本机访问（`127.0.0.1`）。如需同一局域网手机/平板访问，先在命令行执行 `set HOST=0.0.0.0` 再运行 `启动服务.bat`；仅限可信局域网，因为权重管理接口没有登录密码。

## 3. 从源码仓库运行

如果你用 `git clone` 获取的是不含 `.pt` 权重的源码仓库：

```bash
python -m venv venv
# Windows 激活：venv\Scripts\activate
pip install torch torchvision --index-url https://download.pytorch.org/whl/cpu
pip install -r requirements.txt
python scripts/download_cv_weights.py
python webapp/app.py --host 127.0.0.1 --port 8080
```

也可在网页右上角点击 **上传权重**，直接选择 Release 里的 `cv-weights.zip`（约 48 MB），安装完成后服务会自动重启加载。

### Docker 运行

```bash
docker build -t tunnel-defect-inference .
docker run --rm -p 8080:8080 tunnel-defect-inference
```

## 4. 测试结果与已知边界

### 指标口径（内部同源核查，非外部测试集）

2026-08-17 对同一来源的 134 张样本（74 张病害、60 张正常）做全量核查：

| 指标 | 结果 | 说明 |
|---|---:|---|
| 病害检出率 | 74 / 74（100%） | 各病害类别最小概率 0.353~0.750，均高于阈值 0.3118 |
| 正常图误报率 | 3 / 60（5.0%） | 3 张误报全部在“设备”子目录；该设备正常子域误报率约 30% |
| 整体准确率 | 131 / 134（97.76%） | 单一来源内部核查，不能当作跨线路/跨设备的外部泛化指标 |

模型策略偏向安全巡检中的“少漏检”，代价是会保留部分正常图片误报。当 YOLO 没有给出高置信定位框而分类门判为病害时，页面画的是**整图告警框并标注“未定位类型”**，不表示整片区域都有病害。

### OOD 画质闸门的范围

2026-12-29 使用发布权重实测：

- 纯黑、纯白、中灰纯色、固定随机种子噪点均被拦截在分类器之外；端到端 `POST /api/detect/image` 返回 HTTP 200、`invalid_frame=true`。
- **有规则纹理的非隧道图像仍可能通过闸门**。本次测试中的一张合成线条图未被标为无效帧，反而得到 0.7505 的分类概率并触发整图告警。因此请向模型输入真实的隧道/轨道/设备画面，不要把普通非隧道场景测试结果误读为模型病害识别能力。

![无效帧拦截效果](docs/images/ui-ood-guard.png)

训练数据集未公开，因此仓库本身不包含训练集图片；上文的历史全量核查指标引用自项目内部核查记录，当前环境无法对未挂载的数据集重跑全量 134 图。

## 5. 测试与目录

```bash
python -m unittest discover -s tests -v
```

```text
.
├── webapp/                  # Flask 路由、前端页面和 JS/CSS（APP_MODE=lite）
├── cv_detector/             # ResNet18 门控 + YOLOv8n 定位逻辑与阈值配置
├── models/                  # TDDNet/TLCNet 备用模型定义（仅 import 兼容，lite 不要求其权重）
├── scripts/download_cv_weights.py
├── tests/test_repo.py
├── 配置环境.bat / 启动服务.bat
├── 使用说明.md
└── docs/
```

## 6. 安全与许可证

- 默认监听 `127.0.0.1`；训练接口在轻量版中返回 HTTP 403 禁用。
- 权重 ZIP 安装具备路径穿越、符号链接、解压炸弹限制与白名单文件复制；URL 下载拦截内网、回环和云元数据地址并检查重定向。
- 代码许可证：[AGPL-3.0](./LICENSE)（因直接集成 Ultralytics YOLOv8）。第三方组件说明见 [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md)。
- Release 附带的模型权重供学习、研究与竞赛演示使用；商用或对外收费托管前，请确认团队与训练数据的授权范围。
