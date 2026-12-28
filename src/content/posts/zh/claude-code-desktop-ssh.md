---
title: "Claude Code SSH 远程会话怎么配：Claude Desktop 连远程机器，要求、步骤与 6 类连接报错"
pubDatetime: 2026-12-28T18:12:00Z
modDatetime: 2026-12-28T18:12:00Z
description: "从 Claude Desktop 用 SSH 在开发机或云主机上跑 Claude Code：远程机要求（SFTP、1GB 空间、不能 noexec）、Add SSH connection 步骤、主机指纹校验、哪些东西会同步过去、断网后任务怎么继续，以及 Connection failed、登录被拒、Windows ProxyJump、代理/证书报错的排查表。"
tags: [claude-code, claude-desktop, ssh, setup, troubleshooting]
draft: false
ogImage: "../../../assets/images/blog/claude-code-desktop-ssh-cover.png"
---

![Claude Code 文档：SSH sessions in Claude Desktop，含远程机要求表](../../../assets/images/blog/claude-code-desktop-ssh-cover.png)

*Claude Desktop 的 SSH 会话文档页，截图于 2026-12-29。最上面那张「远程机要求」表，基本决定了你后面会不会看到 Connection failed。*

Claude Desktop 的 Code 标签页可以直接在另一台机器上跑 Claude Code：App 留在笔记本，会话、工具和 git 都在开发机或云主机上，合上盖子任务还能继续。文档页叫「SSH sessions in Claude Desktop」，和 WSL 那套不同，只要能 `ssh` 登上的远程机都行。

## 远程机要满足什么

| 项目 | 要求 |
| --- | --- |
| 平台 | Linux、macOS 或 Windows，x86_64 / arm64，满足系统要求 |
| SSH 服务 | **必须开启 SFTP**，单纯给 shell 不够 |
| 家目录 | 约 **1 GB 可用空间**，所在文件系统没有挂 `noexec` |
| Shell | 账户的 shell 要能真正执行通过 SSH 发来的命令 |
| 网络 | 满足 Claude Code 的网络访问要求；Linux 上的代理和 CA 证书要单独给 SSH 会话设置（见下文代理一节） |

首次连接时 Desktop 会把 Claude Code 和一个 helper 程序装到远程机的 `~/.claude/remote/`。`ForceCommand` 包装器或命令过滤器拦掉这些命令，是最常见的「装不上」原因。

## 连接步骤

1. 打开 **Code** 标签页 → 环境选择器（tooltip 是 **Runs on** 或 **Environment**）→ **Add SSH connection**。看不到就先点提示词框下面第一个控件（文件夹菜单）→ **Environments**，或先展开 **Other machines**。
2. **SSH host** 可以填 `~/.ssh/config` 里的别名（`devbox`）、`user@hostname`，或只带端口/用户/密钥的 ssh 命令：`ssh -p 2222 -i ~/.ssh/id_ed25519 dev@build.example.com`。像 `-J` 这类选项要写进 `Host` 配置。
3. **Test connection**。可能弹三个框：`Connect to SSH host?`、首次连接的主机密钥确认、需要密码/一次性验证码的登录提示。
4. 保存连接，选远程目录，回答工作区信任，然后发任务。

### 先核对主机指纹

Desktop 和 `ssh` 都会告诉你对方是哪台机器；指纹要么问管理员，要么自己上机跑：

```bash
ssh-keygen -lf /etc/ssh/ssh_host_ed25519_key.pub
```

被提示的是 ECDSA 或 RSA 就换成 `ecdsa` / `rsa`。指纹不一致或者你没法核，就别连。

### Desktop 动过的 ssh 设置

Desktop 基本是调用本机的 `ssh` 程序（Windows 上有例外），所以 `Host` 配置、密钥、ssh-agent、证书、Kerberos、跳板机都生效。有两处不同：Desktop 会**关掉 agent、端口和 X11 转发**，并且**跳过 `RemoteCommand`**。所以靠 `RemoteCommand` 进容器的玩法不灵，端口转发得自己来：

```bash
ssh -N -L 3000:localhost:3000 devbox
```

## 什么会带过去，什么要自己装

每次会话会复制过去的：大部分用户级插件、Claude 账号里的插件和 skills，以及 `claude_desktop_config.json` 里 MCP 服务器的参数和 `MCP_` 环境变量（但命令本身得在远程机上有）。Claude 账号里的 connectors 在 Desktop 连接期间可用。

不会复制，要在远程机自己配：

- `~/.claude/skills/`
- `~/.claude/settings.json` 里的 hooks 和设置，以及 hook 脚本（路径也要改）
- `~/.claude.json` 或项目 `.mcp.json` 里的 MCP 服务器
- git 凭据：agent 转发是关的，`git push` 得在远程机单独配
- 任何在远程机上执行 `claude` 的脚本/hook，都要在远程机再登录一次 Claude Code（Desktop 只登录了 SSH 会话本身）

插件 hooks 经常根本不跑：Desktop 复制插件时可能在某一侧是 Windows 的情况下把 hooks 丢掉。提示是 `<plugin> runs without its hooks on <host>`，在远程机用同一个插件市场重装插件即可，前提是先让远程机终端里有 `claude` 命令（Desktop 装的那份不在 PATH 里）。

## 断线后任务还能跑吗

合上笔记本，任务会在远程机继续跑；远程机重启会停，机器在 SSH 断开时杀进程也会停——Linux 上取决于 systemd-logind 的 `KillUserProcesses=yes`；Windows 用微软 OpenSSH Server 9.5 时任务能活到断线之后。

更隐蔽的是远程机的登录态过期：

- **六小时以内的活**：离开前发最后一条消息，等 Claude 开始回复两分钟，让 Desktop 有机会续期。
- **更长的活**：Desktop 保持运行和连接、电脑别合盖休眠，而且本机和跳板机都用不需要密码/口令/验证码的登录方式。
- Desktop 不显示登录态还剩多久。不能中断的任务改用 cloud session。

断开前还有几条：先更新 Desktop（更新时不一定能重连正在跑的任务）、别用 worktree、SSH host 存单台机器而不是集群登录节点、任务会起 workflows 或调 connectors 时保持连接。

## 报错对照：看到什么，修什么

![Claude Code 文档：Error cards in a session 表格](../../../assets/images/blog/claude-code-desktop-ssh-2.png)

*会话内四类错误卡片及处理方式，截图于 2026-12-29。*

- **`Host did not respond` / `Connection refused` / `SSH handshake failed`**：连接根本没建起来。在终端复现：`ssh -v -i ~/.ssh/id_ed25519 -p 2222 devbox`（Windows 用 PowerShell，Desktop 不用 Git Bash/WSL 里的 ssh）。终端能连，就往下看「终端行、Desktop 不行」那段。
- **`SSH key not accepted` / `Check your username and SSH key`**：**SSH host** 里填的东西和你敲 `ssh` 时不一致；把 `user@hostname` 或 config 别名填进 SSH host，`-i` 的密钥文件填进 **SSH key (optional)**。
- **超时、跳板机失败**：Desktop 默认 ssh 超时 30 秒。在 `~/.ssh/config` 里加 `ConnectTimeout`，放在所有 `Host *` 之前：经跳板机或 `ProxyCommand` 要大于 90 秒，否则大于远程机响应时间。改完重启 Desktop。如果远程机登录时还要手机审批，无论如何最多只有 75 秒。
- **`Host key changed` / `verification failed`**：机器重装过，或者有人在中间截流量。先比指纹；清掉旧 key 用 `ssh-keygen -R "<name>" -f <file>`，文件名看 `ssh -v -S none` 的输出。
- **`Incompatible SSH server` / `Claude may stop connecting`**：老密钥交换算法、DSA 密钥或老加密方式。在 `sshd_config` 的 `KexAlgorithms` 里加 `ecdh-sha2-nistp521`，或新建 ECDSA 密钥（`ssh-keygen -t ecdsa -b 384`）并停用 DSA 那把。
- **`Remote setup failed` 带 `[CLI_UNRESPONSIVE]` 或 `[LINE_NOT_RUN]`**：登录成功了，但复制或启动 Claude Code 失败。前者等一分钟重试；后者通常是命令过滤器、包装器或会话录制器吃掉了 Desktop 的命令。

截图里那四张会话内卡片：`Session was interrupted`（发 `continue` 或 Try again）、`<host> doesn't have this conversation`（恢复 `~/.claude/projects/`）、`Lost connection to Claude Code on <host>`（点 Continue here anyway 之前先确认远程没在跑，别在远程执行 `claude --resume`）、macOS 远程机的 `Couldn't access this folder`（macOS 不让 SSH 登录访问 `~/Desktop`、`~/Documents`、`~/Downloads`，把项目挪走或在「系统设置 > 通用 > 共享 > 远程登录」打开 **Allow full disk access for remote users**）。

## 终端能连、Desktop 连不上

文档列出的情形：Windows 上的 `ProxyJump`、Kerberos 和 SSH 证书（Desktop 用了内置客户端——去 Desktop 页面重装并用 OpenSSH 9.4+）；`ProxyCommand` 依赖没导出的 shell 变量或 AWS 凭据（把变量写进 `~/.zshrc`、用程序绝对路径、或给 `aws` 加 `--profile`）；靠 `RemoteCommand` 进容器（改用 `ProxyCommand ssh host docker exec -i box /usr/sbin/sshd -i`）；端口转发（自己转）；macOS 远程机访问局域网报 `No route to host`（macOS 15.5+ 的本地网络权限）。

## 中转用户注意：API、代理与证书报错

和网络路径直接相关的两张错误卡：`The connection from <host> to the API failed` 和 `Claude Code on <host> couldn't verify the API connection's certificate`。SSH 会话不会加载 `/etc/profile`、`~/.profile`、`~/.bash_profile`、`~/.zprofile`、`~/.zshrc`，所以在那里设的代理和 CA 变量根本传不进去。改到远程机的 `~/.claude/settings.json`：

```json
{
  "env": {
    "HTTPS_PROXY": "http://proxy.example.com:8080",
    "NODE_EXTRA_CA_CERTS": "/etc/ssl/certs/example-ca.pem"
  }
}
```

中转也该写在这个文件里。要让远程机走 Poixe 而不是 Anthropic 账号，就在同一个 settings 里加 `ANTHROPIC_BASE_URL=https://api.poixe.com`（Anthropic 协议，不带 `/v1`）和 `ANTHROPIC_AUTH_TOKEN`。还失败的话，用 `ssh devbox env` 看是不是别处还设了同名变量：`~/.zshenv`、`/etc/environment`、`~/.bashrc` 里的值可能压过 `settings.json`，改完后停掉远程机上的 helper 进程，新会话才生效。另外，组织用第三方 provider 跑 Desktop 的，SSH 要按单独的第三方指南配。

日志在 **Help > Troubleshooting → Show Logs**，压缩包里的 `ssh.log` 记录连接过程；发人之前自己先看一遍，里面可能有环境里的主机名。

## 参考来源

- Claude Code 文档：SSH sessions in Claude Desktop — https://code.claude.com/docs/en/desktop-ssh
- Claude Code 文档：Troubleshoot SSH sessions in Claude Desktop — https://code.claude.com/docs/en/desktop-ssh-troubleshooting
- Claude Code 文档：Manage SSH sessions for your organization — https://code.claude.com/docs/en/desktop-ssh-admin
- Claude Code 文档：Network configuration — https://code.claude.com/docs/en/network-config
- Poixe AI：https://poixe.com/pricing · 文档 https://docs.poixe.com · `GET https://api.poixe.com/v1/models`（188 个 ID，2026-12-29 查询）
