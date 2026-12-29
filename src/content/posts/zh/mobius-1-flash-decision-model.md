---
title: "MOBIUS-1 Flash 发布：9B 决策模型塞进 12GB 显卡，Apache-2.0 权重 + 免费 API"
pubDatetime: 2026-12-29T04:30:00Z
modDatetime: 2026-12-29T04:30:00Z
description: "vLLM Semantic Router 团队 12 月 28 日开源 MOBIUS-1 Flash：9B 循环 Transformer 决策模型，Apache-2.0。BF16 15.7 GiB / FP8 9.2 GiB / INT4 6.4 GiB，官方自测 Decision Bench 93.1%，单问题中位 70 ms。附模型 ID、免费 API 实查限额、接入代码、文档里那几个坑。"
tags: [mobius-1-flash, decision-model, open-weights, vllm, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/mobius-1-flash-decision-model-cover.png"
---

![MOBIUS-1 Flash 官方发布卡片](../../../assets/images/blog/mobius-1-flash-decision-model-cover.png)

*MOBIUS-1 Flash 发布卡片（vllm-sr.ai，2026 年 12 月 28 日）。*

MOBIUS-1（30B）发布四天后，vLLM Semantic Router 团队在 **12 月 28 日**又放出了小号版本 **MOBIUS-1 Flash**：同一套「决策模型」思路压到 **9B**，**Apache-2.0** 权重，BF16 / FP8 / INT4 三种精度，外加一个**免费托管 API**。

一句话说清它的卖点：模型存的是 32 层，但中间 12 层用同一份权重跑两遍，所以一个问题实际走的是 44 层的深度。

## 和 MOBIUS-1（30B）的区别

看过我们 12 月 24 日那篇 MOBIUS-1（Decision Bench bench-v4 95.14%）的读者会问差在哪。官方给的定位很直接：「MOBIUS-1 还是家族里最大最强的，Flash 是你会放在所有请求前面的那个。」

| | MOBIUS-1 | MOBIUS-1 Flash |
| :- | :- | :- |
| 参数量 | 30B | 9B（文档：加载 8.39B） |
| 权重 | BF16 / FP8 / INT4，Apache-2.0 | BF16 / FP8 / INT4，Apache-2.0 |
| 显存 | — | BF16 15.7 GiB → 24GB 卡；FP8 9.2 GiB → 16GB；INT4 6.4 GiB → 12GB |
| 文本骨干 | — | Qwen3.5（文档口径） |

## 不用多下载的那 8 层

循环结构是整篇公告的核心：4 层 prelude → 三组循环，每组 4 层、各跑两遍（权重相同）→ 16 层 coda。12 层读两遍，等于在同样的显存里拿到 44 层深度。

读一次输入，然后每个问题只挂一个短分支，所以「多问几个」几乎不额外花钱。官方博客给的延迟表（单张 AMD Instinct MI325X、FP8、2,000 token 文本）：

- 1 个问题 **70 ms**；8 个 92 ms；64 个 222 ms；256 个 556 ms；1,024 个 2.1 s
- 那张卡上最多 256 个问题共享一次读入；**单请求 4,096 个问题 8.3 s**
- 同样 64 个问题一个一个问要 4.5 s

它支持九种问题类型：choice、yes/no（字段名 `noul`）、score、extract、span、verify、relation（96 种关系）、box、track。输入可以是文本、图片、视频、PDF；`output_tokens: 0`，它不写字，只给答案和置信度。

## 跑分，以及是谁跑的

![MOBIUS-1 Flash 三种精度的显存占用：BF16 15.7 GiB、FP8 9.2 GiB、INT4 6.4 GiB](../../../assets/images/blog/mobius-1-flash-decision-model-2.png)

*模型卡里的尺寸图：BF16 15.7 GiB、FP8 9.2 GiB、INT4 6.4 GiB。*

- **Decision Bench 93.1%**（997 / 1,071），BF16；FP8 92.8%，INT4 92.3%
- **Jev Decision Index 71.5**，对比这个指数名字来源的闭源模型 Jev 1.16 的 64.6
- 校准：在 Decision Bench 上它平均说「92% 有把握」，实际对 93%，期望校准误差 **0.02**

坑还是上次那个，而且更要紧：这些都是**作者自己用榜单工具跑的**。Jev Decision Index 那个数字是把 37 个基准压成一个数，全部自测（明细在仓库的 `EVALUATION.md`）；「高于 Claude Sonnet 5、GPT-5.6 Luna、GLM-5.3 Flash 320B、DeepSeek V4.1 Flash 552B」来自他们的柱状图，不是受控对照，目前也没看到第三方复现。

## 怎么调

权重在 Hugging Face 的 `vllm-sr/mobius-1-flash`（仓库 2026-12-28 创建，写这篇时 78 个赞、97 次下载），FP8 和 INT4 是两个独立仓库。

```python
from transformers import AutoModel

model = AutoModel.from_pretrained(
    "vllm-sr/mobius-1-flash", trust_remote_code=True, device_map="cuda")

print(model.decide("My order came broken. I want my money back.", {
    "team": {"type": "choice", "instructions": "Which team should answer?",
             "criteria": {"returns": "Damaged or wrong goods",
                          "billing": "Invoices and payments"}},
    "upset": {"type": "noul", "instructions": "Is the customer upset?"},
}))
# {'answers': {'team': {'choice': 'returns', 'confidence': 0.9856, 'probabilities': {...}},
#              'upset': {'type': 'noul', 'noul': 0.983}},
#  'usage': {'input_tokens': 173, 'output_tokens': 0}}
```

托管 API 在 `https://app.vllm-sr.ai`，模型 ID 是 **`vllm-sr/mobius-1-flash`**，`/v1/decisions`（别名 `/v1/systemone`）的请求体和 30B 一样，免费 key 在 `app.vllm-sr.ai/keys`；不想注册 key 可以直接玩 Hugging Face Space。

**实查限额**（2026-12-29 读 `https://app.vllm-sr.ai/api/info`）：

| 项 | 值 |
| :- | :- |
| 状态 | `ready: true`，9B，线上跑的是 FP8 那个仓库 |
| 单请求问题数 | 4,096 |
| 请求 token / state 字符 | 2,097,152 / 128,000 |
| 图片 / 视频 | 64 张图，1 段视频最长 600 s，单图 16 MB |
| 单 key 限额 | 20 次/分，60,000 token/分，756,000 次/天，6.48 亿 token/天 |
| key 共用 | `shared_after_keys: 3`——超过 3 把 key 额度共享 |
| 日志 | `enabled: true` |

最后两行要看清：这个免费层是开日志的，客户原文别往里送，要么自己部署。

## 文档里那几个坑

- **模型卡写有 Span，Router 文档说 Flash 不支持 span。** `mobius-1-flash` 文档页把 `span` 标成「No」，并提示 PII、hallucination 这类规则必须绑到支持 span 的模型（例如 Vela 3），直接绑 Flash 会在加载配置时报 `span_required`。模型卡却把 Span 列在九种问题里——至少走 Router 的话，span 活儿得再配一个模型。
- **没有校准过的阈值。** 文档写明：没有 predicate 的内置问题用 0.5，加载配置会告警 `uncalibrated_preset`。拿它当护栏之前自己定阈值。
- **自检只在 AMD 上有参考答案。** 参考答案只录了 MI300X / MI325X（ROCm gfx942）；在 NVIDIA 或 CPU 上跑，自检状态会显示 `unverified`。
- **原生支持还只是 epic。** 「在 vLLM、SGLang、Ollama、llama.cpp、Transformers 上跑 MOBIUS-1 与 Flash」的 issue #10366 在 12 月 28 日才开，目前仍是 open。今天能用的路径只有 transformers 参考实现或 vLLM-SR engine。
- **它不能写正文。** `output_tokens: 0`。路由、工单分派、护栏、RAG 忠实度核查、出门前脱敏是对的场景；让它总结或聊天是用错工具。

## Poixe 上有吗

没有。2026-12-29 查 `https://api.poixe.com/v1/models` 是 **188 个模型 ID**，里面没有决策模型。Poixe 按「官方价格 × 平台折扣」（官方文档示例是 8 折）计费，覆盖的是生成侧——要用 MOBIUS-1 Flash，就直接调 `app.vllm-sr.ai` 或自部署，剩下的生成环节留给 Poixe。

## 参考来源

- [MOBIUS-1 Flash: the Loop Transformer that decides](https://vllm-sr.ai/blog/mobius-1-flash/)（vLLM Semantic Router 官方博客，2026-12-28）：尺寸、延迟、Decision Bench 与 Jev 数字、快速上手、限制
- [vllm-sr/mobius-1-flash 模型卡](https://huggingface.co/vllm-sr/mobius-1-flash)（Hugging Face，2026-12-29 读取）：Apache-2.0 许可、15.7/9.2/6.4 GiB 三种精度、问题类型、校准数据
- [MOBIUS-1 Flash 文档 — Model Runtime](https://vllm-sr.ai/docs/model-runtime/supported-models/mobius/mobius-1-flash)：加载 8.39B、Qwen3.5 骨干、span 说明、未校准阈值、ROCm 参考答案
- `https://app.vllm-sr.ai/api/info` 与 `/v1/models`（限额、4,096 问题、FP8 构建、日志开关；2026-12-29 读取）
- [Issue #10366 — Run MOBIUS-1 and MOBIUS-1 Flash on vLLM, SGLang, Ollama, llama.cpp and Transformers](https://github.com/vllm-project/semantic-router/issues/10366)（2026-12-28 开，仍 open）
- 我们 12 月 24 日的 MOBIUS-1（30B）那篇，以及 `https://api.poixe.com/v1/models`（188 个 ID，2026-12-29 读取）
