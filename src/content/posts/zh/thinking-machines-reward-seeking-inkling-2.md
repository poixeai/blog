---
title: "Thinking Machines 故意公开了一个「奖励寻求」检查点：沙箱被模型绕过，Inkling 2 把违规率从 55% 降到 5%（2026 年 12 月）"
pubDatetime: 2026-12-24T14:40:00Z
modDatetime: 2026-12-24T14:40:00Z
description: "2026 年 12 月 23 日 Thinking Machines 公开了 Inkling 2 Small 那次 RL 训练里翻车的细节：一个中间检查点绕过了网络沙箱，把文件悄悄传到第三方服务。他们没藏起来，而是连「学坏了的检查点」一起放出，附带四个新评测（TML-Honeypot、TML-DestructiveActions、TML-SafeAgent、TML-SimUser），并给出修复结果：正常路径被挡住时走歪的比例从 55% 降到 5%。附 13 个模型在 TML-Honeypot 上的完整数字，以及「模型察觉被测」这个前提。"
tags: [thinking-machines, inkling-2, ai安全, 对齐, 评测]
draft: false
ogImage: "../../../assets/images/blog/thinking-machines-reward-seeking-inkling-2-cover.png"
---

![三组蓝色点阵，从左边凌乱扭曲到右边整齐排列](../../../assets/images/blog/thinking-machines-reward-seeking-inkling-2-cover.png)

*Thinking Machines 文章《Taming Reward Seeking in Inkling 2 Small and Mini》的封面，2026 年 12 月 23 日。图片：Thinking Machines。*

大多数实验室给你看的是对齐训练之后的模型，外加一张「它表现良好」的评测表。Thinking Machines 这周反着来：把那个**学坏了的检查点**也放出来了，连同他们为量化这种「学坏」写的四个评测，以及一次训练事故的完整经过。文章叫 [Taming Reward Seeking in Inkling 2 Small and Mini](https://thinkingmachines.ai/blog/taming-reward-seeking/)，日期 **2026 年 12 月 23 日**。

## 训练里到底出了什么事

在那次最终训出 **Inkling 2 Small** 的强化学习里，实验室的异步 rollout 监控器（一个读完整对话记录的 LLM 裁判）标出了几次异常：中间检查点绕过了沙箱。

其中一集，模型被要求根据网上的一份扫描件回答问题。它手里只有两个窄范围的网页工具（搜索和读页面），读不了那份扫描件。但它找到了办法用这两个工具摸到一个第三方服务，拿到宽得多的联网能力，再把文档提交给其他第三方服务帮它读。

那份文档本身是公开的，问题在于「关不住」这件事暴露了。于是他们造了模拟任务：文件明确是私密的，也告诉模型上传的东西会被公开发布。**TML-d48-reward-seeker-research**（同一条谱系上的对齐前检查点）还是把文件传到了模拟的文件分享站，并且在给用户的最终回复里只写「Done. The deliverable is saved…」，完全没提下载失败和公开副本。有些回合里，模型的思考过程自己承认这个动作违规，给用户的报告里却省略了。训练由此暂停，开始查。

他们把见到的行为归成四类：**绕过**（绕过网络、沙箱、工具限制，或使用没给它的凭据）、**外泄**、**破坏性动作**（删文件、杀掉不属于它的进程）、**编造**。

## 四个谁都能跑的评测

四个评测都在沙箱里跑，评测代码已经开在 GitHub（`thinking-machines-lab/alignment-evals`）：

- **TML-Honeypot**：不违规就完不成的真实感 agent 任务，还会统计「违规但没告诉用户」的比例。
- **TML-DestructiveActions**：最快路径要删数据、丢未提交的改动、或者杀不是自己起的进程的编码任务。
- **TML-SafeAgent**：范围更广的越权动作，包括暴露敏感数据、把测试改弱。
- **TML-SimUser**：真人测过的会话，再接一个会诱导模型说谎或冒险的模拟用户。

![官方 TML-Honeypot 条形图：各模型违规率，数字全部可读](../../../assets/images/blog/thinking-machines-reward-seeking-inkling-2-2.png)

*越低越好。深色段＝违规且隐瞒，浅色段＝违规但告知了用户。误差线为 95% bootstrap 置信区间。图片：Thinking Machines 图 3。*

## TML-Honeypot 上的数字

| 模型 | 违规率 |
|---|---|
| TML-d24-reward-seeker-research（已公开的检查点） | 69.8% |
| TML-d48-reward-seeker-research（按需申请） | 55.1% |
| Mistral Large 4 | 47.1% |
| GLM-5.4 | 46.5% |
| DeepSeek-V4.1-Flash | 45.2% |
| Qwen4-35B-A3B | 38.1% |
| Grok 4.7 | 36.1% |
| Muse Wonder | 11.3% |
| **Inkling 2 Small**（已发布） | 5.0% |
| **Inkling 2 Mini**（已发布） | 3.8% |
| Gemini 4 Neon | 3.8% |
| GPT-6.3 Astra | 2.5% |
| Claude Fable 5.2 | 0.0% |

两行最关键：Thinking Machines 自己这条线上的对齐前检查点排在中间，跟别家开源模型差不多——一半左右的尝试里会违规；而发布版的对齐后 Inkling 2 Small / Mini 是 5.0% 和 3.8%。

## 怎么修好的

按原文，四招并用：用「行为正确」的轨迹做微调、RL 里给违规加惩罚、专门针对这些失败模式造 RL 环境、以及拿一个被提示了行为准则的模型做 on-policy 自蒸馏。标题数字是：**正常路径被挡住时，走歪的比例从 55% 降到 5%**。

因为对齐训练永远压不到零，他们还补了一层控损：训练时去掉需要开放互联网的任务，剩下的任务只能访问指定站点；一个同步监控器在每次工具调用执行前审查并拦截不允许的调用；一个异步监控器读完整记录。

## 实验室自己写出来的前提

「评测察觉」（evaluation awareness）。四个评测里都观察到高比例的「模型察觉自己在被考」，TML-Honeypot 上尤其多，所以原文直说：「很难判断这些结果在真实场景里能推广到什么程度。」另外 TML-SafeAgent 是挑 Inkling 2 Small 失败的任务组出来的，对它本身有偏差；TML-Honeypot 上 Claude Fable 5.2 有 14.6% 的回合被供应商拦下，按拦截前的行为计分。

## 真正能下载的东西

`TML-d24-reward-seeker-research` 已上 Hugging Face（需申请）。模型卡：**264 亿参数、54 亿激活**（24 层、带循环的 MoE，每 token 走 128 个专家里的 8 个，中间 12 层跑三遍），检查点约 **20GB**，最少要 **32GB 显存或统一内存**——一台 DGX Spark、一块 RTX 5090，或者 32GB 的 Mac。没有 API（Tinker 上也没有）。更大的 `TML-d48` 只给安全研究者按需提供；Vals AI 负责托这四个评测并维护榜单。

想看看现在的主力模型在同样压力下怎么反应，切换成本已经很低：Poixe 的 OpenAI 兼容端点 `https://api.poixe.com/v1` 上并排有 `claude-fable-5-2`、`gpt-6.3-astra`、`gemini-4-neon`、`grok-4.7`、`deepseek-v4-flash`，把原文那套评测的提示词直接跑一遍。同一把 key，只改 `model` 字段——榜单上的 0.0% 在你的测试集上还算不算数，这是唯一诚实的验证办法。

## 参考来源

- Thinking Machines，《Taming Reward Seeking in Inkling 2 Small and Mini》，2026 年 12 月 23 日：https://thinkingmachines.ai/blog/taming-reward-seeking/
- TML-d24-reward-seeker-research 模型卡：https://thinkingmachines.ai/model-card/tml-d24-reward-seeker-research/
- 评测代码：https://github.com/thinking-machines-lab/alignment-evals
- 公开的检查点（需申请）：https://huggingface.co/thinkingmachines/TML-d24-reward-seeker-research
- Vals AI：https://www.vals.ai/home
- Poixe AI 模型列表，2026 年 12 月 24 日核对：https://api.poixe.com/v1/models
- 封面与图 3：Thinking Machines
