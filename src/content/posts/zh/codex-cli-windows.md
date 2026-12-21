---
title: "Codex CLI Windows 安装教程（2026）：原生 PowerShell 安装、MXC 沙箱、WSL 2 和中转配置"
pubDatetime: 2026-12-21T22:15:00Z
modDatetime: 2026-12-21T22:15:00Z
description: "Codex CLI 现在可以直接在 Windows PowerShell 里跑，不再强制 WSL。三种安装方式、mxc/elevated/unelevated 沙箱怎么选、什么情况还是 WSL 2 更好，以及指向中转的 config.toml 和 /v1 写法。"
tags: [codex-cli, windows, api-gateway, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cli-windows-cover.png"
---

![Codex on Windows：OpenAI 文档里的 Windows sandbox 页面](../../../assets/images/blog/codex-cli-windows-cover.png)

*OpenAI 文档的「Windows sandbox」页面，2026-12-22 截取。Codex 现在可以直接在 PowerShell 里用原生 Windows 沙箱跑，不必先装 WSL 或虚拟机。来源：learn.chatgpt.com/docs/windows/windows-sandbox*

以前在 Windows 上用 Codex CLI，第一步永远是「先装 WSL 2」。2026 年 12 月的文档已经改了：Codex 可以直接在 PowerShell 里原生运行，带一套自己的 Windows 沙箱；WSL 退成了「需要 Linux 工具链时再选」的备选项。文档站也搬了家——`developers.openai.com/codex/...` 现在 308 跳转到 `learn.chatgpt.com/docs/...`，旧书签会落到新页面。

下面按 12 月现行文档捋一遍：怎么装、沙箱三种模式怎么分、什么情况还是 WSL 2 更省事，以及最容易写错的 `/v1` 中转配置。

## Windows 上装 Codex CLI 的三种方式

| 方式 | 命令 | 依赖 |
|---|---|---|
| 独立安装脚本（PowerShell） | `powershell -ExecutionPolicy ByPass -c "irm https://chatgpt.com/codex/install.ps1 \| iex"` | 不需要额外装东西 |
| npm | `npm install -g @openai/codex` | PATH 里有 Node.js |
| WSL 2 | `wsl --install`，进 WSL 后执行 `curl -fsSL https://chatgpt.com/codex/install.sh \| sh` | WSL 2 + 一个 Linux 发行版 |

PowerShell 那条建议开个新的 PowerShell 窗口跑，更新也是同一条命令。目前最新稳定版是 **0.179.0**（tag `rust-v0.179.0`，2026-12-17T22:51:58Z 发布），这个版本正好修了 Windows 代理 DNS 解析和 WSL 剪贴板贴图。

WSL 1 已经不支持了：从 Codex **0.115** 开始 Linux 沙箱换成 `bubblewrap`，必须是 WSL 2。如果你的仓库还放在 `/mnt/c/...`，官方 WSL 文档建议挪到 `~/code/...`——跨 Windows 挂载点读写更慢，符号链接和权限也容易出怪问题。

## Windows 沙箱：mxc、elevated、unelevated

Codex 不再把命令塞进 WSL 里跑，而是在 Windows 本地限制文件系统和网络权限。沙箱有三种实现，日志和报错里会直接出现它们的名字：

![官方文档列出的三种 Codex Windows 沙箱实现](../../../assets/images/blog/codex-cli-windows-2.png)

*三种 Windows 沙箱实现，截自 learn.chatgpt.com/docs/windows/windows-sandbox（2026-12-22）。*

- **`mxc`**：推荐项。用微软的 Execution Containers 做原生进程隔离，不需要管理员批准的初始化、不加额外的 Windows 账号、不改本地防火墙规则。微软在 Windows 11 24H2（build 26100.9278）和 25H2（build 26200.9278）里开始推送 MXC，所以先看下自己的系统版本。
- **`elevated`**：MXC 用不了时的首选旧方案。需要一次性管理员授权（建本地用户、防火墙规则、策略调整），但沙箱里执行的命令仍然是普通权限。
- **`unelevated`**：最后的兜底。受限令牌 + ACL 边界，网络隔离比 `elevated` 弱，也不支持 deny-read 路径。

桌面 App 在支持的设备上会自动优先 MXC。单独用 CLI 的话，可以在 `%USERPROFILE%\.codex\config.toml` 里强制打开：

```toml
[features]
prefer_mxc = true
```

如果是企业环境、暂时只能用旧方案：

```toml
[windows]
sandbox = "elevated"   # 或者 "unelevated"
```

Codex 0.162.0 以后可以不改配置，单测一条命令能不能跑 MXC：

```powershell
codex -c windows.sandbox=mxc sandbox --include-managed-config --permission-profile :workspace -- cmd.exe /d /c echo MXC_OK
```

看到 `MXC_OK` 且退出码是 `0` 就说明没问题。

## 原生沙箱还是 WSL 2？

| 情况 | 选哪个 |
|---|---|
| Windows 11，仓库在 `C:\`/`D:\`，平时用 PowerShell | 原生 + `mxc` |
| 需要 Linux 工具链、仓库里要跑 Docker 类任务、或本来就在 WSL 2 里开发 | WSL 2 |
| Windows 10、公司策略管得紧、legacy 初始化被挡 | 先 `elevated`，不行再 `unelevated` |
| 仓库在 Windows 盘上但你在 WSL 里跑 | 先把仓库挪到 `~/code` |

官方兼容表说得很直接：Windows 11 是「推荐」，完全更新的 Windows 10 是「尽力支持」（1809 及以上，因为 Codex 依赖 ConPTY 这类现代控制台特性），更老的 Windows 10 构建「不建议」。

## 在 Windows 上把 Codex CLI 接到中转

除了路径，这部分和别的系统完全一样。配置写在 `%USERPROFILE%\.codex\config.toml`（比如 `C:\Users\你\.codex\config.toml`）：

```toml
model_provider = "codex"
model = "gpt-5.2-codex"
model_reasoning_effort = "high"
disable_response_storage = true

[model_providers.codex]
name = "codex"
base_url = "https://api.poixe.com/v1"
wire_api = "responses"
env_key = "K_CODEX"
```

Key 用 PowerShell 环境变量，别写进文件：

```powershell
$env:K_CODEX = "你的key"     # 当前窗口生效
setx K_CODEX "你的key"       # 写入用户环境变量，新窗口生效
```

第一次跑不起来，多半是这三个地方：中转的 base URL **要带 `/v1`**（Claude Code 的 `ANTHROPIC_BASE_URL` 反而是不带 `/v1` 的，两个别搞混）；`wire_api = "responses"` 必须写；`env_key` 填的是环境变量名，不是 key 本身。同一个令牌在 Poixe 还能用 Codex 免费额度桶——`gpt-5.4` 和 `gpt-5.4-mini`，20 次/分钟、1,000 次/天、20 万 token/分钟、1,000 万 token/天，免费账号和充值账号同额（2026-12-22 实测）。付费模型按官方价 8.0 折计费，$5 起充，目前上架 186 个模型。

## Windows 上真正会遇到的报错

- **沙箱命令报 `1385`**：Windows 不允许沙箱用户用需要的登录类型启动进程。通常是用户建出来了但策略拦着。找 IT 确认登录权限，急着干活可以临时切 `unelevated`。
- **「legacy sandbox setup failed」**：常见原因是拒绝了 UAC 弹窗，或者机器不允许建本地用户、改防火墙、给沙箱用户登录权限。再跑一次并同意 UAC；公司电脑就只能找 IT。
- **「Codex switched me to the unelevated sandbox」**：`elevated` 初始化不可用时的正常降级，网络隔离弱一些，也不支持 deny-read。
- **IDE 插件装了没反应**：缺原生依赖需要的 C++ 工具，装完重启 VS Code：`winget install --id Microsoft.VisualStudio.2022.BuildTools -e`。
- **要报诊断信息**：收集 `CODEX_HOME/.sandbox/sandbox.log`，注意别把 `CODEX_HOME/.sandbox-secrets/` 里的内容发出去。

## 总结

- 2026 年 12 月文档里，PowerShell 原生安装是默认路径，npm 和 WSL 2 依然可用。
- 沙箱优先级：`mxc` → `elevated` → `unelevated`；MXC 要 Windows 11 24H2/25H2 的 26100.9278 / 26200.9278 及以上构建。
- WSL 1 从 Codex 0.115 起就不支持了；仓库放 `~/code`，别放 `/mnt/c`。
- 中转配置：base URL 带 `/v1`，`wire_api = "responses"`，key 用 `$env:`/`setx` 设成环境变量。
- 最新稳定版 0.179.0（2026-12-17），修了 Windows 代理 DNS。

## 参考来源

- Codex CLI 安装方式（macOS/Linux、Windows PowerShell、npm、Homebrew）：https://learn.chatgpt.com/docs/codex/cli
- Windows sandbox——mxc / elevated / unelevated、MXC 构建号、版本矩阵、错误 1385、日志路径：https://learn.chatgpt.com/docs/windows/windows-sandbox
- WSL——0.115 起弃用 WSL1、`wsl --install`、安装脚本、性能建议：https://learn.chatgpt.com/docs/windows/wsl
- 认证与自定义模型提供商（`env_key`）：https://learn.chatgpt.com/docs/auth
- 配置文件位置（`~/.codex/config.toml`）：https://learn.chatgpt.com/docs/config-file/config-basic
- Codex 最新 release 0.179.0（2026-12-17T22:51:58Z）：https://api.github.com/repos/openai/codex/releases/latest
- Poixe AI 模型列表（186 个，2026-12-22 核对）：https://api.poixe.com/v1/models
- Poixe AI Codex 免费额度接口（2026-12-22 核对）：https://backend.poixe.com/api/tool/cli2api_free_model_summaries
- Poixe AI 价格页（8.0 折、$5 起充）：https://poixe.com/pricing
- Poixe AI 文档 Codex CLI 接入页：https://docs.poixe.com/en/use-cases/code/codex
