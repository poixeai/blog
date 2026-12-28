---
title: "Claude Code 沙箱怎么开：Bash 沙箱能拦什么、拦不住什么，常见报错怎么修"
pubDatetime: 2026-12-28T11:05:00Z
modDatetime: 2026-12-28T11:05:00Z
description: "Claude Code 的 Bash 沙箱默认关闭、靠操作系统隔离，官方也说它不是安全边界。它管 Bash/PowerShell/Monitor，不管 Read/Edit、hook 和 MCP；默认能写哪里、能连哪些网站、Linux 装 bubblewrap 的两条命令，以及一堆报错对应的修法。"
tags: [claude-code, security, sandbox, setup]
draft: false
ogImage: "../../../assets/images/blog/claude-code-sandbox-cover.png"
---

![Claude Code 官方文档：权限和沙箱如何配合，以及 touch 两条命令的对比表](../../../assets/images/blog/claude-code-sandbox-cover.png)

*文档里的例子：两条 `touch` 都过了权限检查，沙箱只拦下写用户主目录的那条。截图自 code.claude.com/docs/en/sandboxing，2026-12-28。*

搜「Claude Code 沙箱」的人基本都在问同样三件事：到底有没有、怎么打开、以及为什么构建报 `Read-only file system`。答案都在文档里，只是散在五个页面。这里说重点。

Bash 沙箱是操作系统层面给 Claude 跑的 shell 命令套的一层围栏：macOS 用 Seatbelt，Linux 和 WSL2 用 bubblewrap 加 socat。它**默认是关的**，而且官方写得很直白：**它不是安全边界**——凡是能决定 Claude 跑什么命令的人，都能让它申请一次「沙箱外重跑」。它防的是手滑，不是攻击者。

## 沙箱管什么、不管什么

沙箱只作用于三个工具：**Bash**、**PowerShell**（开了才有）和 **Monitor**。这些命令启动的子进程继承同样的限制，subagent 也在同一个沙箱里跑。

其他全都在沙箱外，按你当前权限直接跑：

- 内置的 Read、Edit、Write 工具——管它的是权限规则和权限模式，不是沙箱
- WebFetch、WebSearch、computer use，以及 Claude Code 自己跑的 git 命令（比如 worktree）
- 命令 hook、本地 MCP server、插件的 LSP server 和 monitor、mods、状态栏脚本、`apiKeyHelper`
- 被排除的命令、沙箱外重试、你自己在 `!` 后面敲的命令，以及沙箱启动失败时 Claude 跑的任何命令

所以文档反复强调「不是安全边界」。真要隔离，把 Claude Code 丢进容器或虚拟机。

## 默认情况下，沙箱里的命令能碰到什么

| 资源 | 默认范围 |
| --- | --- |
| 写文件 | 工作目录、`$TMPDIR` 临时目录，以及设置项里列出的少量其他目录 |
| 读文件 | 你本人能读的绝大部分文件，包括 `~/.npmrc` 和 `~/.kube/config`，只有少数凭证路径被藏起来 |
| 环境变量 | Claude Code 的整个环境，包括你 export 过的 `GITHUB_TOKEN` 之类 |
| 网络 | 只有你允许列表里的域名，而这份列表初始是空的 |

v2.1.341 起默认隐藏的凭证位置：`~/.ssh`（`known_hosts`、`allowed_signers` 和最多 100 个 `*.pub` 除外）、`~/.aws`、`~/.config/gcloud`、`~/.azure`、`~/.okta`、`~/.vault-token`、`~/.terraform.d/credentials.tfrc.json` 和 `~/.terraformrc`、`~/.gnupg`，以及 Claude Code 自己的登录 token 文件。

有四个坑要记：npm、GitHub CLI、HTTPS git、Docker、Kubernetes 的凭证是**照旧可读**的（日常命令要用）；环境变量、macOS 钥匙串、`~/.claude.json` 里的 API key 都不在隐藏范围内；Claude 的 Read 工具不受这套限制影响，想挡就自己加 `Read(~/.aws/**)` 这类 deny 规则；只要你关了文件系统隔离、在那些目录里启动 Claude Code，或在 Linux/WSL2 上设了 `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB=1`，隐藏名单就整个失效。

## 怎么打开

Linux 和 WSL2 先装 Linux 沙箱依赖的两个程序，装完重启 Claude Code：

```bash
sudo apt-get install bubblewrap socat
```

Windows 没有原生沙箱，要在 WSL2 里跑；macOS 什么都不用装。

然后输入 `/sandbox`，在 **Mode** 标签里选模式。一共三项：**Sandbox commands, with regular permissions**（默认，还是你的权限规则决定跑不跑）、**Sandbox commands, with auto-allow**、**No sandbox**。项目级的选项会写进 `.claude/settings.local.json`；想全局打开，在 `~/.claude/settings.json` 里加：

```json
{
  "sandbox": {
    "enabled": true
  }
}
```

文档给的自检办法是切到 Manual 权限模式，让 Claude 跑两条命令：`touch ~/sandbox-probe` 和 `curl --noproxy '*' https://example.com`。前者在 Linux/WSL2 应该报 `Read-only file system`、macOS 报 `Operation not permitted`，后者报 `Could not resolve host`。如果 `~/sandbox-probe` 真出现了，删掉它再去 `/sandbox` 看——缺依赖时面板只会显示一个 **Dependencies** 标签，逐个列出来要装什么。v2.1.327 以后 `/status` 里也会有一行 `Sandbox not running` 和原因。

## auto-allow 不是 auto mode

这两个名字天天被搞混。**auto-allow** 是一种*沙箱*模式：大部分沙箱内的 Bash 命令它直接放行，少弹窗。**auto mode** 是一种*权限*模式：由分类器审查动作。从 v2.1.345 起两者不再叠加——auto mode 下 auto-allow 不再自动批准命令，而更早的版本里被 auto-allow 放过的命令可以跳过分类器。

就算开了 auto-allow，下面这些照样会问你：命中 Bash deny 规则的、命中 ask 规则的（比如 `Bash(git push *)`）、在关键路径上直接 `rm` 的、前面先赋值的命令（`FOO=bar npm test`），以及 plan mode 或 auto mode 下的 shell 命令。

## 值得改的几个设置

| `~/.claude/settings.json` 里的键 | 作用 |
| --- | --- |
| `sandbox.filesystem.allowWrite` | 额外允许写的目录（Linux 上目录必须先存在，否则照样写失败） |
| `sandbox.network.allowedDomains` | 提前放行的域名，支持 `example.com` 和 `*.example.com` |
| `sandbox.network.strictAllowlist` | 不在名单里的域名直接拒，不弹窗 |
| `sandbox.credentials` | 拒绝读特定文件或环境变量，如 `{"files":[{"path":"~/.npmrc","mode":"deny"}]}` |
| `sandbox.excludedCommands` | 明确不受限的模式，如 `docker compose *` |
| `sandbox.allowUnsandboxedCommands: false` | 严格沙箱：不允许任何沙箱外重试 |
| `sandbox.failIfUnavailable` | 沙箱起不来就直接拒绝启动 |
| `sandbox.enableWeakerNestedSandbox` | 让 bubblewrap 能在非特权容器里跑起来 |

有几个安全提醒：允许写的目录别放在 `$PATH` 里，也别碰 `~/.bashrc`——命令可以往那儿写个脚本，之后在沙箱外被执行。放行域名要窄，别写 `github.com`。进了 `excludedCommands` 的命令是完整用户权限，所以 Claude 可以先改一个脚本再让它去沙箱外跑。

## 常见报错和对应修法

![Claude Code 官方文档：Find your error 报错对照表](../../../assets/images/blog/claude-code-sandbox-2.png)

*排障页把每个现象对应到一句修法。截图自 code.claude.com/docs/en/sandbox-troubleshooting，2026-12-28。*

| 现象 | 修法 |
| --- | --- |
| 写文件报 `Read-only file system`、`Device or resource busy`、`Operation not permitted` | 把目录加进 `allowWrite`，并先创建该目录 |
| `CONNECT tunnel failed, response 403` 或 `Connection blocked by network allowlist` | 在 `allowedDomains` 里放行这个域名 |
| ssh、dig、数据库客户端报 `Could not resolve host`、`Network is unreachable` | 走 UDP 的客户端不走代理，把这个程序放进沙箱外 |
| 沙箱里的 git 报 `Permission denied (publickey)` | 检查 SSH：`~/.ssh` 默认被藏，只留 `known_hosts` 和公钥 |
| `gpg: signing failed: No secret key` | 在沙箱外提交，或排除该命令 |
| `docker` 命令失败 | 把 `docker *` 加进排除列表 |
| `jest` 卡住 | watchman 与沙箱不兼容，改用 `jest --no-watchman` |
| Ubuntu 的 AppArmor 挡住 bubblewrap（`setting up uid map: Permission denied`） | 给 `/usr/bin/bwrap` 加 AppArmor profile，或 `sysctl -w kernel.apparmor_restrict_unprivileged_userns=0` |
| `Can't mount proc on /newroot/proc` | 打开较弱的嵌套沙箱设置 |
| `Sandboxing is disabled for the rest of this session` | 沙箱中途挂了，重启 Claude Code |

## 沙箱和 API 中转没有关系

上面这些都不影响模型请求。沙箱是本地客户端的行为，只管它自己调的 shell 命令；API 端点是另一项设置。把 Claude Code 指到中转，沙箱、权限规则、hook 的表现一模一样：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_API_KEY=$POIXE_API_KEY
```

Poixe AI 的 Anthropic Messages 端点是 `https://api.poixe.com`（不带 `/v1`），2026-12-28 查 `/v1/models` 有 188 个模型 ID，按官方价 0.8 折计费，$5 起充。它替不了的是本机隔离——那还是容器、虚拟机，或者在容器里加上 `sandbox.enableWeakerNestedSandbox`。

## 参考来源

- [Claude Code — Bash sandboxing overview](https://code.claude.com/docs/en/sandboxing) — 覆盖范围、权限与沙箱的先后顺序、「不是安全边界」警告（2026-12-28 核对）
- [Claude Code — Set up Bash sandboxing](https://code.claude.com/docs/en/sandbox-setup) — bubblewrap/socat、`/sandbox` 三种模式、测试命令、`allowWrite`、凭证 deny、排除命令、严格模式
- [Claude Code — Bash sandboxing reference](https://code.claude.com/docs/en/sandbox-reference) — 默认权限、隐藏凭证名单、哪些东西在沙箱外、各权限模式的表现
- [Claude Code — Troubleshoot Bash sandboxing](https://code.claude.com/docs/en/sandbox-troubleshooting) — 报错对照表、AppArmor profile、WSL2 说明
- [Claude Code — Permission modes](https://code.claude.com/docs/en/permission-modes) — auto mode 分类器及其与沙箱的交互
- [Poixe AI — Base URL](https://docs.poixe.com/cn/api-reference/introduction/base-url)、`/v1/models`（2026-12-28 实测 188 个 ID）；0.8 折与 $5 起充来自 Poixe 价格页/文档
