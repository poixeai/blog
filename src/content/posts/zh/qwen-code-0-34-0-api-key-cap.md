---
title: "Qwen Code 0.34.0 更新了什么：单轮 1000 次工具调用上限、MCP 自动重连，以及 API key 怎么接到自己的中转"
pubDatetime: 2026-12-30T01:15:00Z
modDatetime: 2026-12-30T01:15:00Z
description: "Qwen Code 0.34.0 在 12 月 29 日发布：单轮默认封顶 1000 次工具调用、MCP 断线自动重连、桌面端托盘任务中心。附自定义 OpenAI 兼容中转的 settings.json 写法。"
tags: [qwen-code, api-key, coding-agent, cli]
draft: false
ogImage: "../../../assets/images/blog/qwen-code-0-34-0-cover.png"
---

![Qwen Code v0.34.0 的 GitHub release 页面](../../../assets/images/blog/qwen-code-0-34-0-cover.png)

Qwen Code v0.34.0 在 2026 年 12 月 29 日 01:00 UTC 发布。release 里 55 个新功能、37 个 bug 修复、5 项性能改动、2 条文档更新，标注「No known breaking changes」。仓库是 Apache-2.0，12 月 30 日查看时 31,679 stars。

更新清单大半是桌面端和守护进程的活。真正跟钱包有关的是这一条：单轮现在默认在 1000 次工具调用后停下。

## 单轮 1000 次工具调用上限

两个设置管预算，但含义不同。

| 设置 | 默认值 | 作用 |
|---|---|---|
| `model.maxToolCallsPerTurn` | `1000` | 单个回合（一次模型回复 + 它的工具结果续轮）的硬上限。超过上限的第一个工具调用会让该回合停止。`0` 或负数等于不设上限。子智能体独立计数。守护进程和 ACP 会话按批检查，超限的那一批整个跳过。 |
| `model.maxToolCalls` | `-1`（不限） | 一次运行累计的工具调用预算，成功失败都算。超了中止，退出码 55。可以用 `--max-tool-calls` 覆盖。 |

PR 标题写得很直白：「Cap a turn at 1000 tool calls by default」。文档也把话说清楚了：Qwen Code 不判断模型是不是在循环，想提醒或停掉重复调用的模型，用 tool hook。旧的 `model.loopProtection` 和 `model.skipLoopDetection` 已经被移除、加载时只给一条警告，所以这个每轮上限就是新的兜底。

如果你的长任务是合理地单轮跑超过 1000 次，调高或者设成 `0`；如果是怕它卡在重复调用里烧 key，默认值已经接住了。

## 0.34.0 其它值得看一眼的改动

- **MCP 自动重连（#22461）。** `qwen serve` 和 ACP 会话里丢失的 MCP server 会自动重连，恢复工具并继续事件订阅。
- **Shell 解析漏洞修补（#22821）。** 解析器和 bash 判定不一致的命令，在 Ask Permissions 和 Plan 模式下都要额外审批；Auto 模式改成全文扫描高危命令。以前被误判成只读的换行、反斜杠、紧贴 heredoc 写法不再放过。
- **桌面端托盘任务中心（#22529）。** 显示守护进程状态、活跃任务和最近会话，退出、停止或更新前先检查有没有在跑的东西。
- **自建 Git 引擎（#22789）。** `qwen serve` 里新增独立的 Git 引擎处理分支和远端变更，还能预览、暂存、提交审阅过的改动（#22787）。
- **ACP 扩展（#22746、#22558）。** 会话回退、goal 控制、侧问、会话总结、后台 fork 子智能体；`create_sub_session` 现在可以指定 reasoning effort。
- **守护进程可观测性（#22814）。** 本地访问历史、实时连接和远端访问提醒。
- **CI 友好退出（#22827）。** 单次运行结束时会带结果和退出码。

## 把 Qwen Code 接到自己的 API key 上

`/auth` 一级菜单有五项：Qwen Account with Subscription（OAuth，需要 chat.qwen.ai 的 Plus/Pro 订阅）、QwenCloud、Alibaba ModelStudio、第三方厂商（DeepSeek、Grok、MiniMax、Z.AI、Kimi、Idealab、ModelScope、OpenRouter、Requesty），以及支持 OpenAI / Anthropic / Gemini 兼容接口的 Custom Provider。

配置写在 `~/.qwen/settings.json`。一个最小的 OpenAI 兼容中转条目长这样：

```json
{
  "env": { "POIXE_API_KEY": "sk-..." },
  "modelProviders": {
    "openai": [
      {
        "id": "claude-opus-5-6",
        "name": "Claude Opus 5.6 (中转)",
        "envKey": "POIXE_API_KEY",
        "baseUrl": "https://api.poixe.com/v1"
      }
    ]
  },
  "security": { "auth": { "selectedType": "openai" } },
  "model": { "name": "claude-opus-5-6" }
}
```

文档里四个容易踩的细节：

1. `baseUrl` 填 `/v1` 根路径，不是 `/chat/completions` 全路径，后面的路径 SDK 自己拼。
2. `wireApi` 选 Chat Completions（`openai` 类型的默认值）或 `responses`。只有端点真的实现了 `/v1/responses` 才填 `responses`。
3. 在 `/auth` → Custom Provider 里填完 base URL 和 key，它会先拉一次模型列表（5 秒超时），可以直接勾 ID 不用手打；拉不到就手动输入。
4. 上下文窗口和输入模态是按归一化后的模型 ID 查默认值，不认识的 ID 用通用默认值，在意的话就把 `generationConfig.contextWindowSize` 写死。

中转这边，12 月 30 日实测 `GET https://api.poixe.com/v1/models` 返回 188 个 ID，选择器里够用。几个适合配编程 CLI 的：

| 模型 ID | 说明 |
|---|---|
| `claude-opus-5-6`、`claude-sonnet-5-6` | 长时段的 agentic coding |
| `gpt-6.3-astra`、`gpt-6-luna` | OpenAI 当前的旗舰 |
| `gemini-helium`、`gemini-4-carbon` | Gemini 系列 |
| `kimi-k3`、`deepseek-v4-flash` | 单价更低的选项 |
| `qwen3-coder-480b-a35b-instruct` | 通义自家的编程模型 |

想走 Anthropic 协议的话，认证类型选 `anthropic`，端点填 `https://api.poixe.com`（不带 `/v1`）。价格方面，Poixe 的价格接口里 1,261 个模型条目的 `level_config` 是 0.8，也就是官方价 8 折（2026-12-30 核对）；免费额度按站点口径大约 106 个模型。0.34.0 没有强制迁移的东西，如果你现在的配置能用，唯一会感觉到的行为变化就是这个工具调用上限。

## 参考来源

- [Qwen Code v0.34.0 release](https://github.com/QwenLM/qwen-code/releases/tag/v0.34.0)
- [Qwen Code Model Providers 文档](https://github.com/QwenLM/qwen-code/blob/main/docs/users/configuration/model-providers.md)
- [Qwen Code settings 参考](https://github.com/QwenLM/qwen-code/blob/main/docs/users/configuration/settings.md)
- [Qwen Code 认证文档](https://github.com/QwenLM/qwen-code/blob/main/docs/users/configuration/auth.md)
- [QwenLM/qwen-code 仓库](https://github.com/QwenLM/qwen-code)
- [Poixe AI 模型列表接口](https://api.poixe.com/v1/models)
- [Poixe AI 价格页](https://poixe.com/pricing)
