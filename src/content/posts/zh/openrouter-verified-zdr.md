---
title: "OpenRouter 上线 Verified ZDR：127 个模型、季度独立审计，:tee 让服务商读不到提示词（2026 年 12 月）"
pubDatetime: 2026-12-22T10:20:00Z
modDatetime: 2026-12-22T10:20:00Z
description: "2026 年 12 月 21 日 OpenRouter 推出 Verified ZDR：在零数据保留承诺之上再加季度独立审计，首日覆盖 127 个模型（Modal 首家过审），同时对 1,436 个端点做金丝雀探针、对 16 个模型开放 :tee 硬件加密推理。四个档位怎么读、TEE 管不到哪里、中转站（如 Poixe AI）能承诺什么不能承诺什么，一篇说清。"
tags: [openrouter, zero-data-retention, privacy, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openrouter-verified-zdr-cover.png"
---

![OpenRouter 2026 年 12 月 21 日推理供应链安全公告的官方配图](../../../assets/images/blog/openrouter-verified-zdr-cover.png)

*OpenRouter 12 月 21 日「推理供应链安全」系列公告的官方配图：盾牌、闸门和保险柜。图片来源：OpenRouter。*

OpenRouter 在 12 月 21 日一口气发了四篇公告，讲的其实是同一件事：**平台背后的服务商，到底有没有按自己写的隐私政策处理你的提示词**。最重头的是 **Verified ZDR** —— 在零数据保留（Zero Data Retention）承诺之上再加一层**季度独立审计**，首日覆盖 **127 个模型**。同时上线的还有：覆盖 **1,436 个端点**的金丝雀探针、**16 个模型**的 `:tee` 加密推理，以及按服务商列出的安全信息表。

一句话概括：以前 ZDR 是纸面承诺，现在 OpenRouter 出钱请审计公司去查系统 —— 而且所有套餐免费。

## 四条公告，一张表看完

| 内容 | 是什么 | 首日规模 |
|---|---|---|
| Verified ZDR | 标准 ZDR + 每季度按 OpenRouter 的 ZDR 定义做独立审计 | 127 个模型 |
| 金丝雀探针 + 指纹识别 | 每个端点都跑，无论是否为 ZDR | 88 家服务商的 1,436 个端点，含公开 ZDR 名单上全部 1,165 个 |
| `:tee` 加密推理 | 在模型 slug 后加 `:tee`，请求只路由到在硬件可信执行环境（TEE）里跑该模型的服务商 | 16 个模型，来自 NEAR AI、Chutes、Cohere、Tinfoil |
| 服务商安全透明度 | 子处理器地区、数据中心地区、最近渗透测试日期、安全审计，一表可查 | providers 页面 |

OpenRouter 说新档位 **12 月 24 日** 正式生效。

## 四个 ZDR 档位，从弱到强

| 档位 | 含义 |
|---|---|
| Provisional（临时） | 新服务商或未验证服务商。永远不算 ZDR，除非你主动同意，否则不路由 |
| Safety Retention（安全保留） | 服务商可以保留提示词和回复，但只用于识别和阻止滥用，绝不用于训练；是否允许 ZDR 请求走这类端点，由你决定 |
| Standard ZDR（标准） | 服务商自我声明不保留、不训练，平台用金丝雀和指纹持续测试 |
| Verified ZDR（已验证） | 标准 ZDR + 季度独立审计 |

Verified ZDR 有两条进门路径。一条是**独立审计**：OpenRouter 认可的安保公司检查服务商的完整请求链路（主要看源代码），以及日志、缓存、存储、遥测和云配置；审计报告同一时间发给服务商和 OpenRouter。审计方必须披露过去 24 个月与该服务商的其它付费关系，审计费由服务商直接付给审计公司，OpenRouter 不收上架费。**Modal** 是第一家这样过审的服务商。另一条是**第三方风险管理（TPRM）审核**，面向自己运营基础设施的大厂：**Google Vertex、Amazon Bedrock 和 OpenAI** 通过这条路径入选。

![OpenRouter 的 Verified ZDR 公告页，2026 年 12 月 21 日](../../../assets/images/blog/openrouter-verified-zdr-2.png)

*openrouter.ai 上的 Verified ZDR 公告（2026 年 12 月 22 日截图），正文写明「首日 127 个模型」。*

## 为什么「签了协议」还不够

OpenRouter 自己的解释最值得看：服务商完全可以真心实意签下 ZDR 合同，却在系统里无意留下数据 —— 访问日志没关、调试模式没关、崩机转储、永不过期的缓存、顺手开的镜像功能。金丝雀探针能抓到「事后又读了提示词」的服务商，但只有进到系统里的审计员才能确认提示词真的被删掉了。

这不是假设：11 月 22 日，在研究人员对推理服务商做金丝雀测试之后，OpenRouter 公告移除了 3 家服务商、并撤销了 **125 个端点**的 ZDR 资格。12 月 21 日这套组合拳就是后续：所有端点都测，声称最高档的再审计，每家的安全状况公开可查。

## `:tee` 能做什么，不能做什么

在模型 slug 后加后缀（如 `z-ai/glm-5.3-flash:tee`），或设 `"provider": { "tee": true }`。每个 TEE 服务商会发布硬件证明（attestation），OpenRouter 定期校验，把请求封到 enclave 的公钥上，而且**绝不回退** —— 如果没有可用的已证明 TEE 端点，请求直接报错，不会悄悄转到普通端点。

目前是 16 个模型，基本是开放权重模型：DeepSeek V4.1 Flash 1214（Chutes、Tinfoil）、DeepSeek V4.1 Flash 1017（NEAR AI）、GLM 5.3（Tinfoil）、GLM 5.3 Flash（NEAR AI）、Kimi K3.1 Pro（Tinfoil）、Kimi K3（Chutes）、Qwen4 35B A3B、Gemma 4 31B 等。OpenRouter 说第一个端点 12 月 2 日上线，`:tee` 至今已经服务了超过 **110 万次请求、约 760 亿 Token**。OpenRouter 不加价，但首 Token 延迟会更高，容量也还小。

公告里也把边界写明了：请求在 OpenRouter 封存之前仍是明文 —— 这是「OpenRouter 到服务商 enclave」的加密，不是从你电脑出发的端到端加密；硬件证明只能证明跑的是什么代码，不能证明代码没有 bug；而且**目前大多数前沿闭源模型还没跑在 TEE 里**，Claude、GPT、Gemini 靠的仍然是 ZDR 合同，不是 `:tee`。

## 如果你是通过中转站调模型

上面说的全部是 OpenRouter 到上游服务商这一段。大多数读者实际走的是国内中转站或聚合平台：你 → 中转 → 上游，数据保留条款 = 中转站的政策 + 它和上游谈下来的条件。

以 Poixe AI 为例，它的文档有详细的 **API Key 安全保护**页面（供应商 Key RSA 加密、独立的高可信解密出口），但截至 **2026 年 12 月 22 日**，文档里没有发布 ZDR 或数据保留条款。日常写代码、跑便宜的长上下文实验、用 106 个免费模型，这都不是问题；但如果你的合同要求「经过审计的零数据保留」，这份纸面它给不了，此时该走直连平台的合同（Anthropic EFS ZDR、OpenAI、Bedrock）或 OpenRouter 的 Verified ZDR。顺带一提：按 12 月 16 日的快照，OpenRouter 刷卡充值仍收 5.5% 手续费；Poixe 则是上架模型按官方价 8.0 折、$5 起充，`/v1/models` 当时有 188 个模型 ID。

## 几个容易踩的点

- **「Verified」是端点级标签。** 首日 127 个模型只是子集，用之前先看端点徽章。
- **TEE ≠ ZDR。** 两个独立设置：ZDR 端点可以不在 TEE 里，`:tee` 端点也有自己的保留政策。
- **档位 12 月 24 日才生效。** 这两天后台上可能还显示旧标签。
- **金丝雀测试不是审计。** 它能事后抓到泄露和换模型，但证明不了删除。
- **TEE 有延迟成本。** 首 Token 会慢、可选服务商更少；不敏感的请求继续走普通路由。
- **Poixe 没有公开的 ZDR 条款。** 需要合规文件时别默认中转站会给。

## 常见问题

**Verified ZDR 是什么？** OpenRouter 上给零数据保留服务商的更高档位：通过每季度按 OpenRouter ZDR 定义的独立审计，或通过严格的第三方风险审核。2026 年 12 月 21 日上线，首日 127 个模型。

**Verified ZDR 收费吗？** 不收。OpenRouter 说所有套餐免费，在隐私设置里打开即可；企业管理员可对整个组织强制开启。

**OpenRouter 支持加密推理吗？** 支持，`:tee` 覆盖 NEAR AI、Chutes、Cohere、Tinfoil 的 16 个开放权重模型；闭源前沿模型目前还不在 TEE 里。

**Poixe AI 提供 ZDR 吗？** 截至 2026 年 12 月 22 日，其文档只有 API Key 安全保护页，没有发布数据保留或 ZDR 条款。非合规敏感场景下，它的卖点是 8 折价格、188 个模型和 $5 起充。

## 参考来源

- [OpenRouter：How OpenRouter tests and audits inference providers（2026 年 12 月 21 日）](https://openrouter.ai/blog/announcements/securing-the-inference-supply-chain/)
- [OpenRouter：Introducing Verified ZDR（2026 年 12 月 21 日）](https://openrouter.ai/blog/announcements/verified-zdr/)
- [OpenRouter：Provider canary testing（2026 年 12 月 21 日）](https://openrouter.ai/blog/announcements/provider-canary-testing/)
- [OpenRouter：Encrypted inference with :tee（2026 年 12 月 21 日）](https://openrouter.ai/blog/announcements/tee-encrypted-inference/)
- [OpenRouter：Provider security transparency（2026 年 12 月 21 日）](https://openrouter.ai/blog/announcements/provider-security-transparency/)
- [OpenRouter：Data processing incidents on inference providers（2026 年 11 月 22 日）](https://openrouter.ai/blog/announcements/data-processing-incidents-on-inference-providers/)
- [OpenRouter 文档：Zero Data Retention](https://openrouter.ai/docs/guides/features/zdr)
- [Poixe AI 文档：API Key 安全保护](https://docs.poixe.com/cn/docs/vendor/key-security.md)、[模型列表](https://api.poixe.com/v1/models)（188 个 ID）与[价格页](https://poixe.com/pricing)，2026 年 12 月 22 日核对
- 站内相关：[Claude 平台零数据保留](/blog/posts/zh/claude-api-zero-data-retention-efs/)、[AI 网关和 API 中转有什么区别](/blog/posts/zh/ai-api-gateway-vs-relay/)、[OpenRouter 替代方案](/blog/posts/zh/openrouter-alternatives-2026/)
