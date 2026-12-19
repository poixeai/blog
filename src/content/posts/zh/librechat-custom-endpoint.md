---
title: "LibreChat 自定义 API 接入教程：librechat.yaml 配置 Poixe AI / OpenAI 兼容服务商（2026）"
pubDatetime: 2026-12-19T09:06:00Z
modDatetime: 2026-12-19T09:06:00Z
description: "一步配好 LibreChat 自定义端点：librechat.yaml 写法、.env 里放 API Key、Docker 挂载、models.fetch 拉模型列表，以及「自定义端点不显示」「Missing API Key」等常见报错的解决办法。"
tags: [librechat, api-gateway, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/librechat-custom-endpoint-cover.png"
---

![LibreChat GitHub 仓库页面（2026-12-19 截图）](../../../assets/images/blog/librechat-custom-endpoint-cover.png)

*LibreChat-AI/LibreChat 的 GitHub 仓库页，2026-12-19 截图：48.4k star，MIT 协议，当天仍有提交。*

LibreChat 是开源自托管的 AI 聊天前端：一套界面接入 OpenAI、Claude、Gemini、DeepSeek 甚至本地模型，带多用户登录、Agent、MCP 工具和文件检索。如果你已经在用中转 / 聚合网关（比如 Poixe AI），最省事的一点是：**任何 OpenAI 兼容的 `/v1` 接口，在 LibreChat 里都能当「自定义端点」接进来**。`librechat.yaml` 里写一段配置、`.env` 里放一个 Key，网关上的模型就会出现在下拉列表里。

下面以 Poixe AI（`https://api.poixe.com/v1`）为例，换成 OpenRouter、Ollama 或自建代理，字段完全一样。

## 需要准备什么

| 项目 | 值 |
|---|---|
| LibreChat | 自托管（Docker 或 npm），`librechat.yaml` 配置版本 `1.3.19` |
| 配置文件 | 项目根目录的 `librechat.yaml`（也可用 `CONFIG_PATH` 指定路径） |
| 密钥文件 | `.env`，YAML 里用 `${变量名}` 引用 |
| Base URL | `https://api.poixe.com/v1`，不要带 `/chat/completions`，不要结尾斜杠 |
| Poixe 计费（2026-12-19） | `/v1/models` 186 个模型、约 106 个免费、官方价 8 折、$5 起充 |

## 三个文件各管什么

自定义端点涉及三个文件：`librechat.yaml` 定义端点（名字、`baseURL`、模型列表、显示设置）；`.env` 存 API Key，供 YAML 引用；Docker 部署还需要 `docker-compose.override.yml` 把 YAML 挂进容器。官方 Docker 栈里还带 Admin Panel，可以在浏览器里改同一份配置，改完不用重启，适合配置跑通后的日常维护。

![LibreChat 官方文档 Custom Endpoints 页面（2026-12-19 截图）](../../../assets/images/blog/librechat-custom-endpoint-2.png)

*官方 Custom Endpoints 文档页，2026-12-19 截图，示例同时演示了 OpenRouter、Ollama 和 Anthropic 兼容网关的写法。*

## 第一步：挂载文件、填 Key

Docker 部署必须把 `librechat.yaml` 挂载进容器；本地 npm 跑的话放在项目根目录即可。

```yaml filename="docker-compose.override.yml"
services:
  api:
    volumes:
      - type: bind
        source: ./librechat.yaml
        target: /app/librechat.yaml
```

然后在 `.env` 里加一行：

```bash filename=".env"
POIXE_KEY=sk-你的-poixe-key
```

## 第二步：写 librechat.yaml

```yaml filename="librechat.yaml"
version: 1.3.19
cache: true
endpoints:
  custom:
    - name: 'Poixe AI'
      apiKey: '${POIXE_KEY}'
      baseURL: 'https://api.poixe.com/v1'
      models:
        default: ['deepseek-v4-flash', 'gemini-3.8-flash', 'claude-sonnet-5-5']
        fetch: true
        fetchTimeoutMs: 10000
      titleConvo: true
      titleModel: 'deepseek-v4-flash'
      modelDisplayLabel: 'Poixe'
```

几个关键字段：

- **`apiKey`**：`${POIXE_KEY}` 从 `.env` 读；写 `user_provided` 则让每个登录用户在界面里填自己的 Key，LibreChat 会加密保存；直接写明文 Key 也能用，但不推荐。
- **`baseURL`**：OpenAI 兼容接口的根地址，`/chat/completions` 和 `/models` 由 LibreChat 自己拼。若你填的是完整补全地址，需要同时加 `directEndpoint: true`。
- **`models.default`**：必填，至少一个模型；即使开了 `fetch: true`，它也是拉取失败时的兜底列表。
- **`models.fetch`**：设为 `true` 会从 `/v1/models` 拉实时列表（2026-12-19 Poixe 返回 186 个 ID）。默认超时 5000ms，网关慢可以调 `fetchTimeoutMs`（最大 300000）。
- **`titleConvo` / `titleModel`**：自动生成会话标题用的模型，建议指向便宜的或免费的模型，避免标题消耗主力额度。
- **`dropParams`**：删掉上游不接受或会报错的默认参数，例如 `['stop', 'user', 'frequency_penalty', 'presence_penalty']`。

## 第三步：重启并验证

改完配置必须重启：Docker 用 `docker compose down && docker compose up -d`，本地用 `npm run backend`。配置只在启动时读取。重启后打开模型下拉框，应该能看到「Poixe AI」及其模型。起不来时用 `docker compose logs api` 看 schema 校验报错。

## 自定义端点不显示？先查这几点

这是最常见的反馈，而且官方文档特意说明了为什么日志是干净的：LibreChat 只保留同时具备 `name`、`baseURL`、`apiKey`、`models` 四个字段的端点，**少任何一个都会被静默丢弃，既不报错也不写日志**。按顺序排查：

1. 四个字段拼写正确，并且缩进在 `endpoints.custom` 列表里面。
2. `models.default` 至少有一个模型——留空会直接导致启动失败。
3. `name` 不要重复，同名（忽略大小写）会静默覆盖前一个。
4. Docker 部署确认 override 文件真的挂载了 YAML。
5. 文件里其它位置有 schema 错误会拖垮整个服务，一个坏块能让所有自定义端点一起消失。

另外要注意：`.env` 里缺变量**不会**让端点消失。端点仍然显示，只是第一条消息才报错 `Missing API Key for <endpoint>`（或 `Missing Base URL for <endpoint>`）。这和「不显示」是两种不同的问题。

## 费用：经转发的模型单价

Poixe 按官方价 0.8 折计费，$5 起充。2026-12-19 每百万 Token 价格：

| 模型 | 官方价（输入 / 输出） | Poixe 价（输入 / 输出） |
|---|---|---|
| `deepseek-v4-flash` | 免费 | 免费 |
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 |
| `gemini-3.8-flash` | $0.75 / $3.75 | $0.60 / $3.00 |
| `claude-sonnet-5-5` | $2.00 / $10.00 | $1.60 / $8.00 |
| `kimi-k3` | $2.94 / $14.71 | $2.35 / $11.77 |

## 想走 Claude 原生 Messages 协议

再写一段，加 `provider: 'anthropic'`，`baseURL` 填 `https://api.poixe.com`（不带 `/v1`），加 `headers: { anthropic-version: '2023-06-01' }`，`fetch: false`。官方文档提醒：`provider: anthropic` 只用于真正说 Anthropic Messages 协议的端点；只是售卖 Claude 模型的 OpenAI 兼容网关，继续用上面的普通自定义端点写法即可。

## 常见错误对照

| 现象 | 大概率原因 |
|---|---|
| 下拉框里没有自定义端点 | 配置块字段不全被静默丢弃、缩进错、名字重复 |
| 端点能看到，发消息失败 | `.env` 少了 `${变量}` → `Missing API Key for <endpoint>` |
| 401 / 密钥无效 | Key 填错、过期，或无权访问所选模型 |
| 402 | 网关账户余额不足 |
| 只列出部分模型 | `fetch: true` 超时（调大 `fetchTimeoutMs`），回退到了 `models.default` |
| 404 | `baseURL` 多写了 `/chat/completions`，删掉或加 `directEndpoint: true` |

## 参考来源

- LibreChat 文档：Custom Endpoints 快速开始 — https://www.librechat.ai/docs/quick_start/custom_endpoints
- LibreChat 文档：librechat.yaml — https://www.librechat.ai/docs/configuration/librechat_yaml
- LibreChat 文档：Custom Endpoint 字段说明 — https://www.librechat.ai/docs/configuration/librechat_yaml/object_structure/custom_endpoint
- LibreChat 文档：Your First Chat（API Key 与 user_provided） — https://www.librechat.ai/docs/quick_start
- GitHub 仓库信息 — https://api.github.com/repos/LibreChat-AI/LibreChat（2026-12-19 查询）
- Poixe AI 模型列表与价格 — https://api.poixe.com/v1/models 与 https://poixe.com/pricing（2026-12-19 查询）
