---
title: "Claude Code 2.1.352 更新：/code-review --stack、MCP 单参数权限，以及 1 月 5 日的代理路径变更"
pubDatetime: 2026-12-18T10:06:00Z
modDatetime: 2026-12-18T10:06:00Z
description: "Claude Code v2.1.352 于 2026-12-17 发布：/code-review --stack 一次审完整条分支栈，MCP 权限规则可以只匹配某个参数，/fast 扩展到 Google Cloud 上的 Claude 模型；另外代理和自签证书用户要在 2027-01-05 前把规则改到 /v1/messages 前缀。"
tags: [claude-code, release-notes, mcp, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/claude-code-2-1-352-cover.png"
---

![Claude Code v2.1.352 的 GitHub Release 页](../../../assets/images/blog/claude-code-2-1-352-cover.png)

*GitHub 上的 v2.1.352 Release，发布时间 2026-12-17 18:35 UTC。来源：github.com/anthropics/claude-code/releases。*

Anthropic 在 2026 年 12 月 17 日发布了 **Claude Code v2.1.352**（GitHub Release 时间 18:35 UTC），紧跟在 2.1.349、2.1.350、2.1.351 之后。更新的绝大部分是修 Bug，但有四项会直接改变日常用法——其中一项带着截止日期：2027 年 1 月 5 日。

## /code-review --stack：一整条分支栈一次审完

用 stacked branches（Graphite、git-town，或者自己叠的一串分支）的人，以前 `/code-review` 一次只能审一个范围。新参数会把当前分支连同叠在它上面的所有分支一起审，并按分支归类结果：

```bash
/code-review --stack
/code-review --stack --comment
```

加上 `--comment`，每个分支的发现会发到该分支自己的 Pull Request，而不是合并成一条评论。官方 `/code-review` 文档写明它在任何套餐可用、在会话内运行并按套餐用量或 API 计费；`/review` 是它的别名。

![Claude Code 文档的 Review locally with /code-review 页](../../../assets/images/blog/claude-code-2-1-352-2.png)

*Claude Code 文档的 /code-review 页：命令在会话里运行，按套餐用量或 API 计费。来源：code.claude.com，2026-12-18。*

## MCP 权限规则可以只卡一个参数

以前设置文件只能对整个 MCP 工具（或 `mcp__<server>__*` 整个服务器）放行或拒绝。2.1.352 起支持匹配到单个参数：

```json
{
  "permissions": {
    "ask": ["mcp__github__create_pull_request(repo:acme*)"]
  }
}
```

「凡是不在 acme 仓库里的 PR 都要先问我」从此按仓库模式写一行就行，不用把整个 `create_pull_request` 工具都拦下来。

有个文档滞后的小坑：2026-12-18 查到的权限文档仍写着设置文件会跳过带括号的 `mcp__` 规则，要按参数禁只能用 `--disallowedTools`。Release 说明比文档新，升级后建议用 `claude doctor` 或会话启动时的「无效设置」提示确认规则确实被解析了。

## 1 月 5 日的代理路径变更

这一条值得对照自己的网络环境检查。Release 说明原文：

> Changed Pro, Max and Ultra sessions with custom certificate or TLS settings: some model requests now use paths under `/v1/messages/`. Proxy rules should match the `/v1/messages` prefix.
>
> Changed soon (January 5, 2027 or later): all paid subscriptions behind a proxy or custom CA will send some requests to paths under `/v1/messages/`.

也就是说：Pro、Max、Ultra 订阅会话只要配了自定义证书或 TLS 设置，部分模型请求已经开始走到 `/v1/messages/` 下的路径，代理规则要匹配整个 `/v1/messages` 前缀；2027-01-05 起所有走代理或自签 CA 的付费订阅都会如此。公司代理、TLS 审计网关、按 URL 精确匹配的白名单，都该在这之前改好。

用 API Key 接入中转是另一条通道：Claude Code 指向中转时本来就是 `/v1/messages` 请求。Poixe AI 的 Anthropic 端点 base URL 是 `https://api.poixe.com`（不带 `/v1` 后缀），前面如果有中间件，放行整个 `/v1/messages` 前缀即可。

## 2.1.352 的其他改动

- `pluginRedirects` 托管设置：组织可以把用户从某个插件迁到自营市场里审核过的版本，保留启用状态和非敏感选项。
- `/diff` 在一个会话有多个仓库（比如用 `/add-dir` 加的）时分仓库显示标签页，也支持在包含多个仓库的目录里启动的会话。
- `/fast` 扩展到 Google Cloud 上的 Claude 模型（Anthropic 托管），支持 Opus 5.5 和最新的 Fable，Claude Desktop 除外；被拒绝时自动退回标准速度。
- `sandbox.network.allowLocalPorts`：macOS 沙箱内的命令可以连指定的 localhost 端口。
- `OTEL_LOG_TOOL_NAMES`：在 OpenTelemetry 事件里记录 MCP、skill 和插件名称（不含工具输入）。
- `/claude-api` skill 在 Rust 项目里改用 Anthropic Rust SDK，不再建议 cURL。
- `CLAUDE_CONFIG_DIR` 以 `~` 开头时启动会警告，因为它不会被展开。

## 修掉的回归问题

好几条修复指向前面两个补丁，值得升级：2.1.349 引入的 Claude in Chrome 在 `/compact` 后替换正在填写的页面、家目录本身是 git 仓库时 git 命令反复询问信任；2.1.348 在 `CLAUDE_CODE_SHELL` 是包装脚本时输出 `builtin: not found`；2.1.333 在 `X=1; ls` 这类命令上弹出权限询问。另外也修了：npm 更新下载中断导致 Claude Code 起不来、`claude -p` 结果只剩最后一段答案、长会话 transcript 涨到几个 GB 且恢复缓慢。

## 参考来源

- Claude Code v2.1.352 Release（发布时间 2026-12-17 18:35 UTC）：https://github.com/anthropics/claude-code/releases/tag/v2.1.352
- Claude Code CHANGELOG（2.1.352 条目，含 `/v1/messages` 代理说明）：https://github.com/anthropics/claude-code/blob/main/CHANGELOG.md
- Review locally with /code-review：https://code.claude.com/docs/en/code-review-local
- Permissions（MCP 规则、参数匹配）：https://code.claude.com/docs/en/permissions
- Poixe AI Base URL（Anthropic 端点不带 `/v1`）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI Claude Code 接入文档：https://docs.poixe.com/cn/use-cases/code/claude-code
