---
title: "Reflection 开放 Beam 2.0 Base：839B 参数、39B 激活，但只给过审企业还要签专有许可（2026 年 12 月）"
pubDatetime: 2026-12-22T08:31:00Z
modDatetime: 2026-12-22T08:31:00Z
description: "Reflection AI 完成 Beam 2.0 预训练：839B 总参数、39B 激活、30.7T Token；12 月 21 日开放 Beam 2.0 Base 申请，通过 Trusted Access Program 审核的企业拿到的是专有许可的基础权重，要自己做后训练；对齐后的完整版仍承诺「明年初」以 Apache 2.0 一类宽松许可发布。训练数据、同时发布的取证工具，以及「开放权重」现在为何带门禁。"
tags: [reflection-ai, beam-2, open-weight, moe, model-launch]
draft: false
ogImage: "../../../assets/images/blog/reflection-beam-2-base-cover.png"
---

![Reflection 公告卡片：Trusted Access to Beam 2.0 Base](../../../assets/images/blog/reflection-beam-2-base-cover.png)

*Reflection 的 Beam 2.0 Base 公告卡片，2026 年 12 月 21 日发布。*

纽约的 Reflection AI 今年 10 月把 501B 参数的 Beam 1.0 以 Apache 2.0 放了出来，现在第二个模型预训练完成：**Beam 2.0 是 839B 参数的稀疏 MoE，每 Token 激活 39B，吃了 30.7T Token**。**2026 年 12 月 21 日**，公司开放申请使用 **Beam 2.0 Base**——还没做对齐的原始预训练权重；通过审核的企业走 Trusted Access Program 拿授权副本，签的是**专有许可**，不是 Apache 2.0。

对齐过、能听指令的完整版 Beam 2.0 还是那句「明年初」发布，届时承诺用 Apache 2.0 一类宽松许可。眼下这两个版本之间的落差，就是故事的全部。

![Reflection 公告页截图，2026-12-22：标题、12 月 21 日日期、839B 总参数 / 39B 激活](../../../assets/images/blog/reflection-beam-2-base-2.png)

*reflection.ai 公告页截图（2026-12-22）：839B 总参数、39B 激活。*

## Beam 1.0 与 Beam 2.0 Base 对照

| | Beam 1.0 | Beam 2.0 Base |
|---|---|---|
| 发布时间 | 2026 年 10 月 | 预训练已完成，权重「明年初」 |
| 总参数 | 501B | **839B** |
| 每 Token 激活 | 23B | **39B** |
| 训练 Token | 23.8T | **30.7T** |
| 预训练上下文 | — | 32K |
| 架构 | MoE | 60 层，每个 MoE 层 256 选 8 专家 |
| 权重许可 | Apache 2.0 | 专有，走 Trusted Access Program |

官方说预训练已经跑完，模型正在 midtraining 和后训练阶段。

## Trusted Access Program 到底给什么

- 企业提交申请和用例，必须证明有**自己的研究团队**能做后训练和安全对齐；Reflection 逐个审核，并按自家 Open Safety Framework 做安全评审。
- 通过审核的伙伴拿到**预训练基础权重**的授权副本，在自己的环境里训练——时间是「明年初」，要等完整版 Beam 2.0 发布。
- 卖点是在专有数据上做 midtraining：银行、药企可以把永远不会出现在公开网页里的数据灌进去，而在已经做完指令微调的模型上很难这么干；做多语言产品的团队也能塞自家术语和地区说法。
- 产出归客户。Reflection 首席产品官 Vijay Patnaik 对 VentureBeat 说，后训练出来的权重归客户：「我们保留基座模型的 IP。」

## 官方拿出来说的数字

来自 12 月 8 日的预训练报告和 12 月 21 日的公告：

- 比 Beam 1.0 Base **算力效率高 2.03 倍**——三个留出验证集（私有代码、截止日后的论文、近期网页）上的 bits per byte 验证损失是 **0.3823 vs 0.3990**。
- 多 Token 预测头（GLAD-MTP）让强化学习和推理 rollout **快 30%–50%**。
- 换成 MuonH 优化器后，全局 batch 从 50M 提到 **134M Token**，梯度尖刺基本消失；四路残差流设计用不到 0.1% 的额外参数换来 20%–25% 算力效率。
- Nvidia GB300 集群上训练 **goodput 92.4%**，Beam 1.0 是 76.9%，全程零回滚；跑在自家 Mirror 框架上的监控 Agent 在 195 次任务中断里自动诊断了 **160 次**，多数是硬件故障。

同步发布的还有 **Laser Investigate**：一套本地部署的多 Agent 网络安全取证实战工具，跑在 Beam 1.0 上。据 VentureBeat，它在困难取证案例上比 GLM 5.3 Agent 高 21 个百分点，盲测交叉复核把错误答案压掉 35%；硬件门槛约 353GB 显存（NVFP4 下 4 张 B200/B300 或 8 张 H100）。Reflection 还称已签下数亿美元合同，客户新增 Accenture Federal Services 和英国 NHS，预计到 2027 年一季度末合同数翻倍。

## 反方：「开放权重」现在要过门禁

1. **基础权重不开放。** Beam 1.0 是 Apache 2.0，Beam 2.0 Base 却要申请+专有许可。Reflection 的理由是没对齐的 839B checkpoint 风险不同——说得通，但这家「开放模型」公司最重要的权重现在锁在门后，许可条款还没公开。
2. **基座模型不是产品。** 它只会预测下一个 Token，不会听指令也不会调工具。你得有后训练团队，还要有能跑 839B MoE 的多机集群（哪怕只激活 39B）。Reflection 自己的 CPO 都建议大多数团队等完整版。
3. **还没有独立评测。** 2.03 倍是自测的留出困惑度；同一份报告自己就写了验证集格式和污染会改变模型排名。
4. **预训练上下文 32K**，跟 Claude、GPT、Gemini 的 1M 窗口比很小；拉长上下文可以做，但账单是你的。
5. **任何 API 上都还没有。** Poixe 的 `/v1/models` 在 2026-12-22 返回 188 个模型 ID，没有一个叫 Beam。今天就要调模型，只能在托管目录里选，等不到 2027 年的基础权重。

## 参考来源

- [Reflection：Announcing trusted customer access to the Beam 2.0 Base model（2026-12-21）](https://reflection.ai/blog/beam2-base-access)
- [Reflection：Pretraining Beam 2.0（2026-12-08）](https://reflection.ai/blog/pretraining-beam2)
- [Reflection Trusted Access Program 申请表](https://reflection.ai/trusted-access-program-application)
- [VentureBeat：Reflection AI opens access to Beam 2.0 Base](https://venturebeat.com/technology/reflection-ai-opens-access-to-beam-2-0-base-allowing-approved-enterprises-to-build-and-own-custom-post-trained-models)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（2026-12-22 查询）
