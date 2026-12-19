---
title: "Loyal 6GB 本地部署：6.16GB 塞进 27B 模型，但 llama.cpp 得先打补丁"
pubDatetime: 2026-12-19T10:30:00Z
modDatetime: 2026-12-19T10:30:00Z
description: "Loyal AI 12 月 16 日在 Hugging Face 发布 Loyal 6GB：27B 三值量化模型，单文件 6.16GB（16-bit 原版 53.8GB 的 1/8.7），Apache 2.0，基于 Qwen3.8-27B，262K 上下文。要跑起来必须用指定 commit 的 llama.cpp 加 16KB 补丁；6.16GB 只是权重，KV 缓存另算。附配置、采样参数与实测注意事项。"
tags: [本地部署, llama-cpp, gguf, 量化模型, qwen]
draft: false
ogImage: "../../../assets/images/blog/loyal-6gb-cover.png"
---

![Loyal 6GB 在 Hugging Face 的模型页](../../../assets/images/blog/loyal-6gb-cover.png)

*LoyalAI/loyal-6gb 的 Hugging Face 模型页（2026-12-19 截图）。截图时仓库累计 147,378 次下载、518 个赞。*

**2026 年 12 月 16 日**，Loyal AI 在 Hugging Face 放出 **Loyal 6GB**（`LoyalAI/loyal-6gb`）：一个 **26.90B 参数**的模型，基于 Qwen3.8-27B，打包成**一个 6,163,839,520 字节的 GGUF 文件**（6.16 GB，约 5.74 GiB）。几乎所有权重都只存成 **-1、0、+1**（三值量化），官方说比 16-bit 的同款模型（53.8 GB）小 **8.7 倍**。协议 Apache 2.0。

定位是本地个人助手：模型卡说它「跑在你自己的电脑上」，保留 **262,144 Token** 上下文，回答前会思考，也能调用工具。

先说两个前提：这是**第一个 checkpoint**（官方写「我们还在训练」）；只有 **GGUF，没有 safetensors，也没有托管 API**。

## 6.16 GB 里装了什么

| 部分 | 格式 | 大小 |
|---|---|---:|
| Decoder 权重 | 三值（`TQ1_0`） | 5.13 GB |
| 输出头 | `Q3_K` | 0.55 GB |
| Token embeddings | `Q2_K` | 0.42 GB |
| 文件 | `loyal-6gb.gguf` | 6,163,839,520 字节 |

架构沿用 Qwen3.8-27B，模型卡描述为混合线性注意力 + 全注意力。参数大头（decoder 堆叠）是三值的，直接碰词表的两张矩阵给了 2–3 bit——量化误差会传到每个 Token 的地方，多花一点位宽是划算的。Tokenizer 和对话模板都在文件里，下一个文件就齐了。

## 真正的坑：主线的 llama.cpp 跑不了

大部分「6GB 跑 27B」的转发都没提这段。模型卡写明：三值权重是以**旋转基（rotated basis）**存的，llama.cpp 加载时必须做对应变换。你需要：

- 把 llama.cpp 切到 commit `1f1e6cb26a478c772d8d1c1d456f62ecd1a3be6c`（仓库 `runtime/llama-cpp-base-commit.txt` 里写着）
- 打上 **16 KB 的补丁** `runtime/llama-cpp-explicit-post.patch`：给 `explicit-post` Hadamard sign 模式加支持，并在 CUDA 的转换代码里补 `TQ1_0` 的反量化路径

官方步骤：

```bash
hf download LoyalAI/loyal-6gb --local-dir loyal-6gb

git clone https://github.com/ggml-org/llama.cpp && cd llama.cpp
git checkout $(cat ../loyal-6gb/runtime/llama-cpp-base-commit.txt)
git apply ../loyal-6gb/runtime/llama-cpp-explicit-post.patch
cmake -B build -DGGML_CUDA=ON && cmake --build build -j --target llama-server
```

手头现成的 llama.cpp 或 Docker 镜像，直接加载大概率报错或读错——这个补丁不是可选项。CPU 构建去掉 `-DGGML_CUDA=ON`，启动时加 `--gpu-layers 0`。

## 6.16 GB 只是权重，不是你需要的显存

模型卡说得很直白：「The weights take 6.16 GB on their own.」262K 上下文要的 KV 缓存得另外算，README 只给了一句「KV 缓存放不下就把 `--ctx-size` 调小」。

有第三方文章翻了配置估算：262K 上下文的 KV 缓存 f16 约 **16 GiB**、q8_0 约 **8.5 GiB**、q4_0 约 **4.5 GiB**（按 Qwen3.8-27B 的层结构推的社区估算，不是官方数字）。也就是说「6 GB 的模型」真把窗口开到 262K，显存照样能要 20 GB 以上。先从短上下文跑起。

![Loyal 6GB 的基准测试表](../../../assets/images/blog/loyal-6gb-2.png)

*Loyal 6GB 模型卡上的基准表，对照 Bonsai 2.5 27B 与 16-bit 的 Qwen 3.8 27B（2026-12-19 截图）。*

## 基准成绩：全是厂商自己那张表

| 能力 | 基准 | Qwen 3.8 27B（16-bit） | Bonsai 2.5 27B | Loyal 6GB |
|---|---|---:|---:|---:|
| 指令遵循 | IFEval | 91.3 | 90.8 | **91.8** |
| 新规则指令遵循 | IFBench | 71.0 | 71.0 | **75.9** |
| 解决用户问题 | τ²-bench | 80.6 | 82.0 | **82.4** |
| 工具调用 | BFCL v3 | 71.2 | 72.6 | **76.2** |
| 工具与记忆 | BFCL v4 | 70.8 | 67.2 | **75.0** |
| 完成任务 | τ³-bench | 72.8 | 73.9 | **84.2** |

我们自己没跑过，数字全是 Loyal 给的；三值 27B 在工具用上反超自己的 16-bit 底座，这个结果不常见，值不值得换得在你自己的任务上测。模型卡里还有一条脚注要看清：τ²-bench 那次是 `presence_penalty 1.5`，且三值权重**展开成了 BF16** 跑的——不是全程纯 1.7-bit 的成绩。

## 跑起来的推荐参数

带工具调用的对话：`temperature 1.0`、`top-p 0.95`、`top-k 20`、`min-p 0`、`presence_penalty 1.5`。如果模型开始改乱人名、ID 或必须原样复述的代码，把 presence penalty 往 0 降。

```bash
./build/bin/llama-server \
  --model ../loyal-6gb/loyal-6gb.gguf \
  --alias loyal --ctx-size 262144 --gpu-layers 99 \
  --flash-attn on --jinja --reasoning-format deepseek \
  --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0 \
  --presence-penalty 1.5 --host 127.0.0.1 --port 8080
```

起好后 `http://127.0.0.1:8080` 是聊天界面，`/v1` 是 **OpenAI 兼容 API**。思考默认开着，单次请求传 `"chat_template_kwargs": {"enable_thinking": false}` 可关。

## 适合谁，不适合谁

如果你要的是「数据不出本机」，一个 27B 级别、6 GB 下载、本地就讲 OpenAI 协议的模型值得一试——一张 H100 或者大显存消费卡配短一点的上下文比较现实。如果你只是想用 27B 模型、怎么跑都行，为了一个还在训练中的 checkpoint 长期维护打过补丁的 llama.cpp 分支，成本不低。

Loyal 6GB 目前没有托管端点。云端要调 Qwen 系，[Poixe AI](https://poixe.com/pricing) 一把 OpenAI 兼容 Key 就能用 `qwen3-8b`、`qwen3-32b`、`qwen3-235b-a22b` 这些模型（站上 186 个模型，官网价 8 折，$5 起充），本地这份代码把 base_url 改过去就能切。

## 参考来源

- Loyal AI, "Loyal 6GB" 模型卡与 README（Hugging Face，2026-12-16 发布，2026-12-19 访问）：https://huggingface.co/LoyalAI/loyal-6gb
- Loyal AI 运行时文件（指定 llama.cpp commit 与补丁）：https://huggingface.co/LoyalAI/loyal-6gb/tree/main/runtime
- Hugging Face 模型 API 元数据：创建于 2026-12-16，近一月 147,378 次下载、518 个赞（2026-12-19 查询）：https://huggingface.co/api/models/LoyalAI/loyal-6gb
- 第三方对 262K 上下文 KV 缓存的估算（社区文章，非官方）：https://dev.to/ai_maya_063fc568e157562fd/loyal-6gb-a-27b-ternary-model-in-616-gb-but-the-262k-context-it-advertises-needs-about-22-gib-5e65
- Poixe AI 价格与模型列表（2026-12-19 访问）：https://poixe.com/pricing · https://api.poixe.com/v1/models
