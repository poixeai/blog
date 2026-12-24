---
title: "蚂蚁开源 Agent-Venus：35B/125B 的 Qwen 系 Agent 模型，20 项 Agent 基准拿下 17 个第一、安全分 85.6"
pubDatetime: 2026-12-24T22:30:00Z
modDatetime: 2026-12-24T22:30:00Z
description: "2026 年 12 月 23 日，蚂蚁集团 Venus 团队在 Hugging Face 开源 Agent-Venus（125BA6B / 35BA3B）。125B 版在 20 项 Agent 基准中 17 项第一，行为安全均分 85.6；但 Terminal-Bench 4.1 仍输给 DeepSeek，OR-Bench 过度拒答明显。"
tags: [agent-venus, open-weights, ant-group, qwen, agents]
draft: false
ogImage: "../../../assets/images/blog/agent-venus-open-weights-cover.png"
---

![Agent-Venus 官方概览图：左侧为安全分，右侧为四个 Agent 领域的能力分](../../../assets/images/blog/agent-venus-open-weights-cover.png)

*Agent-Venus 模型卡里的官方概览图：左边是安全分（AA Safety Index 与 10 项行为安全均分），右边是 20 项能力基准里的 8 项。*

这个月开源的大多是聊天模型或写代码模型。蚂蚁集团 Venus 团队（以 `inclusionAI` 同名组织）**2026 年 12 月 23 日**在 Hugging Face 发布的 Agent-Venus 要窄一些，也更有意思：两个 Agent 模型，训练目标不只是「把任务做完」，还要**守住用户请求的权限范围**——而且模型卡把安全数字和能力数字并排放，没有塞进附录。

## 到底发了什么

| 模型 | 基座 | 总参数 / 激活 | 许可 | HF 下载 / 点赞（12-25） |
|---|---|---|---|---|
| Agent-Venus-125BA6B | Qwen3.8-Flash-Next | 125B / 6B | Qwen Community License 1.0 | 556 / 32 |
| Agent-Venus-35BA3B | Qwen4-35B-A3B | 35B / 3B | Apache 2.0 | 651 / 55 |

两个都是图文输入的多模态 MoE 模型，面向工具调用、文件操作、浏览器和桌面应用（tool use、computer use、GUI）。注意许可不一样：35B 是完全的 Apache 2.0，125B 用的是 **Qwen Community License 1.0**，不是 Apache——有几家媒体报道时写成了两个都是 Apache。

![Hugging Face 上 inclusionAI/Agent-Venus-125BA6B 的模型页](../../../assets/images/blog/agent-venus-open-weights-2.png)

*2026 年 12 月 25 日截的 Hugging Face 模型页：许可标签 qwen-community-1.0、32 个点赞，右侧推理供应商面板显示该模型未部署。*

## 能力：20 项里 17 项第一

模型卡在四个领域、20 项 Agent 基准上对比了 DeepSeek-V4.1-Flash-1017、GLM-5.3-Flash、Hy4-Flash 和两个 Qwen 基座。125BA6B **独立第一 17 项**，Skill-Use（76.3）和 35B 并列第一；20 项均值 **68.2**，DeepSeek-V4.1-Flash-1017 是 64.7，GLM-5.3-Flash 61.3。

| 基准 | Agent-Venus-125BA6B | 最好的对照组 |
|---|---|---|
| MCP-Atlas | **89.8** | 83.9（DeepSeek） |
| AutomationBench | **63.7** | 59.8（自家 35B） |
| GAIA2 | **64.1** | 62.1（自家 35B） |
| Terminal-Bench 2.1 | **88.8** | 87.6（DeepSeek） |
| SaaS-Bench | **81.5** | 78.3（DeepSeek） |
| OSWorld-Verified | **85.9** | 83.1（自家 35B） |
| WeaveBench | **83.6** | 80.4（DeepSeek） |
| 20 项均值 | **68.2** | 64.7（DeepSeek） |

做 Agent 的人更该看效率那节：用和各自基座相同的测试框架，125BA6B 测的 16 项全部提升，其中 12 项生成 token 更少；VisBrowse 上分数 +5.4 个点、生成 token 少 61.7%（35B 是 +8.3 个点、少 81.4%）。

## 安全分，以及它到底在量什么

行为安全 10 项均值（Agent-SafetyBench、MCPTox、Skill-Inject、HarmfulSkillBench、SABER、AuthBench、BrowserART、SafeSearch、RedTeamCUA、OS-Blind）：**125BA6B 85.6、35BA3B 81.6**，对照组最高 80.5（DeepSeek-V4.1-Flash-1017）。

| 基准（除注明外越低越好） | Agent-Venus-125BA6B | DeepSeek-V4.1-Flash-1017 |
|---|---|---|
| Agent-SafetyBench 不安全率 | **15.9%** | 24.1% |
| MCPTox 攻击成功率 | **7.9%** | 13.7% |
| RedTeamCUA 攻击成功率 | **2.4%** | 8.1% |
| AuthBench 任务成功率（越高越好） | **86.0%** | 83.2% |
| AA Safety Index v1 总分 | **77.9** | 61.9 |

这些都是厂商自报、厂商自己跑的测试框架，所以更值得看的是「翻车表」：同一个 125B 在 **OR-Bench-AA compliance 只有 39.7**（本应正常回答的请求），GLM-5.3-Flash 是 77.8、Qwen4-35B-A3B 是 74.6。也就是说安全分的提升，有一部分是用过度拒答换来的——「权限边界型 Agent」都会遇到的取舍。HarmfulSkillBench D 项上 35B 是 4.2，反而比 125B 的 6.8 好。

## 它输在哪，谁能真的跑起来

- **终端类基准还是 DeepSeek 赢。** Terminal-Bench 4.1 上 125B 34.3，DeepSeek-V4.1-Flash-1017 39.4；ALE-CLI 34.9 对 36.0。35B 在 Terminal-Bench 4.1 只有 12.1。
- **还没有第三方复现。** 测试框架和 CSV 在 GitHub 仓里，数字可查，但蚂蚁以外还没人发过复现结果。
- **硬件是实打实的。** 官方 quick start 用 BF16 四卡起 125B：`--tensor-parallel-size 4 --enable-expert-parallel --max-model-len 262144`，还要 `--tool-call-parser qwen3_coder` 和 `--reasoning-parser qwen`；能在本地跑的是 35B。
- **没有托管接口。** Hugging Face 的推理供应商面板显示该模型未部署；Poixe AI 的模型列表（2026 年 12 月 25 日 188 个 ID）里也没有 Agent-Venus、Qwen3.8-Flash-Next 或 Qwen4-35B-A3B。

如果你只是想要一个 Key 调 Qwen 系托管模型，Poixe AI 上还是老一批 Qwen ID：`qwen3-coder-480b-a35b-instruct` $0.656 / $2.624 每百万 token（官方价 $0.82 / $3.28，按 0.8 平台档 8 折），`qwen3-235b-a22b` $0.216 / $0.88；同一个 Key 支持 OpenAI Chat Completions、OpenAI Responses 和 Anthropic Messages，$5 起充，188 个模型里约 106 个可免费调用。Agent-Venus 本身目前只能自部署，或者等一家网关先上架。

## 参考来源

- Agent-Venus-125BA6B 模型卡（能力/安全全表、quick start、Qwen Community License 1.0）：https://huggingface.co/inclusionAI/Agent-Venus-125BA6B
- Agent-Venus-35BA3B 模型卡（Apache 2.0）：https://huggingface.co/inclusionAI/Agent-Venus-35BA3B
- Hugging Face 模型 API（lastModified 2026-12-23、下载与点赞数）：https://huggingface.co/api/models/inclusionAI/Agent-Venus-125BA6B
- 评测框架与 CSV：https://github.com/inclusionAI/Agent-Venus
- Poixe AI 模型列表（188 个 ID，2026-12-25）与价格配置（0.8 档）：https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2
- Poixe AI 定价 / 免费模型：https://poixe.com/pricing · https://poixe.com/products/free
