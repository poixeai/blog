---
title: "OpenAI Agents API 预置三个工程 Agent：代码审查、CI 排错、安全审查，怎么用、多少钱、有哪些坑（2026 年 12 月）"
pubDatetime: 2026-12-24T08:30:00Z
modDatetime: 2026-12-24T08:30:00Z
description: "OpenAI 在 2026 年 12 月 23 日给 Agents API 公测加了三个预置 agent：openai-code-review-v1、openai-ci-v1、openai-security-v1，自带模型、提示词和只读 GitHub 工具，取自 OpenAI 内部的 PR 和 CI 工具链。本文整理 agent ID、每个要传什么输入、GitHub token 权限、计费规则、五个文档承认的限制，以及为什么中转站的 key 跑不了它们。"
tags: [openai, agents-api, code-review, ci, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openai-agents-api-prebuilt-agents-cover.png"
---

![OpenAI Developers 文档里 Code review agent 的官方卡片图](../../../assets/images/blog/openai-agents-api-prebuilt-agents-cover.png)

*OpenAI 官方文档给预置代码审查 agent 配的卡片图，与另外两个预置 agent 一同在 2026 年 12 月 23 日上线。*

OpenAI 在 **2026 年 12 月 23 日**给 Agents API 公测加了三个预置 agent：PR 代码审查、CI 排错、安全审查。每个都自带模型、指令和只读 GitHub 工具，文档说它们取自「OpenAI 内部工具和 agent 用于 PR 与 CI 的很多提示词、skill 和配置」。翻译一下：这是 OpenAI 自己工程团队在用的 agent，现在当模板卖给你——建一个 session，塞进一个 PR 或一次失败的 GitHub Actions 运行，拿回一份 Markdown 报告。

## 三个 agent 一览

| Agent | Agent ID | `input` 里传什么 | GitHub 只读权限 | 需要知道的默认值 |
|---|---|---|---|---|
| 代码审查 | `openai-code-review-v1` | PR URL、`base_tip`、`head`、`merge_base`（完整 SHA）和 `changed_files` | Contents、Pull requests | subagent 默认关闭 |
| CI 排错 | `openai-ci-v1` | 仓库 `OWNER/REPO` 和 GitHub Actions 的 run ID | Contents、Actions | 推理强度默认 `"high"`，subagent 默认关闭 |
| 安全审查 | `openai-security-v1` | 仓库、PR 号、merge-base 与 head 的 SHA、diff 本身，以及允许读的路径 | 只有 Contents | subagent 默认关闭 |

三个都写在 [Prebuilt agents](https://developers.openai.com/api/docs/guides/agents-api/configuration#start-with-a-prebuilt-agent) 一节，默认不开沙箱（`environment: {"type": "none"}`），通过存在 **vault** 里的凭据访问 GitHub——文档指向只读 MCP 服务 `https://api.githubcopilot.com/mcp/readonly`，所以 agent 只能读，不能 push、评论或合并。

## 一次 session 怎么跑

三个 agent 流程一样，见[代码审查](https://developers.openai.com/api/docs/guides/agents-api/prebuilt-agents/code-review)和 [CI 排错](https://developers.openai.com/api/docs/guides/agents-api/prebuilt-agents/ci-diagnosis)文档：

1. 建一个 fine-grained GitHub token，给到 Contents 加 Pull requests（代码审查）、Contents 加 Actions（CI 排错）、或只要 Contents（安全审查）的**读**权限。和服务端的 `OPENAI_API_KEY` 一起设成 `GITHUB_TOKEN`。
2. 建一个 vault，把 token 作为凭据存到上面那个 MCP URL 下。
3. 调 `client.beta.agents.sessions.create({ agent_id, environment: { type: "none" }, vault_ids: [...], input })`。
4. 轮询 `GET /v1/agents/sessions/{session_id}/turns` 直到这一轮 completed、failed 或 cancelled，再读 `GET /v1/agents/sessions/{session_id}/items`，报告在最后一条 assistant 消息里。

Quickstart 里有两个容易漏的要求：API key 需要有 `api.agents.read` 和 `api.agents.write` 权限做会话操作，再加 `api.responses.write` 做模型推理；`OpenAI-Beta: agents=v1` 这个头由 SDK 自动带上，自己手写 HTTP 请求就得自己加。

![OpenAI 文档的 Security review agent 页面，展示 GitHub token 步骤和 vault 代码](../../../assets/images/blog/openai-agents-api-prebuilt-agents-2.png)

*[Security review agent](https://developers.openai.com/api/docs/guides/agents-api/prebuilt-agents/security-review) 文档页：fine-grained token 只要 Contents 读权限，先存进 vault 再开会话。*

## 文档自己承认的五个坑

- **安全审查 agent 自己拿不到 diff。** 它只有一个 GitHub 工具 `get_file_contents`，能读 merge-base 和 head 两个提交下的文件，但拉不了 PR diff。你得把 diff 和允许读的路径清单一起塞进 `input`；如果某个策略文件不在清单里，报告会标「缺证据」而不是自己去查。
- **CI 排错 agent 不能重跑任务、不能改代码。** 它读日志、找第一个相关报错、对比之前相似条件下的运行；被跳过的测试或缓存命中不算通过，一次成功重试也不能证明是 flaky。GitHub 重跑时 run ID 不变，所以它会先复查 attempt 和 commit SHA 再出报告——两者变了就得重新诊断。
- **代码审查在快照变化时会停。** 审查前后都会去 GitHub 校验 base tip、head 提交和文件数，中途有变就放弃报告，得刷新 PR 信息重来。
- **预置 agent 的配置改不了。** 覆盖要写在 session 上、跟 `agent_id` 一起传：`agent.instructions` 直接替换预置提示词，`agent.tools` 替换整个工具列表（包括 GitHub 工具），`agent.model` 换模型。想「在原始提示词后面补一句」而不覆盖，只能写进 `input`。
- **subagent 默认关，开起来要花 token。** 设 `agent.multi_agent.enabled: true` 加 `max_concurrent_subagents: 2`，可以让一个 subagent 查调用方、另一个查测试，但这部分 token 另算。想要第二次独立审查，是另开一个 session，不是开 subagent。

## 多少钱

[Agents API 定价](https://developers.openai.com/api/docs/guides/agents-api)写得很短：模型用量按所选模型的 API 价格计费，OpenAI 自己的工具按标准价，托管沙箱按标准容器价。预置 agent 默认不开沙箱、只用只读 GitHub 工具，所以账单基本就是 token——一次中等 PR 的审查，或者在 CI 排错里用默认 `high` 推理强度，不是一次请求，而是一整个 session 的拉日志和对比。文档另外给了可观测性章节，能看 token 用量和 prompt 缓存命中了多少。

## 用中转站跑行不行？不行，实测 404

这些 agent 不是普通的 Chat Completions 调用，OpenAI 兼容中转站不提供这套接口。2026 年 12 月 24 日实测：`POST https://api.poixe.com/v1/agents/sessions` 返回 `404 page not found`，和一个故意写错的路径返回一样；而 `/v1/chat/completions` 和 `/v1/responses` 都返回了 key 错误（说明路由存在）。想用 `openai-code-review-v1`，需要带 `api.agents.*` 权限的 OpenAI Platform key。

但这不代表中转站干不了同一件事。Poixe 在 2026 年 12 月 24 日的 `/v1/models` 有 **188 个模型**，官方价 × 0.8，$5 起充；这套 agent 干的活——拉 diff、读上下文、按影响排问题——你完全可以自己在 Chat Completions 或 Responses 端点上写工具循环，模型随便挑。代价是 OpenAI 这里白送的提示词和编排你得自己写，除非你本来就想要自定义工具或非 OpenAI 的模型，否则不划算。

## 参考来源

- OpenAI Developers：[Agents API — Configuring Agents（Start with a prebuilt agent）](https://developers.openai.com/api/docs/guides/agents-api/configuration)、[Code review agent](https://developers.openai.com/api/docs/guides/agents-api/prebuilt-agents/code-review)、[CI diagnosis agent](https://developers.openai.com/api/docs/guides/agents-api/prebuilt-agents/ci-diagnosis)、[Security review agent](https://developers.openai.com/api/docs/guides/agents-api/prebuilt-agents/security-review)、[Agents API 概览与定价](https://developers.openai.com/api/docs/guides/agents-api)、[Quickstart](https://developers.openai.com/api/docs/guides/agents-api/quickstart)（2026-12-24 读取）
- OpenAI Developers，[Changelog](https://developers.openai.com/api/docs/changelog) 中 Agents API 公测条目；预置 agent 三个页面本身没有发布日期
- 12 月 23 日上线的第三方报道：[Midnight AI](https://www.midnightai.dev/2026/12/openai-agents-api-prebuilt-agents.html)、[Aileron Daily](https://ailerondaily.com/openai-adds-three-prebuilt-agents-to-its-agents-api-beta-that-review-pull-requests-diagnose-failed-tests-and-check-code-for-security-problems)、[AI Model Tracker](https://aimodeltracker.com/article/openai-ships-prebuilt-code-review-agent-0e4be0b7)
- Poixe AI：`GET https://api.poixe.com/v1/models`（188 个 ID）与 `POST https://api.poixe.com/v1/agents/sessions`（404），2026-12-24 实测；[价格页](https://poixe.com/pricing)
- 站内相关：[Anthropic 兼容端点](/blog/posts/zh/anthropic-compatible-api-endpoint/)、[2026 年 AI 代码审查价格](/blog/posts/zh/ai-code-review-pricing-2026/)
