---
title: "腾讯开源 Hy4.1 flash：220B MoE、1M 上下文、价格不变 $0.07/$0.281，API 名还是 hy4-flash（2026 年 12 月）"
pubDatetime: 2026-12-24T16:12:00Z
modDatetime: 2026-12-24T16:12:00Z
description: "腾讯混元 12 月 23–24 日正式发布并开源 Hy4.1 flash：220B 总参数（12B 激活）、1M 上下文、支持图片输入，价格与 Hy4 flash 持平——腾讯云 TokenHub $0.07/$0.281/$0.003，OpenRouter $0.035/$0.1405。TokenHub 的 API 参数仍是 hy4-flash。"
tags: [hunyuan, tencent, hy4, api-pricing, open-weights]
draft: false
ogImage: "../../../assets/images/blog/hunyuan-hy4-1-flash-cover.png"
---

![Hugging Face 上 tencent/Hy4.1-flash 模型卡，2026 年 12 月 24 日](../../../assets/images/blog/hunyuan-hy4-1-flash-cover.png)

*Hugging Face 上的 tencent/Hy4.1-flash 模型卡（2026-12-24 截图）：220B 参数、tencent-hy-license、1M 上下文。*

三天前 Hy4.1 flash 还只是 WorkBuddy 里要申请白名单的内测模型，没有任何公开价格。现在腾讯把它[正式放出来了](https://github.com/Tencent-Hunyuan/Hy4.1-flash)：Hugging Face、ModelScope、AtomGit 全都有开源权重，规格表齐了，而做预算最关心的一点——**价格和 Hy4 flash 一模一样**。

下面说清楚它改了什么、多少钱、以及在哪儿能调，还有一个抄模型 ID 时一定会踩的坑。

## 这次发了什么

权重在 2026 年 12 月 23–24 日上线：Hugging Face 仓库 `tencent/Hy4.1-flash` 有 132 个 safetensors 文件、合计 **440.5 GB**（BF16）；量化版 `tencent/Hy4.1-flash-INT4` 是 **215.4 GB**。两个仓库都公开、不需要申请，许可证是腾讯自定义的 **Tencent Hy License**，不是 Apache 也不是 MIT。

| 规格 | Hy4.1 flash |
|---|---|
| 总参数 | 220B（155.5B 主干 + 63.5B Engram + 0.43B 视觉编码器 + 0.85B DFly2.1 草稿模型） |
| 每 token 激活 | 11.3B 文本 + 0.43B 视觉（合计约 12B） |
| 上下文 | 1,048,576 tokens（1M） |
| 模态 | 文本 + 图片输入，文本输出 |
| 主干 | 42 层，其中 41 层 MoE；IndexPool 稀疏注意力与滑动窗口注意力按 1:3 交替 |
| MoE 路由 | LatentMoE，每 token 激活 512 个路由专家中的 16 个 + 1 个共享专家 |
| 其他 | N-gram「Engram」嵌入、DFly2.1 投机解码草稿模型 |
| 许可 | Tencent Hy License |
| 权重 | Hugging Face、ModelScope、AtomGit（BF16 + INT4） |

和 Hy4 flash 比，腾讯点名的三处架构改动是混合注意力、在更低维潜空间里做路由的 LatentMoE、以及用多头哈希查表取 n-gram 的 Engram 嵌入。视觉编码器改自 SigLIP2-So400m-Patch16-Res512。

![GitHub 上 Tencent-Hunyuan/Hy4.1-flash 仓库，2026 年 12 月 24 日](../../../assets/images/blog/hunyuan-hy4-1-flash-2.png)

*GitHub 上的 Tencent-Hunyuan/Hy4.1-flash 仓库（2026-12-24 截图，43 star、2 个 commit），README 目录可见。*

## 价格：和 Hy4 flash 持平

腾讯云 TokenHub 的价格页在 2026 年 12 月 24 日更新后，新加坡区表格里这一行是：

| 每百万 Token（腾讯云 TokenHub） | 输入 | 输出 | 缓存输入 |
|---|---|---|---|
| Hy4.1 flash（`hy4-flash`） | $0.07 | $0.281 | $0.003 |
| Hy4（`hy4`，12 月 31 日前 5 折） | $0.834 | $2.501 | $0.042 |
| Hy3（`hy3`） | $0.132 | $0.528 | $0.033 |

折成人民币，IT之家给的发布价是每百万输入 0.5 元、输出 2 元、命中缓存 0.02 元，和美元价对得上。

这张表里有两点值得停一下：

- **旧的 Hy4 flash 行不见了。** 12 月 24 日的页面把「Hy4.1 flash」挂在 API 参数 `hy4-flash` 上。你代码里如果在调 `hy4-flash`，现在拿到的就是 Hy4.1 flash，价格不变、不用改代码，但也没法再用这个 ID 固定到旧权重。
- **OpenRouter 上正好是一半。** 2026 年 12 月 24 日，OpenRouter 的 `tencent/hy4.1-flash` 标价是 **$0.035 输入 / $0.1405 输出 / $0.0015 缓存**，上下文 1,048,576；而 OpenRouter 自己的文档说对供应商价格「不加价」。这恰好是 TokenHub 国际版列表价的 50%。不管是区域价还是发布期折扣，两个公开页面的数字差了 2 倍，按便宜的价做预算前先看一次账单。

按两种请求量算：

| 请求 | TokenHub 列表价 | OpenRouter（12-24） |
|---|---|---|
| 10 万输入 + 2 万输出 | $0.0126 | $0.0063 |
| 100 万输入 + 100 万输出 | $0.351 | $0.1755 |

横着比一下：同样 100 万输入 + 100 万输出，DeepSeek V4.1 Flash 错峰是 $0.15 + $0.60 = $0.75，比 Hy4.1 flash 在 TokenHub 的 $0.351 还贵一倍多。便宜档确实越来越便宜。

## 腾讯自己说它强在哪

以下都是厂商口径，来自模型卡和发布稿：

- **速度与 token 效率：** 在自愿反馈的案例里，比 Hy4 flash 快 25%，总 Token 消耗减少 30% 以上。
- **电脑操作：** OSWorld 2.1 任务成功率 74.9%，比 Hy4 flash 高 6.8 个百分点；在 WorkBuddy 里已经能自动操作（限免到 2027 年 1 月 31 日）。
- **办公：** 改 PPT、处理 Word 文档和表格明显变强。
- **前端：** 一句话出前端的可用度大幅超过 Hy4 flash，在 SVG、2D 动画、Code2Img 和视觉设计上超过 Hy4。
- **腾讯自己承认的短板：** 跨应用协作和精细化专业任务还有提升空间。

同批还更新了旗舰 Hy4 的权重，减少了过度思考、提升了 token 效率；Hy4 价格不变，5 折优惠仍然在 2026 年 12 月 31 日 23:59:59（北京时间）结束。

## 在哪能调

IT之家称 Hy4.1 flash 已接入 WorkBuddy（限免至 2027 年 1 月 31 日）、元宝、ima、企业微信智能助理大圆、QQ、Marvis、腾讯新闻，API 同步上线腾讯云 TokenHub、OpenRouter、OpenCode、Hermes Agent。官方入口：[混元官网更新日志](https://hunyuan.tencent.com/model/hy-model/update-log)、[GitHub](https://github.com/Tencent-Hunyuan/Hy4.1-flash)、[Hugging Face](https://huggingface.co/tencent/Hy4.1-flash)。

**Poixe AI 目前还没有。** 2026 年 12 月 24 日查 `/v1/models` 共 188 个 ID，没有任何混元模型，和 12 月 22 日那次核对的结果一样。Poixe 的 OpenAI 兼容地址是 `https://api.poixe.com/v1`，Anthropic 兼容地址是 `https://api.poixe.com`（不带 `/v1`），$5 起充，已上架的模型按官方价 8 折计费。

## 切换前要留意的坑

- **API ID 是 `hy4-flash`，不是 `hy4.1-flash`。** 腾讯云参数列写 `hy4-flash`，OpenRouter 是 `tencent/hy4.1-flash`，Hugging Face 仓库是 `tencent/Hy4.1-flash`——一个模型三个名字。
- **自托管是「两张卡起步」的活。** BF16 权重就有 440.5 GB（还没算 KV cache），INT4 版 215.4 GB。
- **自定义许可。** Tencent Hy License 不是 OSI 认可的开源许可，把权重塞进产品前先读一遍 `LICENSE`。
- **评测是厂商自报，效率数字来自自愿反馈案例**，不是对照实验。「快 25%、省 30% token」当成方向看，别当承诺。
- **便宜的那个价可能不稳定。** 两个官方渠道今天就差 2 倍，预算按高的那个算。

## 常见问题

**Hy4.1 flash 每百万 Token 多少钱？** 腾讯云 TokenHub：输入 $0.07、输出 $0.281、缓存输入 $0.003（0.5 元 / 2 元 / 0.02 元）。OpenRouter 2026-12-24 标价：$0.035 / $0.1405 / $0.0015。

**Hy4.1 flash 是开源权重吗？** 是。BF16 和 INT4 两版权重都在 Hugging Face、ModelScope、AtomGit，许可为 Tencent Hy License。

**我要传哪个模型名？** 腾讯云 TokenHub 用 `hy4-flash`，OpenRouter 用 `tencent/hy4.1-flash`。

**Poixe AI 能用吗？** 截至 2026 年 12 月 24 日还不能——Poixe `/v1/models` 共 188 个模型，没有混元。

## 参考来源

- [Hugging Face — tencent/Hy4.1-flash](https://huggingface.co/tencent/Hy4.1-flash)（模型卡：220B 参数、1M 上下文、OSWorld 2.1 74.9%、Tencent Hy License）与 [tencent/Hy4.1-flash-INT4](https://huggingface.co/tencent/Hy4.1-flash-INT4)，2026-12-24 读取
- [GitHub — Tencent-Hunyuan/Hy4.1-flash](https://github.com/Tencent-Hunyuan/Hy4.1-flash)（README，43 star，仓库创建于 2026-12-22）
- [腾讯云 — LLM Service TokenHub：Model pricing](https://www.tencentcloud.com/document/product/1300/78937)（页面 2026-12-24 更新；Hy4.1 flash 一行，API 参数 `hy4-flash`）
- [OpenRouter — tencent/hy4.1-flash](https://openrouter.ai/tencent/hy4.1-flash) 与 [OpenRouter models API](https://openrouter.ai/api/v1/models)，2026-12-24 读取
- [IT之家 — 腾讯混元发布 Hy4.1 flash 模型（2026-12-24）](https://www.ithome.com/1/046/799.htm)（0.5/2/0.02 元定价、产品接入情况）
- [混元官网更新日志](https://hunyuan.tencent.com/model/hy-model/update-log)
- Poixe AI [`/v1/models`](https://api.poixe.com/v1/models)（188 个 ID）与[价格页](https://poixe.com/pricing)，2026-12-24
- 站内相关：[Hunyuan Hy4 API 价格](/blog/posts/zh/hunyuan-hy4-api-pricing/)、[DeepSeek V4 Pro API 价格](/blog/posts/zh/deepseek-v4-pro-api-pricing/)
