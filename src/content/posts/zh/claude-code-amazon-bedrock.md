---
title: "Claude Code 接 Amazon Bedrock 配置教程：Opus 5.6 的 model ID、aws_review 留存坑，以及什么时候该改走中转"
pubDatetime: 2026-12-22T01:05:00Z
modDatetime: 2026-12-22T01:05:00Z
description: "2026 年 12 月 21 日 Claude Opus 5.6 / Sonnet 5.6 上架 Amazon Bedrock。本文给 Claude Code 接 Bedrock 的完整配置：CLAUDE_CODE_USE_BEDROCK=1 与 AWS_REGION、Opus 5.6 的 model ID（us.anthropic.claude-opus-5-6 / global.anthropic.claude-opus-5-6）、aws_review 数据保留导致请求被拒的坑、最小 IAM 权限，以及个人开发者改用 Claude Code 中转（ANTHROPIC_BASE_URL）的三行配置与价格对比。"
tags: [claude-code, amazon-bedrock, claude-opus-5-6, 配置教程, poixe-ai]
draft: false
ogImage: "../../../assets/images/blog/claude-code-amazon-bedrock-cover.png"
---

![AWS 官方博客关于 Claude Opus 5.6 与 Sonnet 5.6 上架 AWS 的公告图](../../../assets/images/blog/claude-code-amazon-bedrock-cover.png)

*AWS 官方公告：Claude Opus 5.6 与 Claude Sonnet 5.6 登陆 AWS（2026 年 12 月 21 日）。*

如果你在搜「Claude Code Amazon Bedrock 怎么配」，先给结论：装好 Claude Code，设 `CLAUDE_CODE_USE_BEDROCK=1` 和 `AWS_REGION`，给 AWS 凭据（或用 `AWS_BEARER_TOKEN_BEDROCK`），再在 Bedrock 控制台每个 AWS 账号提交一次模型使用申请表。但从 **2026 年 12 月 21 日**起，默认的 `opus` 别名指向 **Claude Opus 5.6**（`us-*` 区域是 `us.anthropic.claude-opus-5-6`），而它带来了一条新的数据保留要求，账号没开对应模式就直接拒单。

## 12 月 21 日 AWS 上线了什么

Claude Opus 5.6 和 Claude Sonnet 5.6 已上 **Amazon Bedrock** 与 **Claude Platform on AWS**，Bedrock 上通过 `bedrock-runtime` 的跨区域推理（CRIS）profile 调用：

| 模型 | 价格（Anthropic 官方标价） | Bedrock 可用 profile |
|---|---|---|
| Claude Opus 5.6 | 每百万 Token $4 / $20 | Global、US、GovCloud (US) |
| Claude Sonnet 5.6 | 每百万 Token $2 / $10 | Global、US、India、GovCloud (US) |

两个模型在 Bedrock 上都支持 **Batch 推理，输入输出 5 折**。Claude Code 文档已经把关卡内可用的 Opus 5.6 写进内置默认 `opus` 别名，Sonnet 5.6 则是 Invoke API 的小模型/快模型。

![Claude Code 官方文档「Claude Code on Amazon Bedrock」页面](../../../assets/images/blog/claude-code-amazon-bedrock-2.png)

*Claude Code 官方文档的 Amazon Bedrock 部署页（code.claude.com），2026 年 12 月 22 日截取。*

## 三种配法：向导还是环境变量

**向导**：运行 `claude`，在登录提示里选 **3rd-party platform → Amazon Bedrock**。已经登录过的运行 `/setup-bedrock`；在 `CLAUDE_CODE_USE_BEDROCK=1` 设置之前，这条命令不会出现在菜单里，要手打全称。向导会让你选认证方式（AWS profile、Bedrock API key、access key 或环境里的凭据），验证账号能调哪些 Claude 模型，并把 pin 的模型写进 `~/.claude/settings.json`。

**环境变量（CI、脚本、团队统一部署）**：

```bash
export CLAUDE_CODE_USE_BEDROCK=1
export AWS_REGION=us-east-1                       # 你的 profile 已带区域则可省
export AWS_BEARER_TOKEN_BEDROCK=your-bedrock-key  # 或者用 AWS profile / access key
# 可选：自定义端点或网关
# export ANTHROPIC_BEDROCK_BASE_URL=https://bedrock-runtime.us-east-1.amazonaws.com
```

**固定模型版本。** 别名会落后于最新发布，也可能在你的账号里还没开通，所以建议直接 pin：

```bash
export ANTHROPIC_DEFAULT_OPUS_MODEL='us.anthropic.claude-opus-5-6'
export ANTHROPIC_DEFAULT_SONNET_MODEL='us.anthropic.claude-sonnet-5-6'
```

前缀跟区域走：`us-` → `us.`，`eu-` → `eu.`，`ap-` → `apac.`，`us-gov-` → `us-gov.`，其余 `global.`。不想锁死版本、只想换前缀就设 `ANTHROPIC_BEDROCK_REGION_PREFIX`（合法值 `us`、`eu`、`apac`、`jp`、`au`、`global`）；设成 `global` 时 `opus` 解析为 `global.anthropic.claude-opus-5-6`。

## aws_review 数据保留坑（真正会卡住人的地方）

Claude Opus 5.6 在 Anthropic 那边是 **Covered Model**。在 Bedrock 上它只能跑在保留提示词与回复最长 30 天的模式里，由 AWS 人员在 AWS 边界内做安全审查。两种结果：

- 账号本来就开了数据保留（比如为了用 Claude Fable）：请求放行，Claude Code 一切到 Opus 5.6，你的数据就开始被保留。
- 数据保留关着、账号又没被确认零数据保留（ZDR）：**Bedrock 直接拒绝请求**。你得在每个用到的区域打开 `aws_review` 保留模式，或者退回 Opus 5.5——在托管设置里把 `ANTHROPIC_DEFAULT_OPUS_MODEL` pin 成 `us.anthropic.claude-opus-5-5` 即可。

这条最容易把 CI 流水线和共用开发账号打挂：报错不是 IAM 也不是额度，而是模型层面的策略拦截。官方给的唯一例外是 Enterprise Frontier Safeguards（EFS），符合条件的 ZDR 客户才能以零保留用 Opus 5.6。

## IAM 与前置条件

在 Bedrock 控制台 **Model catalog** 提交一次用例表（AWS Organizations 可用 `PutUseCaseForModelAccess` 只提交一次）。角色或 Bedrock API key 至少要有：

- `bedrock:InvokeModel`、`bedrock:InvokeModelWithResponseStream`
- `bedrock:ListInferenceProfiles`、`bedrock:GetInferenceProfile`——最后这条让 Claude Code 把 application inference profile ARN 解析成正确的请求格式；没有它，每换一个新模型就要多一次重试往返。

## 接 Bedrock 之后少了什么

- **WebSearch 工具不可用**：Claude Code 内置联网搜索在 Bedrock 上没有。
- `/logout` 不可用（认证走 AWS 凭据）。
- v2.1.196 之前 `/context` 的 token 计数全是 0；TLS 检查代理下的证书报错在 v2.1.261 修掉。
- 报 `400` 且点名 model ID，多半是这个模型不在 **Mantle**（另一套 lineup，权限是 `bedrock-mantle:` 开头），或者 profile 前缀写错。

## Bedrock 还是中转：怎么选

公司本来就在用 AWS、要 IAM/CloudTrail/Guardrails、或者要吃 Batch 5 折，Bedrock 值得折腾。个人开发者就未必：AWS 账号、用例表、区域、跨区 profile，再加一个保留开关，全是前置环节。反过来，一个兼容 Anthropic Messages API 的中转只要三行：

```bash
export ANTHROPIC_BASE_URL=https://api.poixe.com
export ANTHROPIC_AUTH_TOKEN=$POIXE_API_KEY
claude --model claude-sonnet-5-5
```

Poixe AI 上架模型一律按官方价 ×0.8 计费（`level_config` 2000: 0.8）。截至 **2026 年 12 月 22 日**，`GET https://api.poixe.com/v1/models` 返回 186 个模型 ID，但 `claude-opus-5-6` 还没上架；5.5 这一代的价格是：

| 模型 | Anthropic 官方价 | Poixe 8.0 折 |
|---|---|---|
| `claude-opus-5-5` | $4 / $20 | $3.20 / $16.00 |
| `claude-sonnet-5-5` | $2 / $10 | $1.60 / $8.00 |

## 一个网关相关的坑

如果 Bedrock 网关把响应重新封装成 server-sent events，Claude Code 解不开流，就会在每一轮悄悄退化成非流式（一段话生成完才出现）。可以设 `CLAUDE_CODE_DISABLE_BEDROCK_CONTENT_TYPE_DEFAULT=1` 让它按 SSE 读取；但 Anthropic 官方给的建议更直接：**既兼容 Anthropic Messages API、又把 Bedrock 流转成 SSE 的网关，应该用 `ANTHROPIC_BASE_URL` 接入，而不是 `CLAUDE_CODE_USE_BEDROCK`。**

想对比 Sonnet 5.6 的价格和 5.5 旧代码会踩的改动，看这篇：[Claude Sonnet 5.6 API 多少钱](https://poixeai.github.io/blog/posts/zh/claude-sonnet-5-6-api-pricing/)。

## 参考来源

- [AWS Machine Learning Blog：Introducing Claude Opus 5.6 and Claude Sonnet 5.6 on AWS（2026-12-21）](https://aws.amazon.com/blogs/machine-learning/introducing-claude-opus-5-6-and-claude-sonnet-5-6-on-aws/)
- [Claude Code 文档：Claude Code on Amazon Bedrock](https://code.claude.com/docs/en/amazon-bedrock)
- [Claude Code 文档：Model configuration（模型别名）](https://code.claude.com/docs/en/model-config)
- [Claude Opus 5.6 模型页](https://platform.claude.com/docs/en/models/opus-5-6/overview)
- [Amazon Bedrock data retention](https://docs.aws.amazon.com/bedrock/latest/userguide/data-retention.html)
- [Amazon Bedrock 定价](https://aws.amazon.com/bedrock/pricing/)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models) 与 `https://backend.poixe.com/api/tool/price_v2`（均于 2026-12-22 查询）、[Poixe 价格页](https://poixe.com/pricing)
