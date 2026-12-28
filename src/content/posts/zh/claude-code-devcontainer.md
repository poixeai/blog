---
title: "Claude Code devcontainer 怎么配：容器内登录、认证持久化与重建后免重登"
pubDatetime: 2026-12-28T12:13:00Z
modDatetime: 2026-12-28T12:13:00Z
description: "在 Docker dev container 里跑 Claude Code：官方 Dev Container Feature 怎么写、容器里怎么登录、怎么用 CLAUDE_CONFIG_DIR 让 ~/.claude 跨重建保留、怎么固定 CLI 版本、接中转 base URL 时改哪几项，以及 localhost 登录报错和无浏览器登录的解法。"
tags: [claude-code, devcontainer, docker, setup, enterprise]
draft: false
ogImage: "../../../assets/images/blog/claude-code-devcontainer-cover.png"
---

![Claude Code 文档《Development containers》：devcontainer.json 里的 Claude Code feature 片段](../../../assets/images/blog/claude-code-devcontainer-cover.png)

*Claude Code 官方给的是一个 Dev Container Feature，不是专用镜像。截图：code.claude.com/docs/en/devcontainer，2026-12-28。*

dev container 把整套工具链放进容器，编辑器连进去，终端、语言服务和构建命令都在容器里跑。Claude Code 的做法就是往 `devcontainer.json` 加一个 Feature —— 配置本身只有三行 JSON，麻烦的是登录、重建后保留凭据，以及权限要收紧到什么程度。

## 用 Dev Container Feature 装上 Claude Code

把下面内容存成 `.devcontainer/devcontainer.json`，或者只把 `features` 块贴进已有文件：

```json
{
  "image": "mcr.microsoft.com/devcontainers/base:ubuntu",
  "features": {
    "ghcr.io/anthropics/devcontainer-features/claude-code:1.0": {}
  }
}
```

两个先知道的细节：

- 结尾的 `:1.0` 固定的是这个 Feature 的**安装脚本**，不是 Claude Code 的版本。Feature 装的是最新 CLI，而且 CLI 在容器里默认会自动更新。
- 基础镜像没带 Node.js 时 Feature 会自己装；这一步失败会以 `Failed to install Node.js and npm` 中断构建。在 Claude Code 这条 feature 上面加一行 `"ghcr.io/devcontainers/features/node:1": {}` 再重建即可。

支持 Dev Containers 规范的都行：VS Code、GitHub Codespaces、JetBrains IDE。VS Code 和 Codespaces 还会顺便加 Claude Code 扩展，其他编辑器忽略这部分。

## 容器里怎么登录

在重建后的容器里开终端跑 `claude`，Anthropic 账号走浏览器登录。如果浏览器没弹出，或者登录成功后报 `localhost` 连接错误：把贴码提示上方打印的登录链接复制到浏览器，在那边登录，再把浏览器给出的 code 贴回来。WSL2、SSH 和容器里的登录失败，官方有一篇专门的排错页。

用 Bedrock、Google Cloud Agent Platform 或 Microsoft Foundry 的话，Claude Code 读的是云凭据。请用 `containerEnv`、Codespaces secret 或 workload identity 把凭据传进容器，别把 `~/.ssh` 或云凭据文件挂进去。

### 容器里接中转 API

接聚合平台就是同样三个变量，写进 `containerEnv`，容器里每个会话都能读到：

```json
"containerEnv": {
  "ANTHROPIC_BASE_URL": "https://api.poixe.com",
  "ANTHROPIC_API_KEY": "<你的 key>",
  "ANTHROPIC_MODEL": "claude-sonnet-5-6"
}
```

base URL 是裸域名、不带 `/v1`，Claude Code 自己会拼 `/v1/messages`。Poixe 按官方价 8 折计费、$5 起充，2026-12-28 查 `/v1/models` 是 188 个模型。容器里有两个额外注意点：如果同时启用了文档里的 egress 防火墙，要把 `api.poixe.com` 加进允许列表，否则请求全被代理挡掉；主端点挂在 Cloudflare 后面有 120 秒硬超时，长任务建议改用裸金属端点（`api-eu-central-1-dc8.poixe.com`、`api-eu-central-1-dc15.poixe.com`）。

## 重建后保留认证与配置

容器家目录默认在重建时被丢弃，所以每次改完依赖都要重新登录。Claude Code 把 token、用户设置和会话历史放在 `~/.claude`，而账号信息、个人 MCP 服务器、项目信任记录放在另一个文件 `~/.claude.json` 里。

所以要做两件事：给 `~/.claude` 挂一个命名卷，**并且**把 `CLAUDE_CONFIG_DIR` 也指到同一路径，这样 `.claude.json` 才会写进卷里：

```json
"mounts": [
  "source=claude-code-config,target=/home/node/.claude,type=volume"
],
"containerEnv": {
  "CLAUDE_CONFIG_DIR": "/home/node/.claude"
}
```

![Claude Code 文档《Persist authentication and settings across rebuilds》：卷挂载与 CLAUDE_CONFIG_DIR](../../../assets/images/blog/claude-code-devcontainer-2.png)

*只挂卷不够：没有 `CLAUDE_CONFIG_DIR`，`~/.claude.json` 留在家目录，重建后又会走一遍首次启动向导。截图：code.claude.com/docs/en/devcontainer，2026-12-28。*

如果每次重建后都重复出现首次启动向导，基本就是漏了这个变量。想按项目隔离状态、不共用一个卷，在 volume 名字里带 `${devcontainerId}`，官方参考容器就是这么写的（`source=claude-code-config-${devcontainerId}`）。GitHub Codespaces 里 `~/.claude` 在停止/启动后保留，但重建容器会清空；把 `ANTHROPIC_API_KEY` 或 `claude setup-token` 生成的 `CLAUDE_CODE_OAUTH_TOKEN` 存成 Codespaces secret，它会自动变成容器里的环境变量。

## 固定 CLI 版本，把策略写进镜像

Feature 永远装最新版，这对要控版本的团队不合适。要固定版本就别用 Feature，改在 Dockerfile 里 `npm install -g @anthropic-ai/claude-code@X.Y.Z`，并在 `containerEnv` 里设 `DISABLE_AUTOUPDATER=1`。还想关掉遥测和错误上报就加 `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1` —— 注意它同时会关闭 feature flag 拉取，容器里的 Remote Control 也就没法用了。

镜像在每台机器上都一样，正好用来下发组织策略：在 Dockerfile 里把 `managed-settings.json` 复制到 `/etc/claude-code/managed-settings.json`，Claude Code 会以设置层级里的最高优先级应用它。但仓库里的 Dockerfile 任何有写权限的人都能改，要真管得住的策略，请改用服务端托管设置（server-managed settings）下发。

## 网络出口与免确认运行

官方参考容器（`anthropics/claude-code/.devcontainer`）把 CLI、Zsh、持久化卷和一个 `init-firewall.sh` 打包在一起，防火墙只放行 Claude Code 需要的域名。容器里跑防火墙需要额外权限，所以参考配置通过 `runArgs` 加了 `NET_ADMIN` 和 `NET_RAW`。这些都不是 Claude Code 本身需要的，网络侧已经有出口控制可以不装。

容器以非 root 用户跑、命令被限制在容器内之后，就可以加 `--dangerously-skip-permissions` 做无人值守 —— CLI 在 root 下会直接拒绝这个参数，所以要确认 `remoteUser` 不是 root。省掉确认意味着 Claude 仍能改写 bind mount 的工作区文件（这些文件直接出现在宿主机上），也能访问网络策略允许的一切。请把它和出口限制一起用，或者在托管设置里把 `permissions.disableBypassPermissionsMode` 设为 `"disable"`，直接从策略上禁掉。官方警告说得很直白：带 `--dangerously-skip-permissions` 时，dev container 挡不住恶意仓库把容器内可读的一切（包括 `~/.claude` 里的凭据）传出去。

## 参考来源

- Claude Code 文档《Development containers》— https://code.claude.com/docs/en/devcontainer
- Claude Code 文档《Troubleshoot installation》（WSL2 / SSH / 容器内的 OAuth 登录）— https://code.claude.com/docs/en/troubleshoot-install
- Claude Code 文档《Settings and precedence》— https://code.claude.com/docs/en/settings
- Claude Code 文档《Deploy managed settings》— https://code.claude.com/docs/en/managed-settings
- Anthropic 参考 dev container — https://github.com/anthropics/claude-code/tree/main/.devcontainer
- Poixe AI：https://poixe.com/pricing · 文档 https://docs.poixe.com · 模型列表 `GET https://api.poixe.com/v1/models`（2026-12-28 查询，188 个）
