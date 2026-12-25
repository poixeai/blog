---
title: "Claude Code 插件怎么装：/plugin 插件市场、安装命令与每轮吃掉的 token（2026）"
pubDatetime: 2026-12-25T01:10:00Z
modDatetime: 2026-12-25T01:10:00Z
description: "Claude Code 插件（plugin）是把 skills、agents、hooks、MCP server 打成一个包安装的目录。这篇讲清 /plugin install 的用法、文件落在哪、marketplace 名字的三档区别，以及每个启用中的插件每轮悄悄加进上下文多少 token。"
tags: [claude-code, plugins, mcp, api-tips]
draft: false
ogImage: "../../../assets/images/blog/claude-code-plugins-cover.png"
---

![Claude Marketplace 插件目录页，2026 年 12 月显示 2,362 个插件](../../../assets/images/blog/claude-code-plugins-cover.png)

*2026-12-25 截图：claude.com/marketplace/plugins，网页目录显示 2,362 个插件。注意它不是能用 `/plugin marketplace add` 添加的那种 marketplace，下面会讲区别。*

「装个插件」这句话在 Claude Code 里有两种意思：一种是把一堆 skills / agents / MCP server 打包塞进终端会话的**插件（plugin）**，另一种是 claude.com 上的连接器卡片。只有前者才叫 Claude Code 插件。官方文档把两者的边界写得很清楚，而把它们混在一起正是新人卡在 `Plugin "x" not found in any marketplace` 的最常见原因。

下面把能跑的路径、具体命令，以及十个插件装完之后那笔没人提的 token 账单一次说清。

## 插件到底是什么

一个插件就是一个目录：`.claude-plugin/plugin.json` 作清单，里面塞任意组合的组件：

- **Skills**：`SKILL.md` 形式的说明，Claude 需要时加载，也可以手动敲 `/my-plugin:review` 调用
- **Agents**：子 agent 定义，Claude 可以派活给它
- **Hooks**：生命周期事件触发的 shell 命令，比如每次改完文件之后跑一遍
- **MCP servers**：插件启用期间 Claude Code 会连上的工具服务器
- **Monitors 和 mods**：后台命令，以及在 Claude Code 里跑的 JavaScript（带 mod 的插件就叫 mod）

清单里必填的只有 `name`，它同时会成为所有命令的命名空间前缀（`/my-plugin:review`），所以两个插件都能各带一个 `review` 而不冲突；`description`、`version`、`author` 都可选。

如果你只给自己用一两个 skill，放在 `~/.claude/skills/` 就够了，不必上插件。插件是**打包层**：为的是跨仓库复用、三台机器一次装好、或者带版本号发出去。

## 装插件：三条命令覆盖大部分场景

第一次打开交互式终端会话时，Claude Code 会自动挂上 Anthropic 官方 marketplace（`claude-plugins-official`），所以最快的装法不用任何前置步骤：

```bash
# 在 Claude Code 会话里执行；user scope，不再弹确认（需 v2.1.339+）
/plugin install commit-commands@claude-plugins-official
```

想先看清装什么、再选安装范围，就把 `@marketplace` 后缀去掉：

```bash
/plugin install commit-commands
```

这会打开 `/plugin` 面板的详情页，能看到 **Will install** 清单（命令、agent、skill、hook、MCP 与 LSP server）以及上下文成本估算，确认了再装。

非 Anthropic 的 marketplace 要先加目录。来源可以是 GitHub 的 `owner/repo`、任意 git URL、本地目录，或者一个托管的 `marketplace.json`：

```bash
/plugin marketplace add anthropics/claude-plugins-official
/plugin marketplace add your-org/plugins#v1.2.0      # 钉某个 tag
/plugin marketplace add ./my-marketplace             # 本地路径，必须 ./ 或 ../ 开头
/plugin marketplace add https://example.com/marketplace.json
```

然后按名字装，也可以把两步合一（`/plugin install deploy-helper --marketplace your-org/plugins`，会话内需 v2.1.275+，shell 里需 v2.1.292+）。v2.1.337 起还能直接从 git 地址装：`/plugin install your-org/deploy-helper`。

上面每条都有脚本友好的 shell 版：`claude plugin marketplace add`、`claude plugin install formatter@your-org --scope project`、`claude plugin list`、`claude plugin enable|disable|uninstall`、`claude plugin details <name>`。`claude -p` 这种非交互模式**没有** `/plugin`（Claude 会回 `/plugin isn't available in this environment`），但已装的插件照样加载，`claude plugin` 命令也能在部署脚本里跑。

## 三种安装范围，以及文件落在哪

安装范围三档，优先级由低到高：**user**（本机所有项目）、**project**（写进 `.claude/settings.json` 并提交）、**local**（只对你在本仓库生效）。local 覆盖 project，project 覆盖 user。

project scope 最容易误解：把条目提交上去只是「对协作者开启」，**并不会把插件下载到他们机器上**——每个人还得在自己 clone 里跑一次 `claude plugin install <name>@<marketplace> --scope project`。跑之前，会话会提示插件已在项目设置里启用但未安装。

下载下来的东西在 `~/.claude/plugins/`，已装副本在 `~/.claude/plugins/cache/<marketplace>/<plugin>/<version>/`。云端会话（含 claude.ai/code）**不会**加载你本地设置的插件，要在 claude.ai/customize/plugins 里单独加，加完回到终端会显示成 `<name>@synced`；反过来，本地装的插件也不会同步上账号。

![anthropics/claude-plugins-official 仓库，50.6k star、5.4k fork、Apache-2.0](../../../assets/images/blog/claude-code-plugins-2.png)

*`anthropics/claude-plugins-official`，2026-12-25 查：50.6k star、5.4k fork、5,085 次提交。README 现在写明第三方插件改在 claude.ai/directory/manage 提交，`marketplace.json` 会逐步缩减到只剩 Anthropic 自家插件。*

## marketplace 名字分三档，这件事很重要

Claude Code 会按 marketplace 的名字判断可信度。**官方**名字（`claude-plugins-official`、`claude-code-marketplace`、`claude-code-plugins`、`anthropic-plugins`、`agent-skills`、`knowledge-work-plugins`、`claude-for-legal` 等）和**社区**名字（`claude-community`、`claude-plugins-community`、`healthcare`）只接受来自 `github.com/anthropics/` 的仓库。如果有人拿这些名字从别处注册，Claude Code 会停掉该 marketplace 以及你从它装的插件，报错 `Marketplace is registered from an untrusted source`。剩下的全部算第三方，你自己公司发的也算。

有两个名字正在退役：`claude-community` 已废弃，`anthropics/claude-code` 里更老的 `claude-code-plugins` marketplace 也废弃了——只剩两件事要处理：`ralph-wiggum` 已改名 `ralph-loop`（装 `ralph-loop@claude-plugins-official`），退休的 `claude-opus-4-5-migration` 直接卸载。任何还教你 `/plugin marketplace add anthropics/claude-code` 的教程都已经过期。

还有一点容易糊：claude.com/marketplace 是浏览插件、连接器和合作方的网站，文档里叫「Claude Marketplace」，并且明确说它**不是**能用 `/plugin marketplace add` 添加的 marketplace。上面截图里的 2,362 个插件是那个网页目录的数量，不是 Claude Code marketplace 的数量。

## 隐藏成本：启用中的插件每轮都在上下文里

真正把一次「顺手装一下」变成真金白银的细节在这里：插件提供的每个可自主调用的 skill、agent、command，其**名字和描述会在每一轮都在 Claude 的上下文里**，而且是该插件启用期间的所有会话——包括你根本没用到它的会话。完整 skill 正文只在用到时加载，但这些标题行一直在，既算用量又占上下文窗口。

官方 marketplace 的插件在详情页会给两个估算：**Every turn**（每轮常驻）和 **When invoked**（调用时加载）。Anthropic 专门写了一页「降低 token 用量的插件」，Installed 页签里还有 **Not used recently** 分组；`/doctor` 会标出没在用的插件，`/usage` 能按 skill 和 subagent 归因。

算笔账：十个插件各 800 tokens 常驻描述，就是每轮 8,000 tokens；一天 60 轮，多出 48 万输入 token。按 `claude-sonnet-5-6` 官方价（$2/M 输入）约 $0.96/天，按 Poixe AI 的 0.8 折价（$1.60/M 输入）约 $0.77/天；如果提示缓存是热的，同样的量按缓存价（$0.08/M）算不到 $0.04。换成 `claude-opus-5-6`，官方价（$4/M）是 $1.92，Poixe 0.8 折（$3.20/M）是 $1.54。结论不是别装插件，而是把不用的关掉。

| 模型 | 官方价 输入/输出 | Poixe 0.8 折 输入/输出 | 缓存输入 |
|---|---|---|---|
| `claude-haiku-5-5` | $0.10 / $0.50 | $0.08 / $0.40 | $0.008 |
| `claude-sonnet-5-6` | $2 / $10 | $1.60 / $8 | $0.08 |
| `claude-opus-5-6` | $4 / $20 | $3.20 / $16 | $0.16 |

价格于 2026-12-25 用 Poixe 的 `price_v2` 核对；官方价与 0.8 折扣率与 Anthropic 定价页一致。

## 安全：插件是以你的身份跑代码

Anthropic 在安装面板里的警告说得很直白：插件可以在你电脑上跑代码，能访问文件、能开 shell，Anthropic 不管它打包了什么 MCP server 或其他软件。hooks、monitors 以及 MCP / LSP server 都在沙箱外以你的完整用户权限运行；你的权限规则管得住 Claude 的工具调用，管不住插件自己起的进程。除非清单里设了 `defaultEnabled: false`，装上就等于启用。

装第三方 marketplace 的插件之前：`claude plugin marketplace list` 看每个目录从哪来，去插件目录里读 `hooks/hooks.json`、`.mcp.json`、`bin/`，再用 `claude --plugin-dir <目录> plugin details <名字>` 打印组件清单（不启动会话）。要卸掉就 `claude plugin uninstall <plugin> --scope <范围>`，加 `--prune` 顺手清掉自动装的依赖；已缓存的文件会在 `~/.claude/plugins/cache/` 留至少 14 天，之后由后台清扫。

## 真会遇到的几个报错

- `Marketplace "claude-plugins-official" not found`：新机器还没开过交互式会话，或者设了 `CLAUDE_CODE_DISABLE_OFFICIAL_MARKETPLACE_AUTOINSTALL`。手动 add 一次。
- `Plugin "<name>" not found in any marketplace`：已加的目录里没有这个名字，检查拼写、检查第三方 marketplace 加了没有。
- `Plugin '<name>@<marketplace>' is already installed globally`：你已经 user scope 装过了，改用 `--scope local` 或先卸载。
- `Marketplace "<name>" is registered from an untrusted source`：官方/社区保留名用在了非 `anthropics` 仓库上。删掉它，别想着改名字绕过。
- `/plugin isn't available in this environment`：你在 `claude -p`、Agent SDK 或 JetBrains 里，改用 `claude plugin` 命令。

想把请求打到 Poixe AI：设 `ANTHROPIC_BASE_URL=https://api.poixe.com`（Anthropic 端点不带 `/v1`）加 poixe.com 的 key 即可；同一个 key 也能走 OpenAI 兼容端点 `https://api.poixe.com/v1`，$5 起充，所有模型按官方价 0.8 折结算。

## 参考来源

- Anthropic 官方文档：插件总览、安装与管理、安全与信任、Anthropic 的 marketplace、插件成本（2026-12-25 取）：https://code.claude.com/docs/en/plugins/overview · https://code.claude.com/docs/en/plugins/install · https://code.claude.com/docs/en/plugins/security · https://code.claude.com/docs/en/plugins/anthropic-marketplaces · https://code.claude.com/docs/en/plugins/measure
- Anthropic 官方文档：创建插件、功能总览（插件与 skill/MCP 的分工）：https://code.claude.com/docs/en/plugins/create · https://code.claude.com/docs/en/features-overview
- Claude Marketplace 网页目录与 2,362 个插件的数字（2026-12-25 截图）：https://claude.com/marketplace/plugins
- `anthropics/claude-plugins-official` 仓库（star、fork、许可证、README），2026-12-25 查：https://github.com/anthropics/claude-plugins-official
- Poixe AI 价格数据 `price_v2`（0.8 折档位）与模型列表，2026-12-25 查：https://poixe.com/pricing · https://docs.poixe.com
