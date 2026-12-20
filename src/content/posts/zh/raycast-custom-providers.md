---
title: "Raycast AI 自定义 Provider 配置：用 providers.yaml 接 Poixe AI，一把 Key 用 186 个模型（仅 Pro，2026）"
pubDatetime: 2026-12-20T01:30:00Z
modDatetime: 2026-12-20T01:30:00Z
description: "Raycast AI 的 Custom Providers 可以用 ~/.config/raycast/ai/providers.yaml 接任何 OpenAI 兼容端点：仅 Pro 可用，Key 留在本机，不消耗 Raycast AI 额度。本文给出接 Poixe AI（186 个模型、官方价 8 折）的完整配置、abilities 开关与排错清单（2026-12-20 核对）。"
tags: [raycast, custom-provider, openai-compatible, api-key, providers-yaml, tutorial]
draft: false
ogImage: "../../../assets/images/blog/raycast-custom-providers-cover.png"
---

![Raycast Quick AI 的模型选择器里出现自定义 Provider 的模型](../../../assets/images/blog/raycast-custom-providers-cover.png)

*Raycast 官方截图：自定义 Provider 的模型和 Raycast AI 自带模型出现在同一个选择器里。来源：manual.raycast.com，2026-12-20。*

Raycast AI 有两条引入外部模型的路：**Bring Your Own Key**（贴一把 Anthropic、OpenAI、Google 或 OpenRouter 的 Key，继续用 Raycast 自己的模型列表）和 **Custom Providers**（自己写一个 YAML 文件，描述任何 OpenAI 兼容端点）。要接 Poixe AI 这种聚合平台，得用后者。动手前先记住三件事：

- **只有 Pro 能用**。手册这一页标的是「Tier: Pro Exclusive」，排错清单最后一条也写着「Confirm your Raycast Pro subscription is active, since custom models are Pro-only」。
- 请求**从你的设备直接发到服务商**，Key 留在本机，也不消耗 Raycast AI 额度。
- 配置是磁盘上的文件而不是界面表单：`~/.config/raycast/ai/providers.yaml`，macOS 和 Windows 都在用户目录下；Cloud Sync 不同步它。

拿 Poixe AI 试手很合适：OpenAI Chat Completions 地址 `https://api.poixe.com/v1`，`/v1/models` 在 2026-12-20 列出 186 个模型 ID，官方价 8 折，$5 起充。

## 步骤

1. 打开 **Settings → AI → Models & Providers**，滚到 **Custom Providers**。
2. 点 **Reveal Providers Config**。Raycast 会打开配置目录，并在里面放一个 `providers.template.yaml`，带注释的当前格式说明。
3. 把它复制成同目录下的 `providers.yaml`，照着改。
4. 保存。Raycast 会监听这个文件，Provider 和模型数量立刻出现，不用重启。

如果文件解析失败，Providers Config 旁边会出现 **Invalid providers.yaml** 徽章，鼠标悬停能看到具体错误，之前已加载的模型照常可用。

![Raycast 设置：Custom Providers 区块与 Add API Key 按钮](../../../assets/images/blog/raycast-custom-providers-2.png)

*Custom Providers 区块：Reveal Providers Config、Provider 列表和 Add API Key。来源：manual.raycast.com，2026-12-20。*

## 接 Poixe AI 的 providers.yaml

```yaml
providers:
  - id: poixe
    name: Poixe AI
    base_url: https://api.poixe.com/v1
    api_keys:
      poixe: YOUR_POIXE_API_KEY
    models:
      - id: claude-sonnet-5-5
        name: Claude Sonnet 5.5
        provider: poixe
        description: 均衡的 Claude 模型
        abilities:
          temperature:
            supported: true
          system_message:
            supported: true
          tools:
            supported: true
      - id: claude-haiku-5-5
        name: Claude Haiku 5.5
        provider: poixe
        description: 快而便宜
        abilities:
          temperature:
            supported: true
          system_message:
            supported: true
          tools:
            supported: true
      - id: gpt-6.3-astra
        name: GPT-6.3 Astra
        provider: poixe
        description: OpenAI 旗舰
        abilities:
          temperature:
            supported: true
          system_message:
            supported: true
          tools:
            supported: true
      - id: gemini-3.8-flash
        name: Gemini 3.8 Flash
        provider: poixe
        description: 便宜的 Gemini
        abilities:
          temperature:
            supported: true
          system_message:
            supported: true
          tools:
            supported: true
      - id: kimi-k3
        name: Kimi K3
        provider: poixe
        description: Moonshot 模型
        abilities:
          temperature:
            supported: true
          system_message:
            supported: true
          tools:
            supported: true
```

四个要点：

- `base_url` 填的是 OpenAI 兼容端点，**不要**带 `/chat/completions`，所以写 `https://api.poixe.com/v1`。
- 每个模型的 `id` 必须和服务商的模型 ID 完全一致——Poixe 用连字符（`claude-sonnet-5-5`，不是 `claude-sonnet-5.5`）。
- `provider: poixe` 选择用 `api_keys` 里的哪个别名。只有一把 Key 时可以省掉；有多个别名时它决定每个模型走哪把 Key。
- `context` 是可选字段。手册的示例按服务商文档填；不写这一行也能通过校验。

## abilities：最容易让请求失败的地方

每个 ability 都是可选的，写 `supported: true` 或 `supported: false`。整块不写时，Raycast 默认**支持 system message 和 temperature，不支持工具调用和视觉**。声明模型实际不支持的能力，是请求失败最常见的原因，所以只声明确认能用的。

| 能力 | 打开什么 |
|---|---|
| `temperature` | 请求里带 temperature |
| `vision` | 提示里可以附图片 |
| `system_message` | 发送 system 消息 |
| `tools` | 工具调用，AI Extensions 和 `tools` 块依赖它 |
| `reasoning_effort` | 推理模型的思考档位控制 |

## Key 放文件里还是放设置里

可以让别名的值留空（`poixe:` 后面什么都不写），再在 **Settings → Add API Key** 里填。Raycast 会把 Key 加密存在本机，不写进文件，也不参与同步。同名别名下，`providers.yaml` 里写的 Key 优先于设置里加的。选一个地方放，别两边都写。

## 工具要单独开

自定义模型默认没有任何工具，除非 `providers.yaml` 顶层有 `tools` 块，并且模型声明了 `abilities.tools.supported: true`。这个块对文件里所有模型生效，没有按 Provider 单独覆盖的写法。

```yaml
tools:
  web_search: raycast
  read_page: raycast
```

- `raycast` 系列工具（`web_search`、`read_page`、`search_images`、`chart`）跑在 Raycast 自己的服务器上，需要 Raycast Pro。
- 第三方工具（`tavily`、`exa`、`firecrawl`、`brave`、`perplexity`、`jina`）用你自己的 Key 从本机直连；某个服务失败就是失败，不会自动换别家。
- 自定义 Provider 的模型完全不支持图像生成。

## 换来了什么、放弃了什么

自定义模型会以 Provider 的名字分组，出现在 Quick AI、AI Chat、AI Commands 的模型选择器里。Raycast 没有这些模型的跑分数据，所以不显示速度/智能分数。自定义模型的请求不消耗 Raycast AI 额度，限制只来自服务商给你这把 Key 的限额。企业组织还可以下发托管配置，直接替换你本地的 `providers.yaml`（含 `tools` 块）——如果设置里写着「Managed by your organization」，本地文件就没有被读取。

## 排错清单

| 现象 | 先查什么 |
|---|---|
| 保存后模型没出现 | 有没有 `Invalid providers.yaml` 徽章；文件名是不是正好 `providers.yaml`（不是模板）；每个 Provider 至少有一个同时有 `id` 和 `name` 的模型；Pro 订阅是否有效；是否被组织托管 |
| 聊天里提示 Provider 需要 API Key | 用 Add API Key 加上，然后在聊天里点 Resume |
| 只有某个模型请求失败 | 先用 `curl` 拿同样的 `base_url` 和模型 ID 直接测；直连成功的话，基本都是 `abilities` 写错了 |
| 工具不生效 | 模型要有 `abilities.tools.supported: true`，顶层要有 `tools` 条目；看日志里的 `Local providers.yaml has invalid tools entries` |

## 多少钱

Poixe 公开价 = 官方标价 × 0.8（价格接口，2026-12-20）：

| 模型 ID | 输入 / 1M | 输出 / 1M | 10 万输入 + 1 万输出 |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

如果你还没有 Raycast Pro，还得加上订阅费。账要分开算：Poixe 的 Key 付模型 token，Raycast Pro 付应用本身和走 `raycast` 服务器的工具。

## 参考来源

- [Raycast 手册 — Custom Providers](https://manual.raycast.com/ai/custom-providers)：Pro Exclusive、配置文件路径、Provider 与模型字段、abilities、Key 存储、tools、自定义网关、FAQ、排错（2026-12-20 核对）
- [Raycast 手册 — Custom Provider Configuration（Enterprise）](https://manual.raycast.com/enterprise/custom-provider)（托管配置会替换本地文件；2026-12-20 核对）
- [Raycast 手册 — Bring Your Own Key](https://manual.raycast.com/ai/bring-your-own-key)（什么时候用 BYOK；2026-12-20 核对）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格](https://poixe.com/pricing)：186 个模型 ID、8 折、$5 起充（2026-12-20 核对）；[免费模型](https://poixe.com/products/free)（约 106 个）
- 本站相关：[Poixe Base URL 说明](/blog/posts/zh/poixe-base-url-guide/)、[Amp Model Routing 用 Custom URL 接 Poixe](/blog/posts/zh/amp-model-routing-custom-url/)、[OpenRouter 平替 2026](/blog/posts/zh/openrouter-alternatives-2026/)
