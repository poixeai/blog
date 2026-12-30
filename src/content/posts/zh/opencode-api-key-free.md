---
title: "OpenCode API key 免费吗？10 个免费模型、Key 怎么建、为什么只能在 OpenCode 里用（2026）"
pubDatetime: 2026-12-30T06:15:00Z
modDatetime: 2026-12-30T06:15:00Z
description: "OpenCode Console 定价表里有 10 个免费聊天模型（外加 Jev 1.13 Free），注册不要钱，API key 也是免费创建的 oc_sk_ 开头。但官方文档写得很清楚：免费模型只能在 OpenCode 客户端里用，拿同一个 key 去 Claude Code、Codex 或 curl 只能调付费模型或买 Go 订阅。附 Key 创建路径、每个免费模型的数据条款、充值 4.6% + $0.31 手续费。"
tags: [opencode, api-key, 免费模型, coding-agents, 中转]
draft: false
ogImage: "../../../assets/images/blog/opencode-api-key-free-cover.png"
---

![OpenCode Console 模型定价表，开头几行全是 Free](../../../assets/images/blog/opencode-api-key-free-cover.png)

*opencode.ai/docs/console/models（2026-12-30 截图）：定价表开头 10 个聊天模型，输入、输出、缓存读取三列全是「Free」。*

**OpenCode 有免费的 API key 吗？** 有，但要分清两件事。OpenCode Console 注册免费、不收席位费，定价表里有 10 个聊天模型标价 **Free**（另有一个 System One 模型 `jev-1.13-free`），API key 两下就能建出来，长得像 `oc_sk_...`。但同一份文档里还有一句很少被引用的话：**免费档聊天模型需要 OpenCode 客户端**——拿这个 key 去 Claude Code、Codex 或自己的脚本，只能用付费模型或 Go 订阅。

下面按「你实际会踩到的顺序」讲清楚。

## Key 从哪来

1. 登录 `opencode.ai/console`，选一个 workspace（默认是个人 workspace）。
2. 账号菜单里打开 **API keys**（owner/admin 也可以走侧栏 **API › API keys**）。
3. 点 **Create API key** → 起名 → 需要的话改过期时间 → **Create** → 复制。

![OpenCode Console API keys 小节：个人 key 与服务账号 key 的对比、oc_sk_ 前缀](../../../assets/images/blog/opencode-api-key-free-2.png)

*opencode.ai/docs/console/api 的 API keys 小节（2026-12-30）：个人 key 以你本人身份生效，服务账号 key 给自动化用。*

关于 key 本身：

- 前缀是 `oc_sk_`，**完整 key 只在创建时显示一次**，之后 Console 只显示前缀。
- 有效期可选 Never、1/7/30/90 天，或 1–365 天自定义；owner 可以在工作区里限制可选范围。
- 一个 key 只在创建时选定的那一个 workspace 里生效，不需要传 workspace header。
- **个人 key**：以你本人身份调用，用量计入你的预算；**服务账号 key**：一个非人类的 workspace 成员，有自己的预算，由 owner/admin 创建，适合 CI 和共享机器。

另外 OpenCode v2 里 key 已经不在 `~/.local/share/opencode/auth.json`，而是存进服务端的 SQLite（`opencode debug paths db` 可看路径）。在 TUI 里也不需要手贴：`/connect` → 选 OpenCode → 登录。

## 10 个免费模型，以及它们怎么对待你的数据

下表是 2026-12-30 定价表里的 10 个免费聊天模型，其余都有价。

| 模型 ID | 文档里的说明 |
|---|---|
| `big-pickle` | 隐形式模型，限时免费；免费期收集的数据可能用于改进模型 |
| `muse-ember-1.1-free` | 只对部分地区开放；不用于训练，数据保留 30 天 |
| `tidepool-alpha-free` | 隐形式，数据保留并用于改进模型 |
| `iceman-free` | 隐形式，数据保留并用于改进模型 |
| `deepseek-v4.1-flash-free` | 供应商零留存，不拿你的数据训练 |
| `flint-v1.1-free` | 数据可能用于改进模型，保留 30 天 |
| `hy4-flash-free` | 供应商零留存，不拿你的数据训练 |
| `mimo-v2.6-flash-free` | 限时免费，用来收集反馈 |
| `nemotron-3.5-lightning-free` | NVIDIA 试用端点，日志用于安全和产品改进 |
| `nemotron-3.5-super-vl-free` | 同样的 NVIDIA 试用条款，视觉语言模型 |

其中三个是隐形式模型；四个的条款写着数据「可能用于改进模型」；两个 NVIDIA 的明确属于试用（trial use），文档原话是「不要提交个人或机密数据」。真正干净的只有 DeepSeek V4.1 Flash 1214 和 Hy4.1 flash 这两个零留存的免费端点。

免费模型会出现在 OpenCode 的 `/models` 里，按 `opencode/<模型 ID>` 的写法选择。不想看到它们：`OPENCODE_DISABLE_FREE_MODELS=1`。

## 限制一切的那句话

同一页 Endpoints 小节的原文：「Free-tier chat models require OpenCode; use paid models or Go from other clients.」

翻译成实际影响：

- **在 OpenCode 里**：免费模型走你的 Console 登录就能用，不扣额度。
- **在客户端之外**（Claude Code、Codex、curl 脚本、自建网关）：同一个 key 只能调付费模型。
- **免费档也不含其他类别**：embedding、转写、语音模型不在免费范围里，尽管它们有付费入口。

想在别的客户端调用，就得走预付费余额：充值会加 **4.6% + $0.31 手续费**，充 $50 实际付 $52.61，余额到账整 $50。余额为零时付费请求返回 **HTTP 402**，余额不会变负数。另一条路是 **OpenCode Go** 订阅——Go $10/月、Go Plus $40/月、Go Teams $20/人/月——覆盖订阅者本人（Go / Go Plus）以及工作区的 API key。

## 如果你要的是「一个 key 到处能用」

反过来就是网关：一个 OpenAI 兼容 key，任何客户端都能调。Poixe AI 的 `/v1/models` 在 2026-12-30 返回 **188 个模型 ID**，base URL 是 `https://api.poixe.com/v1`，官方价 8.0 折，$5 起充。有两点得说实话：今天这 188 个 ID 里带 `:free` 后缀的是 0 条（Poixe 的免费模型写在 `poixe.com/products/free` 页面上，那个页面没法从 `/v1/models` 里 grep 出来）；另外免费条款各家不一样，发代码前先看条款。

在 OpenCode 里用它就是加一段 custom provider 配置到 `opencode.jsonc`，再把模型指过去——OpenCode 本身依然免费开源，Console 是可选项。成本逻辑很简单：Console 的免费档真实存在，但锁在客户端里，而且多数是「拿数据换推理」；中转站的便宜额度是用余额计费，不拿 prompt 计价。

**速答。** key 免费吗？`oc_sk_` 开头的 key 免费创建。免费模型能在 OpenCode 外调吗？不能。免费模型会拿我的数据训练吗？四个写着「可能用于改进」，挑那两个零留存的。充值钱会过期吗？文档没写有效期，但充值得付 4.6% + $0.31。

## 参考来源

- OpenCode 文档，[Console models](https://opencode.ai/docs/console/models)（定价、免费模型清单、隐私条款与「require OpenCode」原句；2026-12-30 访问）
- OpenCode 文档，[Console API overview](https://opencode.ai/docs/console/api)（API keys、个人/服务账号、`oc_sk_` 前缀）
- OpenCode 文档，[Billing](https://opencode.ai/docs/console/billing)（4.6% + $0.31 手续费、余额为 0 时 HTTP 402）
- OpenCode 文档，[Go](https://opencode.ai/docs/console/go)（$10 / $40 / $20 每人每月）
- Poixe AI，[`/v1/models`](https://api.poixe.com/v1/models)、[价格页](https://poixe.com/pricing)、[免费模型页](https://poixe.com/products/free)（2026-12-30 拉取；188 个 ID、列表里 0 条 `:free`、8.0 折、$5 起充）
