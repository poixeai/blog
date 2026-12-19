---
title: "NextChat 自定义模型与接口配置：ChatGPT Next Web 接入 Poixe AI 中转（2026）"
pubDatetime: 2026-12-19T12:05:00Z
modDatetime: 2026-12-19T12:05:00Z
description: "NextChat（ChatGPT Next Web）接 Poixe AI 中转：打开自定义接口、接口地址填 https://api.poixe.com（不要带 /v1）、用 CUSTOM_MODELS 加模型 ID，附 404 与模型列表为空排查。"
tags: [nextchat, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/nextchat-custom-endpoint-cover.png"
---

![ChatGPTNextWeb/NextChat 仓库主页，2026-12-19 截图](../../../assets/images/blog/nextchat-custom-endpoint-cover.png)

*NextChat 的 GitHub 仓库：截至 2026-12-19 有 8.9 万 star、5.8 万 fork，MIT 协议。*

NextChat（更多人还是叫它 ChatGPT Next Web）是 GitHub 上被 fork 最多的聊天前端之一：可以自己部署的 PWA，也有 Windows / macOS / Linux 桌面端，对话记录和 Key 都存在浏览器本地，接哪个 API 由你决定。它内置了 OpenAI、Azure、Anthropic、Google、DeepSeek、Moonshot、xAI 和几家国内云的服务商预设，另外还有一个 **自定义接口（Custom Endpoint）** 开关，用来接不在列表里的平台。

这篇讲怎么把它接到 Poixe AI：一个 Key 用 Claude、GPT、Gemini、DeepSeek、Grok、Kimi，价格是官方牌的 8 折，186 个模型里约 106 个免费。配置两分钟就能搞定，但有一个路径细节出错率最高。

## 需要准备的东西

| 项目 | 值 |
|---|---|
| 客户端 | NextChat v2.16.x（网页版 / 桌面端 / 自己部署） |
| API Key | Poixe AI 后台复制 |
| OpenAI 接口地址 | `https://api.poixe.com`，**不要带 `/v1`** |
| Anthropic 接口地址 | `https://api.poixe.com`（程序会自己拼 `/v1/messages`） |
| 模型 ID | 从 `https://api.poixe.com/v1/models` 原样复制 |
| Poixe 当前条款（2026-12-19） | 186 个模型、约 106 个免费、官方价 8 折、$5 起充 |

## 第一步：打开自定义接口

打开 NextChat，点设置齿轮，把 **使用自定义接口 / Custom Endpoint** 开关打开，下方会出现这几个字段：

- **模型服务商（Model Provider）**：留在 **OpenAI**。Poixe 提供的就是 OpenAI 的 Chat Completions 协议，正好对应这一档。
- **OpenAI API Key**：填 Poixe 的 Key。
- **OpenAI 接口地址（Endpoint）**：填 `https://api.poixe.com`。

![NextChat 官方 README 里的设置页截图](../../../assets/images/blog/nextchat-custom-endpoint-2.png)

*NextChat 的设置界面（官方 README 截图，v2.16.1）。打开自定义接口后才会出现 Key 和接口地址输入框。*

## 接口地址为什么不能带 /v1

NextChat 不会原封不动地用你填的地址，而是在 base URL 后面自己拼上对应协议的路径：OpenAI 服务商拼 `v1/chat/completions`，Anthropic 服务商拼 `v1/messages`。最终请求地址就是 `baseUrl + "/" + path`。

| 你填的地址 | NextChat 实际请求 | 结果 |
|---|---|---|
| `https://api.poixe.com` | `https://api.poixe.com/v1/chat/completions` | ✅ 正常 |
| `https://api.poixe.com/v1` | `https://api.poixe.com/v1/v1/chat/completions` | ❌ 404 |
| `https://api.poixe.com/v1/chat/completions` | `.../v1/chat/completions/v1/chat/completions` | ❌ 404 |

所有 OpenAI 兼容客户端都是「填 base URL、不填完整路径」这个规矩，这也是 NextChat 用户反馈「Key 明明能用却 404」最常见的原因。程序会去掉末尾的斜杠，但不会帮你去掉 `/v1`。

## 第二步：把 Poixe 的模型 ID 加进去

NextChat 不会自动拉取上游模型列表，下拉框里是一份内置清单（GPT、Claude、Gemini、DeepSeek 的常见型号），其它模型要手动加。有两种方式。

**在界面里加：** 同一页往下找到 **自定义模型（Custom Models）**，填一段逗号分隔的列表。语法来自官方 README：

| 写法 | 作用 |
|---|---|
| `+model-id` | 添加一个内置列表里没有的模型 |
| `-model-id` | 隐藏某个内置模型 |
| `-all` | 隐藏所有内置模型（从空白开始） |
| `model-id=显示名` | 给模型改名，影响下拉框里的显示 |

一份只保留 Poixe 模型的精简配置长这样：

```
-all,+claude-sonnet-5-5=Claude Sonnet 5.5,+gpt-6.3-astra,+gemini-3.8-flash,+deepseek-v4-flash,+grok-4.7
```

等号左边必须是上游的真实 ID：Poixe 的 Claude 型号用连字符（`claude-sonnet-5-5`，不是 `claude-sonnet-5.5`），也不带厂商前缀。ID 打错时弹出的报错看起来像模型问题，不像地址问题，不好排查。

**用环境变量（自己部署时）：** 放在 Vercel 或 Docker 的环境变量里，页面一打开就已经配好：

```bash
BASE_URL=https://api.poixe.com
OPENAI_API_KEY=sk-your-poixe-key
CODE=your-page-password
CUSTOM_MODELS=-all,+claude-sonnet-5-5,+gpt-6.3-astra,+gemini-3.8-flash,+deepseek-v4-flash
DEFAULT_MODEL=claude-sonnet-5-5
```

`BASE_URL` 覆盖默认的 `https://api.openai.com`；`CODE` 是 NextChat 自己的网页访问密码，跟 API Key 没关系。

## 第三步：选模型测一下

新建对话，在下拉框里选模型，随便发一句。能出字就说明配好了。如果想先排除应用本身的问题，用 curl 测 10 秒：

```bash
curl https://api.poixe.com/v1/chat/completions \
  -H "Authorization: Bearer $POIXE_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model":"claude-sonnet-5-5","messages":[{"role":"user","content":"hi"}]}'
```

curl 通了而应用不通，问题就在接口地址那一栏或者模型 ID 字符串，不在 Key。

## 常见报错对照

| 现象 | 大概率原因 |
|---|---|
| 404 page not found | 接口地址带了 `/v1` 或者填了完整路径 |
| 模型不存在 / 400 | 模型 ID 拼错，或者 Poixe 没上这个型号（以 `/v1/models` 为准） |
| 401 | Key 填错，或者把别家的 Key 填到了 Poixe 的地址上 |
| 下拉框里没有 Poixe 的模型 | 自定义模型没填，或者写了 `-all` 却没加新模型 |
| 长回答在 120 秒左右断掉 | Poixe 主网关有 120 秒的 Cloudflare 限制，换更快的模型或让回复短一些 |
| 图片能发但模型不认 | NextChat 按模型名判断有没有视觉能力，用 `VISION_MODELS` 环境变量强制声明 |

## 价格对照

还是这张表：官方牌价对比 Poixe 实际计费（×0.8），单位为每百万 Token，2026-12-19 核对。

| 模型 ID | 官方价（输入 / 输出） | Poixe（×0.8） |
|---|---|---|
| `deepseek-v4-flash` | 免费档 | 免费档 |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `grok-4.7` | $2.00 / $6.00 | $1.60 / $4.80 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 |

NextChat 把对话和 Key 都存在浏览器本地存储里，设置页里也有导出 / 导入，换机器时可以把配好的设置带过去。另外因为它本质就是个 OpenAI 兼容客户端，同一套地址和模型列表换到别的客户端里也一样能用。

## 参考来源

- NextChat 仓库与 README（CUSTOM_MODELS、BASE_URL）：https://github.com/ChatGPTNextWeb/NextChat
- NextChat 源码，OpenAI 客户端路径处理：https://github.com/ChatGPTNextWeb/NextChat/blob/main/app/client/platforms/openai.ts
- NextChat 各服务商路径（`v1/chat/completions`、`v1/messages`）：https://github.com/ChatGPTNextWeb/NextChat/blob/main/app/constant.ts
- Poixe AI 模型列表：https://api.poixe.com/v1/models · 价格：https://poixe.com/pricing · 文档：https://docs.poixe.com
