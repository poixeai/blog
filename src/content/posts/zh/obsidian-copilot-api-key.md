---
title: "Obsidian Copilot API Key 配置：BYOK 自定义服务商接 Poixe AI，一把 Key 跑 186 个模型（2026）"
pubDatetime: 2026-12-19T21:11:00Z
modDatetime: 2026-12-19T21:11:00Z
description: "Obsidian Copilot V4 的 API Key 配置教程：Settings → Copilot → BYOK → Add a custom provider，Base URL 填 https://api.poixe.com/v1，模型从 /v1/models 取，Enable CORS 什么时候开，Claude/Codex 标签页为什么不吃这把 Key。2026-12-20 实测。"
tags: [obsidian, copilot, byok, api-key, tutorial, poixe]
draft: false
ogImage: "../../../assets/images/blog/obsidian-copilot-api-key-cover.png"
---

![logancyang/obsidian-copilot 的 GitHub 仓库页](../../../assets/images/blog/obsidian-copilot-api-key-cover.png)

*插件仓库 GitHub 页面（截图，2026-12-20）：AGPL-3.0 协议、8.1k stars、最新版本 4.2.0。*

Copilot for Obsidian 是很多人给 Obsidian 装 AI 面板时选的那个插件。V4 改动挺大：主界面 Copilot Chat 现在跑的是 OpenCode、Claude Code 或 Codex 三个编程 Agent 之一，直接读你的笔记库干活；原来那个对话框留作 Quick Chat 和 Quick Ask。

手里有中转站 Key 的话，真正要看的其实是 **BYOK**。Settings → Copilot → BYOK 里可以加任何 OpenAI 兼容端点，所以「Obsidian Copilot API Key」这一格，填一把 Poixe AI 的 Key 就行：一个 Base URL 后面挂了 186 个模型、官方价 8 折、$5 起充，还有约 106 个模型可以免费跑。下面这版是 2026 年 12 月 20 日对着 Copilot V4（4.2.0）核过的。

## Copilot V4 认哪些模型来源

Copilot 的模型来自四个地方，彼此不串。官方文档这张表说得很清楚：

| 模型来源 | Quick Chat | Copilot Chat |
|---|---|---|
| Copilot 托管模型（需 License） | 支持 | OpenCode |
| 你自己的 API Key 或端点（BYOK） | 支持 | OpenCode（当该服务商在 OpenCode 列表里时） |
| OpenCode 上报的模型 | 不支持 | OpenCode |
| Claude Code 账号 | 不支持 | Claude |
| Codex 账号 | 不支持 | Codex |

填 Key 之前先记住两件事：

- BYOK 的模型会出现在桌面端和手机端的 Quick Chat 里；在 Copilot Chat 里只供 **OpenCode** 这个 Agent 用。Claude 和 Codex 两个标签页读的是各自 CLI 的登录态，不看 BYOK。
- 官方文档原话是「Adding a key does not change the models supplied by Claude Code or Codex」——加 Key 不会改 Claude Code 或 Codex 提供的模型。想让 Claude 标签页也走 Poixe，得去配 Claude Code CLI 本身（见下文），Copilot 会自动继承。

## 把 Poixe AI 加成自定义服务商

![Copilot 官方文档 Bring your own key (BYOK) 一节](../../../assets/images/blog/obsidian-copilot-api-key-2.png)

*Copilot 官方文档：BYOK 五步、状态徽章的含义，以及每个模型列表在哪里单独管理。截图 2026-12-20。*

1. 打开 **Settings → Copilot → BYOK**。
2. 点 **Add a provider**，在最下面选 **Add a custom provider**——不是 Ollama，也不是 LM Studio，那两个是 Self-host 预设。
3. 按下面填：

| 字段 | 填什么 |
|---|---|
| Display name | `Poixe AI` |
| API key | 你的 Poixe Key（`sk-...`） |
| Base URL | `https://api.poixe.com/v1` |
| Enable CORS | 先不开，见下面 CORS 一节 |
| Model ID | 从 `https://api.poixe.com/v1/models` 原样复制，比如 `gpt-6.3-astra`、`claude-opus-5-5`、`kimi-k3` |

4. 点 **Test**，徽章显示 **Verified** 就对了。
5. 勾上要用的模型，**Save**。

最多人卡住的地方是 Base URL 的写法：到 `/v1` 就停，不要结尾斜杠，更不要带 `/chat/completions`——路径是 Copilot 自己拼的。填错了通常不是报鉴权错误，而是模型列表空的。Copilot 靠端点的 `/v1/models` 来发现模型（Poixe 12 月 20 日返回 186 个 id），实在不行也可以手敲模型 ID。

Poixe 的免费聊天模型要在模型名后面加 `:free`，比如 `claude-3-5-haiku-20241022:free`。把这个字符串当成一个 Model ID 加进去，Quick Chat 就能走免费额度；免费桶按天限额，官方说是给测试和联调用的，别拿它跑正式活。

## CORS：从 Obsidian 里打 api.poixe.com 会怎样

文档里有个 **Enable CORS** 开关，并且提醒开了之后回复是整段返回而不是流式。Poixe 对 Obsidian 桌面端来源到底回什么，我们 2026 年 12 月 20 日用 curl 实测了一遍：

| 请求 | 返回 |
|---|---|
| `OPTIONS /v1/chat/completions`，`Origin: app://obsidian.md` | `204`，`access-control-allow-origin: app://obsidian.md`，允许 `authorization,content-type` |
| 同上，`Origin: https://example.com` | `204`，`access-control-allow-origin: https://example.com` |
| 带 `Origin` 但不带 Key 的 `POST` | `400` JSON，响应里仍带 `access-control-allow-origin` |

Poixe 是把请求的 Origin 原样回显，不是维护白名单，所以这个开关可以先不开，流式应该照常。只有一种情况需要打开：**Test** 过了但 Quick Chat 发出消息没反应，此时去服务商对话框里把 Enable CORS 打开，代价是回复不再逐字输出。

## Claude Code 和 Codex 标签页还是用自己的登录

想让 Copilot Chat 里的 **Claude** Agent 也走 Poixe Key，得配 Claude Code CLI 本身——在 CLI 里跑 `/status`，应该能看到 base URL 和凭据。把下面这段放进 `~/.claude/settings.json` 的 `env`，或者直接 export：

```bash
export ANTHROPIC_BASE_URL="https://api.poixe.com"   # Messages 协议不带 /v1
export ANTHROPIC_API_KEY="sk-..."
```

之后 Copilot 在 **Basic → Agents → Claude** 里就会继承 CLI 的认证和模型列表。Codex 同理，在自己的 `config.toml` 里写 `base_url = "https://api.poixe.com/v1"`。两边的 Key 和 Poixe 上是同一把。

## Key 存在哪

服务商 Key 存在这台设备的 **Obsidian Keychain** 里，不写进库里的 `data.json`。文档特意说明这一点，是因为库一同步，Key 就会跟着跑到每台机器上；同步之后凭据留在原设备。要删 Key，在 BYOK 里删掉整个服务商即可。

## 常见问题

| 现象 | 多半是什么原因 |
|---|---|
| 模型列表空、Test 失败 | Base URL 少了 `/v1`、结尾多了斜杠，或者带了 `/chat/completions` |
| 显示 **Invalid key** | 粘贴时 Key 被截断 |
| 显示 **Check failed** | 网络或限流；鼠标悬停看徽章详情，重开 BYOK 重试 |
| Verified 了，但 Quick Chat 发不出去 | 在服务商对话框里打开 **Enable CORS** |
| OpenCode 列表里没有这个模型 | OpenCode 路由不了该服务商，换 Quick Chat 用 |
| Claude / Codex 标签页不认这把 Key | 那两个 Agent 用自己的 CLI 账号，不走 BYOK |

## 参考来源

- [Copilot for Obsidian — Model Sources and BYOK](https://docs.obsidiancopilot.com/llm-providers)（BYOK 五步、`/v1/models` 发现、Enable CORS 说明、Claude/Codex 账号区别；2026-12-20 核对）
- [Copilot for Obsidian — Settings](https://docs.obsidiancopilot.com/settings)（BYOK 字段表、Keychain 存储、「a custom OpenAI-compatible provider must have a Base URL」；2026-12-20 核对）
- [logancyang/obsidian-copilot（GitHub）](https://github.com/logancyang/obsidian-copilot)（AGPL-3.0、8.1k stars、4.2.0 版本；README 里关于免订阅使用和移动端的说明；截图 2026-12-20）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)（186 个模型、8 折、$5 起充；2026-12-20 核对）；[免费模型页](https://poixe.com/products/free)（约 106 个免费、占目录 57%+；2026-12-17 核对）
- 站内相关：[Poixe Base URL 指南](/blog/posts/zh/poixe-base-url-guide/)、[Claude Code API Key 环境变量](/blog/posts/zh/claude-code-api-key-env-var/)、[Codex CLI API Key 配置](/blog/posts/zh/codex-cli-api-key-setup/)、[Warp 自定义推理端点](/blog/posts/zh/warp-custom-inference-endpoint/)
