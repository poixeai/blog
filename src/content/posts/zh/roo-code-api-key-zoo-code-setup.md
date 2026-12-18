---
title: "Roo Code API Key 配置 2026：Roo 已停更，Zoo Code 沿用同一套 OpenAI Compatible 设置"
pubDatetime: 2026-12-18T00:05:00Z
modDatetime: 2026-12-18T00:05:00Z
description: "Roo Code 已于 2026 年 5 月 15 日关停，仓库只读。社区分支 Zoo Code（v3.102.0）接手，设置项完全一样。这篇讲清 API Key 怎么配、哪个 Base URL 能绕开 120 秒超时，以及「API request failed」一般是哪里出错。"
tags: [roo-code, zoo-code, coding-agents, api-gateway, setup]
draft: false
ogImage: "../../../assets/images/blog/roo-code-api-key-zoo-code-setup-cover.png"
---

![Zoo Code 官方文档 OpenAI Compatible 配置页](../../../assets/images/blog/roo-code-api-key-zoo-code-setup-cover.png)

*截图：Zoo Code 官方文档 OpenAI Compatible 页（2026-12-18 实拍）。Zoo Code 是接手 Roo Code 的社区分支，设置结构完全一致。*

「roo code api key」「roo code api request failed」这两个词每天还有人搜，但它们指的那个产品已经没了。**2026 年 5 月 15 日**，Roo Code 团队关停了 VS Code 插件、Roo Code Cloud 和 Roo Code Router，退还未用的云端余额，并把 GitHub 仓库设为只读；官方文档首页至今挂着「Extension Shutdown」提示，让用户转去 **Zoo Code** 或 **Cline**。

所以 2026 年再说「Roo Code API Key 配置」，只剩两种情况：你还在用最后那个归档版本，或者你已经换到了接手代码的社区分支 **Zoo Code**。两者读的是同一套设置，下面的配置对谁都适用。

## Roo Code 之后是谁

Zoo Code 由原 Roo 贡献者维护，保留了 Roo 的模式（Code、Ask、Architect、Debug、Orchestrator）、设置面板和 Apache-2.0 许可。项目是活跃的：**v3.102.0** 于 2026 年 12 月 12 日发布，仓库 12 月 17 日仍有提交，文档站安装按钮显示 13.39 万次下载。另一条路是 Cline——Roo 当初就是从 Cline 分出来的，它的 OpenAI Compatible 写法我们之前单独写过。

![Roo Code 文档首页的 Extension Shutdown 提示](../../../assets/images/blog/roo-code-api-key-zoo-code-setup-2.png)

*截图：Roo Code 文档首页（2026-12-18 实拍），提示写明「The Roo Code Extension was shut down on May 15th.」*

迁移设置只要两步：在 Roo Code 里打开设置点 **Export**，在 Zoo Code 里点 **Import Settings** 选中刚导出的文件。Zoo Code 会把内容合并进当前配置，API 配置档案、自定义模式和模型参数都能带过去。

## 配 API Key：Provider 选 OpenAI Compatible

打开 Zoo Code 面板，点齿轮图标，把 **API Provider** 设为 `OpenAI Compatible`。关键就三项：

- **Base URL**：OpenAI 兼容根地址，结尾带 `/v1`。Poixe AI 填 `https://api.poixe.com/v1`。文档特别强调，除非你真的在调 OpenAI，否则这里不该是 `https://api.openai.com/v1`。
- **API Key**：在 `poixe.com/token` 创建的令牌，原样粘贴（不加 `Bearer`，不加引号）。
- **Model**：精确模型 ID，从 `GET https://api.poixe.com/v1/models` 抄（2026-12-18 实测 185 个）。写代码常用：`gpt-5.3-codex`、`claude-sonnet-5-5`、`gemini-3.7-flash`、`kimi-k3`、`deepseek-v4-flash`、`qwen3-coder-480b-a35b-instruct`。

接着顺手填 **Model Configuration**，别留空：Max Output Tokens、Context Window、Image Support、Computer Use、Input Price、Output Price。Zoo Code 用价格字段估算花费，所以这里要填中转**折后**的价（Poixe 付费模型统一 8 折，即官方美元价的 80%），别填厂商官方价。Context Window 填错也是长任务失败的常见原因。

文档还有一条硬要求：Zoo Code 的 OpenAI Compatible 路线**只用原生 tool calling**，没有 XML 兜底。不支持 OpenAI 风格函数调用的模型根本用不了；只实现了一半 tools API 的供应商，表现出来就是工具调用报错，而不是一句清楚的提示。

## 按任务长短选 Base URL

这是大多数 Roo Code 教程没提、却决定长任务能不能跑完的一点。Poixe AI 同一把 Key、同一套协议有好几个入口：

| 入口 | 类型 | 超时 | 适用 |
|---|---|---|---|
| `https://api.poixe.com/v1` | 主接口，走 Cloudflare CDN | 强制 120 秒 | 默认，大多数任务 |
| `https://api-eu-central-1-dc8.poixe.com/v1` / `...dc15.../v1` | 副接口，裸机直连 | 无 120 秒限制，理论上限约 600 秒 | 长工具链、深度思考、长时间流式 |
| `https://de-fsn-std.api-px.com/v1` / `https://nl-ams-cn.api-px.com/v1` | 备用域名 | 无 120 秒限制 | 所在地区访问主域名不稳 |

副接口是单点，不是高可用集群——dc8 卡住就自己切 dc15。撞上 120 秒超时的时候，返回的是一张 **HTML 页面**而不是 JSON 报错，Agent 往往只报一句含糊的「API request failed」；而且这次请求可能已经扣费，Poixe 的 Recoveries 接口就是为了取回超时结果、避免重试再扣一次。

## 「API request failed」：看消息的后半句

Roo Code 和 Zoo Code 会把供应商返回的原文接在「API Request Failed」后面，后半句才是诊断依据。常见的对应关系：

| 提示 | 通常是 | 处理 |
|---|---|---|
| Invalid API Key | 粘贴被截断、令牌被禁用、同时带了两个鉴权头 | 重新粘贴，确认令牌启用 |
| Model Not Found | ID 拼错或模型已下线 | 从 `/v1/models` 重抄 |
| API request failed，返回 HTML 或 120 秒超时 | 主接口的 CDN 超时 | Base URL 换副接口或备用接口 |
| API request failed: 403 / invalid response body | Key 或模型不在该路由允许范围，或上游返回了非 JSON | 查令牌的模型范围与请求日志 |
| API request failed: 429 / 503 | 限流或上游容量不足 | 降速、重试或换模型 |
| 工具调用报错、一直卡在 API Request | 模型不支持原生 tool calling，或只实现了一半 | 换支持函数调用的模型 |

遇到计费或路由对不上的情况，去看中转的请求日志——里面记录了实际处理的模型、token 数和单次费用，比客户端自己的估算靠谱。

## 还值得折腾吗

如果你手上已有一份能跑的 Roo Code 配置，最省事的做法就是把设置导出进 Zoo Code，其它一个字不用改：provider 里还是同一个 Base URL 和同一把 Key。如果是新配，同三项在 Zoo Code、Cline 和大多数 OpenAI 兼容的 Agent 里都通用；一把 Poixe Key 同时覆盖 GPT、Claude、Gemini、Kimi、DeepSeek，付费模型 8 折，能免费调的模型见免费模型页。

## 参考来源

- Roo Code 文档 — Sunsetting Roo Code（插件、Cloud、Router 于 2026-05-15 关停）：https://docs.roocode.com/sunset
- Roo Code 仓库（2026-05-15 归档，只读）：https://github.com/RooCodeInc/Roo-Code
- Zoo Code 文档 — OpenAI Compatible Providers：https://docs.zoocode.dev/providers/openai-compatible
- Zoo Code 文档 — Roo to Zoo migration（Export → Import Settings）：https://docs.zoocode.dev/roo-to-zoo-migration
- Zoo Code 仓库与最新版本 v3.102.0（2026-12-12）：https://github.com/Zoo-Code-Org/Zoo-Code/releases
- Poixe 文档 — 接口地址（主接口 120 秒超时、副接口与备用接口）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 文档 — 模型价格与 8 折平台折扣：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe AI 价格页：https://poixe.com/pricing · 免费模型：https://poixe.com/products/free
- 模型列表：https://api.poixe.com/v1/models（2026-12-18 实测 185 个）
