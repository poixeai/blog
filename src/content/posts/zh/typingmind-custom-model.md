---
title: "TypingMind 自定义模型与自定义 Endpoint 配置：接入 Poixe AI 中转（2026）"
pubDatetime: 2026-12-19T13:10:00Z
modDatetime: 2026-12-19T13:10:00Z
description: "TypingMind 接 Poixe AI 中转：两种配法（覆盖 OpenAI 内置 Endpoint / 手动添加自定义模型），Endpoint URL、Authorization 请求头、按 Token 定价怎么填，附 401、404 与 CORS 排查。"
tags: [typingmind, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/typingmind-custom-model-cover.jpg"
---

![TypingMind 的 Models → API keys 页面，展开 OpenAI 高级选项后可见 Chat Completions Endpoint、Responses API Endpoint、Whisper Endpoint 三个地址字段](../../../assets/images/blog/typingmind-custom-model-cover.jpg)

*TypingMind 的自定义接口在 Models → API keys → Show advanced options 里（官方文档截图）。*

TypingMind 是一个"自带 Key"（BYOK）的聊天前端：软件一次性买断，API Key 填在自己的浏览器里而不是存在别人服务器上，模型费用按 Token 直接付给模型厂商。对已经把所有请求收敛到一个 OpenAI 兼容地址的人来说，它缺的就是"告诉它地址填哪"这一步。

接 Poixe AI 有两种做法：改掉内置 OpenAI 服务商的接口地址，或者把模型一个一个手动加成自定义模型。前者快，后者能自己控制上下文长度、能力探测和费用估算。

## 需要准备的东西

| 项目 | 值 |
|---|---|
| 客户端 | TypingMind（网页版，个人授权） |
| API Key | Poixe AI 后台创建 |
| Chat Completions 地址 | `https://api.poixe.com/v1/chat/completions` |
| Responses API 地址 | `https://api.poixe.com/v1/responses` |
| Anthropic 风格 base（可选） | `https://api.poixe.com`，不带 `/v1` |
| 模型 ID | 以 `https://api.poixe.com/v1/models` 的原始字符串为准 |
| Poixe 口径（2026-12-19 核对） | 186 个模型，约 106 个免费，官方价 8 折，$5 起充 |

## 方法一：改内置 OpenAI 的接口地址

1. 左侧边栏点 **Models**，切到 **API keys** 标签页。
2. 把 Poixe 的 Key 填进 **OpenAI** 那一行。
3. 点 OpenAI 下面的 **Show advanced options**，会展开四个字段：**Org ID**（留空）、**Chat Completions Endpoint**、**Responses API Endpoint**、**Whisper Endpoint**。
4. 前两个换成上面的 Poixe 地址。Whisper 不用动——Poixe 不提供语音转写，转写还是得去 OpenAI 或别的平台单独用 Key。

TypingMind 官方在文档里专门提醒过：自定义 Endpoint 必须和 OpenAI 的 Chat Completion 接口 **100% 兼容**，否则应用功能可能不正常。Poixe 只做转发、不改写 payload，OpenAI Chat Completions 和 Responses 的请求都会原样送到上游，所以这两条路没问题。内置的 Claude、Google 两行也有高级地址字段，Claude 的 base 填 `https://api.poixe.com`，不要带 `/v1`。

方法一的缺点是：模型选择器里仍然是 OpenAI 自带的那份列表，Poixe 上有的、OpenAI 没有的模型 ID（或者更新的型号）就得用方法二。

## 方法二：手动添加自定义模型

点 Models 页右上角的 **Add custom model**，弹窗里选 **Create Manually**（另外两个页签是 **Import JSON** 和 **Import OpenRouter**），先填：

| 字段 | 示例 |
|---|---|
| Name | `Claude Sonnet 5.5 (Poixe)` |
| Model ID | `claude-sonnet-5-5` |
| Context Length | `1000000` |

然后切到 **Authentication** 标签页：

| 字段 | 值 |
|---|---|
| API Type | `OpenAI Chat Completions API` |
| Endpoint URL | `https://api.poixe.com/v1/chat/completions` |
| Authentication Type | `API Key via HTTP Header` |
| Header Key | `Authorization` |
| Header Value | `Bearer ` + 你的 Poixe Key（Bearer 后面有一个空格，别删） |

![TypingMind 的 Add Custom Model 弹窗：Name、Model ID、Context Length 和 Authentication 标签页里的 API Type、Endpoint URL](../../../assets/images/blog/typingmind-custom-model-2.jpg)

*Add Custom Model 弹窗。Endpoint URL 要填完整路径，不是 base 地址。*

剩下三个标签页按需设：

- **Pricing**：输入、输出、缓存读、缓存写每百万 Token 的价格，TypingMind 据此显示花费估算；推理 Token 按输出计费。
- **Capabilities**：把 **Auto check capabilities on save** 留着，保存时它会发几条测试请求探测视觉、工具调用、推理支持（会消耗一点点额度）。
- **Request Options**：**Route requests via TypingMind Cloud** 会把请求经 TypingMind 服务器转发。接 Poixe 不需要开——2026-12-19 实测，从 `https://www.typingmind.com` 发 `OPTIONS` 预检到 `https://api.poixe.com/v1/chat/completions`，返回 204 且 `access-control-allow-origin` 会回显请求来源，浏览器可以直接调。只有遇到 CORS 报错时再打开它。
- 最后点 **Test & Save**，测试通过后模型才会出现在选择器里。

## 一个 Key 的价格

2026-12-19 核对。官网价是厂商官方牌价，Poixe 按 8 折计费。

| 模型 ID | 官方价（输入 / 输出，每百万 Token） | Poixe（×0.8） |
|---|---|---|
| `deepseek-v4-flash` | 免费档 | 免费档 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `claude-opus-5-5` | $4.00 / $20.00 | $3.20 / $16.00 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 |

TypingMind 本身是买断制（官方文档列的 Standard $39、Extended $79、Premium $198），API 用量另算，所以上表就是全部边际成本。

## 常见报错

| 现象 | 处理 |
|---|---|
| Test & Save 返回 401 | Header Value 要以 `Bearer` 加一个空格开头，后面接完整 Key |
| 每个请求都 404 | Endpoint URL 填错了：要完整路径（`.../v1/chat/completions`），不是 base |
| 报 "Extra inputs are not permitted"（presence_penalty / frequency_penalty） | 把这个模型的参数全部恢复默认，有些模型不接受这些字段 |
| 浏览器里 "Failed to fetch" | 给该模型打开 Route requests via TypingMind Cloud 再测 |
| 回答到两分钟左右断掉 | Poixe 主接口有 Cloudflare 120 秒强制超时，开流式、缩短单轮或换更快的模型 |
| 选择器里找不到新模型 | 用 `/v1/models` 里的原始 ID 手动添加为自定义模型 |

## 参考来源

- TypingMind 文档，API Keys 与自定义模型：https://docs.typingmind.com/manage-and-connect-ai-models/set-up-api-keys
- TypingMind 文档，Add Custom Model 字段示例（Authentication 标签、Pricing、Cloud 路由）：https://docs.typingmind.com/manage-and-connect-ai-models/subq-savant-custom 和 https://docs.typingmind.com/manage-and-connect-ai-models/nvidia
- TypingMind 功能列表（Custom Endpoint & Proxy 与兼容性提示）：https://docs.typingmind.com/feature-list
- TypingMind 文档，常见问题（自定义模型参数报错）：https://docs.typingmind.com/troubleshooting/common-issues
- TypingMind 授权方案：https://docs.typingmind.com/quickstart/typingmind-license-plans
- Poixe AI 模型列表：https://api.poixe.com/v1/models · 价格：https://poixe.com/pricing · 文档：https://docs.poixe.com
