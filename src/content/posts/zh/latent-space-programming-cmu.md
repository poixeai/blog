---
title: "Latent Space Programming：让 GPT-6.3 Astra 写代码改视频模型内部状态，MiniMax-H3 的物理一致性从 39.8% 升到 64.9%（2026-12）"
pubDatetime: 2026-12-31T07:25:00Z
modDatetime: 2026-12-31T07:25:00Z
description: "卡内基梅隆 12 月 29 日发布 Latent Space Programming：让前沿 LLM 写程序，在生成过程中读取并改写一个冻结的生成模型的内部状态，不重训一个权重。Astra 6.3 把 MiniMax-H3 在 Physics-IQ Verified 图生视频上的分数从 39.8% 拉到 64.9%，用 16 张手机照片生成可走动的 CMU 场景，还能让蛋白模型在「开」「合」两种折叠间切换。"
tags: [research, video-generation, latent-space, carnegie-mellon, gpt-6-3-astra]
draft: false
ogImage: "../../../assets/images/blog/latent-space-programming-cmu-cover.png"
---

![Latent Space Programming 项目页，卡内基梅隆大学，2026 年 12 月 29 日发布](../../../assets/images/blog/latent-space-programming-cmu-cover.png)

*2026-12-31 打开的项目页：作者 Shantanu Jaiswal、Anurag Bagchi、Martial Hebert、Deepak Pathak，卡内基梅隆大学，12 月 29 日发布，论文一栏写着 "To be released soon"。图：latent-space-programming.github.io 截图。*

模型权重一个字不改，也能让一个从没学过物理的视频模型按物理规律生成画面——办法是让语言模型伸手改它的内部状态。这是卡内基梅隆的 **Latent Space Programming**（LSP，潜空间编程），作者是 Shantanu Jaiswal、Anurag Bagchi、Martial Hebert 和 Deepak Pathak，12 月 29 日上线项目页，论文还没发。

做法很克制：拿一个开源权重的生成模型，把权重冻住，让前沿 LLM 写一段程序，在采样过程中查看并修改模型的**潜状态**（编码器特征、正在去噪的带噪潜变量、注意力模式）。跑一次、看结果、改代码、再跑。论文里 Astra 6.3 用高推理强度、最多迭代五轮（对照组是 Sol 6.2）。

## 数字

主战场是 Physics-IQ Verified——考生成视频是否遵守真实物理。底模是用开源权重视频模型 MiniMax-H3，图生视频只有 39.8%；Astra 6.3 写的程序把它拉到 **64.9%**：

| 基准 | MiniMax-H3 | 此前最好 | LSP（MiniMax × Sol 6.2） | LSP（MiniMax × Astra 6.3） |
|---|---|---|---|---|
| Physics-IQ Verified，图生视频 | 39.8% | 55.1%（Cosmos3-Super） | 61.1% | **64.9%** |
| Physics-IQ Verified，视频生视频 | 47.9% | 66.1%（Odyssey-3 Pro） | 68.4% | **72.2%** |
| World Models' Last Exam，物理 | 54.9% | 62.17%（Odyssey-3） | 70.2% | **70.5%** |

![Latent Space Programming 基准表：Physics-IQ Verified 从 39.8% 升到 64.9%](../../../assets/images/blog/latent-space-programming-cmu-2.png)

*2026-12-31 截的项目页物理部分。页面注明：Physics-IQ 的多个基线条目取 8 次采样中最好的一次，而 LSP 两列是作者自己跑的。图：latent-space-programming.github.io 截图。*

读这张表要带两个脚注。此前最好的两行（Cosmos3-Super、Odyssey-3 Pro）报的是 8 次里最好的成绩，LSP 两列是单次结果；而且所有数字都是作者自报、项目才上线三天。

其他方向的提升更小但更广：IVEBench 指令视频编辑上，MiniMax-H3 从 0.698 提到 0.733（短）、0.703 提到 0.756（长），超过官方榜首；AudioTime 文生音频时序基准配 AudioX-MAF 时，数量误差降 38%（0.735 → 0.453）、时长误差降 34%（1.181 s → 0.784 s）。同一套方法还被用在蛋白折叠上：ESMFold2 固定在 seed 0，Astra 6.3 写的程序能把 CD73 的预测结构针对「开」参考从 TM-score 0.620 改到 0.882，或者针对「合」参考从 0.921 改到 0.911，取决于让它瞄准哪种状态。

## 「潜空间程序」是个什么东西

项目页里三个例子最能说明问题：

- **不重拍也能改镜头。** 一段 Tony Hawk 的 900° 转体，Astra 去改 VAE 编码器里的背景特征，做出 32° 环绕和 1.5 倍推近，同时保住滑手姿势；再在扩散 transformer 里引导注意力，让背光与转体同步。
- **场景记忆。** 为了让国际象棋、杯子扣球这类序列撑过一分钟不走形，LLM 自己维护棋盘或杯子位置的记录，把前面帧的干净潜变量搬到后续生成里，出错就只重生成坏掉的区域。
- **16 张照片走一圈。** 用 16 张手机拍的 CMU 计算机学院楼门口照片，Astra 直接编程改 MiniMax-H3 的潜状态，生成可导航的漫游——不用仿真器，也不用 3D 重建模型。

模型的权重从头到尾没动过，变的是它每一步采样时算出来的东西。

## 还没站住的地方

项目页在证据强度上算老实，三个限制很明显：

- **论文还没发。** 页面写着 "to be released soon"，没有方法细节可查、没有代码链接、也没有单任务成本；而 LSP 天生费钱——一个任务要来回多轮写码 + 生成。
- **要开源权重。** 潜空间程序碰的是内部张量（编码器特征、注意力图、采样器里的带噪潜变量），聊天 API 做不到，必须自己跑生成模型并在采样循环里挂钩子。
- **作者自己的提醒。** 他们承认语言模型会漏掉人一眼就能看出的错误；而多行基准是单次结果，不是均值。

## 想复现的话，LLM 那一半能直接调

整条循环里，只有「写程序的那个模型」是托管 API。Poixe AI 的 `/v1/models`（2026-12-31 为 188 个 ID）里，论文用到的两个模型都在，按官方价 8 折：`gpt-6.3-astra` 输入 $6.40 / 输出 $32 每百万 token（原价 $8/$40，缓存读 $0.32），`gpt-6.2-sol` 输入 $1.60 / 输出 $8（原价 $2/$10），$5 起充。

视频模型那一半在网关里买不到：12 月 31 日的列表里没有任何 MiniMax ID，MiniMax-H3 得自己拿开源权重在本机 GPU 上跑。从账单结构看，LLM 这半边反而是便宜的那部分。

## 参考来源

- 卡内基梅隆大学，[Latent Space Programming](https://latent-space-programming.github.io/)（2026-12-29 发布，2026-12-31 访问；Physics-IQ Verified、World Models' Last Exam、IVEBench、AudioTime、ESMFold2 数字，16 张照片场景，作者说明的限制）
- Deepak Pathak，[项目发布贴](https://x.com/deepakpathak/status/2138320054005686614)（2026-12-29）
- [MiniMax-H3 模型博客](https://www.minimax.io/blog/minimax-h3)（被冻结的开源权重视频模型）
- Poixe AI，[`GET /v1/models`](https://api.poixe.com/v1/models)（2026-12-31，188 个 ID）与[价格页](https://poixe.com/pricing)（8 折、$5 起充）
