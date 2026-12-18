---
title: "Kimi K3 下架了：App 和 Kimi Code 已停用，API 还能用吗？K3.1 Pro 切换与价格（2026-12）"
pubDatetime: 2026-12-18T20:15:00Z
modDatetime: 2026-12-18T20:15:00Z
description: "12 月 18 日 20:00，Kimi 把 K3 和 K3-256K 从 App 和 Kimi Code 里下线，GitHub Copilot 同一天也下掉了 Kimi K3。哪些地方还能调 kimi-k3、K3.1 Pro 的模型 ID 和官方价格、以及从 k3 切到 k3.1-pro 的具体步骤。"
tags: [kimi, kimi-k3, model-deprecation, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/kimi-k3-retired-december-18-cover.png"
---

![Hugging Face 上的 moonshotai/Kimi-K3.1-Pro 模型页，Kimi K3 的开源继任者](../../../assets/images/blog/kimi-k3-retired-december-18-cover.png)

*继任者：Hugging Face 上的 `moonshotai/Kimi-K3.1-Pro`，参数卡显示 2.8T、100 万上下文（2026-12-19 截图）。*

Kimi K3——月之暗面 7 月 16 日在 WAIC 发布的 2.8 万亿参数、100 万上下文旗舰——在 **2026 年 12 月 18 日 20:00（北京时间）** 停止了服务，上线满打满算 5 个月。`k3` 和 `k3-256k` 两个模型 ID 一起从 Kimi App 和 Kimi Code Plan 里下线。Kimi Code 文档里那条黄色的「K3 与 K3 256K 即将下线」提示，提前一周就挂出来了。

只看标题容易误会成「K3 的 API 也没了」。并没有——至少不是所有地方都没了。下面说清楚 12 月 18 日到底改了什么、`kimi-k3` 现在还能在哪调、以及最快的 K3.1 Pro 切换路径。

![Kimi Code 文档模型配置页，黄色提示 K3 与 K3 256K 即将下线](../../../assets/images/blog/kimi-k3-retired-december-18-2.png)

*Kimi Code 文档「模型配置」页，2026-12-19 截图：`k3`、`k3-256k` 即将从 Kimi Code Plan 下线，请切到 `k3.1-pro`。*

## 哪些 K3 没了，哪些还在

| 入口 | Kimi K3 状态（2026-12-19 核对） | 替代 |
|---|---|---|
| Kimi App | 12 月 18 日 20:00 下架 | K3.1 Pro |
| Kimi Code Plan（桌面端、CLI、VS Code） | `k3`、`k3-256k` 同时下线 | `k3.1-pro`、`k3.1-pro-highspeed` |
| Kimi API 开放平台（按量付费） | 仍在售：`kimi-k3` $3 / $15 每百万 Token | `kimi-k3.1-pro` $2 / $10 |
| GitHub Copilot | 12 月 18 日全端废弃 | Kimi K3.1 Pro（管理员可能要在模型策略里开启） |
| Poixe AI | `/v1/models` 里仍有 `kimi-k3`（185 个模型） | K3.1 Pro 暂未上架 |

之所以看着乱，原因有两个。第一，Kimi API 开放平台是独立的按量付费产品，官方定价页专门写了一句它和 Kimi 会员、Kimi Code 不是一回事；App 和 Kimi Code 下架通知发出时，国内媒体也报道开放平台暂时没有 K3 API 下线的通告。第二，GitHub Copilot 的废弃同一天生效：changelog 把 Kimi K3 标为 2026-12-18 废弃，推荐替代就是 Kimi K3.1 Pro（一起下掉的还有 MAI-Code-1.1-Flash）。

所以如果你是通过 Poixe AI 这类中转调 `kimi-k3`，一夜之间什么都不会断。不过还是建议换：K3.1 Pro 更新，而且更便宜。

## Kimi Code 里从 `k3` 切到 `k3.1-pro`

官方客户端各自的切法（按 Kimi Code 文档）：

- **桌面端：** 在输入框里的模型选择器里切换；列表里没有 K3.1 Pro 就重启客户端或重新登录。
- **CLI：** 输入 `/model` 即可，不用改配置；新模型没出现的话先 `/logout` 再 `/login`。
- **VS Code 插件：** 在输入栏下拉菜单里选；没有就重启 VS Code 或重装插件。

截至 2026 年 12 月，Kimi Code Plan 里的模型 ID：

| 模型 ID | 是什么 | 说明 |
|---|---|---|
| `k3.1-pro` | K3.1 Pro，3T 级参数、100 万上下文，仅思考模式 | Plus / Moderato 为 262,144 上下文，Pro 及以上 1,048,576 |
| `k3.1-pro-highspeed` | 同一个模型的高速版 | 约 2–3 倍速，约 2 倍消耗 |
| `kimi-for-coding` | K2.8 Preview | 综合接近 K3、思考效率更高；关闭思考的请求会路由到它 |
| `kimi-for-coding-highspeed` | K2.7 Code Highspeed | 输出约 5–6 倍速，3 倍消耗 |
| `k3`、`k3-256k` | 2026-12-18 已下线 | — |

同一页里有两个坑。K3.1 Pro 只支持思考模式（`reasoning_effort: low / high / max`，默认 `high`），关闭思考的请求会被直接拒绝；模型 ID 填错也不会报错，而是静默兜底到 K2.8 Preview 的无思考版本——改完配置发现回答突然变笨，先检查模型名拼写。

**第三方工具：** Kimi Code API 支持 OpenAI（Responses / Chat Completions）和 Anthropic 协议，API Key 在 Kimi Code 控制台创建，Base URL 按地区填：

| 协议 | 国内 | 海外 |
|---|---|---|
| OpenAI（Responses / Chat Completions） | `https://api.kimi.com/coding/v1` | `https://api.kimi.ai/coding/v1` |
| Anthropic 兼容 | `https://api.kimi.com/coding/` | `https://api.kimi.ai/coding/` |

文档建议支持 Responses API 的工具优先用原生 Responses 格式。

## K3.1 Pro 现在什么价

![Kimi API 开放平台定价页 K3 系列价格表](../../../assets/images/blog/kimi-k3-retired-december-18-3.png)

*Kimi API 开放平台定价页，2026-12-19 截图：`kimi-k3.1-pro` $2 / $10 每百万 Token，`kimi-k3` $3 / $15。*

| Kimi API，每百万 Token | 输入 | 缓存命中 | 输出 |
|---|---|---|---|
| `kimi-k3.1-pro` | $2.00 | $0.20 | $10.00 |
| `kimi-k3.1-pro-highspeed` | $4.00 | $0.20 | $20.00 |
| `kimi-k3` | $3.00 | $0.30 | $15.00 |

K3.1 Pro 的输入和输出都比 K3 便宜约三分之一，而且是官方说的从 K3 经大规模强化学习后训练出来的 3T 级模型。K3 系列都保留 1,048,576 上下文，上下文缓存自动开启（默认 5 分钟 TTL），`kimi-k3.1-pro` 和 `kimi-k3` 的批量推理按标准价 6 折计费。

在 Poixe AI 这边，`kimi-k3` 仍出现在 `/v1/models` 里，按其 $2.94 输入 / $0.29 缓存 / $14.71 输出 的目录价打 8 折，折合**输入约 $2.35、缓存 $0.23、输出约 $11.77 / 百万 Token**，$5 起充。12 月 19 日核对时，Poixe 的模型列表里还没有 K3.1 Pro。

## K2 系列的倒计时也在走

官方定价页还有一条提醒：整个 K2 系列计划在 2026 年 12 月底全部退役，而且从 2026 年 10 月 31 日起，K2 模型已不再对新注册的 API 用户开放。老用户在此之前还能用。配置里还写着 `kimi-k2.6`、`kimi-k2.7-code` 的，迁移目标同样是 `k3.1-pro`。

## 为什么旗舰 5 个月就撤了

月之暗面不是唯一在加速换代的厂商，但 K3 这次很直接：2.8T 的上一代旗舰退场，接任者更省算力。K3.1 Pro 把 K3 的部分全注意力层换成了门控稀疏注意力来降开销；国内媒体还报道 Kimi 的首款「Flash」模型也在路上了——这是报道，不是官方公告。背后是路线从堆能力上限转向推理效率，和 DeepSeek 的 Flash 系列推着整个市场走的方向一致。

对 API 用户来说，教训很简单：别把模型 ID 硬编码进提示词、文档和配置文件里。现在它们的保质期是按月算的。

## 今天该改什么

- **Kimi Code Plan 用户：** CLI 用 `/model`、桌面端用选择器切到 `k3.1-pro`，顺手清理还写着 `k3` 的旧配置。
- **Kimi API 用户：** `kimi-k3` 还能调，但 `kimi-k3.1-pro` 更便宜也更新，改个模型名重测一遍即可。
- **GitHub Copilot 用户：** K3.1 Pro 没出现在列表里，让管理员在 Copilot 模型策略里开启。
- **中转用户：** 固定模型前先查 `/v1/models`；Poixe AI 上的 `kimi-k3` 目前照常服务。

## 参考来源

- [Kimi Code 文档 — 模型配置](https://kimi.com/code/docs/kimi-code/models.html)（模型 ID、K3/K3-256K 下线通知、`/model` 切换、Base URL；2026-12-19 查阅）
- [Kimi Code 文档 — 在 Codex 中使用](https://kimi.com/code/docs/third-party-tools/codex)（各套餐档位的上下文窗口）
- [Kimi API 开放平台 — 模型推理定价](https://platform.kimi.ai/docs/pricing)（K3 系列价格、K2 退役说明、批量推理折扣；2026-12-19 查阅）
- [Kimi API 开放平台 — Kimi K3.1 Pro 快速开始](https://platform.kimi.ai/docs/guide/kimi-k3-1-pro-quickstart)
- [GitHub Changelog — GitHub Copilot models deprecated on December 18, 2026](https://blog.github.com/changelog/2026-12-18-github-copilot-models-deprecated-on-december-18-2026)
- [Hugging Face — moonshotai/Kimi-K3.1-Pro](https://huggingface.co/moonshotai/Kimi-K3.1-Pro)
- [Tech星球 via 中国网财经 — Kimi K3退场、Flash接棒](https://finance.china.com/TMT/13004688/20261218/50059995.html)；[新浪 — Kimi将于12月18日下架K3模型](https://finance.sina.com.cn/stock/estate/integration/2026-12-17/doc-inkekxiu6571687.shtml)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)、[价格页](https://poixe.com/pricing)（2026-12-18 查阅）
- 本站相关：[Kimi K3 API 价格](/blog/posts/zh/kimi-k3-api-pricing/)、[API 中转倍率怎么看](/blog/posts/zh/api-relay-pricing-ratios-2026/)、[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)
