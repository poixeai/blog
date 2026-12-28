---
title: "Claude Code 配置不生效？用 /context、/doctor、/hooks、/mcp 查它到底加载了什么"
pubDatetime: 2026-12-28T19:20:00Z
modDatetime: 2026-12-28T19:20:00Z
description: "CLAUDE.md、hooks、MCP、skill 写了却没反应，多半是文件没加载或被更近的作用域覆盖了。按 Claude Code 官方 Debug your configuration 的排查顺序走一遍：/context、/status、/doctor、claude doctor、/hooks、/mcp，以及 --safe-mode 和干净配置目录测试。"
tags: [claude-code, troubleshooting, settings, mcp, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-config-not-working-cover.png"
---

![Claude Code 文档 Debug your configuration 页面，含 /context 说明](../../../assets/images/blog/claude-code-config-not-working-cover.png)

*Claude Code 官方 Debug your configuration 页面，截图于 2026-12-29。*

写好了 `CLAUDE.md`、加了 hook、注册了 MCP server，结果 Claude Code 像什么都没看见。官方专门有一页「Debug your configuration」讲这个，排查的出发点只有一个：文件没加载、加载的位置不是你想的那个、或者被更近的作用域覆盖了。

## 先跑 /context，而不是先改文件

`/context` 会按类别列出当前占着上下文的东西：系统提示词、系统工具、MCP 工具、自定义 subagent（带来源）、memory 文件、skills、消息。如果 `CLAUDE.md` 或 skill 不在里面，那问题在加载，不在「不听话」。全屏模式下明细是折叠的，用 `/context all` 展开。另外子目录里的 `CLAUDE.md` 是按需加载的，会话启动时本来就不会出现。

只想看一类，用对应的命令：`/memory`、`/skills`、`/hooks`、`/mcp`、`/permissions`、`/doctor`（安装健康度、无效配置、同名 subagent、并给出修复建议）、`/debug [issue]`（开调试日志）、`/status`（当前生效的配置来源，包括有没有托管配置）。

## 优先级：值还在，只是被覆盖了

配置按 managed → user → project → local 合并：托管的先应用，之后 local 盖 project、project 盖 user；命令行参数和环境变量又是最上面的一层。踩坑最多的两个文件名：

- `~/.claude.json` 存的是应用状态和 UI 开关，`permissions`、`hooks`、`env` 要写在 `~/.claude/settings.json`。两个文件，写错了静默无效。
- `settings.local.json` 覆盖 `settings.json`，两者又都覆盖 `~/.claude/settings.json`。

在终端跑 `claude doctor` 只做只读诊断、不启动会话；会话里的 `/doctor` 会先提修复方案再问你要不要应用。

## Hooks：四种「hook 永远不触发」

![Claude Code 文档的 Check common causes 表格：症状、原因、修复](../../../assets/images/blog/claude-code-config-not-working-2.png)

*官方症状/原因/修复表，前四行全是 hooks。*

1. `matcher` 必须是**单个字符串**。写成数组会被判成无效配置，而且如果它在 `PreToolUse`、`PermissionRequest`、`PreSkillShellCommand` 下面，这个文件里其它 hook 也一起不加载。
2. 多个工具写在一个字符串里：`"Edit|Write"`。逗号分隔从 v2.1.191 起也可以用，更早的版本里 `"Edit,Write"` 什么都匹配不到。
3. 区分大小写，写 `"bash"` 不会命中；工具名是 `Bash`、`Edit`、`Write`、`Read`。
4. hook 只能写在配置文件的 `"hooks"` 键下，没有独立的项目 hook 文件，只有插件能加载 `hooks/hooks.json`。写在 skill frontmatter 里的 hook，要等这个 skill 在会话里被调用过才会出现在 `/hooks`。

改完 `settings.json` 不用重启，稍等稳定性延迟就在当前会话生效（v2.1.257+ 连会话开始后才新建的 `.claude/` 目录也能识别）。

## MCP：位置、授权、零工具

项目级配置要放在仓库根目录的 `.mcp.json`，服务写在 `mcpServers` 键下——不能放进 `.claude/`，不能写成 VS Code 的 `servers`，`settings.json` 里的 `mcpServers` 根本不读。

- 看到 pending approval：重启并批准；之前拒绝过就跑 `claude mcp reset-project-choices` 再重启。
- `command`、`args` 里的相对路径是按启动目录解析的，本地脚本请写绝对路径；`npx`、`uvx` 照常用。
- 连上了但工具数是 0：在 `/mcp` 点 Reconnect，仍为 0 就跑 `claude --debug=mcp`，看 `~/.claude/debug/<session-id>.txt` 里服务端的 stderr。
- 环境变量没传进去：stdio server 继承的是 Claude Code 自己的环境（还要减掉它剥离的变量），要在 `.mcp.json` 对应条目里写 `env`。

## 加载了但还是不生效

- skill 必须是文件夹：`.claude/skills/name/SKILL.md`，写成 `name.md` 不会出现。
- 在 `/skills` 里能看到却从不触发：frontmatter 里 `disable-model-invocation: true` 会把它标成 user-only；否则多半是 description 和你的提问方式对不上。
- 内置的 Explore、Plan subagent 启动时跳过 `CLAUDE.md`，写了 `omitClaudeMd` 的自定义 subagent 也一样；其余自定义 subagent 请把关键指令写进 agent 文件正文（它会成为系统提示词）。
- 确实加载了却不遵守，那就是写法问题：指令含糊、两份文件互相冲突、文件长到单条规则分不到注意力。另外 `CLAUDE.md` 不是权限系统，要拦操作得用 permissions 或 `PreToolUse` hook——`Bash(rm *)` 这类规则只匹配字面命令，拦不住 `/bin/rm` 和 `find -delete`。

## safe mode 与干净目录

`claude --safe-mode` 会关掉 `CLAUDE.md`、skills、插件、hooks、MCP、自定义命令和 agent、输出样式、快捷键、自动记忆、工作流、主题、LSP 和状态栏；登录、模型选择、内置工具和权限照常。问题在 safe mode 下消失，就说明凶手是被关掉的那几项之一。托管策略和托管 hook 仍然生效。

想做到「一点自己的配置都不带」：

```bash
CLAUDE_CONFIG_DIR=~/claude-clean/config claude --setting-sources user
```

重新出现首次引导就说明生效了。如果问题还在，原因就在配置之外：用 `/status` 看托管设置，再查 shell 里的环境变量。

## 如果你用网关跑 Claude Code

上面每一条变量同时也是覆盖层，所以中转配置最容易悄悄失效。像 Poixe 这类网关用 `ANTHROPIC_BASE_URL` 加令牌，注意 Anthropic 协议下地址**不带 `/v1`**（`https://api.poixe.com`）。同一个变量如果既写在 `~/.claude/settings.json` 的 `env` 里又写在 `~/.bashrc` 里，赢的是 shell。报「模型不存在」之前，先看 `/status` 和 `echo $ANTHROPIC_BASE_URL`。

## 参考来源

- Claude Code 文档：Debug your configuration — https://code.claude.com/docs/en/debug-your-config
- Claude Code 文档：Settings precedence — https://code.claude.com/docs/en/settings · Environment variables — https://code.claude.com/docs/en/env-vars
- Claude Code 文档：Hooks — https://code.claude.com/docs/en/hooks · MCP — https://code.claude.com/docs/en/mcp · Skills — https://code.claude.com/docs/en/skills · Memory — https://code.claude.com/docs/en/memory
- Claude Code 文档：Permissions（Bash 规则限制）— https://code.claude.com/docs/en/permissions
- Poixe AI：Claude Code 接入文档 — https://docs.poixe.com/cn/use-cases/code/claude-code · 价格 — https://poixe.com/pricing · `GET https://api.poixe.com/v1/models`（188 个 ID，2026-12-29 查询）
