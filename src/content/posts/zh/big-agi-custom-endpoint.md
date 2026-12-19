---
title: "Big-AGI 自定义模型与 API Key 配置：用 OpenAI 兼容端点接入 Poixe AI（2026）"
pubDatetime: 2026-12-19T15:05:00Z
modDatetime: 2026-12-19T15:05:00Z
description: "Big-AGI 接 Poixe AI 中转教程：在 OpenAI 服务里开启 Advanced，API Endpoint 填 https://api.poixe.com/v1，点 Models 扫描 186 个模型，打开 Direct Connection 直连，给不认识的模型手动补上下文和价格，附 401、CORS、模型不显示等排查。"
tags: [big-agi, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/big-agi-custom-endpoint-cover.png"
---

![Big-AGI 首页：Multi-Model, Zero Latency, Maximum Control](../../../assets/images/blog/big-agi-custom-endpoint-cover.png)

*Big-AGI 首页（2026-12-19 截图）。自带 Key 模式：每个 AI 服务一条 Key，用量由服务商计费。*

Big-AGI 是一个开源的多模型聊天工作台，跑在你自己拥有的 API Key 上。加一个服务商、填一条 Key，它的模型就会进入选择器；同一个问题可以丢给好几个模型并行回答，Big-AGI 本身不对 Token 用量抽成。

所以它很适合当一个聚合 Key 的前端。下面按 2026 年官方文档走一遍把 Poixe AI 当作自定义 OpenAI 兼容端点接进来的流程，重点讲两个最容易卡住的设置：**Direct Connection** 和模型元数据。

## 需要准备的东西

| 项目 | 值 |
|---|---|
| 客户端 | [app.big-agi.com](https://app.big-agi.com/)（托管版 Free / Pro）或自部署 Open（MIT） |
| 服务类型 | **OpenAI**（复用成自定义 OpenAI 兼容服务） |
| API Endpoint | `https://api.poixe.com/v1` |
| API Key | 你的 Poixe Key（`sk-...`） |
| 模型 ID | 以 `https://api.poixe.com/v1/models` 的原始字符串为准 |
| Poixe 口径（2026-12-19 核对） | 186 个模型，约 106 个免费，官方价 8 折，$5 起充 |

## 第一步：多建一个 OpenAI 服务

在添加服务的菜单里，**OpenAI** 会创建第一个 OpenAI 服务。要把这个位置指向中转网关，Big-AGI 不提供单独的"自定义服务商"类型，而是复用 OpenAI 这一项。

已经有一个 OpenAI 服务之后，条目上会多出一个小 **Add** 按钮（提示是 *Add another OpenAI-compatible service*）。点它就会出现副本，标签叫 **OpenAI #2**、**#3**，点标签就能改名，最长 32 个字符。最多可以并存十个副本，各有自己的端点、Key、名字和路由。这样你可以留一个槽给真正的 OpenAI Key，另一个槽给网关，互不覆盖。

## 第二步：填 Endpoint 和 Key

打开新建的服务，把 **Advanced** 开关打开，**API Endpoint** 是隐藏在里面必填字段。

| 字段 | 填什么 |
|---|---|
| API Endpoint | `https://api.poixe.com/v1` |
| API Key | 你的 Poixe Key（`sk-...`） |
| 名称 | `Poixe AI` |
| Direct Connection | 想让浏览器直连 Poixe 就打开（见第四步） |

Key 对 OpenAI 兼容端点来说一般是可选的——只有主机是 OpenAI 自己的时候才强制——但 Poixe 需要鉴权，照填即可。和其它客户端不同，Big-AGI 对 URL 写法比较宽容：末尾带 `/v1/` 会照原样保留，写成 `/api/v2` 这种别的版本就原样用，粘了整条 `.../v1/chat/completions` 会被裁回 `/v1` 这个 base；之后它自己拼接 `/chat/completions`、`/responses`、`/models`、`/images/generations`、`/audio/speech`。不过还是建议直接填干净的 base URL，少猜一步。

![Big-AGI 文档页：Connect any OpenAI-compatible endpoint 与 API Endpoint 规则表](../../../assets/images/blog/big-agi-custom-endpoint-2.png)

*Big-AGI 官方文档里自定义端点的说明：API Endpoint 字段会被怎样规整（2026-12-19 截图）。*

## 第三步：扫模型

点 **Models**。Big-AGI 带着你的 Key 请求 `GET https://api.poixe.com/v1/models`，端点返回什么就进模型列表——2026-12-19 是 186 个 ID，覆盖 Claude、GPT、Gemini、Grok、Qwen、DeepSeek、Kimi。这里不做严格校验，所以别的 API 方言多出来的字段不会让扫描失败。

有个小坑要知道：自定义端点通常不提供上下文长度、价格和能力标记。Big-AGI 不认识的模型会显示成 `? [<id>]`，给一个假设的上下文和最大输出，价格为空。它照样能用，只是数字要自己改。打开模型上的齿轮，进 **More... → Show Overrides**，手动填上下文长度、最大输出和价格（每项都有 Reset）。比如 `gemini-helium` 在 Google 那边是 1M 上下文的料，默认假设值做长文档可能就不够。

## 第四步：决定请求怎么走

**Direct Connection** 是国内用户和中转场景最该看的一个开关。

- **关闭（默认）：** 请求从 Big-AGI 的边缘服务器发到你的端点。用的仍然只有你填的 Key（部署方的 Key 永远不会被替换），但前提是 Big-AGI 的服务器能连到该主机。
- **打开：** 请求从你的浏览器直接发到端点，Key 存在浏览器里。要求端点对 Web 应用放行 CORS。

Poixe 能过浏览器预检：2026-12-19 实测 `OPTIONS https://api.poixe.com/v1/models`，带 `Origin: https://big-agi.com`，返回 `204`，`access-control-allow-origin` 回显该 Origin，`access-control-allow-methods` 为 `POST, OPTIONS, GET, PUT, DELETE`。所以在托管版上开 Direct Connection 是可行的。如果是自部署 Big-AGI Open 放在防火墙后或公司内网里，Direct Connection 基本是必须的——托管服务器当然连不进去。

## 费用

Big-AGI 说得很明白，有两笔账，只有一笔是他们的（[版本说明](https://big-agi.com/docs/choose-version)，2026-12-19 核对）：

| 版本 | 价格 | 内容 |
|---|---|---|
| Open | 免费，MIT 许可，自己部署 | 完整核心功能，新模型最先上，无账号无同步 |
| Free | big-agi.com 上 $0 | 用自己 Key 的托管版，只有账号 |
| Pro | $10.99/月 | 云端备份、多设备同步（1 GB）、删除对话 90 天找回、邮件支持 |
| Business | 联系销售 | 团队版 |

Big-AGI 不计量、不限速、不抽成模型用量。Token 账单来自发 Key 的一方——这里就是 Poixe。

Poixe 按厂商官方价 8 折计费（2026-12-19 核对）。同一个 Key 能覆盖的模型示例：

| 模型 ID | 官方价（输入 / 输出，每百万 Token） | Poixe（×0.8） |
|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `gemini-helium` | $1.50 / $7.50 | $1.20 / $6.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8.00 / $40.00 | $6.40 / $32.00 |

186 个 ID 里约 106 个免费，拿来测试 `? [id]` 特别方便：先用免费模型确认端点和 Key 通了，再换付费模型。

## 常见问题

**模型列表是空的，或者扫描失败。** 先查 API Endpoint，用 `https://api.poixe.com/v1`——不带 `/chat/completions`、不带尾部斜杠。再确认填的是 Poixe 的 Key 不是 OpenAI 的；每个 OpenAI 副本各自存 Key。

**报 Key / 权限错误。** 官方文档提醒，Key 要从各家的开发者控制台拿，不是消费级聊天订阅的账号。Poixe Key 形如 `sk-...`，在后台创建。

**Direct Connection 一处通、一处不通。** 打开时浏览器发请求，由端点的 CORS 策略决定；关闭时 Big-AGI 服务器发请求，由端点的可达性决定。按端点所在位置选对应的路由。

**模型能答但上下文觉得短，或者看不到花费。** 这是"不认识的模型"的默认表现。在模型齿轮里补上下文长度、最大输出和价格。

**想接不止一个网关。** OpenAI 兼容副本最多十个，改好名字，模型选择器才不会乱。

## 参考来源

- [Big-AGI 文档 — Connect any OpenAI-compatible endpoint](https://big-agi.com/docs/connect-custom-endpoints)（添加流程、最多十个副本、API Endpoint 规则、模型覆盖项、Direct Connection、网关说明；2026-12-19 核对）
- [Big-AGI 文档 — Connect Models](https://big-agi.com/docs/connect-models)、[Direct Connection](https://big-agi.com/docs/feature-direct-connection)
- [Big-AGI 文档 — Free, Pro, or your own instance](https://big-agi.com/docs/choose-version)（版本、Pro $10.99/月、计费方式）
- [Big-AGI 官网](https://big-agi.com/)、[GitHub 仓库](https://github.com/enricoros/big-AGI)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [Poixe 价格页](https://poixe.com/pricing)（186 个模型、约 106 个免费、8 折、$5 起充；2026-12-19 核对）
- 本站相关：[Msty Studio 自定义模型配置](/blog/posts/zh/msty-custom-model/)、[TypingMind 自定义模型配置](/blog/posts/zh/typingmind-custom-model/)、[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)
