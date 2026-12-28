---
title: "Claude Code WSL 安装与配置：把 Desktop 的 Code 会话跑在 WSL 2 里（要求、信任、哪些功能不可用）"
pubDatetime: 2026-12-28T17:10:00Z
modDatetime: 2026-12-28T17:10:00Z
description: "Claude Code Desktop 的 Code 会话可以直接跑在 WSL 2 发行版里，让 Claude、git 和你的工具都用 Linux 工具链与本机路径。需要什么、两个菜单入口怎么走、为什么文件夹信任按发行版分开、插件/终端/连接器的缺口，以及卡住时的版本门槛。"
tags: [claude-code, claude-desktop, wsl, windows, setup]
draft: false
ogImage: "../../../assets/images/blog/claude-code-desktop-wsl-cover.png"
---

![Claude Code 官方文档：Claude Code Desktop in WSL 标题与要求](../../../assets/images/blog/claude-code-desktop-wsl-cover.png)

*code.claude.com/docs/en/desktop-wsl，2026-12-29 截图：标题、两段理由、三条要求。*

代码仓库在 WSL 2 发行版里，从 Windows 去开就是走网络文件系统——慢，还会把文件监听弄坏。Claude Code Desktop 给了个直接的办法：Code 标签页可以把会话**跑在发行版里面**，而不是跑在 Windows 上，于是 Claude Code 进程、它的工具和 `git` 全都用 Linux 工具链和 Linux 本机路径。

这跟「在 WSL 终端里跑 CLI」不是一回事。这是 Desktop 应用自带的环境选择器，选了它之后有几个 Desktop 功能的行为会变。

## 要求

- Windows 10 或 11，且是 **WSL 2**。不支持 WSL 1。
- 至少装了一个发行版，比如 Ubuntu。
- 发行版里装了 `git`。

## 怎么开一个 WSL 会话

**1. 选发行版。** 在 Code 标签页新建会话，然后：

- 提示框在窗口中间时：打开 **Runs on** 菜单（提示框下面第二个控件）→ **Other machines**。
- 提示框在别的位置时：打开提示框下方（旧布局里在上方）的环境选择器，在 **WSL** 里找。
- SSH 连接和 WSL 发行版共用 **Other machines** 这个子菜单。

**2. 选文件夹。** 会话会从发行版的 home 目录开始，文件夹选择器里是 `/home/you/project` 这样的 Linux 路径。

**3. 信任文件夹。** 第一次在某个文件夹开会话会弹 workspace trust 对话框。信任是**按发行版 + 按文件夹**记的：在 Ubuntu 里信任了 `/home/you/project`，不代表在 Debian 里也信任，也不代表信任同路径的 Windows 目录。

两个小便利：每个发行版里第一次开会话会稍慢一点（Claude 要在里面做初始化）；你也可以从普通文件夹选择器里打开 `\\wsl.localhost\...` 这种路径，它会自动在那个发行版里重开。

## 哪些能用

并行会话、side chat、可视化 diff 审查、分支和 PR 状态、worktree 都能用，背后用的是发行版里的 git 和工具链。**Open in editor** 会通过 Remote - WSL 打开连到该发行版的 VS Code。side chat 在 WSL 会话里可用，代码审查结果也会以同样的 **Code review** 卡片按文件分组出现。

## 哪些有限制或缺

![Claude Code 文档：What works in a WSL session 与四条限制](../../../assets/images/blog/claude-code-desktop-wsl-2.png)

*Anthropic 给 WSL 会话列的四条缺口，2026-12-29 截图。*

| 功能 | WSL 会话里的情况 |
| --- | --- |
| 集成终端、连接器 | 可能没有；而且不能在设置里打开 |
| 插件 | WSL 会话里不可用 |
| 文件面板编辑 | Desktop v19.28495.1 起可用，但第三方 provider 下是只读 |
| 附件 | **+** 菜单里显示 **Add image** 而不是 **Add files or photos** 时只能附图，其它文件用 @ 提 |

终端或连接器缺失时，解法是版本不是设置：升级 Desktop。用第三方 provider 的话，在 Desktop **v7.37095.0** 之前，WSL 会话里 **+** 菜单的 **Connectors** 一直是灰的。

## WSL 会话里的 HTML 预览

点 Claude 回复里的 HTML 链接会在 Browser 面板里预览，但有个坑：Desktop **v4.23118.0** 之前这些预览不跑脚本，所以靠 JavaScript 画的图表是空的。升级后预览上方仍提示「脚本不运行」，先重启 Desktop；还不行就是管理员设了 `disableRemotePreviewScripts: true`（文件面板要 v7.37095.0 才支持这个开关）。

提示里写「Parts may be missing here」是另一回事：内联脚本跑了，但从网上加载图表库的图还是空。用提示里的 **Export** 按钮导出，在浏览器里打开。

## 受管理的 Windows 设备

企业统一管理的机器上，WSL 会话可能被整体关掉。如果开会话时提示设备被管理，那是管理员策略，不是本地 bug。Windows 管理员要注意一个坑：一旦加了 managed settings 文件，用户会失去 WSL 会话，直到在部署设置里明确允许 WSL 会话；之后 WSL 入口会显示灰色并标 **Disabled by your organization**。

另外，在 Windows 虚拟桌面里，Cowork 和 WSL 会话需要嵌套虚拟化（它们各自在里面跑一个虚拟机）。

## 几个容易忽略的差异

- 在 WSL 会话里把默认权限模式设成 `dontAsk`，需要 Desktop **v18.57950.0+**（第三方 provider 下是 v5.11492.0+）。
- **Continue in cloud** 不能把跑在 SSH 或 WSL 里的会话搬到云端。
- WSL 会话的 auto memory 笔记通常和外部的笔记是分开的；项目记忆 `CLAUDE.md` 是共享的。
- 跨会话消息过不了这条边界：同一台电脑上的 WSL 2 会话和原生 Windows 会话互相发不了（[设置与限制](/blog/posts/zh/claude-code-cross-session-messaging/)）。

## 如果你用的是中转 Key

这里有两件事叠在一起。Desktop 的 Code 标签页是通过 **Developer > Configure Third-Party Inference** 接网关的（六个字段和模型选择规则见[Desktop 网关配置那篇](/blog/posts/zh/claude-code-desktop-gateway/)），而「WSL 会话 + 第三方 provider」正好是文件面板变只读的场景——让 Claude 去改文件。

发行版里的 CLI 则要求环境变量在那个 shell 里存在，所以 `ANTHROPIC_BASE_URL=https://api.poixe.com`（Anthropic 协议，不带 `/v1`）和 `ANTHROPIC_AUTH_TOKEN` 要写进发行版里的 `~/.bashrc`，而不是 Windows 环境变量。Poixe 这边按官方价 8 折（`level_config` 0.8）、预付费 USD 余额扣费，2026-12-29 查询 `/v1/models` 有 188 个模型 ID。

## 参考来源

- Claude Code 文档：Claude Code Desktop in WSL — https://code.claude.com/docs/en/desktop-wsl
- Claude Code 文档：Desktop application（HTML 预览、终端、文件面板、managed settings）— https://code.claude.com/docs/en/desktop
- Claude Code 文档：Admin setup, WSL sessions in Claude Code Desktop — https://code.claude.com/docs/en/admin-setup
- Claude Code 文档：Cross-session messaging — https://code.claude.com/docs/en/cross-session-messaging
- Poixe AI：https://poixe.com/pricing · 文档 https://docs.poixe.com · `GET https://api.poixe.com/v1/models`（2026-12-29 查询 188 个 ID）· `price_v2` `level_config` 2000 → 0.8
