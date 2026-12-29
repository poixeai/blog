---
title: "Sand AI 放出 MAGI-2 权重：482B 原生音视频模型，8 张 240GB 显卡起跑，商用一个字都不许"
pubDatetime: 2026-12-29T01:14:00Z
modDatetime: 2026-12-29T01:14:00Z
description: "2026 年 12 月 28 日，Sand AI 在 Hugging Face 公开 MAGI-2 权重：482B 参数、27B 激活，视频和声音一次生成。但代价写在另外两处——推理要 8 张 240GB 显存的卡、下载量约 1TB，许可证还禁止任何商业使用，连公司内部评估都要签书面授权。"
tags: [open-weights, video-models, sand-ai, licensing]
draft: false
ogImage: "../../../assets/images/blog/magi-2-open-weights-license-cover.png"
---

![Sand AI 的 MAGI-2 仓库，上线第一天：205 星、12 个 fork、1 次提交](../../../assets/images/blog/magi-2-open-weights-license-cover.png)

*2026 年 12 月 29 日上午的 SandAI-org/MAGI-2 仓库页面。来源：GitHub。*

**12 月 28 日**，Sand AI 把 **MAGI-2** 的权重放到 Hugging Face（`sand-ai/MAGI-2`），推理代码放到 GitHub（`SandAI-org/MAGI-2`）：4820 亿参数的 MoE 模型，一次前向就能同时出画面和声音。这是目前公开权重里最大的原生音视频模型，但它带着两个前提——能不能跑得动、能不能用得起，是两件完全不同的事。

## 这次放出了什么

| | MAGI-2 |
| --- | --- |
| 参数 | 482B 总量，约 27B 激活/token |
| 结构 | 40 层、hidden 6144；第 2–37 层是 MoE（256 专家、8 激活）；视频、音频、文本 token 放在同一时间轴的同一序列里 |
| 输出 | 540p 或 720p，25 / 12.5 fps，立体声 44.1 kHz 音频，直接按目标尺寸生成 |
| 采样 | 16 步去噪，不用 CFG（无分类器引导） |
| 精度 | bf16，41 个 safetensors 分片，Transformer 约 965 GB |
| 模式 | 文生视频、首帧图生视频、参考素材生成（单次最多 50 张图、10 段视频、10 段音频） |

模型卡的说明很直接：声音不是后期配上去的，而是跟画面同一遍前向算出来的，所以提示词里可以把环境声、音乐一起写。推理仓是纯 PyTorch + FlashAttention，Docker Hub 上也给了现成镜像 `sandai/magi-2`。

## 先算硬件账，再谈用不用

「开源权重」四个字在这里对应的是采购问题：

- **8 张约 240GB 显存的 GPU。** 每张卡要放下约 146 GB 的 bf16 权重，峰值约 195 GB（GPU 0 跑文本编码器时），长一点的 720p 片段会到 233 GB 左右。README 写得很直白：80GB 和 141GB 的卡放不下。
- **总共约 1TB 下载量：** 965 GB 的 Transformer，外加分布在别的仓库里的组件——56 GB 的 Qwen3.5-27B 文本编码器、0.4 GB 的 TurboVAED 视频解码器、2.8 GB 的 Wan2.2 视频 VAE、0.6 GB 的 εar-VAE 音频 VAE。
- **环境也不旧：** PyTorch 2.9 + CUDA 13.0，flash-attn 2.7.4 以上，cuDNN 9.15 以上。

个人开发者基本只能租 8 卡节点跑，团队也要先决定「要不要为一个 demo 烧一天节点」。

## 这份许可证不是开源许可证

Sand AI 对外说「open source」，但权重走的是 **MAGI Model Community License Agreement v1.0**，文本（落款 2026 年 12 月 29 日，比权重推送晚一天）把范围划得很死：

| 用途 | 允许吗 |
| --- | --- |
| 个人学习、个人非商业创作、非营利教学、学术研究、非营利开源项目 | 免费 |
| 任何营利机构使用，**包括内部评估和技术选型** | 必须另签书面商业授权 |
| 把 MAGI-2 当托管服务提供给第三方 | 必须书面授权 |
| MAGI-2 自身的微调、LoRA、量化 | 仅限非商业用途 |
| 用 MAGI-2 或其输出去训练 / 微调 / 蒸馏**别的**模型 | 没有书面许可不行 |

商业条款没有营收门槛、没有用户数门槛、也没有调用量门槛——第三节原文写的是「不论营收、用户数、调用次数或使用规模」，还补了一句：提交申请、谈判、或者对方没回音，都不构成授权。授权联系邮箱是 opensource@sand.ai。

和上一代对比更刺眼：2026 年 8 月那版 MAGI-2 Preview 用的是 Apache 2.0，社区因此把它量化到小卡上跑。完整版没有这些权利了。

![MAGI-2 官方仓库里的图生视频示例首帧：雾中森林里沿着溪流走的人](../../../assets/images/blog/magi-2-open-weights-license-2.jpg)

*MAGI-2 仓库自带的示例首帧（`assets/sample_000.jpeg`），官方用它做图生视频示例的输入。来源：Sand AI。*

## 同一天就有人量化，但许可证跟着权重走

放出来几个小时内，Hugging Face 上就出现了量化衍生版本：`mesmertech/MAGI-2-INT4-ConvRot`、`MAGI-2-INT8-ConvRot`、`MAGI-2-W4A8-ConvRot`、`MAGI-2-NVFP4`，还有 `Alissonerdx/MAGI-2-ComfyUI` 这类 ComfyUI 封装。量化降低的是显存门槛，不是法律门槛：许可证只允许非商业用途的量化衍生，并要求衍生模型名称里注明「基于 MAGI 模型修改」。4-bit 不会把商业项目变成非商业项目。

## 托管 API 与自建

权重开放之前，用 MAGI-2 的现实方式就是 Sand AI 自己的托管 API。据 neuralbrew 12 月 28 日的报道，11 月上线时定价为 **每秒 $0.08**（30 秒片段约 $2.40），而且提供开源权重没有的 1080p 输出——开放版最高 720p，没有超分阶段。如果目标只是产出能用的成片，「按秒付费」仍然比「8 张卡 + 谈授权」便宜得多。

## 对算 API 成本的人意味着什么

我们查了 12 月 29 日 Poixe AI 的公开模型列表：只有文本和图像模型，没有视频生成模型，所以这次发布不会影响你手上的开关。更实际的结论是：一个标题写着「开源权重」的视频模型，这个季度还不是小团队的自建替代方案。想控成本，就把视频生成当成按量计费的 API 项，把流程里便宜的那部分——拆解提示词、写分镜、字幕、给每条候选打分——放到文本模型上。Poixe 上 `gemini-helium` 输入 $1.20 / 输出 $6.00 每百万 token（官方 $1.50 / $7.50，8.0 折），Nano Banana 图片生成在同一个 Key 上就能做分镜图。

## 参考来源

- [Hugging Face 模型卡 — sand-ai/MAGI-2](https://huggingface.co/sand-ai/MAGI-2)（2026-12-29 读取）
- [MAGI Model Community License Agreement v1.0（LICENSE）](https://huggingface.co/sand-ai/MAGI-2/blob/main/LICENSE)（第三至五节；落款日期 2026-12-29）
- [GitHub — SandAI-org/MAGI-2 README](https://github.com/SandAI-org/MAGI-2)（硬件、Docker 镜像、参考素材上限）
- [GitHub API — SandAI-org/MAGI-2 元数据](https://api.github.com/repos/SandAI-org/MAGI-2)（205 星、12 fork、创建于 2026-12-28T14:07:39Z，2026-12-29 查询）
- [Hugging Face API — MAGI-2 量化衍生模型](https://huggingface.co/api/models?search=MAGI-2)（2026-12-29 查询）
- [Hugging Face — sand-ai/MAGI-2-preview（Apache 2.0，2026-08-03 创建）](https://huggingface.co/sand-ai/MAGI-2-preview)
- [neuralbrew — Sand AI 放出 MAGI-2 权重](https://neuralbrew.ai/en/articles/2026/12/sand-ai-magi-2-open-weights-non-commercial-license)（托管 API $0.08/秒，第三方报道）
- Poixe AI 价格表：`https://backend.poixe.com/api/tool/price_v2`（2026-12-29 查询，8.0 折倍率）
- [Poixe AI 价格页](https://poixe.com/pricing)
