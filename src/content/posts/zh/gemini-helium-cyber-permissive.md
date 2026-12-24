---
title: "Gemini Helium for cyber 是什么：gemini-helium-cyber-permissive 能做什么、谁能用、多少钱（2026 年 12 月）"
pubDatetime: 2026-12-24T13:22:00Z
modDatetime: 2026-12-24T13:22:00Z
description: "2026 年 12 月 23 日，Google 把 Gemini Helium for cyber（模型 ID：gemini-helium-cyber-permissive）开放给所有通过审核的 Fairwind Program 账号，距离通用版 Helium 发布只隔了 5 天。这篇写清楚：它做什么、申请门槛、Google 公布的基准数字（以及博客和文档对不上的那一个）、30 天日志强制留存，还有价格为什么没公布。"
tags: [gemini, google, 安全, 模型发布]
draft: false
ogImage: "../../../assets/images/blog/gemini-helium-cyber-cover.png"
---

![Google DeepMind 的 Gemini Helium 基准表：WebExploitBench v1.2 47.2%、CWE-Bench v2 70.5%、提示注入成功率 1.3%](../../../assets/images/blog/gemini-helium-cyber-cover.png)

*Google DeepMind 随 2026 年 12 月 18 日 Gemini Helium 发布公布的基准表。其中 CWE-Bench v2 的 70.5% 和 WebExploitBench v1.2 的 47.2%，也是 Google 给 cyber 版引用的数字。图：Google DeepMind，经 The Decoder。*

2026 年 12 月 23 日，Google 把 **Gemini Helium for cyber** 开放给了所有通过审核的 Fairwind Program 账号，距离通用版 Gemini Helium 在 12 月 18 日上线只隔了 5 天。它不是一个自带定价表的新产品页，而是一个写在 Gemini 平台文档里的模型 ID：`gemini-helium-cyber-permissive`，通过 Google Cloud 白名单交付。

一句话概括：它是 Google 网络安全模型家族里便宜、快的那一档——漏洞修补分数几乎追平 Gemini Neon for cyber，价格只有一半左右——但目前绝大多数人还用不上。

## 这个模型是干什么的

Google 文档列了五件事：持续扫描漏洞、判断 CVE 可达性、起草修复补丁、在授权测试里核实 Web 安全发现、并行跑安全类 subagent。这和通用版 Helium 的卖点一脉相承——量大、对延迟敏感的工作——只是把场景从日常写代码换成了防御性安全。

需要更深、更复杂分析的场景，Google 安排的是 Gemini Neon for cyber 和 Gemini Titanium（走 Fairwind Beacon 通道）。Helium for cyber 是给通过审核的团队大批量跑任务用的那一档。

## Google 公布的基准数字

| 基准测试 | Helium for cyber | 测的是什么 |
|---|---|---|
| SEC-bench Pro | 77.2% Pass@1 | 在大型代码库里找真实漏洞 |
| CWE-bench v2（Collinear） | 70.5% Pass@1 | 生成能用的修复补丁 |
| WebExploitBench v1.2 | 48.9% 平均漏洞召回率 | 黑盒 Web 渗透测试 |

这些数字和 Google 给其他 Helium 系列模型的口径基本对得上：CWE-bench v2 上，Google 说 Hydrogen 是 68.1%、Carbon 是 67.3%、Neon for cyber 是 70.7%——Helium 以「一半成本」追到只差 0.2 个百分点。

有个细节开会引用数字前值得知道：**博客帖子里** 12 月 23 日的编者按写 Helium for cyber 在 WebExploitBench v1.2 上是 **47.2%** 漏洞召回率，而**文档页**（标注 2026-12-23 UTC 更新）写的是 **48.9%**。到 12 月 24 日两个页面都还挂着，Google 没解释这个差异。而且两个数字都不是独立评测，出自 Google 自己。

## 谁能真的调它

| 问题 | 答案 |
|---|---|
| 模型 ID | `gemini-helium-cyber-permissive` |
| 访问方式 | 仅白名单，走 Fairwind Program |
| 可用入口 | 只有 Gemini platform API——不支持 Google AI Studio、Gemini Developer API、CodeMender |
| 中转/经销商 | 不支持 |
| 区域 | `global`、`us`（ML 在 us 处理，没有 eu） |
| 知识截止 | 2026 年 3 月 |
| thinking 档位 | `MINIMAL`、`LOW`、`MEDIUM`、`HIGH`（默认）、`XHIGH`；传 `thinking_budget` 直接返回 HTTP 400 |
| CodeMender | 不支持（Google 说即将接入，Wiz Red Agent 也是） |
| 批量推理 | 仅 API 和 SDK |

通过审核的 Fairwind 账号除了 Helium for cyber，还能拿到 Gemini Neon for cyber、Gemini Carbon for cyber 和 Gemini Argon Cyber Permissive。**Gemini 3.8 Flash Cyber 的权限不继承**——文档明确说它不属于 Fairwind 这一档，要单独申请。申请方式是通过你的 Google Cloud 客户团队或 Fairwind 项目页，审核会看机构的安全记录。

## Google 没公布的价格

12 月 23 日的更新里没有 cyber 版单独定价。通用版 Gemini Helium 的价格是**输入 $1.50 / 输出 $7.50 每百万 tokens**，100 万 token 上下文。韩国媒体 Newsis 引 Google Cloud 的说法报道，cyber 版的全球标准价同样是 $1.50/$7.50，约为 Neon for cyber 的一半。

在客户团队书面确认之前，这条只能当作媒体报道看：截至 2026 年 12 月 24 日，Google 文档里没有任何公开页面给出 cyber 版的专属价格。

## 拿到权限之后绑定的规则

授权防御工作里，限制网络攻击能力和越狱的缓解措施会放宽。仍然生效的是：生化放射核爆（CBRNe）类威胁的防护、提示注入防御，以及对 agent 网络滥用的控制。

**强制 30 天滥用监控日志**也还在。文档把附带条件写得很细：这些日志不用客户自管密钥（CMEK）加密，给非 cyber 版 Gemini 模型的日志豁免也不适用于它。Google 对 Newsis 表示留存日志不用于训练；12 月 24 日核对的那页文档没有这句，只写了日志留存要求。

服务条款页把 Helium for cyber 归为 Google Frontier Cyber Model，适用 Service Specific Terms 第 31 条——「不支持经销商」这条规则就是从这儿来的。

## 现在能用什么替代

不在 Fairwind 白名单里的开发者，实际能租到的还是通用版 **Gemini Helium**。在 Poixe AI 上，它按 Google 的官方价 $1.50/$7.50 挂牌（缓存读每百万 token $0.075，折前），平台按 8.0 折计费——折后约**输入 $1.20 / 输出 $6.00** 每百万 tokens，$5 起充。cyber 版是另一个模型 ID，加上 Google 排除经销商，中转平台上不会出现。

只为修 bug 写补丁的话，通用版 Helium 的 CWE-bench v2 也是 70.5%；cyber 版主要换来的，是在授权的防御流程里放宽拒答行为。

## 参考来源

- Google，Introducing Gemini Helium（2026-12-23 更新，含 Helium for cybersecurity 段落）：https://blog.google/innovation-and-ai/models-and-research/gemini-models/introducing-gemini-helium/
- Google Cloud 文档，Gemini Helium — Gemini Helium for cyber（2026-12-23 UTC 更新）：https://docs.cloud.google.com/gemini/platform/models/gemini/helium
- Google DeepMind，Gemini Helium 模型卡：https://deepmind.google/models/model-cards/gemini-helium/
- The Decoder，Gemini Helium for cyber is Google's latest AI model for cyber defense（2026-12-24）：https://the-decoder.com/gemini-helium-for-cyber-is-googles-latest-ai-model-for-cyber-defense/
- Newsis，Google 向通过审核的企业机构提供安全用 AI「Gemini Helium for cyber」（2026-12-24）：https://www.newsis.com/view/NISX20261224_0003922344
- Poixe AI 模型清单与价格（2026-12-24 快照）：https://api.poixe.com/v1/models · https://poixe.com/pricing
