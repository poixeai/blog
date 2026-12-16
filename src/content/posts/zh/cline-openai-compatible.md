---
title: "Cline 接入中转 API 教程：OpenAI Compatible、Base URL 与模型配置（2026）"
pubDatetime: 2026-12-16T20:00:00Z
modDatetime: 2026-12-16T20:00:00Z
description: "Cline 的 OpenAI Compatible 只要填三项：Base URL、API Key、Model ID。怎么把它指到中转站、Model ID 写什么、模型配置里的价格字段怎么填才不乱报花费，四种报错各是什么意思，一篇说清。"
tags: [cline, coding-agents, api-gateway, setup]
draft: false
ogImage: "../../../assets/images/blog/cline-openai-compatible-cover.png"
---

![Cline 官方文档 OpenAI Compatible 配置页](../../../assets/images/blog/cline-openai-compatible-cover.png)

*截图：Cline 官方文档 OpenAI Compatible 页（2026-12-17 实拍）。页面顶部公告写着 Cline 正并入 Replit，Cline credits 与 ClinePass 可用至 2027 年 1 月 15 日。*

Cline 是少数愿意接**任意** OpenAI 兼容端点的编程 Agent——不用等厂商进它的支持列表。所有事情都收在一个叫 **OpenAI Compatible** 的 provider 选项里，只需要三样：Base URL、API Key、Model ID。下面是把 Cline 接到中转（以 Poixe AI 为例）的配置方法，以及怎么让 Cline 显示的花费跟账单对得上。

## 设置在哪

打开 Cline 面板，点 ⚙️，把 **API Provider** 选成 `OpenAI Compatible`，然后：

- **Base URL**：中转的 OpenAI 兼容根地址。Poixe AI 是 `https://api.poixe.com/v1`（这里 `/v1` 不能少；Claude Code 的 `ANTHROPIC_BASE_URL` 相反，不带 `/v1`）。
- **API Key**：在 `poixe.com/token` 创建的令牌，原样粘贴。不要加 `Bearer` 前缀，不要加引号。
- **Model**：填精确的模型 ID，比如 `gpt-5.3-codex`、`claude-sonnet-5-5`、`gemini-3.7-flash`。

「Use Azure Identity Authentication」保持不勾——那是给 Azure 托管身份的路径，用 API Key 的中转不走这个。

![Poixe 文档 Base URL 页展示主端点](../../../assets/images/blog/cline-openai-compatible-2.png)

*截图：Poixe 文档 Base URL 页。主端点是 `https://api.poixe.com/`，OpenAI 兼容客户端在后面接 `/v1`。*

## 为什么中转能直接用

Cline 的 OpenAI Compatible provider 说的是 OpenAI **Chat Completions**，Poixe AI 直接收这个协议。它的协议文档写得很清楚：系统不做协议转换——Chat Completions 请求直接走厂商官方提供的 Chat Completions 兼容实现，不是先换成别的协议再转回来。对 Agent 来说这点很关键，工具调用的 payload 和 `finish_reason` 不会在转换里丢。同一个 Key 还同时支持 Responses、Anthropic Messages 和 Gemini Content，以后换 provider 只是下拉框改一下，不用再开账号。

2026-12-17 平台在列 **186 个模型**，其中 **106 个**可免费调用；付费模型统一 **8.0 折**——官方美元价的 80%——预付费余额 **$5** 起充。

## Model ID 写什么

别猜，直接从 `GET https://api.poixe.com/v1/models` 里抄。几个常用来写代码的，以及 8 折后的每 1M tokens 单价（输入 / 输出，2026-12-17 快照）：

| 模型 ID | 折后 每 1M 输入 / 输出 | 适合 |
|---|---|---|
| gpt-5.3-codex | $1.40 / $11.20 | 大重构、多文件修改 |
| claude-sonnet-5-5 | $1.60 / $8.00 | 长上下文、细致修改 |
| gemini-3.7-flash | $0.60 / $3.00 | 便宜的 plan / act 循环 |
| gpt-5.1-codex-mini | $0.20 / $1.60 | 搜文件、小补丁 |
| gpt-5-nano | $0.04 / $0.32 | 总结文件、低成本杂活 |

命名不统一：Claude 用连字符（`claude-sonnet-5-5`），Qwen coder 是全名，有些带日期后缀。如果 Cline 报「Model Not Found」，九成是 ID 写错。

## 顺手填一下 Model Configuration

Cline 文档里 Model Configuration 有四项高级参数，值得花 30 秒，因为 Cline 用它们估算花费、控制请求大小：

- **Max Output Tokens**、**Context Window**：按模型规格填，免得 Cline 要的超出端点上限。
- **Image Support**、**Computer Use**：模型确实支持图片或能开浏览器才勾；勾错了得到的是莫名其妙的失败，不是清晰报错。
- **Input Price / Output Price（每百万 token）**：Cline 的花费显示是拿你自己填的数乘出来的。要填上面**折后**的价（8.0 折），别填厂商官方价，否则 Cline 会高估 20%。

Cline 唯一不知道的是这次请求最终由哪家上游厂商处理。不指定时 Poixe 走 `default` 路由，有些模型有多家标准价。要做准账，看中转自己的日志（3 天保留，每条带 token 与费用字段），别用客户端估算。

## 点 Verify，然后读懂四种报错

在 Cline 设置里点 **Verify**。Cline 的排错清单列了四种结果，在中转上都能对上号：

| Cline 的提示 | 在中转上通常是 |
|---|---|
| Invalid API Key | 粘贴时 Key 被截断、令牌被禁用，或者同时传了多个鉴权头（中转返回 400） |
| Model Not Found | Model ID 拼错，或该 ID 不在 `/v1/models` 里 |
| Connection Errors | Base URL 少了 `/v1`，或网络路径到不了端点 |
| Unexpected Results | 有回答但模型不是预期那个——看日志里的处理模型 |

还有一种要记住：长 Agent 回合失败、返回一段 HTML 而不是 JSON，那是中转的 120 秒 CDN 超时，不是配置坏了。盲目重试可能被扣两次钱，中转的恢复接口（Recoveries）就是为这种情况准备的。

## 花几毛钱跑第一次

给 Cline 用的令牌设上额度（令牌设置支持美元上限、过期时间、速率限制和模型范围），先给个只读任务比如「解释这个目录」，然后打开日志看一眼：prompt、completion、缓存 token 对得上，费用列显示 8 折后的数字，就算配好了。以后要把 Cline 换成别的 Agent，同一套三项照样能用。

## 参考来源

- Cline 文档 — OpenAI Compatible provider（设置、模型配置、排错）：https://docs.cline.bot/provider-config/openai-compatible
- Poixe 文档 — 接口地址（Base URL）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 文档 — 文本接口协议兼容性（不做协议转换）：https://docs.poixe.com/cn/api-reference/introduction/protocols
- Poixe 文档 — 创建令牌（额度、过期、限制）：https://docs.poixe.com/cn/docs/dashboard/create-tokens
- Poixe 文档 — 模型价格与 8.0 折：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI 价格页：https://poixe.com/pricing
- Poixe AI 免费模型：https://poixe.com/products/free
- 模型列表：https://api.poixe.com/v1/models（2026-12-17 实测 186 个）
