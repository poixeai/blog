---
title: "Claude Code Subagents 怎么配：.claude/agents 文件、模型选择与 Haiku 省钱账（2026 年 12 月）"
pubDatetime: 2026-12-22T17:15:00Z
modDatetime: 2026-12-22T17:15:00Z
description: "Claude Code 的 subagent 在独立上下文里干活，但会自己发请求，官方文档明说这些请求计入主对话的同一份用量限额。这篇按 2026-12-23 的官方文档把配置文件、作用域优先级、模型优先级（model 字段 vs CLAUDE_CODE_SUBAGENT_MODEL）和账单算清楚：100K 输入 + 3K 输出，Haiku 5.5 是 $0.01、Opus 5.6 是 $0.46，Poixe 8 折后 $0.0092 对 $0.368。"
tags: [claude-code, subagents, haiku, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-subagents-cost-cover.png"
---

![Claude Code 官方文档 Create custom subagents 页面](../../../assets/images/blog/claude-code-subagents-cost-cover.png)

*Claude Code 官方文档「Create custom subagents」（code.claude.com/docs/en/sub-agents，2026-12-23 截取）。*

搜「claude code subagents」大概率会落到官方文档，看到一段 YAML，然后关掉页面。文件本身不难，多数教程没讲的是账单：subagent 会自己发请求，文档原话是这些请求「count toward the same usage limits as your main conversation」，也就是和你主对话算同一份用量。所以「用 subagent 省上下文」是对的，「用 subagent 省钱」完全取决于你在 `model` 字段里填了什么。

下面按 **2026 年 12 月 23 日**的官方文档，把配置、优先级和算术写清楚。

## 文件长什么样、放哪

![Claude Code 文档 Write subagent files 章节：.claude/agents/code-reviewer.md 的 frontmatter 示例](../../../assets/images/blog/claude-code-subagents-cost-2.png)

*官方的例子：一个子代理只要四行 frontmatter（2026-12-23 截取）。*

```markdown
---
name: code-reviewer
description: Reviews code for quality and best practices
tools: Read, Glob, Grep
model: haiku
---

You are a code reviewer. When invoked, analyze the code and provide
specific, actionable feedback.
```

只有 `name` 和 `description` 是必填的，第二个 `---` 之后的全部内容就是它的 system prompt。Claude Code 会监听 `~/.claude/agents/` 和 `.claude/agents/`，改完几秒内生效、不用重启——但在用 `--add-dir` 加进来的目录里，必须重启。

作用域优先级（高到低）：

| 位置 | 作用范围 | 优先级 |
|---|---|---|
| Managed settings | 整个组织 | 1 |
| `--agents` CLI 传入的 JSON | 本次会话 | 2 |
| `.claude/agents/` | 当前项目 | 3 |
| `~/.claude/agents/` | 你所有项目 | 4 |
| 插件的 `agents/` | 启用该插件的项目 | 5 |

## 会影响账单的字段

| 字段 | 默认 | 作用 |
|---|---|---|
| `tools` / `disallowedTools` | 全部继承 | 限制它能碰的工具 |
| `model` | 主对话的模型 | `sonnet`、`opus`、`haiku`、`fable`、完整 ID 或 `inherit` |
| `effort` | 继承 | `low` 到 `max`；便宜模型开 `high` 可能比大模型开 `low` 更贵 |
| `maxTurns` | 不限 | 防止跑飞；到上限返回的结果标记为 partial |
| `background` | 自定义子代理默认开 | 你继续干活，它在后台跑 |
| `isolation: worktree` | 关 | 在临时 git worktree 里跑 |
| `memory` | 关 | 跨会话记忆：`user` / `project` / `local` |
| `experimental.cacheTtl` | 5m | 设 `1h` 让长任务的提示缓存活更久 |

## subagent 到底跑在哪个模型上

按下面顺序取第一个命中的：

1. 单次调用时 Claude 传的 `model` 参数
2. 文件里的 `model` 字段
3. 环境变量 `CLAUDE_CODE_SUBAGENT_MODEL`
4. 主对话的模型（嵌套子代理则取「生它的那个 subagent」的模型）

两个走中转时容易踩的点。第一，只设 `CLAUDE_CODE_SUBAGENT_MODEL` **改不了**内置的 Explore 和 Plan，还得加 `CLAUDE_CODE_SUBAGENT_MODEL_FORCE=1`（v2.1.257 起）。第二，内置 Explore 默认不便宜：当主对话跑的是 Fable、你又通过 `ANTHROPIC_BASE_URL` 网关接出去时，Explore 会跑在 `opus` 别名上——在 Poixe 这类中转上就是 Opus 的价钱。想让它便宜，就在用户级建一个同名 `Explore` 子代理，写明 `model: haiku`。当前模型可以在 `/tasks` 里看到（v2.1.242 起）。

## 算账：同一个委派差 40 倍

一个 subagent 读 100K Token 代码、回 3K Token 摘要（prompt ≤ 100K）：

| 模型 | 官方价（输入 $0.10–$4 / 输出 $0.50–$20） | Poixe 8.0 折 |
|---|---|---|
| `claude-haiku-5-5` | **$0.0115** | **$0.0092** |
| `claude-sonnet-5-6` | $0.2300 | $0.1840 |
| `claude-opus-5-6` | **$0.4600** | **$0.3680** |

同样的活儿，价差 40 倍。再看决定长会话成本的缓存读价：Haiku 5.5 / Sonnet 5.6 / Opus 5.6 每百万 Token 分别是 $0.01 / $0.10 / $0.20，Poixe 8 折后是 $0.008 / $0.08 / $0.16。

然后是个坑：**Haiku 5.5 在 prompt 超过 100K 后进高价档**——输入 $0.50、输出 $2.50，不再是 $0.10 / $0.50。一份 150K Token 的上下文要花 $0.0825，按低价档算是 $0.0165，整整 5 倍，而且恰好发生在你为了省钱选的模型上。给 Haiku 的子代理写窄的 prompt、小的 `tools` 列表和 `maxTurns`，别让它吞整个仓库。

还有两笔容易忘的账：每个 subagent 的 `description` 都占主对话的上下文（合计超过 15,000 Token 会有警告）；并发上限是内存大于 4GB 时 64 个、否则 32 个（`CLAUDE_CODE_MAX_CONCURRENT_SUBAGENTS`）；嵌套默认最多三层。

## 接到中转上

subagent 和主会话走同一个连接，所以三行环境变量就够了：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com   # Anthropic Messages，不带 /v1
export ANTHROPIC_AUTH_TOKEN=sk-...                 # 你的 Poixe API Key
claude
```

然后在文件里写 `model: claude-haiku-5-5`，用 `/tasks` 确认。Poixe 上 `claude-haiku-5-5`、`claude-sonnet-5-6`、`claude-opus-5-6` 都是官方价 8.0 折，$5 起充；OpenAI 兼容入口是 `https://api.poixe.com/v1`。

## 会浪费一下午的报错

- frontmatter 里拼错的字段会被**静默忽略**。跑 `claude --debug`，在日志里搜 “does not recognize or apply”（v2.1.296 起）。
- 没有 `name` 的文件被当成文档；`name` 里带 `:` 的文件会被跳过。
- `tools` 里没有一项能解析成真工具时，子代理通常直接启动失败。
- 同一个 `agents` 目录里 `name` 不能重复，`/doctor` 会报出来。
- Explore 和 Plan 可能跑完不给可恢复的 ID；要接着干的活，用 `general-purpose` 或自定义子代理。
- 结果会回到主上下文。十个话多的子代理，就算活儿都在外面干，上下文照样被它们吃掉。

## 参考来源

- Claude Code Docs, "Create custom subagents"（frontmatter 参考、作用域表、模型优先级、并发上限、`CLAUDE_CODE_SUBAGENT_MODEL_FORCE`，2026-12-23 读取）: https://code.claude.com/docs/en/sub-agents
- Claude Code Docs, "Costs"（plan usage 拆分说明）: https://code.claude.com/docs/en/costs
- Poixe AI 价格与模型列表（快照 2026-12-23）: https://poixe.com/pricing · https://docs.poixe.com · https://api.poixe.com/v1/models
