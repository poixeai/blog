---
title: "英伟达开源 C-RADIOv5：652M 和 86M 两个视觉编码器，同时蒸馏 SigLIP2、DINOv3、SAM 和 Depth Anything 3（12 月 28 日）"
pubDatetime: 2026-12-29T15:25:00Z
modDatetime: 2026-12-29T15:25:00Z
description: "英伟达 2026 年 12 月 28 日在 Hugging Face 发布 C-RADIOv5：C-RADIOv5-H（ViT-H/16，652M 主干）与 C-RADIOv5-B（ViT-B/16，86M），一个主干蒸馏四个老师、四个适配头，还带 captioner、RADSeg 分割和 SAM 掩码；许可为 NVIDIA Open Model License。真正的坑是 torch.hub 默认档现在换成了大杯。"
tags: [nvidia, vision-encoder, open-weights, image-embeddings, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/nvidia-c-radiov5-cover.png"
---

![NVlabs/RADIO 的 GitHub 仓库页面，最新提交为 C-RADIOv5 release](../../../assets/images/blog/nvidia-c-radiov5-cover.png)

*发布第二天早上的 NVlabs/RADIO 仓库：最新提交是「C-RADIOv5 release (#193)」，约 2.0k star。作者截图，2026-12-29。*

英伟达 RADIO 团队 **12 月 28 日**在 Hugging Face 放出了 **C-RADIOv5**，同一天 18:37 UTC 把配套的 [PR #193](https://github.com/NVlabs/RADIO/pull/193) 合进了 NVlabs/RADIO 仓库。两个权重：`nvidia/C-RADIOv5-H` 和 `nvidia/C-RADIOv5-B`，许可都是 NVIDIA Open Model License，模型卡写着商用、非商用都可用。

思路是「一个视觉编码器顶四个专家」：以前要同时跑 CLIP 类向量、分割模型、深度模型，现在跑一个 ViT，按需换适配头。

## 两个尺寸

| | C-RADIOv5-H | C-RADIOv5-B |
| :--- | ---: | ---: |
| 主干 | ViT-H/16，宽 1280，8 个 register | ViT-B/16，宽 768，NaViT 原生分辨率 |
| 主干参数 | 651,644,160 | 85,651,968 |
| torch.hub 权重总参数 | 958,322,480 | 265,010,480 |
| caption 解码器 | 172,043,520 | 105,874,176 |
| SAM 解码器（neck、prompt encoder、mask decoder） | 4,983,088 | 4,983,088 |
| 训练分辨率 | 每边约 2192 px 以内 | 每图 16,384 patch / 每边 2048 px |

两张模型卡都写明图像边长取 16 px 的整数倍，而且 max_resolution 并不强制。老师是同一组：SigLIP2 so400m NaFlex、DINOv3-7B、SAM ViT-H、Depth Anything 3 Mono-Large，每个老师一个适配头。B 是从 H 蒸馏出来的，最后一个训练阶段加了 10% OCR 数据（街景文字，加上印刷体、手写、弧形、WordArt 词块），跑了 100 个 epoch。

![nvidia/C-RADIOv5-H 模型卡：652M 主干、四个老师、四个适配头、NVIDIA Open Model License](../../../assets/images/blog/nvidia-c-radiov5-2.png)

*Hugging Face 上的 nvidia/C-RADIOv5-H 模型卡（2026-12-29）：652M 主干（651,644,160）、四个老师、四个适配头和许可标签。作者截图。*

## 除了向量还带什么

走 `torch.hub` 能拿到 `AutoModel` 没有的三样：

- `radio_captioner`：整图/区域描述、短语定位、检测、区域描述、人体关键点（每人 19 个），`segmentation=True` 时每个框还能给一张掩码；
- `radseg_model`：RADSeg 开放词表语义分割，输出逐像素类别概率；
- 四个适配头：`siglip2`（1152 维）、`dino_v3_7b`（4096 维）、`sam`（1280 维 patch 特征）、`da3`（4096 维，Depth Anything 3 Mono-Large 第 4、11、17、23 层各 1024 维）。

主干输出是 1280 维的 summary 向量 + 1280 维的 patch 向量，可以当特征喂给下游分类器，也可以接进 VLM。

## 三个坑

**1. 默认档换成了大杯。** PR #193 把 `c-radio_v5-h` 注册成新的 torch.hub 默认入口，`c-radio_v5-b` 作为小杯。任何不锁版本的 `torch.hub.load('NVlabs/RADIO', 'radio_model')`，现在会拉 958M 参数的权重（`c-radio_v5-h_half.safetensors`，2.53 GB），而不是 86M 主干的那个（`c-radio_v5-b_half.safetensors`，0.89 GB）。在乎体积就显式锁版本。

**2. Hugging Face 那条路做不了文本。** `AutoModel` 给的是主干 + 四个适配头，但 HF 的 `siglip2` 适配头里**没有** SigLIP2 的文本塔——那 707,782,896 个参数要从 `google/siglip2-so400m-patch16-naflex` 单独加载。零样本分类、RADSeg、caption 都必须走 `torch.hub`。深度输出同理：`da3` 适配头只出特征，Depth Anything 3 的深度头（Apache 2.0）没有一起发。

**3. 旧的 torch.hub 缓存不认识这个模型。** 模型卡自己提醒：C-RADIOv5 之前缓存的 checkout 里没有 `c-radio_v5-h` 入口，也没有 RADSeg 和 captioner，要传一次 `force_reload=True`。另外需要装 `safetensors`，captioner 第一次跑还会去 Hugging Face 下 Mistral-7B-v0.1 的分词器。

```python
import torch
# 只需一次：force_reload 拉取 C-RADIOv5 之后的代码
model = torch.hub.load('NVlabs/RADIO', 'radio_model', version='c-radio_v5-h',
                       progress=True, skip_validation=True, force_reload=True)
model.cuda().eval()
# 要用 86M 主干就锁 version='c-radio_v5-b'
```

许可也要看一眼：这是 NVIDIA Open Model License，不是 Apache 2.0 或 MIT。模型卡标注两个权重都可用于商用，而 torch.hub 权重里 Meta 的 SAM ViT-H mask 解码器是 Apache 2.0、Mistral 分词器是单独加载的。

## 想要 API 的话

截至 2026 年 12 月 29 日，Poixe AI 的 `/v1/models` 有 **188 个模型 ID**，里面没有任何 embedding 或视觉编码器模型，文档索引里也没有 embeddings 端点。所以 RADIO 只能自己跑；也没有可租的托管端点，Hugging Face 模型卡上的 Inference Providers 面板写的是「This model isn't deployed」。

如果你要的其实是「给图片写说明 / 打标签」而不是 1280 维向量，先用视觉对话模型更划算。假设 1,000 张图、每张约 1,000 输入 Token + 100 输出 Token，合计 110 万 Token：Poixe 8 折下用 `gemini-3.7-flash`（$0.60/$3.00 每百万）大约 **$0.90**，用 `gemini-4-hydrogen`（$1.20/$6.00）大约 **$1.80**。向量检索、开放词表掩码、深度这类需求，而且量上来以后，自己拥有 86M 主干才划得来——前提是 GPU 已经付过钱。图片输入按 Token 计费的实测见[中转接口图片输入 Token 成本](/blog/posts/zh/image-input-token-cost-relay-test/)。

## 参考来源

- [nvidia/C-RADIOv5-H 模型卡](https://huggingface.co/nvidia/C-RADIOv5-H) 与 [nvidia/C-RADIOv5-B](https://huggingface.co/nvidia/C-RADIOv5-B)，2026-12-29 读取（发布日期 12/28/2026、参数表、许可、用法片段）
- [NVlabs/RADIO PR #193「C-RADIOv5 release」](https://github.com/NVlabs/RADIO/pull/193)，2026-12-28 18:37 UTC 合入
- GitHub API：`NVlabs/RADIO` 2,023 star、75 fork、58 个 open issue，2026-12-29
- [NVIDIA Open Model License Agreement](https://developer.download.nvidia.com/licenses/nvidia-open-model-license-agreement-june-2024.pdf)
- `https://api.poixe.com/v1/models`（188 个 ID）与 `https://docs.poixe.com/llms.txt`，2026-12-29
