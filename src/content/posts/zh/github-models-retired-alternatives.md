---
title: "GitHub Models 停服了：旧脚本现在收到一个纯文本 OK，4 个替代方案怎么选（2026）"
pubDatetime: 2026-12-20T05:20:00Z
modDatetime: 2026-12-20T05:20:00Z
description: "GitHub Models 已于 2026-07-30 彻底停服，models.github.ai 实测只返回 OK。哪些代码会挂、迁移要改哪三处、4 个替代方案价格对比，一次说清。"
tags: [github-models, api-shutdown, migration, openai-compatible, free-tier]
draft: false
ogImage: "../../../assets/images/blog/github-models-retired-alternatives-cover.png"
---

![GitHub Docs：GitHub Models 已停服页面，正文写明 2026 年 7 月 30 日彻底退役](../../../assets/images/blog/github-models-retired-alternatives-cover.png)

*GitHub Docs 的 GitHub Models 页面（2026-12-20 截图）：整个产品页现在只剩三段停服公告。*

如果你去年写的脚本还在往 `https://models.github.ai/inference` 发请求，那它已经安静地挂了快五个月。GitHub 在 2026 年 7 月 30 日彻底关掉了 GitHub Models，现在这个端点一个模型都不服务。官方文档只剩三段话，让所有人改去 Microsoft Foundry 或 GitHub Copilot。

这篇就说三件事：GitHub 到底关了哪些东西、旧请求现在会收到什么（实测）、以及还能拿到 API Key 的 4 条路。

## GitHub 关了哪些东西，时间线

日期都来自 GitHub 官方 changelog：

- **2026 年 6 月**：GitHub Models 停止对新客户开放。
- **2026 年 7 月 1 日**：官宣彻底退役日期为 7 月 30 日，所有客户都受影响，包括还在用的老客户。
- **7 月 16 日、7 月 23 日**：两次计划内的短暂停服（brownout），让你提前发现自己的代码会断。
- **7 月 30 日**：彻底停服。Playground、模型目录、推理 API、自带 Key（BYOK）全部下线。

文档原话是：「As of July 30, 2026, GitHub Models has been fully retired. The playground, model catalog, inference API, and bring your own key (BYOK) are no longer available to any customer.」GitHub 还特意补了一句很多人没注意的：GitHub Models 和 GitHub Copilot 是两个独立服务，Copilot 不受影响。

![GitHub Changelog 2026-07-30：GitHub Models is now retired](../../../assets/images/blog/github-models-retired-alternatives-2.png)

*GitHub Changelog 的停服公告（2026-12-20 截图）：BYOK 也一起没了，连「借道 GitHub 调别家模型」这条路都堵死。*

## 旧代码现在会收到什么（2026-12-20 实测）

以前能跑的代码大概长这样：

```python
from openai import OpenAI

client = OpenAI(
    base_url="https://models.github.ai/inference",
    api_key=os.environ["GITHUB_TOKEN"],   # ghp_...
)

client.chat.completions.create(
    model="openai/gpt-4o",                 # 发布方/模型名
    messages=[{"role": "user", "content": "hi"}],
)
```

我在 2026-12-20 测了这个端点：`GET https://models.github.ai/catalog/models` 和 `POST https://models.github.ai/inference/chat/completions`（带 Bearer token）都返回 **HTTP 200，正文是 4 字节纯文本 `OK`**。没有 JSON，没有模型列表，也不是 401。

这比 404 更坑：OpenAI SDK 过了鉴权那一关，最后挂在 JSON 解析上，监控面板看到一片 200，日志看起来却像解析 bug。

## 迁移只需改三处

换成任何 OpenAI 兼容的替代品，改的字段只有三个：

| | GitHub Models（已停服） | Poixe AI（OpenAI 兼容） |
|---|---|---|
| Base URL | `https://models.github.ai/inference` | `https://api.poixe.com/v1` |
| API Key | GitHub PAT（`ghp_...`） | Poixe Key（`sk-...`） |
| 模型 ID | `发布方/模型`，如 `openai/gpt-4o` | 扁平的连字符 ID，如 `gpt-6.3-astra` |

```python
client = OpenAI(
    base_url="https://api.poixe.com/v1",
    api_key=os.environ["POIXE_API_KEY"],
)

client.chat.completions.create(
    model="claude-sonnet-5-5",
    messages=[{"role": "user", "content": "hi"}],
)
```

最容易踩的两个坑。一是 `/v1` 是 Base URL 的一部分，SDK 会自己拼 `/chat/completions`，漏掉 `/v1` 直接 404。二是 Poixe 的模型 ID 是扁平的：`claude-sonnet-5-5`，不是 OpenRouter 那种 `anthropic/claude-sonnet-5.5`。实时列表从 `GET https://api.poixe.com/v1/models` 拿（2026-12-20 是 186 个）。如果你用 Claude Code 之类 Anthropic Messages 协议的客户端，Base URL 是 `https://api.poixe.com`，**不带 `/v1`**，因为那个 SDK 自己会拼 `/v1/messages`。

## 4 个替代方案对比

| 方案 | 能拿到什么 | 代价 / 坑 |
|---|---|---|
| Microsoft Foundry | 官方指定的继承者；微软迁移文档说两边用同一套推理 API，通常只改端点和凭据 | 要 Azure 订阅，按订阅计费，不免费 |
| GitHub Copilot | GitHub / Copilot 工作流里能用各家模型 | 独立服务，不能直接替换 `models.github.ai` 的脚本 |
| OpenRouter | 一个 Key 多厂商模型 | 刷卡充值有 5.5% 手续费，免费模型限流 |
| Poixe AI | 一个 Key 186 个模型，约 106 个有免费日额度，官方价 8 折，$5 起充 | 用超免费额度要付费，本质是中转不是官方直连 |

说句实话：没有官方免费的平替。GitHub 自己的公告只给了两个付费/订阅产品，当年让 GitHub Models 出圈的「免费原型额度」是真的没了。

## 换过去要花多少钱

Poixe AI 按官方价 8 折计价。2026-12-20 从价格后端拿的快照，每百万 token：

| 模型 ID | 输入 | 输出 | 10 万输入 + 1 万输出 |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| gemini-helium | $1.20 | $6.00 | $0.180 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

186 个模型里约 106 个可以免费用，正好接上 GitHub Models 当年被砍掉的原型场景。GitHub Models 本身也不是无限量，是个按分钟、按天限流的免费层，所以这 106 个免费 ID 干的活差不多。

## 常见问题

- **GitHub Models 就是 GitHub Copilot 吗？** 不是。官方明确写了两个是独立服务，Copilot 照常可用。
- **旧的 GitHub Token 还能用在哪？** 哪都不行。BYOK 也一起退役了，没有任何靠 GitHub 鉴权调第三方模型的入口留下。
- **会不会恢复？** changelog 里没有任何迹象。页面、目录和 API 都标了 retired，域名现在对什么都回 `OK`。

## 参考来源

- [GitHub Changelog — GitHub Models is now retired（2026-07-30）](https://github.blog/changelog/2026-07-30-github-models-is-now-retired)
- [GitHub Changelog — GitHub Models is being fully retired on July 30, 2026（2026-07-01）](https://github.blog/changelog/2026-07-01-github-models-is-being-fully-retired-on-july-30-2026)
- [GitHub Docs — GitHub Models 停服公告](https://docs.github.com/en/github-models)、[Microsoft Learn — Migrate from GitHub Models to Microsoft Foundry Models](https://learn.microsoft.com/en-us/azure/ai-foundry/foundry-models/how-to/quickstart-github-models)（2026-12-20 核对）
- [Poixe 文档 — Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url)、[协议兼容](https://docs.poixe.com/en/api-reference/introduction/protocols)（2026-12-20 核对）
- [Poixe 模型列表](https://api.poixe.com/v1/models)（186 个）· [价格页](https://poixe.com/pricing)（8 折、$5 起充）· [免费模型](https://poixe.com/products/free)（约 106 个）（2026-12-20 核对）
- 本站相关：[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)、[OpenAI SDK base_url 配置](/blog/posts/zh/openai-sdk-base-url-relay/)、[186 个模型里 106 个免费](/blog/posts/zh/106-of-186-models-are-free-what-poixe-free-tier-covers/)
