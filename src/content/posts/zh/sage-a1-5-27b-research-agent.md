---
title: "上海人工智能实验室开源 Sage-A1.5-27B：27B 稠密模型 GAIA 93.2 超过 GPT-5.6-sol，却输给自家 10 月的 MoE 版（2026 年 12 月）"
pubDatetime: 2026-12-21T12:30:00Z
modDatetime: 2026-12-21T12:30:00Z
description: "12 月 21 日，上海人工智能实验室（InternScience）在 Hugging Face 和 ModelScope 发布 Sage-A1.5-27B：稠密 27B、Apache-2.0，基于 Qwen3.8-27B 与 Sage-A1.5，原生 256K 上下文；模型卡自报 GAIA 93.2（GPT-5.6-sol 88.3），但同一张表里 10 月的 MoE 版 Sage-A1.5 是 95.2。附 vLLM 启动命令和三个默认关着的开关。"
tags: [开源模型, 研究智能体, 评测, 通义千问]
draft: false
ogImage: "../../../assets/images/blog/sage-a1-5-27b-cover.png"
---

![Sage-A1.5-27B 官方模型卡上的基准对比图：12 个基准，Sage-A1.5-27B、Sage-A1.5、Qwen3.8-27B 对比 Kimi-K3、GLM-5.3、GPT-5.6-sol](../../../assets/images/blog/sage-a1-5-27b-cover.png)

*官方模型卡里的基准对比图。蓝色斜纹柱是 Sage-A1.5-27B，旁边深蓝实心柱是上一代 MoE 版 Sage-A1.5。所有数字都出自模型厂商自己。*

12 月 21 日，上海人工智能实验室（Shanghai AI Laboratory）用 InternScience 账号在 Hugging Face 和 ModelScope 放出了 **Sage-A1.5-27B**。这是一个稠密（dense）27B 模型，面向需要多步研究、分析和验证的科研任务，底座是 Qwen3.8-27B，并延续了 10 月那版 MoE 模型 Sage-A1.5 的工作，权重用 Apache-2.0 许可。

模型卡最显眼的数字是 **GAIA 93.2**，比 GPT-5.6-sol 的 88.3 高，和体量更大的 Kimi-K3、GLM-5.3（都是 92.2）持平。不过同一行里还印着 Sage-A1.5 的 **95.2**——至少这张厂商自测表没把自家赢的那几行裁掉。

## 这次放出来的是什么

| 项目 | 值 |
|---|---|
| 架构 | 稠密，27B 参数（ModelScope 元数据：27.78B，BF16） |
| 基座 | Qwen3.8-27B + Sage-A1.5（35B MoE，2026 年 10 月） |
| 许可 | Apache-2.0（ModelScope 元数据） |
| 权重文件 | ModelScope 标注 55.59 GB |
| 上下文 | 原生 262,144 tokens，YaRN 系数 2.0 可扩到 524,288 |
| 部署 | SGLang 或 vLLM，起的是 `localhost:8000/v1` 的 OpenAI 兼容接口 |
| 可选模式 | Agentic Orchestration 与 Verification Mode，默认都关 |
| 技术报告 | arXiv 2610.28578（Sage-A1.5，10 月 20 日发布） |
| 评测代码 | `InternScience/Agents-A1` 仓库的 `evaluation` 目录 |

两个扩展模式各自解决一件事。**Agentic Orchestration** 让模型把研究问题拆成互不依赖的子任务，交给子智能体并行跑，每个子智能体有自己的上下文窗口；`spawn_subagent` 这个调用要由你的应用实现，参考配置是每批最多 5 个任务、每个子智能体最多 20 轮。**Verification Mode** 会让模型对着已收集的证据复查进度，对不上就改计划；自查过程写在 `reasoning_content` 里，不混进最终回答。

## 分数怎么读：全是自报，对照列来源也写在卡上

下面每个数字都来自模型卡，属于**厂商自测**。另外五列，卡片说优先用各家技术报告里的原分数，没有的就由实验室按同一套流程重跑；所以这是一张表，不是跨机构排行榜。

| 基准 | Sage-A1.5-27B | Sage-A1.5（10 月，MoE） | Qwen3.8-27B | Kimi-K3 | GLM-5.3 | GPT-5.6-sol |
|---|---:|---:|---:|---:|---:|---:|
| GAIA | **93.2** | 95.2 | 87.4 | 92.2 | 92.2 | 88.3 |
| BrowseComp | 85.6 | 81.7 | 80.3 | 91.2 | 76.2 | 90.4 |
| DeepSWE | 61.1 | 14.2 | 42.2 | 67.5 | 66.9 | 72.7 |
| MatTools | **59.1** | 42.6 | 34.9 | 24.3 | 53.2 | 45.6 |
| MLE-Lite | **77.3** | 65.2 | 65.9 | 72.7 | 72.7 | 77.3 |
| FrontierScience-Research | 43.4 | 48.3 | 48.3 | 21.7 | 16.7 | 26.7 |
| ALE-CLI | 26.2 | 19.1 | 16.0 | 27.6 | 28.5 | 28.6 |

它赢的地方很干脆：MatTools 排第一，MLE-Lite 与 GPT-5.6-sol 并列第一，同尺寸组里 BrowseComp（85.6）、SWE-bench Pro（62.9）、SWE-bench Multilingual（78.6）、SciCode（44.8）、AA-LCR（83.2）、HLE w/ tools（60.5）、ALE-CLI（26.2）都是最高。相对自己的底座 Qwen3.8-27B，卡上给出的提升是 DeepSWE +18.9、MatTools +24.2、MLE-Lite +11.4。

输给自家人的地方也照印：10 月的 MoE 版 Sage-A1.5 在 GAIA（95.2 对 93.2）、XBench-DS-2510（92.0 对 90.0）、FrontierScience-Olympiad（81.0 对 80.0）、FrontierScience-Research（48.3 对 43.4）、HiPhO（45.3 对 41.8）和 CMT（80.0 对 76.0）上都更高。和外面的模型比，ChemCOTBench 68.5 对 Kimi-K3 的 82.5、SciCode 44.8 对 GLM-5.3 的 59.0，差距也不小。所以如果只看 GAIA 想要这家实验室最好的研究智能体，答案还是更大、更早的那一版。

## 怎么跑起来

模型卡给了 vLLM 和 SGLang 两套命令。vLLM 这条带多 token 预测：

```bash
vllm serve InternScience/Sage-A1.5-27B \
  --tensor-parallel-size 1 \
  --enable-auto-tool-choice \
  --tool-call-parser qwen3_coder \
  --reasoning-parser qwen3 \
  --speculative-config '{"method":"mtp","num_speculative_tokens":3}' \
  --mm-encoder-tp-mode data \
  --port 8000
```

要 512K 上下文，加 `--max-model-len 524288`、设 `VLLM_ALLOW_LONG_MAX_MODEL_LEN=1`，再把卡上那段 YaRN 系数 2.0 的 `--hf-overrides` 贴进去。推荐采样参数：`temperature` 1.0、`top_p` 0.95、`top_k` 20、`presence_penalty` 1.5。

开 Verification Mode 就是加一个请求参数：

```python
extra_body={"chat_template_kwargs": {"verification": True}}
```

## 四个容易踩的地方

1. **没有 system 消息时 Verification Mode 会直接 400。** 触发词是拼在 system 内容末尾的，空 system（或只有空白字符）会被拒。而且 `verification` 要传 JSON 布尔值，别传字符串 `"true"`。
2. **两个高级模式默认都关着。** 不改代码直接请求，你拿到的就是普通对话模型；Orchestration 要你自己注册并实现 `spawn_subagent`，子智能体看不到主对话，每个任务的 `task`、`context`、`expected_output` 都得写全。
3. **SWE-bench 那两个分数不是在完整上下文下跑的。** 卡上注明 SWE-bench Pro 和 SWE-bench Multilingual 是用 mini-SWE-agent 离线评测的，temperature 1.0、top-p 0.95、200K 上下文并开启自动压缩，不是原生的 256K。
4. **55.59 GB 的 BF16 权重，不是笔记本上的模型。** 名字叫 27B，显存要按整套文件加 KV cache 来准备，参考命令里的 `--mm-encoder-tp-mode data` 也别删。

到现在为止没有第三方复现，唯一的成绩表是实验室自己的，里面还混着从其他厂商技术报告里引来的数字和实验室重跑的行。

## 需要接网关吗

不需要——这是自部署的模型，从你自己的 vLLM 或 SGLang 端点提供服务，卡上也链了上海人工智能实验室自家 token-plan 平台的免费试用。网关买到的是同一套客户端写法：上面的 vLLM 服务是 OpenAI 兼容接口，Poixe（`https://api.poixe.com/v1`）也是，研究流水线在本地 GPU 和托管 Key 之间切换，只改 `base_url` 和 `model`。Poixe 的数字是 12 月 20 日核的：`/v1/models` 里 186 个模型 ID，约 106 个免费，$5 起充，2,000 档 0.8 倍率。

## 参考来源

- [InternScience/Sage-A1.5-27B（Hugging Face）](https://huggingface.co/InternScience/Sage-A1.5-27B) — 模型卡、基准表、vLLM/SGLang 命令、Orchestration 与 Verification Mode 说明
- [InternScience/Sage-A1.5-27B（ModelScope）](https://www.modelscope.cn/models/InternScience/Sage-A1.5-27B) — apache-2.0 许可、27.78B 参数、BF16、55.59 GB 文件，更新于 2026-12-21
- [InternScience/Sage-A1.5（Hugging Face）](https://huggingface.co/InternScience/Sage-A1.5) — 新模型所基于的 10 月 35B MoE 版本
- [Sage-A1.5 技术报告（arXiv 2610.28578）](https://arxiv.org/abs/2610.28578) — 2026 年 10 月 20 日发布
- [InternScience/Agents-A1](https://github.com/InternScience/Agents-A1) — 评测脚本与任务定义
- [HOL：Shanghai AI Laboratory releases Sage-A1.5-27B](https://hol.org/blog/sage-a1-5-27b)，2026-12-21 — 第三方报道，指出新模型仍落后旧版的几行
