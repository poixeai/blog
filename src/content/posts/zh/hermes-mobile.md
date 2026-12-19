---
title: "Hermes Mobile 上手：开源 Agent 的官方手机 App 来了，自托管免费，App Store 订阅贵约 50%（2026 年 12 月）"
pubDatetime: 2026-12-19T23:25:00Z
modDatetime: 2026-12-19T23:25:00Z
description: "Nous Research 于 2026 年 12 月 17 日上架 Hermes Mobile（iOS / iPadOS / Android）。它不是跑在手机上的 Agent，而是连到你自己 Hermes 网关的客户端：自托管免费、不用订阅，支持通知里直接批准操作、Routines、语音模式、按会话切模型，也能接 Poixe AI 这类 OpenAI 兼容端点；App 内订阅比网页贵约 50%，iOS 中国大陆区未上架。2026-12-20 核对。"
tags: [hermes, hermes-mobile, nous-research, ai-agent, mobile-app, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/hermes-mobile-cover.png"
---

![Hermes Mobile 官方封面：Your Machines 界面，列出家庭服务器、PC、笔记本和一个 Hermes Cloud Agent](../../../assets/images/blog/hermes-mobile-cover.png)

*Nous Research 官方的 Hermes Mobile 封面图，「Your Machines」界面。来源：hermesagent.com/mobile。*

2026 年 12 月 17 日，Nous Research 把 **Hermes Mobile** 放上了 App Store 和 Google Play——开源 Agent **Hermes Agent** 的官方手机 App（GitHub 仓库 274,578 star，12 月 20 日查）。App 免费下载，接你自己跑的 Agent 也不用花钱。

先说清一个前提：Hermes Mobile **不是**跑在手机上的 Agent，它只是个客户端。Agent 本体继续跑在你电脑或服务器上的 Hermes 网关里，或者跑在 Nous Research 托管的 Hermes Cloud 里，手机连过去。会话、记忆、技能和 Routines 跟 Desktop、Web 版、CLI 和消息渠道用的是同一份。

## 手机上到底能干什么

官网按界面分组列了这些功能：

- **聊天和派活**——在手机上查资料、写东西、写代码、跑自动化，不用等回电脑前。
- **Routines**——用大白话说一句「工作日早上给我个简报」，Agent 自己建定时任务。
- **批准操作**——Agent 要动手时，直接在推送通知里批准或拒绝。
- **语音**——Live 模式免提对话，也能发语音消息。
- **Connections**——邮箱、聊天、支付、监控等服务（官网宣传图里出现的是 Slack、Discord、Shopify、SendGrid）。
- **Providers**——在 Nous Portal、ChatGPT、Anthropic、Google、xAI、OpenRouter 之间切换。
- **Machines**——Hermes Cloud 的 Agent、你的 PC、笔记本、家庭服务器，一个列表全在。

![Hermes Mobile 的 Providers 界面，列出 Nous Portal、ChatGPT or Codex Subscription、Anthropic Account、xAI、OpenRouter、Google AI Studio](../../../assets/images/blog/hermes-mobile-2.webp)

*Hermes Mobile 的 Providers 页面。来源：hermesagent.com/mobile。*

推送预览在 Agent 侧用 AES-256-GCM 端到端加密、只在手机上解密；手机锁屏时 iOS 和 Android 都只显示一条通用提醒。App 支持按会话选模型，可选的模型清单来自网关的配置——中转 Key 正是从这儿接进去的（下面细说）。

## 自托管：六步，外加两条硬规矩

把 App 接到自己机器上的官方流程值得先看完再开隧道。大意是：

1. 运行 `hermes update`。新版会自动装 `hermes-mobile-app-connector` 插件；被跳过的话手动 `hermes plugins install hermes-mobile-app-connector && hermes plugins enable hermes-mobile-app-connector`。
2. 让网关在后台常驻——Desktop 里 **Settings → System → Startup → Run Hermes in the background at login**，或命令行 `hermes gateway install` 再 `hermes gateway start`。
3. 给监听在 `127.0.0.1:9120` 的 webapp 套一层私有 HTTPS 隧道：**Tailscale Serve**（`tailscale serve --bg 9120`）或**具名 Cloudflare Tunnel**。
4. 打开 Nous Portal OAuth 并登记地址：Desktop 里 **Settings → Machines → Web access → My own URL**，或命令行 `hermes auth add nous` 加 `hermes webapp register --public-url https://<your-host>`。
5. App 里点 **Connect to a Self-Hosted Server**，填 `https://` 地址（**不要带端口号**），用 Nous 账号登录。
6. 在 **Settings → Notifications → Instances → Set up notifications** 配对推送，并选要通知的事件：Agent Replies、Approvals & Questions、Automations & Deliveries、Gateway Status。

文档里的两条规矩没得商量。一，别在路由器上把 `9120` 直接映射到公网：webapp 内部是纯 HTTP，等于把会话令牌和完整的 Agent 控制权明文摊在网上。二，用 `tailscale serve`，别用 `tailscale funnel`——funnel 会把网关公开到整个互联网，serve 只放行你自己 tailnet 里的设备。用 Cloudflare 就用具名隧道，别用每次重启都换域名的 `trycloudflare.com` 临时隧道，也别在 OAuth 前面再套一层 Cloudflare Access。

## 价格：自托管免费，应用商店不免费

App 接自己的网关不需要任何订阅——App 内购买只针对 Hermes Cloud 实例和 Portal 额度。托管套餐的官网价：

| 套餐 | 价格 | 用量 | 云托管 |
|---|---|---|---|
| Free | $0，按量付费 | 仅免费模型 | — |
| Plus | $20 / 月 | Shared | 4 GB 内存、25 GB 磁盘 |
| Super | $100 / 月 | Plus 的 5 倍 | 4 GB 内存、100 GB 磁盘 |
| Ultra | $200 / 月 | Plus 的 10 倍 | 8 GB 内存、100 GB 磁盘 |

付费档都含 Hermes Agent 的用量、200+ 模型、内置工具调用和一个 Cloud Agent。

同样的东西在 App 里买是另一个价。The Decoder 12 月 18 日报道：德国区 App Store 的月订阅为 €34.99 到 €349.99，而官网是 $20 到 $200；Google Play 比苹果商店便宜；额度包同样有加价：

| 项目 | 官网价 | 德国区 App Store（报道） | Google Play（报道） |
|---|---|---|---|
| Plus | $20 / 月 | €34.99 | €26.99 |
| Super | $100 / 月 | €179.99 | €129.99 |
| Ultra | $200 / 月 | €349.99 | 报道未提 |
| $10 额度包 | $10 | €17.99 | €15.99 |
| $100 额度包 | $100 | €179.99 | €165.99 |

The Decoder 指出这个加价幅度比苹果标准 30% 抽成所需的还高，并称美国区 App Store 订阅比网页贵约 50%。文档里还有个暗示你去网页买的机制：账户已有网页订阅或未结清账单时，App 内商店会被刻意隐藏，避免重复计费。打算买 Cloud 的话，先去 portal.nousresearch.com 开好。

## 一个地区提醒：iOS 中国大陆区没上架

FAQ 写的支持范围是 App Store 和 Google Play 可用的地区，**但不包括受限地区，以及 iOS 版的中国大陆**。系统要求 iPhone 为 iOS 26.0 及以上、Android 9 及以上；旧手机只能用 portal.nousresearch.com 的网页版。另外只在这款 Nous Research 发布的 App 里登录或填 Key——官方明确警告别在第三方客户端里填凭据，填过的建议去 portal 吊销 Key。

## 把 Poixe AI 接到手机背后的那个 Agent 上

Hermes Agent 支持任何 OpenAI 兼容端点——官方提供商文档的原话是：只要服务器实现了 `/v1/chat/completions`，就能把 Hermes 指过去。Poixe AI 的 Key 也一样：

```bash
hermes model
# 选 "Custom endpoint (self-hosted / VLLM / etc.)"
# API base URL: https://api.poixe.com/v1
# API key: sk-...
# Model name: claude-sonnet-5-5
```

或者直接改网关上的 `~/.hermes/config.yaml`：

```yaml
model:
  default: claude-sonnet-5-5
  provider: custom
  base_url: https://api.poixe.com/v1
  key_env: POIXE_API_KEY
```

会话里换模型用 `/model custom:claude-sonnet-5-5`。因为手机只是客户端，Key 留在网关上——不用填进 App 里，每个会话能选到哪些模型，取决于网关配了哪些 provider。Poixe 官方价 8 折、$5 起充，`/v1/models` 186 个模型 ID，约 106 个免费（2026-12-20 查）：

| 模型 | 输入 | 输出 | 10 万入 + 1 万出 |
|---|---|---|---|
| claude-haiku-5-5 | $0.08 | $0.40 | $0.012 |
| deepseek-v4-flash | $0.24 | $0.96 | $0.034 |
| gemini-3.8-flash | $0.60 | $3.00 | $0.090 |
| claude-sonnet-5-5 | $1.60 | $8.00 | $0.240 |
| claude-opus-5-5 | $3.20 | $16.00 | $0.480 |
| gpt-6.3-astra | $6.40 | $32.00 | $0.960 |

## 现在还做不到的

- **没有主机就没有 Agent。** 电脑睡了或者隧道断了，手机上就是一台掉线的机器。计算发生在网关，不在手机。
- **设备数据还没接。** 日历、健康这类手机本机集成，官方写着目前未启用。
- **只支持 iOS 26。** 升不上去的旧 iPhone 用不了。
- **批准要看清。** Hermes 1.0 起，远程或 Cloud Agent 经你允许后可以动桌面电脑的终端、文件和屏幕，可以选「每次都问」。手机上锁屏随手一点很容易点过头，先看清它想干嘛。

Hermes Mobile 比 Hermes Agent 1.0「The Olympus Release」（2026 年 12 月 8 日）晚了约两周，架构一致：每台机器一个网关，所有界面都是它的客户端。已经在家里服务器上跑 Hermes 的人，这个 App 是缺的那块遥控器；其他人则要清楚：它是一个很好的手机客户端，但 Agent 你还是得自己托管——或者付钱让 Nous Research 托管。

## 参考来源

- [Hermes Mobile 官方页面](https://hermesagent.com/mobile)（功能、provider 列表、应用商店链接；2026-12-20 查）
- [Hermes Agent 文档 — Hermes Mobile](https://hermesagent.com/docs/user-guide/mobile)（网关 9120 端口、六步接入、隧道与 TLS 要求、通知配对、AES-256-GCM 预览加密、系统版本、地区与订阅 FAQ；2026-12-20 查）
- [Hermes Agent 文档 — LLM and model providers](https://hermesagent.com/docs/integrations/providers)（任何 OpenAI 兼容端点、`hermes model` 自定义端点、`config.yaml` 示例、`/model custom:<model>`；2026-12-20 查）
- [Hermes Cloud 套餐](https://hermesagent.com/cloud)（Free / Plus $20 / Super $100 / Ultra $200，用量与托管配置表；2026-12-20 查）
- [The Decoder — Nous Research launches Hermes Mobile for iPhone and Android, but app store subscribers pay about 50 percent more](https://the-decoder.com/nous-research-launches-hermes-mobile-for-iphone-and-android-but-app-store-subscribers-pay-about-50-percent-more/)（2026-12-18：德国区 App Store 与 Google Play 价格、额度包加价、美国区对比）
- [Nous Research 的 X 公告 — Hermes Agent 1.0.0](https://x.com/NousResearch/status/2130395444509323555) 与 [v1.0.0 release notes](https://github.com/NousResearch/hermes-agent/releases/tag/v1.0.0)（2026-12-08：Olympus 版本，网关架构背景）
- [GitHub — NousResearch/hermes-agent](https://github.com/NousResearch/hermes-agent)（274,578 star、62,729 fork，最后推送 2026-12-19；2026-12-20 查）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)（186 个模型、8 折、$5 起充，2026-12-20 查）；[免费模型](https://poixe.com/products/free)（约 106 个，2026-12-17 查）
- 本站相关：[一把 API Key 同时给 Claude Code 和 Codex CLI](/blog/posts/zh/using-one-api-key-for-claude-code-and-codex-cli/)、[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)
