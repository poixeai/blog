---
title: "OpenCode API Key 到底存哪了？v2 已从 auth.json 换成 SQLite：查找、切换、轮换与导出（2026 年 12 月）"
pubDatetime: 2026-12-22T18:20:00Z
modDatetime: 2026-12-22T18:20:00Z
description: "OpenCode v2 不再把 provider key 写进 ~/.local/share/opencode/auth.json，凭证改存服务器端的 SQLite 数据库：用 opencode debug paths db 找路径，用 auth list / switch / logout 管理账号，auth export 迁移到别的机器，旧 auth.json 只在迁移时读一次。附把自定义 Poixe AI 接入 opencode.jsonc 的写法（api.poixe.com/v1）。"
tags: [opencode, api-key, coding-agents, api-gateway, security]
draft: false
ogImage: "../../../assets/images/blog/opencode-api-key-storage-v2-cover.png"
---

![OpenCode CLI providers 文档：/connect、opencode auth login 和四种凭证方式](../../../assets/images/blog/opencode-api-key-storage-v2-cover.png)

*截图：opencode.ai/docs/cli/providers，2026-12-22（UTC）抓取。v2 在 TUI 里用 `/connect`，命令行用 `opencode auth login` 连接 provider。*

如果你看过今年上半年的 OpenCode 教程，它大概叫你打开 `~/.local/share/opencode/auth.json` 手动改 key。**OpenCode v2 已经不这么干了**：这个文件只在数据库迁移时被读一次，之后保存的 API Key 和 OAuth Token 都放在服务器端的 **SQLite 数据库**里。v2 官方文档在 Storage 一节写得很直白——旧的 `auth.json` 在迁移时导入，新的和更新的凭证写进 SQLite，不会再写回那个文件。

这个改动影响三件日常事：确认当前生效的是哪个 key、轮换泄露的 key、以及把凭证搬到另一台机器。

## Key 现在在哪

```bash
opencode debug paths db
```

正式版的默认路径是 `~/.local/share/opencode/opencode.db`，`XDG_DATA_HOME`、发布通道和 `OPENCODE_DB` 都能改它。文档明确说别手动编辑数据库来管理凭证，用 `/connect` 或 `auth` 系列命令。

![OpenCode 文档 Storage 一节：保存的 API Key 在服务器的 SQLite 数据库里，旧 auth.json 只在迁移时导入](../../../assets/images/blog/opencode-api-key-storage-v2-2.png)

*截图：OpenCode v2 CLI providers 文档的 Storage 一节（2026-12-22）。*

## OpenCode 拿凭证的四种方式

| 方式 | 行为 |
|---|---|
| API key | 提示输入密钥，保存成一个 provider 账号 |
| OAuth | 浏览器链接、设备码或授权码，支持刷新就自动刷新 |
| Command | 跑 provider 提供的登录命令，把标准输出当 key 保存 |
| Environment | 从服务器进程读环境变量，不保存任何东西 |

## 新增、查看、切换、删除

```bash
opencode auth login                          # 交互式选 provider
opencode auth login anthropic --method key   # 跳过选择，直接输 API Key
opencode auth list                           # 列出所有已保存账号，最新的在前
opencode auth switch anthropic work          # 把 work 设为当前账号
opencode auth logout anthropic work          # 删除账号
```

每次登录成功都会生成一个**账号**，最新添加的自动成为激活账号。`auth switch`、`auth logout` 省略参数会弹出选择器，但在非交互终端里必须同时给出集成名和账号标签（或凭证 ID）。TUI 里的 `/connect` 做的是同一套：新增、激活、改名、删除。要写进脚本就用 `opencode auth list --format json`。

## v2 的环境变量逻辑变了

不再有一个进程会自动继承你 shell 里 export 的全部变量。临时私有服务就在启动时传：

```bash
ANTHROPIC_API_KEY=sk-ant-... opencode --standalone
```

共享的后台服务要写进它托管的环境里——注意文档的提醒：这一步会停掉正在跑的服务，下一条 OpenCode 命令才会带着新值重启：

```bash
opencode service set env ANTHROPIC_API_KEY sk-ant-...
opencode auth list
```

环境变量连接在 `auth list` 里显示为 `environment` 类型，它**不是账号**：`auth logout` 删不掉，要 `opencode service unset env ANTHROPIC_API_KEY` 取消变量。同一个集成同时有保存账号和环境变量时，**保存的账号优先**。

## 换机器

```bash
opencode auth export anthropic > credentials.json
opencode auth import credentials.json
```

导出的文件里是明文密钥，文档有提醒，你也别把它留在 shell 历史里。

## 泄露之后怎么轮换

以前 `auth.json` 是个明文文件，「轮换 key」就是改 JSON。现在流程是：`opencode auth login <集成> --method key` 把新 key 存成一个新账号 → `opencode auth list` 确认它已激活 → `opencode auth logout <集成> <旧账号标签>` 删掉旧的。真正需要紧张的是**会被厂商计费的那些 key**：2026 年 10 月 OpenCode 披露过一个旧版 Console 系统的入侵，1.4% 的 Console 用户保存的 provider API Key（OpenAI、Anthropic、Google 等）可能泄露，有用户报告出现了自己没花过的用量。如果你曾把厂商 key 粘进 OpenCode Console 的工作区，去厂商那边轮换，别只改 OpenCode。

## 把 OpenCode v2 接到 Poixe AI

v2 把 v1 的 `provider` 块换成了顶层的 `providers` 对象。写进项目的 `opencode.jsonc`，或者全局的 `~/.config/opencode/opencode.json`：

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "model": "poixe/deepseek-flash",
  "providers": {
    "poixe": {
      "name": "Poixe AI",
      "env": ["POIXE_API_KEY"],
      "package": "@opencode/ai/providers/openai-compatible",
      "settings": { "baseURL": "https://api.poixe.com/v1" },
      "models": {
        "deepseek-flash": { "name": "DeepSeek V4.1 Flash" },
        "claude-opus-5-6": { "name": "Claude Opus 5.6" },
        "claude-sonnet-5-6": { "name": "Claude Sonnet 5.6" },
        "gpt-6.3-astra": { "name": "GPT-6.3 Astra" }
      }
    }
  }
}
```

然后通过环境变量托管把 key 交给它，这样 key 不会落在配置文件里：

```bash
opencode service set env POIXE_API_KEY <你的 Poixe key>
opencode auth list
```

三点补充。第一，`models` 的键是 OpenCode 里显示的 ID，网关上游 ID 不同就加 `modelID`。第二，自定义 provider 可以不逐个列模型，写 `"discovery": { "format": "openai" }` 就会去 baseURL 旁边的 `/models` 读列表——Poixe 那边现在有 188 个 ID，用这个更省事。第三，Poixe 的 Anthropic Messages 入口是 `https://api.poixe.com`（不带 `/v1`），文档里对应的运行时包是 `@opencode/ai/providers/anthropic-compatible`。

Poixe 的价格是官方牌价 8 折，$5 起充，单次请求 120 秒超时；v2 的安装命令是 `curl -fsSL https://opencode.ai/v2/install | bash`。

## 参考来源

- OpenCode v2 文档 · CLI providers（TUI、CLI、Methods、Environment、Accounts、Storage，2026-12-23 读取）：https://opencode.ai/docs/cli/providers/
- OpenCode v2 文档 · Providers（自定义 provider、runtime 包、discovery、modelID）：https://opencode.ai/docs/providers/
- OpenCode v2 文档 · Config（全局与项目配置路径）：https://opencode.ai/docs/config/
- OpenCode v2 文档 · CLI commands（`auth` 子命令、导出导入）：https://opencode.ai/docs/cli/commands/
- The Hacker News，OpenCode Console 入侵（2026 年 10 月）：https://thehackernews.com/2026/10/opencode-console-breach-may-have.html
- Poixe AI 模型列表与价格（2026-12-23 快照）：https://api.poixe.com/v1/models · https://poixe.com/pricing · https://docs.poixe.com
