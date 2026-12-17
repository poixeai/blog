---
title: "GPT-5 API 停用了：gpt-5 / o3 替换对照表、GPT-4o 截止日和中转站现状（2026）"
pubDatetime: 2026-12-17T16:15:00Z
modDatetime: 2026-12-17T16:15:00Z
description: "OpenAI 已于 2026 年 12 月 11 日关闭 gpt-5、gpt-5-mini、gpt-5-nano、gpt-5-pro、o3、o3-pro 的 API。替换对照表、2027 年 1 月 14 日 GPT-4o/4.1 截止日、微调 API 关停，以及为什么中转站列表里还能看到旧模型名。"
tags: [openai, gpt-5, api-migration, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/gpt-5-api-shutdown-cover.png"
---

![OpenAI Developers 的 Deprecations 页面：Upcoming deprecations 表里标注了 2027 年 1 月 14 日关停的 gpt-4o 和 gpt-4.1](../../../assets/images/blog/gpt-5-api-shutdown-cover.png)

*OpenAI Developers 的 Deprecations 页面，2026-12-18（北京时间）抓取。gpt-5 和 o3 的几行已经被移到「Past deprecations」。*

如果你的代码里还写着 `gpt-5`、`gpt-5-mini`、`gpt-5-nano`、`gpt-5-pro`、`o3` 或 `o3-pro`，从 **2026 年 12 月 11 日** 起这些请求已经拿不到结果了。OpenAI 在 2026 年 6 月 11 日发了下线通知，现在把这几行从「Upcoming deprecations」挪进了「Past deprecations」。下面是对照表、接下来的两个截止日，以及通过中转站调用时容易踩的一个坑。

## 2026 年 12 月 11 日停用的模型

| 已停用的模型 ID | OpenAI 推荐替换 |
|---|---|
| `gpt-5`、`gpt-5-2025-08-07` | `gpt-6.2-sol` |
| `gpt-5-mini`、`gpt-5-mini-2025-08-07` | `gpt-6.1-terra` |
| `gpt-5-nano`、`gpt-5-nano-2025-08-07` | `gpt-6-luna` |
| `gpt-5-pro`、`gpt-5-pro-2025-10-06` | `gpt-6.2-sol` + `reasoning.mode: pro`（Responses API） |
| `o3`、`o3-2025-04-16` | `gpt-6.2-sol` |
| `o3-pro`、`o3-pro-2025-06-10` | `gpt-6.2-sol` + `reasoning.mode: pro`（Responses API） |

微调模型跟着基座模型同一天下线。OpenAI 文档还专门说明：只涉及 ChatGPT 或 Codex 的退场通知不会给 API 定关停日期，上面这份是纯 API 侧的变更。

注意两个 Pro 模型不能只改个名字：它们要换到 `gpt-6.2-sol`，而且得在 **Responses API** 里把 `reasoning.mode` 设为 `pro`。在 Chat Completions 里只替换模型名和这个不是一回事。

## 下一个截止日：2027 年 1 月 14 日，GPT-4o 和 GPT-4.1

同一页的「Upcoming deprecations」里还有四个系列排在 **2027 年 1 月 14 日** 下线，替换模型都是 `gpt-6-luna`：

| 关停日期 | 受影响的模型 | 替换 |
|---|---|---|
| 2027-01-14 | `gpt-4o`、`gpt-4o-2024-08-06`、`gpt-4o-2024-11-20` | `gpt-6-luna` |
| 2027-01-14 | `gpt-4o-mini`、`gpt-4o-mini-2024-07-18` | `gpt-6-luna` |
| 2027-01-14 | `gpt-4.1`、`gpt-4.1-2025-04-14` | `gpt-6-luna` |
| 2027-01-14 | `gpt-4.1-mini`、`gpt-4.1-mini-2025-04-14` | `gpt-6-luna` |

另外两个日期也很近：`tts-1`、`tts-1-hd`、`gpt-4o-mini-tts` 在 **2027 年 1 月 6 日** 停用（替换 `gpt-realtime-2.1-mini`）；realtime 和音频模型在 **1 月 20 日**。如果你的产品从 2025 年起一直用 GPT-4o，1 月就是必须搬家的时候。

## 自助微调 API 也没了

文档确认，自助微调 API 和后台的 Fine-tuning 标签页已于 **2026 年 12 月 15 日** 关闭，比原定 2027 年 1 月 6 日的新任务截止日更早。`/v1/fine_tuning` 下的接口现在返回 **HTTP 410**，包括 `/jobs` 及其子路径、checkpoint 权限相关接口、`/alpha/graders/run`、`/alpha/graders/validate` 和 `/model_limits`。任务历史已经看不到。已有的微调模型还可以列出并继续推理，直到它的基座模型下线。

![OpenAI deprecations 页面的微调部分：Dec 15, 2026 关停说明和 HTTP 410 接口表](../../../assets/images/blog/gpt-5-api-shutdown-2.png)

*同一页面的微调部分，2026-12-18（北京时间）抓取。*

## 怎么在下线前查出所有受影响的模型 ID

OpenAI 给的做法很直接：

- 调 `GET /v1/models`（或单个模型接口），看 `shutdown_date` 字段。`null` 表示还没公布下线日期，有具体日期就说明有截止时间。
- 搜自己的代码、CI 脚本、eval 断言和提示词配置，找精确的模型 ID，嵌套引用也别漏。搜 `gpt-5` 会同时命中 `gpt-5.6` 这类新名字，所以要按完整字符串核对。
- 切流量前拿代表性任务跑新旧模型对比，比较质量、延迟和「每个成功任务的成本」。旧模型已经关了就用手头保存的输出和耗时当基线。

## 通过中转站调用时的一个细节

很多人是经由 API 网关调 OpenAI 模型，这里有个很实际的细节：网关返回的模型列表不会在 OpenAI 关停的同一刻自动消失。**2026 年 12 月 18 日（北京时间）**实测，Poixe AI 的 `/v1/models` 返回 185 个模型，里面仍列着 `gpt-5`、`gpt-5-mini`、`gpt-5-nano`、`o3`、`o3-mini`、`gpt-4o`、`gpt-4.1` 这些旧 ID，同时也有替换后的 `gpt-6.2-sol`、`gpt-6.1-terra` 和 `gpt-6-luna`。

「在列表里」不等于「官方 API 还在提供」。新项目直接用现在的 GPT-6 型号，别把旧 ID 抄进新代码。Poixe 的计费是厂商官方价乘平台折扣（文档里举例用 8.0 折），充值 $5 起，OpenAI 兼容的 base URL 是 `https://api.poixe.com/v1`，Anthropic Messages 的 base URL 是不带 `/v1` 的 `https://api.poixe.com`。同一把 Key 能调 Claude、GPT、Gemini 和 DeepSeek，迁移只是改模型 ID，不用重新开户。

## 参考来源

- OpenAI Developers，Deprecations：https://developers.openai.com/api/docs/deprecations （2026-12-18 北京时间读取）
- OpenAI API 参考，Models（list / retrieve，`shutdown_date`）：https://developers.openai.com/api/reference/resources/models/methods/list
- Poixe AI 模型列表：https://api.poixe.com/v1/models （2026-12-18 北京时间读取，185 个）
- Poixe AI 文档：https://docs.poixe.com
- Poixe AI 定价页：https://poixe.com/pricing
