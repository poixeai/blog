---
title: "MOBIUS-1 发布：免费决策 API，不生成 token 直接回答 yes/no（开源 30B，2026）"
pubDatetime: 2026-12-25T12:11:00Z
modDatetime: 2026-12-25T12:11:00Z
description: "vLLM Semantic Router 团队 12 月 24 日发布 MOBIUS-1：30B 决策模型，Apache-2.0 开源权重，带免费托管 API。Decision Bench bench-v4 得分 95.14%，输出 token 为 0，一次读入最多回答 2048 个问题。附接口、curl、限流和几个坑。"
tags: [mobius-1, decision-model, api-gateway, open-weights, vllm]
draft: false
ogImage: "../../../assets/images/blog/mobius-1-decision-api-cover.jpg"
---

![MOBIUS-1 官方发布图：One read. Every decision.](../../../assets/images/blog/mobius-1-decision-api-cover.jpg)

*MOBIUS-1 官方发布图（vllm-sr.ai 博客，2026-12-24）。*

很多场景里程序只想要一个 yes/no 或一个分类标签，却按一整段输出付钱。**MOBIUS-1** 就是冲着这件事来的：vLLM Semantic Router 团队于 **2026 年 12 月 24 日** 发布，30B 决策模型，权重按 **Apache-2.0 开源**（BF16、FP8、INT4 三种格式），并提供**免费托管 API**。接口只回结构化答案，`output_tokens` 恒为 0。

## 决策模型是什么

决策模型读一遍输入，回答一组**带类型的提问**，每个答案带概率。它不写文章、不做多轮对话，也没法让它「解释一下推理过程」。你问它「这单该给哪个团队」「这个说法有没有来源支持」，它给结构化结果和置信度。

MOBIUS-1 一次请求能同时回答九种题型：**choice、yes/no（`noul`）、score、extract、span、verify、relation（96 种关系）、box、track**。其中 extract、span、verify、relation、box、track 是发布文里说的六个扩展，挂在冻结的核心上，不会改动核心答案。输入支持文本、JSON、图片、视频和 PDF。

省钱的关键在输出侧：官方示例读入 490 个输入 token，**输出 token 为 0**。同类对手里，Google 的 Gemini Decision 2 付费价是 **每百万输入 token $0.10，输出标注为「不适用（0 输出 token）」**，文本/图片/视频/音频/PDF 同价，另有免费额度可以试用。

## 榜单和价格

![Decision Bench bench-v4 排行榜，2026-12-24](../../../assets/images/blog/mobius-1-decision-api-2.png)

*Decision Bench bench-v4（2026-12-24，vllm-sr.ai）。横轴从 94% 起，视觉差距比实际大。*

| 模型 | Decision Bench bench-v4 | 开源权重 | 价格 |
|---|---|---|---|
| MOBIUS-1（30B） | 95.14%（1,019 / 1,071），62 条里排第 1 | 是，Apache-2.0 | 免费托管 API，或自己部署 |
| Microsoft-Decision-1.1 | 94.96% | 否 | 该页未列 |
| Gemini Decision 2 | 94.58% | 否 | $0.10 / 1M 输入，输出 0，有免费额度 |
| GPT-6 Luna Decisions API | 在榜，但不支持核心扩展题型 | 否 | 第三方对比称 $0.10 / 1M 输入 |

这张表要打个折：Decision Bench 单一榜单，由作者用自己的公开 API 跑出来，且横轴从 94% 起会放大差距。发布文说三次完整运行答案一致，这更多说明确定性。

**Poixe AI** 目前调不到它：2026-12-25 实测 `/v1/models` 共 **188 个 ID**，没有一个是决策模型（也没有 Gemini Decision 2）。Poixe 上的对话模型是官方价减 20%（8.0 折），比如 `claude-opus-5-6` 是 $3.20 / $16 每百万 token——需要生成时用它，需要标签时用决策模型。

## 免费 API 怎么调

System One 托管接口收你的 key、一段 `state` 和一个 `questions` 映射：

```bash
curl https://app.vllm-sr.ai/v1/systemone \
  -H "Authorization: Bearer $VLLM_SR_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{"model": "vllm-sr/mobius-1",
       "state": "I was charged twice for order A-58213 and need the duplicate refunded today.",
       "questions": {
         "team":  {"type": "choice", "instructions": "Which team should handle this ticket?",
                   "criteria": {"billing": "Payments and refunds", "tech": "Bugs and outages"}},
         "order": {"type": "extract", "instructions": "The order number"}}}'
```

返回里 `answers.team.choice` 是 `billing`，`confidence` 约 0.998；`answers.order.value` 是 `A-58213` 并带字符位置；`usage` 为 `{input_tokens: 490, output_tokens: 0}`。`POST /v1/decisions` 是同一个接口。免费 key 在 `app.vllm-sr.ai/keys` 领，官方 Space 体验不需要 key。

## 限流和几个坑

以下来自 `https://app.vllm-sr.ai/api/info`（2026-12-25 实测）：

- **每把 key 的额度**：每分钟 20 次请求、每分钟 60,000 输入 token、最大并发 2；每日上限 756,000 次请求、6.48 亿 token。
- **单请求问题数**：线上接口对 `vllm-sr/mobius-1` 报 `max_questions: 2048`，发布文写的是 4,096。按 2,048 规划。
- **输入上限**：1 个视频最长 60 秒、32 MB；64 张图片；128,000 输入字符。
- **开启了日志**：`/api/info` 返回 `"logging": {"enabled": true}`。免费层别塞客户隐私数据。
- **多领 key 没额外容量**：同一出口 IP 下创建的免费 key 共用一份额度。
- **不确定就拒答**：拒答会带 HTTP 状态码和原因；504 超时仍然会扣估算的 token。

延迟数据（2,000 token 文本、FP8、单张 AMD Instinct MI325X）：1 个问题 107 ms，8 个 132 ms，128 个 542 ms，1,024 个 2.7 秒。原理是输入只编码一次，每个问题作为短块接在后面。

## 它真正适合的活

路由（选模型、选工具、决定要不要动手）、工单分派、RAG 引用核验、请求出网前的 PII 打码——就是 vLLM Semantic Router 里 guard 和 selector 已经在用的那批判断。不适合任何要回句子的任务：总结、写作、解释。如果你本来按 $0.10/百万输入 token 付 Gemini Decision 2，自部署 30B 等于把 token 费换成 GPU 时间；如果只想用免费额度，就接受每分钟 20 次的帽子和日志开关。

## TL;DR

- MOBIUS-1（2026-12-24）：30B 决策模型，Apache-2.0 权重，免费托管 API `https://app.vllm-sr.ai/v1/systemone`。
- Decision Bench bench-v4 95.14%，62 条第一；输出 token 为 0；每 key 每分钟 20 次、60k 输入 token。
- 付费对手是 Gemini Decision 2（$0.10 / 1M 输入）；截至 2026-12-25，Poixe 的 188 个模型里都没有决策模型。

## 参考来源

- [MOBIUS 1.0: one read, every decision](https://vllm-sr.ai/blog/mobius-1-0-one-read-every-decision)（vLLM Semantic Router 官方博客，2026-12-24：模型规模、许可、基准、延迟、curl 示例、响应样例）
- [vllm-sr/mobius-1（Hugging Face 模型卡）](https://huggingface.co/vllm-sr/mobius-1)（2026-12-25 读取）
- [System One overview](https://vllm-sr.ai/docs/system-one/overview/)（题型与使用场景）
- `https://app.vllm-sr.ai/api/info`（限流、单请求上限、日志开关，2026-12-25 读取）
- [Gemini Developer API pricing — Gemini Decision 2](https://aistudio.google.com/docs/pricing)（2026-12-25 读取）
- `https://api.poixe.com/v1/models`（188 个 ID，2026-12-25 读取）与 [Poixe AI 文档 · 模型计费](https://docs.poixe.com/cn/docs/models-pricing/pricing)
