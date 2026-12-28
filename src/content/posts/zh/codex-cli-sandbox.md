---
title: "Codex CLI 沙箱怎么配：sandbox_mode、approval_policy 与 Ubuntu 上的 bubblewrap 报错"
pubDatetime: 2026-12-28T11:09:00Z
modDatetime: 2026-12-28T11:09:00Z
description: "Codex CLI 默认就开沙箱：read-only / workspace-write / danger-full-access 三档，macOS 用 Seatbelt、Linux 用 bwrap+seccomp、Windows 用 MXC。config.toml 写法、CLI 参数、受保护路径、Ubuntu 24.04 的 AppArmor 修法，以及实测 0.180.0 的 codex sandbox 命令。"
tags: [codex, security, sandbox, setup]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-sandbox-cover.png"
---

![Codex 文档：Configure defaults 一节列出 read-only、workspace-write、danger-full-access 三种沙箱模式](../../../assets/images/blog/codex-cli-sandbox-cover.png)

*Codex 的沙箱模式与审批策略，截图自 learn.chatgpt.com/docs/sandboxing，2026-12-28。*

Claude Code 的沙箱要手动开，Codex CLI 的是默认开。启动时它会判断当前目录是不是 git 仓库：是就推荐 **Auto**（`workspace-write` + `on-request` 审批），不是就推荐 `read-only`。整套设计就是这个意思——agent 在边界里自己干活不用问，真要越界时才走审批。

下面说清楚这层边界到底拦了什么、怎么配，以及 Linux 用户最容易撞上的那个报错。

## 三档沙箱，两种审批策略

| 模式 | 不问你就能干什么 |
| --- | --- |
| `read-only` | 只能看文件；改文件、跑命令都要审批 |
| `workspace-write` | 读、在工作区内改、跑日常本地命令——最省心的默认档 |
| `danger-full-access` | 文件系统和网络限制全没 |

审批策略只有两个常用值：`on-request` 表示需要越界时才问，`never` 表示不问但沙箱照样生效。`untrusted` 已经不是可选值了，旧配置得按文档的迁移说明改。所谓「完全放开」就是 `sandbox_mode = "danger-full-access"` 配 `approval_policy = "never"`；风险低得多的组合是 `workspace-write` + `on-request`。

还有 `approvals_reviewer`，可选 `user` 或 `auto_review`，后者把符合条件的审批请求交给一个审查 agent。它重点看数据外传、探测凭证、持续削弱安全策略、破坏性操作；关键风险直接拒，审查跑不完或解析不了结果时，这个动作就不会执行。另外在 GPT-6 Astra 上 Codex 还有异步安全监控，会把任务暂停——CLI 里没有 findings 和恢复入口，任务直接结束。

## 沙箱管的是子进程，可写目录里也有只读路径

边界作用在它启动的命令上，而不只是内置的文件操作。`git`、包管理器、测试框架这些子进程继承同一套限制。

workspace 是当前目录加上 `/tmp` 这类临时目录，`/status` 会列出实际范围。就算在可写根目录里，下面这些路径依然递归只读：

- `<writable_root>/.git`——`.git` 是 `gitdir:` 指针文件时，解析出来的 git 目录同样受保护
- `<writable_root>/.agents`
- `<writable_root>/.codex`
- `<writable_root>/.aws`

这四条防的正是「agent 改了自己的指令或凭证」这类翻车。副作用是：如果你的规则要往 `.git` 里写，沙箱里的 `git commit` 会失败——别急着怪 git。

## 各系统底层用什么

| 平台 | 实现 |
| --- | --- |
| macOS | Seatbelt，用 `sandbox-exec -p` 加载与 `--sandbox` 档位对应的 profile |
| Linux | `bwrap` 加 `seccomp` |
| Windows | MXC（推荐），`elevated` / `unelevated` 为旧版回退 |
| WSL2 | 走 Linux 实现；WSL1 从 Codex 0.115 换成 `bwrap` 之后就不再支持 |
| Windows 上的 IDE 插件 | 设 `"chatgpt.runCodexInWindowsSubsystemForLinux": true`，让 agent 待在 WSL2 里 |

Windows 的 MXC 需要 Windows 11 24H2（build 26100.9278）或 25H2（26200.9278）以上。可以在 `config.toml` 里用 `[features] prefer_mxc = true` 主动开启，并在 `windows.sandbox` 里留一个允许的旧模式做回退；管理员可用 `requirements.toml` 的 `[windows] allow_mxc = false` 整体禁掉。

## Linux / WSL2：先装 bubblewrap

```bash
sudo apt install bubblewrap     # Ubuntu / Debian
sudo dnf install bubblewrap     # Fedora
```

Codex 用 `PATH` 里第一个 `bwrap`；一个都找不到时会退到自带 helper，而那个 helper 依赖非特权 user namespace。装发行版包最稳，缺了或建不出 namespace，Codex 启动时会打警告。

真正容易出事的是 Ubuntu 24.04：`bubblewrap` 装了也可能继续警告创建不了 user namespace，因为 AppArmor 在这上面有限制。加载发行版自带的 profile：

```bash
sudo apt update
sudo apt install apparmor-profiles apparmor-utils
sudo install -m 0644 /usr/share/apparmor/extra-profiles/bwrap-userns-restrict /etc/apparmor.d/bwrap-userns-restrict
sudo apparmor_parser -r /etc/apparmor.d/bwrap-userns-restrict
```

Ubuntu 25.04 的 `apparmor` 包里已经带 `/etc/apparmor.d/bwrap-userns-restrict`，装上就能用。profile 也不管用时，文档写的最后手段是 `sudo sysctl -w kernel.apparmor_restrict_unprivileged_userns=0`——代价是重启前对所有程序都放松这条限制。

## 网络默认是关的

`workspace-write` 下网络默认关闭，要自己打开：

```toml
[sandbox_workspace_write]
network_access = true
```

但这等于给所有命令都开了网。想把流量限制在某个域名策略里，得再启用 `network_proxy` feature——只写域名规则不会自动开代理。想让某些命令整体跑在沙箱外，用规则（按命令前缀 `allow` / `prompt` / `forbid`）比放宽 `writable_roots` 更合适。

## config.toml、命令行参数和 profile

![Codex 文档：Common sandbox and approval combinations 参数组合表和 config.toml 示例](../../../assets/images/blog/codex-cli-sandbox-2.png)

*文档里的预设表：Auto、只读、CI 只读、auto-review，以及 `--yolo` 那一行。截图自 learn.chatgpt.com/docs/agent-approvals-security，2026-12-28。*

```toml
# ~/.codex/config.toml
approval_policy = "on-request"
sandbox_mode    = "read-only"
allow_login_shell = false        # 可选加固：shell 类工具不给登录 shell

# 可选：细粒度审批策略
# approval_policy = { granular = {
#   sandbox_approval = true,
#   rules = true,
#   mcp_elicitations = true,
#   request_permissions = false,
#   skill_approval = false
# } }
```

同样的东西在命令行里：

```bash
codex                                          # 接受它探测出来的默认值
codex --sandbox workspace-write --ask-for-approval on-request
codex -a never --sandbox read-only             # 只读且不弹窗（CI）
codex exec --sandbox workspace-write           # 非交互执行
```

`--dangerously-bypass-approvals-and-sandbox`（别名 `--yolo`）把两层都拆掉——也是为什么值得常备一个 `read-only` profile。预设可以写成 `~/.codex/<name>.config.toml`，用 `codex --profile <name>` 选。交互会话里输入 `/permissions` 能打开权限选择器；对应的命令行写法是 `--sandbox workspace-write --ask-for-approval on-request -c approvals_reviewer=auto_review`。

## 不启动 agent，单独测沙箱

文档写的命令是 `codex sandbox <平台>`（`macos` / `linux` / `windows`，带 `--log-denials`、`--permissions-profile`），还能通过 `codex debug` 调用，也有 seatbelt、landlock 之类的别名。**但实测 Codex CLI 0.180.0 的语法已经变了**：`codex sandbox linux pwd` 会直接 panic，报 `Failed to execvp linux: No such file or directory`。这个版本里命令直接跟程序——`codex sandbox [OPTIONS] [COMMAND]...`，而 `codex debug` 只剩 `models`、`app-server`、`prompt-input` 三个子命令。

在 Ubuntu 26.04 上用 0.180.0 实测（2026-12-28），沙箱行为本身和文档一致：

| 命令 | 输出 |
| --- | --- |
| `codex sandbox pwd` | 打印当前工作目录 |
| `codex sandbox touch ~/codex-sandbox-probe` | `Read-only file system`，文件没建成（`/usr/bin/bwrap` 是发行版的） |
| `codex sandbox ls /root` | `ls: cannot open directory '/root': Permission denied` |
| `codex sandbox curl https://example.com` | `Could not resolve host: example.com`（网络默认关闭） |

提 bug 之前可以先这样自检：工作区外的写入、别人的目录、网络都确实被拒，进程根本没起来。

## 换成容器，剧本就不一样了

在 Docker 里跑 Codex，`bwrap` 可能直接失败，因为容器挡住了它需要的 namespace、setuid `bwrap` 或 `seccomp` 调用。文档的建议是别硬扛：让容器当隔离边界，在里面跑 `codex --sandbox danger-full-access`。Dev Containers 同理，但要注意文档的警告——恶意项目可以拿走容器里的一切，包括 Codex 凭证，所以只对信得过的仓库这么用。

## 接中转不影响沙箱

沙箱是本地执行的，管的是跑 CLI 的这台机器；模型请求发去哪是另一项设置。把 Codex 指到中转，`sandbox_mode`、`approval_policy`、受保护路径一个字都不用改：

```toml
# ~/.codex/config.toml
model = "gpt-6.2-sol"
model_provider = "poixe"

[model_providers.poixe]
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

Poixe AI 的 OpenAI Responses 协议入口是 `https://api.poixe.com/v1`（要带 `/v1`），2026-12-28 查 `/v1/models` 有 188 个模型 ID，按官方价 0.8 折计费，$5 起充。沙箱照样能拦住一条乱来的 `rm -rf ~`；只是 token 在哪儿扣费，它管不着。

## 参考来源

- [Codex — Sandbox](https://learn.chatgpt.com/docs/sandboxing) — 三种模式、审批策略、`approvals_reviewer`、bubblewrap 与 Ubuntu AppArmor 步骤（2026-12-28 核对）
- [Codex — Agent approvals & security](https://learn.chatgpt.com/docs/agent-approvals-security) — 可写根目录里的保护路径、`network_access`、参数对照表、`codex sandbox` 命令、各系统实现、Dev Containers
- [Codex — Windows sandbox](https://learn.chatgpt.com/docs/windows/windows-sandbox) — MXC、`elevated` / `unelevated`、`prefer_mxc`、build 号
- [Codex — Auto-review](https://learn.chatgpt.com/docs/sandboxing/auto-review) — 审查策略与失败处理
- [Codex — Configuration reference](https://learn.chatgpt.com/docs/config-file/config-reference) — `sandbox_mode`、`approval_policy`、`allowed_sandbox_modes`、`sandbox_workspace_write.*`
- [Poixe AI — Codex CLI 配置](https://docs.poixe.com/cn/use-cases/code/codex-cli)、`/v1/models`（2026-12-28 实测 188 个 ID）；0.8 折与 $5 起充来自 Poixe 价格页/文档
