---
title: "GPT-5.6 Sol / Terra 12 月 23 日从 ChatGPT 和 Codex 下线：换成什么、API 还能不能用（2026）"
pubDatetime: 2026-12-22T19:25:00Z
modDatetime: 2026-12-22T19:25:00Z
description: "OpenAI 11 月 23 日的公告今天（2026-12-23）生效：GPT-5.6 Sol 从 ChatGPT Chat 下线，Sol 和 Terra 从 ChatGPT Work 和 Codex 下线。Codex 会把旧线程自动切到 GPT-6.2 Sol 和 GPT-6.1 Terra，Daybreak Blue 仍可用 Sol、UAE 推理区仍可用 Terra，Luna 保留；OpenAI API 目录里 gpt-5.6-sol / gpt-5.6-terra 照常可用。附迁移对照表和每百万 Token 账单。"
tags: [openai, gpt-5-6-sol, gpt-5-6-terra, codex, model-retirement]
draft: false
ogImage: "../../../assets/images/blog/gpt-5-6-sol-terra-retirement-cover.png"
---

![ChatGPT 与 Codex 更新日志 2026-12-02：Retiring GPT-5.6 Sol and Terra in Codex，以及 GPT-5.6 Sol → GPT-6.2 Sol、GPT-5.6 Terra → GPT-6.1 Terra 的对应关系](../../../assets/images/blog/gpt-5-6-sol-terra-retirement-cover.png)

*截图：learn.chatgpt.com/docs/changelog（2026-12-02 条目），2026-12-23 抓取。*

OpenAI 给 GPT-5.6 Sol 和 Terra 定的下线日期就是今天，**2026 年 12 月 23 日**。公告写在 11 月 23 日的 Model Release Notes 里；Codex 的更新日志从 12 月 2 日开始倒计时——那天 Sol 和 Terra 已经从大多数用户的模型选择器里拿掉了。如果你还有 Codex 线程或者 `config.toml` 里写着 `gpt-5.6-sol` / `gpt-5.6-terra`，下面就是今天会发生的事、替换成什么，以及唯一完全不受影响的那部分。

## 哪些下线、在哪里、换成什么

| 模型 | ChatGPT Chat | ChatGPT Work 与 Codex | OpenAI API | Codex 里的替代 |
|---|---|---|---|---|
| GPT-5.6 Sol | 2026-12-23 下线 | 2026-12-23 下线 | 仍在目录（不在弃用表） | `gpt-6.2-sol` |
| GPT-5.6 Terra | Chat 里本来就不提供 | 2026-12-23 下线 | 仍在目录（不在弃用表） | `gpt-6.1-terra` |
| GPT-5.6 Luna | Chat 里本来就不提供 | 保留 | 仍在目录 | 不需要 |

OpenAI 公告里写明了两个例外：**12 月 23 日之后 GPT-5.6 Sol 仍然可以通过 Daybreak Blue 使用**（就是 GPT-6.2 Cyber 所在的那个计划）；**UAE 推理区的 workspace 暂时继续保留 GPT-5.6 Terra**。GPT-5.6 Luna 在 Work 和 Codex 里不下线。

## Codex 今天具体会做什么

更新日志写得很清楚：已有线程可以继续用，但「从 12 月 23 日起，Codex 会在你下次在受影响线程里发消息时自动切换模型」。切换是单向的、发生在你下一次发送时——没有确认弹窗，也没法在那个线程里继续用旧模型。

想避免被打个措手不及，下次发送前先改自己的配置：

```toml
# ~/.codex/config.toml — 原来是：
# model = "gpt-5.6-sol"

model = "gpt-6.2-sol"
```

命令行里写死模型的脚本也一样：

```bash
codex --model gpt-6.2-sol          # 交互模式
codex exec -m gpt-6.2-sol "review the current diff"
```

GPT-6.1 Terra 要求 Codex CLI 0.159.0 及以上。workspace 默认值、托管配置、自定义 agent、定时任务里如果还写着 `gpt-5.6-sol` 或 `gpt-5.6-terra`，建议直接 grep 一遍——这和 OpenAI 10 月 GPT-5.5 下线时给的建议一样。

## 为什么 API 完全不受影响

OpenAI 的 API 和 ChatGPT 走两块表，API 文档的 Deprecations 页原话是：「这些生命周期状态描述的是模型在 OpenAI API 里的可用性。只覆盖 ChatGPT 或 Codex 的下线公告，不会设定 API 的关闭日期。」

![OpenAI API 的 Deprecations 页面 Overview：只覆盖 ChatGPT 或 Codex 的下线公告不会设定 API 关闭日期](../../../assets/images/blog/gpt-5-6-sol-terra-retirement-2.png)

*截图：developers.openai.com/api/docs/deprecations，2026-12-23 抓取。*

12 月 23 日核对：`gpt-5.6-sol` 和 `gpt-5.6-terra` 都不在 upcoming deprecations 表里（那张表现在从 2027 年 1 月的 `tts-1` 到 2027 年 1 月的 GPT-4o / GPT-4.1 系列）。它们出现在表里，只是因为 2026 年 4 月那批下线模型的「推荐替代」写的是它们。用 API Key 而不是 ChatGPT 登录的话，今天你的请求不会有任何变化。

## 替代模型的价格

好消息是，两个替代品每 Token 都比被替换的模型便宜。官方牌价，以及同一批模型在 Poixe AI 上的 8 折价（2026-12-23 快照，`/v1/models` 共 188 个 ID，`gpt-5.6`、`gpt-5.6-sol`、`gpt-5.6-terra`、`gpt-5.6-luna` 都还在列）：

| 模型 | 官方 输入 / 输出（每百万） | Poixe 8 折 输入 / 输出 | 20 万输入 + 1 万输出，官方 | 同题，Poixe |
|---|---|---|---|---|
| `gpt-5.6-sol`（ChatGPT/Codex 下线） | $5 / $30 | $4.00 / $24.00 | $1.30 | $1.04 |
| `gpt-6.2-sol`（替代） | $2 / $10 | $1.60 / $8.00 | $0.50 | $0.40 |
| `gpt-5.6-terra`（Work/Codex 下线） | $2 / $12 | $1.60 / $9.60 | $0.52 | $0.42 |
| `gpt-6.1-terra`（替代） | $1 / $5 | $0.80 / $4.00 | $0.25 | $0.20 |
| `gpt-5.6-luna`（保留） | $0.20 / $1.20 | $0.16 / $0.96 | $0.052 | $0.042 |
| `gpt-6-luna` | $0.10 / $0.50 | $0.08 / $0.40 | $0.025 | $0.02 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 | $2.00 | $1.60 |

按单价算，Sol → GPT-6.2 Sol 输入降 60%、输出降 67%；Terra → GPT-6.1 Terra 两项都直接对半。Poixe 的缓存输入同样 8 折：GPT-6.2 Sol $0.08，GPT-6.1 Terra $0.04。上面 20 万输入 + 1 万输出的例子，Codex 默认从 Sol 切到 GPT-6.2 Sol，官方价一轮从 $1.30 降到 $0.50。

## 迁移时容易踩的坑

- **旧线程和写死的设置。** 写死 `gpt-5.6-sol` 或 `gpt-5.6-terra` 的地方，要么被 Codex 静默切走，要么在按模型选择器校验的客户端里直接报错。把 `~/.codex/config.toml`、项目里的 `.codex/`、CI 脚本、自定义 agent 都 grep 一遍。
- **effort 档位不会自动平移。** GPT-6.2 Sol、GPT-6.1 Terra 有自己的 reasoning effort 区间；给 Sol max 档调好的 prompt，换到替代模型上不一定等价。先拿两三个真实任务复跑再放心切。
- **API 是另一条产品线。** 网关或脚本里用 `gpt-5.6-sol` 的照常能用，在 Poixe 上仍然是 $4.00/$24.00 每百万——而这已经是更新的 GPT-6.2 Sol 的 2.5 倍。如果当初只是因为配置里写着才继续用 Sol，今天正好顺手比一下价。
- **API 侧下一个日期：** 2027 年 1 月的两批下线（1 月 6 日 TTS 模型、1 月 14 日 GPT-4o 与 GPT-4.1 系列）是弃用表上接下来真正印出来的关闭日期。

## 参考来源

- OpenAI Help Center · Model Release Notes（2026-11-23 下线公告；2026-10-26 GPT-6.1 Terra 定价；2026-07-09 GPT-5.6 Sol 发布）：https://help.openai.com/en/articles/9624314-model-release-notes
- ChatGPT & Codex changelog · Retiring GPT-5.6 Sol and Terra in Codex（2026-12-02）：https://learn.chatgpt.com/docs/changelog#codex-2026-12-02-gpt-56-retirement
- ChatGPT Learn · Models（GPT-5.6 Sol and Terra retirement；GPT-6.1 Terra 需 Codex CLI 0.159.0）：https://learn.chatgpt.com/docs/models
- OpenAI API 文档 · Deprecations（生命周期说明与 upcoming 列表，2026-12-23 读取）：https://developers.openai.com/api/docs/deprecations
- Poixe AI 模型列表与价格源（2026-12-23 快照）：https://api.poixe.com/v1/models · https://backend.poixe.com/api/tool/price_v2 · https://poixe.com/pricing
