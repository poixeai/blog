---
title: "Claude Code agent teams 怎么用：开启多会话协作、tmux 分屏，以及队友不出现时的四个检查点"
pubDatetime: 2026-12-28T18:06:00Z
modDatetime: 2026-12-28T18:06:00Z
description: "agent teams 是 Claude Code 的实验性多会话模式：CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1、领队+队友各自独立上下文、tmux/iTerm2 分屏、~/.claude/teams 邮箱文件、队友怎么选模型，以及目前还存在的限制。"
tags: [claude-code, agent-teams, parallel-agents, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-agent-teams-cover.png"
---

![Claude Code 文档：Orchestrate teams of Claude Code sessions，带实验性功能警告框](../../../assets/images/blog/claude-code-agent-teams-cover.png)

*Claude Code 文档里的 agent teams 页面，截图于 2026-12-29。功能默认关闭，要靠一个环境变量打开。*

单个会话里派出几个子代理、等它们把结果汇报回来，那叫 subagent。agent teams 是更吵的版本：几个完整的 Claude Code 会话，各自有独立上下文窗口，通过邮箱互相发消息，还共享一个任务列表自己领活干，其中一个当领队（lead）负责指派。

它是实验功能，默认关闭，文档页叫「Orchestrate teams of Claude Code sessions」。真正要设的东西、文档里埋在后面的细节，以及目前会踩到的坑，都在下面。

## 打开它（以及没人读的那个副作用）

```json
{
  "env": {
    "CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS": "1"
  }
}
```

写进 `~/.claude/settings.json`，或者在 shell 里直接 export。

副作用是：开了 agent teams 之后，**只要 Claude 给子代理起了名字，它就以队友身份启动**。而 Claude 现在会自己给普通子代理起名字，方便后面发消息，所以你没打算组队、只是随手委派时也可能突然冒出队友。不想这样的话把变量设成 `0`，不用重启会话：Claude Code 保存 settings 文件时会重新应用 `env`，每次 spawn 子代理也会重读这个变量。注意优先级：项目设置、本地设置和 `--settings` 都压过用户文件，managed settings 最后生效。

另外，派队友需要**交互式会话**。`-p` 无头模式或 Agent SDK 里，即使开了开关也不会 spawn 队友，有名字的子代理就当普通 subagent 跑。

## 进程内还是分屏

默认所有队友跑在**进程内**，就在你主终端里，提示词框下面的 agent 面板列出来。上下键选中，回车看它的对话并直接给那个队友打字，Esc 清掉选中（正在看它对话时 Esc 会打断它这一轮）。队友闲下来 30 秒后行会隐藏，但进程没停，发消息就回来。三个以上空闲时会折叠成 `N idle agents` 一行。

想一人一屏：

```json
{ "teammateMode": "auto" }
```

`auto` 表示在 tmux 或 iTerm2 里跑就分屏，别的终端退回进程内；也可以写死 `tmux` 或 `iterm2`。单次会话有 `--teammate-mode` 参数，同样是实验性，`claude --help` 里看不到。iTerm2 要装 `it2` CLI 并打开 Python API；Windows 得在 WSL 里跑 Claude Code 和 tmux。

![官方示意图：subagent 扇出后把结果汇报回主代理，agent teams 通过共享任务列表协作、队友之间直接通信](../../../assets/images/blog/agent-teams-diagram.png)

*Anthropic 自己的对比图：subagent 向上汇报，队友之间横向通信、自己领任务。*

## 队友从哪来、用哪个模型

Claude 在 teams 开启时用带 `name` 的 Agent 调用启动队友——fork 或带 `isolation` 的调用除外。没有确认弹窗。

模型按这个顺序挑：

| 顺序 | 来源 |
| --- | --- |
| 1 | 你的 spawn 提示词里给那个队友点名的模型 |
| 2 | 调用的 subagent 定义里的 `model`（`inherit` = 跟领队） |
| 3 | `CLAUDE_CODE_SUBAGENT_MODEL`（只要不是 `inherit`） |
| 4 | 领队当前模型 |

`CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1`（v2.1.257+）跳过前两条。`teammateDefaultModel` 已在 v2.1.234 移除，残留值会被忽略。选中的模型若被 `availableModels` 白名单挡住，Claude Code 会换同系列版本，否则退回领队的模型。

## 任务、邮箱和磁盘上的文件

有 Task 工具的代理共享一个任务列表，三种状态（pending / in progress / completed），任务之间能挂依赖，依赖没完成就显示为 blocked。领队可以指派，队友做完一个也能自己领下一个空闲任务。Anthropic 的建议是每个队友 5–6 个任务、总共 3–5 个队友。

队伍存在会话派生的名字下（`session-` 加会话 ID 前 8 位）：

- 队伍配置：`~/.claude/teams/{team-name}/config.json`，领队正常退出时这个目录会被删掉。别手改，里面是会话 ID 和 tmux pane ID。
- 邮箱：`~/.claude/teams/{team-name}/inboxes/{agent-name}.json`，只有写进这个文件才算「消息已发出」。
- 任务列表：`~/.claude/tasks/{team-name}/`，会话结束后还在，保留时长跟 `cleanupPeriodDays` 走。

项目目录里没有对应的配置，仓库里的 `.claude/teams/teams.json` 只是普通文件。

三个 hook 可以做质量门：`TeammateIdle`、`TaskCreated`、`TaskCompleted`，退出码 2 表示打回并附反馈，后两个能直接阻止创建/完成。

## 成本与权限的坑

没人说清楚的一点：队友不是免费的并行。每个队友独立上下文、独立计费，token 随活跃队友数线性上涨。用预充值余额的人还会遇到这个细节——进程内队友的请求不在主对话的缓存分组里，它的 prompt cache 默认只留 **5 分钟**，订阅版也一样；`subagentPromptCacheTtl: "1h"` 能拉到一小时，写缓存更贵。

权限是继承来的，不是谈出来的。新队友沿用领队的模式，包括 `--dangerously-skip-permissions` 带来的 `bypassPermissions`；领队是 `dontAsk` 时队友改为 Manual（分屏队友要 v2.1.317+）。进程内队友不在 plan 模式时，即使你把它切到 Manual，它照样按领队的 `acceptEdits`、`auto` 或 `bypassPermissions` 跑——要把领队也切回 Manual 才会真的问你。队友的权限弹窗出现在领队会话里。别的代理发来的 `SendMessage` 永远不能替你批准权限；auto 模式下分类器把转发的「已批准」当不可信输入处理。

走中转也一样算账。以 Poixe 为例：`ANTHROPIC_BASE_URL=https://api.poixe.com`（Anthropic 协议，不带 `/v1`）加 `ANTHROPIC_AUTH_TOKEN`；`claude-sonnet-5-6` 标价 $2/$10 每百万 token，平台 `level_config` 2000 打 0.8 折后是 $1.60 输入 / $8.00 输出，缓存读取 $0.08，扣的是美元余额。开三个 Sonnet 队友，每轮输入侧的消耗基本乘四。

## 现在的限制

- 退出再恢复（resume）后，进程内队友是停的，得让领队重新 spawn。
- 任务状态会滞后：队友忘了标记完成，依赖它的任务就卡在 blocked。
- 退出是协商式的，慢——队友先把当前这轮工具调用做完。
- 一个会话只能有一个队，不能嵌套队，领队在整个会话生命周期里固定。
- 进程内队友不能跑后台 subagent，请求会报错或退化成前台。
- 分屏依赖 tmux 或 iTerm2；iTerm2 不用 tmux 的话用量标签会丢。

领队退出后残留的 pane 在一个叫 `claude-swarm-<lead-pid>` 的 tmux server 里，确认进程已退可以用 `tmux -L claude-swarm-<pid> kill-session -t claude-swarm` 收尾。

## 参考来源

- Claude Code 文档：Orchestrate teams of Claude Code sessions — https://code.claude.com/docs/en/agent-teams
- Claude Code 文档：Subagents — https://code.claude.com/docs/en/sub-agents · Cross-session messaging — https://code.claude.com/docs/en/cross-session-messaging
- Claude Code 文档：Settings reference（`teammateMode`、`subagentPromptCacheTtl`、`cleanupPeriodDays`）— https://code.claude.com/docs/en/settings-reference
- Claude Code 文档：Hooks（`TeammateIdle`、`TaskCreated`、`TaskCompleted`）— https://code.claude.com/docs/en/hooks
- Poixe AI：https://poixe.com/pricing · `GET https://api.poixe.com/v1/models`（188 个 ID，2026-12-29 查询）· `price_v2`：`claude-sonnet-5-6` 2/0.1/10，`level_config` 2000 → 0.8
