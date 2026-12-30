---
title: "vLLM-Omni 上云 TPU：FLUX、Qwen-Image、Wan、LTX-2 能跑在 TPU v7x 上了（2026 年 12 月）"
pubDatetime: 2026-12-30T04:20:00Z
modDatetime: 2026-12-30T04:20:00Z
description: "2026-12-30 vLLM 发布 vllm-omni-torchtpu 0.34.0，把 vLLM-Omni 的图片/视频生成栈搬到 Google Cloud TPU v7x（Ironwood）：FLUX.1、FLUX.2 klein、Qwen-Image、Qwen-Image-Edit、Wan 2.1/2.2、LTX-2，单机最多 8 颗 TPU，Pallas kernel + 可选 torch.compile。安装命令、serve 参数、模型支持矩阵和还没做完的部分。"
tags: [vllm, tpu, diffusion, video-generation, open-source]
draft: false
ogImage: "../../../assets/images/blog/vllm-omni-cloud-tpu-cover.png"
---

![vLLM-Omni on Cloud TPU 公告头图](../../../assets/images/blog/vllm-omni-cloud-tpu-cover.png)

*vLLM 官方公告头图：在 Cloud TPU 上做图片和视频生成（vLLM 博客，2026-12-30）。*

**2026 年 12 月 30 日**，vLLM 项目发布了 vLLM-Omni 的第一个 Cloud TPU 后端。vLLM-Omni 是 vLLM 的多模态兄弟项目，负责图片、视频、音频模型的推理；这次以 **`vllm-omni-torchtpu` 0.34.0** 包的形式发布，接在 10 月那篇 [vLLM TorchTPU](https://vllm.ai/blog/2026-10-20-vllm-torchtpu) 的基础上，作者署名是 Google 与 Inferact 团队。

一句话概括：vLLM-Omni 的 diffusion 流水线和调度器现在**不用改一行模型代码**就跑到 TPU v7x（Ironwood）上，验证了 **FLUX、Qwen-Image、Wan、LTX-2** 四个模型家族，**单机最多 8 颗 TPU v7x**，API 层面没有新东西。

## 现在能跑什么

![vLLM 博客里的模型支持表](../../../assets/images/blog/vllm-omni-cloud-tpu-2.png)

*公告里的模型支持矩阵（2026-12-30 截图）：每个 PR 的 CI 只覆盖三个 checkpoint，其余只在 nightly 跑。*

| 任务 | 模型 | PR CI | Nightly |
|---|---|---|---|
| 文生图 | FLUX.1 schnell | Yes | Yes |
| 文生图 | FLUX.1 dev、FLUX.2 klein 4B、Qwen-Image | No | Yes |
| 图片编辑 | Qwen-Image-Edit | Yes | Yes |
| 图片编辑 | Qwen-Image-Edit-2511 | No | Yes |
| 文生视频 | Wan 2.1 T2V 1.3B | Yes | Yes |
| 文生视频 | Wan 2.1 T2V 14B、LTX-2 | No | Yes |
| 图生视频与 VACE | Wan 2.1（I2V 480P/720P、VACE 1.3B）、Wan 2.2（I2V A14B、TI2V 5B） | No | Yes |

CI 这一列要读两遍。只有 **FLUX.1 schnell、Qwen-Image-Edit、Wan 2.1 T2V 1.3B** 在每个 PR 上都跑；FLUX.1 dev、FLUX.2 klein 4B、Qwen-Image、Wan 2.1 14B、LTX-2 以及所有图生视频 checkpoint 都是 nightly 覆盖——验证过，但没有按每次提交把关。

## 安装与起服务

环境要求：TPU v7x 主机上的 **Python 3.12**，两个包版本必须一致（它们运行时 patch vLLM，必须对同一个 vLLM 版本编译）：

```
pip install --extra-index-url https://download.pytorch.org/whl/cpu \
  "vllm-torchtpu==0.34.0" "vllm-omni-torchtpu==0.34.0"
```

挂 PyTorch 的 CPU 索引是故意的，避免 CUDA wheel 被装到 TPU 机器上。也有现成镜像：`docker pull vllm/vllm-omni-torchtpu:v0.34.0`。

在 `v7x-8`（8 颗）主机上起 Wan 2.2 图生视频：

```
vllm serve Wan-AI/Wan2.2-I2V-A14B-Diffusers --omni \
  --cfg-parallel-size 2 --ulysses-degree 4 \
  --stage-init-timeout 600 --init-timeout 1800 --port 8000
```

API 服务器就是那套 **OpenAI 兼容**接口，视频生成走 multipart 的 `/v1/videos/sync`：

```
curl -s http://localhost:8000/v1/videos/sync \
  -F "prompt=A serene cinematic drone shot gliding over snow-covered pagodas at sunrise" \
  -F "input_reference=@input.png" \
  -F "width=832" -F "height=480" -F "num_frames=81" -F "fps=16" \
  -F "num_inference_steps=40" -F "guidance_scale=5.0" -F "seed=42" \
  -o output.mp4
```

## 实现方式

插件是 out-of-tree 的，架在 `vllm-torchtpu-core` 之上，装完 vLLM-Omni 会自动检测到。diffusion 引擎、worker、model runner、调度器和 API server 全都是原样运行，插件只补 TPU 那一层：TPU attention、Pallas kernel 和分布式初始化。

- **Pallas flash attention** 是默认的 diffusion attention 后端，PyTorch SDPA 作为回退。
- 为 Wan 提供了**融合的 QK-norm + RoPE kernel**。
- 模型**默认 eager 模式**；`export VLLM_OMNI_COMPILE=regional`（或 `full`）会用 `torch.compile` 编译 FLUX、Qwen-Image、Wan 的 transformer。LTX-2 的编译还在路线图上。

并行有四个维度，目前都在单机内：张量并行（`--tensor-parallel-size`）、CFG 并行（`--cfg-parallel-size`，拆条件和无条件两条 guidance）、Ulysses 序列并行（`--ulysses-degree`）和 ring attention（`--ring-degree`）。**多机服务还不支持**。

## 需要注意的坑

- **首个请求会编译**：TPU 上每种新的分辨率、帧数、步数都要重新编译一次。测延迟前先发一个 warm-up 请求，否则你量到的是编译时间。
- **版本锁死**：`vllm-torchtpu` 与 `vllm-omni-torchtpu` 必须同版本、且对同一个 vLLM 版本编译。
- **只支持 Python 3.12 和 TPU v7x**。仓库是 Apache-2.0，但很新（2026-11-18 才建），变化会快。
- **最多 8 颗**：想把大视频模型切到整片 TPU slice 上，那还属于「What's next」，不是今天。
- **LTX-2 不能编译**，缓存优化也没做：shape bucketing、TeaCache、Cache-DiT、FP8 和语音模型支持都在未来列表里。

## 路线图上有什么

公告点名接下来要移植 **MiniMax-H3** 和 **HunyuanVideo 1.5**，另外还有跨出单机的多机服务、TPU v6e 的 diffusion serving 配方、LTX-2 的 `torch.compile`、shape bucketing、缓存、FP8 和语音模型。测试分两层：每个 PR 在 TPU v7x 上跑 CI，外加单芯片/多芯片 nightly，输出会和 diffusers 的参考结果比对。

## 对调用 API 的人有影响吗

几乎没有。Poixe 的 `/v1/models`（2026-12-30 核对 188 个 ID）列的是 Claude、Gemini、GPT、DeepSeek 这类对话模型和少量 Gemini 图片模型，**没有 FLUX、没有 Wan、也没有 LTX**。要 FLUX 或 Wan 级别的视频生成，还是得自己托管——这次只是给自托管多开了一条硬件路线（GPU 之外多了 TPU），代价是单机上限和更短的已验证模型清单。如果只是要一个图片模型 API，租八颗 TPU v7x 肯定不比按次调用便宜。

仓库与文档：[vllm-omni-torchtpu](https://github.com/vllm-project/vllm-omni-torchtpu/tree/releases/v0.34.0)、[Supported Models & Features](https://github.com/vllm-project/vllm-omni-torchtpu/blob/main/docs/supported_models.md)、[Docker Hub](https://hub.docker.com/r/vllm/vllm-omni-torchtpu/tags)。

## 参考来源

- vLLM Blog，[Introducing the Cloud TPU Backend for vLLM-Omni: Image and Video Generation](https://vllm.ai/blog/2026-12-30-vllm-omni-torchtpu)（2026-12-30）
- vLLM 项目，[vllm-omni-torchtpu releases/v0.34.0](https://github.com/vllm-project/vllm-omni-torchtpu/tree/releases/v0.34.0)（Apache-2.0；仓库信息 2026-12-30 读取）
- vLLM Blog，[Introducing vLLM TorchTPU](https://vllm.ai/blog/2026-10-20-vllm-torchtpu)（2026-10-20）
- Poixe AI，`GET https://api.poixe.com/v1/models`（188 个模型 ID，2026-12-30 读取）与[价格页](https://poixe.com/pricing)
