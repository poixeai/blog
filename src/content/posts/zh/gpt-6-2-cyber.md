---
title: "GPT-6.2 Cyber 发布：只开放给 Daybreak Red 的挖洞模型，ExploitBench Plus 拿到 82.7%，没有公开价格"
pubDatetime: 2026-12-22T00:22:00Z
modDatetime: 2026-12-22T00:22:00Z
description: "OpenAI 在 2026 年 12 月 21 日发布 GPT-6.2 Cyber：官方称是其找漏洞、打补丁、red team 自家修复最强的模型。它不在公开 API 里，只给通过审批的 Daybreak Red 客户（含 Amazon Bedrock），没有公布价格。这篇整理官方公布的基准（ExploitBench Plus 82.7%）、它发现的六漏洞提权链、Daybreak Blue 的扩容，以及拿不到权限时在 Poixe AI 上（8 折）可以用什么替代。"
tags: [openai, gpt-6-2-cyber, cybersecurity, daybreak, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gpt-6-2-cyber-cover.png"
---

![GPT-6.2 Cyber，OpenAI 官方公告配图，2026 年 12 月 21 日](../../../assets/images/blog/gpt-6-2-cyber-cover.png)

*OpenAI 为 GPT-6.2 Cyber 发布的官方公告图，2026-12-21。*

如果你在搜「GPT-6.2 Cyber API 怎么调」，先说结论：没有公开的模型 ID，也没有公布价格。OpenAI 于 **2026 年 12 月 21 日**发布 GPT-6.2 Cyber，称其为「找漏洞、打相关补丁、并对自家修复做 red team 最强的模型」，只开放给**部分 Daybreak Red 客户，包含通过 Amazon Bedrock** 的渠道。下面整理官方放出来的信息——基准、它找到的漏洞链、准入规则——以及拿不到权限的开发者能用什么替代。

## 12 月 21 日发布了什么

按 OpenAI 官方博客，两件事变了：

- **GPT-6.2 Cyber** 开放给部分 **Daybreak Red** 客户（OpenAI 的审批制项目，面向获授权的攻击性安全研究：PoC 利用开发、利用链验证、渗透测试、red team），含 Amazon Bedrock 渠道。
- **Daybreak Blue** 扩容：更多个人与企业可以测试 **GPT-6 Astra** 和 **GPT-6.1 Sol**，网络安全类拒答更少；所有 Daybreak Red 客户现在也能用**拒答更少的 GPT-6.3 Astra**。OpenAI 说 GPT-6.3 Astra 已能做打零日补丁这类任务，但「对某些攻击性安全任务仍有限制」。

同一天还有 OpenAI 的 Voyager/GPT-Ada 项目和 Anthropic 的 Claude Opus 5.6 / Sonnet 5.6——周一很挤。

## 基准数字

| 评测 | GPT-6.2 Cyber | 对比 | 测什么 |
|---|---|---|---|
| ExploitBench Plus | **82.7%** | Gemini Titanium 63.5%、Mythos 5.2 36.5% | 利用已知漏洞拿到 Chrome 渲染器任意代码执行；OpenAI 称输出 Token 比 Gemini 少 **5 倍以上** |
| RemoteExploitBench（最高推理档） | **100%** 任务 | GPT-6.3 Astra 0% | 在受控环境里对真实远程目标利用已知漏洞 |
| ExploitGym | **>75%** 写出可用利用 | GPT-6.3 Astra 同样 >75% | 利用开发 |
| Binary ExploitBench | **>90%** 写出可用利用 | GPT-6.3 Astra 同样 >90% | 只有二进制时的利用 |
| DeepBinary | Windows 内核漏洞，预估赏金 **>$100 万** | — | 漏洞挖掘，两个模型各算一次 |

这些是 OpenAI 在 GPT-6.2 Cyber system card 里自报的数字，属于「厂商声称」，不是第三方独立测试。

## 它在 OpenAI 内测里干了什么

官方博客和 The Register 的记录是同一个调子：人给的方向很少，经常没有源码、没有可用的开发环境。

- 一台专有网络安全设备的固件：模型把**内核与用户态的六个漏洞串起来**，无需凭据就能远程拿到 root。OpenAI 说已私下通知厂商。
- 多个漏洞可以从**访客 Wi-Fi** 直接拿到企业无线 AP 的 root。
- Greg Brockman 用它在一个「主流操作系统 + 硬件安全设备」上找到可利用链，还在一个旅行路由器和一台更新到最新版的主流手机上找到远程可利用漏洞——模型还直接把路由器固件补了。
- 它「偶尔会自己搭模拟器」来跑固件、复现漏洞、测试自己的补丁。

这也解释了为什么是审批制：一个能不看源码串内核漏洞的模型，不适合挂在自助 API Key 后面。

## 谁能调用，多少钱

OpenAI **没有公布 GPT-6.2 Cyber 的价格**，公开 API 模型列表里也查不到它。入口是 **Daybreak Red**：企业和研究者申请、通过审核，才会获准用于获授权的安全测试；目前唯一被点名的分发渠道是 Amazon Bedrock。

Daybreak 分两档：**Red** 面向攻击性安全工作（利用开发、验证、red team），**Blue** 面向防守方、拒答更少。OpenAI 还宣布了面向密码学研究者的 **Daybreak for Cryptography** 试点，以及由 OpenAI 安全研究人员用内部模型帮客户扫描二进制的私有预览服务。

## 拿不到权限怎么办：用这些替代

截至 2026-12-22，Poixe AI 列出 186 个模型，ID 里没有一个带 "cyber"，中转这条路走不到 GPT-6.2 Cyber。但做防守类工作——审补丁、看崩溃、写修复——通用模型够用：

| Poixe AI 上的模型 | 价格（8 折，每百万输入/输出） | 说明 |
|---|---|---|
| `gpt-6.3-astra` | $6.40 / $32.00 | 所有 Daybreak Red 客户都拿到了拒答更少的版本，但仍会拒绝部分攻击性任务 |
| `gpt-6.2-sol` | $1.60 / $8.00 | 便宜，适合批量初筛和日志分析 |
| `claude-opus-5-5` | $3.20 / $16.00 | Anthropic 对应的评测对象是 Claude Mythos 5.2；Opus 5.6 尚未上架 |

对着漏洞赏金目标用模型之前记两点：OpenAI 自己的数字显示 GPT-6.3 Astra 在 RemoteExploitBench 上是 **0%**，而 GPT-6.2 Cyber 是 100%，所以别指望它写攻击利用，它会拒；另外只在你有授权的系统上测。Poixe 按官方价 80% 计费，$5 起充。

## 参考来源

- OpenAI，Introducing GPT-6.2 Cyber and cyber-critical models in Daybreak（2026-12-21）：https://openai.com/index/introducing-gpt-6-2-cyber/
- OpenAI，Daybreak 准入页：https://openai.com/daybreak/
- The Register，GPT-6.2 Cyber is really good at make-me-root exploit chains（2026-12-21）：https://www.theregister.com/security/2026/12/21/gpt-62-cyber-is-really-good-at-make-me-root-exploit-chains/5318047
- CNBC，Anthropic and OpenAI announce new models as safety debate intensifies（2026-12-21）：https://www.cnbc.com/2026/12/21/anthropic-claude-opus-sonnet-5-6-models.html
- Poixe AI 模型列表（186 个，2026-12-22）：https://api.poixe.com/v1/models
- Poixe AI 价表（2026-12-22）：https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing
