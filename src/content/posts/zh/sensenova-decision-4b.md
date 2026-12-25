---
title: "商汤开源 SenseNova Decision 4B：4B 参数、Apache 2.0，单次前向输出概率、坐标和时间戳（2026）"
pubDatetime: 2026-12-25T01:10:00Z
modDatetime: 2026-12-25T01:10:00Z
description: "商汤 SenseNova Decision 4B 不写文章，只做判断：给候选答案、图片或视频，一次前向就返回概率分布（最多 255 个选项）、边界框或视频起止时间。Vision Public 79.02，文本决策中位 41 ms，4-bit 版 3.24 GB 显存就能跑。"
tags: [open-weights, multimodal, vision, model-release]
draft: false
ogImage: "../../../assets/images/blog/sensenova-decision-4b-cover.png"
---

![Hugging Face 上的 sensenova/SenseNova-Decision-4B 模型卡，Apache-2.0，52 个赞，368 次下载](../../../assets/images/blog/sensenova-decision-4b-cover.png)

*2026-12-25 的模型卡：Apache-2.0、52 赞、上月 368 次下载，基座 `Qwen/Qwen3.5-4B`。*

2026 年 12 月的新模型大多在比谁能写得更好，商汤的 SenseNova Decision 4B 反着来：它根本不写。你给它一个问题、一组候选答案，可选再给一张图或一段视频，它回 JSON——每个选项的概率、一个真假判断的分数、一个边界框，或者某个事件在视频里的起止时间。

所以它不是聊天模型，而是一个**决策头**：Agent 把问题收敛到只剩几个选项时，调它拿一个又快又便宜的「选哪个、多确定」。

## 一次前向能拿到什么

SenseNova Decision 4B 在 Qwen3.5-4B 视觉语言主干上加了任务专用预测头，**不做自回归解码**：一次前向直接给出分布、框或时间区间。README 里有五种请求类型：

| 任务 | 请求类型 | 输出 |
|---|---|---|
| 单选（文本 / 图 / 视频） | `choice` | 选中选项 + 1–255 个候选的概率分布 |
| 真 / 假 | `noul` | 该陈述为真的概率，区间 [0,1] |
| 序数打分 | `score` | 1–10 档的概率分布 + 期望分 |
| 目标定位 | `bbox` | 归一化的 `x1, y1, x2, y2` |
| 时间定位 | `temporal_grounding` | 起止秒数、归一化起止点、定位质量估计 |

模型还用专门的质量头估计空间与时间的 IoU，等于在答案旁边附了一个自报的置信度。输入可以是文本、图片，或每次请求一段视频（图片和视频**不能混用**），上下文窗口 256K token（文本加视觉共 262,144）。视频最长 3,600 秒；180 秒以内的片段最多采样 64 帧，每帧上限 131,072 像素。

## 基准：视觉第一，文本中游

![官方 Vision Public 柱状图：SenseNova Decision 4B 79.02、Perplexity Decider 27B 76.74、TypeSafe Jev 1.14 73.97、Gemini Decision 1 73.86、GPT-6 Luna 60.34](../../../assets/images/blog/sensenova-decision-4b-2.png)

*模型卡里的官方 Vision Public 图表，2026-12-25 取。商汤报 79.02，称在同体量模型里第一。*

商汤报的是 Decision Index 0.4.1 公开集总分 77.41，其中 Vision Public（11 个基准）79.02、Text Public（37 个基准）75.80。官方口径是「4B 量级全球第一」，并称超过某些 27B–31B 模型——官方图表能支持前半句：Perplexity 的 Decider 27B 是 76.74，Google 的 Gemini Decision 1 是 73.86。

| 基准（厂商自评） | 分数 |
|---|---|
| Decision Index 0.4.1 Vision Public（11 项） | 79.02 |
| Decision Index 0.4.1 Text Public（37 项） | 75.80 |
| Tools & Automation | 90.15 |
| Language Understanding | 77.60 |
| Retrieval & Classification | 77.28 |
| Knowledge & Reasoning | 65.30 |
| RefCOCO / + / g 去重 | Acc@0.5 90.97%，mIoU 82.71% |
| 跨域开放定位（4 个 OOD 集） | Acc@0.5 64.50%，mIoU 58.12% |
| Video-187 闭集识别 | 84.14% |
| Video-187 时间定位 | mIoU 65.07%，R1@0.5 69.05% |

这张表其实把话说清楚了：分类、工具路由这类判断很强（Tools & Automation 90.15），需要推理的明显弱（Knowledge & Reasoning 65.30），训练分布之外的开放定位只能算中游。

## 延迟与本地占用

商汤在单张数据中心 GPU 上自测的中位决策延迟是**文本 41 毫秒、视觉 125 毫秒**。发布会演示里它只看实时画面打赛车游戏，每 0.2 秒做一次转向和加速决定。

权重与 SenseNova 推理代码都是 Apache-2.0（上游 Qwen 许可一并附上）。一共三种格式：

| 版本 | 体积 | 说明 |
|---|---|---|
| BF16 safetensors | 9.09 GB | 4.55B 参数，Python 推理 |
| GGUF Q8 | 4.502 GB | 约 6.2 GB 显存；RTX 3060 8GB 或 Mac mini 可跑 |
| GGUF Q4 | 2.763 GB | 约 3.24 GB 显存 |

两个 GGUF 版都要另外加载共享的 F16 视觉投影（0.672 GB），**纯文本请求也要把两个文件路径都传进去**。量化版是 12 月 24 日上架的，比 BF16 晚一天。

## 怎么跑

```bash
hf download sensenova/SenseNova-Decision-4B --local-dir ./SenseNova-Decision-4B
cd SenseNova-Decision-4B
uv sync --locked --python 3.12 && source .venv/bin/activate
HF_HUB_OFFLINE=1 python inference.py --model . --input examples/en/email.json
```

这个例子把一封可疑的账号提醒邮件分成四类，正确答案是 `phishing`。同目录还有图片、视频和结构化 JSON 的例子，另外带一个 18777 端口的 HTTP 服务（`serve_sensenova_decision.py`）和一个 Gradio 界面。运行时默认 256K 窗口，显存紧张就启动前设 `SENSENOVA_DECISION_MAX_CTX` 调小。

## 接进项目前值得先看的一面

- **它没法回答开放式问题**：没有解释、没有成段输出，接口只返回概率、分数和位置。判断之后的活还是得交给普通 LLM。
- **上面所有数字都是厂商自评**：Decision Index 和模型都是商汤自己的，目前没有第三方复现。文本 75.80 不是第一，「第一」的说法只在 4B 量级视觉那一项成立。
- **概率高不等于答对**：模型卡自己写了——缺选项、指令含糊、选项高度相似都会影响结果，建议在选项里显式放一个「以上都不是」。
- **小目标和短暂事件会漏**：图像处理和视频采样可能丢掉模糊细节；一次请求只能给多张图或一段视频，不能同时给。
- **参数量是 4.55B**，不是整 4.0B，HF 文件面板四舍五入成 5B。所谓「4B」是营销取整。

热度还在早期：Hugging Face 52 个赞、368 次下载，GitHub 仓库 70 星，均为 2026-12-25 所查。

## 它和通用 API 的分工

Poixe AI 目前上架 188 个模型，其中没有 SenseNova 也没有 Decision 系列——这个模型只能本地跑，或者走商汤面向企业的商用 API（新闻稿给的价是**每百万输入 token $0.042**）。对照一下 Poixe 上按 0.8 折就能直接调的通用模型：

| 模型 | Poixe 0.8 折 输入/输出（每百万 token） | 能输出自由文本？ | 能输出选项概率？ |
|---|---|---|---|
| `qwen3-4b` | $0.032 / $0.128 | 能 | 不能 |
| `gpt-6-luna` | $0.08 / $0.40 | 能 | 不能 |
| `gemini-4-neon` | $2.40 / $12 | 能 | 不能 |

通用模型也能一句话回答「这封是不是钓鱼邮件」，对很多团队够用；但它要按输出 token 计费，而且不会给你概率分布、框或时间戳。决策模型只算输入，吐出来的是可以直接卡阈值的数字。合理的分工是：推理交给通用模型，路由、门禁、视频找帧这些外围判断交给一个 4B 的决策头。

想从 Claude Code 走 Poixe：设 `ANTHROPIC_BASE_URL=https://api.poixe.com`（Anthropic 端点不带 `/v1`）；OpenAI 兼容基址是 `https://api.poixe.com/v1`，$5 起充，所有模型按官方价 0.8 折结算。

## 参考来源

- Hugging Face 模型卡 `sensenova/SenseNova-Decision-4B`（正文、限制、许可、统计），2026-12-25 取：https://huggingface.co/sensenova/SenseNova-Decision-4B
- Hugging Face API 记录（BF16 / Q8 / Q4 三个仓库的创建时间、下载、点赞）：https://huggingface.co/api/models/sensenova/SenseNova-Decision-4B · https://huggingface.co/sensenova/SenseNova-Decision-4B-GGUF-Q8 · https://huggingface.co/sensenova/SenseNova-Decision-4B-GGUF-Q4
- 官方基准图（Vision Public / Text Public，出自模型卡 assets）：https://huggingface.co/sensenova/SenseNova-Decision-4B/blob/main/assets/benchmarks/vision-public-en.svg
- 商汤新闻稿《SenseTime Open-Sources SenseNova Decision 4B》（延迟、量化显存、商用 API 价格），2026-12-23 发布：https://www.sensetime.com/en/news/sensenova-decision-4b-open-source-20261224-1515
- GitHub 仓库 `OpenSenseNova/SenseNova-Decision`（星数、许可证、推理代码），2026-12-25 查：https://github.com/OpenSenseNova/SenseNova-Decision
- Poixe AI 模型列表（188 个 ID）与 `price_v2` 价格数据，2026-12-25 查：https://api.poixe.com/v1/models · https://poixe.com/pricing
