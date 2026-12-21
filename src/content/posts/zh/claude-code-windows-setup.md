---
title: "Claude Code Windows 安装教程（2026）：原生 PowerShell vs WSL 2、Git Bash 坑、中转环境变量怎么设"
pubDatetime: 2026-12-21T21:10:00Z
modDatetime: 2026-12-21T21:10:00Z
description: "Claude Code Windows 安装：在 PowerShell 里跑 irm https://claude.ai/install.ps1 | iex；需要沙箱就用 WSL 2。官方文档说明了原生与 WSL 的取舍、装不装 Git for Windows 会改变 Claude 用哪个 shell 工具、四条「用错终端」的报错分别怎么修，以及 ANTHROPIC_BASE_URL / ANTHROPIC_AUTH_TOKEN 在 Windows 上该写在哪（settings.json 还是 PowerShell），把 Claude Code 指到 Poixe AI 这类中转。"
tags: [claude-code, windows, wsl, claude-code-setup, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-code-windows-setup-cover.png"
---

![Claude Code 官方文档 Set up on Windows 一节的截图，含原生 Windows 与 WSL 的对比表和 Git Bash 路径设置](../../../assets/images/blog/claude-code-windows-setup-cover.png)

*Claude Code 官方文档「Set up on Windows」一节（2026-12-22 截图）。[来源：code.claude.com](https://code.claude.com/docs/en/setup)。*

如果你在搜「Claude Code Windows 怎么装」，最短答案就是 PowerShell 里一行：

```powershell
irm https://claude.ai/install.ps1 | iex
```

不需要管理员权限。装完 `claude.exe` 落在 `%USERPROFILE%\.local\bin`，原生安装会在后台自动更新。剩下的问题基本是这四个：原生还是 WSL、要不要装 Git for Windows、四条「用错终端」的报错，以及中转的环境变量在 Windows 上写哪里。

## 原生 Windows 还是 WSL 2：官方对照表

Anthropic 官方文档列了三种方式，真正的区别只有一个：**沙箱**。

| 方案 | 需要什么 | 沙箱 | 适合 |
|---|---|---|---|
| 原生 Windows | 无；Git for Windows 可选 | 不支持 | Windows 原生项目和工具 |
| WSL 2 | 开启 WSL 2 | 支持 | Linux 工具链、需要沙箱执行命令 |
| WSL 1 | 开启 WSL 1 | 不支持 | WSL 2 不可用时 |

系统要求是 Windows 10 1809 以上或 Windows Server 2019 以上、4GB 以上内存、x64 或 ARM64，以及 Anthropic 支持的国家/地区。代码就在 `C:\`、只用 Windows 工具，原生最省事；要 Linux 工具链或沙箱，就选 WSL 2。

## 各终端的安装命令

| 终端 | 命令 |
|---|---|
| PowerShell | `irm https://claude.ai/install.ps1 \| iex` |
| CMD | `curl -fsSL https://claude.ai/install.cmd -o install.cmd && install.cmd && del install.cmd` |
| WinGet | `winget install Anthropic.ClaudeCode` |
| WSL（在发行版里跑） | `curl -fsSL https://claude.ai/install.sh \| bash` |

两个安装细节：**原生安装会自动后台更新**，**WinGet、Homebrew 和 Linux 包管理器不会**，要自己跑 `winget upgrade Anthropic.ClaudeCode`。不想开终端的话，Windows 也有 **桌面版 App**。

## Git Bash 坑：装不装它，Claude 用的 shell 不一样

Git for Windows 在原生 Windows 上可选，但它会改变 Claude Code 用哪个 shell 工具：

- **没装 Git for Windows**：通过 **PowerShell 工具**执行命令。
- **装了 Git for Windows**：用 Git Bash 跑 **Bash 工具**（Monitor 工具也需要 Git Bash）。

如果 Claude 找不到 Git Bash，在 `settings.json` 里设路径：

```json
{
  "env": {
    "CLAUDE_CODE_GIT_BASH_PATH": "C:\\Program Files\\Git\\bin\\bash.exe"
  }
}
```

装了 Git for Windows 之后，PowerShell 工具会和 Bash **并存**：claude.ai 和 Console 账号默认开启；Bedrock、Google Cloud、Microsoft Foundry 会话里要用 `CLAUDE_CODE_USE_POWERSHELL_TOOL=1` 打开，设 `0` 关闭。

## 第二条常见需求：WSL 里怎么装

在 WSL 发行版里打开终端，跑 Linux 安装命令。要在 **WSL 终端里安装并启动** `claude`，不是从 PowerShell 或 CMD 装。WSL 2 是唯一支持沙箱的方案，而且 WSL 不需要 Git for Windows。就像在普通 Ubuntu 上一样。如果还想让 Claude Code 连 Windows 上的仓库，`: cd /mnt/c/...` 能打开，但跨文件系统 I/O 慢，通常建议把项目放在 WSL 自己的目录。

## 验证与诊断

开一个新终端：

```powershell
claude --version
claude doctor
```

正常会打印版本号，例如 `2.1.211 (Claude Code)`。`claude doctor` 不开会话，只打印安装和配置诊断：安装健康度、settings 文件校验错误和带修复建议的警告。

如果提示 `'claude' 不是内部或外部命令`，说明安装目录没进 PATH。安装器默认把二进制放在 `%USERPROFILE%\.local\bin\claude.exe`，不会自动改 PATH，还会在输出里提示 `Setup notes: Native installation exists but C:\Users\you\.local\bin is not in your PATH.`。把该目录加进 PATH，再开新终端。

## 四条报错，其实都是「用错 shell」

官方排错页把常见 Windows 安装报错一一对上了原因：

| 报错 | 含义 | 改法 |
|---|---|---|
| `'irm' is not recognized` | 你在 CMD 里，不在 PowerShell | 打开 PowerShell，或改用 CMD 安装命令 |
| `The token '&&' is not a valid statement separator` | 人在 PowerShell，却跑了 CMD 安装命令 | 改用 PowerShell 安装命令 |
| `A parameter cannot be found that matches parameter name 'fsSL'` | 把 macOS/Linux 的 `curl -fsSL … \| bash` 粘进了 PowerShell（那里 `curl` 是 `Invoke-WebRequest` 的别名） | 改用 PowerShell 安装命令 |
| `'bash' is not recognized as the name of a cmdlet` | 在 Windows 上跑了 Linux/macOS 的命令 | 改用 Windows 安装命令 |

还有两个 Windows 专属坑：报 **`Claude Code does not support 32-bit Windows`** 通常是你从开始菜单开了「Windows PowerShell (x86)」，用 `[Environment]::Is64BitOperatingSystem` 确认系统位数再换 64 位入口；另外 **Windows PowerShell 5.1** 的安装脚本走系统代理，除了在 shell 里设代理，还得在 **设置 > 网络和 Internet > 代理** 里填。至于 `Claude Code on Windows requires either Git for Windows (for bash) or PowerShell`，意思是两个 shell 都没在 PATH 里（PowerShell 默认在 `C:\Windows\System32\WindowsPowerShell\v1.0\`）。

## 让 Windows 上的 Claude Code 走中转

`claude` 能跑之后，中转需要的还是那三个环境变量，和 macOS / Linux 一样，只是「怎么写进去」不同。

**只在当前 PowerShell 窗口生效：**

```powershell
$env:ANTHROPIC_BASE_URL = "https://api.poixe.com"
$env:ANTHROPIC_AUTH_TOKEN = "sk-your-poixe-token"
claude --model claude-sonnet-5-5
```

**持久生效（PowerShell，新开终端才能看到）：**

```powershell
setx ANTHROPIC_BASE_URL "https://api.poixe.com"
setx ANTHROPIC_AUTH_TOKEN "sk-your-poixe-token"
```

**或者写进用户配置文件** `%USERPROFILE%\.claude\settings.json` 的 `env` 块：

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.poixe.com",
    "ANTHROPIC_AUTH_TOKEN": "sk-your-poixe-token"
  }
}
```

只选一个地方写——不要 `setx` 和 `settings.json` 同时设同一个变量，shell 变量与 settings 键的优先级按变量逐个判定，混用很容易排查半天。

几个能省一小时的点：

- **base URL 是 `https://api.poixe.com`，不带 `/v1`**。这是 Anthropic Messages 接口，Claude Code 会自己拼 `/v1/messages`；OpenAI 兼容的 `https://api.poixe.com/v1` 是给 OpenAI SDK 用的，不是给 `ANTHROPIC_BASE_URL` 的。
- `ANTHROPIC_AUTH_TOKEN` 会作为 `Authorization: Bearer …` 发送；`ANTHROPIC_API_KEY` 走 `X-Api-Key`，设置后会覆盖你的订阅，交互模式下 Claude Code 会先问你一次是否使用该 Key。二选一，别同时设。
- Poixe AI 上所有在架模型按官方价 **0.8** 计费，**$5 起充**，2026-12-22 实测 `GET https://api.poixe.com/v1/models` 共 **186 个模型 ID**。`claude-sonnet-5-5` 折后是 **$1.60 / $8.00**（每百万输入 / 输出 Token）。
- 如果你是在 **WSL** 里跑 Claude Code，PowerShell 里的变量在那边不生效：要在发行版自己的 `~/.bashrc` 里 `export ANTHROPIC_BASE_URL=…`。

![Claude Code 排错文档 Wrong install command on Windows 一节，列出 PowerShell 与 CMD 安装命令报错及对应改法](../../../assets/images/blog/claude-code-windows-setup-2.png)

*官方排错页：每条 Windows 安装报错对应哪种 shell 用错了。*

## 参考来源

- [Claude Code 文档：Advanced setup（系统要求、Windows 安装、WSL 对比、Git Bash 路径）](https://code.claude.com/docs/en/setup)
- [Claude Code 文档：Troubleshoot installation and login（Windows 报错表、32 位 PowerShell、PowerShell 5.1 代理）](https://code.claude.com/docs/en/troubleshoot-install)
- [Claude Code 文档：Settings（settings.json 位置与 `env` 块）](https://code.claude.com/docs/en/settings)
- [Claude Code 文档：Environment variables（`ANTHROPIC_BASE_URL`、`ANTHROPIC_AUTH_TOKEN`、`ANTHROPIC_API_KEY`）](https://code.claude.com/docs/en/env-vars)
- [Claude Code 文档：Network configuration（代理变量）](https://code.claude.com/docs/en/network-config)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 `https://backend.poixe.com/api/tool/price_v2`（2026-12-22 查询）、[Poixe 价格页](https://poixe.com/pricing)
