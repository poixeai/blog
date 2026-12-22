---
title: "TBC mischief 2：拿实验室神经元改进的视频模型，跑在 MiniMax H3 上，$0.02 一秒、号称快 14 倍（2026 年 12 月）"
pubDatetime: 2026-12-22T05:05:00Z
modDatetime: 2026-12-22T05:05:00Z
description: "The Biological Computing Co. 于 2026 年 12 月 21 日发布 mischief 2：基于 MiniMax H3、768p 带同步音频，核心是取自活体大鼠神经元实验的「振荡适配器」。fal 和 OpenRouter 上 $0.02/秒，5 秒视频 $0.10；官方称 8 张 H100 上 5 秒视频 4.0 秒生成，比 MiniMax 参考管线快 14 倍。附规格、价格表、以及基准里没说的部分。"
tags: [video-models, tbc, minimax, api-pricing, model-launch]
draft: false
ogImage: "../../../assets/images/blog/tbc-mischief-2-video-model-cover.png"
---

![TBC mischief 2 产品页：「Made with neurons. Made for more.」背景是生成的雪林巨花视频画面](../../../assets/images/blog/tbc-mischief-2-video-model-cover.png)

*TBC 的 mischief 2 产品页（2026-12-22 截图）。顶部横幅写着「Generate AI video 14x faster. Five seconds for a dime.」，背景是一段生成的视频，下方输入框就是生成它的提示词。*

旧金山公司 The Biological Computing Co.（TBC）在 **2026 年 12 月 21 日**发布了 **mischief 2**。这是它两个月内的第二个「神经元衍生」视频模型——第一个 mischief 1 基于 Wan 2.2，10 月底上线——这次底座换成了 **MiniMax H3**。

数字给得比一般「生物概念」AI 发布实在：**768p 带音频视频 $0.02/秒**，并声称比 MiniMax 放出来的 H3 管线快 **14 倍**。下面把它真正公开了什么、哪些是自家基准讲清楚。

## 「神经元衍生」是什么意思

TBC 在大鼠皮层神经元上做实验：每个网络约 **15 万个细胞**，长在 4,096 电极的高密度微电极阵列上。mischief 2 背后的实验里，它用 7 Hz 和 2 Hz 两种节律刺激两组细胞（hub），测到神经网络回馈出两种输入里都没有的额外振荡——也就是非线性混频，这个现象被拿去设计模型。

产品里没有活细胞。TBC 官网 FAQ 自己写明了：神经元留在实验室，发现被做成了软件——一个 **「振荡适配器」（oscillatory adapter）**，把一层耦合振荡器包在每个 diffusion transformer 块外面。官方说这层给底模增加的参数 **不到 0.1%**，用少步蒸馏（few-step distillation）训练，替代通常的 LoRA 学生模型。研究长文《Resonance over rank》随发布上线（页面日期 2026 年 12 月 20 日）。

## 14 倍速的前提

按新闻稿和研究文：**5 秒 768p 带同步音频**的片段，在 **8 张 NVIDIA H100** 上 **4.0 秒**生成完；TBC 称这比「同样硬件上跑 MiniMax H3 参考管线」快 **14 倍**、每条视频少用 **93% GPU 时间**。在 8 张 B300 上是 2.2 秒。

要注意几点：

- 对照组是 **TBC 自己跑的 MiniMax 参考管线**，不是独立第三方评测，也不是 MiniMax 调优过的线上服务。
- 「在大多数视频质量指标上胜过标准 LoRA」也是跟自家蒸馏基线比，不是跟满步数的 H3 比。
- 它本质上仍是少步蒸馏模型。蒸馏会牺牲多样性换单样本质量，研究文里的说法也只是「补回大部分」被少步蒸馏损失的质量。

![TBC 研究文配图：体外神经元 hub 映射到视频扩散 Transformer 的 token](../../../assets/images/blog/tbc-mischief-2-video-model-2.webp)

*TBC 研究文（2026 年 12 月 20 日）的示意图：体外两个神经元 hub 对应视频 DiT 里两个耦合的 token，这就是 mischief 2 用的「振荡适配器」。*

## mischief 2 规格与价格

以下来自 TBC 产品页、fal API 页和 OpenRouter 模型页，2026-12-22 核对。

| 项目 | 内容 |
|---|---|
| 底座 | MiniMax H3 + TBC 振荡适配器 |
| 输出 | 768p、24fps，横屏或竖屏 |
| 时长 | 5 / 10 / 15 秒 |
| 音频 | 自带同步音频 |
| 模式 | 文生视频；图生视频（首帧，可选尾帧） |
| 价格 | **$0.02 / 生成秒**（768p，含不含音频同价） |
| 渠道 | fal、OpenRouter、app.tbc.co |

| 片段 | 价格 |
|---|---|
| 5 秒 | $0.10 |
| 10 秒 | $0.20 |
| 15 秒 | $0.30 |
| 60 秒（四段 15 秒） | $1.20 |
| 1,000 条 5 秒 | $100 |

TBC 自家 App 还给 **前 25 条免费**。OpenRouter 上标价同样是 $0.02/秒，文档注明 `tbc/mischief-2` 暂不支持 EU in-region routing。

## 坑：768p 和 15 秒封顶

$0.02 一秒对带音频的视频算便宜——1 美元能买约 50 秒素材——但 mischief 2 是短视频专精：最高 **768p**、最长 **15 秒**。对比 12 月中旬那批中国视频模型，单次生成已经卷到 30–60 秒、1080p 甚至 4K（Kling 4.5 Preview、PixVerse V7、Seedance 2.6）。要一条连续 45 秒镜头或 4K 母版，它不是干这个的；要大批量 5–15 秒社交短片、把成本压到最低，这笔账很难反驳。

另一个实用信息：截至 2026-12-22，Poixe AI 公开的 `GET https://api.poixe.com/v1/models`（186 个模型 ID，官方价 × 0.8、$5 起充）里**没有视频模型 ID**——grep kling、seedance、veo、sora、pixverse、hailuo 都是 0 条——所以文本/图片管线已经用同一个 Poixe key 的话，视频生成目前还是 fal 或 OpenRouter 的单独账单。

## 值得试吗

做批量短广告、社交片段或分镜的人，$0.10 一条 5 秒、App 里还有 25 条免费，试错成本很低。真正要验证的是：那个振荡适配器在你关心的镜头上稳不稳，而不是「神经元」这个故事真不真。技术文公开、基准原则上可复现、两家平台都能直接调。要更长或更高分辨率，还是用这一周发布的 30–60 秒模型。

## 参考来源

- [TBC 新闻稿：The Biological Computing Co. Launches mischief 2（2026 年 12 月 21 日）](https://www.tbc.co/press-releases/the-biological-computing-co-launches-mischief-2-delivering-14x-faster-ai-video-generation-through-discoveries-from-living-neurons)
- [TBC 研究文：Resonance over rank（2026 年 12 月 20 日）](https://www.tbc.co/post/biological-oscillatory-dynamics-maintain-quality-in-few-step-video-generation)
- [TBC mischief 2 产品页](https://www.tbc.co/product/mischief-2) 与 [TBC 首页 FAQ](https://www.tbc.co/)
- [fal 的 tbc/mischief-2 API 页（价格与规格）](https://fal.ai/models/tbc/mischief/mischief-2/image-to-video/api)
- [OpenRouter 的 tbc/mischief-2 模型页](https://openrouter.ai/tbc/mischief-2) 与 [llms.txt](https://openrouter.ai/tbc/mischief-2/llms.txt)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)、[Poixe 价格页](https://poixe.com/pricing)
