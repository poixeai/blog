---
title: "Amazon Bedrock 托管 OpenAI Agent 开启预览：用 IAM 跑 Codex 循环，不用 OpenAI API Key"
pubDatetime: 2026-12-29T04:15:00Z
modDatetime: 2026-12-29T04:15:00Z
description: "AWS 12 月 28 日开放 Bedrock Managed Agents for OpenAI 预览：OpenAI 的 Codex 循环变成托管服务，请求用 SigV4 + IAM 角色签名，不需要 OpenAI API Key，API 路径都在 /openai/v1/ 下。四个区域、三种执行环境、预览期不收 BMA 费用；顺手把 GPT-6.3 Astra 的 Bedrock 价和 Poixe 8 折价算了一遍。"
tags: [bedrock, aws, openai, codex, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/bedrock-managed-agents-openai-preview-cover.png"
---

![AWS Machine Learning Blog 的预览公告配图：Introducing Amazon Bedrock Managed Agents for OpenAI (preview)](../../../assets/images/blog/bedrock-managed-agents-openai-preview-cover.png)

*AWS 官方公告配图，发布于 2026-12-28。*

写过 Agent 循环的人都知道，循环本身是最无聊的那一半。AWS 在 2026 年 12 月 28 日给出的答案是 **Amazon Bedrock Managed Agents for OpenAI（BMA）**：把 OpenAI 的 Codex harness（Codex 背后的循环，不只是模型）做成 Bedrock 上的托管服务，签名请求用的是 IAM 角色，不是 OpenAI API Key。

## 这次到底发布了什么

- **状态**：预览，BMA 本身不单独收费；推理按 Amazon Bedrock 的价格计费，另外付你用到的 AWS 资源。
- **API 形态**：沿用 OpenAI 的 Agents API，所有路径都在 `/openai/v1/` 下，例如 `POST /openai/v1/agents` 建一个已保存的 agent，然后建 session、发消息。
- **鉴权**：每个请求用 AWS Signature Version 4（SigV4）加 IAM 角色凭据签名。官方文档原话是「You don't need an OpenAI API key」。
- **区域**：四个 —— `ap-south-1`（孟买）、`us-east-1`、`us-east-2`、`us-west-2`。
- **BMA 替你跑的部分**：agent 循环、会话存储、上下文压缩、子 agent 编排（配置里开 `multi_agent`）、skills 发现、工具路由。

![Amazon Bedrock 用户指南中 Bedrock Managed Agents for OpenAI (preview) 页面截图，2026-12-29 抓取](../../../assets/images/blog/bedrock-managed-agents-openai-preview-2.png)

*Bedrock 用户指南页面，2026-12-29 截取。第三段的 SigV4 那句就是整件事的卖点。*

## Session、工具，以及代码跑在哪

**session** 是服务端保存的会话：消息、轮次都留着，隔几小时甚至几天回来能接着聊，多个客户端还能用同一个 session；新 session 不继承上下文。每条消息启动一个 **turn**，每个 turn 都会留下 **items**（消息、推理摘要、命令执行、MCP 调用），每条都带 `turn_id`，事后可以逐条对账。

命令和本地工具需要执行环境，一共三种：

| 环境 | `environment.type` | 你要运维什么 | 什么时候选它 |
|---|---|---|---|
| 无 | `none` | 什么都不用 | 只聊天、结构化输出、图片，或只用远程 MCP 工具 |
| AgentCore Runtime | `aws_bedrock_agentcore` | Runtime、它的 ECR 镜像、执行角色 | 想每个 session 一个隔离容器，又不想自己管机器 |
| 自建 | `self_hosted` | 一台机器、它的网络、每个 session 一个 `codex exec-server` | 文件或工具只存在某台机器上 |

exec server 主动向 BMA 建**出站** TLS 连接，不接受任何入站连接。本地 MCP 用 STDIO 跑在执行环境里，只暴露 `allowed_tools` 里列的工具；远程 MCP 走 Amazon Bedrock AgentCore Gateway，`environment.type: none` 也能用。Skills 是含 `SKILL.md` 的目录，从 `environment.capability_directories` 发现。

## 模型 ID 必须带地理前缀

这是照抄示例第一个会踩的坑。BMA 用 Bedrock 的**跨区域推理配置 ID**（inference profile）来指定模型，没有地理前缀的 foundation model ID（例如 `openai.gpt-5.4`）会被直接拒绝，application inference profile 的 ARN 也不支持。

| 前缀 | 可用范围 | 例子 |
|---|---|---|
| `us.` | 仅美国区域 | `us.openai.gpt-5.4` |
| `in.` | 仅亚太（孟买） | `in.openai.gpt-5.6-terra` |
| `global.` | 任意商业区域 | `global.openai.gpt-5.4` |

文档示例用的是 `global.openai.gpt-5.4`。美国以外要用 `global.`；孟买只有 `global.` 加 `in.openai.gpt-5.6-terra`、`in.openai.gpt-5.6-luna`。另外：BMA 建 session 时不检查模型能力，不认识的 ID 创建成功、第一个 turn 才以 `invalid_request` 报错。

## 到底多少钱

预览期 BMA 本身没有账单条目，钱花在两处：

1. **模型推理，按 Amazon Bedrock 价格。** 以 GPT-6.3 Astra 为例（12 月 11 日上线，上下文 1,050,000 token，最大输出 130,000），模型卡价格：

| 每百万 token，GPT-6.3 Astra（美元） | Bedrock In-Region | Bedrock Global CRIS | Poixe AI（官方价 × 0.8） |
|---|---|---|---|
| 输入，≤272K | 8.80 | 8.00 | 6.40 |
| 缓存读 | 0.44 | 0.40 | 0.32 |
| 缓存写 | 11.00（30 分钟） | 10.00（30 分钟） | 8.00（12 小时：16.00） |
| 输出，≤272K | 44.00 | 40.00 | 32.00 |
| 输入，>272K | 17.60 | 16.00 | 6.40 |
| 输出，>272K | 66.00 | 60.00 | 32.00 |

2. **AWS 资源。** AgentCore Runtime、ECR、S3、CloudWatch Logs、网络都另算；文档特别提醒 `s3-files` 示例会创建一个按小时计费的 NAT 网关。

看最后两行。短上下文下，Poixe 的 `gpt-6.3-astra` 8 折价比 Bedrock 全球价低 20%、比 In-Region 低 27%；一旦输入超过 272K，Bedrock 输入价翻倍、输出从 40 涨到 60，而 Poixe 价目表（2026-12-29 查）里这个模型只有一个输入/输出价，没有长上下文档。BMA 会替你压缩上下文，通常能把 session 压在短档——但「通常」不是计费保证。

还有两个价格细节：Bedrock 的缓存写是 30 分钟档，Poixe 价目表里另有 12 小时缓存写价；CloudTrail 把 BMA 调用记成 Bedrock 事件，管理事件自动记，数据事件（发事件、读 items）要加 advanced event selector，而且数据事件按量收费。

## 会踩的坑

- **preview 就是 preview**：随时可能变，官方明确写着 GA 时价格「subject to change」。
- **只跑 OpenAI 模型**：BMA 是 Bedrock 上的 OpenAI 模型托管；你的 agent 跑在 Claude、Gemini、Qwen 上就不是这条路径（文档导航里另有一个 Claude Managed Agents 产品）。
- **还是得运维点东西**：要么一个 AgentCore Runtime 加镜像加角色，要么一台自建机器加每 session 一个 exec server。
- **沙箱是真的**：文档警告模型执行的命令能读文件、访问网络、使用 exec server 的凭据，要限制这个环境能触达的范围。
- **数据留在 session 所在区域**，存在 Amazon Bedrock 直到你删 session；默认用 AWS 托管密钥加密，可换成自己的 KMS key。

## 所以谁需要它

如果你的要求是「推理、会话状态、审计都在我的 AWS 账号里，用 IAM 授权，CloudTrail 能查」，BMA 是最短的路：不用自己写循环、不用轮换 API key，还有 `openai-on-aws/bedrock-managed-agents` 示例仓可以起步。如果你的要求是「一个 key 调各家模型、单 token 最便宜」，中转站还是更简单的形态：不用 AWS 账号、不用记区域前缀、没有 272K 涨价的坎，Claude、Gemini、Qwen 都在同一个 endpoint 后面。

## 参考来源

- [Introducing Amazon Bedrock Managed Agents for OpenAI (preview) — AWS Machine Learning Blog，2026-12-28](https://aws.amazon.com/blogs/machine-learning/introducing-amazon-bedrock-managed-agents-for-openai-preview/)
- [Amazon Bedrock Managed Agents for OpenAI (BMA) (preview) — AWS 文档：区域、端点、计费](https://docs.aws.amazon.com/bedrock/latest/userguide/bedrock-managed-agents-openai.html)
- [BMA 前置条件：选模型与推理配置前缀 — AWS 文档](https://docs.aws.amazon.com/bedrock/latest/userguide/bedrock-managed-agents-openai-prerequisites.html)
- [GPT-6.3 Astra 模型卡：上下文、端点、价格 — AWS 文档](https://docs.aws.amazon.com/bedrock/latest/userguide/model-card-openai-gpt-6-3-astra.html)
- [BMA 示例仓库 — GitHub openai-on-aws/bedrock-managed-agents](https://github.com/openai-on-aws/bedrock-managed-agents)
- [Poixe AI 价格页](https://poixe.com/pricing) · `price_v2` 于 2026-12-29 核对
