---
title: "Cline API Key 怎么申请：app.cline.bot 建 Key、api.cline.bot 调用地址，2027 年 1 月 15 日停用后换什么"
pubDatetime: 2026-12-30T08:15:00Z
modDatetime: 2026-12-30T08:15:00Z
description: "Cline API Key 在 app.cline.bot 的 Settings → API Keys 里创建，调用地址是 api.cline.bot/api/v1，Bearer 鉴权。Cline 账号体系正在关停，Cline API Key 跟着失效——现在怎么用、会撞到哪些报错，以及怎么换成能活下来的 key。"
tags: [cline, api-key, coding-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/cline-api-key-cover.png"
---

![Cline 文档「Cline is joining Replit」公告页](../../../assets/images/blog/cline-api-key-cover.png)

*Cline 官方文档「Cline is joining Replit」页（2026-12-30 截图）：2026 年 12 月 16 日关闭新账号注册，Cline credits 和 ClinePass 用到 2027 年 1 月 15 日。*

这两天搜「Cline API Key」，搜到的其实是一个正在关停的产品。`docs.cline.bot` 每一页顶上现在都挂着黑色横幅：**Cline 正在并入 Replit**，新账号注册已经关闭，Cline credits 和 ClinePass 只服务到 **2027 年 1 月 15 日**。Cline API 属于账号体系的一部分，也一起下线。

但 Cline 本身不会停。VS Code 插件、JetBrains 插件、CLI 和桌面端都是 Apache-2.0 开源，跑在你自己的机器上，接哪个模型服务商都行。下面把 Cline API Key 现在的用法说清楚，再给替代方案。

## 叫「Cline API Key」的其实是两样东西

- **Cline API Key**：在 [app.cline.bot](https://app.cline.bot) 的 **Settings → API Keys** 里创建，用来调用 Cline 自己的 OpenAI 兼容网关 `https://api.cline.bot/api/v1`。随账号关停而失效的就是它。
- **账号登录令牌**：在插件或 CLI 里登录后自动生成，官方文档明确说不需要手动处理。
- **第三方服务商的 Key（BYOK）**：Anthropic、OpenAI、Gemini、OpenRouter，或任意 OpenAI 兼容端点，直接填到 Cline 设置里。Cline 的迁移说明写得很清楚：任务、历史、设置**以及已保存的 API Key 都不受影响**。

区别很关键：第一种是写脚本时用的，第三种才是 1 月 15 日之后编辑器里应该用的。

## Cline API Key 怎么创建

![Cline API 文档 Getting Started：创建 API Key 并发起第一个请求](../../../assets/images/blog/cline-api-key-2.png)

*Cline API 文档 Getting Started（2026-12-30 截图）：登录 app.cline.bot → Settings → API Keys 创建，然后以 Bearer 方式发送。*

官方流程三步，现在只有已有账号能走通：

1. 登录 `app.cline.bot`（注册已关闭，新用户走不到这里）。
2. 打开 **Settings → API Keys**。
3. 点 **Create API Key**，立刻复制——Key 只显示一次。

同一个页面可以吊销 Key；企业 API 也提供同样的操作：`GET https://api.cline.bot/api/v1/api-keys` 列 Key，`DELETE https://api.cline.bot/api/v1/api-keys/KEY_ID` 删 Key。

CLI 里可以直接一条命令存 Key 和默认模型：`cline auth -p cline -k "YOUR_API_KEY" -m anthropic/claude-sonnet-5.5`。不带 `-p` 的话，交互式 `cline auth` 菜单里选 **Bring your own provider** 就是自带 Key 的路线。

## 调用 api.cline.bot

标准 Chat Completions 端点，Key 放 Bearer 头：

```bash
curl -X POST https://api.cline.bot/api/v1/chat/completions \
  -H "Authorization: Bearer $CLINE_API_KEY" \
  -H "Content-Type: application/json" \
  -H "X-Response-Format: openai" \
  -d '{"model":"anthropic/claude-sonnet-4-6","messages":[{"role":"user","content":"Hello"}],"stream":false}'
```

模型 ID 是 `provider/model-name` 写法，跟 OpenRouter 一个风格（`anthropic/claude-sonnet-4-6`、`openai/gpt-4o`、`google/gemini-2.5-pro`、`minimax/minimax-m2.5`）。最容易漏的是 `X-Response-Format: openai` 这个头：不加它，非流式响应会把结果包在 `data` 字段里，指望顶层有 `choices` 的 SDK 和中转会直接解析失败；流式响应不受影响。

官方列的报错就两条：`401 Unauthorized` 是 Key 错了或没带上，`402 Payment Required` 是 Cline 账户余额不足。还有一条限制要提前知道：**免费模型促销不支持走 Cline API**，文档写明免费模型只在插件和 CLI 里提供。

## ClinePass 和 credits 不是 Key

| 方案 | 价格 | 是什么 |
|---|---|---|
| Cline（按量计费） | 预充 credits，用多少扣多少 | 一个余额调 100+ 模型，选择器里带 FREE 标记的免费模型 |
| ClinePass | 每月 $9.99 | 精选开源编程模型 2–5 倍速率（`cline-pass/deepseek-v4.1-flash`、`cline-pass/kimi-k3`、`cline-pass/qwen3.8-max` 等） |

ClinePass 的参考价可以留着当比价基准：Kimi K3 每百万 token 输入 $3.00、输出 $15.00；Qwen3.8 Max $2.00 / $6.00；DeepSeek V4.1 Flash 输入按闲时 / 高峰 $0.15–$0.30。

## 2027 年 1 月 15 日会发生什么

- Cline credits 和 ClinePass 停用，并从服务商列表里消失；正在跑的任务会中断并提示你换服务商。
- 登录和账号后台停止工作；Cline Desktop 的连接器（比如 Gmail）也停。
- 账号数据最迟 2027 年 2 月 12 日删除；退款走 `app.cline.bot/refund-request`。
- **记得更新 Cline**。新版会显示停用日期并引导切换服务商；老版本不知道这些变化，1 月 15 日之后请求会毫无解释地失败。

## 换什么接上

Cline 官方迁移页推荐 OpenRouter、Vercel AI Gateway 或本地模型。第四条路是中转：一把 Key 通吃各家，配置也就三格——**API Provider** 选 `OpenAI Compatible`，Base URL 填 `https://api.poixe.com/v1`，Key 从 `poixe.com/token` 复制，模型 ID 照抄。2026-12-30 查 `GET https://api.poixe.com/v1/models` 共 **188 个模型 ID**，全部按官方价 **8.0 折** 计费，**$5 起充**。

| 模型 ID | Poixe 8 折（每百万 token 输入 / 输出） | ClinePass 参考价 |
|---|---|---|
| claude-sonnet-5-6 | $1.60 / $8.00 | — |
| claude-opus-5-6 | $3.20 / $16.00 | — |
| kimi-k3 | $2.35 / $11.77 | $3.00 / $15.00 |
| deepseek-v4-flash | $0.24 / $0.96 | $0.15–$0.30 / $0.60–$1.20（V4.1 Flash 闲时 / 高峰） |

## 几个坑

- Cline API Key 不能兑换、不能转成别的东西，账号停它就停。
- Cline 的模型 ID 和中转的不一样：Cline 写 `anthropic/claude-sonnet-4-6`，Poixe 写 `claude-sonnet-5-6`。把带命名空间的写法填进 OpenAI 兼容服务商，只会得到「Model Not Found」。
- Anthropic 协议用 `https://api.poixe.com`，**不带** `/v1`；只有 OpenAI 兼容那条路要加 `/v1`。逐格配置我们写在 [Cline 接任意 OpenAI 兼容 API](/blog/posts/zh/cline-openai-compatible/) 里了。
- 8.0 折是官方价折扣，不代表路由固定：中转可以按请求换上游，账单要能审计就对照它自己的请求日志。

## 参考来源

- Cline 文档，[Cline is joining Replit](https://docs.cline.bot/joining-replit)（时间线、退款、数据处置）
- Cline 文档，[Cline API — Getting Started](https://docs.cline.bot/api/getting-started) 与 [Authentication](https://docs.cline.bot/api/authentication)（建 Key、`api.cline.bot`、报错表）
- Cline 文档，[ClinePass](https://docs.cline.bot/getting-started/clinepass) 与 [Cline Free Models](https://docs.cline.bot/getting-started/free-models)
- Cline 文档，[OpenAI Compatible 服务商](https://docs.cline.bot/provider-config/openai-compatible)
- Poixe AI，[模型列表接口](https://api.poixe.com/v1/models)、[价格页](https://poixe.com/pricing) 与 [文档](https://docs.poixe.com)，2026-12-30 核对
