---
title: "MiniMax M Plan 接 Claude Code 怎么配：settings.json、两个 Key 的坑和 $22/月的真实额度（2026 年 12 月）"
pubDatetime: 2026-12-31T01:20:00Z
modDatetime: 2026-12-31T01:20:00Z
description: "MiniMax 现在有专门的 Claude Code 接入页和 $22–$200/月的 M Plan 订阅（M4 带 1M 上下文）。这篇给出 settings.json 配置、M Plan API Key 与按量 Key 不能混用的坑、额度窗口规则，以及深度算下来什么时候按量计费（$0.80/$3.10）更便宜。"
tags: [minimax, claude-code, api-gateway, pricing]
draft: false
ogImage: "../../../assets/images/blog/minimax-claude-code-setup-cover.png"
---

![MiniMax API 平台定价概览页的 LLM 价格表，2026-12-31 截图](../../../assets/images/blog/minimax-claude-code-setup-cover.png)

*MiniMax 官方定价概览页（2026 年 12 月 31 日截图）：M4 输入 $0.80 / 输出 $3.10 每百万 token，旁边是 Highspeed 和 US 托管版，M3.1 Flash 输入 $0.15 / 输出 $0.60。*

MiniMax 12 月 3 日发了 M4——2.74 万亿参数的开放权重旗舰，带 1M 上下文——文档里也加了一页专门的 Claude Code 接入说明。卖点很直接：订 **M Plan**，$22 到 $200 一个月，把 M Plan 的 API Key 填进 `~/.claude/settings.json`，就能拿 Claude Code 跑 M4，不用按 token 计费。

划不划算藏在 FAQ 的细节里。下面这套配置、价格和坑，**2026 年 12 月 31 日**核对过。

## M Plan 四档价格与每单位成本

| 档位 | 月付 | 年付 | 额度（相对 Go） | 每 1× 成本 |
|---|---|---|---|---|
| Go | $22 | 按 10 个月算（送 2 个月） | 1× | $22.00 |
| Explore | $55 | 同上 | 3× | $18.33 |
| Build | $132 | 同上 | 7.5× | $17.60 |
| Scale | $200 | 同上 | 11.5× | $17.39 |

年付没有单独标价，规则就是「付 10 个月送 2 个月」。最后一列是我自己算的，不是官方数字：Explore 往上才出现折扣（Go 每个额度单位的单价最贵），Build 到 Scale 几乎打平。官方不支持降档；升档按剩余时间折算、补差价即时生效。

![MiniMax M Plan 页面四张价格卡，2026-12-31 截图](../../../assets/images/blog/minimax-claude-code-setup-2.png)

*2026 年 12 月 31 日的 M Plan 页面：Go $22、Explore $55、Build $132、Scale $200，年付送两个月。*

官方**不公布**「1×」到底是多少 token，只说额度消耗跟模型、上下文长度、任务复杂度和推理强度有关，M4 和视频消耗最快。所以「Go 够不够」的诚实答案是：先订一个月，然后用下面的接口看用量。按 M4 的挂牌价粗算，$22 大概相当于 2750 万输入 token 或 710 万输出 token。

## 订阅里有什么，什么在吃额度

四个档位都包含 M4、M3.1 Flash、DeepSeek V4.1 Flash、H3 Image 和语音模型，外加网页搜索和多模态理解。Explore 及以上才带 H3 视频模型和 H3 Image Highspeed——Go 完全没有视频。

额度按两个窗口算，这是最容易忽略的地方：

| 档位 | 5 小时窗口 | 周窗口 |
|---|---|---|
| Go / Explore / Build | 只有 M3.1 Flash 等非 M4 模型 | 全部模型 |
| Scale | 无 | 全部模型 |

在 Go、Explore、Build 上，**M4、DeepSeek V4.1 Flash、图像和视频模型只消耗周额度**——5 小时窗口用完以后还能继续用 M4 写代码。窗口从你第一次使用开始算，不是固定钟点：10:00 开始的 5 小时窗口 15:00 结束，哪怕你中午就用爆了也只能等到 15:00。没用完的额度不滚存。Credits（也可以单买）从购买日起一年有效，并且只在订阅额度用完后再扣。

## 把 Claude Code 指向 MiniMax

手动改 `~/.claude/settings.json`：

```json
{
  "env": {
    "ANTHROPIC_BASE_URL": "https://api.minimax.io/anthropic",
    "ANTHROPIC_AUTH_TOKEN": "<MINIMAX_API_KEY>",
    "CLAUDE_CODE_AUTO_COMPACT_WINDOW": "524288",
    "CLAUDE_CODE_EFFORT_LEVEL": "max",
    "ANTHROPIC_MODEL": "MiniMax-M4[1m]",
    "ANTHROPIC_DEFAULT_SONNET_MODEL": "MiniMax-M4[1m]",
    "ANTHROPIC_DEFAULT_OPUS_MODEL": "MiniMax-M4[1m]",
    "ANTHROPIC_DEFAULT_HAIKU_MODEL": "MiniMax-M4[1m]"
  }
}
```

官方文档推荐模型名写 `MiniMax-M4[1m]`（1M 上下文写法）、自动压缩窗口设 512K（524288）、推理强度 `max`。另外两条路：跑 `npx -y mmx-cli@latest agent setup`，它会顺手装 Claude Code 并改好 settings.json；或者用 CC Switch 里的 MiniMax 预设，勾选「Declare 1M」。进 Claude Code 后用 `/status`（应显示 `api.minimax.io/anthropic`）和 `/model`（应显示 `MiniMax-M4`）验证。

## 两个 Key 的坑

一个 MiniMax 账号有两种 API Key，**不能混用**：

- **M Plan API Key**（在 Plan Details 里拿）——先扣订阅额度和 Credits；
- **按量计费的普通 Key**——直接按挂牌价扣账户余额。

官方 FAQ 里「为什么订阅了还在扣余额」的答案就是这个：工具里拿的是按量 Key。反过来说，M Plan Key 额度用完后不会去扣余额，而是停下来，除非你开了用 Credits 兜底。

## 配好却不工作的五种情况

1. **shell 变量盖过 settings.json。** `~/.bashrc` 或 `~/.zshrc` 里 export 过 `ANTHROPIC_BASE_URL`、`ANTHROPIC_AUTH_TOKEN` 就会覆盖文件。文档要求先 `unset` 两个变量，并把那几行删掉。
2. **模型名不带后缀。** 文档把 `MiniMax-M4[1m]` 和 512K 压缩设置配套给；只写 `MiniMax-M4` 可能吃不到长上下文。
3. **会话中途想切推理强度。** `CLAUDE_CODE_EFFORT_LEVEL` 设着的时候 `/effort` 不生效，得先去掉这个变量。官方还提醒部分 Claude Code 版本会把 `xhigh` 发成 `high`，要更深就用 `max`。
4. **关不掉思考。** M4 的思考一直开着，`MAX_THINKING_TOKENS=0`、`alwaysThinkingEnabled: false` 都会被忽略。
5. **把订阅当生产容量。** M Plan 定位是个人交互使用，生产环境官方建议走按量计费。RPM/TPM 超限一般「一分钟左右恢复」，高峰期限额还可能收紧。

查额度有三种方式：控制台的 Plan Usage 页、MiniMax CLI 的 `mmx quota`，或者文档里写的接口：

```bash
curl -H 'Authorization: Bearer <M_PLAN_KEY>' \
  'https://api.minimax.io/backend/account/token_plan/remains_percent'
```

返回 5 小时和周窗口的已用百分比以及重置时间。

另外 MiniMax Code 里有个单独的错峰优惠：PST 时间每天 7:00–17:00，MiniMax 语言模型只用**一半订阅额度**。只限 MiniMax Code、只对订阅额度（不含 Credits）有效，结束日期没公布。

## 什么时候按量计费更划算

2026 年 12 月 31 日的挂牌价，每百万 token：

| 模型 | 输入 | 缓存读取 | 输出 | 1M 输入 + 200k 输出 |
|---|---|---|---|---|
| MiniMax-M4 | $0.80 | $0.05 | $3.10 | $1.42 |
| MiniMax-M4-Highspeed | $1.60 | $0.10 | $6.20 | $2.84 |
| MiniMax-M4（US 托管） | $1.20 | $0.075 | $4.65 | $2.13 |
| MiniMax-M3.1-Flash | $0.15 | $0.015 | $0.60 | $0.27 |
| MiniMax-M3（≤512K，历史档五折） | $0.30 | $0.06 | $1.20 | $0.54 |
| DeepSeek V4.1 Flash（高峰 / 低谷） | $0.30 / $0.15 | $0.006 / $0.003 | $1.20 / $0.60 | $0.54 / $0.27 |

第三方模型 **DeepSeek V4.1 Flash** 跟着 DeepSeek 官方的错峰表走：高峰是 UTC 01:00–04:00 和 06:00–10:00，周一到周五，中国法定节假日除外；其余时间全按半价。这跟上面 MiniMax Code 的那个 50% 不是一回事——一个折扣额度，一个折扣 token 单价。

走 `api-us.minimax.io` 的美国托管贵 50%，好处是请求在美国解密并默认零数据保留。官方模型页把 M4 叫「open-weight flagship」，但 12 月 31 日查 Hugging Face 的 MiniMaxAI 组织，权重只到 M3.1-Flash、H3、H3-Image、Music3，还没有 M4 的仓库。

## 顺便对比 Poixe

Poixe AI 的 `/v1/models` 在 12 月 31 日是 188 个 ID，里面没有 MiniMax，所以今天用 Poixe 的 Key 还点不到 M4。但同一个 DeepSeek V4.1 Flash 有：`deepseek-v4-flash` 在 Poixe 挂牌 $0.2985 / $1.194，按 0.8 折促销价算就是 **$0.2388 输入 / $0.9552 输出**，全天一口价——比 MiniMax 的高峰价便宜，比低谷价贵约 59%。Poixe 还有约 106 个免费模型可以先试，$5 起充；订订阅前不妨先看眼实时价格页。

## 参考来源

- MiniMax API 定价概览（2026-12-31 查询）：https://platform.minimax.io/docs/pricing/overview
- MiniMax M Plan 介绍、档位与模型：https://platform.minimax.io/docs/m-plan/intro
- M Plan FAQ（Key 不通用、Credits、重置）：https://platform.minimax.io/docs/m-plan/faq
- M Plan 用量规则与查询接口：https://platform.minimax.io/docs/m-plan/usage-rules
- M Plan 错峰优惠：https://platform.minimax.io/docs/m-plan/off-peak-offer
- Claude Code 接入：https://platform.minimax.io/docs/m-plan/claude-code
- Anthropic SDK / Anthropic 兼容端点：https://platform.minimax.io/docs/api-reference/text-anthropic-api
- 模型总览与更新日志：https://platform.minimax.io/docs/guides/models-intro · /release-notes/models
- M Plan 价格页：https://www.minimax.io/m-plan
- Poixe AI 模型列表（188 个 ID）与价格：https://api.poixe.com/v1/models · https://poixe.com/pricing
