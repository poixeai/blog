---
title: "DeepSeek API Key 怎么获取：赠送余额、峰谷价与两个 Base URL（2026）"
pubDatetime: 2026-12-19T00:10:00Z
modDatetime: 2026-12-19T00:10:00Z
description: "DeepSeek API Key 在 platform.deepseek.com 创建，按 token 计费且空闲时段半价。怎么获取、deepseek-flash 与 deepseek-v4-pro 的人民币和美元价格、OpenAI 与 Anthropic 两个 Base URL、Claude Code 配置，以及什么时候用 Poixe AI 这类中转更划算。"
tags: [deepseek, api-key, api-pricing, claude-code, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/deepseek-api-key-cover.png"
---

![DeepSeek 官方文档「模型 & 价格」页：deepseek-flash 与 deepseek-v4-pro 的价格表](../../../assets/images/blog/deepseek-api-key-cover.png)

*DeepSeek 官方「模型 & 价格」页（2026-12-19 截图）：两个模型、高峰/空闲两档价格与并发限制。*

DeepSeek 的 API 同时提供 OpenAI 和 Anthropic 两种兼容协议，模型价格分高峰和空闲两档，而且空闲时段直接半价。如果你在搜「DeepSeek API Key 怎么获取」「deepseek api key 免费」「deepseek api key 价格」，这篇把关键事实一次讲清：Key 在哪拿、2026 年 12 月的真实价格、两个 Base URL，以及什么时候用中转站更省事。

## DeepSeek API Key 怎么获取

1. 登录 DeepSeek 开放平台 [platform.deepseek.com](https://platform.deepseek.com/)，进入 **API keys**（[platform.deepseek.com/api_keys](https://platform.deepseek.com/api_keys)）。
2. 新建 Key 并复制。OpenAI 兼容和 Anthropic 兼容接口都用这一个 Key。
3. 充值。官方扣费规则写明账户里有两种余额——**充值余额**和**赠送余额**，两者都有时优先扣赠送余额。
4. 用官方文档的 curl 测一下：

```bash
export DEEPSEEK_API_KEY="sk-..."
curl https://api.deepseek.com/chat/completions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer ${DEEPSEEK_API_KEY}" \
  -d '{"model":"deepseek-flash","messages":[{"role":"user","content":"Hello!"}],"stream":false}'
```

## DeepSeek API 有免费额度吗？

结论：**官方没有公布固定的免费额度**。定价页只写费用从「充值余额或赠送余额」里扣，没有承诺新用户送多少、送多久；有没有赠送余额是账号级别的，只能在账单页或接口里看。

余额接口会同时返回两种余额，有没有赠金一看便知：

```bash
curl https://api.deepseek.com/user/balance -H "Authorization: Bearer ${DEEPSEEK_API_KEY}"
# {"is_available":true,"balance_infos":[{"currency":"CNY","total_balance":"110.00","granted_balance":"10.00","topped_up_balance":"100.00"}]}
```

`granted_balance` 是 `0.00` 就说明没有免费额度。如果不想先充值、只想白嫖模型，中转站的免费池更直接——Poixe AI 免费页写着 57% 以上模型免费（详见[免费模型怎么用](https://poixeai.github.io/blog/posts/zh/106-of-186-models-are-free-what-poixe-free-tier-covers/)）。

## DeepSeek 价格：高峰和空闲差一半

2026-12-19 在售的是两个模型：**`deepseek-flash`**（版本 DeepSeek-V4.1-Flash-1214）和 **`deepseek-v4-pro`**（DeepSeek-V4-Pro-0813）。两者都是 1M 上下文、最大 384K 输出，支持工具调用、JSON 输出、Responses API 和 Anthropic API，只有 Flash 支持图片输入；思考模式默认开启。

价格单位是「每百万 tokens」，**空闲时段价格是高峰的一半**。高峰时段为北京时间周一至周五（不含法定节假日）9:00–12:00、14:00–18:00，其余时间（含周末和节假日全天）都算空闲。

| 模型 | 时段 | 输入（缓存命中） | 输入（缓存未命中） | 输出 |
|---|---|---|---|---|
| deepseek-flash | 高峰 | ¥0.04 | ¥2.00 | ¥8.00 |
| deepseek-flash | 空闲 | ¥0.02 | ¥1.00 | ¥4.00 |
| deepseek-v4-pro | 高峰 | ¥0.30 | ¥9.00 | ¥27.00 |
| deepseek-v4-pro | 空闲 | ¥0.15 | ¥4.50 | ¥13.50 |

英文定价页的美元价：Flash 高峰 $0.006 / $0.30 / $1.20，V4 Pro 高峰 $0.044 / $1.32 / $3.96。并发限制按账号算，Flash 2500、V4 Pro 500。

## 两个 Base URL 和模型名

| 协议 | Base URL | 模型 ID |
|---|---|---|
| OpenAI（Chat Completions、Responses） | `https://api.deepseek.com` | `deepseek-flash`、`deepseek-v4-pro` |
| Anthropic Messages | `https://api.deepseek.com/anthropic` | 同上 |

两个坑要留意。旧模型名 `deepseek-v4-flash`、`deepseek-v4-flash-vision-exp` 还能调用，但已经被下线，请求实际由 V4.1-Flash-1214 按 Flash 价格服务。Anthropic 端点上，不认识 `claude-*` 名字会被静默映射（`claude-opus*` → `deepseek-v4-pro`，其他 `claude*` → `deepseek-flash`），而不以 `claude` 开头的未知模型名会直接返回 400——「模型不存在」八成是这个原因。

![DeepSeek 官方文档「使用 Anthropic API」：ANTHROPIC_BASE_URL 指向 https://api.deepseek.com/anthropic](../../../assets/images/blog/deepseek-api-key-2.png)

*DeepSeek 官方「使用 Anthropic API」页（2026-12-19 截图）：一个 Base URL 加两个环境变量。*

## 把 DeepSeek Key 配进 Claude Code

官方给出的 Claude Code 迁移配置就是一串环境变量：

```bash
export ANTHROPIC_BASE_URL=https://api.deepseek.com/anthropic
export ANTHROPIC_AUTH_TOKEN="<DeepSeek API Key>"
export ANTHROPIC_MODEL=deepseek-flash[1m]
export ANTHROPIC_DEFAULT_OPUS_MODEL=deepseek-flash[1m]
export ANTHROPIC_DEFAULT_SONNET_MODEL=deepseek-flash[1m]
export ANTHROPIC_DEFAULT_HAIKU_MODEL=deepseek-flash
export CLAUDE_CODE_EFFORT_LEVEL=max
export CLAUDE_CODE_AUTO_COMPACT_WINDOW=786432
```

Codex CLI、OpenCode 等其他 Agent 也是一样的套路：换 Base URL 和 Key，协议不变。官方文档里列了 Claude Code、Codex、OpenCode 等多个工具的接入页。

## 什么时候用中转站（如 Poixe AI）更划算

如果你想要一把 Key 通用各家、不想管人民币余额和两个高峰时段，中转站是另一条路。[Poixe AI](https://poixe.com/pricing) 在 2026-12-19 的 `/v1/models` 里列了 185 个模型，包含 `deepseek-flash`、`deepseek-v4-flash`、`deepseek-v4-pro`，官方价 8 折，$5 起充。Base URL：OpenAI 格式 `https://api.poixe.com/v1`，Anthropic 格式 `https://api.poixe.com`（不带 `/v1`）。

| DeepSeek 模型 | 官方高峰 | 官方空闲 | Poixe（官方价 × 0.8） |
|---|---|---|---|
| deepseek-flash 输入 / 输出 | $0.30 / $1.20 | $0.15 / $0.60 | 约 $0.24 / 约 $0.96 |
| deepseek-v4-pro 输入 / 输出 | $1.32 / $3.96 | $0.66 / $1.98 | 约 $1.07 / 约 $3.22 |

这张表说明一个实话：Poixe 的 DeepSeek 价格是按**高峰价**再打 8 折，所以在 DeepSeek 的空闲时段（晚上、夜里、周末）官网直连更便宜。中转的优势是省事——一把 Key、一张账单、有免费模型、不用管各家的余额和时段——而不是 DeepSeek 的夜间价。

## DeepSeek API 常见报错

| 状态码 | 含义 | 处理 |
|---|---|---|
| 401 | 认证失败 | Key 错、被删，或鉴权头不对（`Authorization: Bearer` / `x-api-key`） |
| 402 | 余额不足 | 去平台充值 |
| 429 | 触发速率或并发上限 | 注意每账号 2500 / 500 并发，退避重试 |
| 400 | 请求格式错 / 模型名不对 | 检查模型 ID；非 claude 开头的未知模型名会被拒 |
| 503 | 服务器繁忙 | 稍后重试 |

## 参考来源

- DeepSeek API 文档「模型 & 价格」：https://api-docs.deepseek.com/zh-cn/quick_start/pricing
- DeepSeek API 文档「首次调用 API」：https://api-docs.deepseek.com/zh-cn/
- DeepSeek API 文档「使用 Anthropic API」：https://api-docs.deepseek.com/zh-cn/guides/anthropic_api
- DeepSeek API 文档「接入 Claude Code」：https://api-docs.deepseek.com/zh-cn/quick_start/agent_integrations/claude_code/
- DeepSeek API 文档「限速与隔离」：https://api-docs.deepseek.com/zh-cn/quick_start/rate_limit
- DeepSeek API 文档「错误码」：https://api-docs.deepseek.com/zh-cn/quick_start/error_codes
- DeepSeek API 文档「查询余额」：https://api-docs.deepseek.com/zh-cn/api/get-user-balance
- Poixe AI 价格与模型：https://poixe.com/pricing · https://api.poixe.com/v1/models（2026-12-19 快照，185 个模型）
