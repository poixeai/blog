---
title: "Meta 开源 Stem Fission：一首歌拆成 4 轨，7 GB 显存，MUSDB18-HQ 平均 cSDR 14.97 dB"
pubDatetime: 2026-12-29T12:30:00Z
modDatetime: 2026-12-29T12:30:00Z
description: "facebookresearch 12 月 28 日开源 Stem Fission：代码和权重都是 MIT，三档模型 444M 到 1034M 参数，MUSDB18-HQ 四轨平均 cSDR 14.97 dB，盲听测试里人声轨评分与真值持平。安装命令、显存需求、和几个坑。"
tags: [open-weights, audio, music, model-release, local-models]
draft: false
ogImage: "../../../assets/images/blog/stem-fission-music-source-separation-cover.png"
---

![GitHub 仓库 facebookresearch/stem-fission：README 里的 v1-Large、v1-Small、dereverb-v1-Large 三档模型表，316 stars](../../../assets/images/blog/stem-fission-music-source-separation-cover.png)

*2026-12-29 的 Stem Fission 仓库：MIT 协议、一个贡献者、316 stars、20 forks。*

Meta 的研究团队 12 月 28 日在 GitHub 放出 Stem Fission，当晚就上了 Hacker News（124 分）。它做的是音乐分轨：给它一首做好的歌，它拆出人声、鼓、贝斯和其他乐器四条轨。代码和权重都是 MIT——2026 年做音频工具，真正被人在意的就是这一条。

它的说法很具体、也能验证：MUSDB18-HQ 标准四轨基准上刷新 SOTA，盲听测试里人耳给人声轨的打分和真值分轨持平。

## 三档模型，一条命令

| 模型 | 输入 | 输出轨 | 参数 | 下载 | bf16 显存 |
| --- | --- | --- | --- | --- | --- |
| `v1-Large`（默认） | 整首歌 | vocals、drums、bass、other | 1034M | 4.1 GB | 7 GB |
| `v1-Small` | 整首歌 | vocals、drums、bass、other | 444M | 1.8 GB | 4 GB |
| `dereverb-v1-Large` | 已分离的人声 | vocals、reverb | 909M | 3.6 GB | 7 GB |

`v1-Small` 是消费级硬件选项，速度大约是 Large 的 **40 倍**。`dereverb-v1-Large` 干的是另一件事：把已经单独拿出来的人声再拆成「干声」和「混响」，适合现场录音分完轨之后再过一遍。

![Hugging Face 上 facebook/stem-fission 模型卡：三档权重的对比表和两行安装命令](../../../assets/images/blog/stem-fission-music-source-separation-2.png)

*Hugging Face 模型卡（2026-12-29 截图）：同一张三档权重表，加两行安装命令；推理面板写着 "This model isn't deployed"。*

安装就一条 `uv` 命令，Python 3.11 以上，强烈建议有 GPU：

```bash
uv tool install --python 3.12 git+https://github.com/facebookresearch/stem-fission
stem-fission song.wav
```

跑完会在 `separated/song/` 下写出 `vocals.wav`、`drums.wav`、`bass.wav`、`other.wav`，32 位浮点、长度和采样率跟原曲一致。WAV 开箱即用，FLAC/MP3 需要装 TorchCodec 的系统库；权重首次使用时自动下载。也有 Python 用法：`StemSeparator.from_pretrained("v1-Large", stems=["vocals","other"])`，方便接进自己的流水线。

## MUSDB18-HQ 上的数字

论文（arXiv 2612.27694，12 月 17 日提交）给的数：

| 指标 | 分数 |
| --- | --- |
| 四轨平均 cSDR | **14.97 dB** |
| 人声 cSDR | 15.30 |
| 鼓 cSDR | 16.84 |
| 贝斯 cSDR | 15.68 |
| 其他 cSDR | 12.05 |
| 严格 museval 联合协议平均 | 14.48 dB |

这里要分开看两件事：`cSDR` 和更严格的 `museval` 联合协议是两套口径，14.97 对 14.48；跟老表格比之前先看它用的是哪一列，别把 0.5 dB 的差别算成提升。另外「和真值一样好」这句来自团队自己做的盲听测试（几百份人声轨评分），不是第三方实验室的结论。

## 原理，一段话说完

大多数分轨模型是纯监督训练，需要「混音 + 分离好的轨道」成对的数据，而干净的分轨很贵。Stem Fission 换了个思路：用一个在几百万首歌上自监督预训练、从没见过干净分轨的基础模型 **PupuM2D** 抽特征，再让分离器以这些特征为条件做分离。论文里还做了单变量消融——条件骨干、编码器规模、频谱前端、频带数、Transformer 结构、时间上下文逐个换——如果你自己想训音频模型，这部分比榜单更值得读，也是它能泛化到训练集外的原因。

## 你真会去动的速度旋钮

歌曲按**重叠的 8 秒块**处理，`v1-Large` 还能做多轮细化：

| `--quality` | 轮数（Large） | 每样本块数 | Large 耗时 | Small 耗时 |
| --- | --- | --- | --- | --- |
| `medium` | 1 | 2 | 1× | 1× |
| `high` | 3 | 2 | 3× | 1× |
| `highest` | 3 | 4 | 6× | 2× |

`v1-Small` 默认 `medium`，其他默认 `highest`。`v1-Large` 每条轨跑一个网络，所以只要 `--stems vocals` 时耗时是三分之一；`v1-Small` 是联合分离，没有这个捷径。

## 几个坑

**1. MIT 管的是模型，不是音乐。** 权重和代码用宽松协议，跟你喂进去的录音没关系。拆一首你没有版权的歌，词曲和录音制作者权原样不动。音频编码器来自 PupuM2D，同样是 MIT，所以这套栈本身是干净的。

**2. 有两轨是「减出来」的。** `v1-Large` 的 `other` 轨和 `dereverb-v1-Large` 的 `reverb` 轨，是用总和减去其他轨算出来的，不是独立网络预测的。`other` 听起来像混音的相位残渣，原因就在这。

**3. 参考实现不是快路径。** README 自己说了：换成调优过的 kernel 还能明显提速。`highest` 档 Large 要 3 轮 × 4 组块，是一首歌 `medium` 档的 6 倍计算量。

**4. 没有托管 API。** Hugging Face 的推理面板写着 "This model isn't deployed"，挂的 Space 是社区做的。中转这边，Poixe 的 `GET /v1/models` 在 2026-12-29 返回 188 个 ID，里面没有任何音频类模型——它的多媒体 ID 都是图像生成（Nano Banana、Gemini 图像系），没有能吃音频文件的接口。所以只能自己跑：4–7 GB 显存，一张 3060 级显卡或 M 系列 Mac 就够。

**5. 论文是预印本，仓库刚开五天。** 三个 commit、一个贡献者、12 月 23 日建库。仓库里有测试、变更日志和行为准则，比多数发布第五天的项目齐全，但接口还在动，做好心理准备。

## 放在你的流程里

如果你的流程是「下载音频 → 发布前做后期」，Stem Fission 等于把一个收费的分轨 API 换成本地一步：每多处理一分钟都不增加成本。如果你还要在上面叠功能——标题、简介、摘要、元数据——那是另一个文本模型调用的事；Poixe 的 188 个模型按官方价 × 0.8 计费、$5 起充、约 106 个能免费试，但没有一个会帮你分轨。

| 你要干的事 | 用什么 |
| --- | --- |
| 把一首歌拆成 4 轨 | 本地跑 Stem Fission（`v1-Large` 7 GB 显存） |
| 预算紧、要批量跑几百首 | `v1-Small` + `medium`，4 GB 显存 |
| 去掉已分离人声里的混响 | `dereverb-v1-Large` |
| 围绕音频写文案、标签、元数据 | 中转上的便宜文本模型 |

## 参考来源

- GitHub：`facebookresearch/stem-fission`（316 stars、20 forks、MIT，2026-12-29 20:23 查）；README：模型、质量档位、安装、权重
- Hugging Face：`facebook/stem-fission` 模型卡（三档权重、显存表、MIT 与 PupuM2D 说明、"This model isn't deployed"）
- 论文：arXiv 2612.27694《Stem Fission: Source Separation Using Pre-learned Embeddings》（2026-12-17 提交）摘要与基准数字
- Hacker News："Show HN: Stem Fission, a new music source separation model"，124 分，2026-12-28
- Poixe AI：`GET https://api.poixe.com/v1/models`（188 个 ID，2026-12-29）、`price_v2` 0.8 档
