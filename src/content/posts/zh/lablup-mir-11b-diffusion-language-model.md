---
title: "Lablup 开源 mir：韩国首个从零训练的扩散语言模型，11.9B 参数 Apache 2.0，同一份权重三种解码（2026-12-30）"
pubDatetime: 2026-12-30T13:14:00Z
modDatetime: 2026-12-30T13:14:00Z
description: "韩国 AI 基础设施公司 Lablup 于 2026 年 12 月 30 日放出 mir：两个研究预览版扩散语言模型，11.9B 参数、2880 亿 token、64 张 B200 从零训出来，Apache 2.0、Hugging Face 需申请。同一份权重能自回归、块扩散、自投机三种方式解码；官方说代码快 3.4 倍，项目自家推理工具在 Mac 上实测约 2 倍，纯块扩散反而比自回归慢。"
tags: [open-weights, diffusion, lablup, mir, local-llm]
draft: false
ogImage: "../../../assets/images/blog/lablup-mir-11b-diffusion-language-model-cover.png"
---

![mir 字标与 Lablup logo](../../../assets/images/blog/lablup-mir-11b-diffusion-language-model-cover.png)

*Lablup 官方主视觉：mir 这个名字就是「Mask, Imagine, Refine」——先盖住，再同时想好几个 token，然后改对。图源：Lablup 新闻稿，2026-12-30。*

**2026 年 12 月 30 日**，韩国 AI 基础设施公司 Lablup（KOSDAQ: 0147B0，Backend.AI 平台的作者）放出了 **mir**，自称是韩国第一家从零训练扩散语言模型（dLLM）的公司。两个研究预览版加推理代码挂在 Hugging Face 上，**Apache 2.0、需申请授权**：`lablup/MIR-11B-base-preview`（只做完预训练）和 `lablup/MIR-11B-preview`（做过指令微调）。它不是旗舰模型，官方也没这么吹。有意思的地方在于：同一份权重，可以一个 token 一个 token 地写、一块一块地写、或者先打草稿再验证。

## mir 是什么

| | |
|---|---|
| 参数量 | 约 11.9B（模型卡写 11.86B） |
| 预训练 | 约 2880 亿 token（卡上 2877 亿），64 张 NVIDIA B200 |
| 数据配比 | 先以代码为主，再混入含韩语的数据 |
| 架构 | DeepSeek-V4 路线：36 层、隐藏维 4096，压缩注意力交替（CSA 压缩比 4 / HCA 压缩比 128）、滑动窗口 256、流形约束超连接 |
| 分词器 | Qwen3 词表，151,936 个 token，另加一个 `[MASK]`（id 151669） |
| 上下文 | SFT 最多训到 64K；官方建议提示词+输出合计不超过 64K |
| 权重 | Apache 2.0，Hugging Face 需同意条款；BF16 主权重约 24GB，serving 版约 12GB（FFN 用 NVFP4、注意力用 FP8） |
| 语言 | 只有英语和韩语 |

参数、token 数和训练硬件出自 Lablup 新闻稿；层数、压缩比、量化细节来自别人读模型卡的笔记（模型卡本身在授权后面），词表大小、`[MASK]` id 和 `model_type: deepseek_v4` 在推理代码文档里能直接确认。

## 一份权重，三种解码

这才是核心。mir 预训练时同时用了两个目标函数——干净序列上做下一个 token 预测，加噪副本上做掩码去噪——所以推理时换个解码器就行，不用再下一份模型：

| 模式 | 干什么 | 输出 |
|---|---|---|
| `ar`（默认） | 普通自回归解码 | 从左到右的 token |
| `diffusion` | 块扩散：把一块掩码槽填满、修正、提交 | 自己写的答案 |
| `linear_speculative` | 自投机：扩散起草 N 个 token，一次因果前向验证 | 温度 0 时和 `ar` 完全一致 |

两种非自回归模式只支持贪心解码，显式传非零 temperature 直接报错。块长可选 8、16、32（默认 16；只有自投机接受 6）。自投机里每个输出 token 都是因果 argmax，所以除非前两名落在浮点误差内，文本就是温度 0 的 `ar`——卖点正是「更快，答案一样」。

![lablup/mlxcel 块扩散文档页](../../../assets/images/blog/lablup-mir-11b-diffusion-language-model-2.png)

*[`lablup/mlxcel` 的文档](https://github.com/lablup/mlxcel/blob/main/docs/block-diffusion.md)（2026-12-30 截图）：同一份检查点三种解码的对照表，以及各模式流式输出的差别。*

## 3.4 倍是官方数字，Mac 上量出来约 2 倍

Lablup 自己的测法：**半张 B200、一次只服务一条请求**，扩散方式比同一个模型逐个 token 生成快 **3.4 倍（代码补全）和 1.8 倍（对话）**。这是同一模型、同一硬件上的自己比自己，不是跨模型对比。

项目自家的推理工具 `mlxcel` 公布了另一张可复现的表：Apple **M3 Ultra + BF16 检查点**，贪心解码、128 token，单位 token/秒：

| 提示词 | `ar` | 自投机（块长 8） | 块扩散（块长 8） |
|---|---|---|---|
| 代码 | 23.9 | **47.1** | 19.7 |
| 英语 | 24.6 | 33.6 | 19.1 |
| 韩语 | 24.5 | 29.5 | 19.2 |

所有自投机的格子吐出来的 token id 都和 `ar` 完全一样。而块扩散在默认置信度阈值下，每一轮去噪基本只敢落一个 token——所以在 Mac 上它比普通自回归还慢。把块长调长，自投机反而更慢（代码块长 16 是 39.6，块长 32 是 38.9）。另一组 24 条提示词的平均值：`ar` 34.6 token/秒，4-bit 检查点自投机 37.3–41.0。

一句话：**「3.4 倍」出自数据中心 GPU 上的扩散路径；笔记本上真正能跑的这类模式，是约 2 倍的自投机加速。** 对写代码来说 2 倍也是实打实的，但按 2 倍做心理预期。

## 官方自己承认的毛边

- **扩散模式会复读。** 模型卡报告了这一点，12 月 30 日 `mlxcel` 上的一个 issue 写得更具体：4-bit 版本块长 16 时，256 个 token 里约 190 个变成了同一个空白 token；BF16 版本块长 32 时，一段 160 token 的回答结尾重复了约 65 次「the」。这两种模式下工具自带的循环检测开关当时被忽略了。
- **韩语知识题很弱。** 模型卡自己写的：韩语知识题接近随机水平，并且明说这是研究检查点，不是和生产级自回归模型竞争的产品。
- **没有中文。** 标签只有 `en` 和 `ko`；官方说后续会扩日文、中文，也会放大模型。
- **下载要申请。** 得先在 Hugging Face 同意使用条款。
- Mac 上的坑：Apple GPU 上第一次处理超过 16 个 token 时，会给词表矩阵做一份 f32 拷贝并留着，这份检查点要多占 2.3GB 内存。

## 怎么试，以及 API 路线

仓库里带了 `inference/generate.py`、一个 serving 扩展和基准脚本（`scripts/bench_mir_modes.py`），会打印每轮吐出多少 token、token id 是否和 `ar` 一致、答案重复程度。mlxcel 支持 Apple Silicon（M3 Ultra / M5 Max）和 CUDA，仓库里还有一份 GB10 的对比。实用门槛：量化 serving 版权重约 12GB，BF16 约 24GB，Apple 上再加 2.3GB。

不想本地跑 11.9B 的话：目前 mir 没有托管 API，[Poixe AI](https://poixe.com/pricing) 的 `/v1/models` 在 2026-12-30 是 **188 个模型 ID**，里面没有 Lablup 系。Poixe 有的是一个 key 打通 OpenAI 兼容 / Anthropic 兼容、按官方价 8 折、$5 起充的一大批开源权重模型，免费清单上约 106 个，单纯想对比输出够用。扩散模型最独特的脾气（成块起草、什么时候开始复读）在那边还看不到，现阶段它就是个本地实验。

## 参考来源

- Lablup，[新闻稿：mir，韩国首个从零训练的扩散语言模型](https://lablup.com/press/2026-12-lablup-mir-diffusion-language-model)（2026-12-30）
- Hugging Face，[`lablup/MIR-11B-preview`](https://huggingface.co/lablup/MIR-11B-preview) 与 [`lablup/MIR-11B-base-preview`](https://huggingface.co/lablup/MIR-11B-base-preview)（模型元数据、标签、Apache 2.0 许可；需申请）
- lablup/mlxcel，[docs/block-diffusion.md](https://github.com/lablup/mlxcel/blob/main/docs/block-diffusion.md)（三种模式、块长、M3 Ultra/M5 Max 上的速度表、2.3GB 词表拷贝说明）
- lablup/mlxcel，[issue #4639](https://github.com/lablup/mlxcel/issues/4639)（MIR 块扩散与自投机的循环检测，2026-12-30 提）
- 第三方读模型卡笔记：[note.com/xenoah_memo](https://note.com/xenoah_memo/n/n514985f194d2)（层数、注意力压缩比、量化、上下文建议、韩语知识题接近随机的说明）
- Poixe AI，[`/v1/models`](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)（2026-12-30 拉取；188 个 ID、8 折、$5 起充）
