---
title: "OpenAI 零数据留存 ZDR 改走 Private Safety Processing：API 客户要自备存储桶和 EKM，GPT-6 Cyber 系列不配 PSP 就用不了（2026 年 12 月）"
pubDatetime: 2026-12-30T00:15:00Z
modDatetime: 2026-12-30T00:15:00Z
description: "OpenAI 的零数据留存（ZDR）现在通过 Private Safety Processing 实现：被标记的请求与响应加密后存在客户自己的 S3、Azure Blob、GCS 或 OCI 桶里，由无人工访问的硬件认证运行时离线审核。ZDR 或 MAM 项目要调用 GPT-6 Cyber 与 GPT-6.2 Cyber，必须先配好 PSP。本文拆解它的三个原则、配置步骤、30 天规则和几个容易踩的坑。"
tags: [openai, zdr, private-safety-processing, api, data-privacy]
draft: false
ogImage: "../../../assets/images/blog/openai-zdr-private-safety-processing-cover.png"
---

![OpenAI Private Safety Processing Overview 技术白皮书，2026 年 10 月 26 日发布](../../../assets/images/blog/openai-zdr-private-safety-processing-cover.png)

*OpenAI 官方 PSP 技术白皮书封面（2026-10-26 发布），由 PDF 第 1 页渲染。*

「零数据留存」以前的意思很直白：OpenAI 什么都不留。到 2026 年 12 月，这句话的意思变窄了——OpenAI 不留，但加密后的安全记录要有个地方放，而这个地方通常是**你自己的云存储桶**。这套机制叫 **Private Safety Processing（PSP）**，现在如果你的 OpenAI 项目是 ZDR（零数据留存）或 MAM（Modified Abuse Monitoring），调用下面说的两个模型 ID 之前，得先把 PSP 配好。

## 时间线：从预览到默认路径

OpenAI 在 2026 年 8 月 19 日首次预览 Private Safety Processing，9 月 22 日更新同一篇公告，确认开始向 API 客户分阶段放开；14 页的技术白皮书 10 月 26 日发布。理由写得很直接：模型开始做长任务后，有些风险只有跨多次交互才能看出来，而老的 ZDR 兼容安全系统一次只看一个请求。PSP 就是为了在不给 OpenAI 员工看内容的前提下，检查相关交互之间的模式。

2026 年 12 月 30 日查到的开发者指南里，明确要求 ZDR / MAM 项目先配 PSP 的模型只有两个：

| 模型 | 模型 ID |
|---|---|
| GPT-6 Cyber | `gpt-6-cyber` |
| GPT-6.2 Cyber | `gpt-6.2-cyber` |

标准留存的项目不需要 PSP。另外这两个 Cyber 模型本身的 API 访问还受 12 月 21 日公布的 Daybreak Red 审批计划限制，PSP 是在 ZDR / MAM 项目里用它们的额外一步。

## 三个原则

1. **内容归客户控制。** 安全记录加密后写进你自己拥有的 AWS S3、Azure Blob、Google Cloud Storage 或 OCI Object Storage 桶里（也可以走你自己的 HTTPS 端点），区域要符合你的数据驻留要求。
2. **没有人工审阅。** 唯一能解密的是硬件认证（hardware-attested）且禁用人工访问的 Safety Review Runtime。只有有限的安全信号和运营元数据以明文形式离开它。
3. **只为安全留存。** 留存内容不能用于训练，也不能给 OpenAI 其它团队或合作伙伴。

## 实际存了什么、怎么流转

指南里是两条流。一个请求加响应的组合被选中——来自安全分类器转介，或某个获准的抽样策略，转介不等于违规——就被加密并异步写入你指定区域的存储，不阻塞推理。OpenAI 这边只保留一条带运营元数据和存储引用的索引，不是内容副本；白皮书说索引条目 30 天后删除。

加密有两层：内层是 OpenAI 托管的 HPKE，外层可选客户自己通过 Enterprise Key Management（EKM）管理的密钥。OpenAI 建议开 EKM：只靠它内层密钥解不开已存记录，撤销你的 EKM 授权后未来就解不开——但这不等于删掉已写入的记录，也不撤销已经完成的处理。另外还有一个单独的「PSP decryption」，允许你用保存在自己 KMS 里的非对称私钥去解 PSP 记录；需要和 OpenAI 对接人确认激活，而且不会追溯转换已有记录。

离线侧，异步安全管道从你的桶里取回加密记录，在那个认证运行时里尝试解密、自动审核。审核用的提示词和输出 schema 设计上不让原始内容被输出，能明着离开运行时的只有预定义的、有限的安全信号和元数据。

![OpenAI 官方示意图：Private Safety Processing 中的 API 请求与留存流程](../../../assets/images/blog/openai-zdr-private-safety-processing-2.png)

*OpenAI 文档原图：保护路径加密记录，客户存储网关写入客户自有存储桶，OpenAI 侧只留元数据索引。*

## 配置到底要花多少功夫

PSP 是**按项目**启用的。已经获批 ZDR 的组织可以在 API 控制台开：Organization settings > Data controls > Data retention > Connect storage，选 AWS / Azure / GCP / OCI，选项目，再选「Zero Data Retention with Private Safety Processing」（或 MAM 版）作为基础留存策略，最后 Connect and validate。用 Management API 的话要组织级 Admin API Key，项目推理 key 不行。还有第三条路：自定义 HTTPS 端点，每个 Responses 请求带 routing key，你部署三个带签名的回调路由（`/v1/validate` 加读、写），`signing_secret` 只在注册时显示一次。

每个云的前置配置都是实打实的工作量，不是勾个勾就完。AWS 要建专用桶（关 ACL、禁公网访问）、配 `openai/` 前缀 30 天过期的生命周期规则、一份限定该桶的 IAM 策略，和一个 trust policy 把 `sts:ExternalId` 钉死在你 OpenAI 项目 ID 上的 IAM 角色。Azure 要 `StorageV2` 账户、带 `openai_organization_id` 元数据的私有容器，再给 OpenAI 的 `CSG - Azure Blob Storage Prod` 服务主体配两个角色。GCP 用 workload identity pool，属性条件钉在 OpenAI 固定的 subject 上；OCI 要桶标签加作用域到 `openai/<org>/<project>/*` 的策略。走自定义端点还要在这些之上自己验 OpenAI 的签名、在每个请求上加 routing key。

注册完，状态可能是 `pending`、`validated` 或 `unhealthy`。帮助中心写得很清楚：存储连接显示 `Validated` **并且**项目的留存策略显示为 ZDR with PSP 才算配好，光注册存储不算完成；「Refresh」只是刷新状态，不会重新测试连接。常见运行时报错有 `401 customer_storage_not_ready` 和 `503 external_storage_validation_unavailable`。

## 几个不读到报错才会发现的坑

- **PSP 是项目级策略。** 一旦在某个项目开启，它作用于这个项目的**所有** API 流量，包括本来不需要 PSP 的模型。想让普通模型保持纯 ZDR，就单独开一个不启用 PSP 的项目。
- **30 天留存责任在你。** 生命周期规则必须让加密记录至少留 30 天，提前删了，安全审核就断了。
- **断开最后一个存储连接**会把项目留存策略重置回组织默认，依赖 PSP 的模型可能直接不可用；断开连接本身不会删掉你桶里的东西。
- **PSP 不等于 ZDR，也不等于「Private Retention」。** 数据控制那页还列着 Private Retention with Private Safety Processing（原名 Eyes Off）和 Safety Retention，那是 OpenAI 在自己基础设施里留存被标记流量的模式；只有 ZDR with PSP 把记录放在你的桶里。
- **ZDR 能用的端点限制照旧。** 开了 ZDR，`/v1/responses` 和 `/v1/chat/completions` 的 `store` 一律当 `false` 处理；2h/8h 后台补全窗口这类功能仍会短暂存应用状态；托管视频处理会做临时副本、每次读取后删除；被 CSAM 分类器命中的图片即便在 ZDR 或 PSP 下也会被留存人工复核。
- **没有单独公布 PSP 费。** 指南没有写 PSP 本身的收费，成本落在你自己的云存储、请求和接桶验证的工程时间上。

## 走 Poixe 这类中转的要知道什么

需要你自己名下云桶、自己组织 KMS、逐项目验证的数据控制架构，中转平台没法替你提供——ZDR with PSP 是对接 OpenAI 官方的组织级设置。顺带说一句，2026 年 12 月 30 日查 Poixe `/v1/models` 共 188 个模型 ID，里面根本没有 `gpt-6-cyber` 和 `gpt-6.2-cyber`，有的是通用 GPT-6.x 系列（`gpt-6.3-astra`、`gpt-6.2-sol`、`gpt-6.1-terra`、`gpt-6-luna` 等），8.0 折、$5 起充。所以分工很简单：合同或监管要求 ZDR 的，直接找 OpenAI 配 PSP；只是想便宜调前沿模型的，用中转没问题——但别把它叫「零留存」。

## 参考来源

- OpenAI：Offering Zero Data Retention for frontier models（2026-08-19 预览，2026-09-22 更新）：https://openai.com/index/offering-zero-data-retention-for-frontier-models
- OpenAI 开发者指南：ZDR with Private Safety Processing（需 PSP 的模型、配置、排错，2026-12-30 查）：https://developers.openai.com/api/docs/guides/private-safety-processing
- OpenAI 开发者指南：Data controls in the OpenAI platform（ZDR、Private Retention with PSP、Safety Retention）：https://developers.openai.com/api/docs/guides/your-data
- OpenAI Help Center：Getting started with ZDR with Private Safety Processing：https://help.openai.com/en/articles/20001595-getting-started-with-zdr-with-private-safety-processing
- Private Safety Processing 技术白皮书（公开 PDF，2026-10-26 发布）：https://openaiassets.blob.core.windows.net/$web/pdf/c7284810-2252-462f-803e-075b0c95bccb/psp-whitepaper.pdf
- OpenAI Enterprise Key Management 说明：https://help.openai.com/en/articles/20000943-openai-enterprise-key-management-ekm-overview
- Poixe Blog：GPT-6.2 Cyber 仅通过 Daybreak Red 开放（2026 年 12 月）：https://poixeai.github.io/blog/posts/zh/gpt-6-2-cyber/
- Poixe AI 模型列表与价格（2026-12-30 查）：https://api.poixe.com/v1/models 、https://poixe.com/pricing
