---
title: "OpenAI 微调 API 已关停：12 月 15 日起返回 410，已微调模型撑到 2027 年 1 月 14 日"
pubDatetime: 2026-12-18T00:05:00Z
modDatetime: 2026-12-18T00:05:00Z
description: "2026 年 12 月 15 日，OpenAI 自助微调 API 与后台的 Fine-tuning 标签页关了，比原定的 2027 年 1 月 6 日足足提前 22 天。四组接口现在返回 HTTP 410，任务历史查不到；已微调模型按基础模型的退役日走——gpt-4o 和 gpt-4.1 系微调 2027 年 1 月 14 日到期。"
tags: [openai, fine-tuning, api-deprecation, migration]
draft: false
ogImage: "../../../assets/images/blog/openai-fine-tuning-api-shutdown-cover.png"
---

![OpenAI Developers 监督微调页面上方的关停公告](../../../assets/images/blog/openai-fine-tuning-api-shutdown-cover.png)

*截图：OpenAI Developers 监督微调页面（2026-12-18 实拍），橙色提示框写着「The self-serve fine-tuning API and dashboard shut down on December 15, 2026. You can continue to use existing fine-tuned models for inference until their base models shut down.」*

如果你的代码还在通过 `/v1/fine_tuning` 创建训练任务，那么从 **2026 年 12 月 15 日**起它就已经在报错了。这一天 OpenAI 关掉了自助微调 API，并移除了 Platform 控制台里的 **Fine-tuning** 标签页——比原先公告的新任务截止日 2027 年 1 月 6 日提前了 22 天。这些接口现在返回 **HTTP 410**。

已经炼好的微调模型不会在 12 月 15 日被停掉，它们还能继续响应请求，直到其所依赖的**基础模型（base model）**退役；对最常见的几个基础模型来说，这一天是 **2027 年 1 月 14 日**。

## 12 月 15 日停掉的东西

OpenAI 的弃用页列出 `/v1/fine_tuning` 下四组接口现在返回 410，外加控制台的 Fine-tuning 标签页：

| 接口 | 你失去的能力 |
|---|---|
| `/jobs` 及其子路径 | 创建任务、查询历史任务、按任务 ID 列出事件与检查点 |
| `/checkpoints/{fine_tuned_model_checkpoint}/permissions` | 通过 API 查看、授予或撤销跨项目的检查点权限 |
| `/alpha/graders/run`、`/alpha/graders/validate` | 运行或校验独立的微调 grader |
| `/model_limits` | 查询训练限制 |

任务历史**已经不可查**，API 和后台都查不到。OpenAI 说，如果你之前另外保存过文件 ID，仍可以用 Files API 下载你有权限保留的训练、验证和结果文件；没保存的话，任务和文件的对应关系基本就没了。

## 还在响应的：已微调的模型

已微调模型的推理继续通过 **Responses** 和 **Chat Completions** 接口提供。用 `GET /v1/models` 列出项目还能访问的模型，找带 `ft:` 前缀的 ID：

```bash
curl -s https://api.openai.com/v1/models \
  -H "Authorization: Bearer $OPENAI_API_KEY" \
  | jq -r '.data[].id' | grep '^ft:'
```

`model` 字段照旧填完整的 `ft:` ID。到期日取决于微调 ID 里记录的基础模型（例如 `ft:gpt-4o-mini-2024-07-18:...` 的基础模型是 `gpt-4o-mini`）：

| 基础模型 | 关停日期 | OpenAI 列出的替代 |
|---|---|---|
| `gpt-4o`、`gpt-4o-mini`、`gpt-4.1`、`gpt-4.1-mini` | 2027 年 1 月 14 日 | `gpt-6-luna` |
| `gpt-4.1-nano`、`o4-mini` | 已于 2026 年 10 月 23 日关停 | `gpt-5.6-luna` / `gpt-5.6-terra` |

微调版本跟随基础模型的退役时间表——也就是说 `ft:gpt-4o-mini` 会和 `gpt-4o-mini` 同一天停。已有的检查点权限保持不变；关停后要撤销某个项目的检查点访问，需要组织所有者带上组织 ID、检查点模型 ID、所属项目 ID 和要移除权限的项目 ID 联系 OpenAI Support。

## 这场收尾是怎么分步走的

这不是一个日期的事，而是分阶段的关闭：

| 日期 | 变化 |
|---|---|
| 2026 年 5 月 7 日 | 从未跑过微调任务的组织，不能再创建任务 |
| 2026 年 7 月 2 日 | 过去 60 天内没有对微调模型做过推理的组织，不能再创建训练任务 |
| 2026 年 11 月 30 日 | Evals API、Datasets、prompt 优化器及评测用 graders 关停 |
| 2026 年 12 月 15 日 | 自助微调 API 与后台标签页关停，四组接口返回 410，任务历史消失 |
| 2027 年 1 月 14 日 | `gpt-4o`、`gpt-4o-mini`、`gpt-4.1`、`gpt-4.1-mini` 及它们的微调版本关停 |

OpenAI 归档的微调流程里，支持的基础模型只有 `gpt-4.1-2025-04-14` 和 `gpt-4.1-mini-2025-04-14` 两个——它们都在 2027 年 1 月 14 日退役。

## 代码还在调微调 API 的话，按这四步处理

1. **盘点。** 跑上面的 `GET /v1/models`，把生产在用的 `ft:` ID 和名字里的基础模型记下来。如果你的业务靠 `gpt-4o` 或 `gpt-4.1` 的微调，期限是 2027 年 1 月 14 日。
2. **找调用方。** 在代码、CI 和定时任务里搜 `fine_tuning` 和旧的仪表盘链接。一个每天夜里重训的任务，现在会每晚收到 410。
3. **保存现有资料。** 任务历史没了，但检查点模型 ID、文件 ID 和留存的输出还有用，至少能追溯哪个数据集训出了哪个模型。
4. **选替代方案并测试。** 在 OpenAI 这边已经没法新建自助微调任务了。现实选项是更好的 prompt 与 few-shot 示例、严格的输出 schema，或者换一个你能自己微调的开源权重模型。

## 实际上用什么替代微调

大多数微调是为了锁住一种格式或一个判断，单纯靠 prompt 说不稳。OpenAI 自己的文档先指了两个方向：切换前先建评测，并且用典型的生产输入和对抗性 prompt 测替代模型。

落地时通常是这三条路：

- **Prompt 加 few-shot 示例**——最便宜，不用训练管线，一把 API 后面所有模型都能用。
- **结构化输出**——Responses API 的 `json_schema`（Claude、Gemini 也有对应能力）基本能拿到「格式微调」想要的那种「永远返回正确结构」的效果；字段规则和常见 400 报错我们单独写过一篇。
- **开源权重模型**——DeepSeek V4、Qwen3 Coder 这类模型和 OpenAI、Claude、Gemini 一样，通过一把中转 Key 就能调；如果确实需要自己的权重，可以自己微调自己部署。

对已有的自定义模型来说，12 月 15 日不是终点，真正的硬期限是基础模型退役那天。把那个日期在日历上标出来。

## 参考来源

- OpenAI API — Deprecations，「Update to OpenAI's self-serve fine-tuning」（关停日期、410 接口、时间线）：https://developers.openai.com/api/docs/deprecations#update-to-openais-self-serve-fine-tuning
- OpenAI API — Supervised fine-tuning 指南（使用已有微调模型、检查点权限、基础模型日期）：https://developers.openai.com/api/docs/guides/supervised-fine-tuning
- OpenAI API — GPT-4 系列弃用表（`gpt-4o`、`gpt-4.1`，2027-01-14，替代 `gpt-6-luna`）：https://developers.openai.com/api/docs/deprecations#2026-10-14-gpt-4-series-model-deprecations
- OpenAI API — List models 接口：https://developers.openai.com/api/reference/resources/models/methods/list
- Poixe AI 模型列表（2026-12-18 实测）：https://api.poixe.com/v1/models
