---
title: "Codex CLI 报错 stream disconnected before completion：重试 1/5 是什么意思、7 个解决办法（2026 年 12 月）"
pubDatetime: 2026-12-25T09:25:00Z
modDatetime: 2026-12-25T09:25:00Z
description: "Codex CLI 和 Codex 桌面版会刷出 stream disconnected before completion 加 retrying 1/5 到 5/5：Transport error、websocket closed by server、Request blocked 三种变体各是什么原因，控制重试和空闲超时的四个配置项，以及结合 2026 年 12 月 issue 和 OpenAI 兼容中转的 7 个解决办法。"
tags: [codex, openai, troubleshooting, api-gateway, cli]
draft: false
ogImage: "../../../assets/images/blog/codex-stream-disconnected-before-completion-cover.png"
---

![GitHub issue openai/codex#3835，标题为 Stream disconnected before completion: Transport error，正文里是 retrying 1/5 到 5/5 的重试刷屏](../../../assets/images/blog/codex-stream-disconnected-before-completion-cover.png)

*openai/codex issue #3835，最早的「stream disconnected before completion: Transport error」报告（2026 年 12 月 25 日截图）。*

用 Codex 写代码时，回答到一半突然刷出一片黄色警告：

```
⚠️ stream error: stream disconnected before completion: Transport error: error decoding response body; retrying 1/5 in 181ms…
⚠️ stream error: stream disconnected before completion: Transport error: error decoding response body; retrying 2/5 in 368ms…
```

五次重试用完，这一轮就没了。它不是鉴权问题，而是最常见的 Codex 报错之一：2026 年 12 月 25 日在 `openai/codex` 里搜这句话，结果有 **814 条**；最早那条 [#3835](https://github.com/openai/codex/issues/3835) 攒了 92 条评论，2025 年 11 月才被 OpenAI 关掉。下面说清楚这串重试是什么意思、你遇到的是哪一种变体、以及真正能改的东西。

## stream disconnected before completion 是什么意思

Codex 和模型之间是流式连接（SSE，最近的报告里也有走 Responses 的 WebSocket）。正常情况下流要以 `response.completed` 结束；如果 socket 被关、响应体解不出来、或者服务端先掐断，Codex 不会立刻失败，而是按指数退避重试最多五次（原报告里是 181ms、368ms、737ms、1.63s、3.23s），五次都失败才把错误抛给你。

所以这跟你的提示词没关系。重试次数是客户端默认值，不是服务端限制，而且可以改（见下文）。也正因为如此，Wi-Fi 掉线、VPN 隧道断、端点过载、服务端拦截，四种情况的报错长得一模一样。

## 三种变体，三种原因

| 报错文字 | 含义 | 2026 年 12 月的报告 |
|---|---|---|
| `Transport error: error decoding response body` | 流到一半连接断了 —— 代理、VPN、NAT、移动网络抖动、空闲 socket | #3835（92 条评论）；#68442「多设备重连和 model discovery 超时」 |
| `websocket closed by server before response.completed` | 服务端在结束前关掉了 WebSocket，用户反馈「所有 gpt-6.3-astra 请求都这样」 | #69627，2026-12-20（Windows，Pro 100） |
| `Request blocked.` | 服务端直接回了拦截，不是传输失败；多见于重推理长回合 | #69490（跑几分钟后断开，没开 VPN）、#69099（一次证明过程里被拦两次）、#67815（gpt-6.3-astra persistent 模式 84% 的回合失败） |

第三种不属于网络排查，它和 [invalid_prompt / 安全拦截那批报告](/blog/posts/zh/codex-invalid-prompt-error/) 以及 #64618（服务端要求等 329–359 秒的重试）是一类。下面前 5 条针对前两种，第 6 条才是「Request blocked」的实话。

![在 openai/codex 仓库里搜索 "stream disconnected before completion"：814 条结果，按最新排序](../../../assets/images/blog/codex-stream-disconnected-before-completion-2.png)

*GitHub issue 搜索显示这句话在 openai/codex 里有 814 条结果，最新的来自 2026 年 12 月 20 日（2026-12-25 截图）。*

## 控制重试循环的四个配置项

官方 [config reference](https://developers.openai.com/codex/config-reference) 把它们放在 `model_providers.<id>` 下：

| 配置项 | 默认值 | 作用 |
|---|---|---|
| `stream_max_retries` | 5 | SSE 流中断的重试次数 —— 就是报错里的「of 5」 |
| `request_max_retries` | 4 | 普通 HTTP 请求的重试次数 |
| `stream_idle_timeout_ms` | 300000 | SSE 流的空闲超时（毫秒） |
| `supports_websockets` | — | 该服务商是否支持 Responses API 的 WebSocket 传输 |

OpenAI 在[高级配置文档](https://developers.openai.com/codex/config-advanced)的 Azure 示例里就是这么写的：`wire_api = "responses"`、`request_max_retries = 4`、`stream_max_retries = 10`、`stream_idle_timeout_ms = 300000`。

## 7 个解决办法

**1. 先升级 Codex CLI。** 最新版本是 **0.180.0**（2026 年 12 月 23 日发布）。#3835 报的是 0.38.0，OpenAI 修掉一批传输 bug 后才关的 issue；2026 年还出现同样文字，那是新问题，不是老 bug 没修。

**2. 用中转的话，给这个 provider 单独配重试和空闲超时。** Codex 默认会等满 5 分钟空闲超时，哪怕你的网关早就把静默的流掐了。把超时调短，300 秒的干等就变成 2 秒后重试：

```toml
model_provider = "poixe"

[model_providers.poixe]
name = "Poixe AI"
base_url = "https://api.poixe.com/v1"
env_key = "POIXE_API_KEY"
wire_api = "responses"
request_max_retries = 4
stream_max_retries = 10
stream_idle_timeout_ms = 120000
```

**3. 让空闲超时对齐服务商的硬上限。** Poixe 主接口在 Cloudflare 后面，有 **120 秒**强制超时，触发时返回的是 HTML 页面而不是 JSON。长时间思考的回合要么把 `stream_idle_timeout_ms` 压在 120000 以内，让 Codex 抢在 Cloudflare 之前重试；要么换裸机副接口 `api-eu-central-1-dc8.poixe.com` / `dc15`（不过 CDN，理论上约 600 秒）。已经被计费但超时的请求，可以用 [Recoveries API](/blog/posts/zh/recoveries-api-recover-timed-out-response/) 把结果取回来。完整地址表在 [Poixe Base URL 文档](https://docs.poixe.com/cn/api-reference/introduction/base-url)。

**4. 把一回合做小。** 12 月有两个 issue 都跟回合太大有关：#68271（中途触发的自动 compact 一直没结束）、#67815（gpt-6.3-astra 的 persistent 推理档 84% 回合失败）。降低 reasoning effort、等 `/compact` 跑完、大重构前新开一个 session。

**5. 修网络，不是加重试。** #3835 里有人只在第三方服务商上复现，最后靠在流里每 3 秒发一次 ping 解决；另一位 4G/5G 用户给 Codex 打上 40 秒 TCP keepalive 补丁后不再复现，OpenAI 工程师回复说只需要 `tcp_keepalive_interval`，因为客户端并不用 HTTP/2。实际做法：关掉 VPN/代理试试、优先有线而不是移动网络、别让机器休眠（#68938 报告 macOS 在跑回合时照样休眠，`prevent_idle_sleep` 无效）。

**6. 遇到「Request blocked.」就别再重试了。** 那是服务端拒绝，不是连接断。看 `codex --version` 和模型（#67815/#69627 都是 gpt-6.3-astra 为主），换 GPT-5.6 系模型试，然后用 `/feedback` 带上 feedback ID 上报 —— OpenAI 工程师在 #3835 里要的信息是：是否开 VPN、上下文多满、有没有图片输入、从发消息到报错隔了多久。

**7. 还没头绪就看自己的日志。** 中转会给出 `Poixe-Request-Id` 和 `Poixe-Error-Source` 响应头，超时的时候响应体是 `<!DOCTYPE html>` —— 这个特征在 [Poixe API 报错解读](/blog/posts/zh/poixe-api-errors-timeout-troubleshooting/) 里写过。看到 HTML 就该换端点或缩小回合，不是去改 Codex。

## 我们核对过的

2026 年 12 月 25 日 `GET https://api.poixe.com/v1/models` 返回 **188 个模型 ID**，包含 Codex 用户常接中转的 GPT-6 和 GPT-5.6 系列。上面四个重试/超时配置项是官方文档里的默认值；同一串 #3835 评论里还有人提到 Claude Code 是 10 秒流空闲超时、失败后重试一次——换 CLI 的话这几个旋钮也要看一眼。

## 参考来源

- openai/codex issue #3835「Stream disconnected before completion: Transport error」（2025-09-18 开，2025-11-18 关；报错原文、keepalive 排查）：https://github.com/openai/codex/issues/3835
- openai/codex issue #69627「websocket closed by server before response.completed」（2026-12-20）：https://github.com/openai/codex/issues/69627
- openai/codex issue #69490「Error 'stream disconnected before completion: Request blocked.'」（2026-12-20）：https://github.com/openai/codex/issues/69490
- openai/codex issues #67815（persistent 模式 84% 回合失败）、#68271（compact）、#68442（重连与 model discovery 超时）、#64618（容量重试延迟）、#68938（休眠）：https://github.com/openai/codex/issues/67815
- OpenAI Codex 文档 — Configuration Reference（重试与空闲超时键、默认值）：https://developers.openai.com/codex/config-reference
- OpenAI Codex 文档 — Advanced configuration（Azure provider 示例）：https://developers.openai.com/codex/config-advanced
- openai/codex 最新 release 0.180.0（2026-12-23）：https://github.com/openai/codex/releases/latest
- Poixe 文档 — Base URL（主接口 120 秒 Cloudflare 超时、裸机副接口、备用域名）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 文档 — 系统级错误与 `Poixe-Error-Source` 响应头：https://docs.poixe.com/cn/api-reference/introduction/errors/system
- Poixe AI — 模型列表 `GET https://api.poixe.com/v1/models`（188 个 ID，2026-12-25 核对）：https://poixe.com/pricing
