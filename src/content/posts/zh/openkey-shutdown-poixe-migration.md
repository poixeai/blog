---
title: "OpenKey.Cloud 12 月 31 日正式关停：$1/$5 迁移赠金怎么领、余额怎么转、接口怎么换"
pubDatetime: 2026-12-16T16:31:00Z
modDatetime: 2026-12-16T16:31:00Z
description: "OpenKey.Cloud 将于 2026 年 12 月 31 日停止处理 API 请求。官方公告要点：即日起停止充值、1 月 20 日前注册用户可领 $1/$5 迁移赠金、剩余余额按实付金额折算转入 Poixe、旧 Level 体系已取消改为官方价统一 8.0 折，附换接口清单。"
tags: [openkey, api-gateway, migration]
draft: false
ogImage: "../../../assets/images/blog/openkey-shutdown-poixe-cover.png"
---

![OpenKey.Cloud 首页与停止运营通知弹窗](../../../assets/images/blog/openkey-shutdown-poixe-cover.png)

*OpenKey.Cloud 首页上的停运公告：2026 年 12 月 31 日正式停止运营，并给出迁移文档入口。图片来源：openkey.cloud 页面截图（2026-12-16）。*

跑了三年多的 OpenKey.Cloud 要关了。2026 年 12 月 10 日发布的官方公告写得很明确：即日起停止充值和系统维护，**2026 年 12 月 31 日正式停止运营、不再处理任何 API 请求**，关停后数据保留一年用于处理额度迁移、退款和售后。后续业务全部由同团队的新平台 Poixe AI 承接——公告里也说了，目前 OpenKey 的所有模型请求其实已经由 Poixe 底层系统处理。

如果你还有脚本或编程工具里挂着 OpenKey 的 key，这个月就得动手了。下面是公告的浓缩版和切换清单。

## 时间表

| 时间 | 发生什么 |
|---|---|
| 2026-12-10 | 停止充值与维护；开放额度迁移 / 退款申请 |
| 2026-12-31 | OpenKey 正式停止运营，不再处理 API 请求 |
| 关停后一年内 | 保留用户及订单数据，用于处理剩余额度、退款和售后 |

## 迁移赠金：$1 或 $5，要手动领

**2026 年 1 月 20 日之前注册**、且绑定了邮箱的账号可以领：

| OpenKey 账号 | Poixe 赠金 |
|---|---|
| 普通用户 | $1 Credits |
| 付费用户（有过任意充值记录） | $5 Credits |

赠金不会自动到账。要用**和 OpenKey 相同的邮箱**注册 [poixe.com](https://poixe.com)，然后打开 [迁移权益领取页](https://poixe.com/programs/migration-openkey) 点领取。赠金只能抵扣平台内的 API 消耗，不能提现，和下面的余额迁移是两回事。

## 剩余余额怎么转

余额不会自动划转，因为两边计费体系完全不同。OpenKey 的 token 定价默认是**官方价的 12 倍**，充值按约 **1 元人民币 = 1 美元 OK 额度**，所以账面上的 1 美元 OK 额度并不等于 1 美元官方消费。Poixe 则是**美元余额**，按官方价算出成本后再乘平台折扣（目前统一 **8.0 折**，即官方价打八折）直接扣。客服的换算逻辑是倒推你实际付了多少钱：

1. 算出剩余额度占当初购买额度的比例；
2. 用这个比例乘当初实付的人民币金额；
3. 按当前汇率换成美元，充进 Poixe 余额。

文档给了个例子：充 500 元买到 1,000 美元 OK 额度，剩 600 美元（60%），对应实付 300 元，按 1 美元 ≈ 7 元折合约 **$42.86** 进 Poixe 账户。不想继续用 Poixe 的话，公告说也可以联系客服申请退还剩余付费额度，金额以历史订单和核算结果为准。

还有一个计费变化要留意：Poixe 已于 **2026 年 12 月 8 日取消旧的用户 Level 体系**，改成统一的「官方价 + 平台折扣」。老余额继续按当初充值时的折扣计费，不受影响，但下次充值可能按当前统一折扣重新定价，充值前先看 [poixe.com/pricing](https://poixe.com/pricing)。

![Poixe 文档 OpenKey 用户迁移计划页面](../../../assets/images/blog/openkey-shutdown-poixe-docs.png)

*Poixe 文档的迁移计划页，顶部有 12 月 8 日计费调整提示。图片来源：Poixe 文档页面截图。*

## 切换清单

1. **注册 Poixe**，邮箱和 OpenKey 保持一致（领赠金要用）。
2. **领取迁移赠金**：迁移权益页点领取。
3. **联系客服**办理余额划转或退款：准备好两边账号邮箱、要迁移的金额、订单截图（能加快核验）。
4. **在 Poixe 控制台创建新 API Key**，充值是 $5 起。
5. **更新应用和客户端里的接口地址、Key 和模型名**：
   - OpenAI 兼容 / Responses 客户端（OpenAI SDK、Codex CLI、OpenCode）：`https://api.poixe.com/v1`
   - Anthropic Messages 客户端（Claude Code）：`https://api.poixe.com`，**不带 `/v1`**
   - 模型名：用 `GET https://api.poixe.com/v1/models` 核对（撰写时 186 个模型），或查[文档模型列表](https://docs.poixe.com/cn/docs/models-pricing/models)。`openai/gpt-5.2` 这种前缀可以指定厂商；`:free` 后缀是免费模型，只能在 Chat Completions 协议下、走默认路由使用。
6. **试跑一次请求**，确认正常后再停掉旧平台。

新平台上有几件事值得知道：免费模型是真实存在的——[poixe.com/products/free](https://poixe.com/products/free) 写着 186 个模型里 106 个可免费调用，分大杯/小杯两组独立配额、每天刷新，适合测试和接入验证。协议支持 OpenAI Chat Completions、OpenAI Responses、Anthropic Messages、Google Gemini Content 四种，大多数客户端只改域名和 Key 就能跑。另外请求如果中途断连，可以用 [Recoveries API](https://docs.poixe.com/cn/api-reference/extension-api/recoveries/overview) 把已经生成的结果取回来，不用为同一次请求付两遍钱。

## 参考来源

- OpenKey.Cloud 停止运营及迁移公告：https://community.poixe.com/t/topic/653（2026-12-10 发布，2026-12-16 查阅）
- OpenKey.Cloud 官网停运弹窗：https://openkey.cloud/（2026-12-16 截图）
- Poixe 文档 — 迁移计划（OpenKey 用户）：https://docs.poixe.com/cn/programs/migration-openkey
- Poixe 文档 — 模型价格：https://docs.poixe.com/cn/docs/models-pricing/pricing
- Poixe 文档 — 模型命名：https://docs.poixe.com/cn/api-reference/introduction/model-naming
- Poixe 文档 — 接口地址（Base URL）：https://docs.poixe.com/cn/api-reference/introduction/base-url
- Poixe AI 模型价格：https://poixe.com/pricing
- Poixe AI 免费模型：https://poixe.com/products/free
