---
title: "Emacs 里用 Claude Code：agent-shell、claude-code-ide.el、claude-code.el 怎么选（2026）"
pubDatetime: 2026-12-28T10:13:00Z
modDatetime: 2026-12-28T10:13:00Z
description: "Emacs 跑 Claude Code 的三条路：agent-shell（ACP，同一套键位还能跑 Codex、Gemini CLI）、claude-code-ide.el（MCP 桥，对标 VS Code 插件）、claude-code.el（CLI 包装）；外加 gptel 接中转做日常聊天。"
tags: [emacs, claude-code, coding-agents, setup]
draft: false
ogImage: "../../../assets/images/blog/emacs-claude-code-agent-shell-cover.png"
---

![GitHub 上 xenodium/agent-shell 仓库页面，2.2k stars，GPL-3.0，描述为「Brings your favorite AI agents to Emacs」](../../../assets/images/blog/emacs-claude-code-agent-shell-cover.png)

*github.com/xenodium/agent-shell，2026-12-28 截图：2.2k stars、GPL-3.0，最近一次提交就在几小时前。README 写着它通过 ACP 支持 27 个 agent。*

Emacs 用户想用 Claude Code，现在有三条真路，但它们不是同一个东西的三种实现：一种说 ACP，把 Claude Code 当成众多 agent 里的一个；一种复刻了 VS Code 插件用的 IDE 协议；一种就是把终端 CLI 包进 Emacs。选哪个，取决于你更在不在意多 agent 切换、编辑器上下文，还是只想不离开 buffer。

| 包 | Stars（2026-12-28） | 思路 | 最近推送 |
| --- | --- | --- | --- |
| `xenodium/agent-shell` | 2.2k | ACP 客户端（Agent Client Protocol） | 2026-12-27 |
| `manzaltu/claude-code-ide.el` | 1.7k | MCP 桥 + 内嵌终端 | 2026-11-20 |
| `stevemolitor/claude-code.el` | 748 | 包一层 Claude Code CLI | 2026-04-30 |
| `karthink/gptel` | 3.6k | 纯聊天，不是 agent | 2026-12-22 |

四个里只有 `claude-code.el` 是 Apache-2.0，其余都是 GPL-3.0。

## agent-shell：走 ACP，所以同一个 buffer 能跑 Claude、Codex、Gemini CLI

`agent-shell` 是目前更新最勤的一个——本文发稿当天还有一条「Bumping version」的提交。它通过 `xenodium/acp.el` 说 ACP 协议，README 列了 27 个支持的 agent：Claude Agent、Codex、Gemini CLI、Grok Build、Cursor CLI、Goose、Qwen Code、Kimi Code CLI、Mistral Vibe、opencode 等。

接 Claude 需要单独装 ACP 适配器，光有 CLI 不够：

```bash
npm install -g @agentclientprotocol/claude-agent-acp
which claude-agent-acp   # 必须在 PATH 里
```

认证是另一个变量，订阅登录、API key、还是 `claude setup-token` 换来的 OAuth token 都行：

```elisp
(setq agent-shell-anthropic-authentication
      (agent-shell-anthropic-make-authentication :api-key "sk-..."))
```

接第三方中转，README 里给的就是环境变量写法，这也是整套配置里最省心的地方：`agent-shell-make-environment-variables` 收键值对，而且 agent 进程默认是**最小环境**启动的，`PATH` 不会自动继承，得显式要。

```elisp
(setq agent-shell-anthropic-claude-environment
      (agent-shell-make-environment-variables
       :inherit-env t
       :load-env "~/.env"
       "ANTHROPIC_BASE_URL" "https://api.poixe.com"
       "ANTHROPIC_MODEL" "claude-sonnet-5-6"
       "ANTHROPIC_SMALL_FAST_MODEL" "claude-haiku-5-5"))
```

base URL 写裸域名：Anthropic Messages 客户端不在域名前加 `/v1`，是客户端自己拼 `/v1/messages`。值也可以是函数，README 里就是从 `auth-source-pass` 取 key 的写法；函数返回 nil 时这个变量会被丢掉，并在 shell buffer 里打一条警告。

## claude-code-ide.el：把 VS Code 插件那份活，用 MCP 干了

`claude-code-ide.el` 是另一条路。它用 MCP 建一条双向 WebSocket 桥，让 Claude 像在 VS Code 里那样看到编辑器状态：当前文件、选中的区域、诊断信息、diff、项目信息。CLI 跑在内嵌的 `vterm`、`eat` 或 `ghostel` 终端里，同时它把 Emacs 本身变成了工具服务器——执行过 `claude-code-ide-emacs-tools-setup` 之后，任意 Elisp 函数都能作为 MCP 工具交给 Claude。

入口是 `M-x claude-code-ide-menu` 的 transient 菜单：发 prompt、继续或恢复会话、列会话、切 buffer、把选中文字插到 Claude 的 prompt 里、显示/隐藏 Claude 窗口。每个项目可以开多个实例，每个实例有自己的 MCP server，所以上下文按项目共享，具体动作只打到一个实例。

因为它包的是真 CLI，中转配置跟平时装 Claude Code 一样：把 `ANTHROPIC_BASE_URL` 和 key 放进 shell 或 CLI 自己的 settings 就行，子进程会继承。

![GitHub 上 manzaltu/claude-code-ide.el 仓库页面，1.7k stars，GPL-3.0，描述为「Claude Code IDE integration for Emacs」](../../../assets/images/blog/emacs-claude-code-agent-shell-2.png)

*github.com/manzaltu/claude-code-ide.el，2026-12-28 截图：1.7k stars、59 个 open issue、14 位贡献者。README 里写了文件操作、编辑器状态和 Emacs 命令三类 MCP 工具。*

## claude-code.el：把 CLI 的界面原样搬进 Emacs

`stevemolitor/claude-code.el`（748 stars）最接近大家脑子里「Emacs 里的 Claude Code」：transient 菜单，默认 / 自动接受修改 / plan 三种模式轮换，恢复和分叉会话，只读模式方便复制文字，点 flycheck/flymake 报错直接让 Claude 修，`yank-media` 把剪贴板图片以 `@path` 发给 Claude，任务结束有桌面通知。要求 Emacs 30.0 以上，依赖 `transient` 和 `inheritenv`，想顺带要 IDE 集成可以再装个 Monet。

问题是维护节奏：main 分支最后一次推送是 2026-04-30。它照样能用——驱动的是会自己更新的 CLI——但本月新发的 ACP、IDE 协议那一批功能，不会落到这里。

## gptel：只想聊天的话

上面这些都不能替代 `gptel`——随手问一句「这个函数干什么的」不值得开一个 agent 会话。它用 `gptel-make-openai` 注册 OpenAI 兼容后端，正好就是中转暴露出来的形态：

```elisp
(gptel-make-openai "Poixe"
  :host "api.poixe.com"
  :endpoint "/v1/chat/completions"
  :key (gptel-api-key-from-environment)
  :stream t
  :models '("claude-sonnet-5-6" "deepseek-v4-flash" "gpt-6.2-sol"))
```

模型名必须和 `GET /v1/models` 返回的 ID 完全一致——Anthropic 官方文档写点号的地方，Poixe 用连字符（`claude-sonnet-5-6`，不是 `claude-sonnet-5.6`）。2026-12-28 实测该接口返回 188 个 ID。Poixe 上列出的模型按 8 折计费（比厂商官方价低 20%），余额预充、$5 起充；主接口有 Cloudflare 的 120 秒硬超时，长时间的 agent 任务建议改用裸机直连地址（`api-eu-central-1-dc8.poixe.com`）。

## 怎么选

切来切去用多个 agent，或者想用每天都在更新的那个，选 `agent-shell`；想让 Claude 知道你的选中区域、诊断信息和项目结构，选 `claude-code-ide.el`；就喜欢 CLI 自己的界面、只是想套上 Emacs 键位，选 `claude-code.el`；`gptel` 不管选哪个都加上——它不花额外配置，而且是四个里唯一不是 agent 的那个。

## 参考来源

- xenodium/agent-shell README（ACP、27 个 agent、认证与环境变量）：https://github.com/xenodium/agent-shell
- manzaltu/claude-code-ide.el README（MCP 桥、命令列表）：https://github.com/manzaltu/claude-code-ide.el
- stevemolitor/claude-code.el README（功能、Emacs 30 要求）：https://github.com/stevemolitor/claude-code.el
- karthink/gptel README（OpenAI 兼容后端）：https://github.com/karthink/gptel
- Poixe 文档 — 接口地址：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe 模型列表与价格：https://api.poixe.com/v1/models · https://poixe.com/pricing
