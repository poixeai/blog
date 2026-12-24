---
title: "Claude Code 变慢怎么排查：从 2.5GB 内存警告到中转 120 秒超时，8 个解法（2026 年 12 月）"
pubDatetime: 2026-12-24T10:15:00Z
modDatetime: 2026-12-24T10:15:00Z
description: "Claude Code 变慢是官方故障、本地上下文太大，还是中转那一跳？先看状态页，再查 2.5GB 堆内存警告、auto-compact 抖动、effort 档位、WSL 搜索和 120 秒超时，每条都给对应命令。"
tags: [claude-code, troubleshooting, performance, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-slow-cover.png"
---

![Claude Status 页面：All Systems Operational 与 Claude API 各档位 30 天可用率](../../../assets/images/blog/claude-code-slow-cover.png)

*2026-12-24 抓取的 Claude Status：全部系统正常，Claude API 各档位 30 天可用率在 99.94%–99.99% 之间。来源：status.claude.com。*

「Claude Code 好慢」通常有三种完全不同的原因：Anthropic 侧出故障、本地会话被大上下文拖死、或者网络中间那一跳（常见是中转）加了延迟。三种原因各有各的解法，第一种检查只要十秒。

## 1. 先确认是不是所有人都慢

打开 [status.claude.com](https://status.claude.com)。2026 年 12 月 24 日 08:59 UTC 我拉取时，横幅写的是 **All Systems Operational**，30 天窗口（11 月 24 日至 12 月 24 日）可用率：

| 服务 | 30 天可用率 |
|---|---|
| Claude API — Haiku-class | 99.99% |
| Claude API — Sonnet-class | 99.98% |
| Claude API — Opus-class | 99.98% |
| Claude API — Fable-class | 99.94% |
| claude.ai 对话 / 登录 | 99.99% |

12 月并不平静：**12 月 7 日 07:16 UTC** 一次「多模型错误率升高」的 critical 事件，同时影响 claude.ai、Claude API、Claude Code 和 Cowork，持续约 53 分钟；**12 月 18 日** Claude Mythos 5.2 和 Fable 5.2 报错率升高，影响 19 分钟。如果你的卡顿刚好对上这两段时间，本地什么都没坏，等一会儿或者用 `/model` 换个模型即可。

## 2. 电脑变卡：先看 2.5GB 内存警告

如果慢在本地，Anthropic 官方排错页第一条就是内存。会话堆内存超过 **2.5GB** 会出现关键内存警告。官方给的步骤按顺序：

1. 用 `/compact` 压缩上下文；
2. 在大的任务之间关闭并重启 Claude Code；
3. 把大的构建目录加进 `.gitignore`；
4. 用 `claude --safe-mode` 启动，排查是不是某个插件、MCP server 或 hook 造成的，再用 `/doctor` 检查。

重启后用 `claude --continue` 可以在新进程里接回同一个会话。内存仍然高，可以用 `/heapdump`，它会在 `~/Desktop`（Linux 没有桌面目录就写在家目录）生成 `<session-id>.heapsnapshot` 和 `<session-id>-diagnostics.json`。提 issue 只附 `-diagnostics.json`：heapsnapshot 里有完整对话和凭据。

![Claude Code 官方排错文档：Performance and stability 章节](../../../assets/images/blog/claude-code-slow-2.png)

*会话又慢又吃内存时，官方建议的处理顺序。来源：code.claude.com/docs/en/troubleshooting，2026-12-24 抓取。*

## 3. auto-compact 抖动，体感就是「卡」

看到 `Autocompact is thrashing: the context refilled to the limit`，说明压缩成功了但上下文立刻又满了，通常是一个超大文件或工具输出。让 Claude 按行号区间读、用 `/compact keep only the plan and the diff` 丢掉大段输出、把活交给 subagent，或者在 `/autocompact` 显示 `auto (400k tokens)` 时执行 `/autocompact 1M`。之后用 `/context` 看 `Messages` 那一行是不是最大：如果是，就是新的对话内容又把窗口塞满了。

## 4. 比 Codex CLI 慢？先看模型和 effort 档位

v2.1.354 起，Anthropic API 上 `opus` 别名指向 Opus 5.6、`sonnet` 指向 Sonnet 5.6、`haiku` 指向 Haiku 5.5。effort 档位（`low` 到 `max`）在 Fable 5.2、Opus 5.5+、Sonnet 5.5+、Haiku 5.5 上默认是 `medium`。改一行代码和重构整个模块不需要同一档：一次性用 `/effort low`（或 `--effort low`），小活用 `sonnet` 或 `haiku`。`xhigh`、`max` 本来就是拿时间换准确率。另外，Anthropic 12 月 17 日把 Sonnet 4.6 从 Pro/Max/Ultra 模型列表里移除了，默认悄悄变成 Sonnet 5.6 的会话不是「变慢」，而是换了模型。

## 5. 搜索慢、WSL 慢、终端慢

- **搜不到或搜得慢**：安装系统 `ripgrep`，在 `settings.json` 的 `env` 里设 `USE_BUILTIN_RIPGREP=0`；`claude doctor` 的 Search 行应从 `OK (bundled)` 变成系统路径。
- **WSL**：项目放在 `/mnt/c/` 有磁盘读惩罚，挪到 `/home/` 或直接在原生 Windows 上跑。
- **VS Code / Cursor / Devin Desktop 终端渲染花屏或卡**：`/terminal-setup` 会把 `terminal.integrated.gpuAcceleration` 设为 `"off"`。
- **全屏渲染滚轮慢**：`/scroll-speed`，或者 `/tui default` 换回经典渲染。超过 200 行的表格只渲染前 200 行，这是显示上限，v2.1.208 起也不会再因此卡顿。

## 6. 走中转时变慢：120 秒那道墙

如果通过网关调用 Claude 模型，慢的常常是前面那一跳。Poixe AI 主端点挂在 Cloudflare 后面，**单请求硬超时 120 秒**；长任务改用备用端点（`api-eu-central-1-dc8.poixe.com` 或 `api-eu-central-1-dc15.poixe.com`，约 600 秒）。Claude Code 走 Anthropic Messages 协议，base URL 是 `https://api.poixe.com`，不带 `/v1`；记得开流式，不要等一次性返回一个大 body。2026-12-24 实测模型列表 **188 个 ID，其中 106 个免费**；付费模型按官方价 8.0 折计费，最低 $5 起充。

## 速查表

| 症状 | 先做什么 |
|---|---|
| 大家都慢 | 看 status.claude.com |
| 风扇响 / 内存警告 | `/compact`、重启、`claude --safe-mode` |
| 抖动报错 | 大文件拆开读，`/autocompact 1M` |
| 比预期慢 | `/model sonnet`、`/effort low` |
| 搜索或 WSL 卡 | 系统 `ripgrep`、挪出 `/mnt/c/` |
| 长请求约 2 分钟断 | 备用端点 + 流式 |

## 参考来源

- Claude 状态页与事件记录：https://status.claude.com/
- Claude Code 排错文档：https://code.claude.com/docs/en/troubleshooting
- Claude Code 模型与 effort 配置：https://code.claude.com/docs/en/model-config
- Poixe AI 文档，Base URL 与 120 秒超时：https://docs.poixe.com/en/api-reference/introduction/base-url
- Poixe AI 价格（8.0 折、$5 起充）：https://poixe.com/pricing
- Poixe AI 模型列表（2026-12-24：188 个 ID，106 个免费）：https://api.poixe.com/v1/models
