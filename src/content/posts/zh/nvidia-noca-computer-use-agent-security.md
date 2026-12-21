---
title: "NVIDIA 开源 NOCA：把电脑操作 Agent 的权限关进模型之外的五道锁（OSWorld 88.1%）"
pubDatetime: 2026-12-21T10:30:00Z
modDatetime: 2026-12-21T10:30:00Z
description: "NVIDIA-Labs Open Computer Agent（NOCA）是一个 Apache 2.0 研究框架，核心思路是把权限从模型里拿出去：沙箱隔离、凭据分离、绑定观察结果的动作、精确到参数的人工批准、带证据的完成判定。它怎么跑、OSWorld 拿多少分、怎么接到任意 OpenAI 兼容端点。"
tags: [nvidia, noca, computer-use, ai-agents, ai-safety]
draft: false
ogImage: "../../../assets/images/blog/noca-github-cover.png"
---

![GitHub 上的 NVIDIA/NOCA 仓库页面](../../../assets/images/blog/noca-github-cover.png)

*NVIDIA/NOCA 的 GitHub 仓库页，4.4k stars、434 forks（2026-12-21 查询）。来源：GitHub。*

2026 年 12 月 18 日，NVIDIA Research 发了一篇博客 [Five Controls That Help Keep Computer-Use Agents Within Scope](https://research.nvidia.com/ai-security/five-controls-help-keep-computer-use-agents-within-scope)，讲的是一个很多做 Agent 的人还没注意到的项目：**NVIDIA-Labs Open Computer Agent（NOCA）**，Apache 2.0 开源，代码在 [GitHub](https://github.com/NVIDIA/NOCA)，论文挂在 [arXiv](https://arxiv.org/abs/2612.29645)。

它的前提一句话能说完：模型负责提计划、提动作、提「我做完了」，至于这些提案哪些真的生效，由模型之外的确定性代码决定。

这和主流 Agent 栈是两种赌法 —— 后者基本靠模型自己知道什么时候该停。NOCA 仓库现在已经有 4.4k star。

| | |
|---|---|
| 项目 | NVIDIA-Labs Open Computer Agent（NOCA） |
| 协议 | Apache 2.0 |
| 仓库 | github.com/NVIDIA/NOCA（v0.0.1，2026-12-16） |
| 论文 | arXiv 2612.29645（仓库里也有预览版 PDF） |
| 操作对象 | 另一台目标机器上的桌面、浏览器、终端 |
| 运行模式 | Native、Codex、Lite |
| 是否自带模型权重 | 不带，自己接 OpenAI 兼容端点 |

## 它要解决的问题

电脑操作 Agent 和人一样，是通过屏幕干活的：桌面软件、浏览器、命令行。没有 API 的老系统也能用，这是它的价值。代价是，它在读任何人都能写的网页、文档、邮件，却用的是你账号的权限。

NVIDIA 把风险拆成三条：

- **权限有边界。** Agent 被骗或被攻破时，损失应该留在任务范围内。
- **动作只产生预期效果。** 一个动作只执行一次，按预期执行，并且有记录。
- **完成可验证。** 「做完了」要有证据，不能只凭模型一句话。

这几个洞不是换个更强的模型就能补上的，因为它们长在模型和机器之间的接口上：过期的截图、断掉的连接、没有凭据的成功声明。

## 三个域，凭据各自保管

NOCA 把一次部署拆成宿主机、OpenShell 沙箱和目标机器：

- **宿主机**跑 CLI 和 OpenShell 网关、模型路由器，还有 MCP 工具和文件传输的中继。模型厂商 key、工具凭据、SSH 登录都在这一层。
- **沙箱**跑 Agent 循环（Python，基于 Pydantic AI）和任务记录，只拿一份目标端 CA 证书和 bearer token。
- **目标机器**跑三个 HTTPS 控制器：桌面 8000、浏览器 8001、终端 8002，自己保管 TLS 密钥和令牌校验器。

沙箱调模型只能走宿主机路由器，碰目标只能走认证过的控制器。沙箱被攻破，也拿不到你的 API key。

![NOCA 的三域架构：宿主机、OpenShell 沙箱、目标端](../../../assets/images/blog/noca-architecture.png)

*NOCA 的三域架构，每个域只持有自己底部列出的那几样凭据。来源：NVIDIA Research。*

## 五道锁

1. **权限分离。** key 不进沙箱；中继的工具调用和人审批都带签名并绑定到具体参数；沙箱只能访问自己那台目标的控制器，出网走声明的白名单。
2. **动作绑定观察结果。** 每次桌面观察都有身份和版本号，动作必须带上它们。执行前控制器会检查焦点、几何位置和遮挡；屏幕在观察之后变了，动作就被拒绝，让 Agent 重新看一遍。相当于给 GUI 上了乐观并发控制。
3. **对账而不是重放。** 动作在发出前先落记录。中断之后，结果不明的动作靠重新观察目标来对账，机器答不上来就找人，而不是重试一遍 —— 避免重复提交表单、重复传输文件。
4. **精确到参数的批准。** 一个批准只对那一次调用、那组参数有效；桌面动作的参数里还包括它基于的那次观察。宿主中继的工具批准只能用一次；任务暂停期间目标变了，待批的请求直接失效。
5. **带证据的完成判定。** 规划器把需求拆成带类型检查项的计划，评估模型逐条判定；只有每条被判定满足的要求都能引用到本次运行中录下的观察，且没有悬而未决的动作时，运行时才接受「成功」。

博客对第五条说得很实在：检查只能保证引用的证据是「合格的」，不能保证它「相关」；一张截图到底能不能证明某条要求，仍然是评估模型的判断。

## 它没解决的部分

NVIDIA 自己列了两条限制，比宣传部分更值得读：

- **Agent 继承目标账号的权限。** 控制器通过用户会话操作，所以不管任务是什么，Agent 都有那个账号的全部权限。一条命令可以走终端控制器，也可以在桌面里开个终端敲进去；数据可以走浏览器、命令或剪贴板出去。范围要卡在效果真正发生的地方。
- **哪些锁生效，取决于从哪个入口进。** OpenShell、宿主机、控制器对所有沙箱路径都会执行各自的规则，但批准、对账、证据判定这几样是 Native 运行时加的。换一个入口驱动同样一套控制器，就没有这几样。

另外目前还没有安全分数。博客描述了一套评测方法，既测任务完成，也测同一环境里对手能做到什么，然后明确说实验还在进行。下面表里的数字是能力结果。

## 基准测试

| 基准 | 模型 | 任务数 | 指标 | 成绩 |
|---|---|---|---|---|
| OSWorld 1.0 | Claude Opus 5.5 | 360 | 完全成功（部分得分） | 88.1%（90.8%） |
| OSWorld 2.1 | Claude Opus 5.5 | 108 | 完全成功（部分得分） | 44.4%（83.0%） |
| WebArena-Verified | Claude Opus 5.5 | 678 / 812 | 通过率 | 76.4% |
| MyPCBench | Claude Opus 4.8 | 184 | 满分任务 | 63.6% |
| MyPCBench | GPT-5.6-sol | 184 | 满分任务 | 60.3% |
| WeaveBench | Claude Opus 4.7 | 114 | 通过率（得分 ≥ 0.80） | 42.1% |

细看口子：用的是 NOCA 的任务运行时、开了绑定观察结果的动作和证据判定，每个任务只跑一次、没有 best-of-N，由各基准自己的评估器判分。换到 OSWorld 2.1，完全成功率从 88.1% 掉到 44.4% —— 新测试集难得多。

## 接上你自己的模型端点

Quickstart 支持 Linux（amd64/arm64）和 Apple Silicon macOS；要 Docker、Cosign，想开 VM 目标再加 Multipass。然后：

```bash
noca gateway start
noca router provider create --name poixe --type local \
  --base-url https://api.poixe.com --api-key-env POIXE_API_KEY
noca router route add --alias noca/planning --provider poixe \
  --model '<planning-model-id>' --timeout 600
noca router route add --alias noca/general --provider poixe \
  --model '<vision-model-id>' --timeout 600
noca router start
noca vm create
noca sandbox create
```

这里有三个容易踩的坑：

- **接 OpenAI 兼容网关要用 `--type local`，不是 `--type openai`。** 文档要求 base URL 填端点**根地址**，路由器自己会拼 `/v1/chat/completions`。把 `/v1` 写进 `--base-url`，请求会发到 `/v1/v1/...`。
- **两条路由都要支持 Chat Completions 和强制工具调用。** `noca/general` 用的模型还得能读截图。一个模型全满足的话，两个别名可以指同一个。
- **Codex 模式要上游支持 `/v1/responses`。** 只支持 Chat Completions 的上游不够用。Native 模式走 Chat Completions；规划和最终评估共用一套模型配置，执行模型可以单独设。

路由器固定监听 8090、只绑 127.0.0.1，沙箱通过 `host.openshell.internal:8090/v1` 访问，`noca router probe <sandbox>` 可以端到端探一遍。

拿来做试验的话，任何 OpenAI 兼容端点都行 —— 包括 [Poixe AI](https://poixe.com) 的：一个 `/v1` 入口、多个能看图的模型，规划和截图可以共用一把 key。模型 ID 和配置看[文档](https://docs.poixe.com)。

NOCA 还很早：v0.0.1，研究框架，不是产品。但它讲的这个模式 —— 权限放在模型外面 —— 是电脑操作 Agent 里比榜单分数活得久的那部分。

## 参考来源

- [NVIDIA Research — Five Controls That Help Keep Computer-Use Agents Within Scope](https://research.nvidia.com/ai-security/five-controls-help-keep-computer-use-agents-within-scope)（2026-12-18）
- [GitHub — NVIDIA/NOCA](https://github.com/NVIDIA/NOCA)（Apache 2.0；v0.0.1；star/fork 数于 2026-12-21 查询）
- [arXiv — NVIDIA-Labs Open Computer Agent (NOCA) 白皮书](https://arxiv.org/abs/2612.29645)
- [NVIDIA NOCA 文档 — Overview](https://docs.nvidia.com/noca/docs/overview) 与 [Inference](https://github.com/NVIDIA/NOCA/blob/main/hosted_docs/docs/docs/inference.mdx)
- [NVIDIA NOCA — Quickstart](https://github.com/NVIDIA/NOCA/blob/main/hosted_docs/docs/quickstart/index.mdx)
