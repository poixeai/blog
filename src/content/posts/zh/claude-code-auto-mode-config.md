---
title: "Claude Code auto mode 怎么配：给分类器补齐可信仓库、存储桶和域名"
pubDatetime: 2026-12-28T20:10:00Z
modDatetime: 2026-12-28T20:10:00Z
description: "auto mode 默认只信任当前工作目录和仓库的 remote，推代码、写团队存储桶都会被拦。这里是 autoMode 配置块、/auto-mode-setup、hard_deny 与 soft_deny 的区别，以及几条能看清到底加载了什么配置的命令。"
tags: [claude-code, auto-mode, settings, permissions, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-auto-mode-config-cover.png"
---

![Claude Code 文档「Configure auto mode」页面，讲分类器的作用](../../../assets/images/blog/claude-code-auto-mode-config-cover.png)

*Claude Code 官方文档：Configure auto mode，截图于 2026-12-29。*

auto mode 的做法是把每次工具调用交给分类器（classifier）判断，凡是它认为不可逆、破坏性或者指向环境之外的都拦下，日常操作就不弹权限提示了。问题是它出厂只信任两样东西：**当前工作目录，以及当前仓库配置的 remote**。于是往公司的代码组织推分支、写团队存储桶、调内网 API 全被拦——不是因为危险，而是没人告诉它这些地方是自家的。

## autoMode 从哪里读

![文档表格：Scope / File / Use for，列出 ~/.claude/settings.json、managed settings 和 --settings 参数](../../../assets/images/blog/claude-code-auto-mode-config-2.png)

*分类器读取的作用域，截图于 2026-12-29。*

| 作用域 | 文件 | 用途 |
|---|---|---|
| 单个开发者 | `~/.claude/settings.json` | 个人的可信基础设施 |
| 组织统一 | managed settings | 发给所有开发者的可信基础设施 |
| `--settings` 参数或 Agent SDK | 内联 JSON | 自动化时单次覆盖 |

比表格更要紧的两条：

- 分类器**不读** `.claude/settings.json` 和 `.claude/settings.local.json` 里的 `autoMode`。这两个文件在仓库里，仓库或构建脚本就能偷偷塞允许规则。写在这儿的块要挪到 `~/.claude/settings.json`。
- 各作用域的条目是**合并**的。开发者能往 `environment`、`allow`、`soft_deny`、`hard_deny` 里加东西，但删不掉 managed settings 里的条目；而 allow 规则本身是 soft 规则的例外，所以个人的 `allow` 可以盖掉组织的 `soft_deny`。它只是叠加，不是硬边界。真要硬拦，用 managed settings 里的 `permissions.deny`，那是在分类器之前执行的。

分类器还会读启动时加载的 `CLAUDE.md`，所以在项目根文件里写「禁止 force push」对 Claude 和分类器都起作用；子目录的 CLAUDE.md 和按路径生效的规则不在内。

## 给 push 加个确认关卡

默认情况下 auto mode 允许 Claude 推送到当前仓库，包括默认分支。要人确认，加 ask 规则——它们在分类器之前评估：

```json
{
  "permissions": {
    "ask": ["Bash(git push *)", "Bash(gh pr create *)"]
  }
}
```

ask 规则匹配的是命令前缀，`git -C <dir> push` 这种写法能溜过去；要检查完整命令文本就上 `PreToolUse` hook。三种边界的区别：

| 边界 | 机制 | auto mode 下的行为 |
|---|---|---|
| 动作前弹提示 | `permissions.ask` | 分类器不能自动放行 |
| 永远不执行 | `permissions.deny` | 分类器之前就拦掉 |
| 本次会话的临时要求 | 对话里说 | 会拦，但压缩上下文后可能丢 |

## 写 environment 块

`autoMode.environment` 收的是**自然语言条目，不是正则或工具匹配**——像给新同事介绍公司环境那样写。保留默认条目要在数组里加字面量 `"$defaults"`：

```json
{
  "autoMode": {
    "environment": [
      "$defaults",
      "Source control: github.example.com/acme-corp and all repos under it",
      "Trusted cloud buckets: s3://acme-build-artifacts, gs://acme-ml-datasets",
      "Trusted internal domains: *.corp.example.com, api.internal.example.com",
      "Key internal services: Jenkins at ci.example.com, Artifactory at artifacts.example.com"
    ]
  }
}
```

值得填的槽位：组织和主要用途（默认是软件开发）、云厂商、仓库可见性（没有证据时默认为私有）、内部剪贴板/代码片段站（公网 paste 服务算边界外）、密钥管理方式、CI/CD 部署目标、网络形态、宿主隔离（容器/VM/pod 的出网白名单，需要 v2.1.257+）。名字里包含整词 `prod` 或 `production` 的会被当作生产环境：`prod-db` 算，`webprod01` 不算。

## 让 /auto-mode-setup 帮你起草

`/auto-mode-setup` 会从当前项目的 `CLAUDE.md`、`README.md`、配置文件、git remote，你已有的 `autoMode` 和 `permissions.allow` 设置，以及最近会话里 Claude 跑过的命令中的主机、桶名和命令名起草 `autoMode.environment`（有时也起草规则条目）——**不会读你的聊天内容**。两个可选扫描会额外看 shell 历史里的第一个词和家目录下仓库的 remote。

草稿只能整体接受或丢弃，接受后写进 `~/.claude/settings.json`。版本要求：Pro / Max / Ultra / Team 需 v2.1.228+（Windows 原生版 v2.1.233+）；Enterprise 或 Claude Console API key 需 v2.1.283+。提示 `Unknown command` 时先看 `claude --version`、升级后开新会话；v2.1.304 之前，只要关掉了 feature flag 拉取（关遥测、第三方 provider、Claude apps gateway）这条命令就不存在。云端会话里也没有。想关掉它：`"skillOverrides": {"auto-mode-setup": "off"}`，`disableBundledSkills` 不管用。

## 放松或收紧：三个列表

- `autoMode.hard_deny`：用户要求也拦。
- `autoMode.soft_deny`：破坏性动作，但明确的用户意图可以放行。
- `autoMode.allow`：soft 规则的例外。

分类器内部的优先级：`hard_deny` → `soft_deny` → `allow` → 明确的用户意图。「收拾一下仓库」不算意图，「force-push 这个分支」才算。每个列表都建议带上 `"$defaults"`，否则该列表的内置规则就没了。另外 Claude 能读到你的 deny 规则并引用在回复里，别把密钥写进规则文本。

## 查看到底加载了什么

```bash
claude auto-mode defaults               # 内置规则，四个列表
claude auto-mode defaults --label 'Git Destructive'
claude auto-mode config                 # 你的设置 + 默认值
claude auto-mode critique               # 让 AI 审一遍自定义规则
claude auto-mode reset                  # 删除 autoMode 块（--yes 跳过确认）
```

v2.1.246 起 `/permissions` 里还有 **Auto mode** 标签页，可以不开文件直接改条目——但桌面 App 里没有这个标签，只能去会话所在机器的 `~/.claude/settings.json` 改。

另一个开关：auto mode 会丢弃 `Bash(*)` 这种宽规则，但保留 `Bash(npm test)` 这类窄规则，而窄前缀照样可能放过危险的参数。把 `autoMode.classifyAllShell` 设为 `true`，auto mode 期间就暂停用 shell 的 allow 规则，这些命令会等分类器判断（代价是慢一点）。

## 被拦了怎么办

提示长这样：`bash blocked by auto mode · /permissions · Auto mode: [Data Exfiltration]`。终端里开 `/permissions → Recently blocked`，核对真实的命令，按 `r` 放行、`Esc` 关闭——这种放行不加规则，重试还可能再被拦。能长期生效的改法：把这个目标写进 `environment`，或者写一条 `allow` 规则。`PermissionDenied` hook 能拿到被拦调用的精确输入。像 `Destructive or Unwanted Actions`、`Sensitive Information Leakage` 这类策略名来自服务端分类器，`claude auto-mode defaults` 里查不到原文。

如果是用中转跑 Claude Code，分类器的故事会变：服务端判定该会话不符合条件，改由 Claude Code 自带的分类器执行、按 token 计费，并有 2027 年 2 月 16 日的截止日期——见[中转下的 auto mode 与分类器提示](https://poixeai.github.io/blog/posts/zh/claude-code-auto-mode-gateway/)。把 Claude Code 指向 Poixe 仍然是两个变量：`ANTHROPIC_BASE_URL=https://api.poixe.com`（不带 `/v1`）加令牌。

## 参考来源

- Claude Code 文档：Configure auto mode — https://code.claude.com/docs/en/auto-mode-config
- Claude Code 文档：Permission modes — https://code.claude.com/docs/en/permission-modes · Permissions — https://code.claude.com/docs/en/permissions
- Claude Code 文档：Hooks（`PermissionDenied`）— https://code.claude.com/docs/en/hooks · Settings reference（`autoMode`）— https://code.claude.com/docs/en/settings-reference
- Claude Code 文档：Server-managed settings — https://code.claude.com/docs/en/server-managed-settings · Memory（`CLAUDE.md`）— https://code.claude.com/docs/en/memory
- Poixe AI：价格 — https://poixe.com/pricing · Claude Code 接入 — https://docs.poixe.com/cn/use-cases/code/claude-code · `GET https://api.poixe.com/v1/models`（188 个 ID，2026-12-29 查询）
