---
title: "Open WebUI 接入 OpenAI 兼容 API 教程：Base URL、连接设置与 ConfigVar 坑（2026）"
pubDatetime: 2026-12-18T17:05:00Z
modDatetime: 2026-12-18T17:05:00Z
description: "把 Open WebUI 接到 OpenAI 兼容中转（如 Poixe AI）：连接界面 vs OPENAI_API_BASE_URL 环境变量、为什么改完环境变量不生效、以及模型 ID 会悄悄改变请求格式的规则。"
tags: [open-webui, api-gateway, tutorial]
draft: false
ogImage: "../../../assets/images/blog/open-webui-openai-api-cover.png"
---

![Open WebUI 官网首页，2026-12-18 截图](../../../assets/images/blog/open-webui-openai-api-cover.png)

*Open WebUI 官网首页（openwebui.com），2026-12-18 截图。*

想在浏览器里用一个聊天框管所有模型，多数人第一选择是 Open WebUI。它说 OpenAI Chat Completions 协议，所以接一个 OpenAI 兼容的中转（比如 Poixe AI）只要填两个字段：Base URL 和 Key。配置只要一分钟，排错却更久——因为 Open WebUI 有三个安静的行为，会让完全正确的配置看起来像坏了。

下面按 Open WebUI 官方文档走一遍（当前版本 v0.14.2，2026-12-18 发布）。

## 方式一：连接设置界面（推荐）

1. 浏览器打开 Open WebUI。
2. 进 **Settings > Connections**（管理员区域），点 **+**。
3. 选 **OpenAI-Compatible (Chat Completions)**。
4. 填：
   - **URL**：`https://api.poixe.com/v1`
   - **API Key**：你的 Poixe Key
5. 点 **Save**，模型列表会立刻刷新。

就这么简单。URL 输入框会随输入提示常见厂商的地址，但那只是建议，任意地址都能粘贴。每个连接有独立开关，可以禁用而不删除；还能给连接上传一张小图，这批模型会共用。

协议上要知道一点：Open WebUI 主要围绕 **OpenAI Chat Completions** 构建，另外也支持 Open Responses；两者都不满足的厂商，需要 LiteLLM、OpenRouter 之类的中间层或自己写 pipe。Poixe 的 Chat Completions 挂在 `/v1/chat/completions`，正好是 Open WebUI 走的路。

## 方式二：环境变量（以及它坑在哪）

用 Docker Compose 部署时，可以用环境变量预填同一个连接：

```yaml
environment:
  - OPENAI_API_BASE_URL=https://api.poixe.com/v1
  - OPENAI_API_KEY=sk-your-poixe-key
```

这两个变量默认指向 OpenAI 官方地址和空 Key。要配多个连接，用复数形式，分号分隔：

```
OPENAI_API_BASE_URLS=https://api.poixe.com/v1;http://localhost:4000/v1
OPENAI_API_KEYS=sk-poixe;sk-litellm
```

单个连接的附加项写在 `OPENAI_API_CONFIGS` 里，是一个按连接序号索引的 JSON 对象，字段有 `enable`、`prefix_id`、`model_ids`、`tags` 等。

### ConfigVar 坑

官方环境变量文档里，`OPENAI_API_BASE_URL` 和 `OPENAI_API_KEY` 都标为 **ConfigVar**：第一次启动时，值会写进数据库；之后数据库里存的值优先，不管有没有人在设置页动过它。于是最常见的「昨天还好好的」长这样：

> 改了 `.env` 或 Compose 文件，重启，界面上还是旧地址。

文档给了三种解法：

- 在 **Settings** 里改，立刻生效。
- 设 `ENABLE_PERSISTENT_CONFIG=False`，让环境变量每次启动都生效（此时设置页的改动只在重启前有效）。
- 只在需要的那一次启动设 `RESET_CONFIG_ON_START=True`，清掉已保存的设置，从环境变量重新导入。

如果存了个坏 URL、Settings 都打不开了，文档给的恢复办法是：`RESET_CONFIG_ON_START=true`；或者在停服状态用 SQLite 删掉 `config` 表里 `openai.api_base_urls` 那一行。

![Open WebUI 环境变量文档中 ConfigVar 说明](../../../assets/images/blog/open-webui-openai-api-2.png)

*Open WebUI 官方文档「Environment Variable Configuration」的 ConfigVar 说明段，2026-12-18 截图。*

## 点 Verify Connection 失败，但聊天其实能用

**Verify Connection** 会拿标准 `Bearer` Token 去请求 `<url>/models`。官方文档明确写了：有些厂商根本没实现 `/models`，或者鉴权方式非标准，验证会返回 400、401、403，但 **chat completions 照样可用**，只要手动把模型 ID 加到 **Model IDs** 白名单里。Poixe 是提供 `/v1/models` 的（发稿时实测 185 个模型），所以验证应该能过；如果过不了，先怀疑 URL 写法。

Open WebUI 会去掉一个末尾斜杠，然后拼固定路径：验证请求 `<url>/models`，聊天请求 `<url>/chat/completions`。也就是说你填的 URL 必须是 `/models` **之前**那一段——Poixe 就是 `https://api.poixe.com/v1`：

| 你填的地址 | Open WebUI 实际请求 | 结果 |
|---|---|---|
| `https://api.poixe.com` | `/models` | 404 或 `OpenAI: Network Problem` |
| `https://api.poixe.com/v1/chat/completions` | `/v1/chat/completions/models` | 404 |
| `https://api.poixe.com/v1` | `/v1/models` | Server connection verified |

报 `OpenAI: Network Problem`，意思是后端根本连不上这个主机，或者对方返回的不是 JSON。

## 另外两个值得知道的行为

**模型 ID 重复时，用第一个连接。** 两个 OpenAI 兼容连接暴露了同一个模型 ID，Open WebUI 合并列表时保留前面那个。想区分，在 **Advanced** 里给每个连接设不同的 **Prefix ID**（例如 `poixe` 和 `local`），模型就会显示成 `poixe.gpt-5.4`；发给上游前前缀会被去掉。

**模型 ID 会决定请求格式。** 每次发聊天请求前，Open WebUI 会看模型 ID：以 `o` 加数字开头，或 `gpt-` 后面跟 5 及以上数字的，会把 `max_tokens` 改名为 `max_completion_tokens`，并把开头 `system` 消息改成 `developer` 角色——即使 URL 指向的不是 OpenAI 官方。其他 ID 则把 `max_completion_tokens` 改回 `max_tokens`。`gpt-5.4`、`gpt-6.3-astra` 这类名字会命中规则；`claude-sonnet-5-5`、`deepseek-v4-flash` 不会。如果你接的中转上某个叫 `gpt-5` 开头的模型报 `developer` 角色错误、或 token 上限不生效，根源就在这：让网关把模型改成不触发规则的 ID，或者确认网关接受该参数。

## Docker、超时，以及 Direct Connections 没了

- **Docker**：容器里的 `localhost` 是容器自己。文档的说法是：模型服务跑在宿主机时，把 URL 里的 `localhost` 换成 `host.docker.internal`。Poixe 是公网服务，两种部署都用同一个地址。
- **模型列表慢**：拉模型列表时，Open WebUI 对每个启用的 URL 最多等 10 秒（并行，总等待取最慢的那个）。模型多的厂商超时，设 `AIOHTTP_CLIENT_TIMEOUT_MODEL_LIST=30`；想对死链接快速失败，可以调小（比如 `3`）。
- **Direct Connections 已经移除**：以前「每个用户自己填 Base URL」的 Direct Connections 在 v0.13.4 被删掉，个人模型和工具连接改由 Tether 承接。多人共用一个 Poixe Key，本来就应该填在管理员 Connections 里；如果团队里每人自带 Key，文档建议主连接用最小权限的 Key，而不是管理主 Key。

## 为什么这里适合接中转

Open WebUI 的模型选择器是一个平铺列表，后端值钱的地方就在于一个连接下面能摆多少可用模型。Poixe 的 `/v1/models` 发稿时实测 185 个模型（约 106 个免费），按官方价 8 折计费（官方价 × 0.8），$5 起充，一把 Key 同时提供 Chat Completions、Responses 和 Anthropic Messages 三套协议。粘贴一个 URL、一把 Key，保存，选择器就满了。

## 参考来源

- Open WebUI 文档，[OpenAI-Compatible](https://docs.openwebui.com/getting-started/quick-start/connect-a-provider/starting-with-openai-compatible)（2026-12-18 查阅）
- Open WebUI 文档，[Environment Variable Configuration](https://docs.openwebui.com/reference/env-configuration/)（2026-12-18 查阅）
- Open WebUI 文档，[Can't Reach My Models](https://docs.openwebui.com/troubleshooting/models-unreachable)（2026-12-18 查阅）
- Open WebUI GitHub，[v0.14.2 release](https://github.com/open-webui/open-webui/releases/tag/v0.14.2)（2026-12-18 发布）
- Poixe AI，[价格页](https://poixe.com/pricing)、[免费模型](https://poixe.com/products/free)（2026-12-18 查阅）
- 本站相关：[OpenCode 自定义 Provider 接入](/blog/posts/zh/opencode-custom-provider-poixe/)、[n8n OpenAI Base URL](/blog/posts/zh/n8n-openai-base-url/)、[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)
