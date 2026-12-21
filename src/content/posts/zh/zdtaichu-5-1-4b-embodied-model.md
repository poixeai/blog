---
title: "紫东太初开源 ZDTaichu5.1-4B：参数砍半到 4B，14 项评测平均 71.06，抓取失败后会自己换策略（2026 年 12 月）"
pubDatetime: 2026-12-21T09:25:00Z
modDatetime: 2026-12-21T09:25:00Z
description: "紫东太初 12 月 21 日发布并开源的 ZDTaichu5.1-4B：Qwen3.5-4B 加 C-RADIOv4-H 视觉编码器，14 项多模态与空间评测平均 71.06，LIBERO-PRO 85.00%，权重已上 Hugging Face 与 ModelScope；附 vLLM 启动命令、两张必须在发布前看清的数字，以及许可证要往上查两层。"
tags: [具身智能, 开源模型, 机器人, 多模态, 紫东太初]
draft: false
ogImage: "../../../assets/images/blog/zdtaichu-5-1-4b-cover.jpg"
---

![ZDTaichu5.1-4B 项目页上的双臂机器人：插放试管并操作移液器](../../../assets/images/blog/zdtaichu-5-1-4b-cover.jpg)

*ZDTaichu5.1-4B 项目页里的真机画面：双臂机器人插放试管、配合移液器操作。项目页说同一套 4B 权重通过 PyRUA 执行框架，可以驱动带夹爪或灵巧手的双臂机器人。*

12 月 21 日上午，紫东太初发布并开源 **ZDTaichu5.1-4B**，一个面向「物理世界理解与长程具身行动」的 4B 多模态具身基座模型。紫东太初由中国科学院自动化研究所、武汉人工智能研究院等联合研发，据证券时报，这次发布方是中科紫东太初（北京）科技有限公司。上一代 ZDTaichu5.0 是 9B，新模型参数规模缩小一半以上，团队公布的 14 项综合评测平均分是 **71.06**，比 9B 那版（69.36）还高。

## 规格一览

| 项目 | 数值 |
|---|---|
| 语言主干 | Qwen3.5-4B 解码器 |
| 视觉主干 | C-RADIOv4-H（动态分辨率）+ Pixel Shuffle + MLP 投影 |
| 输入 | 文本、单视角/多视角图片、两帧联合编码的视频 |
| 输出 | 自然语言推理、结构化任务规划、可执行的 Python 机器人控制代码 |
| 上下文 | 最长 256K tokens |
| 权重体积 | 4 个分片 + 单独的 `model-video.safetensors`，合计约 11.3 GB（`totalFileSize` 11,304,890,108 字节）；safetensors 索引合计 5,652,353,536 参数（BF16） |
| 执行框架 | PyRUA：调用 VLA 技能工具，或直接控制末端执行器（Direct EEF Control） |
| 评测场景 | LIBERO-PRO、RoboTwin 2.0、RoboCasa365、RoboDojo（均为仿真） |
| 代码许可 | GitHub 仓库为 Apache-2.0；权重沿用上游条款，见下文 |
| 2026-12-21 查询 | GitHub 12 star、0 fork，建于 12-18；Hugging Face 1 个 like、0 次下载 |

它的卖点不是参数量。一个 4B 解码器加一个 RADIO 系视觉编码器，单张服务器 GPU 就能跑起来；项目页称同一套权重覆盖单臂操作、双臂协作、长程家务和记忆类任务，并能接入遨博、松灵、睿尔曼的真机。国内媒体还提到算力适配：英伟达平台之外，支持曙光、壁仞、昇腾。

## 分数怎么读：全是团队自测，对照列取自同一张表

下面每个数字都来自紫东太初自己的模型卡和项目页，属于**厂商自报**。表里其他模型的列，是团队在自己表里复现/引用的各家公开成绩，不是各家官方模型卡的原表数字——只能在同一张表内横着看，不要当成跨机构排行榜。

| 设置 | 模型 | LIBERO-PRO | RoboTwin 2.0 | RoboCasa365 |
|---|---|---:|---:|---:|
| 启用 VLA 工具 | GPT-6 Astra | 88.00 | 66.80 | 56.40 |
| 启用 VLA 工具 | **ZDTaichu5.1-4B（4B）** | **85.00** | **64.00** | 46.80 |
| 启用 VLA 工具 | Qwen3.8-Flash-Next | 75.00 | 62.00 | 37.20 |
| 启用 VLA 工具 | DeepSeek-V4.1-Flash-1017 | 70.50 | 57.60 | **47.10** |
| 启用 VLA 工具 | Qwen3.5-27B | 38.10 | 20.80 | 32.00 |
| 启用 VLA 工具 | Qwen3.5-4B | 13.50 | 14.00 | 26.80 |
| 直接控制末端 | GPT-6 Astra | 82.00 | 66.40 | 36.40 |
| 直接控制末端 | **ZDTaichu5.1-4B（4B）** | **83.10** | 41.60 | 14.80 |
| 直接控制末端 | Fast RUA-27B* | 83.00 | 41.20 | 11.47 |
| 直接控制末端 | TinyAstral-4B | 78.30 | **62.80** | — |

14 项榜单的平均分是这次最大的数字：4B 模型 71.06，同表里 Qwen3.5-4B 是 62.13、Gemma-4-31B 66.13、GPT-6-Luna 69.27、自家上一代 9B 69.36、Gemini-4-Hydrogen 70.02。在 7 项空间与具身评测上，团队称平均领先 Qwen3.5-4B 15.63 分。另有 5 项具身空间评测（RoboSpatial-Home、VSI-Bench、ViewSpatial、ERQA、CV-Bench）平均 64.57，同表领先 Cosmos3 Nano 的 61.52。

有一个数字必须和开源权重分开看：项目页突出展示的 RoboDojo 专用版成绩 38.77 完成度 / 34.17% 成功率，**不是**开源权重跑出来的。专用版权重没有开源。开源通用权重在同一设置下是 25.28 / 17.62%，对照 Fast RUA-27B* 的 22.03 / 17.33%。

## 「失败后自己换策略」是怎么实现的

两点。第一点是代码即策略（Code as Policy）：子目标和分支写成 Python，由执行框架直接跑，滑脱可以在同一次调用里触发重新抓取，不用再开一轮模型推理：

```python
if not object_moves_with_gripper(obs):
    replan_grasp(estimate_pose(obs))      # 滑脱 → 重新抓
elif insertion_blocked(state):
    retract_and_realign_eef(delta_pose)   # 卡住 → 退回重对位
```

第二点是用失败轨迹训练。团队在仿真反馈里标注「纠偏示范」和「子目标示范」两类数据。据第一财经和上海证券报，引入这两类失败经验数据后，RoboDojo 上平均任务完成度提升 3.26 分、成功率提高 2.51%；另一组长程任务实验中，从出错位置继续执行比从头重来，模型调用次数减少约 37%。上海证券报还讲了一次双臂测试：机器人连续四次抓玩具车失败，模型靠视觉反馈判断原策略失效，主动切换控制方式、调整夹爪角度，最后抓到了——这是演示，不是基准。

![ZDTaichu5.1-4B 架构：C-RADIOv4-H 视觉编码器、Pixel Shuffle 加 MLP 投影、4B 决策解码器](../../../assets/images/blog/zdtaichu-5-1-4b-arch-zh.png)

*项目页的架构图：图像与视频 token 经 C-RADIOv4-H 提取后合并投影进语言空间，由 4B 解码器回答问题、做空间推理、规划动作或调用工具。*

## 本地怎么跑

单独推理时，transformers 版本有明确区间：

```bash
pip install "transformers>=5.17,<5.20" torch torchvision accelerate timm decord pillow
```

加载时要 `trust_remote_code=True`。要开 OpenAI 兼容服务，模型卡给了现成镜像（下面是 x86 + 英伟达；另有 `-arm64` 和曙光 DCU 的 `-hcu` 标签）：

```bash
docker run -d --name taichu51 --gpus all --network host --ipc host \
  -v /path/to/ZDTaichu5.1-4B-Model:/models/ZDTaichu5.1-4B:ro \
  --entrypoint /bin/bash \
  registry-dx.wair.ac.cn/taichu-public/vllm-openai:v0.26.0.zdtaichu_5_1-x86 -c \
  'vllm serve /models/ZDTaichu5.1-4B \
    --served-model-name taichu --port 8000 \
    --trust-remote-code \
    --reasoning-parser qwen3 \
    --enable-auto-tool-choice --tool-call-parser qwen3_coder'
```

起来后接口在 `http://127.0.0.1:8000/v1`，模型名填 `taichu`。

## 四个容易踩的点

1. **「4B」指的是解码器。** safetensors 索引合计 56.5 亿参数，加上独立视频权重后磁盘占用约 11.3 GB，权重分 4 个分片再加一个 `model-video.safetensors`。按整包算显存，别按 4B 算。
2. **最好看的 RoboDojo 成绩是闭源的。** 38.77 / 34.17% 属于没开源的专用版；真机部署脚本在仓库里也还写着「coming soon」，现在能拿到的是 SFT/RL 训练流程和四个仿真评测框架。
3. **许可证要往上查两层。** GitHub 代码是 Apache-2.0，但模型卡写明权重遵守上游条款：Qwen3.5（Apache-2.0）和 C-RADIOv4-H 编码器（NVIDIA Open Model License Agreement）。要做商用机器人方案，两份都得看。
4. **起服务要带三个针对这个模型的参数。** 不加 `--reasoning-parser qwen3`，思考内容会混进回答；工具解析器是 `qwen3_coder`（和 Qwen 编码模型同一个）；架构是自定义的 `zdtaichu5_1` 类，`--trust-remote-code` 必须给。

## 要不要找一个托管接口

不用找：ZDTaichu5.1-4B 只能自己部署。2026-12-21 查 Poixe 的 `/v1/models`，186 个模型 id 里没有 ZDTaichu 系列（Poixe 文档也说平台目前以文本对话模型为主），所以现在也没法通过聚合网关调到它。网关能提供的是同一套客户端写法：上面的 vLLM 服务和 Poixe（`https://api.poixe.com/v1`）都是 OpenAI 兼容接口，换 `base_url` 和 `model` 就能在本地 GPU 和托管 key 之间搬，调用代码不用重写。

## 参考来源

- [ZDTaichu5.1-4B 项目页](https://taichu-ai.github.io/ZDTaichu5.1-4B) — 架构、评测表格、真机部署、开源清单
- [TaichuAI/ZDTaichu5.1-4B（Hugging Face）](https://huggingface.co/TaichuAI/ZDTaichu5.1-4B) — 模型卡、快速上手、vLLM 命令、许可说明
- [Taichu-AI/ZDTaichu5.1-4B（GitHub）](https://github.com/Taichu-AI/ZDTaichu5.1-4B) — Apache-2.0 代码、SFT/RL 流程、四套仿真评测
- [TaichuAI/ZDTaichu5.1-4B（ModelScope）](https://www.modelscope.cn/models/TaichuAI/ZDTaichu5.1-4B)
- [第一财经：紫东太初发布并开源 ZDTaichu5.1-4B](https://www.yicai.com/news/103499149.html)（2026-12-21）— 3.26 分、2.51%、调用次数减少约 37%
- [上海证券报：紫东太初开源新一代具身大模型 参数规模缩小逾一半](https://www.cnstock.com/commonDetail/845349)（2026-12-21）— 双臂抓玩具车演示、国产算力与机器人品牌
- [证券时报：紫东太初发布 ZDTaichu5.1-4B](https://www.stcn.com/article/detail/4389487.html)（2026-12-21）— 发布方名称
- 2026-12-21 实测：Hugging Face API `createdAt 2026-12-18T15:55:29Z`、`lastModified 2026-12-21T02:00:41Z`、safetensors 合计 5,652,353,536 参数、1 like / 0 downloads；GitHub API 12 star、0 fork、Apache-2.0；Poixe `GET https://api.poixe.com/v1/models` 返回 186 个 id，无 `zdtaichu`
