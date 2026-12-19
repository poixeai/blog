---
title: "Windsurf API Key 怎么设置：Windsurf 已改名 Devin Desktop，BYOK 没了，自带 Key 还能用在哪（2026）"
pubDatetime: 2026-12-19T00:10:00Z
modDatetime: 2026-12-19T00:10:00Z
description: "Windsurf 于 2026-06-02 改名 Devin Desktop，原来的 provider-api-keys 页面现在跳到 Devin 登录页。今天的「Windsurf API Key」指什么、Devin Desktop 实际怎么收费、哪些工具仍支持自带 Key 接 Poixe AI 这类中转。"
tags: [windsurf, devin-desktop, api-key, byok, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/windsurf-api-key-cover.png"
---

![Windsurf is now Devin Desktop —— Cognition 2026-06-02 的官方公告](../../../assets/images/blog/windsurf-api-key-cover.png)

*Cognition 官方公告（2026-12-19 截图）：Windsurf 于 2026 年 6 月 2 日成为 Devin Desktop。*

如果你搜「windsurf api key」或「windsurf add api key」，点进的文档页标题却写着 Devin Desktop，不是找错了地方，而是 Windsurf 改了名字，大家想找的「自带 API Key（BYOK）」也跟着变了。这里把 2026-12-19 的实际情况说清楚，以及现在该用哪个工具。

## Windsurf 现在叫 Devin Desktop

**2026 年 6 月 2 日**，Cognition 把 Windsurf 改名为 **Devin Desktop**。官方 FAQ 写明了哪些变了、哪些没变：

- **同一个 IDE，换个名字**：编辑器、插件、快捷键、workflow 都在，旧设置会自动迁移。
- **价格不变**：原有 Windsurf 套餐（包括企业老套餐）照旧可用。
- **本地 Agent 是 Devin Local**，与 Devin CLI 同架构；Cascade 保留为旧版文档。
- **`windsurf.com` 跳转到 `devin.ai/desktop`**，文档站 `docs.windsurf.com` 现在返回的也是 Devin Docs。

所以 2026 年说「Windsurf API Key」，可能是三种东西之一：编辑器的 BYOK 服务商 Key、企业用量 API 的 service key、或者别的工具的模型 Key。三者里只有一样还真实存在。

## 以前的「Windsurf API Key」：Cascade 的 BYOK（Anthropic Key）

Windsurf 的 Cascade 曾经有过官方文档的 **BYOK(Anthropic Key)** 功能。Windsurf 插件更新日志（v2.0.4、v2.1.4）原话是：

> 「你现在可以带上自己的 Anthropic API Key，在 Cascade 里使用 Claude 4 Sonnet、Claude 4 Sonnet (Thinking)、Claude 4 Opus 和 Claude 4 Opus (Thinking) 模型。设置 BYOK 请前往 provide API keys（`windsurf.com/subscription/provider-api-keys`）并填入你的 Key。填完后回到 Windsurf 重载窗口……目前仅对 Free 和 Pro 用户开放。」

网上大多数旧教程和视频讲的就是这个。但现在：

- 打开 `windsurf.com/subscription/provider-api-keys`，实测（2026-12-19，无头浏览器）会落在 **Devin 登录页**。
- 当前 Devin Desktop 的 **AI Models** 文档页（价格表标注 2026-11-09）只列超额用量的按 token 计费费率，没有 BYOK 入口。
- Cognition 企业部署 FAQ 明确写着：「Devin 是一个 **compound AI system**，目前不支持第三方 LLM API Key。」

也就是说：**老的 Cascade BYOK 路径已经没了**。Devin Desktop 走自己的套餐和额度计费，没法塞一个 Anthropic、OpenAI 或 DeepSeek 的 Key 进去按服务商原价付费。

## 另一种「Windsurf API Key」：企业 service key

Devin Desktop 品牌下仍有一种 API Key：**企业用量分析与配置 API**，用 **service key** 鉴权（在团队设置 → Service Keys 创建，放在请求体 `service_key` 字段里，而不是 Bearer 头），仅限 Enterprise 套餐，权限是 Analytics Read、Billing Read 这类。

它**不是模型 Key**，不能拿来调用 Claude 或 GPT。看到教程说「获取 Windsurf API Key 在编辑器外跑推理」，那是没有的东西。

![Windsurf → Devin：官方更名公告的封面图](../../../assets/images/blog/windsurf-api-key-2.jpg)

*devin.ai/blog/windsurf-is-now-devin-desktop 官方封面图。*

## 现在用 Devin Desktop 要花多少钱

Devin Desktop 分 **Free、Pro、Max、Teams、Enterprise** 五档。2026-12-19 来自 devin.ai/pricing 的价格：

| 套餐 | 价格 | 说明 |
|---|---|---|
| Free | $0 | 免费 SWE 模型，2 个并发云会话 |
| Pro | $20 / 月 | 每日+每周刷新的用量额度，可用前沿模型 |
| Max | $200 / 月 | 更高额度、每周刷新，可用所有主流模型厂商 |
| Teams | $80 / 月 | 一口价，最多 100 人共享按需额度 |
| Enterprise | 定询价 | SSO、SCIM、管理后台，按 ACU 计费 |

Pro、Max 超出额度后按 API 价格扣按需额度。模型页（2026-11-09 发布）的价格示例：SWE-2 Flash 在 Pro/Max/Teams 免费，Claude Sonnet 5.5 Medium 输入 $2.00/百万 tokens，Claude Opus 5.5 Medium 输入 $4.00，Claude Fable 5.2 输入 $8.00、输出 $40.00。

如果你就喜欢 Devin Desktop，这套没问题；但它不是「自带 Key」的计费方式——所以想找原来那个设置的人，最后多半会选下面这些工具。

## 自带 Key 还能用在哪

如果你真正要的是「在我的编程 Agent 里用我自己的 API Key」，答案在别的客户端。今天支持自定义 OpenAI 兼容或 Anthropic 兼容 Base URL 的工具包括：

| 工具 | 在哪配端点 | 协议 |
|---|---|---|
| Claude Code | `ANTHROPIC_BASE_URL` + `ANTHROPIC_AUTH_TOKEN` 环境变量 | Anthropic Messages |
| Codex CLI | `~/.codex/config.toml` 的 `base_url` | Responses |
| Cline / Roo Code | 设置 → API Provider → OpenAI Compatible | Chat Completions |
| Kilo Code | Settings → Providers → Custom provider，或 `~/.config/kilo/kilo.json` | OpenAI Compatible / Responses / Anthropic |
| OpenCode | `opencode.json` 自定义 provider | Chat Completions / Anthropic |
| Continue | `config.yaml` 里 `openai` + `apiBase` | Chat Completions |
| Zed | Settings → LLM API → OpenAI compatible | Chat Completions |

用 [Poixe AI](https://poixe.com/pricing) 这类中转，一把 Key 全都能接：OpenAI 兼容客户端用 `https://api.poixe.com/v1`，Anthropic Messages 用 `https://api.poixe.com`（不带 `/v1`）。2026-12-19 快照：185 个模型、官方价 8 折、$5 起充。Claude Code 三行就够：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN="<Poixe API Key>"
export ANTHROPIC_MODEL="claude-sonnet-5"
```

## 常见问题

**Windsurf 停服了吗？** 没有，2026-06-02 改名为 Devin Desktop，原套餐继续有效。

**Windsurf / Devin Desktop 还能填自己的 Anthropic Key 吗？** 当前文档没有 BYOK 选项，Cognition 明确说不支持第三方 LLM Key；旧的 provider-api-keys 页面现在跳到 Devin 登录页。

**有能调模型的 Devin API Key 吗？** 没有，Devin Desktop API 是 Enterprise 专属的用量/分析 API，用 service key 鉴权，不是推理接口。

**那该用什么？** 想自带 Key、按 token 计费，就选一个支持自定义 Base URL 的编辑器或 CLI（Claude Code、Codex CLI、Cline、Roo Code、Kilo Code、OpenCode），指向你的服务商或中转站。

## 参考来源

- Cognition 官方公告「Windsurf is now Devin Desktop」：https://devin.ai/blog/windsurf-is-now-devin-desktop
- Devin Desktop FAQ：https://docs.devin.ai/desktop/devin-desktop-faq
- Devin Desktop「AI Models」与价格：https://docs.devin.ai/desktop/models
- Devin Desktop「Plans and Usage」：https://docs.devin.ai/desktop/accounts/usage
- Devin 定价页：https://devin.ai/pricing
- Devin 企业部署 FAQ（第三方 LLM Key）：https://docs.devin.ai/enterprise/deployment/overview
- Devin Desktop API 参考（service key）：https://docs.devin.ai/desktop/accounts/api-reference/api-introduction
- Windsurf 插件更新日志（BYOK，v2.0.4 / v2.1.4）：https://docs.devin.ai/windsurf/plugins/changelog
- Poixe AI 价格与模型：https://poixe.com/pricing · https://api.poixe.com/v1/models（2026-12-19 快照）
