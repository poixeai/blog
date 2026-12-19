---
title: "Chatbox API Key 怎么配置：自定义 OpenAI 兼容服务商、Base URL 与模型选择（2026）"
pubDatetime: 2026-12-19T04:20:00Z
modDatetime: 2026-12-19T04:20:00Z
description: "手把手把自备 API Key 填进 Chatbox：添加自定义提供方、API Host 与 API Path 的正确写法、模型 ID 与能力开关，以及 401、404、429 和「检查」失败的排查。"
tags: [chatbox, openai-compatible, api-gateway, setup]
draft: false
ogImage: "../../../assets/images/blog/chatbox-api-key-cover.jpg"
---

![Chatbox AI 官网首页](../../../assets/images/blog/chatbox-api-key-cover.jpg)

*Chatbox AI 官方产品图（chatboxai.app，2026-12-19）。客户端本身免费开源，付费的 Chatbox AI 套餐和自备 API Key 是两回事。*

Chatbox 是很多人先装的 AI 客户端：Windows、macOS、Linux、iOS、Android 和网页全平台，对话记录默认存在本地，内置 20 多家模型服务商。社区版免费开源（GPLv3），而且只要某个服务商说的是 OpenAI Chat Completions 协议，就算不在官方列表里也能接进来——这一步恰恰是大多数教程没讲的。

下面是把自带 API Key 接进 Chatbox 的完整步骤、导致 404 最多的 API Host / API Path 写法错误，以及各个报错码到底是什么意思。

## 开始前准备三样东西

- **API Key**：在服务商控制台创建。Poixe AI 的充值 $5 起。
- **API Host**：带 `/v1` 的基础地址。Poixe 是 `https://api.poixe.com/v1`。
- **模型 ID**：必须是服务商真实提供的。以 `GET /v1/models` 返回的为准，中转站的 ID 一般是连字符（`claude-haiku-5-5`），不是点号（`claude-haiku-5.5`）。

这个过程**不需要 Chatbox AI 授权**。License 只解锁内置的「Chatbox AI」服务商；自备 Key 在免费客户端上就能用。

## Chatbox 添加自定义服务商：一步步来

1. 打开 **Settings（设置）→ Model Provider（模型提供方）**，点列表底部的 **Add**。
2. 在服务商选择弹窗里滚到 **Custom additions**，选 **Add Custom Provider**（Configure a custom OpenAI-compatible provider）。
3. 起个名字，比如 `Poixe AI`；**API Mode** 选 **OpenAI API Compatible**（另一个选项是 Google Gemini Compatible）。
4. 填连接信息：
   - **API Key**：粘贴你的 Key。眼睛图标可以切换明文，注意首尾不要带空格。
   - **API Host**：`https://api.poixe.com/v1`
   - **API Path**：`/chat/completions`
   - 看下面的 **Preview** 一行，应该正好是 `https://api.poixe.com/v1/chat/completions`。
5. 往下滚到 **Models**，点 **New**。填 **Model ID**（从 `/v1/models` 原样复制）、昵称、模型类型 `Chat`，以及模型文档里的上下文窗口和最大输出 Token。视觉、工具调用等能力开关只在模型支持时勾；不勾的模型会被当成纯文本模型。
6. 点 **Check** 测连接，**Save** 保存，回到对话页在模型选择器里选中新模型即可开聊。

![Chatbox 自定义服务商配置面板](../../../assets/images/blog/chatbox-api-key-2.jpg)

*Chatbox 官方配置指南里的自定义服务商面板（2026-12-19 截图）。官方示例用的是 ZenMux，字段排布对任何 OpenAI 兼容中转站都一样。*

## API Host 和 API Path：最容易踩的 `/v1/v1`

Chatbox 会把两个字段拼起来：`API Host + API Path`。下面两种写法都能通：

| API Host | API Path | 最终请求地址 |
|---|---|---|
| `https://api.poixe.com/v1` | `/chat/completions` | `https://api.poixe.com/v1/chat/completions` |
| `https://api.poixe.com` | `/v1/chat/completions`（默认值） | `https://api.poixe.com/v1/chat/completions` |

出错的是混用：Host 填了 `https://api.poixe.com/v1`，Path 又留着默认的 `/v1/chat/completions`，拼出来就是 `/v1/v1/chat/completions`，直接 404——看着像鉴权问题，其实只是路径写错了。保存前一定看一眼 Preview。换个中转站也是同理：文档说 base URL 带 `/v1`，就把 `/v1` 写进 Host，Path 写 `/chat/completions`。

## 模型怎么选，多少钱

Poixe AI 官方价 8 折，2026-12-19 实测 `/v1/models` 共 185 个模型，其中约 106 个免费。下面是当天公开价格接口的 8 折价（每百万 Token，美元）：

| 模型 ID | 适合 | 输入 / 输出 |
|---|---|---|
| `claude-haiku-5-5` | 日常对话、翻译 | $0.08 / $0.40 |
| `gemini-3.8-flash` | 便宜的长上下文 | $0.60 / $3.00 |
| `gemini-4-hydrogen` | 通用助手 | $1.20 / $6.00 |
| `claude-sonnet-5-5` | 写代码、长文档 | $1.60 / $8.00 |
| `gemini-4-neon` | 多模态、较难任务 | $2.40 / $12.00 |
| `kimi-k3` | 中文长上下文 | $2.35 / $11.77 |

第一次测试建议先用小模型：只要能正常回复，Key、Host、Path 就全对了，再换贵的模型。

## 报错排查：401、404、429 和 Check 失败

Chatbox 的错误文档按常规分法：4xx 是客户端问题（请求格式、鉴权、额度），5xx 是服务端问题。实际最常见的是这些：

- **Check 失败或 401 / 400「Incorrect API key provided.」**：Key 不对、过期、被撤销，或者复制时带了空格。如果错误信息写着来自系统而不是上游，说明是网关自己拒的 Key，重新生成再粘一次。
- **404**：基本是路径问题——`/v1/v1` 重复、少了 `/chat/completions`，或者模型 ID 在该服务商不存在。用同一把 Key 请求 `GET /v1/models` 对一遍 ID。
- **429**：限流或额度用尽。降低请求频率或并发；翻译类场景一次操作可能连发好几个请求。
- **502 / 503**：上游返回无效响应或过载。等一会儿重试，或换一个模型；超长生成也可能撞上网关超时。
- **一般连接错误**（Chatbox 官方排查页）：新建一个对话、检查代理/防火墙，公司网络找 IT 放行。如果模型不支持视觉，要在 **Settings → Default Models** 里设置 **Image text recognition（OCR）**，否则传图片没有可用路径。
- **Improve Network Compatibility** 是服务商面板里的开关。官方提示只在确实连不上时开，因为它可能降低连接速度。

也可以在 Chatbox 外面先用一条 curl 验证 Key：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-haiku-5-5","messages":[{"role":"user","content":"ping"}]}'
```

curl 能通、Chatbox 不通，那问题就在服务商面板里——先回头核对 Preview 地址和模型 ID，再去动网络。

## 参考来源

- [Chatbox 文档 — 模型配置](https://docs.chatboxai.app/guides/providers.md)
- [Chatbox 文档 — 常见错误代码](https://docs.chatboxai.app/faq/faq/error-codes.md)
- [Chatbox 指南 — ZenMux 配置（自定义服务商字段示例）](https://chatboxai.app/en/guide/byok/zenmux)
- [Chatbox 指南 — 故障排查](https://chatboxai.app/en/guide/faq/troubleshooting)
- [Chatbox 社区版 README](https://github.com/chatboxai/chatbox)
- [Poixe AI 模型列表接口](https://api.poixe.com/v1/models) 与 [docs.poixe.com](https://docs.poixe.com)
- [Poixe AI 价格页](https://poixe.com/pricing)
