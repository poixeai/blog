---
title: "原力灵机开源 DM1-Flash：5B 机器人模型真机成功率 62.92%，每小时完成任务是 GPT-6.3 Astra 的 11 倍（2026 年 12 月）"
pubDatetime: 2026-12-28T08:40:00Z
modDatetime: 2026-12-28T08:40:00Z
description: "原力灵机（Dexmal）12 月 28 日按 Apache 2.0 开源 50 亿参数具身模型 DM1-Flash：自建 178 项真机评测 534 次试验成功 336 次（62.92%），单次成功 64.25 秒、每小时 24.86 次。成功率低于 GPT-6.3 Astra 的 74.16%，但单位时间吞吐是它的 11 倍；公开基准 RoboChallenge Zero 只有 35.00%。"
tags: [open-weights, robotics, embodied-ai, huggingface, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/dexmal-dm1-flash-5b-robot-model-cover.jpg"
---

![原力灵机 DM1-Flash 官方横幅：DM1-Flash — Towards Dexterous Intelligence](../../../assets/images/blog/dexmal-dm1-flash-5b-robot-model-cover.jpg)

*原力灵机放在 OpenDM 仓库里的 DM1-Flash 官方横幅（README 原图，2026-12-28 下载）。*

12 月 28 日，具身智能公司原力灵机（Dexmal）把 **DM1-Flash** 放出来了：一个 50 亿参数的机器人基础模型，权重和推理代码在 GitHub（`dexmal/opendm`）、Hugging Face 和 ModelScope 同步开源，Apache 2.0。国内通稿的标题都盯着同一个数字——自建 178 项真机任务、534 次试验成功 336 次，零样本成功率 **62.92%**。

更值得看的是它跟谁比、以及怎么比的：同一张表里，GPT-6.3 Astra 的成功率是 74.16%，但完成一次成功任务平均要 1,028.37 秒，一小时只能成功 2.26 次；DM1-Flash 是 64.25 秒、24.86 次。

## 这次放出来的是什么

| 项目 | 内容 |
| :--- | :--- |
| 模型 | DM1-Flash（中文报道也写作 DM1.0-Flash），50 亿参数（HF safetensors 计 5,399,509,568 个 F32 参数） |
| 基座 | 模型卡标注 `base_model: Qwen/Qwen3.5-4B` |
| 许可 | Apache 2.0 |
| 仓库 | GitHub `dexmal/opendm`（2,602 star、162 fork，2026-12-28 16:25 CST 查 GitHub API）；HF `Dexmal/DM1-Flash`；ModelScope 同名 |
| 推理运行时 | 配套开源框架 Dexinf（Rust + CUDA），Docker 镜像 `dexmal/dexinf:runtime-0.1.0` |
| 显卡 | 单张 RTX 4090（24GB）两种模式都实测过；另支持 RTX PRO 6000 Blackwell、H100 80GB HBM3（只验证了 GPU 识别） |
| 资源 | 启动时约需 21 GiB 空闲宿主内存，模型占 20.2 GiB 磁盘 |
| 接口 | HTTP `POST /v1/infer`，按 30 Hz 一次输出 50 步动作；`mode=no_cot` 直接出动作，`mode=cot` 先吐思考文本 |
| 机型 | 9 种 `robot_type` 配置（piperx、aloha、arx5、yam、dosw1、franka、so101、so101_nexarm、nexarm） |

![GitHub 上的 dexmal/opendm 仓库页：Apache-2.0、2.6k star、README 首图就是 DM1-Flash 横幅](../../../assets/images/blog/dexmal-dm1-flash-5b-robot-model-2.png)

*GitHub 上的 `dexmal/opendm`：Apache-2.0、2.6k star、162 fork，截图 2026-12-28。*

## 62.92% 是哪来的，跟谁比

这是**原力灵机自己建的**零样本真机评测：178 项任务、每项三种初始布局、一共 534 次试验，Thinking 模式成功 336 次。模型卡里的完整对比：

| 模型 | 成功率 | 单次成功耗时 | 每小时成功次数 |
| :--- | ---: | ---: | ---: |
| DM1-Flash（Thinking） | **62.92%** | 64.25 s | **24.86** |
| DM1-Flash（Non-Thinking） | 54.87% | — | — |
| DM0.5（上一代） | 24.16% | 63.29 s | — |
| Skydive | 34.27% | 264.71 s | 3.94 |
| GPT-6.3 Astra | **74.16%** | 1,028.37 s | 2.26 |

两件事要分开看：论成功率上限，5B 的 DM1-Flash 比 Astra 低 11.24 个百分点；论单位时间能干成多少活，它是 Astra 的约 11 倍、Skydive 的约 6.3 倍（模型卡口径，把失败尝试的时间也算了进去）。关闭 Thinking 后成功率掉到 54.87%，也就是那 8.05 个百分点是「想一下」换来的。

## 公开基准上的差距更真实

厂商自测之外，模型卡还列了四个公开基准，用的都是同一个未微调 checkpoint：

| 基准 | 设置 | DM1-Flash | 对比 |
| :--- | :--- | ---: | :--- |
| RoboChallenge Zero | 真机零样本，8 任务 40 试 | 35.00%（平均 166.13 s/试，12 个模型里最快） | GPT-6.3 Astra 70.00%、Gemini 4 Neon 62.50%、Claude Opus 5.6 55.00% |
| LIBERO-PRO | 仿真，10,000 回合 | 75.14% | π0.5（微调）53.20% |
| RoboLab | 仿真 120 任务 | 61.25% | TG-WGI-RSI 61.00% |
| RoboDojo-Sim | 仿真 42 任务 | 35.03%（综合 44.41） | DM0.5 19.34% |
| LocoManiLab | G1 人形 SFT 后，仿真 234 任务 | 50.26%（域随机化 80.57%） | DM0.5 42.70%、π0.5 36.50% |

真机零样本这一栏最能说明它的位置：RoboChallenge Zero 上 DM1-Flash 35.00%，Astra 70.00%、Neon 62.50%——差了一倍。它的强项是快和便宜（5B、单卡），不是精度上限。

## 跨构型和视觉理解

- 一个 checkpoint 在 8 种机器人构型、78 项任务上零样本迁移：W1 88.46%、Franka 69.23%、YAM 60.26%、ALOHA 48.72%、双 ARX5 47.44%、单臂 SO-101 38.46%、双 PiperX 33.33%；训练时没见过的 SO-101 + NexArm 只有 23.08%。能跑，但别当成稳。
- 13 项具身视觉语言基准零样本平均 76.39 分：比 PhysBrain 1.5（8B）的 74.35 高，比 GPT-6.3 Astra 的 86.06、Gemini 4 Neon 的 86.66 低约 10 分——视觉理解还是小模型那一档。
- 上一代 DM0.5 已被 Hugging Face LeRobot 官方收录；DM1-Flash 目前只在自己的 OpenDM 仓库和 Dexinf 运行时里。

## 想跑起来要几条命令

```bash
docker pull dexmal/dexinf:runtime-0.1.0
hf download Dexmal/DM1-Flash --local-dir ./dm1-flash
docker run --rm -d --name dexinf-dm1 --gpus 'device=0' -p 127.0.0.1:8000:8000 \
  --mount type=bind,src="$(realpath ./dm1-flash)",dst=/models/dm1-flash,readonly \
  dexmal/dexinf:runtime-0.1.0 serve-checkpoint --model /models/dm1-flash --candidate
```

起来之后 `curl http://127.0.0.1:8000/ready` 等就绪，再往 `POST /v1/infer` 发多视角图像 + 关节状态 + 任务文本，返回 50 步动作。仓库里带了 PiperX 的合成样例（`examples/piperx`）和 `infer.py`，加 `--mode cot` 就切到 Thinking。

## 几个要打的折扣

- **62.92% 是厂商自建评测**，不是第三方复现；同一批通稿里的「每小时 24.86 次」和「单次成功 64.25 秒」是两个口径（前者计入失败尝试的耗时），引用别混。
- 178 项评测里的对手数字（Skydive 34.27%、Astra 74.16%）与 RoboChallenge Zero 那一栏（Astra 70.00%）不是同一套任务，不能拼成一条曲线。
- 硬件不是「随便一张卡就行」：RTX 4090 D、H100 PCIe、H200 明确不在支持列表，启动还要 ~21 GiB 宿主内存。
- 开源的是权重和推理代码。README 的「训练」一节写得很清楚：SFT 代码与微调教程「将在后续更新中发布」，现在能做的只有推理与跨构型部署。

## 跟 API 网关的关系

对用中转的人补一句现状（2026-12-28 16:30 CST 核对）：`https://api.poixe.com/v1/models` 有 188 个模型 ID，里面正好有上面那位对手 **`gpt-6.3-astra`**——Poixe 价格表里它的表价是输入 $8 / 缓存 $0.4 / 输出 $40 每百万 token，按 8 折算下来是 $6.40 / $0.32 / $32，$5 起充。想在同一个 key 下做对照实验，OpenAI 兼容入口就是 `https://api.poixe.com/v1`。

但 DM1-Flash 这 20.2 GiB 的 VLA checkpoint 不在网关后面：它要按 30 Hz 输出 50 步关节或 TCP 动作，没有模型 ID 可调，只能自己下权重在本地卡上跑。具身模型和 API 网关目前还是两个世界。

## 参考来源

- [GitHub — dexmal/opendm](https://github.com/dexmal/opendm)（中英文 README：推理运行时要求、接口字段、许可证，2026-12-28 读取）
- [Hugging Face — Dexmal/DM1-Flash](https://huggingface.co/Dexmal/DM1-Flash)（模型卡：178 项真机评测表、跨构型表、13 项视觉语言基准）
- [Hugging Face API — Dexmal/DM1-Flash 元数据](https://huggingface.co/api/models/Dexmal/DM1-Flash)（safetensors 参数 5,399,509,568 F32；`base_model: Qwen/Qwen3.5-4B`）
- [GitHub API — dexmal/opendm](https://api.github.com/repos/dexmal/opendm)（2,602 star、162 fork、Apache-2.0，2026-12-28 16:25 CST）
- [DM1-Flash 技术报告（PDF）](https://dexmal.github.io/opendm/paper/DM1-Flash-Towards-Dexterous-Intelligence.pdf)、[官方技术博客](https://www.dexmal.com/blog/dm1-flash)
- 经济观察网、新京报 2026-12-28 报道（178 项真机评测、堆叠 15.8%→64.9%、双臂交接 9.5%→57.1%，均为原力灵机官方口径）
- `https://api.poixe.com/v1/models`（188 个模型 ID，2026-12-28 16:30 CST）；`https://backend.poixe.com/api/tool/price_v2`（`gpt-6.3-astra`，`level_config` 0.8）
