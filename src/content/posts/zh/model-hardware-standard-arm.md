---
title: "Anthropic 和 Arm 的 Model Hardware Standard：让 AI Agent 直接操作机械臂、传感器和实验室仪器（2026 年 12 月）"
pubDatetime: 2026-12-20T02:20:00Z
modDatetime: 2026-12-20T02:20:00Z
description: "2026 年 12 月 16 日，Arm 成为 Anthropic 旗下 Model Hardware Standard（MHS）的首席共同开发者，并贡献了 Device Connect 协议。MHS 从单台仪器扩到机器人编队和传感器芯片，安全上限由设备方决定。它是什么、这次新增了什么、谁在用。"
tags: [anthropic, arm, model-hardware-standard, mcp, robotics, news]
draft: false
ogImage: "../../../assets/images/blog/model-hardware-standard-arm-cover.png"
---

![Anthropic 2026 年 12 月 16 日公告：Advancing the Model Hardware Standard with Arm](../../../assets/images/blog/model-hardware-standard-arm-cover.png)

*Anthropic 公告页。来源：anthropic.com/news/model-hardware-standard-arm，2026-12-20 截图。*

2026 年 12 月 16 日，Anthropic 宣布 Arm 成为 **Model Hardware Standard（MHS，模型硬件标准）** 的首席共同开发者，另一位是 HHMI Janelia Research Campus。MHS 是一份让 AI Agent 安全操作物理设备的规范；Arm 这次贡献的是 **Device Connect**——一个开源的（Apache 2.0）协议，用来在网络里发现并驱动机器人、传感器和实验仪器。有了它，MHS 从实验室里的单台仪器，扩展到工厂里的机器编队，甚至能跑在温度传感器里的芯片上。

一句话概括：模型已经很会指挥电脑了，MHS 想解决的是怎么安全地指挥一条机械臂——而且不用为每个厂商重写一套集成。

## MHS 到底是什么

MHS 最初是 2026 年 8 月 27 日开放的 research preview，由 Anthropic 和 HHMI Janelia 共同开发。核心是一个**标准化驱动（driver）**——介于操作系统与硬件设备之间的软件——建立在几乎所有可编程仪器都懂的两种原语上：`read`（比如读温度）和 `write`（比如设温度）。驱动让每台设备以标准格式被发现，而 Agent 可以通过三种方式控制设备：**MCP**、**命令行**或**代码文件**（API）。

安全上有两个设计值得注意。第一，设备说明自带安全上限：用户可以用自然语言给设备打标签（或者让 Agent 采访自己后生成），驱动据此自动生成一份参考文件，写明设备能测什么、能调什么、强制哪些安全边界。第二，权限归属明确：设备所有者决定哪些 Agent 可以连、可以请求什么操作，每台设备自己执行安全限制。在 Device Connect 里，每台设备有自己的身份，规则规定每个 Agent 能做什么，每次操作都写进完整审计日志。

MHS 不绑定模型，任何模型驱动的 Agent 都能通过 MCP、CLI 或代码访问设备——这也正是模型网关的位置：同一个 Claude Opus 5.5 / Sonnet 5.5 端点，既可以跑编程 Agent，也可以跑 MHS Agent，在 Poixe AI 上按官方价 8 折计费。

## 12 月 16 日变了什么

8 月的预览还是实验台上的一台仪器，这次扩展了三件事：

1. **从单设备到编队。** Arm 参与了标准的网络能力，被授权的 Agent 可以在一个网络里发现并协调来自不同厂商的机器人和摄像头。
2. **下到微小芯片。** MHS 能跑在温度传感器里的芯片上，Agent 直接读数，不需要一台额外的电脑转发。
3. **厂商和云平台。** Anthropic 与 Arm 列出的合作方包括：**Infineon** 让芯片兼容 MHS；**NXP Semiconductors** 探索把 MHS 集成进 eIQ AI 软件；**Universal Robots**（Teradyne 旗下）已经演示了 Agent 通过 MHS 编写机器人程序，并承诺把它带进 PolyScope X；**AWS** 把原生 MHS 支持加进 Strands Agents，配合 Amazon Bedrock AgentCore 和 AWS IoT Core 跑生产；**Oracle** 在 OCI 上探索统一的编排层。

![Device Connect 首页：Device Connect is now part of the Model Hardware Standard](../../../assets/images/blog/model-hardware-standard-arm-2.png)

*Arm 的 Device Connect 站点，现已并入 MHS。来源：deviceconnect.dev，2026-12-20 截图。*

## Device Connect 的工程细节

Device Connect 是三个 Python 包：

- `device-connect-edge` 跑在设备上。你继承一个驱动类，用 `@rpc`、`@emit`、`@periodic`、`@on` 装饰方法；传输、身份和发现由 runtime 处理。
- `device-connect-agent-tools` 跑在 Agent 端，暴露四个兼容 MCP 的原语——`discover_devices()`、`invoke_device()`、`get_device_status()`、`subscribe()`——自带 Strands、Claude、LangChain 和原生 Python 适配器。
- `device-connect-server` 可选：注册表、安全（commissioning、ACL）、分布式状态、审计日志和 CLI 工具，用于编队规模治理。

消息层可替换：默认 Zenoh（局域网点对点、零基础设施），需要云端身份可用 NATS（JWT/NKey），已有 IoT broker 可接 MQTT。Arm 文档里给了两种部署模式：设备到设备模式，局域网大约 50–100 台设备；完整基础设施模式，用 mTLS、ACL 和审计日志，支持跨站点的上千台设备。一个传感器示例，设备端大约二十行 Python，Agent 端三个调用。

## 实验室里已经跑出来的结果

Anthropic 8 月的预览列出了早期合作方成果：**Genentech** 测试了标准蛋白测定的自动化；**华盛顿大学** Baker 和 Pinglay 实验室远程监控仪器并跑了 Agent 监督的 qPCR；**卡内基梅隆大学** 把剂量反应实验提速约 3 倍；**HHMI Janelia** 把原本依赖七个厂商程序的显微镜平台统一成一套；**QuEra Computing** 用它在量子计算机里稳定激光；**Tetsuwan Scientific** 跑了检测加州小溪污染的 qPCR。

有一个 Claude 的行为值得引用，因为它解释了整套设计：Claude 先调激光，再通过摄像头看光斑怎么动，重复这个循环来理解顺序，最后把学到的内容打包成确定性的脚本，让整件事一条命令跑完、不需要每一步都推理。MHS 就是为这种交接设计的——先让 Agent 探索，再把重复的部分交给代码。

## 需要注意的地方

- **仍是 research preview。** 要通过 modelhardwarestandard.com 申请。Anthropic、Arm 和 Janelia 都说正在准备开源，但没给日期；Arm 说 2027 年上半年会有更多消息。
- **只支持可编程硬件。** 没有编程接口的硬件暂时用不了，老旧或封闭设备还需要先做驱动。
- **物理推理仍需人看着。** Anthropic 说 Claude 通过文本和图像认识物理世界，空间和物理推理有局限；Genentech 的蛋白样品起泡时，研究人员得引导 Claude 意识到这是物理失败而不是软件 bug。
- **安全还在建设中。** Anthropic 说会在开源前与合作方一起做物理安全评估和安全路线图。

## 为什么值得关注

MHS 押注的是：Agent 的下一个瓶颈不在模型，而在连接物理世界的接口。大多数设备说自己的语言，接入一台往往要专家花几周甚至几个月。共享的驱动层加上发现协议，把这件事变成装个包、改个配置。这个模式在软件里已经出现过：MCP 统一了 Agent 调用工具的方式，Device Connect 统一了 Agent 访问硬件的方式，同时把权限和安全边界留给设备所有者。如果开源按承诺落地，问题会从「Agent 能不能控制这台机器」变成「应该允许哪个 Agent 控制，上限是什么」。

## 参考来源

- [Anthropic — Advancing the Model Hardware Standard with Arm](https://www.anthropic.com/news/model-hardware-standard-arm)（2026-12-16）：Arm 共同开发与 Device Connect、设备编队、传感器芯片、Infineon/NXP/Universal Robots/AWS/Oracle、开源计划（2026-12-20 查）
- [Anthropic — Previewing the Model Hardware Standard](https://www.anthropic.com/news/model-hardware-standard-research-preview)（2026-08-27，2026-12-16 更新）：标准驱动、读写原语、MCP/CLI/代码、合作方结果、安全提醒（2026-12-20 查）
- [Arm Newsroom — Arm and Anthropic join forces to connect AI agents to the physical world](https://newsroom.arm.com/news/arm-anthropic-model-hardware-standard)（2026-12-16）：Device Connect、合作方表态、2027 上半年（2026-12-20 查）
- [Device Connect](https://deviceconnect.dev/)：Apache 2.0、三个 pip 包、四个原语、Zenoh/NATS/MQTT、两种部署模式（2026-12-20 查）
- [Model Hardware Standard](https://modelhardwarestandard.com/)：research preview，申请制（2026-12-20 查）
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 [价格页](https://poixe.com/pricing)：186 个模型 ID（含 Claude Opus 5.5 / Sonnet 5.5 / Haiku 5.5）、8 折、$5 起充（2026-12-20 查）；[免费模型](https://poixe.com/products/free)（约 106 个）
- 站内相关：[Anthropic 兼容 API 端点](/blog/posts/zh/anthropic-compatible-api-endpoint/)、[Poixe base URL 说明](/blog/posts/zh/poixe-base-url-guide/)、[三种协议的函数调用](/blog/posts/zh/function-calling-api-three-protocols/)
