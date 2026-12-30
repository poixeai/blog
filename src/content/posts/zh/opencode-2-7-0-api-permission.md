---
title: "OpenCode 2.7.0：Code Mode 脚本可直接调 opencode:///api，webfetch 工具下线，新增 opencode_api 权限（2026-12）"
pubDatetime: 2026-12-30T18:20:00Z
modDatetime: 2026-12-30T18:20:00Z
description: "OpenCode v2.7.0 于 2026 年 12 月 29 日发布。Code Mode 脚本现在可以用 fetch(\"opencode:///api/...\") 调白名单里的 OpenCode API 路由，守卫它的不再是我们熟悉的 shell 规则，而是新权限 opencode_api；独立的 webfetch 工具被移除，网页抓取改走 Code Mode 里的 fetch()。自定义 agent 会坏在哪、要补哪条配置、以及另外几处值得注意的变化。"
tags: [opencode, coding-agents, api-gateway, release]
draft: false
ogImage: "../../../assets/images/blog/opencode-2-7-0-api-permission-cover.png"
---

![OpenCode v2.7.0 GitHub Release 页面，Highlight 里是 Code Mode 调 API 与 opencode_api 权限](../../../assets/images/blog/opencode-2-7-0-api-permission-cover.png)

*`anomalyco/opencode` 的 v2.7.0 Release 页面截图（2026-12-31）：发布时间 2026-12-29T08:51Z，标记 Latest。*

**OpenCode v2.7.0** 在 **2026 年 12 月 29 日**发布，这次改动基本围绕 Agent 自己的 API 面：Code Mode 脚本现在可以用 `fetch("opencode:///api/...")` 调白名单里的 OpenCode API 路由；守门的权限不再是 `shell` 规则，而是一个新 action **`opencode_api`**；独立的 `webfetch` 工具被删掉，网页抓取搬进 Code Mode 的 `fetch()`。

默认权限下使用的人基本无感；跑锁死权限的自定义 agent、或者限制了 `shell` 的人，这是一次配置迁移。

## 一张表看完改动

| 方面 | 2.7.0 里的变化 |
|---|---|
| 脚本调 OpenCode API | Code Mode 里 `fetch("opencode:///api/...")`，只放白名单路由 |
| 对应权限 | `opencode_api`（取代 `opencode api` CLI 的 `shell` 规则） |
| 内置 `plan` agent | 默认拒绝 `opencode_api` |
| 网页抓取 | 独立 `webfetch` 工具移除，改走 Code Mode 的 `fetch()`，仍受 `webfetch` 权限管辖 |
| `explore` agent | 默认允许 `execute` |
| 实验开关 | `subagent_join`、`codemode_shell_timeout`、`opencode_api`、`compaction_jobs`、`litellm_gateways` 永久开启 |
| 自定义 provider 请求头 | 现在会覆盖默认的 auth 与 `content-type` 头 |
| `opencode api` CLI | stdout 不是 TTY 时不再补末尾换行 |

## 底下的 `opencode api` 命令

`opencode api` 不是新东西，CLI 文档里写的是「向运行中的服务器发一个请求」，有四种用法示例：

```bash
opencode api GET /api/session
opencode api session.list --param limit=10
opencode api session.create --data '{"title": "New session"}'
opencode api GET /api/session -H "accept: application/json"
```

2.7.0 加的是第二条路：Code Mode 脚本不用起 CLI，直接向同一个服务器要数据。Release 说明里写，哪些路由可调由 Code Mode 实现里的白名单决定，且保存过的批准是按**具体路由模式**匹配的，不是一个大而全的「允许调 API」开关。

## 权限改动：哪里会让旧配置失效

2.7.0 的升级说明写得很具体：

- `opencode://` 请求用 **`opencode_api`**（举例 `POST /api/session`），**不再走 `opencode api` 的 `shell` 规则**。以前为 CLI 写的 `opencode api *` 之类 `shell` 规则，不再覆盖 Code Mode 这条路。
- 目标是其他目录的请求，会再过一道 **`external_directory`**。
- 保存的批准按**具体路由模式**匹配。
- 内置 `plan` agent **默认拒绝 `opencode_api`**，所以 plan 模式不配置就调不了 API。

v2 权限格式是一个有序数组，**最后匹配的规则生效**；V2 还改了 V1 的字段名（`permission` → `permissions`、`bash` → `shell`、`task` → `subagent`）。文档里的规则形状：

```jsonc
{
  "$schema": "https://opencode.ai/config.json",
  "permissions": [
    { "action": "shell", "resource": "*", "effect": "ask" },
    { "action": "opencode_api", "resource": "*", "effect": "ask" }
  ]
}
```

一个提醒：截至 2026-12-31，权限文档页的动作列表里还没有出现 `opencode_api`，这个 action 名来自 2.7.0 的 Release 说明。落配置前先用 `opencode api --help` 或 Release 页确认资源匹配方式（文档写的是整值通配，只支持 `*` 和 `?`）。

![OpenCode 权限文档：v2 的 permissions 数组，字段为 action、resource、effect](../../../assets/images/blog/opencode-2-7-0-api-permission-2.png)

*OpenCode 权限文档截图（2026-12-31）：v2 用 `permissions` 加有序的 `action` / `resource` / `effect` 规则，并明确警告 V1 的 `permission`、`bash`、`task` 写法不再适用。*

## `webfetch` 下线，自定义 agent 先去改权限

这是最容易踩的一条。2.7.0 之前 `webfetch` 是独立工具；现在抓网页走 Code Mode 里的 `fetch()`，仍然受 `webfetch` 权限管辖。升级说明还点出了连带影响：内置 `explore` 现在默认允许 `execute`，但**默认拒绝 `execute` 的自定义 agent 需要自己放开，才能直接抓 URL**。

所以升级自定义 agent 后检查两件事：允不允许 `execute`（Code Mode 本身要它），以及要访问的 URL 允不允许 `webfetch`。

## 可以不用再写的开关

五个实验开关转正，永久开启：`subagent_join`、`codemode_shell_timeout`、`opencode_api`、`compaction_jobs`、`litellm_gateways`。配置里残留的 `experimental.<flag>` 会被忽略，Release 特别提醒以前设成 `false` 的退出开关**不再生效**——如果你关过 compaction jobs 或 LiteLLM 网关集成，升级后它们会悄悄回来，不会报错。

另外两个和走中转有关的细节：**自定义 provider / model 的 `headers` 现在会覆盖默认的 auth 和 `content-type` 头**（网关要求用自定义头而不是 `Authorization` 时有用了）；OpenCode 现在可以同时连接**多个具名 LiteLLM 网关**，各自独立登录和模型目录。

## 怎么升级

```bash
opencode --version          # 先确认当前版本
opencode upgrade            # 升到最新
opencode upgrade 2.7.0      # 锁定版本
```

`opencode upgrade` 支持指定版本和包管理器（文档示例里有 `--method bun`）。仓库 `anomalyco/opencode` 在 2026-12-31 显示 **237,937 star**，2.7.0 是最新的正式 tag，近期其余 tag 都是 `cli-rs` 预览版。

## 几个坑

- **plan 模式调不了 API。** 内置 `plan` agent 默认拒绝 `opencode_api`，要放行得显式加规则。
- **`shell` 规则不再覆盖 `opencode api`。** 只读的 shell 策略拦不住脚本通过 `opencode://` 调同一批路由，限制 `shell` 的地方补一条 `opencode_api` 规则。
- **实验开关的 `false` 被忽略。** 升级前用 `experimental.*: false` 关掉的功能会重新打开。
- **`cli-rs` 是另一条线。** preview.8 / 9 / 10 不属于 2.7.0 这一次发布，说明也不覆盖它们。
- **项目 ID 变了。** 大小写混用的 remote 或 userless SCP remote，现在归并到同一个 project ID；OpenCode 会自动迁移会话、自动化、已保存权限和本地产物，但没升级的另一台机器会看到不同的项目。

## 参考来源

- GitHub Release，OpenCode v2.7.0（发布于 2026-12-29T08:51:22Z，2026-12-31 查）：https://github.com/anomalyco/opencode/releases/tag/v2.7.0
- GitHub API，`anomalyco/opencode` 仓库信息（237,937 star，2026-12-31）：https://api.github.com/repos/anomalyco/opencode
- OpenCode 文档，Permissions（v2 规则、动作、优先级，2026-12-31 查）：https://opencode.ai/docs/permissions/
- OpenCode 文档，CLI commands（`opencode api`、`opencode upgrade`、`opencode service`，2026-12-31 查）：https://opencode.ai/docs/cli/commands/
- OpenCode 文档，CLI 概览（共享后台服务器、`--standalone`、`--server`）：https://opencode.ai/docs/cli/
- Poixe AI `/v1/models`（188 个 ID，2026-12-31），自定义 provider 接入用：https://api.poixe.com/v1/models
