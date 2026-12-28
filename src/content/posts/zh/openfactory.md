---
title: "OpenFactory：把 Claude Code、Codex、Grok Build 塞进一个终端，还顺手告诉你哪些没做完"
pubDatetime: 2026-12-28T21:30:00Z
modDatetime: 2026-12-28T21:30:00Z
description: "OpenFactory 是 Agently 开源的 MIT 工具：一个终端里连上 Claude Code、Codex、Grok Build、Gemini CLI，看各套餐额度，还能往仓库里写入角色/流程/检查等纯文本规则。上线 4 天 913 star。含安装、命令、作者自测数据与坑。"
tags: [open-source, claude-code, codex, ai-agents]
draft: false
ogImage: "../../../assets/images/blog/openfactory-cover.png"
---

![AgentlyLabs/openfactory 的 GitHub 仓库页，913 star](../../../assets/images/blog/openfactory-cover.png)

*OpenFactory 的 GitHub 仓库页，截图于 2026-12-29：913 star、112 fork、MIT 协议。仓库创建于 2026-12-24。*

AgentlyLabs 开源的 OpenFactory，只干一件一直被做得很糙的事：把你已经在付费的编程 Agent——Claude Code、Codex、Grok Build、Gemini CLI、OpenCode——收进同一个终端，看每个套餐还剩多少额度，再往你的仓库里写一套纯文本规则，让一个 Agent 写、另一个 Agent 审。仓库 **2026 年 12 月 24 日** 建，五天不到拿到 **913 star、112 fork**，MIT 协议，npm 包 `@agentlylabs/openfactory` 已经到 **v1.23.0**。

更有意思的是它对「哪些还没做成」写得异常坦白。

## OpenFactory 到底是什么

不是模型、不是 Agent、也不是云服务。README 写得很直白：推理仍然发生在你的 Claude Code 或 Codex 里；它不读任何密码和 API Key；界面跑在本机，用量数字在你自己电脑上统计。

它给的是一套**标准**——六个积木，都是你自己的文件：

| 积木 | 里面装什么 |
|---|---|
| Roles（角色） | 谁做什么，谁不许做什么 |
| Workflows（流程） | 从想法到成品的步骤 |
| Checks（检查） | 交给你之前，活儿怎么自证合格 |
| Limits（边界） | 什么必须等你点头：钱、权限、删除、上线 |
| Standard（标准） | 一个能跑的配置必须满足的九行 |
| Numbers（数字） | 要量什么，什么时候该报警 |

`openfactory setup` 会往项目里放一个 `factory/` 目录（三个角色、六个流程）、一份 `AGENTS.md`、审计清单，常见技术栈再附一个跑测试的 CI job。那九行是最实在的部分：「说明与实际一致」「安全操作放行、危险操作停住」「第二个 Agent 复核」「合并由你的规则决定」。脚本改名了、hook 找不到文件了，审计直接挂掉，而不是过几天才炸。

## 能连哪些 CLI，各到什么程度

| CLI | 多账号 | 界面内对话 | 套餐用量（5 小时 / 周） | 建 + 审 |
|---|---|---|---|---|
| Claude Code | 支持 | 支持 | 支持 | 支持 |
| Codex | 支持 | 支持 | 支持 | 支持 |
| Grok Build | 支持 | 支持 | 支持 | 要自己补几行 |
| Antigravity CLI | — | 支持 | 支持 | 要自己补几行 |
| Gemini CLI | 支持 | 在自己 App 里 | 支持 | 要自己补几行 |
| OpenCode | — | 支持 | — | 要自己补几行 |

README 原话：「我们自己在用前两个；其他的按各家文档接，我们还没登录过。」所以被验证过的路径是 Claude Code 和 Codex，其余是文档，不是承诺。

## 安装与第一次运行

```bash
npm install -g @agentlylabs/openfactory   # 装一次
openfactory                                # 之后在哪都能开
```

要求 Git 和 Node 18 以上，零依赖；setup 只新增文件，不改不删，也不运行你的代码。在项目里可以把 `Set up OpenFactory in this project: https://github.com/AgentlyLabs/openfactory` 粘给你的编程 Agent，或者自己跑：

```bash
npx --yes github:AgentlyLabs/openfactory setup
npx github:AgentlyLabs/openfactory run "让用户可以导出笔记" --workflow feature
```

`run` 会把任务交给一个全新的 Agent，在它自己的 worktree 里干；跑检查、让第二个 Agent 复核、复核不过就打回去改，最后停在合并前——合不合是你或你 lead 的决定。其它命令：`check`（审计，能进 CI）、`fix`（修配置）、`report`、`pace`、`save <name>`（把一套团队配置存下来给别的项目用）。

![OpenFactory Accounts 界面（官方示例数据）](../../../assets/images/blog/openfactory-2.png)

*OpenFactory 的 Accounts 界面，取自项目 README：三个 Claude 套餐、ChatGPT Plus、Grok 排一张表，各自显示 5 小时与周额度，快到限额会提前警告。*

## 作者自己公布的自测数据

`docs/measurements.md` 把小样本合成项目的测试连失败一起放出来了。1.1.0 版本，只粘一条消息、没人回答：

| | 坏配置 | 有代码没配置 | 空文件夹 | 耗时 |
|---|---|---|---|---|
| Claude Code（Sonnet 5.6） | 9 行过 6 和 5 | 7 和 7 | 4 和 4 | 25–82 秒 |
| Codex（`gpt-6-luna`，high effort） | 7 / 9 | 7 / 9 | 4 / 9 | 48–216 秒 |
| Codex（`gpt-5.6-terra`） | 7 / 9 | 7 / 9 | 4 / 9 | 64–310 秒 |
| Codex 用默认设置 | 6 次里 2 次 5+ | 6 次里 2 次 5+ | 9 行过 4–5 | 14–207 秒 |

再来一轮 24 个新会话：每种配置 6 个，每个只给一句话（加功能、埋 bug、导出 Excel）。用 Claude Code 时，配了工厂的 6 个会话里 **6 个都有第二个 Agent 复核，没配的 0 个**；但六次总耗时 **571 秒对 150 秒**（接近 4 倍），而结果两边全对——也就是说这套配置买到的是「被复核」，不是「更正确」。用 Codex 时，复核 **0 次**；它只跑那条检查命令，从不试自己刚写的功能。

同样记在案：Codex 用默认设置时，12 个带代码的项目里有 8 个读完步骤只报了个计划或反问就收工；还有一次报告了根本没写过的文件。PR、CI、合并**都没测**。

## 值得先知道的坑

- **它是标准 + 配置工具，不是强制手段。** 「Agent 被要求别碰你的业务代码，但没有任何东西强制它」——README 原话。提交前自己看 `git diff`。
- **角色边界是软的。** 让 Agent 给支付加一个安全复核角色：Claude Code 两次都做对；Codex 四次里只有最后一次成，还把角色文件名字写错且没提。
- **先把所有东西 commit 再开始**，Git 能帮你找回任何一行；早期一次 Codex 运行里确实有文件被删了一阵。
- **Codex 沙箱两个坑：** 关掉网络访问时不许程序监听端口；空文件夹里 `git init` 可能被拒。
- **它同时是广告。** Agently 卖同思路的托管产品 Rooms；OpenFactory 是「我们踩过的坑送你了」。仓库里的文件是你的，公司不是慈善机构。
- **归属说明：** README 把想法归给 Boris Cherny 的 Claude Code 用法建议，并写明泛化到任意 Agent 是社区做法，既非本尊也非 Anthropic 审核或背书。

## 跑起来要花多少钱

OpenFactory 本身免费、MIT。它靠你已有的订阅跑，这是卖点也是边界：额度面板读的是套餐窗口（五小时、一周），所以它是为订阅账号设计的。不想养好几个订阅的话，这些 CLI 也能指向同一个按量 Key：Claude Code 改 `ANTHROPIC_BASE_URL`，Codex CLI 改自定义 `base_url`，走 Poixe 这类网关就是一个余额、官方价 8 折、可用 188 个模型 ID、$5 起充。代价是没有那两根额度条和「这个套餐用完了换下一个」的接力，好处是只有一张账单。

## 参考来源

- [AgentlyLabs/openfactory（GitHub）](https://github.com/AgentlyLabs/openfactory) — README，2026-12-29 查
- [docs/measurements.md](https://github.com/AgentlyLabs/openfactory/blob/main/docs/measurements.md) — 作者自测数据
- [openfactory.agently.dev](https://openfactory.agently.dev/) — 项目主页与演示
- [npm: @agentlylabs/openfactory](https://www.npmjs.com/package/@agentlylabs/openfactory) — v1.23.0，2026-12-29 查
- GitHub API 2026-12-29：913 star、112 fork、MIT、2026-12-24 创建
- [Poixe 文档 — 模型定价](https://docs.poixe.com/docs/models-pricing/pricing) — 8 折与充值说明，2026-12-29 查
