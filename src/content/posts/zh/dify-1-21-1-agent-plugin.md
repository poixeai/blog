---
title: "Dify 1.21.1 接入 Claude Code / Codex：difyctl 插件、MCP OAuth 授权、自建升级坑（2026）"
pubDatetime: 2026-12-25T18:10:00Z
modDatetime: 2026-12-25T18:10:00Z
description: "Dify 1.21.1 新增 beta 插件，让 Claude Code 或 Codex 自己装 difyctl、浏览器免密登录工作区，然后建应用、跑测试、确认后发布；同时给 MCP 客户端加了按 Agent 的只读/读写授权。附安装命令、登录与 CI 写法，以及自建版升级会踩的 4 个坑。"
tags: [dify, claude-code, codex, mcp, openapi, 自建部署]
draft: false
ogImage: "../../../assets/images/blog/dify-1-21-1-agent-plugin-cover.png"
---

![Dify 1.21.1 GitHub release 页面](../../../assets/images/blog/dify-1-21-1-agent-plugin-cover.png)

*[Dify 1.21.1](https://github.com/langgenius/dify/releases/tag/1.21.1) 的 GitHub 发布页，2026 年 12 月 25 日发布：标题就是「用 Claude Code 或 Codex 构建和测试应用」。*

Dify 1.21.1 在 12 月 25 日（UTC 04:20）发布。这版不是模型功能更新，而是集成向更新：最值得看的是一个 beta 插件——让 Claude Code 或 Codex 自己安装 `difyctl`、登录你的工作区，然后在终端里把一个 Workflow / Chatflow 应用从想法做到发布，全程不用打开控制台。同版本还给 MCP 客户端加了按 Agent 的权限控制，以及画布上的 Point and Talk 编辑。

## 插件到底能干什么

插件在 Dify 仓库的 `connectors/agent-plugin`，底层是官方 CLI [`difyctl`](https://github.com/langgenius/dify/tree/main/cli)，走服务端的官方 API（`/openapi/v1`）。五个斜杠命令：

![agent-plugin README 里的命令表](../../../assets/images/blog/dify-1-21-1-agent-plugin-2.png)

*插件 README：`/dify:setup`、`/dify:new-app <description>`、`/dify:connect-app`、`/dify:doctor`、`/dify:logout`。*

| 命令 | 作用 |
|---|---|
| `/dify:setup` | 装插件测试过的 `difyctl`、检查服务器、弹浏览器授权登录、选工作区 |
| `/dify:new-app <描述>` | 先出 spec 问你缺的信息，再建应用、跑草稿测试，你点头才发布并给链接 |
| `/dify:connect-app` | 把已发布的 Dify 应用通过它自带的 MCP server 变成 Claude Code 可调用的工具 |
| `/dify:doctor` | 一份体检报告：difyctl、服务器、登录、工作区、模型，缺什么怎么补 |
| `/dify:logout` | 退出登录（终端里的 `difyctl` 一起退，两者共用一份登录） |

每个应用的工作文件（`spec.md`、`plan.md`、`app.yml`）会落在当前目录的 `difyctl/<app-slug>/`，方案留在你的仓库里，而不是只在聊天窗口。

## 安装

Claude Code 里：

```text
/plugin marketplace add langgenius/dify --sparse .claude-plugin
/plugin install dify@dify-plugins
/reload-plugins
```

或者命令行：`claude plugin marketplace add langgenius/dify --sparse .claude-plugin`，再 `claude plugin install dify@dify-plugins`。`--sparse` 别省，不加会把整个 Dify 仓库克隆下来。

Codex：

```bash
codex plugin marketplace add langgenius/dify --sparse .agents/plugins
codex plugin add dify@dify-plugins
codex plugin list
```

Claude Code 不会自动更新第三方 marketplace，要 `claude plugin marketplace update dify-plugins` + `claude plugin update dify@dify-plugins`，或在 `/plugin` 里给 `dify-plugins` 开自动更新。插件版本跟着它安装的 `difyctl` 所属 release 走（`1.21.1+1` 是发布后补丁）。

几个硬门槛（README 原文）：Claude Code / Codex 必须跑在**你自己的电脑上**——云端会话是远程沙箱，看不到本机的 difyctl、登录态和 Dify，插件用不了；Python 3.8+；Dify 需要有官方 API，即 Dify Cloud、自建 1.20 及以上，或 1.19 且开了 `OPENAPI_ENABLED=true`。二进制默认落在 `~/.local/bin`（Windows 是 `%LOCALAPPDATA%\difyctl\bin`）。

## 登录、CI，以及 token 存在哪

跑一次 `/dify:setup`，浏览器里点一次设备码授权就完事。token 默认进系统 keychain，由 difyctl 管；Linux 没有 DBus 会话时 keychain 只能撑到会话结束，difyctl 会退到配置目录下的 `tokens.yml`（配置目录是 `~/.config/difyctl/`）。CI 或无头机器上干脆不登录：

```bash
export DIFY_SERVER=https://dify.example.com
export DIFY_TOKEN=<Dify 账号页面的 personal access token>
```

用 `DIFY_CONFIG_DIR` 的话每次调用都要带上。直接敲 `difyctl login` 必须给 `--server`，它没有默认服务器。

## MCP OAuth：每个 Agent 能做什么，你说了算

1.21.1 之前，MCP 客户端连 `/openapi/v1/mcp` 基本是全有全无。现在 Dify 的 MCP server 统一走一套 OAuth 登录，在 **Account → Agent access via MCP** 里能看到登进来的 Agent、断开某个、并给它当前工作区或所有工作区的只读 / 读写权限。你自己的权限仍然生效；能泄露密钥的操作（比如导出 DSL）必须读写权限。

自建版本同步加的开关：`OAUTH_REFRESH_TOKEN_IDLE_DAYS`（默认 30 天，1–365）、`OAUTH_DYNAMIC_CLIENT_REGISTRATION_ENABLED`（关掉也会挡住之前注册的动态客户端）、`OAUTH_CLIENT_REGISTRATION_RATE_LIMIT_PER_IP_PER_HOUR` / `..._PER_HOUR`（20 / 400）、`DEVICE_FLOW_RATE_LIMIT_PER_IP_PER_HOUR`（60）、`OAUTH_CLIENT_METADATA_ALLOWED_HOSTS` 和过期 token 清理项。MCP 登录依赖 `OPENAPI_ENABLED`、`ENABLE_OAUTH_BEARER`、`OPENAPI_MCP_ENABLED`（默认都开）；挂在反向代理后面时，要把 `/openapi/` 以及 `/.well-known/oauth-protected-resource`、`/.well-known/oauth-authorization-server` 前缀都转发到 API，自带的 nginx 已经配好。

## 自建版升级会踩的坑

- **Web 前端改成 Vite SPA**（React Router v8 + Hono）。自定义 Web 部署要把 Next.js / vinext 的启动脚本换成 `pnpm -C web run build` 和 `pnpm -C web run start`，保留 `NEXT_PUBLIC_*`（包括 `NEXT_PUBLIC_BASE_PATH`），并且 `.env*` 里的 `${VAR}` 要自己先解析——生产服务器是按字面读的。
- **先升 resume workers，回滚时最后再退它们**。Graphon 0.10.0 在运行暂停时写 v4 检查点，1.21.0 的 worker 读不了 v4；升级组件保存暂停之前，必须先排空旧消费者。
- **社区版去掉了 KnowledgeFS 的 Compose profile**（`knowledge-fs`、`knowledge-fs-celery`、`knowledge-fs-unstructured`）；标准知识库和 Unstructured 还在。
- **已发布应用的 OpenAPI 流**不再包含节点 / 循环 / 迭代的输入输出和 token 用量，也不再有注释回复；`stop_task` 找不到回复或回复属于别人时返回 404；`invite_url` 可能为 null。
- 另外还有 6 个 Alembic 迁移（head 从 `b7e4c9a21f58` 到 `f4073687493a`）、插件 daemon 要用 `0.6.17-local`、`transformers>=5.25.0`（CVE-2026-145808 / CVE-2026-80047），以及 `hiredis` 3.5.0 修掉长跑 Celery worker 的 Redis RESP3 内存泄漏。

另一个主角是 **Point and Talk**：在 Workflow / Chatflow 里点星星图标，点某个节点或空白处，打字或按住说话就能改画布草稿，支持 Undo。自建不想要可以设 `WORKFLOW_POINT_AND_TALK_ENABLED=false` 关掉。

## 中转站放在哪一层

`/dify:new-app` 用的是「工作区里的真实模型」，所以让 Agent 动手之前，工作区的模型供应商得先配好。接 Poixe AI 这类中转站，用的还是 Dify 的 **OpenAI-API-compatible** 插件：LLM 填 `https://api.poixe.com/v1`（Embedding、Rerank、STT、TTS 填裸域名，因为 Dify 自己会拼版本号），模型名照抄 `/v1/models` 里的连字符 ID（12 月 25 日查到 188 个），官方价 8 折、$5 起充。之前那篇 [Dify 接中转配置](/blog/posts/zh/dify-openai-compatible/) 里提的两点仍然成立：模型上下文长度要手动填（默认 4096 会把长提示词悄悄截断），主域名走 Cloudflare 有 120 秒强制超时；另外记得在 **Default Models** 里把系统推理、Embedding 模型设上，空着会让对应节点直接报错。

## 参考来源

- Dify 1.21.1 Release Notes — https://github.com/langgenius/dify/releases/tag/1.21.1 （发布时间 2026-12-25T04:20:58Z）
- Agent plugin README（Dify for Claude Code and Codex）— https://github.com/langgenius/dify/blob/1.21.1/connectors/agent-plugin/README.md
- difyctl CLI README — https://github.com/langgenius/dify/blob/1.21.1/cli/README.md
- Dify 1.21.0 发布说明（升级路径）— https://github.com/langgenius/dify/releases/tag/1.21.0
- Poixe AI 模型列表 — https://api.poixe.com/v1/models
- Poixe AI 文档 Base URL — https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 价格 — https://poixe.com/pricing
