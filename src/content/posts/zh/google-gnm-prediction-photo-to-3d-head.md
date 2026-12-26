---
title: "Google 开源 GNM Prediction：一张照片拟合 3D 头部，再转成 68 个 OpenXR 表情权重驱动虚拟形象（2026）"
pubDatetime: 2026-12-26T14:30:00Z
modDatetime: 2026-12-26T14:30:00Z
description: "google/GNM 到 2026 年 12 月 26 日已有 10,051 个 star，Apache 2.0 许可。12 月 17 日仓库新增 GNM Prediction：729 点人脸关键点回归、253 身份 + 383 表情参数的网格回归、JAX 拟合器，以及一个 2.7 MB、把表情映射成 68 个 OpenXR blendshape 的小模型。下面是模型卡上的数字、安装时会踩的坑，以及官方明确说不要拿它做什么。"
tags: [open-weights, google, 3d, openxr, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/google-gnm-prediction-photo-to-3d-head-cover.jpg"
---

![GNM Prediction 官方预告图：人像上叠加拟合出来的 GNM 线框头部网格](../../../assets/images/blog/google-gnm-prediction-photo-to-3d-head-cover.jpg)

*GNM Prediction 官方预告画面，来自 google.github.io/GNM/prediction。*

Google 的 **GNM**（Generative aNthropometric Model，读作 "genome"）仓库在 **2026 年 12 月 26 日查是 10,051 个 star、925 个 fork**（GitHub API 查询），全程 Apache 2.0。最近大家真正在 clone 的是 **GNM Prediction**：**12 月 17 日**加进仓库的感知套件，从一张普通 RGB 照片或单目视频里拟合出 3D 头部，再把拟合结果的表情参数转成 OpenXR `XR_ANDROID_face_tracking` 标准规定的 **68 个 blendshape**——所以输出不只是躺在查看器里，而是能直接驱动虚拟形象。

## 这次到底发了什么

四个可以串起来的组件，除了两个 ViT 预设，其它都小得意外：

| 组件 | 预设 | 输入 | 体积 | 输出 |
|---|---|---|---|---|
| GNM 关键点回归（GLR） | `vit_large` | 448 × 448 人脸裁剪 | ~1.6 GB TFLite | 729 个 2D 关键点 + 每点不确定度 |
| GNM 关键点回归（GLR） | `edge_xxs` | 448 × 448 人脸裁剪 | ~33 MB TFLite | 同样 729 个关键点 + sigmas |
| GNM 网格回归（GMR） | `vit_large` | 252 × 252 人脸裁剪 | ~1.9 GB TFLite | identity（253）、expression（383）、rotations（4×3）、translation（3） |
| Fitter | JAX | 关键点 + GMR 初值 | — | 精修后的头部参数（先验、解剖约束、碰撞惩罚、时序平滑） |
| OpenXR Mapper | TFLite | 383 维表情 | ~2.7 MB | 68 个 [0, 1] 区间的 OpenXR blendshape |

![GNM Prediction 流水线：输入图片或视频 → GLR 关键点 → GMR 初始参数 → Fitter → OpenXR Mapper](../../../assets/images/blog/google-gnm-prediction-photo-to-3d-head-2.png)

*GNM Prediction README 里的官方流水线图。*

真正让这套东西能出研究 notebook 的是那个映射器：它把拟合器输出的 383 个表情值，变成 68 个有名字的通道（`dimpler_l`、`lip_corner_puller_l`、`eyes_closed_l`、舌头那几个通道），能直接绑到 Android XR、Unity、Unreal 或 Blender 的骨骼上。仓库还发了一个 `openxr-avatars-v1` release，里面是四个已经绑好骨骼的 `.glb` 形象，开箱就能拿来驱动。

## 模型卡里 Google 自己给的数字

两张模型卡都在同一套多视角影棚评测集上测：**7,282 段序列、149 位受试者（女 75、男 74）、52,283 帧**，真值是多视角重建的三维结果再投影到二维。

| 模型 | 指标 | 结果 |
|---|---|---|
| GLR large（`vit_large`） | 2D 关键点误差（MPPE），女 / 男 | 1.79 / 1.81 px |
| GLR small（`edge_xxs`） | 2D 关键点误差（MPPE），女 / 男 | 2.36 / 2.40 px |
| GLR large | Monk 肤色 1–10 各档均值 | 1.74 – 2.19 px |
| GMR | 帧级、根对齐的逐顶点平均误差 | 6.00 mm |
| GMR | 中性表情下的 MPVE | 3.06 mm |
| GMR | 2D 投影误差，女 / 男 | 6.72 / 6.81 px |

注意这些是 Google 自己的模型卡、在 Google 自己的评测集上的数字。GNM Prediction 的技术报告现在还写着「coming soon」——已经公开的 arXiv 报告（2607.23687）讲的是 GNM Head，不是这套预测流程——所以映射器和 Fitter 目前还没有第三方评测。公平性切分用的是二元性别、8 个族裔类别和 MST 1–10，卡片自己也写明这些类别「并不能完全代表」真实人群。

## 头部模型本身为什么值得看

GNM Head 是一套 **17,821 个顶点**的拓扑，把皮肤、眼球、上下牙列（含牙龈）和可以动的舌头放在同一个网格里，由 **253 个身份分量、383 个表情分量** 和 4 关节线性混合蒙皮（颈、头、左眼、右眼）驱动。FLAME 这类开放头部模型大多只描述一层皮肤外壳；要做特写说话镜头，牙齿和会动的舌头才是关键。它同时提供 NumPy、JAX、PyTorch、TensorFlow 四种后端，还带语义采样器（`ExpressionSampler` 能直接生成「开心」「惊讶」或两者的混合）。

## 装起来，以及三个会绊人的地方

要求 Python 3.12+（在 3.12 和 3.13 上测过）：

```bash
git clone https://github.com/google/gnm.git
cd gnm
pip install -e ".[predict-all]"

# 单张图片：关键点 → GMR → Fitter，输出 fit.png
python gnm/prediction/examples/fit_gnm_to_image.py --output=fit.png
```

1. **渲染要 LLVM。** 示例用 Mitsuba，跑在 Dr.Jit 的 `llvm_ad_rgb` CPU 后端上。Linux 一般能自动找到系统 LLVM，极简容器要装一份打包好的 LLVM ≥ 15（`libllvm18`）。macOS 要 `brew install llvm` 并导出 `DRJIT_LIBLLVM_PATH`；Windows 上 PyPI 的 drjit/mitsuba wheel 不带 `LLVM-C.dll`，README 让你从 conda-forge 装 `libllvm-c19`。
2. **视频要 `ffmpeg` 在 PATH 里**（`mediapy` 会调用它）。
3. **权重第一次用才下载**，缓存在 `~/.cache/gnm/prediction/`。`vit_large` 的关键点模型加网格模型合计约 3.5 GB；只想走轻量路径就用 `LandmarkModelPreset.EDGE_XXS` 那个 33 MB 的版本。

不想装东西的话，有一个 Colab notebook（`gnm_prediction_demo.ipynb`），还有一个 XR Blocks 的浏览器 demo，带身份和表情滑杆。

## 不只是影棚照片能用

![GNM Prediction 域外示例：一张 2D 卡通插画拟合出的三维头部网格](../../../assets/images/blog/google-gnm-prediction-photo-to-3d-head-3.jpg)

*项目页上的域外示例：一张 2D 卡通插画，拟合结果。*

Google 的项目页把这套拟合器放在明显不在训练分布里的输入上演示：2D 卡通脸、3D 卡通角色、一尊雕像胸像。这些示例没有附逐图误差数字——它们是演示，不是测量——但至少说明优化器并不只认影棚里拍的脸。

## 模型卡明确说不要拿它做什么

- **单人、单帧。** 两个模型都不含多人脸检测器和时序平滑；遇到视频或多人画面，README 要求你自己接检测器和跟踪器。
- **不做身份识别。** 人脸识别、生物特征身份画像、监控都属于「out of scope and unsupported」。
- **不是医疗器械。** 没有临床诊断用途，也没有相关认证。
- **数据来源。** 训练数据是经同意的多视角影棚采集加写实合成渲染；两张卡都做了成员推断攻击测试，称训练数据记忆风险低；并说明预测出的参数「不具备唯一识别性」。

## 如果前面那一步需要模型 API

这套东西没有任何部分跑在 API 后面——GNM 是本地权重，不需要 key。网关能帮上忙的是拟合之前那一步：比如你想让多模态模型先给候选素材写描述、挑出值得花几分钟 CPU 去拟合的帧，`https://api.poixe.com/v1` 是 OpenAI 兼容协议，**2026 年 12 月 26 日** `/v1/models` 返回 **188 个模型 id**，按官方标价 **0.8 折**计费，**$5** 起充。

```bash
curl -sS https://api.poixe.com/v1/models -H "Authorization: Bearer $POIXE_API_KEY"
```

## 结论

GNM Prediction 是一次少见的开源发布：它把两半都给齐了——头部模型（17,821 个顶点，含牙和舌头，Apache 2.0）和转成真实 XR 运行时已认格式的转换器（一个 2.7 MB 的网络，输出 68 个 OpenXR blendshape）。要留神的是数字背后的前提：Google 自己模型卡上的指标很好看，但预测部分的技术报告还没发，目前还没有第三方基准。想用手机拍的视频驱动虚拟形象，可以 clone；需要公开的精度保证，就等技术报告。

## 参考来源

- GitHub 仓库 google/GNM —— 根 README、GNM Prediction README（模型表、安装、运行前提）、GNM Head README（17,821 顶点、253 身份、383 表情、4 关节）：https://github.com/google/GNM
- GitHub API 仓库元数据（10,051 star、925 fork、76 个未关闭 issue；2026-12-26 查）：https://api.github.com/repos/google/GNM
- GitHub API releases（`openxr-avatars-v1`，含 avatar1–4.glb；2026-12-26 查）：https://api.github.com/repos/google/GNM/releases
- GNM Prediction 模型卡 GLR（729 关键点、分档 MPPE、MST 1–10、用途、局限）：https://github.com/google/GNM/blob/main/gnm/prediction/models/cards/glr_head_v4_0.md
- GNM Prediction 模型卡 GMR（253/383 参数、6.00 mm MPVE、3.06 mm 中性表情、局限）：https://github.com/google/GNM/blob/main/gnm/prediction/models/cards/gmr_head_v4_0.md
- GNM 项目页 Prediction（流水线、域外示例、演示视频）：https://google.github.io/GNM/prediction/
- GNM Prediction Colab 演示 notebook：https://colab.research.google.com/github/google/GNM/blob/main/gnm/prediction/demos/gnm_prediction_demo.ipynb
- GNM Head 技术报告 arXiv:2607.23687：https://arxiv.org/abs/2607.23687
- Android Developers，`XR_ANDROID_face_tracking` blendshape 表：https://developer.android.com/develop/xr/jetpack-xr-sdk/arcore/face#blendshape-table
- Poixe AI 实时模型列表（188 个 id，2026-12-26）：https://api.poixe.com/v1/models · 价格页：https://poixe.com/pricing
