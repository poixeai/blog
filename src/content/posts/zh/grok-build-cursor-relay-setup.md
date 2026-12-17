---
title: "Cursor 改名 Grok Build 后，中转 API 还能接吗？自定义 Base URL 配置（2026）"
pubDatetime: 2026-12-17T13:05:00Z
modDatetime: 2026-12-17T13:05:00Z
description: "Cursor 于 2026 年 11 月 30 日更名为 Grok Build，自定义 API 的设置没删，只是换了名字。OpenAI API Key 与 Override OpenAI Base URL 在哪、怎么填中转地址，以及三个会让你以为 Key 坏了的坑。"
tags: [cursor, grok-build, api-gateway, byok, 配置]
draft: false
ogImage: "../../../assets/images/blog/grok-build-cursor-relay-cover.png"
---

![Cursor is now Grok Build 官方公告页面](../../../assets/images/blog/grok-build-cursor-relay-cover.png)

*官方公告，2026 年 11 月 30 日：Cursor 成为 Grok Build 桌面应用。*

如果你在搜「Cursor 中转 API 怎么配」，然后照着教程打开 **Cursor Settings**，会发现菜单里根本没有这一项——不是设置被砍了，是产品改名了。2026 年 11 月 30 日，SpaceX 完成对 Anysphere 的 600 亿美元收购后，把 Cursor 桌面应用改名为 **Grok Build**。设置页几乎没动，包括那个用来接中转站的 OpenAI Base URL 覆盖。

下面是现在的入口、要填的字段，以及三个让人误判「Key 坏了」的地方。

## 设置位置：换了个名字，没换文件夹

打开 **Grok Build Settings → Models → API Keys**，找到 OpenAI 那一栏：

| 字段 | 填什么 |
|---|---|
| OpenAI API Key | 你的中转站 Key，记得把开关打开 |
| Override OpenAI Base URL | `https://api.poixe.com/v1` |
| 自定义模型 | 网关 `/v1/models` 里的完整模型 ID |

12 月 10 日的桌面版更新日志写了：设置搜索现在能同时找到 **API Keys** 和 **base URL** 设置，所以直接在设置里搜 `base URL` 是最快的定位办法。旧版本的菜单如果还叫 Cursor Settings，路径完全一样。

两个细节：地址必须以 `/v1` 结尾，而且**不要**自己加 `/chat/completions`，应用会补路径；Key 不要带 `Bearer ` 前缀，并且粘进去之后一定要打开 OpenAI API Key 的开关——只保存 Key 不打开开关，等于没配。

![Grok Build 官方文档：Bring your own API key](../../../assets/images/blog/grok-build-cursor-relay-2.png)

*Grok Build 官方文档列出的自带 Key 支持：OpenAI、Anthropic、Google、Azure、AWS Bedrock。*

## 模型 ID 要抄对

添加自定义模型后，开一个新对话，把 **Auto** 关掉，手动选中你刚加的模型。注意：聊天里能回话不代表走的是中转——去中转站后台看请求日志（Poixe 的日志页会显示模型、实际处理厂商和每次结算金额）才算确认。

模型 ID 各家写法不同。Poixe 上大部分 ID 用连字符而不是点号，直接拉一遍列表最稳：

```bash
curl -s https://api.poixe.com/v1/models | grep -o '"id":"[^"]*"' | head
```

选标准文本模型，别选生图或纯推理 ID——Grok Build 文档明确写了 OpenAI Key 只支持「standard, non-reasoning chat models」。走 Poixe 的计费是官方价乘以平台折扣（文档里举的例子就是 8 折），充值按美元结算。

## 三个坑，都不是 Key 的问题

### 1. Base URL 覆盖是全局的

**Override OpenAI Base URL** 一开，所有不以 `claude-` 或 `gemini-` 开头的模型都会发到你的中转地址，包括 Grok Build 自家模型。于是 Grok、Composer 会报 `This model does not support custom API keys`。没有单独的开关：用中转就开，用自带模型就关。

### 2. Claude 模型不走这个覆盖

以 `claude-` 开头的 ID 会走 Anthropic Key 那一栏，跟 OpenAI Base URL 无关。所以你没法用这个覆盖去调中转站的 Claude 模型——把中转 Key 填进 Anthropic 栏只会被发到 Anthropic 然后拒绝。想在终端里用中转的 Claude，用支持 Anthropic Messages 协议的客户端，比如 Claude Code 把 `ANTHROPIC_BASE_URL` 指向 `https://api.poixe.com`（Anthropic 端点不带 `/v1`）；走 OpenAI 协议的，Codex CLI、OpenCode、Aider、Continue 都支持自定义 `base_url`。

### 3. 套餐要允许自带 Key

Grok Build 文档列出的支持套餐是 Premium、Super、Ultra 以及旧的 Pro、Pro+、Ultra；Teams 和 Enterprise 还需要管理员打开 personal API keys，并且符合条件的第三方模型 token 即使自带 Key 也要按 $0.25 / 百万 token 收 Grok Build Token Rate。同一页还有个容易忽略的点：自带 Key 的请求仍由 Grok Build 服务器拼装 prompt，所以平台的零数据保留政策不适用。另外，Tab 补全永远用内置模型，自带 Key 只覆盖聊天模型。

## 报错对照表

| 报错 | 原因 |
|---|---|
| `401` | Key 错、被吊销或余额为空 |
| `404` / `Invalid URL` | Base URL 漏了 `/v1`，或者多了 `/chat/completions` |
| `Model name is not valid` | OpenAI API Key 开关没开，打开后要**新开**对话 |
| `does not work with your current plan or api key` | 开关没开，或套餐不支持自带 Key |
| 配好后自带模型全挂 | Override 忘了关 |

## 什么时候别在编辑器里折腾

Grok Build 的中转支持只走 OpenAI 兼容这一条路，覆盖聊天和 Agent 模型。如果你是 Claude Code / Codex 这类终端用户，直接让 CLI 连中转更省事：不挑套餐、支持流式、提示缓存和 120 秒请求窗口原样保留。

- **Claude Code**：`ANTHROPIC_BASE_URL=https://api.poixe.com`，Key 放 `ANTHROPIC_AUTH_TOKEN`
- **Codex CLI**：`base_url = "https://api.poixe.com/v1"`，`wire_api = "responses"`
- **OpenCode / Aider / Continue**：OpenAI 兼容 provider + `https://api.poixe.com/v1`

同一个 Key、同一份余额，不用买编辑器会员。

## 参考来源

- [Cursor is now Grok Build 官方公告（2026-11-30）](https://grok.com/news/cursor-is-now-grok-build)
- [Grok Build 文档：Bring your own API key](https://docs.grok.com/build/agents-window/help/models-and-usage/api-keys)
- [Grok Build 桌面版更新日志（12 月 10 日：设置搜索可找到 API Keys 与 base URL）](https://grok.com/product/build/changelog)
- [LLM Gateway 的 Grok Build 接入指南](https://llmgateway.io/guides/grok-build) 与 [UnoRouter 的 Cursor（Grok Build）指南](https://unorouter.com/en/docs/integrations/cursor)（社区对覆盖行为的验证）
- [Poixe 文档：模型计费与平台折扣](https://docs.poixe.com/cn/docs/models-pricing/pricing.md)、[账单充值](https://docs.poixe.com/cn/docs/dashboard/top-up.md)、[价格页](https://poixe.com/pricing)
