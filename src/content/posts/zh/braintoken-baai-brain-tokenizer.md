---
title: "智源开源 BrainToken：把脑电、脉冲、fMRI 编码成一套 token，还带一个能接 Claude Code 的 MCP 服务（2026 年 12 月）"
pubDatetime: 2026-12-25T12:45:00Z
modDatetime: 2026-12-25T12:45:00Z
description: "智源（BAAI）2026 年 12 月 25 日发布并开源 BrainToken（Apache-2.0）：把人类、猕猴、小鼠的 8 类神经与行为信号（EEG、MEG、fMRI、脉冲、钙成像等）编码进同一套离散词表，8 个码本各 4,096 项。四个权重文件、253 个数据集的 BrainRosetta 平台，以及能注册进 Claude Code / Codex 的 Brainμ-MCP。"
tags: [baai, braintoken, open-weights, mcp, neuroscience]
draft: false
ogImage: "../../../assets/images/blog/braintoken-baai-brain-tokenizer-cover.png"
---

![brainmu.com 上的 BrainToken 项目页（2026-12-25 截图）](../../../assets/images/blog/braintoken-baai-brain-tokenizer-cover.png)

*brainmu.com 上的 BrainToken 项目页（2026-12-25 截图）：8 种模态、3 个物种、一套词表。*

智源研究院（BAAI）在 2026 年 12 月 25 日发布并开源了 **BrainToken**，代码和权重都放在 GitHub、Hugging Face，许可证 Apache-2.0。它是一个给脑信号用的 tokenizer：EEG、颅内脑电（iEEG）、MEG、fNIRS、fMRI、单神经元脉冲、钙成像、行为记录——人类、猕猴、小鼠三个物种——都编码进同一套很小的离散词表。

「同一套词表」是整件事的卖点。神经科学的数据格式、单位、物种都不统一，一个实验室想用一个模型跑不同设备的数据，往往得给每种设备各写一条流水线。共享 tokenizer 就是想让这些记录在下游模型眼里可以互换，和文本 tokenizer 对语言模型做的事一样。

## 这次到底发了什么

是四个独立权重，不是一个模型。各自覆盖一部分模态，各自贡献 8 个码本：

| 权重 | 覆盖记录 | 编码器 | 总参数 |
| --- | --- | ---: | ---: |
| `braintoken-1221-human` | EEG、iEEG、MEG、fNIRS、fMRI | 357M | 785M |
| `braintoken-1221-monkey` | EEG、iEEG、fMRI、脉冲、钙事件 | 355M | 783M |
| `braintoken-1221-mouse` | EEG、脉冲、钙成像 | 323M | 717M |
| `braintoken-1221-behavior` | 行为与外周生理，三个物种通用 | 310M | 650M |

老的那个 `brainmu-tokenizer`（小鼠 EEG、EMG、钙成像、Neuropixels 脉冲，2026 年 8 月 14 日发布）在 README 里已标为 legacy。四个新模型每个都给 **8 个码本、每本 4,096 项**；一个 token 是从 8 个码本各取一个索引，所以 token 不是单个整数，而是 8 个码本 ID 组成的元组。

![官方 README 里的 BrainToken 架构图](../../../assets/images/blog/braintoken-baai-brain-tokenizer-2.png)

*官方架构图：8 种模态进 24 层编码器，8 个码本各 4,096 项，一个 patch 一个 token，再经 24 层解码器和各模态输出头重建。*

## 一个 patch 怎么变成一个 token

README 把细节写得挺清楚，这在这类发布里不多见：

- **切 patch**。每种模态按自己的形状切块。人类 EEG 一个 patch 是 8 个电极 × 8 个时间采样；fMRI 可以是两层时间帧上的 8 × 8 × 8 体素块。
- **编码**。按模态做卷积得到嵌入，再进 24 层 Transformer（宽度 1,024、16 头），用空间和时间坐标让每个 patch 带上下文。
- **量化**。编码器输出投影到 8 组，每组在自己的 4,096 项码本里找最近的向量。8 个索引拼成一个 token。
- **解码**。24 层 Transformer 在原位重建，每种模态一个输出头。

## 三行命令跑起来

Python 3.10+、PyTorch 2.4+，CPU 或 CUDA 都行：

```bash
git clone https://github.com/BAAI-Brain-Inspired-Group/braintoken.git
cd braintoken
python -m pip install -e ".[examples]"
python examples/roundtrip.py human --output outputs/eeg.npz
```

这个脚本第一次跑会下载 human 权重，把一段 64 通道 EEG 试次编码成 **1,328 个 token**，再读回压缩包把波形重建出来。Python 里是两行：

```python
import braintoken as bt

tokenizer = bt.load("human", device="auto")
print(tokenizer.entries, tokenizer.sha256)
```

离线机器可以 `hf download baai-brain/braintoken-1221-human --local-dir ./weights/human`，然后 `sha256sum -c SHA256SUMS`，再按路径加载目录。每个库版本都会锁定输入定义和模型摘要，校验不过就在上 GPU 之前停下。仓库里还有 8 个示例 notebook：人类 EEG、猕猴运动皮层脉冲、小鼠钙成像、行为、fMRI BOLD、带缺测通道的 MEG/fNIRS，以及用冻结的 BrainToken 特征加双向 GRU 训一个分类头的完整流程。

## 官方在引用的那些数字

发布会通稿（12 月 25 日，36 氪、证券时报、网易等都转了）给的是这些数，全部是智源自报：

| 口径 | 数字 |
| --- | --- |
| 训练数据 | 约 1,000 个公开与合作队列数据集、8.6 万名个体、630 万个神经元、累计 89.9 万小时记录、300 多个行为与外周生理通道 |
| 压缩比 | 201 组测试样本里 2.16 GB 原始记录 → 19.16 MB 离散词元（约 115:1） |
| 重建 | 人类头皮脑电重建与原始信号皮尔逊相关系数 0.9968 |
| 评测 | 覆盖三物种的 60 项评测，对照 16 个专用参考模型，42 项领先 |

README 的措辞比通稿保守：「系统评测正在进行，完整结果随 BrainMU 1.0 技术报告发布。」GitHub 页面把「42/60」写成**初步评测**。所以这些数字先当厂商口径看，还没人复现；压缩比那一条尤其取决于样本怎么挑。

跟着 tokenizer 一起发的还有两个东西：

- **BrainRosetta**（[brainrosetta.baai.ac.cn](https://brainrosetta.baai.ac.cn/dataset)）：已经 token 化过的数据检索目录，上线 253 个标准化数据集（人类 167、猕猴 56、小鼠 30），可按物种、模态和任务筛。
- **Brainμ-MCP**（[BAAI-Brain-Inspired-Group/brainmu-mcp](https://github.com/BAAI-Brain-Inspired-Group/brainmu-mcp)）：一个 Model Context Protocol 服务，把 tokenizer 暴露给编程智能体。默认带 **17 个 stdio 工具**（下载权重、校验输入、编码、检索/下载/检查 BrainRosetta 数据集、事件对齐、按条件选 token、解码并给质量指标、fMRI 重建、表示相似度比较），加 `--all-tools` 会再开 7 个可选分析工作流，另有 `--read-only` 只读模式。

注册进 agent 就一行：

```bash
claude mcp add --scope user brainmu -- /path/to/brainmu-mcp/scripts/run_stdio.sh
```

`./scripts/setup_env.sh` 会自动注册检测到的 Claude Code 或 Codex，Codex 也可以用 `codex mcp add brainmu -- ...`。长调用要在 `~/.codex/config.toml` 里把超时调大（指南建议 `tool_timeout_sec = 3900`）。

## 如果让编程 agent 来驱动，唯一按量付费的是模型调用

BrainToken 在本地跑，MCP 服务是 stdio 的——这里没有任何按 token 收费的托管 API。唯一计费的是那个替你挑 MCP 工具、读结果的 LLM，也就是一次普通的 Claude Code 或 Codex 会话。如果你本来就把这些工具指向某个网关，这里完全一样：Claude Code 认 `ANTHROPIC_BASE_URL` 和 `ANTHROPIC_API_KEY`，在 Poixe AI 上就是 `https://api.poixe.com`（Anthropic 协议不带 `/v1`），OpenAI 兼容客户端用 `https://api.poixe.com/v1`。2026 年 12 月 25 日查 Poixe 的 `/v1/models` 是 188 个 ID，价格按列表价 8 折结算，最低 5 美元起充。BrainToken 这套流程不挑模型——MCP 工具返回的是文件路径和数值摘要，只要模型会调工具，便宜的也够用。

## 别急着兴奋的地方

- **评测明确没做完**。智源说完整结果随 BrainMU 1.0 技术报告发布，在那之前「42/60」是厂商口径。
- **四个权重、四套词表**。人类 EEG 的 token 和小鼠脉冲的 token 不能直接比——共享词表是在一个模型的 8 个码本内部共享，不是跨物种共享。
- **它是 tokenizer，不是标签解码器**。发的模型是重建信号的；分类头是冻结特征上训的小读出层，智源自己的初步测试说的是「在多数任务上有竞争力」。
- **示例数据许可另算**。代码和权重是 Apache-2.0，`examples/data/` 里的样本数据各有自己的署名要求。
- **受众挺窄**。手上没有神经记录的话，除了自带的示例没什么可跑的。有意思的是设计思路本身：一套共享的离散词表，一个显式的量化步骤，再加一层 MCP，让 agent 来驱动分析。

## 参考来源

- [BrainToken 项目页（brainmu.com/braintoken）](https://brainmu.com/braintoken) 与 [brainmu.com](https://brainmu.com/)，2026-12-25 读取
- [GitHub — BAAI-Brain-Inspired-Group/braintoken](https://github.com/BAAI-Brain-Inspired-Group/braintoken)：README（权重表、架构、quickstart、1,328 token 的 EEG 示例、「系统评测正在进行」）、`docs/usage.md`
- [Hugging Face 集合 — baai-brain/braintoken-1221](https://huggingface.co/collections/baai-brain/braintoken-1221)
- [GitHub — BAAI-Brain-Inspired-Group/brainmu-mcp](https://github.com/BAAI-Brain-Inspired-Group/brainmu-mcp) 与 [docs/guide.md](https://github.com/BAAI-Brain-Inspired-Group/brainmu-mcp/blob/main/docs/guide.md)（17 个默认 stdio 工具、7 个可选工作流、客户端注册方式）
- [BrainRosetta 数据集目录](https://brainrosetta.baai.ac.cn/dataset)
- 第三方报道：[证券时报 — 智源发布并开源跨物种、多模态神经科学数据统一编码器 BrainToken（2026-12-25）](https://stcn.com/article/detail/4395642.html)；[36Kr](https://36kr.com/newsflashes/4127120731560451)；[网易 — 中国队重磅开源，DeepSeek和Claude全支持！「读脑」神器BrainToken来了](https://c.m.163.com/news/a/LF0DBADD0511ABV6.html)（1,000 个数据集、8.6 万个体、630 万神经元、89.9 万小时、115:1、r=0.9968、42/60、253 个数据集等通稿数字）
- [Poixe AI Claude Code 文档](https://docs.poixe.com/cn/use-cases/code/claude-code.md)（`ANTHROPIC_BASE_URL`、`ANTHROPIC_API_KEY`）与 [`/v1/models`](https://api.poixe.com/v1/models)（188 个 ID），2026-12-25
