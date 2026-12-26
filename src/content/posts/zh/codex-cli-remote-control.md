---
title: "Codex CLI 远程控制怎么开：/rc、配对码和 --remote 三件事（2026 年 12 月）"
pubDatetime: 2026-12-26T03:20:00Z
modDatetime: 2026-12-26T03:20:00Z
description: "Codex CLI 0.180.0 有三条远程路线：codex remote-control 让手机通过 ChatGPT App 接管，codex app-server --listen 加 codex --remote 连另一台终端，SSH 复用后台守护进程。命令、pair --json 字段、常见坑，以及换成第三方网关后哪些还能用。"
tags: [codex-cli, coding-agents, remote-control, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-remote-control-cover.png"
---

![OpenAI Codex CLI 开发者参考里的 codex remote-control 条目](../../../assets/images/blog/codex-cli-remote-control-cover.png)

*OpenAI 的 Codex CLI 开发者参考，2026 年 12 月 26 日截取：`codex remote-control` 条目，成熟度标注为 Experimental。来源：developers.openai.com。*

Codex CLI 0.180.0 的更新日期是 2026 年 12 月 23 日。有一类被搜得很多的功能反而比较低调：怎么控制一台不在你面前的机器上的会话。OpenAI 官方文档给了三条路线，命令行参考里全都标着 **Experimental（实验性）**，它们的区别在于「到底谁在和 OpenAI 通信」。

| 路线 | 命令 | 从哪里操作 |
|---|---|---|
| ChatGPT App 配对 | `codex remote-control` 再 `codex remote-control pair` | 手机或桌面端 ChatGPT App |
| 远程终端 | `codex app-server --listen ws://IP:PORT` + `codex --remote ws://host:port` | 另一台装了 Codex CLI 的机器 |
| SSH + 共享守护进程 | `ssh` 后 `codex resume`，或 `codex agents --remote` | 任意 SSH 客户端 |

## 一、手机这条路：codex remote-control

官方参考对裸命令的描述是「确保本地 app-server 守护进程正在运行，并开启远程控制支持」；命令总览里写得更直白：运行或管理本地 app-server 的远程控制，或生成一个短时效的配对码。

各条命令的行为，照文档原文：

| 命令 | 行为 |
|---|---|
| `codex remote-control` | 条件允许时通过托管的后台服务启动远程控制，否则退回前台 |
| `codex remote-control --no-daemon` | 强制前台运行。只能用在裸命令上，不能和 `start`、`stop`、`pair` 连用 |
| `codex remote-control start` / `stop` | 启动或停止本地 app-server 守护进程，并打开远程控制 |
| `codex remote-control pair` | 守护进程起来后，生成并打印一个短时效的手动配对码 |
| `codex remote-control pair --json` | 机器可读：`pairingCode`、`manualPairingCode`、`environmentId`、`expiresAt` |
| TUI 里的 `/rc` 或 `/remote` | 打开 Remote control 菜单：开关远程控制，「Add device」会显示配对码 |

`/rc` 这个斜杠命令是 2026 年 12 月 9 日进的 Codex 更新日志（PR #62121），所以只有较新的版本才有。如果要写进脚本，给任意 `remote-control` 命令加 `--json`。

配对本身要在宿主机上的 ChatGPT 桌面端完成。按 OpenAI 远程连接文档的步骤：打开 **Settings → Connections → Control this Mac or PC**，点 **Set up** 或 **Add**，批准远程访问，然后拿手机扫二维码。手机会跳转 ChatGPT，确认是**同一个 ChatGPT 账号和工作区**，需要的话再走 MFA、SSO 或 passkey。完成后宿主机就会出现在 iOS 版 ChatGPT 的 **Codex** 里（旧版标签叫 **Remote**）。

那页文档里有两点很容易被漏掉：

- 在 **2026 年 6 月 8 日**之后用过一次的连接会保持配对；如果某条连接自那以后没用过，要把两端 App 都升级后重新配对。
- 文档里专门有一个标题叫 **「Remote Control is off after you sign back in」** 的锚点——重新登录之后远程控制可能又变成了关闭状态，别一上来就怀疑网络问题，先去 Connections 面板看一眼。

## 二、远程终端这条路：app-server 加 --remote

这条路和 ChatGPT 账号完全无关。先起一个 WebSocket 监听：`codex app-server --listen ws://127.0.0.1:4500`，然后在任意机器上 `codex --remote ws://host:port`（或 `wss://`）连上 TUI。本地 Unix socket 也支持：`--remote unix://` 用默认 socket，`--remote unix://PATH` 指定路径。

两个值得记的开关：

- `--remote-auth-token-env`：服务端要求 WebSocket 走 bearer token 时用。监听地址不止本机可达，就该配它。
- `codex agents --remote`：连上共享服务器里的命令中心，可以浏览聊天、在多个 agent 之间切换；`--cd` 用来指定新远程任务的工作目录。

注意它和全局 `--no-daemon` 的冲突：文档明确写着 `--no-daemon` **不能和 `--remote` 或 `codex agents` 一起用**，而且 `codex agents` 根本不支持 `--no-daemon`。

## 三、SSH：最不实验性的兜底

如果只是想看看跑了很久的任务，SSH 加共享后台服务是最稳的：先 `codex remote-control start` 把守护进程留着，再 ssh 上去用 `codex resume`（参考里标为稳定）按会话 ID 接回上一次对话。tmux 也照样能用，而且完全不依赖这些新命令。

## 换成第三方网关之后会怎样

远程控制是 CLI 守护进程的能力，跟模型提供方无关，所以它不会管你的 `base_url` 指向谁。按平时的方式把 Codex CLI 指到 Poixe AI，`~/.codex/config.toml` 照样是：

```toml
model_provider = "codex"
model = "gpt-5.2-codex"
model_reasoning_effort = "high"

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

用这份配置时，`--remote` 这条路线只把你的提示词和模型调用发给配置里的提供方，会话状态留在你自己的机器上。ChatGPT App 配对那条路不一样：OpenAI 的文档是围绕「同一个 ChatGPT 账号、工作区和 MFA」写的，如果宿主机和手机上都只有一个 API key（比如只买了 Poixe 的 key、没登录 ChatGPT），这套流程里没有对应的入口。这类情况就用 `--remote` 或 SSH。计费也不受远程与否影响：Poixe 对多数模型按官方标价 × 0.8 计费（2026 年 12 月 26 日 `/v1/models` 列出 188 个模型 ID），远程会话消耗的还是 token。

## 安全提醒

被配对的设备可以在宿主机上发提示词、批准命令，要当成一个已登录的终端来看。两条习惯就能覆盖大部分风险：不用时执行 `codex remote-control stop`；不要把 `codex app-server --listen` 暴露到公网，绑定 `127.0.0.1`，再通过 SSH 或 Tailscale 这类私有网络进，必须外露就加 `--remote-auth-token-env`。

## 参考来源

- [Codex CLI 参考（开发者命令、`codex remote-control`、`--remote`）](https://developers.openai.com/codex/cli/reference)
- [Codex 远程连接（ChatGPT App 配对、Settings → Connections）](https://developers.openai.com/codex/remote-connections)
- [ChatGPT & Codex 更新日志（2026 年 12 月，`/rc` 见 PR #62121）](https://developers.openai.com/codex/changelog)
- [Poixe AI 文档（Codex CLI 配置）](https://docs.poixe.com/)
- [Poixe AI 模型与价格](https://poixe.com/pricing)
