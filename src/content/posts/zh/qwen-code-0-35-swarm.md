---
title: "Qwen Code 0.35 加了默认关闭的 Swarm 多会话编排：0.35.0 / 0.35.1 更新了什么，怎么开"
pubDatetime: 2026-12-31T03:10:00Z
modDatetime: 2026-12-31T03:10:00Z
description: "Qwen Code v0.35.0（12 月 30 日）把 daemon 端的多会话 Swarm 编排塞进了 Web Shell，靠默认关闭的 experimental.swarm 开关控制，命令是 /swarm。v0.35.1 第二天补了 SDK 权限默认值和阿里云 OSS 加密备份。这篇讲清 swarm 到底是什么、怎么开、开之前要知道的几个上限。"
tags: [qwen-code, coding-agent, cli, open-source]
draft: false
ogImage: "../../../assets/images/blog/qwen-code-0-35-swarm-cover.png"
---

![Qwen Code v0.35.0 的 GitHub Release 页面，Highlights 列表里第五条是默认关闭的 experimental.swarm](../../../assets/images/blog/qwen-code-0-35-swarm-cover.png)

*QwenLM/qwen-code 的 v0.35.0，发布时间 2026-12-30 05:02 UTC，Highlights 第五条就是 Swarm 编排。*

Qwen Code 两天发了两个版本：v0.35.0 在 12 月 30 日 05:02 UTC 发布，亮点一长串；v0.35.1 在 12 月 31 日 01:38 UTC 跟上。两个版本都写着「No known breaking changes」。npm 上 `@qwen-code/qwen-code` 最新是 0.35.1，仓库 star 数 12 月 31 日查是 31,721。

0.35.0 最抓眼球的是 swarm：`packages/serve` 现在托管多会话编排，挂在默认关闭的 `experimental.swarm` 开关后面，release note 说改动**不用重启 daemon** 就生效。

## Swarm 到底是什么

Qwen Code 的设计文档（`docs/design/2026-12-26-daemon-swarm-orchestration.md`）写得很直白：一个 **Coordinator 会话 + 多个常驻 Worker 会话**，共享三份持久化状态，都放在会话运行目录下：

| 文件 | 内容 |
|---|---|
| `board.jsonl` | 只追加、带序号的公共留言板（`#1..#head`），按 requestId 幂等去重 |
| `plan.json` | 带版本的目标、线程和 work item，`submissionState` 与 `verificationState` 分开记 |
| `roster.json` | 成员：名字、角色、状态、会话 id、模型、worktree、读取游标 |

Worker 是真的子会话（`sourceType: sub_session`），不是同一个上下文窗口里开的小号。`branch` 模式下每个 worker 在自己的 git worktree 里干活，默认在 `.qwen/worktrees`，分支名 `swarm/<swarmId>/<memberName>`；`inherit` 模式直接在工作区根目录跑。非 Git 工作区开 `branch` 模式会直接报错。

工具面是刻意不对称的：Coordinator 有 5 个会话级 MCP 工具（`swarm`、`swarm_plan`、`post_message`、`read_board`、`swarm_wait`），Worker 只有 4 个、永远看不到 `swarm_plan`。身份绑在 daemon 内存里，worker 冒充不了别的成员发言。

两个细节解释了你将来看到的账单：`swarm_wait` 是**非阻塞**的——没新消息就把成员挂起直接返回，空闲 worker 不烧 token，等有人发帖才唤醒；另外有看门狗，在还有未完成 work item 且没人干活时，每个 board head 最多唤醒 coordinator 一次。

## 怎么开

开关是 `experimental.swarm`，默认 `false`。Web Shell 设置里有这个开关；斜杠命令处理器认四种写法：

```text
/swarm <goal>      用这个目标开一个 swarm
/swarm             概览（等同 /swarm status）
/swarm board       看公共留言板
/swarm stop        停掉当前 swarm
```

12 月 31 日有两个东西是查不到的：这个开关还没写进 `docs/users/configuration/settings.md` 的 `experimental.*` 表格；仓库里也没有 `--swarm` 的 CLI 旗标（唯一匹配是一个 CSS 模块）。也就是说，目前它是 Web Shell + daemon 的功能，交互式 CLI 里开不了。

开关关闭时，daemon 的 swarm 端点会 fail closed 返回 `403 swarm_disabled`（停掉已激活的 swarm 仍允许）。开关打开但会话没激活 swarm 的话，文档说该会话零工具 token、零后台计时器。

## 0.35.0 的其他更新

- Local service status 增加 **Runtime resources**：可以搜索、排序、按单个 / 按工作区 / 按页批量释放空闲 runtime。
- Managed Agent 会话支持对排队消息 **Send now / Send all now**，中途打断正在流的模型回复立刻投递。
- Web Shell 在上下文压缩、切模型、Thinking Effort 变更处显示居中分隔条，带前后值。
- Daemon Status Diagnostics 里加了只读、有界的 **daemon 日志尾部查看器**。
- 学到的 `SKILL.md` 草稿支持可控、可审计、可回滚的工作区安装与撤销。

## 第二天补的 v0.35.1

![Qwen Code v0.35.1 的 GitHub Release 页面，六条 Highlights](../../../assets/images/blog/qwen-code-0-35-swarm-2.png)

*v0.35.1，2026-12-31 01:38 UTC。无破坏性变更，亮点里没有动 swarm 开关。*

- TypeScript / Python SDK 的 stream-JSON 会话在支持的 CLI 上默认改成 **Ask Permissions**（显式模式和设置优先）。
- 本地 daemon 可以在目录备份之外，定时把**加密备份传到阿里云 OSS**。
- **Auto** 模式对常规本地读文件、搜索、列目录、图片裁剪、scratch 目录编辑和可识别的只读 shell 命令，跳过审批提示和分类器调用。
- Session Overview 给受信任的本地 daemon 工作区加了 **Running tasks** 标签页，带搜索、筛选、刷新和确认停止。
- Web Shell 运行保存好的工作流前，会先预览输入和计划阶段。
- **跨工作区委派**：把任务派给目标会话、转发它的单轮结果，并且可以中途停止。

## 让它开多个 worker 之前

1. **实验性 + 只走 daemon。** 需要 `qwen serve` 和 Web Shell，release note 自己写的是默认关闭。
2. **默认上限 8 个 worker**（不含 coordinator）。每个 worker 都是独立会话、各自消耗模型调用，账单随成员数翻倍——测试时先接到便宜端点。Qwen Code 支持任意 OpenAI 兼容 base URL，包括 Poixe AI（`https://api.poixe.com/v1`）这类中转，成本是选端点的问题，不是被锁死。
3. **worktree 需要 Git。** 非 Git 工作区开 `branch` 会报错；`inherit` 能绕过，但 worker 会直接改同一份工作树。
4. **开关请在界面里点。** `experimental.swarm` 还没进设置文档的表格，别照着博客手改 JSON——去 Web Shell 设置里打开，并确认生效值变了。

## 参考来源

- [QwenLM/qwen-code release v0.35.0（2026-12-30）](https://github.com/QwenLM/qwen-code/releases/tag/v0.35.0)
- [QwenLM/qwen-code release v0.35.1（2026-12-31）](https://github.com/QwenLM/qwen-code/releases/tag/v0.35.1)
- [设计文档：Daemon-first swarm orchestration（2026-12-26）](https://github.com/QwenLM/qwen-code/blob/main/docs/design/2026-12-26-daemon-swarm-orchestration.md)
- [packages/web-shell/client/components/swarm/swarm-command-handler.ts](https://github.com/QwenLM/qwen-code/blob/main/packages/web-shell/client/components/swarm/swarm-command-handler.ts)
- [设置文档：experimental 开关表（2026-12-31 查，尚无 swarm 行）](https://github.com/QwenLM/qwen-code/blob/main/docs/users/configuration/settings.md)
- [npm：@qwen-code/qwen-code](https://www.npmjs.com/package/@qwen-code/qwen-code)（最新 0.35.1，2026-12-31 查）
