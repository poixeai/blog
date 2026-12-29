---
title: "OpenAI API 价格表 2027：全部 GPT 模型单价、1 月 14 日下线清单，和 8 折之后的价格"
pubDatetime: 2026-12-29T09:30:00Z
modDatetime: 2026-12-29T09:30:00Z
description: "2026-12-29 实读 OpenAI API 价格表：GPT-6.3 Astra $8/$40、GPT-6.2 Sol $2/$10、GPT-6 Luna $0.10/$0.50；gpt-4o、gpt-4.1 于 2027-01-14 下线；同一批 20 个 GPT 模型在 Poixe AI 8.0 折之后的单价，以及每 1000 次请求的真实花销。"
tags: [openai, api-pricing, gpt, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/openai-api-pricing-2027-cover.png"
---

![Poixe AI 模型价格页 ChatGPT 标签：每一行都有 8.0 折徽章，原价划掉、折后价写在旁边](../../../assets/images/blog/openai-api-pricing-2027-cover.png)

*2026-12-29 的 Poixe AI 模型价格页（ChatGPT 标签）：原价划掉，旁边是 8.0 折后的价格。图片来源：poixe.com/pricing。*

同一个 GPT-6.3 Astra，两个人口中两个价：OpenAI 官方价格页写 **输入 $8.00 / 输出 $40.00 每百万 token**，中转站写 **$6.40 / $32.00**。都没错——中转站是在官方价上直接打 8.0 折，再把原价划掉摆在你面前。这篇把当前整条 GPT 线放在一张表里：官方价、缓存价、8 折价，以及每 1000 次普通请求要花多少钱，省得你在脑子里换算。

![OpenAI 官方价格页 Flagship models：gpt-6.3-astra $8.00/$40.00、gpt-6.2-sol $2.00/$10.00、gpt-6.1-terra $1.00/$5.00、gpt-6-luna $0.10/$0.50](../../../assets/images/blog/openai-api-pricing-2027-2.png)

*2026-12-29 的 OpenAI 官方定价页，Standard / Short 档。图片来源：developers.openai.com。*

## 全部在售 GPT 模型：官方价 vs 8 折价

单位都是美元 / 百万 token，Standard 档、短上下文（输入 272,000 token 以内）。最后一列按每次请求 1,200 输入 + 300 输出，算 1,000 次请求的总价——这是各家价格对比站通用的算法。

| 模型 | 官方输入 | 缓存输入 | 官方输出 | Poixe 输入（8 折） | Poixe 输出（8 折） | 千次请求（Poixe） |
|---|---:|---:|---:|---:|---:|---:|
| gpt-6.3-astra | $8.00 | $0.40 | $40.00 | $6.40 | $32.00 | $17.28 |
| gpt-6.2-astra | $8.00 | $0.40 | $40.00 | $6.40 | $32.00 | $17.28 |
| gpt-6-astra | $10.00 | $1.00 | $50.00 | $8.00 | $40.00 | $21.60 |
| gpt-6.2-sol | $2.00 | $0.10 | $10.00 | $1.60 | $8.00 | $4.32 |
| gpt-6.1-sol | $2.00 | $0.10 | $10.00 | $1.60 | $8.00 | $4.32 |
| gpt-6-sol | $2.00 | $0.20 | $10.00 | $1.60 | $8.00 | $4.32 |
| gpt-6.1-terra | $1.00 | $0.05 | $5.00 | $0.80 | $4.00 | $2.16 |
| gpt-6-luna | $0.10 | $0.01 | $0.50 | $0.08 | $0.40 | $0.22 |
| gpt-5.6-sol | $5.00 | $0.50 | $30.00 | $4.00 | $24.00 | $12.00 |
| gpt-5.6-terra | $2.00 | $0.20 | $12.00 | $1.60 | $9.60 | $4.80 |
| gpt-5.6-luna | $0.20 | $0.02 | $1.20 | $0.16 | $0.96 | $0.48 |
| gpt-5.5 | $5.00 | $0.50 | $30.00 | $4.00 | $24.00 | $12.00 |
| gpt-5.4 | $2.50 | $0.25 | $15.00 | $2.00 | $12.00 | $6.00 |
| gpt-5.4-mini | $0.75 | $0.075 | $4.50 | $0.60 | $3.60 | $1.80 |
| gpt-5.4-pro | $30.00 | — | $180.00 | $24.00 | $144.00 | $72.00 |
| gpt-5.2 | $1.75 | $0.175 | $14.00 | $1.40 | $11.20 | $5.04 |
| gpt-4o | $2.50 | $1.25 | $10.00 | $2.00 | $8.00 | $4.80 |
| gpt-4o-mini | $0.15 | $0.075 | $0.60 | $0.12 | $0.48 | $0.29 |
| gpt-4.1 | $2.00 | $0.50 | $8.00 | $1.60 | $6.40 | $3.84 |
| gpt-oss-120b | $0.15 | — | $0.60 | $0.12 | $0.48 | $0.29 |
| gpt-oss-20b | $0.10 | — | $0.50 | $0.08 | $0.40 | $0.22 |

## 这 8 折是怎么算出来的

按 Poixe 文档的说法，扣费分三步：先按厂商官方 token 单价算出官方成本，再乘平台折扣，最后才扣余额。价格接口（`backend.poixe.com/api/tool/price_v2`）里每一行仍然存着官方原价和一个 **0.8** 的 `level_config`（`{"2000":0.8}`）；老的"等级越高折扣越大"体系已经在 2026-12-08 停用，现在每一行挂的都是同一个 8.0 折徽章。缓存输入同样打 8 折。文档还补了一句：充值时会锁定你当时享受到的折扣。

2026-12-29 查 `/v1/models` 共 **188 个模型 ID**，其中 **75 个属于 GPT 系**（`gpt-*` 加上 `o1`、`o3`、`o4` 的快照）。站点口径是 57%+ 的模型免费（约 106 个）。最低 **$5** 起充，同一个 key 同时支持 `https://api.poixe.com/v1` 的 Chat Completions / Responses，以及不带 `/v1` 的 Anthropic Messages 端点（`https://api.poixe.com`）。

## 写代码最便宜的 GPT

只看输出价，值得记的只有三档：**gpt-6-luna** 8 折后 $0.08/$0.40，**gpt-6.1-terra** $0.80/$4.00，**gpt-6.2-sol** $1.60/$8.00。按上面 1,000 次请求的假设，分别是 $0.22、$2.16、$4.32——同样是 1,500 token，差了 20 倍。旗舰 **gpt-6.3-astra** 跑同一批要 $17.28，所以多数 Agent 团队会分层路由：luna 用来总结和读文件，terra / sol 用来改代码，一个任务连挂两次再上 astra。

## 四个会改变账单的细节

- **长上下文直接翻倍。** 输入超过 272,000 token，OpenAI 的 Long 价适用于该请求的全部输入输出：gpt-6.3-astra 变成 $16/$60。上表只算 Short。
- **Batch 半价，但有坑。** Batch 的 gpt-6.3-astra 是 $4/$20，但官方脚注写明 6.3 与 6.2 的 Astra、Sol "只支持 Batch、不支持 Flex"；符合条件的后台请求在 2 小时完成窗口内再降 30%、8 小时窗口降 40%。
- **Fast 和 Ultrafast 是倍数。** Fast 是 2 倍（6.3 Astra $16/$80）；Ultrafast 对 gpt-6.2-astra、6.2-sol 是 3 倍，而这个促销价 **2027-02-28 结束**，3 月 1 日起这两个模型变成 Standard 的 6 倍。
- **附加费是悄悄叠上去的。** 数据驻留（区域处理）对 2026-03-05 以后发布的模型加 10%，FedRAMP 再加 10%，Private Inference（alpha）加 40%。自助微调已于 2026-12-15 停止接受新任务。

## 真正会消失的东西

OpenAI 的弃用表给的是硬日期：TTS 模型（`tts-1`、`gpt-4o-mini-tts`）**2027-01-06** 下线；**gpt-4o、gpt-4o-mini、gpt-4.1、gpt-4.1-mini 在 2027-01-14 下线**，建议替换成 `gpt-6-luna`；音频与实时模型 1 月 20 日跟进；gpt-image-2 是 2 月 10 日；whisper 和 transcribe 系列 2 月 26 日；gpt-5.3-codex、gpt-5.4-nano、gpt-5.1 是 4 月 1 日。

有个坑要提前说：中转站的模型列表是滞后的。12 月 29 日 Poixe 的 `/v1/models` 里仍然能查到 `gpt-4o`、`gpt-4.1`、`gpt-5`、`gpt-5.3-codex`——有的官方已经下线半个月，有的还没到日期。列表里有，不等于上游还在；排预算请按当前一代模型来算。

## 参考来源

- OpenAI API 定价页（Standard / Fast / Ultrafast / Batch 表、Long 价、附加费），2026-12-29 读取：https://developers.openai.com/api/docs/pricing
- OpenAI API 弃用页（下线日期与替换表），2026-12-29 读取：https://developers.openai.com/api/docs/deprecations
- Poixe AI 价格接口与模型列表，2026-12-29 读取：`https://backend.poixe.com/api/tool/price_v2`、`https://api.poixe.com/v1/models`（188 个 ID）
- Poixe AI 定价页（8.0 折徽章、$5 起充）：https://poixe.com/pricing
- 相关旧文（gpt-5 下线与中转列表滞后）：/blog/posts/zh/gpt-5-api-shutdown/
