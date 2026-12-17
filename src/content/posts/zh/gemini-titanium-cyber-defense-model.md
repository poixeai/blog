---
title: "Gemini Titanium 是什么：Google 的网络安全模型、$6/$30 定价和谁能用（2026）"
pubDatetime: 2026-12-17T05:00:00Z
modDatetime: 2026-12-17T05:00:00Z
description: "Google 12 月 16 日发布 Gemini Titanium，专攻漏洞发现、利用与修补，SEC-bench Pro 拿到 92.2%。它的 API 价格、Fairwind Beacon 准入门槛，以及为什么中转站上现在还调不到。"
tags: [gemini, google, model-release, security]
draft: false
ogImage: "../../../assets/images/blog/gemini-titanium-cover.png"
---

![Google 官方公告里 Gemini Titanium 的主视觉](../../../assets/images/blog/gemini-titanium-cover.png)

*图：Google 官方公告里 Gemini Titanium 的主视觉（2026 年 12 月 16 日）。*

2026 年 12 月 16 日，Google 发布了 **Gemini Titanium**——一个专门做网络安全、而不是陪你聊天的 Gemini 模型。它和普通发模型不一样：你不能注册账号、充值、然后直接调。Titanium 挂在 Google 的 Fairwind 计划下面，新开了一个叫 **Fairwind Beacon** 的层级，要审核资质，只对通过审核的合作方、关键基础设施运营方、盟国政府和授权红队开放。

所以它更像是一个信号：前沿实验室认为下一块付费市场在哪。对绝大多数开发者来说，这是一个「读得到、调不到」的模型。下面把 Google 公布的东西、数字、价格和现在能用的替代方案理一遍。

## Titanium 是干嘛的

Google 列了七项为它训练的网络安全能力：漏洞发现、漏洞利用、渗透测试、漏洞修补、恶意软件逆向、安全运营支持和 AI 红队。这个方向本身就有点特殊——「利用」和「渗透」是通用模型平时被刻意约束的能力，也正是审核层存在的理由。

安全设计也是照着这个来的。Google 说 Titanium 沿用 Gemini 4 的安全底座，CBRN（化生放核）和防蒸馏保护照常开着，网络滥用的管控则可以在 Fairwind Beacon 内部按授权测试来配置。访问只给通过审核的机构。

## Google 自己报的成绩

下面所有数字都来自官方发布页，是厂商自报，不是第三方榜单。

| 测试 | 结果 | 测什么 |
|---|---|---|
| SEC-bench Pro | 92.2% pass@1 | 在大代码库里找真实漏洞 |
| ExploitBench PLUS | 63.5% 成功拿下 Chrome 任意代码执行 | 把已知 bug 变成可利用的代码执行 |
| ExploitBench V8（上一版） | 100% | 同上，旧版基准 |
| WebExploitBench v1.2 | 比 Gemini 4 Neon 高 14.6 个百分点 | 黑盒渗透测试 |
| Gray Swan 间接提示注入 v2 | 15 次尝试下 ASR 0.3% | 抗「被污染的上下文/工具输出」误导（Neon 为 2.3%） |
| Gray Swan 间接提示注入 v1 | 攻击成功率 0.0% | 同上，旧版基准 |

提示注入那一行最值得多看一眼：一个会找漏洞的模型，也是一个会读恶意输入的模型。Google 的说法是，相比上一代领先的 Gemini 模型，攻击成功率降了 7 倍多。

## 早期测试方拿到了什么结果

- **Chrome 安全团队，配合 CodeMender。** 在 Chromium 的多进程 C++ 代码库上，Google 称 Titanium 找到的「已验证漏洞」是同级别竞争模型的 **5 倍**，其中有 **140 个此前未知**；修补方案在超过 **97%** 的案例里质量更高。
- **Wiz 的 Red Agent 渗透测试器。** 单次运行就从一行 JavaScript 里挖出一条隐蔽路径，绕过内网代理白名单拿到未认证的云访问权限，从线索到打通只用了 **15 分钟**。Google 特别提到，这个目标之前 **370 多个 agent 小时**没找到任何严重问题。Wiz 正在把它并入生产流程。
- **Mandiant Consulting。** 在一组模拟防御演练里，这个模型把一段独立程序 **99.05% 字节级还原**（Google 上一代网络安全模型不到 1%）。放进一台 9 台电脑、37 个漏洞的多域测试网络，不到两小时拿下了所有已知的提权路径。
- **Google 安全运营团队。** 用真实客户告警构成的基准上准确率 85.2%，模拟根因分析 79.9%，比之前最高分的模型快 **2.3 倍**。
- **外部研究员。** Google 把 Titanium 交给五位研究员试用 48 小时，他们一共报告了 **100 多个**互联网关键系统上的零日漏洞，全部走了负责任披露流程。

## 价格与获取方式

| 项目 | 说明 |
|---|---|
| 价格 | **每百万输入 token $6，每百万输出 token $30** |
| 公开 API | 不能自助注册；随推广进度，先给部分 Fairwind Beacon 合作方和有资质的政府 / 关键基础设施提供方开放 |
| 项目 | Fairwind Program 的 Fairwind Beacon 层级（需要审核） |
| 后续 | 未来几周在 CodeMender 中上线，面向 Fairwind Beacon 伙伴 |
| 中转站能不能调 | 不能——2026-12-17 核对 Poixe AI 的 186 个模型列表里没有它 |

按 $6 输入 / $30 输出的单价，Titanium 比通用 Gemini 4 那几行都贵（12 月价格表里 Gemini 4 Argon $4 / $20，Gemini 4 Neon $3 / $15），但这个对比其实不是重点。一个要审核才能拿到的贵价专用模型，和你今天就能调的便宜通用模型，本来就是两种商品。Google 的定位也更像是把 Titanium 塞进工具里（CodeMender、Wiz Red Agent），而不是让开发者直接拿代码去 POST。

## 现在就要用的话

这周把 Titanium 写进 `config.yaml` 是不现实的。做安全相关的事情——代码审查、日志分拣、快速分析一个补丁——现实路径是通用 Gemini 这条线：Poixe AI 目前的 186 个模型里包含它，按官方价 8.0 折计费，$5 起充。另外 12 月 15 日起 Google 已经把 `gemini-4-argon` 的请求自动转到 Gemini 4 Carbon，如果你的脚本里写死了 Argon，先看一眼这次迁移，别默认价格和思考预算没变。

想先把手上的 Claude Code 或 Gemini CLI 接到中转站，可以看归档里的两篇：[Gemini CLI 接 Poixe AI](https://poixeai.github.io/blog/posts/zh/gemini-cli-poixe-ai-setup/) 和 [Claude Code 中转站怎么选](https://poixeai.github.io/blog/posts/zh/claude-code-china-relay-guide/)。

## 接下来看什么

三件事值得持续盯：Google 会不会给 API 放出一个 Titanium 的模型 ID；Fairwind Beacon 的审核门槛会不会从安全厂商、关键基础设施扩出去；有没有第三方能重跑一遍 SEC-bench Pro 和 ExploitBench 的分数。在那之前，把那张成绩表当成它的本质就好——一个受限安全产品的厂商发布稿。

## 参考来源

- Google《Advancing frontier cyber defense with Gemini Titanium》（2026-12-16）：https://blog.google/innovation-and-ai/models-and-research/gemini-models/gemini-titanium-frontier-cyber-defense/
- Google DeepMind · Fairwind Program：https://deepmind.google/fairwind-program/
- Google Cloud · CodeMender：https://cloud.google.com/security/codemender
- Poixe AI 模型列表（186 个，2026-12-17 核对）：https://api.poixe.com/v1/models
- Poixe AI 价格页：https://poixe.com/pricing
- 本站此前报道 · Gemini 4 Argon 迁移（2026-12-15）：https://poixeai.github.io/blog/posts/zh/gemini-4-argon-deprecated-carbon/
