---
title: "Codex CLI 安装教程（Linux/Ubuntu/WSL，2026）：三种装法对比、怎么更新、不用 ChatGPT 账号怎么登 API Key"
pubDatetime: 2026-12-25T17:10:00Z
modDatetime: 2026-12-25T17:10:00Z
description: "Linux 上装 Codex CLI 的三种方式：官方 install.sh 独立安装（不用 Node）、npm install -g @openai/codex、Homebrew cask；顺便讲清怎么更新、WSL 为什么会装出两份、command not found 怎么修，以及用 API Key / 中转网关登录的 config.toml 写法。"
tags: [codex-cli, install, linux, wsl, api-key, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-install-linux-cover.png"
---

![openai/codex 的 GitHub 仓库首页，右侧显示 140k stars 和最新版本 0.180.0](../../../assets/images/blog/codex-cli-install-linux-cover.png)

*2026 年 12 月 25 日的 [openai/codex](https://github.com/openai/codex) 仓库页：140k stars，最新版本 0.180.0。*

Codex CLI 是 OpenAI 的终端编程代理，Rust 写的单个二进制，在哪个目录启动就读哪个仓库、改文件、跑命令。当前版本 **0.180.0**（2026 年 12 月 23 日发布），仓库这周刚过 **140k stars**。在 Linux 上装它其实就一行命令，但官方给了三种装法，行为不一样——这也是「codex: command not found」和「装了两份、版本对不上」的根源。

## 三种装法，选一个就行

| 装法 | 命令 | 需要 Node？ | 装到哪 | 怎么更新 |
|---|---|---|---|---|
| **官方独立安装脚本**（macOS/Linux） | `curl -fsSL https://chatgpt.com/codex/install.sh \| sh` | 不需要 | `~/.local/bin/codex` | 再跑一遍同一条命令 |
| **npm** | `npm install -g @openai/codex` | 需要 | npm 全局 bin | 再跑一遍 `npm install -g @openai/codex` |
| **Homebrew** | `brew install --cask codex` | 不需要 | Homebrew caskroom | `brew upgrade --cask codex` |

官方 [CLI 文档](https://developers.openai.com/codex/cli/) 把 curl 和 npm 放在前面，Homebrew 作为第三种。干净的 ubuntu-desktop 或者 devcontainer 里，独立脚本最省事：它直接给预编译二进制和沙箱辅助程序，不用为了装个 agent 去配 Node 环境。

想换安装目录，就在跑安装脚本前设 `CODEX_INSTALL_DIR`。其余所有东西——`config.toml`、`auth.json`、会话、日志、skills——都在 `CODEX_HOME` 下，默认 `~/.codex`，所以挪二进制不会挪掉你的配置。

```bash
curl -fsSL https://chatgpt.com/codex/install.sh | sh
codex --version   # 截至 2026-12-25 是 0.180.0
```

## 怎么更新

没有 `codex upgrade` 这种命令。官方文档在「Install」和「Update」下写的是同一条命令：把你当初用的那个装法再跑一遍。`codex --version` 看当前版本，[releases 页](https://github.com/openai/codex/releases)看更新了什么（0.180.0 加了 `codex exec` / `codex review` 的 `--effort`、`--verbosity`，以及长 MCP 任务的实时进度）。

Linux 上有个小坑：独立安装的包缓存在 `CODEX_HOME/packages/standalone`，但你能敲的 `codex` 命令被放到 `~/.local/bin`。这个目录不在 `PATH` 里，安装是成功的，但 shell 依然报 `command not found`：

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
```

如果是 npm 装的时候报 `EACCES`，别用 `sudo` 硬怼，换个 Node 版本管理器或者直接用独立脚本。

## WSL：在 Linux 里装，别装两份

Windows + WSL2 的情况下，**在 WSL 的 shell 里装**，在 Linux 目录里跑 `codex`，也别跟 PowerShell 里那个 Windows 安装包混着用。两套安装各有各的 `~/.codex`，你在 PowerShell 里登的账号或配的 key，WSL 里完全看不到——「Windows 好用，这里不行」十有八九是这个原因。要么只用 WSL 这套，要么把两边当两个独立安装对待。

![Codex CLI 终端界面：模型行、/model 切换、计划和探索过程](../../../assets/images/blog/codex-cli-install-linux-2.png)

*Codex CLI 的终端界面：模型、`/model` 切换和任务计划。图：[Poixe 文档](https://docs.poixe.com/cn/use-cases/code/codex)。*

## 用 ChatGPT 登录，还是用 API Key

直接 `codex login` 会走浏览器授权，这是默认路径，花的走你的 ChatGPT 套餐额度。凡是脚本化的场景——CI、定时任务、或者就是想按 token 付费——用 API Key 更干净。官方 [认证文档](https://learn.chatgpt.com/docs/auth) 让 key 走 stdin，避免出现在命令历史里：

```bash
printenv OPENAI_API_KEY | codex login --with-api-key
codex login status
```

两个容易踩的点：

- **key 以明文存在** `~/.codex/auth.json`（除非系统有可用的凭据存储）。这个文件就当密码对待。
- **API Key 模式不是同一个产品**：它按标准 API 价计费，不用套餐额度，一些依赖 ChatGPT 工作区或云端的功能会受限。团队可以用 `forced_login_method = "api"`（或 `"chatgpt"`）强制锁定。非交互运行则用 `CODEX_API_KEY` 给单次进程注入 key。

如果你手里是网关的 key 而不是 OpenAI 官方 key，那就不该走登录流程，直接改 `~/.codex/config.toml` 指向网关：

```toml
model_provider = "codex"
model = "gpt-5.2-codex"

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

`base_url` 带 `/v1`，`wire_api` 必须是 `responses`（Codex 不说旧的 Chat Completions 协议），`env_key` 填的是环境变量**名字**，不是 key 本身。[Poixe AI](https://poixe.com/pricing) 一把 key 覆盖 188 个模型 ID、官方价 8 折、$5 起充，OpenAI 兼容端点是 `https://api.poixe.com/v1`；完整的配置和选模型建议看[这篇 Codex CLI + Poixe 接入指南](https://poixeai.github.io/blog/posts/zh/codex-cli-poixe-ai-setup/)。

## 常见报错速查

| 现象 | 原因 | 处理 |
|---|---|---|
| curl 装完仍 `codex: command not found` | `~/.local/bin` 不在 `PATH` | 加上面那行 export |
| `npm install -g` 报 `EACCES` | npm 全局目录属 root | 用版本管理器，或改独立脚本 |
| PowerShell 能用，WSL 不能用 | 两份安装、两个 `~/.codex` | 只在 WSL 里装一次 |
| 网关连上了但请求失败 | 少了 `/v1` 或 `wire_api` 不对 | 加 `/v1`，写 `wire_api = "responses"` |
| `codex login` 被拒 | 有托管策略锁定 | 查 `forced_login_method` |

一句话总结：只装一份、只维护一条更新路径，然后先想清楚你是花套餐额度还是花 API Key——这一步决定了后面所有配置该往哪写。

## 参考来源

- OpenAI — Codex CLI 概览与安装命令（curl、npm、Homebrew）：https://developers.openai.com/codex/cli/ · https://developers.openai.com/codex/cli.md
- OpenAI — Authentication（stdin 传 key、`codex login status`、`auth.json`、`forced_login_method`）：https://learn.chatgpt.com/docs/auth
- OpenAI — 环境变量（`CODEX_HOME`、`CODEX_INSTALL_DIR`、`CODEX_API_KEY`）：https://learn.chatgpt.com/docs/config-file/environment-variables
- GitHub — openai/codex 最新 release `rust-v0.180.0`（2026-12-23 发布），仓库 140k stars：https://github.com/openai/codex/releases/tag/rust-v0.180.0（查询于 2026-12-25）
- Poixe 文档 — Codex CLI 安装与配置：https://docs.poixe.com/cn/use-cases/code/codex
- Poixe AI 定价与实时模型列表：https://poixe.com/pricing · `GET https://api.poixe.com/v1/models` → 2026-12-25 为 188 个 id
