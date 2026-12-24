---
title: "Claude Code 安装教程（2026 年 12 月）：三条命令、Linux 桌面版、包管理器与卸载"
pubDatetime: 2026-12-24T17:10:00Z
modDatetime: 2026-12-24T17:10:00Z
description: "2026 年 12 月的 Claude Code 安装全流程：macOS/Linux/Windows 的原生 curl、irm 命令，Homebrew、WinGet、apt/dnf/apk、npm 四种渠道，Claude Desktop 里的 Code 标签页（Linux beta），以及自动更新开关和彻底卸载的每一步。"
tags: [claude-code, install, linux, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-install-cover.png"
---

![Claude Code 文档：Install Claude Code 章节与原生安装命令](../../../assets/images/blog/claude-code-install-cover.png)

*截图：code.claude.com/docs/en/setup，2026-12-25 抓取。官方推荐原生安装，npm 还能用但不再是默认。*

Claude Code 现在有四条安装路线，装错一条就会出现满屏「command not found」。这篇把官方安装页压成一篇：三条原生命令、四种包管理器、桌面版（就是 Claude Desktop 里的 Code 标签页，Linux 也出了 beta）、各渠道的更新行为，以及卸载要删哪几个路径。内容核对自 2026-12-25 的官方文档。

## 装之前先看要求

| 项目 | 要求 |
|---|---|
| 系统 | macOS 13.0+、Windows 10 1809+ / Server 2019+、Ubuntu 20.04+、Debian 10+、Alpine 3.19+ |
| 硬件 | 4 GB 以上内存，x64 或 ARM64 |
| Shell | Bash、Zsh、PowerShell 或 CMD |
| 地区 | Anthropic 支持的国家/地区 |
| 其他 | ripgrep（自带，搜不到文件再排查）、git 2.31+ 可选 |

## 三条原生安装命令

原生安装是官方推荐方式，也是唯一默认自动更新的方式。

```bash
# macOS、Linux、WSL
curl -fsSL https://claude.ai/install.sh | bash

# Windows PowerShell（提示符带 PS C:\）
irm https://claude.ai/install.ps1 | iex

# Windows CMD（提示符是 C:\）
curl -fsSL https://claude.ai/install.cmd -o install.cmd && install.cmd && del install.cmd
```

下载过程没有任何进度条，别以为卡死了。装完新开一个终端跑 `claude --version`，正常会打印类似 `2.1.211 (Claude Code)` 的版本号（2026-12-25 查 npm 仓库时最新版已经是 2.1.358）。如果提示找不到命令，基本就是安装目录还没进 PATH。还有两条报错其实只是用错了 Shell：`The token '&&' is not a valid statement separator` 说明你在 PowerShell 里；`'irm' is not recognized` 说明你在 CMD 里。

Alpine 这类 musl 发行版要先 `apk add bash curl`，它俩默认都不带，直接跑安装命令只会得到 `not found`。

## 其他安装渠道

| 渠道 | 命令 | 自动更新 |
|---|---|---|
| Homebrew（stable，慢一周） | `brew install --cask claude-code` | 否，手动 `brew upgrade claude-code` |
| Homebrew（latest） | `brew install --cask claude-code@latest` | 否，手动 `brew upgrade claude-code@latest` |
| WinGet | `winget install Anthropic.ClaudeCode` | 否，手动 `winget upgrade Anthropic.ClaudeCode` |
| apt / dnf / apk | 官方签名源，分 stable / latest 两条通道 | 否，跟系统升级走 |
| npm（Node 18+） | `npm install -g @anthropic-ai/claude-code@latest` | 是（装的是同一个原生二进制） |

npm 有两个坑：别用 `sudo npm install -g`，Claude Code 自己更新时不带 sudo，用 sudo 装的以后更新不了；另外 `npm --version` 如果是 12 开头，按文档的 npm 12 修复方法处理。升级 npm 版要重新执行 `npm install -g @anthropic-ai/claude-code@latest`，`npm update -g` 可能升不到最新。

## 桌面版就是 Claude Desktop 的 Code 标签页

不想碰终端的话，Claude Code 现在装在 Claude Desktop 里，入口是 **Code** 标签页：macOS（通用包，Intel 和 Apple Silicon 都行）、Windows（x64，Windows 11 上另有 ARM64 版）、Linux（beta，Ubuntu/Debian 用 apt 或 .deb）。界面里能开多个并行 session、看 diff 审改、用浏览器面板预览跑起来的应用，还有 iOS 模拟器面板。

![Claude Code 桌面版文档：macOS、Windows 与 Linux beta 三个下载卡片](../../../assets/images/blog/claude-code-install-2.png)

*截图：code.claude.com/docs/en/desktop，2026-12-25 抓取。Linux 还标着 beta，只能走 apt/.deb。*

原生 Windows 有个实打实的限制：不支持沙箱。想要沙箱隔离的命令执行，就装 WSL 2。

## 验证与登录

```bash
claude --version   # 打印版本号
claude doctor      # 只读诊断：安装健康度、配置校验、更新状态
```

登录需要 Pro、Max、Ultra、Team 或 Enterprise 订阅，或者 Claude Console 账号，或者 Bedrock、Google Cloud、Microsoft Foundry 这些云厂商。免费的 claude.ai 账号不含 Claude Code。如果环境里有 `ANTHROPIC_API_KEY`，启动时确认一下就会跳过登录。

用中转或网关时，直接设 base URL 加凭证：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com     # Anthropic Messages，地址不带 /v1
export ANTHROPIC_AUTH_TOKEN=sk-poixe-...
claude
```

Poixe AI 这个入口下挂着 188 个模型，按标价 0.8 折结算，$5 起充，官方免费页口径约 106 个免费模型。注意网关凭证生效期间，claude.ai 订阅额度是不参与计费的，流量按 token 算在凭证所有者头上。相关细节可以看 [Claude Code API 账单](https://poixeai.github.io/blog/posts/zh/claude-code-api-billing/) 和 [settings.json 优先级](https://poixeai.github.io/blog/posts/zh/claude-code-settings-json/)。

## 更新：三个开关，不是一个

- `autoUpdatesChannel`：`"latest"`（默认）或 `"stable"`（大约晚一周，跳过有严重回归的版本）。在 `/config` 或 `~/.claude/settings.json` 里设。
- `minimumVersion`：切到 stable 时防止被降级，任何更新都不会装到它之下。
- `DISABLE_AUTOUPDATER=1` 写在 `env` 块里，只停后台检查，`claude update` 照样能手动更新；`DISABLE_UPDATES` 才封掉全部路径，包括手动更新。
- macOS/Linux 的原生安装把 `~/.local/bin/claude` 管成指向 `~/.local/share/claude/versions/` 的软链接。你要是换成自己写的 launcher，Claude Code 就不再清理旧版本，所有版本都会留在磁盘上。

想立刻更新就跑 `claude update`；`claude doctor` 能看上一次更新的结果。文档还专门提醒共享网络存储的场景：另一台机器就地升级会让正在跑的会话报 `Bus error`，要么每个版本单独目录，要么直接 `DISABLE_UPDATES`。

## 卸载要删干净

```bash
rm -f ~/.local/bin/claude && rm -rf ~/.local/share/claude   # 原生安装，macOS/Linux/WSL
brew uninstall --cask claude-code                            # Homebrew
winget uninstall Anthropic.ClaudeCode                        # WinGet
sudo apt remove claude-code && sudo rm /etc/apt/sources.list.d/claude-code.list /etc/apt/keyrings/claude-code.asc
npm uninstall -g @anthropic-ai/claude-code                   # npm
```

删 `~/.claude/` 会把设置、允许的工具、MCP 配置和会话历史一起清掉；只要 VS Code 插件、JetBrains 插件或桌面版还装着，下次启动又会把它建回来。

## 参考来源

- Claude Code 文档，Advanced setup（安装、验证、更新、卸载）：https://code.claude.com/docs/en/setup.md（2026-12-25 访问）
- Claude Code 文档，Quickstart：https://code.claude.com/docs/en/quickstart.md（2026-12-25 访问）
- Claude Code 文档，Desktop application：https://code.claude.com/docs/en/desktop.md（2026-12-25 访问）
- Claude Code 文档，Other LLM gateways：https://code.claude.com/docs/en/llm-gateway.md（2026-12-25 访问）
- npm registry，`@anthropic-ai/claude-code` 最新版 2.1.358（2026-12-25 查询）
- Poixe AI `GET https://api.poixe.com/v1/models` → 188 个 ID；8 折说明：https://docs.poixe.com/cn/docs/models-pricing/pricing.md（2026-12-25 访问）
