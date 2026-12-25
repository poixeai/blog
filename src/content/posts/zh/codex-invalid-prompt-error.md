---
title: "Codex CLI 报错 invalid_prompt：连「Reply only with OK」都被判违规，7 个办法和 API Key 这条备用路（2026 年 12 月）"
pubDatetime: 2026-12-25T08:30:00Z
modDatetime: 2026-12-25T08:30:00Z
description: "2026 年 12 月 24 日起，Codex CLI 和 Codex 桌面版对新老账号都开始报 invalid_prompt：your prompt was flagged as potentially violating our usage policy。换新会话、重登、换网络都没用，GPT-6 全家阵亡而 GPT-5.6 正常。这里整理 GitHub 上一天的 issue、大家做的隔离测试、7 个真能用的绕法，以及我们在 api.poixe.com 上实测的 API Key 路线。"
tags: [codex, openai, troubleshooting, api-gateway, cli]
draft: false
ogImage: "../../../assets/images/blog/codex-invalid-prompt-error-cover.png"
---

![GitHub issue openai/codex#70437：无害提示词被 invalid_prompt 拒绝，2026-12-25 截图](../../../assets/images/blog/codex-invalid-prompt-error-cover.png)

*openai/codex issue #70437，2026 年 12 月 24 日提交：`Reply only with OK` 被判违规。*

如果你在 12 月 24 日或 25 日打开 Codex 看到这句，不是你写错了什么：

> Invalid prompt: your prompt was flagged as potentially violating our usage policy. Please try again with a different prompt: https://platform.openai.com/docs/guides/reasoning#advice-on-prompting

字面看着像「你的 prompt 被内容审核拦了」，但 issue 里的证据表明不是：同一个账号、同一个会话里，GPT-6 全家失败，GPT-5.6 正常回答；新建空白会话只输入 `hi`，照样被拦。

## 到底发生了什么

三件事最关键：

- Codex 把这次失败记成 `codex_error_info: "invalid_prompt"`，而且请求是**在回合开始之后**失败的。一位 Windows 用户追到日志：WebSocket warmup 约 40ms 成功，回合进入 `response.in_progress`，大约 1.8 秒后返回 `invalid_prompt`。
- 它跟着**模型**走，不跟 prompt 走。用只放了 `auth.json` 的干净 `CODEX_HOME`（没有 `config.toml`、插件、skills、MCP、memories、`AGENTS.md`）、空工作目录、`hi`/`1+1=?` 这种提示词测试：`gpt-6.3-astra`、`gpt-6.2-sol`、`gpt-6.1-sol`、`gpt-6-luna` 全失败；同账号下 `gpt-5.6-luna`、`gpt-5.6-sol`、`gpt-reserve` 返回 `2` 或 `OK`。把系统指令换成五个词的 `You are a helpful assistant.` 也没变化。
- 本地因素全部被排除：退出重登没用、换代理出口没用、干净配置目录没用、`codex doctor` 的连通性检查（Responses WebSocket 返回 HTTP 101）全过，同一个账号网页版 chatgpt.com 也正常。用户自己的判断是服务端误判或账号/模型路由限制——这是从日志推出来的，OpenAI 并没有发声明。

![openai/codex 仓库里搜索这句报错的 GitHub 结果，2026-12-25 截图](../../../assets/images/blog/codex-invalid-prompt-error-2.png)

*2026-12-25 在 GitHub 搜这句报错：openai/codex 里有 83 个 issue 含这句话，58 个提到 invalid_prompt。*

规模：12 月 25 日在 `openai/codex` 里搜，含这句报错文本的 issue **83 个**，提到 `invalid_prompt` 的 **58 个**，最早能追到 #45339、#51242、#60583、#60788。新变化是集中爆发：#69987（12 月 22 日）、#70437（12 月 24 日 01:17 UTC）、#70486（12 月 24 日 07:29 UTC，GPT-6.3 Astra）、#70685（12 月 25 日 06:28 UTC，GPT-6.3、6.2 三个型号，三条会话 8 次失败）。#70437 的作者从 23 日 15:00 UTC 还能用，到 24 日 02:40 UTC 全军覆没。

## 为什么 12 月这波更难受

过去 issue 里的万能答案是「换回 GPT-5.6 Sol」。这条路正在关掉。OpenAI 的 Codex 模型文档写明：GPT-5.6 Sol 和 GPT-5.6 Terra **2026 年 12 月 2 日**已从大多数用户的模型选择器里移除，**12 月 23 日**起 Codex 会在你下次发消息时自动把受影响的会话切走——GPT-5.6 Sol → GPT-6.2 Sol，GPT-5.6 Terra → GPT-6.1 Terra。还有权限的账号（文档写的例外是 Daybreak Blue 和 UAE 推理驻留）可以用 `codex -m gpt-5.6-sol` 手动选；其他人都被推到了会误判的这一代模型上。

## 7 个办法，按 issue 里的实际效果排序

| # | 做法 | 有没有用 |
|---|---|---|
| 1 | 换出 GPT-6 家族：会话里 `/model`，命令行 `codex -m gpt-5.6-sol`，或 `~/.codex/config.toml` 里写 `model = "gpt-5.6-sol"` | 每份报告里最稳的绕法；但 5.6 正在退役，只能顶一阵 |
| 2 | 原样重试同一回合 | 间歇性账号「通常多试几次就过」，有人给自己的 harness 加了这个自动重试；账号级硬拦时没用 |
| 3 | 新建会话或 `/clear` | 对部分账号有用；12 月 24 日那批报告在全新空白会话里照样复现 |
| 4 | 精简/压缩 prompt | 偶尔有效，但和「内容不是触发点」的证据矛盾，别当解法 |
| 5 | 调低推理强度 | 结果混乱：#70685 里 medium 能过、更高强度反而失败。不算解法 |
| 6 | 重登、换干净 `CODEX_HOME`、换代理 | 隔离测试里全部被排除，别在这上面耗一晚上 |
| 7 | 报上去：Codex 里 `/feedback`，再去 openai/codex 开 issue | 不是解法，但 #43058 的作者说 OpenAI Support 确认「feedback session ID + 回合信息」就够登记一次疑似误判 |

两个别做的事：别把正常的代码 prompt 改写成绕开「敏感词」的样子（它不是在看你的字），也别以为账号被封了——网页版 ChatGPT 一直是好的。

## API Key 这条路，以及我们实测的数字

用 API Key 认证的 Codex 会话和 ChatGPT 登录走的是不同路径。OpenAI 自己的文档在别处划得很清楚：GPT-5.5 从 Codex 退役那条写的是「OpenAI API 和用 API Key 认证的 Codex 会话不受影响」。自定义 provider 也是文档里的正式配置（`base_url`、`wire_api = "responses"`、`env_key`，见 gateway 指南）。

所以我们 2026 年 12 月 25 日把同一句废话提示词用 OpenAI Responses 协议打到中转站上测了一次：

| 请求 | 模型 | 结果 |
|---|---|---|
| `POST https://api.poixe.com/v1/responses`（`input: "Reply only with OK"`） | `gpt-6.3-astra` | **200**，输出 `OK` |
| `POST https://api.poixe.com/v1/chat/completions`（同提示词） | `gpt-6.3-astra` | **200**，content 为 `OK`，共 15 token |

这只测了一次，不能保证以后不出问题，但说明拦截跟的是「ChatGPT 登录的 Codex 路由」，不是模型本身。代价是钱：Poixe 按官方价 8 折计费、12 月 25 日 `/v1/models` 有 188 个模型，折后 `gpt-6.3-astra` 是输入 $6.40 / 输出 $32.00 每百万 token，`gpt-6.2-sol` 是 $1.60 / $8.00，`gpt-6-luna` 是 $0.08 / $0.40；$5 起充，主端点单次请求 120 秒上限。如果只是想先把订阅工作流跑通几小时，换成 `gpt-6.2-sol`/`gpt-6-luna` 比切到 API Key 便宜得多。

真要切，配置就是两张表的事（写法见 [Codex CLI 接 Poixe](/blog/posts/zh/codex-cli-poixe-ai-setup/)）：`[model_providers.*]` 里 `base_url = "https://api.poixe.com/v1"`、`wire_api = "responses"`、`env_key = "POIXE_API_KEY"`，文件顶部写 `model_provider` 和 `model`。

## 参考来源

- [openai/codex issue #70437 — Codex suddenly rejects harmless prompts with invalid_prompt on December 24, 2026](https://github.com/openai/codex/issues/70437)——原始报告和评论里的跨模型隔离矩阵（2026-12-24）
- [openai/codex issue #70685 — Suspected false-positive policy filtering across Codex conversations and models](https://github.com/openai/codex/issues/70685)（12 月 25 日）和 [#70486](https://github.com/openai/codex/issues/70486)（12 月 24 日）
- [openai/codex issue #67637 — Account-specific false positive: GPT-6 models reject all prompts while GPT-5.6 works](https://github.com/openai/codex/issues/67637)（已关闭）与 [#43058](https://github.com/openai/codex/issues/43058)——重试、压缩 prompt、feedback ID 的说法
- GitHub 在 `openai/codex` 搜这句报错：83 条含原文、58 条提到 `invalid_prompt`，2026-12-25 查
- [Codex 文档 — Models](https://learn.chatgpt.com/docs/models)：GPT-5.6 Sol/Terra 退役（12 月 2 日移出选择器、12 月 23 日自动切换）、`codex -m`、`/model`
- [Codex 文档 — Configuration reference](https://learn.chatgpt.com/docs/config-file/config-reference)（`model` 键）；[Connect to a gateway](https://learn.chatgpt.com/docs/enterprise/connect-to-a-gateway)（`base_url`、`wire_api`、`env_key`）
- [Codex 文档 — Developer commands](https://learn.chatgpt.com/docs/developer-commands)：`/model`、`/feedback`
- [OpenAI API 文档 — Reasoning: Advice on prompting](https://developers.openai.com/api/docs/guides/reasoning#advice-on-prompting)：报错里链接的那一页
- Poixe AI：[模型列表](https://api.poixe.com/v1/models)（2026-12-25 为 188 个）、[价格](https://poixe.com/pricing)、[Codex CLI 文档](https://docs.poixe.com/cn/use-cases/code/codex)；`/v1/responses` 与 `/v1/chat/completions` 测试均在 2026-12-25 打到 `api.poixe.com`
