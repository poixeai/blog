---
title: "Claude Code headless 模式怎么用：claude -p 参数、JSON 输出与无人值守时的权限坑"
pubDatetime: 2026-12-28T13:11:00Z
modDatetime: 2026-12-28T13:11:00Z
description: "Claude Code headless 模式（claude -p）完整说明：为什么 CI 里一定要加 --bare、text/json/stream-json 三种输出、--allowedTools 空格语法、定时任务用 --permission-prompts none，以及 10 分钟后台等待和沙箱藏凭据这两类坑。"
tags: [claude-code, headless, cli, ci, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-headless-mode-cover.png"
---

![Claude Code 文档《Programmatic usage》：最基础的 claude -p 调用方式](../../../assets/images/blog/claude-code-headless-mode-cover.png)

*headless 的入口：加 `-p` 再加你要的参数。截图：code.claude.com/docs/en/headless，2026-12-28。*

Claude Code headless 模式就是同一个 CLI 在提示词前面加上 `-p`（或 `--print`）。官方文档把它归在「Run Claude Code programmatically」之下，大家平时说的「把 Claude Code 塞进 cron、Git hook 或 CI 步骤」指的就是这个。真正难的不是这个参数，而是 `-p` 运行时没人点权限弹窗、没有工作区信任提示，而且对「从仓库里加载什么」有几个很容易被忽略的默认行为。

## `-p` 做什么，以及它会拒绝什么

```bash
claude -p "Find and fix the bug in auth.py" --allowedTools "Read,Edit,Bash"
```

成功退出码 0，失败非 0。参数写错会在运行开始前报到 stderr；但运行内部的失败（比如没认证）会当作结果打印到 **stdout**，所以只看退出码的脚本有可能把报错当成答案。也不是所有参数都能和 `-p` 一起用：`--bg` 会被拒绝，带任务描述的 `--cloud` 也会被拒绝，并在报错里点出冲突。

## CI 里最关键的是 `--bare`

不加 `--bare` 时，`claude -p` 会像交互式会话一样发现并加载 hooks、skills、自定义命令、subagents、MCP 服务器、auto memory 和 `CLAUDE.md`。官方警告说得很直白：在一个你从没信任过的目录里，`-p` 照样会执行项目 `.claude/settings.json` 里的 hooks、连接 `.mcp.json` 里的 MCP 服务器——没有工作区信任弹窗，也没有逐服务器批准提示。

`--bare` 跳过上面全部发现流程。它仍然读取设置文件及其权限规则，`--add-dir` 指定的目录只加载 `.claude/skills/`。代价同样写得明明白白：通过 `--settings` 传进去的 hooks 不生效，后台命令和后台 subagents 被关掉，Claude 收不到 system reminders。文档称 `--bare` 是脚本和 SDK 调用的推荐模式，未来会变成 `-p` 的默认；v2.1.286 起这些限制才真正严格生效。

bare 模式还不使用你的 claude.ai 登录、Console 登录，也不读 `CLAUDE_CODE_OAUTH_TOKEN`，必须给环境变量 `ANTHROPIC_API_KEY`，或者在 `--settings` 的 JSON 里配 `apiKeyHelper`。

![Claude Code 文档《Start faster with bare mode》：警告框与替代自动发现的参数表](../../../assets/images/blog/claude-code-headless-mode-2.png)

*bare 模式砍掉自动发现，上下文只能靠参数传。截图：code.claude.com/docs/en/headless，2026-12-28。*

| 要加载的东西 | 用的参数 |
| --- | --- |
| 追加系统提示 | `--append-system-prompt`、`--append-system-prompt-file` |
| 设置 | `--settings <file-or-json>` |
| MCP 服务器 | `--mcp-config <file-or-json>` |
| 自定义 agent | `--agents <file-or-json>` |
| 插件 | `--plugin-dir <path>`、`--plugin-url <url>` |

## 脚本能解析的三种输出

| `--output-format` | 形态 |
| --- | --- |
| `text`（默认） | 纯文本答案 |
| `json` | 一个对象：`result`、`session_id`、`total_cost_usd` 与分模型成本 |
| `stream-json` | 按行的事件流，需配合 `--verbose` 和 `--include-partial-messages` |

两个字段能省很多排查时间。遇到 API 错误（登录失败、限流）结束运行时 `is_error` 为 `true`，而这时 `subtype` 仍然是 `"success"`——所以要先看 `is_error` 再用 `result`。另外如果后台任务又开了一轮，`result` 只是最后一轮的文本；v2.1.353 起多了 `earlier_results`，按从旧到新列出前面几轮的回答。

要固定结构，就把 `--output-format json` 和 `--json-schema` 一起用，结构化结果落在 `structured_output`；如果这一轮没产出合法结构，这个键直接不出现，脚本要先判断存在性。费用是客户端估算，和账单可能有差异。

`stream-json` 的第一个事件通常是 `system/init`，里面有工具、MCP 服务器、插件清单，以及为空时省略的 `mcp_server_errors`、`plugin_errors` 数组——正好当 CI 门禁用。注意这类启动警告只有在终端连着时才打到 stderr，CI runner 里只能从 JSON 里看。

## 没人在键盘前的权限处理

`--allowedTools` 用的是权限规则语法，空格很重要：`Bash(git commit *)` 能匹配带参数和不带参数的 `git commit`，而 `Bash(git commit*)` 会连 `git commit-tree` 一起匹配。没列出来但本来不需要批准的工具照常运行；在 `-p` 运行里，需要批准的调用会被**拒绝**，除非有 `PermissionRequest` hook 或 `--permission-prompt-tool` 来应答。v2.1.302 起，没有任何地方指定权限模式时，`-p` 默认从 Manual 模式起跑。

定时任务建议再加 `--permission-prompts none`（v2.1.259+）：运行不再等权限宿主，所有没被规则放行的请求一律拒绝，并告诉 Claude 没人能批准。这个参数只对当次运行有效，要让后续运行也这样，在设置里写 `permissions.denyInsteadOfPrompting`。基线模式也能用：`--permission-mode auto` 交给分类器审查大部分动作，`dontAsk` 拒绝一切需要提示的调用，`acceptEdits` 自动批准文件编辑和几个文件系统命令。

## 让「绿灯」结果出错的几个坑

- **stdin 上限 10MB。** 超过会明确报错退出；更大的输入写成文件，在提示词里给路径。
- **退出前的后台等待。** 最后一轮结束后，运行会等后台命令、subagents 和 `/loop` 唤醒，默认最多 10 分钟，然后丢弃未完成的结果，退出码照样是 0。stderr 会出现 `Background tasks still running ...`；用 `CLAUDE_CODE_PRINT_BG_WAIT_CEILING_MS`（0 表示不限）或 `BASH_DEFAULT_TIMEOUT_MS` 调整。
- **信号。** SIGTERM 退出码 143，当前一轮不记账；想让这一轮收尾就先发 SIGINT。`CLAUDE_CODE_RESUME_INTERRUPTED_TURN=1` 可让下次 resume 继续被打断的那一轮。
- **沙箱与凭据。** 开着 Bash 沙箱（v2.1.341+）时，`~/.ssh`、`~/.aws` 这类凭据目录对命令隐藏，`aws` 或 SSH 签名的 `git commit` 会失败，而「跳出沙箱重试」需要有人批准，无人值守时只会被拒。

## 接中转为啥特别顺

bare 模式不认订阅登录、只认 `ANTHROPIC_API_KEY`，这条规则恰好让 headless Claude Code 天然适合走 API 网关。把三个环境变量指向中转，同一套参数照用：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com   # 不带 /v1
export ANTHROPIC_API_KEY=sk-...
export ANTHROPIC_MODEL=claude-sonnet-5-5
claude --bare -p "Summarize README.md" --allowedTools "Read" --output-format json
```

Poixe 的 `ANTHROPIC_BASE_URL` 是不带 `/v1` 的裸域名，充值按官方价 8 折、$5 起充，`GET https://api.poixe.com/v1/models` 在 2026-12-28 返回 188 个模型 ID。`-p` 模式没有交互登录，key 就是全部认证信息——所以 CI 日志里漏出 key，得当真实事故处理。

## 参考来源

- Claude Code 文档《Run Claude Code programmatically》(headless) — https://code.claude.com/docs/en/headless
- Claude Code 文档《CLI reference》 — https://code.claude.com/docs/en/cli-reference
- Claude Code 文档《Permissions》 — https://code.claude.com/docs/en/permissions
- Claude Code 文档《Permission modes》 — https://code.claude.com/docs/en/permission-modes
- Claude Code 文档《Environment variables》 — https://code.claude.com/docs/en/env-vars
- Poixe AI：https://poixe.com/pricing · 文档 https://docs.poixe.com · 模型列表 `GET https://api.poixe.com/v1/models`（2026-12-28 查询，188 个 ID）
