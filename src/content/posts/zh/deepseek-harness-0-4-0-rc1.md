---
title: "DeepSeek Harness 0.4.0-rc.1 发布：会话全文搜索、辅助模型按任务分开选，以及怎么把 dsh 接到 Poixe（2026）"
pubDatetime: 2026-12-27T12:35:00Z
modDatetime: 2026-12-27T12:35:00Z
description: "DeepSeek Harness 0.4.0-rc.1 于 2026 年 12 月 26 日发布：新增会话全文搜索、按任务配置辅助模型、工作区多目录。0.3.x 升级要改哪些地方、辅助模型默认值带来的数据流向变化，以及把 dsh 接到 OpenAI 兼容网关（以 Poixe 为例）的字段填法。"
tags: [deepseek, ai-agents, agent-harness, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/deepseek-harness-0-4-0-rc1-cover.png"
---

![DeepSeek Harness 的 GitHub 仓库页](../../../assets/images/blog/deepseek-harness-0-4-0-rc1-cover.png)

*2026-12-27 截取的 deepseek-ai/deepseek-harness 仓库页：301k stars、37.9k forks、MIT 许可。*

DeepSeek Harness（`dsh`）在 **2026 年 12 月 26 日 16:14 UTC**（北京时间 27 日 00:14）放出 0.4.0 的首个候选版 `dsh-v0.4.0-rc.1`。它是预发布版，README 写得很直接：「THERE WILL BE COMPATIBILITY-BREAKING CHANGES」。截至 2026 年 12 月 27 日，仓库有 **300,976 stars**，MIT 许可，简介就一句「Everything is a Plugin」。

这个 RC 加了三个用户能看到的功能，还顺带动了一处设置——它决定你的对话内容会被发给哪家、记到谁的账上。

## 0.4.0-rc.1 真正新增的东西

| 功能 | 说明 |
|---|---|
| 会话全文搜索 | 侧边栏能搜会话标题、正文、思考内容和工具调用；同一套索引也接进了模型的搜索工具 |
| 辅助模型按任务配置 | 标题、翻译、时间线报告、自动审查，可以各用各的模型 |
| 工作区多目录 | 一个工作区可以配置多个本地目录 |

启动方式没变：`npx @deepseek-ai/dsh web` 起 Web UI，默认地址 `http://127.0.0.1:3080`，加 `--no-open` 可以不自动开浏览器。

## 升级前要先看懂的：辅助模型默认值

以前标题生成和时间线报告各有一套覆盖项，现在收敛成一个共用默认值：**设置 → 模型 → 辅助模型**，写进配置档 `cordis.patch.yml` 里 `auxiliary-model` 行的 `config.model` 与 `config.reasoningEffort`。

默认值叫 `automatic`。它的含义要读清楚：标题、时间线报告、以及选了「所选模型」的翻译，**优先走登录账号提供的 DeepSeek Flash，其次是 API 密钥的 Flash，最后才是主模型**；只有当候选模型都不在对应提供商的目录里时，任务才退回主模型。

这既是费用问题，也是数据流向问题。官方文档写明：内容可能会被发送到其他提供商并在那里计费；时间线报告还会把对话历史带过去；自动审查默认仍然用主模型。如果辅助模型和主模型落在不同提供商，原有会话日志上传设置仍然生效——把 `session-log-deepseek` 的 `config.enabled` 设为 `false` 就能关掉这份额外上传，任务输入和模型选择不受影响。

按任务单独指定模型也在同一份文件里，官方的迁移示例长这样（把 provider 和 model 换成你自己的）：

```yaml
- id: auxiliary-model-session-title
  config: { model: primary }
- id: auxiliary-model-timeline-report
  config: { model: primary, reasoningEffort: low }
- id: auxiliary-model-translation
  config:
    model: { provider: poixe, model: deepseek-v4-flash }
    reasoningEffort: 'off'
```

改完跑一次 `dsh web --dump-config` 看显式覆盖项：它不打印 schema 默认值，没写 `config.model` 就是请求时按 `automatic` 处理。

## 从 0.3.x 升上来的话

发布说明里列出的变更不止上面三条，容易踩到的：

- **上下文压缩重写了。** 压缩时机推迟，触发时直接生成摘要、完整保留工具结果，并用检查点替换全部已应答历史、引用近期对话。自定义配置要照升级指南改。
- **Cordis 关联服务键名分隔符由 `.` 改为 `:`**，旧写法仍兼容。
- **移除了 `workflow` 与 `Ralph` 工具**，子代理的结构化输出协议也移除，调用方改为读最终回复。
- **PTC 运行时统一为 `scoped-repl`**，其他执行模式配置已弃用。
- **TypeScript 编译器默认调到 7.1**，6 留作旧版回退。
- 写插件的：`agents.create` 取代 `AgentLoop.create`，启动入口改到 `AgentFactory.start`，事件 `agent/request-finish` 取代 `agent/request-error`。

## 把 dsh 接到 Poixe（或任何 OpenAI 兼容网关）

官方文档 https://deepseek-harness.github.io/deepseek-harness/guide/providers 专门有**自定义模型 API** 这一页签，说明是「通过基础 URL、协议和模型连接中转服务、自托管服务器或任何其他兼容 OpenAI、Anthropic、Gemini 的端点」。填四个字段加至少一个模型：

![DeepSeek Harness 设置里的「自定义模型 API」表单](../../../assets/images/blog/deepseek-harness-0-4-0-rc1-2.png)

*dsh 设置里的「自定义模型 API」表单：Provider ID、显示名称、API 协议、Base URL、API 密钥，下面是模型列表。来源：DeepSeek Harness 官方文档，2026-12-27 截取。*

| 字段 | 填 Poixe 的值 |
|---|---|
| Provider ID | `poixe`（小写、字母开头） |
| API 协议 | OpenAI Chat Completions（存为 `openai-completions`） |
| Base URL | `https://api.poixe.com/v1` |
| API 密钥 | 你的 Poixe 令牌 |
| 模型 | `deepseek-v4-flash`（或 `deepseek-v4-pro`） |

「获取可用模型」在两种 OpenAI 协议下都用 Bearer 密钥请求 `GET {baseURL}/models`。2026 年 12 月 27 日查 `https://api.poixe.com/v1/models` 返回 **188 个模型 ID**。探测失败或列表为空都不影响用——文档说手动填模型 ID，效果完全一样。

一个提供商只用一种协议；网关同时提供两种协议就要建两个提供商。Poixe 的 Anthropic Messages 在 `https://api.poixe.com/v1/messages`，认证头是 `X-Api-Key`，而 OpenAI 兼容那一侧用 `Authorization: Bearer`。不想点界面的话，直接写文件（默认 profile 是 `web`，路径 `$DSH_HOME/profiles/web/cordis.patch.yml`）：

```yaml
- id: llm-pi-ai
  config:
    providers:
      poixe:
        apiKeyEnv: POIXE_API_KEY
        api: openai-completions
        baseURL: https://api.poixe.com/v1
        models:
          - id: deepseek-v4-flash
```

### 一个 DeepSeek 专属的坑

`openai-completions` 上，`off` 档留空时什么都不发——这只对「按请求才思考」的模型管用。对于「不明确关掉就一直想」的模型（文档举的例子正是 OpenAI 兼容网关后面的 DeepSeek V4），要加 `compat.thinkingFormat: deepseek`：`off` 会发送 `thinking: {type: disabled}`，其他每个档位在 effort 之外再发 `thinking: {type: enabled}`：

```yaml
        models:
          - id: deepseek-v4-pro
            compat:
              thinkingFormat: deepseek
            reasoningEfforts:
              off:
              high: high
              max: max
```

同一页还有一条网关通用设置：如果中转站拒绝 `max_completion_tokens`，就在提供商上设 `compat.maxTokensField: max_tokens`。

## 辅助任务在 Poixe 上要花多少钱

Poixe 列的是 DeepSeek 官方价，再打 0.8 折；以下是 2026 年 12 月 27 日查询的每百万 token 单价：

| 模型 | 输入（官方 → Poixe） | 缓存（官方 → Poixe） | 输出（官方 → Poixe） |
|---|---|---|---|
| `deepseek-v4-flash` | $0.30 → $0.24 | $0.006 → $0.005 | $1.19 → $0.96 |
| `deepseek-v4-pro` | $1.34 → $1.07 | $0.045 → $0.036 | $4.03 → $3.22 |

标题和翻译默认使用模型支持的最低推理等级，所以辅助模型只要会写短摘要和做分类就够了。同一把 key 下换主对话模型，只需要改 `https://api.poixe.com/v1/chat/completions` 请求里的 `model` 字段。

DeepSeek 把 Harness 定位成开发者预览、迭代很快，所以 0.4.0 这条线会动：在真实工作区上用的，建议锁住 tag；正式版出来前把升级指南再读一遍。

## 参考来源

- DeepSeek Harness 仓库，deepseek-ai/deepseek-harness（301k stars，MIT）：https://github.com/deepseek-ai/deepseek-harness（2026-12-27 查询）
- Release v0.4.0-rc.1，发布于 2026-12-26 16:14 UTC：https://github.com/deepseek-ai/deepseek-harness/releases/tag/dsh-v0.4.0-rc.1
- DeepSeek Harness 文档，「配置模型」（提供商、自定义模型 API、辅助模型、兼容性开关）：https://deepseek-harness.github.io/deepseek-harness/guide/providers
- DeepSeek Harness 升级指南，「Move auxiliary requests to `auxiliary-model`」：https://github.com/deepseek-ai/deepseek-harness/tree/master/docs/upgrade-guide/v0.4.0-alpha.1/auxiliary-models
- Poixe AI，OpenAI Chat Completions 协议：https://docs.poixe.com/cn/api-reference/text-api/openai-completions/overview
- Poixe AI 模型列表（2026-12-27 共 188 个 ID）与价格：https://api.poixe.com/v1/models、https://poixe.com/pricing
