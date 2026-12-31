---
title: "anthropic-version 改成 2026-10-21，Claude 中转第一句就 400 Invalid anthropic-version：Anthropic Python SDK 2.x 默认头翻车（2026-12）"
pubDatetime: 2026-12-31T08:22:00Z
modDatetime: 2026-12-31T08:22:00Z
description: "pip install anthropic（2.25.0）把 base_url 指到 Claude 兼容中转，第一条请求就回 400 Invalid anthropic-version，提示只支持 2023-06-01。原因是 SDK 在 2.0.0 里把默认 anthropic-version 从 2023-06-01 换成了 2026-10-21，Anthropic 官方文档样例也跟着改了。实测两种可用修法、完整错误原文和一张请求头对照表。"
tags: [anthropic, claude-api, api-gateway, api-errors]
draft: false
ogImage: "../../../assets/images/blog/anthropic-version-2026-10-21-400-cover.png"
---

![Anthropic 官方 Messages API 参考页，2026-12-31 截：cURL 样例里的 anthropic-version 已是 2026-10-21，鉴权用 Authorization: Bearer](../../../assets/images/blog/anthropic-version-2026-10-21-400-cover.png)

*2026-12-31 截的 Anthropic 官方「Create a Message」样例：`anthropic-version: 2026-10-21`、`Authorization: Bearer $ANTHROPIC_API_KEY`。Anthropic Python SDK 2.x 默认发的就是这个值。*

现在装最新版 Anthropic Python SDK 接中转，第一句话就会撞墙：`pip install anthropic`（2.25.0），把 `base_url` 指到 Claude 兼容端点，发第一条 `messages.create`，返回 `400 Invalid anthropic-version`。

不是请求结构错了，也不是 Key 失效——是 SDK 默认发的版本头，中转还不认。

## SDK 现在默认发什么

Anthropic Python SDK 把默认版本写在 `anthropic/_constants.py` 里：

| SDK 版本 | `ANTHROPIC_API_VERSION` | 对只认 2023-06-01 的中转 |
|---|---|---|
| 1.17.0 | `2023-06-01` | 200，正常 |
| 2.0.0 → 2.25.0（当前最新） | `2026-10-21` | **400 Invalid anthropic-version** |

这个改动跟着 2.0.0 大版本进来。今天从 PyPI 下的每个 2.x wheel 里都还是 `2026-10-21`，Anthropic 官方 API 参考页的样例如今也写着同一个日期。

## 复现

```python
import anthropic

client = anthropic.Anthropic(api_key="YOUR_KEY", base_url="https://api.poixe.com")
msg = client.messages.create(
    model="claude-haiku-5-5",
    max_tokens=16,
    messages=[{"role": "user", "content": "Reply with the single word: ok"}],
)
```

2026-12-31 对 Poixe AI 的 Anthropic Messages 端点（`https://api.poixe.com/v1/messages`）实跑，直接抛：

```
anthropic.BadRequestError: 400 Invalid anthropic-version. Supported values: 2023-06-01 (or omit the header).
(path: /v1/messages, type: invalid_request_error)
```

同一请求改用 `curl` 配 `anthropic-version: 2023-06-01` 就 200，模型回 `Ok`；把 SDK 的默认头覆盖掉（见下文）也 200。

Poixe 的 Anthropic Messages 文档样例写的是 `2023-06-01`，并且标成必填，但实测这个端点比较宽容：完全不带 `anthropic-version` 也是 200。唯独带了一个**别的值**，会在路由之前就被拒掉。

![Poixe Docs：Anthropic Messages 页面，POST https://api.poixe.com/v1/messages，X-Api-Key 头与 anthropic-version 2023-06-01](../../../assets/images/blog/anthropic-version-2026-10-21-400-2.png)

*2026-12-31 截的 Poixe Anthropic Messages 文档：样例用 `anthropic-version: 2023-06-01`，而这也是带头时端点唯一接受的取值。图：docs.poixe.com。*

## 请求头对照表

下面每一行都是 `POST https://api.poixe.com/v1/messages`，模型 `claude-haiku-5-5` 或 `claude-sonnet-5-5`，测试时间 2026-12-31 16:02–16:19 CST：

| 请求头 / 请求 | 状态 | 返回 |
|---|---|---|
| `x-api-key: <key>` + `anthropic-version: 2023-06-01` | 200 | 正常 `message` 对象 |
| `Authorization: Bearer <key>`（不带 `x-api-key`） | 200 | 正常 `message` 对象 |
| 不带 `anthropic-version` | 200 | 不是必填 |
| `anthropic-version: 2026-10-21` | **400** | “Invalid anthropic-version. Supported values: 2023-06-01 (or omit the header).” |
| `anthropic-version: 1999-01-01` | 400 | 同一句 |
| `anthropic-beta: prompt-caching-2024-07-31` + `2023-06-01` | 200 | beta 头原样透传 |
| 不带 `max_tokens` | 400 | `max_tokens: Field required` |
| `POST /v1/messages/count_tokens` | 404 | `404 page not found` |

这条 400 是网关自己生成的，而且把允许的取值写在了消息里——不用猜，读报错就行。其他 Claude 兼容服务也一样：它们只钉一个版本字符串，SDK 里的日期它们没法自动跟着变。

## 两种能用的修法

**1. 在客户端覆盖请求头。** SDK 最后合并 `default_headers`，所以这行会覆盖 2.x 的默认值：

```python
client = anthropic.Anthropic(
    api_key="YOUR_KEY",
    base_url="https://api.poixe.com",
    default_headers={"anthropic-version": "2023-06-01"},
)
```

2026-12-31 实测：返回 200，`msg_011CiZUdqWpNZ57N7KcWAvnJ`，模型 `claude-haiku-5-5`，`stop_reason: end_turn`。业务代码不用改。

**2. 把 SDK 钉在 1.x。** 如果你没用 2.x 才有的功能，这是最省事的：1.17.0 还是发 `2023-06-01`，老的 requirements 里那套对着中转的脚本继续能跑。上线前先确认自己的安装里到底是哪个值：

```bash
python -c "from anthropic._constants import ANTHROPIC_API_VERSION as v; print(v)"
```

只用原始 HTTP 的话更简单：一直发 `2023-06-01`（或者干脆不带头）就行。

## 为什么会反复踩

Anthropic 用 `anthropic-version` 里的日期来选请求语义。官方一改日期，自家客户端在一个大版本里就跟上了；而中转和自建 proxy 得自己实现协议，通常只认一个值，于是 SDK 的一次大版本升级，就会让每条请求都变成 400——而且这条报错粗看还像鉴权错误。

给中转排查清单加一条：把 SDK 发的第一条 `POST /v1/messages` 连请求头一起打出来。如果 `pip install` 全新装完就不通、而 `curl` 通，先查版本头。

## 参考来源

- Anthropic API 参考 — Create a Message（样例请求头 `anthropic-version: 2026-10-21`）：https://platform.claude.com/docs/en/api/messages/create
- Anthropic Python SDK（`anthropic/_constants.py` 里的 `ANTHROPIC_API_VERSION`；2026-12-31 核对过 1.17.0、2.0.0、2.10.0、2.20.0、2.24.0、2.25.0 六个 wheel）：https://pypi.org/project/anthropic/
- Poixe Docs — Anthropic Messages 协议（端点、`X-Api-Key`、`anthropic-version: 2023-06-01`）：https://docs.poixe.com/cn/api-reference/text-api/anthropic-messages/overview
- 实测：`POST https://api.poixe.com/v1/messages`，2026-12-31 16:02–16:19 CST，`claude-sonnet-5-5` / `claude-haiku-5-5`，Python 3.14 + anthropic 2.25.0
