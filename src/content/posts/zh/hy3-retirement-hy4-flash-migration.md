---
title: "腾讯云 hy3 今天 0 点正式下线：5 个混元旧模型参数对照表、哪些会自动切到 hy4-flash，以及接下来三个下线日（2026 年 12 月）"
pubDatetime: 2026-12-30T00:10:00Z
modDatetime: 2026-12-30T00:10:00Z
description: "北京时间 2026 年 12 月 30 日 00:00，腾讯云 TokenHub、ADP、CloudBase 同时下线 5 个混元旧模型参数值。下面是对照表、hy3 自动切到 hy4-flash 的三个前置条件、随 hy3 一起下线的 hunyuan-v3 Provider，以及 1 月 3 日、7 日、22 日另外三批下线。"
tags: [hunyuan, tencent, model-deprecation, hy3, hy4-flash]
draft: false
ogImage: "../../../assets/images/blog/hy3-retirement-hy4-flash-migration-cover.png"
---

![腾讯云 CloudBase 公告：混元多款旧版本模型于 2026 年 12 月 30 日 00:00 下线](../../../assets/images/blog/hy3-retirement-hy4-flash-migration-cover.png)

*CloudBase 公告页截图（2026-12-30）：5 个下线模型参数值，3 个自动切，2 个不自动切。*

如果你的代码里还写着 `hy3`，那它从北京时间 2026 年 12 月 30 日 00:00 起就已经在调一个下线的模型了。腾讯云大模型服务平台 TokenHub、智能体开发平台 ADP 和云开发 CloudBase 的联合公告，今天一次性下线 5 个混元旧版本 model 参数值，其中只有 1 个带自动切换。下面把对照表、自动切换的前置条件、容易漏的 Provider 变化，以及 1 月已经排好的另外三批下线一起列清楚。

## 今天下线的 5 个 model 参数值

公告 2026-11-30 发布，TokenHub 与 CloudBase 两侧都是这 5 行：

| 下线模型（model 参数值） | 建议迁移模型 | 是否自动切换 |
|---|---|---|
| `hy3` | `hy4-flash` | 是 |
| `hunyuan-t1-vision-20250916` | `hy4` | 否 |
| `hy-vision-2.0-instruct` | `hy4` | 否 |
| `hy-role` | `hy4-flash` | 否 |
| `hunyuan-role-latest` | `hy4-flash` | 否 |

ADP 侧的清单只有 3 行——`hy3`、`hy-vision-2.0-instruct`、`hunyuan-role-latest`，替换目标一致。在 ADP 上跑的就按这 3 行查。

## 自动切换保住了什么、没保住什么

`hy3` 是唯一有兜底的，但这个兜底有门槛。公告写的是 12 月 30 日 00:00 起，平台会把**符合条件**的未迁移用户自动切到 `hy4-flash`：

- **后付费 API 用户**：新模型必须已经开了按量付费（公告指向它的「启用管理」文档）。
- **Token Plan 个人版用户**：必须是拿 Token Plan API Key 发起的调用。
- **ADP** 另算：套餐用户由系统自动切换；非套餐用户要在 2026-12-09 之后自己去控制台「计费资源清单—后付费设置」把替换模型的后付费开关打开，不开无法继续调替换模型。

不满足条件的，平台不切，下线后再请求就是报错。另外 4 个视觉/角色类参数值公告标的就是「否」，到期直接报错，没有缓冲。

更关键的是，自动切换只管「流量还通、账单继续出」，公告自己列了六件它不做的事：不改你代码里的 model 字符串、不修参数层面的不兼容、不保证你符合切换条件、不保证价格跟原来一样、不保证输出效果一致、不替你配超时和重试（公告原文提示切换期间可能出现数秒级请求超时，建议提前配置超时与重试机制）。切换后按 `hy4-flash` 的计费规则走，如果新模型不合业务需求，还可以手动换到别的模型。

## 云开发的坑：Provider 跟着一起下线

用 CloudBase 的多一个要 grep 的字符串：`hunyuan-v3` 这个 Provider 只支持 `hy3`，会随 `hy3` 在 12 月 30 日 00:00 一同下线。代码里是 `createModel("hunyuan-v3")` 的，要把 Provider 改成 `cloudbase`，同时把 `model` 换成迁移目标，比如 `hy4-flash`。

还有个时间线细节：12 月 24 日 14:00 起，腾讯云已经把 `hy4-flash` 静默升级成了 Hy4.1 flash（另一份公告 detail/2636），平台自动完成、不用迁移。也就是说，你配置里写的还是 `hy4-flash`，但这一周内这个 ID 背后的模型已经换过一次，现在又要接住所有 `hy3` 的流量。ID 没变、官方价也没变（输入/输出每百万 $0.07 / $0.281），但输出不一定还是你测过的那一版。

国际站账号看 tencentcloud.com 的英文公告（101632），范围更窄，只点了 `hy3` 和 TokenHub/ADP。

## 接下来三个下线日，已经写在公告里

另外三份公告不是「以后再说」，而是已经发布、带日期，和混元那份在同一个 CloudBase 公告列表里：

| 下线时间（北京时间） | 下线参数值 | 替换 | 自动切换 |
|---|---|---|---|
| 2027-01-03 00:00 | `step-5-preview` | `step-5` | 是 |
| 2027-01-07 00:00 | `kimi-k2.6`、`kimi-k2.7-code`、`kimi-k2.7-code-highspeed` | `kimi-k3` | 是 |
| 2027-01-22 00:00 | `deepseek-v4.1-flash`、`deepseek-v4.1-flash-1017` | `deepseek-v4.1-flash-1214` | 是 |

![CloudBase 公告：Kimi-K2.6、Kimi-K2.7-Code 系列于 2027 年 1 月 7 日下线](../../../assets/images/blog/hy3-retirement-hy4-flash-migration-2.png)

*Kimi 这份公告要细读：自动切到 `kimi-k3` 不会替你改 `thinking` 参数。*

Kimi 这批是最容易踩的。`kimi-k3` 的深度思考由顶层 `reasoning_effort` 控制，跟 K2.x 系列的 `thinking.type` 不是一回事，公告明确写了「自动切换不会修改代码中的 `thinking` 参数」，要迁的时候自己调。原样留着，切换后要么报参数错，要么思考档位被静默忽略。DeepSeek 那份反过来，有个提示：之前从 `deepseek-v4-flash-0731` 自动切到 `deepseek-v4.1-flash` 的用户，这次到期会再自动切到 `deepseek-v4.1-flash-1214`，不用额外操作。

## 价格顺带说一下

混元 **Hy4** 的首发 5 折还在，到 12 月 31 日 23:59:59 结束（每百万输入/输出 $0.834 / $2.501），1 月 1 日起恢复原价；**Hy4 flash**（底下已经是 Hy4.1 flash）维持 $0.07 / $0.281、1M 上下文。从 `hy3` 迁走、量又不大的话，`hy4-flash` 是最便宜的选择；原来在用视觉或 role 模型的，要迁到 `hy4`，价格大概是 flash 的 12 倍，这一步最好先跑自己的测试集再定。

## 走 Poixe 的话要不要动

2026 年 12 月 30 日实测：Poixe 的 `/v1/models` 共 188 个模型 ID，里面没有 `hy3`、没有 `hy4`，也没有任何 `hunyuan-*`；价格 JSON 里同样没有混元的 vendor 键。所以这批下线影响不到 Poixe 用户，配置不用改。

不过有两点值得留意。其一，Poixe 确实有 Kimi 的几个 ID（`kimi-k2.6`、`kimi-k2.7-code`、`kimi-k2.7-code-highspeed`、`kimi-k3`），但腾讯云 1 月 7 日的期限是腾讯云自己接入服务的下线节奏，不是 Moonshot 对所有渠道的排期。其二，模型 ID 的寿命不跨平台同步：Kimi 12 月 18 日从自家 App 和 Kimi Code 套餐里退役了 K3，而 Poixe 上 `kimi-k3` 12 月 30 日仍在列、8.0 折后每百万 $2.352 / $11.768。别拿一个平台的公告去推另一个平台的 ID 还能活多久。

## 今天就能做的检查清单

1. 在代码里 grep 这 5 个字符串，再加上 `hunyuan-v3` 和 `createModel("hunyuan-v3")`。
2. 依赖 `hy3` 自动切换的，确认 `hy4-flash` 的后付费开关已开（或者调用带的是 Token Plan Key），否则现在已经在报错。
3. 检查超时和重试配置——公告自己提示切换期间可能有数秒级超时。
4. 用评测集重跑 `hy4-flash`，别只看「返回 200」。
5. 把 1 月 3 日、7 日、22 日三个日子的提醒加上，Kimi 那批提前把 `thinking.type` 改成 `reasoning_effort`。

## 参考来源

- 腾讯云公告（TokenHub + ADP + CloudBase，5 个混元旧模型下线，2026-11-30 发布）：https://cloud.tencent.com/announce/detail/2602
- 腾讯云开发 CloudBase 公告（同一张 5 行表 + `hunyuan-v3` Provider 迁移）：https://docs.cloudbase.net/ai/announcement/hunyuan-legacy-models-offline
- 腾讯云公告：Hy4 flash 于 2026-12-24 14:00 静默升级为 Hy4.1 flash：https://cloud.tencent.com/announce/detail/2636
- 腾讯云国际站英文公告（仅 hy3）：https://www.tencentcloud.com/announce/detail/101632
- CloudBase：Step-5-Preview 2027-01-03 下线：https://docs.cloudbase.net/ai/announcement/step-5-preview-offline
- CloudBase：Kimi-K2.6 / Kimi-K2.7-Code 2027-01-07 下线：https://docs.cloudbase.net/ai/announcement/kimi-k2.6-k2.7-offline
- CloudBase：DeepSeek-V4.1-Flash 2027-01-22 下线：https://docs.cloudbase.net/ai/announcement/deepseek-v4.1-flash-offline
- Poixe AI 模型列表与价格（2026-12-30 查）：https://api.poixe.com/v1/models 、https://poixe.com/pricing
- Poixe Blog 之前对 Hy4 / Hy4.1 flash 价格的核对：https://poixeai.github.io/blog/posts/zh/hunyuan-hy4-api-pricing/ 、https://poixeai.github.io/blog/posts/zh/hunyuan-hy4-1-flash/
