---
title: "Cohere 发布 North Code：企业编码 Agent 平台，模型自选、按部署报价（2026 年 12 月）"
pubDatetime: 2026-12-19T18:21:00Z
modDatetime: 2026-12-19T18:21:00Z
description: "Cohere 于 2026 年 12 月 17 日发布 North Code：编码 Agent、每个 PR 可选的安全审查、一层统管模型/工具/预算的治理层。目前跑在 Cohere 专属基础设施上，自有云与本地部署要等到 2027 年，按部署报价、没有公开价格。"
tags: [cohere, coding-agents, enterprise, news]
draft: false
ogImage: "../../../assets/images/blog/cohere-north-code-cover.png"
---

![Cohere North Code 发布主视觉：深色 ASCII 代码背景上的 Cohere 标志与 North Code 字样](../../../assets/images/blog/cohere-north-code-cover.png)

*Cohere 为 North Code 制作的官方主视觉（2026-12-17）。*

Cohere 面向企业的说法一直没变，只是换了说法：数据留在你这里、模型由你挑、控制权在你手上。2026 年 12 月 17 日，它把这套话术用到了软件工程上——**North Code**，一个把编码 Agent、PR 安全审查和治理层打包在一起、并且跑在单独为该客户保留的基础设施上的平台。

公告标题是「Introducing North Code: The sovereign AI coding platform, built for enterprise control」。真正有意思的不是又一家厂商发了编码 Agent，而是 Cohere 选择优化的方向：模型可换、按人按组设预算、每一次模型调用都过一层可导出的审计日志、部署不碰共享云。

## North Code 里到底有什么

| 部件 | Cohere 的说法 |
|---|---|
| 编码 Agent | 负责实现、代码审查和日常维护，交付经过测试的改动，由工程师审核并合并 |
| 自动化 | 按计划触发，或由事件触发，例如构建失败、Jira 新开了 bug |
| 安全审查 | 每个 PR 可选的安全检查，由 Cohere 自己训练的专有网络安全模型驱动；标出问题、解释原因、给出修复建议 |
| 测试 | 补测试提高覆盖率；可按请求扫描整个仓库找漏洞 |
| 治理 | 所有模型调用都经过同一个治理层，审计日志可导出 |
| 管理后台 | 按人、按团队、按模型看采用率、用量和成本 |

Cohere 给 Agent 举的例子都是企业里的日常活儿：按 Jira 需求做原型、迁移并测试一个批处理任务、讲清一个订单怎么从 API 流到数据库、按仓库规范重构代码。安全审查这块，建立在 Cohere 2026 年 11 月收购的 AI 代码审查公司 cubic 之上。

![Cohere North Code 官方截图：Agent 按 Jira 工单 KES-142 改文件、跑 npm test，并开出 PR #218](../../../assets/images/blog/cohere-north-code-2.png)

*Cohere 公告里的截图：Agent 接 Jira 工单 KES-142，改了 4 个文件，跑 `npm test`，开出 PR #218（官方截图）。*

## 模型层才是重点

North Code 不做模型绑定。管理员可以从任意供应商批准模型，改整个团队的默认模型只是一个设置项。公告列出的几条接入路径：

- **Cohere Model Vault**：专属私有推理，也包括跑在 Cohere GPU 上的开源权重模型——Cohere 自家模型和 NVIDIA 的 Nemotron 编码 Agent 系列都在其中。
- **公司已有的云协议**：Amazon Bedrock、Microsoft Azure、Google Vertex AI。
- **公司内部自建的模型端点**。

底层用的是开源项目：公告里点了 OpenCode 和 T3 Code，此外还有其它开源库和 Cohere 自己发布的开放权重模型。

这个故事里还有个模型。**North Mini Code**（`north-mini-code-1.0`）是一个 30B 总参数 / 3B 激活参数的 MoE 模型，专门为编码 Agent 训练，Apache 2.0 许可，256K 上下文、64K 输出。Cohere 文档写明：试用 Key 和生产 Key 都免费，直到把限速用完为止。

## 治理层才是卖点

对安全团队来说，产品的重心在策略层。每一次模型调用都经过统一治理层，所以开发笔记本上和云沙箱里执行的是同一套规则，每次调用都进可导出的审计日志。

管理员决定每个组能用哪些模型、工具、shell 命令和 MCP 服务器，哪些命令必须人工批准，哪些直接禁止。团队和仓库可以把规则改严，不能改松。预算能按人和按团队封顶。本地 Agent 的对话记录留在开发者的电脑上，Cohere 称提示词和代码只会发到组织批准过的端点。

部署也是同样的逻辑：IT 用标准设备管理工具推送客户端，安装包签名、版本可锁定，单点登录让权限跟公司目录同步。GitHub、GitLab、Jira 默认接通；CI/CD、文档系统、身份提供商通过管理员批准的 MCP 连接接入。

## 还没给出的：价格、benchmark、本地部署

| 问题 | 发布时的回答 |
|---|---|
| 价格 | 「North Code is priced per deployment」，找销售谈。没有公开价目，也不能自助注册 |
| 部署 | 目前是 Cohere 为你的组织保留的专属基础设施；自己的云账号和本地部署都计划在 2027 年 |
| Benchmark | 发布时没有公开成绩；安全模型的名称和细节说要到 1 月才给 |
| 内部数据 | Cohere 称上线期间周活用户接近三倍，四周后仍有近九成在用，工程师的使用量是原先最常用编码工具的三倍多 |

这些内部数字当作厂商自报来听，因为没有独立的 benchmark 可以对照。BetaKit 报道说，North Code 和 Cohere 的办公产品 North 是分开订阅的。

## 它面向谁，不面向谁

North Code 瞄准的是这样一类企业：约束在于代码允许在哪里被处理，安全团队必须对 Agent 的权限和花销签字。如果你的卡点是「这个季度代码不能出我们的边界」，那专属基础设施的首发形态意味着，连 Cohere 也要你等到 2027 年才有本地部署。

对个人开发者和小团队来说，这周什么也没变。North Code 没有自助档，Poixe AI 的 `/v1/models` 上也没有 Cohere 的模型（2026-12-20 查到 186 个模型），所以今天还无法通过中转站调 North Mini Code。现实的选择还是本博客读者已经在走的那条路：Claude Code、Codex CLI 或 OpenCode 这样的命令行编码 Agent，配一把 Key 指向 OpenAI 兼容网关。在 Poixe 这边是官方价 8 折、约 106 个免费模型、$5 起充——和「按部署报价」正好是市场的两端。

如果你真正要的是企业级治理，那 North Code 现在可以和 Anthropic 的 Claude Code 企业管控、GitHub 的 Copilot 策略放在同一张清单里比较；如果你只是想用 Agent 写代码、按 Token 付费，自助这条路依然开着。

## 参考来源

- [Cohere — Introducing North Code: The sovereign AI coding platform, built for enterprise control](https://cohere.com/blog/introducing-north-code)（2026-12-17；功能、模型接入、治理、内部使用数据、OpenCode 与 T3 Code）
- [Cohere — North Code 产品页](https://cohere.com/north-code)（部署方式与常见问题：按部署报价、GitHub/GitLab/Jira、模型支持；2026-12-20 核对）
- [Cohere 文档 — North Mini Code](https://docs.cohere.com/docs/north-mini-code-1.0)（30B/3B MoE、Apache 2.0、256K 上下文、64K 输出、限速内免费；2026-12-20 核对）
- [Cohere — Cohere Expands Sovereign AI Platform with AISLE and cubic](https://cohere.com/blog/cohere-expands-its-sovereign-ai-platform-with-aisle-and-cubic) 与 [cubic joins Cohere](https://www.cubic.dev/blog/cubic-joins-cohere)（2026-11-13 收购）
- [BetaKit — Cohere buys AI code review startup Cubic as acquisition spree continues](https://betakit.com/cohere-buys-ai-code-review-startup-cubic-as-acquisition-spree-continues)（2026-11-13）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [Poixe 价格页](https://poixe.com/pricing)（186 个模型、约 106 个免费、8 折、$5 起充、无 Cohere 模型；2026-12-20 核对）
