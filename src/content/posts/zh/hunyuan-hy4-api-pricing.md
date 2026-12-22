---
title: "腾讯混元 Hy4 API 价格：每百万 $0.834/$2.501，12 月 31 日前半价，Hy4 flash 只要 $0.07/$0.281（2026 年 12 月）"
pubDatetime: 2026-12-22T09:15:00Z
modDatetime: 2026-12-22T09:15:00Z
description: "腾讯云混元 Hy4 官方定价每百万输入 $0.834、输出 $2.501，2026 年 12 月 31 日北京时间 23:59:59 前按 5 折结算，元旦后恢复两倍价；Hy4 flash 为 $0.07/$0.281、1M 上下文。Hy4.1 flash 12 月 21 日开放白名单公测，没有 API 价格也没有模型卡。"
tags: [hunyuan, tencent, hy4, api-pricing, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/hunyuan-hy4-api-pricing-cover.png"
---

![Hugging Face 上的 tencent/Hy4-Flash 模型卡，2026 年 12 月 22 日截](../../../assets/images/blog/hunyuan-hy4-api-pricing-cover.png)

*Hugging Face 上的 tencent/Hy4-Flash 模型卡（2026 年 12 月 22 日截图）：220B 参数、Tencent Hy License、1M 上下文。*

腾讯混元在 2026 年底有三件事值得算进 API 预算：旗舰 **Hy4** 的半价活动到年底截止；更便宜的 **Hy4 flash** 已在腾讯云 TokenHub 上架并有公开价；12 月 21 日刚开公测的 **Hy4.1 flash** 还没有任何 API 价格。

要给 2027 年 1 月做预算，只需要记住一个数：**每百万 Token $0.834 / $2.501** —— 这是 Hy4 在 2027 年 1 月 1 日北京时间 0 点恢复后的官方价。

## Hy4 和 Hy4 flash 多少钱

以下价格取腾讯云「Model pricing」页面（页面更新于 2026 年 12 月 16 日，12 月 22 日读取），单位为美元 / 百万 Token：

| 模型 | API ID | 输入 | 输出 | 缓存命中 |
|---|---|---|---|---|
| Hy4 | `hy4` | $0.834 | $2.501 | $0.042 |
| Hy4 preview（即将下线） | `hy4-preview` | $0.834 | $2.501 | $0.042 |
| Hy4 flash | `hy4-flash` | $0.070 | $0.281 | $0.003 |
| Hy3 | `hy3` | $0.132 | $0.528 | $0.033 |

表格上方有两条说明。第一条是优惠公告：**即日起至 2026 年 12 月 31 日 23:59:59（北京时间，UTC 15:59:59），Hy4 模型推理费按列表价 50% 结算**。也就是说今天的实际单价是输入 $0.417、输出 $1.2505、缓存 $0.021。第二条是 DeepSeek 的峰谷计费规则，只作用于同一页里的 DeepSeek 模型，Hy4 全天同价。

Hy4 flash 自己的首发 5 折已经在 2026 年 11 月 30 日结束，$0.070 / $0.281 就是它的常驻价。

## 12 月 31 日这条线值多少钱

按每次请求 100K 输入 + 20K 输出算：

| 模型 | 今天（12 月 22 日） | 2027 年 1 月 1 日起 |
|---|---|---|
| Hy4 | $0.067 | $0.133 |
| Hy4 flash | $0.013 | $0.013 |
| Hy4，1M 输入 + 1M 输出 | $1.667 | $3.335 |
| Hy4 flash，1M 输入 + 1M 输出 | $0.351 | $0.351 |

按常见的 3:1 输入输出比折算，Hy4 这个月每百万 Token 约 $0.625，下个月 $1.251；Hy4 flash 两种情况都是 $0.123。准备跨年继续跑的负载，请按列表价那一列做预算，而不是 12 月这一列。

## Hy4 和 Hy4 flash 的规格差

![Hugging Face 上的 tencent/Hy4 模型卡：774B 参数、1M 上下文、Tencent Hy License](../../../assets/images/blog/hunyuan-hy4-api-pricing-2.png)

*Hugging Face 上的 tencent/Hy4 模型卡（2026 年 12 月 22 日截图）。*

两款都是 MoE 多模态模型，1M 上下文，权重已在 Hugging Face 开源，许可证是腾讯自定义的 **Tencent Hy License**（不是 Apache 或 MIT）：

| 规格 | Hy4 | Hy4 flash |
|---|---|---|
| 总参数 | 770B（主干） | 220B（含 64B Engram） |
| 每 Token 激活 | 文本 49B + 视觉 1.23B | 文本 11.3B + 视觉 0.43B |
| 上下文 | 1M | 1M |
| 许可证 | Tencent Hy License | Tencent Hy License |
| 权重 | Hugging Face | Hugging Face |

Hy4 flash 的模型卡还声称其 KV Cache 只有 Hy3 的 1/24、Hy4 的 1/6。有一处小出入值得留意：腾讯 11 月 16 日的发布稿写 Hy4 flash 总参数 **224B**（含 64B Engram），Hugging Face 模型卡写的是 **220B**（主干 155.5B + Engram 63.5B）。不影响价格，两个都是厂商口径。

腾讯发布稿里的成本说法是：WorkBuddy 典型任务在 Hy4 flash 上的单任务成本是 Hy4 Preview 的 1/13、Hy4 的 1/20、DeepSeek-V4.1-Flash-1017（Max 档峰时价）的 1/8。这是内部 WorkIndex 评测，不是第三方测试。

## Hy4.1 flash：白名单公测，没有价

12 月 21 日，腾讯混元官方微信公众号宣布 **Hy4.1 flash** 完成研发、即日起开放公测体验申请：

- **申请方式：** 扫码填问卷并提供 WorkBuddy ID，名额按申请时间顺序发放；据 IT之家与官方公告，截止时间为 12 月 22 日中午 12 点（北京时间，04:00 UTC）。
- **在哪里用：** 下载 WorkBuddy 登录后选择模型 `Hy4 flash dev`，只有申请通过的用户可见。
- **官方说法：** 日常办公任务相比 Hy4 flash 显著提升，并以 1/12 的成本略好于 Hy4。
- **没有公布：** 参数量、上下文长度、评测数据、模型权重，以及**任何 API 价格**。它不在腾讯云价格表里，也没有公开模型 ID 可调。

所以 12 月 22 日问「Hy4.1 flash 多少钱」，准确答案是：没人知道，API 也还没开。「1/12 成本」是厂商口径，没有公开价目表支撑。

## Poixe 上有 Hy4 吗？

截至 2026 年 12 月 22 日没有。Poixe 的 `/v1/models` 共 **188 个 ID**，`hy4`、`hy4-flash` 以及任何混元模型都不在其中（腾讯的图片模型在腾讯云叫 `hy-image-3.5`，也不在 Poixe 列表里）。

Poixe 上最接近的便宜选项，按标准 ×0.8 折扣折算：

| Poixe 模型 ID | 列表价 输入/输出（每百万） | Poixe 折后 输入/输出 | 100K 入 + 20K 出 |
|---|---|---|---|
| `doubao-seed-1-6-flash-250615` | $0.020 / $0.200 | $0.016 / $0.160 | $0.005 |
| `deepseek-v4-flash` | $0.299 / $1.194 | $0.239 / $0.955 | $0.043 |
| `qwen3-coder-480b-a35b-instruct` | $0.820 / $3.280 | $0.656 / $2.624 | $0.118 |
| `kimi-k2.7-code` | $0.960 / $3.970 | $0.768 / $3.176 | $0.140 |

Poixe 的 OpenAI 兼容入口是 `https://api.poixe.com/v1`，Anthropic 兼容入口是 `https://api.poixe.com`（不带 `/v1`），$5 起充。如果腾讯之后公开发售 Hy4.1 flash，参考现有做法，Poixe 上架后同样按官方价 8.0 折计费。

## 迁移前的几个坑

- **折扣不是降价。** Hy4 的 5 折 12 月 31 日就结束，1M 入 + 1M 出 的场景这个月 $1,667、1 月 $3,335。预算按两套算。
- **分区域表格不一样。** Hy4 和 Hy4 flash 只出现在 Singapore 与 Guangzhou 两张表里，同一页的 Silicon Valley 表只有 DeepSeek 和 GLM。确认你的 TokenHub 端点落在哪个区域。
- **模型 ID 是小写连字符。** API ID 是 `hy4-flash`，不是 Hugging Face 仓库名 `tencent/Hy4-Flash`，直接填仓库名会报错。
- **许可证是自定义的。** Tencent Hy License 不是 OSI 认可的宽松许可证，把权重打进产品前先读 `LICENSE`。
- **「开源权重」不等于开放训练。** 模型卡只公布架构和自评榜单，还专门写了一条免责声明：基座在 mid-training 见过大量合成指令数据，可能影响 few-shot 评测成绩。

## 常见问题

**混元 Hy4 每百万 Token 多少钱？** 列表价输入 $0.834、输出 $2.501，缓存命中 $0.042；2026 年 12 月 31 日北京时间 23:59:59 前按 5 折结算，即 $0.417 / $1.2505。

**Hy4 flash 是更便宜还是只是更小？** 更便宜：$0.070 / $0.281，100K 入 + 20K 出 的单次成本约为 Hy4 的 9%；但激活参数 12B 对 49B，能力差距要有预期。

**Hy4.1 flash 的 API 价格是多少？** 未公布。12 月 22 日它还是 WorkBuddy 里的白名单公测，没有公开 API。

**Poixe 上能调 Hy4 吗？** 2026 年 12 月 22 日不能——`/v1/models` 188 个模型里没有混元条目。

## 参考来源

- [腾讯云 Model pricing（TokenHub）](https://www.tencentcloud.com/document/product/1300/78937)：Hy4 / Hy4 flash / Hy3 价格、Hy4 5 折公告，页面更新于 2026 年 12 月 16 日
- [Hugging Face：tencent/Hy4](https://huggingface.co/tencent/Hy4) 与 [tencent/Hy4-Flash](https://huggingface.co/tencent/Hy4-flash)：模型卡，2026 年 12 月 22 日读取
- [Tencent：Tencent Launches Hy4 flash（2026 年 11 月 16 日）](https://www.tencent.com/tencent-launches-hy4-flash-to-power-high-speed-cost-efficient-ai-deployment-for-everyday-workflows)
- [IT之家：腾讯混元 Hy4.1 flash 开放公测（2026 年 12 月 21 日）](https://www.ithome.com/1/045/233.htm)
- [腾讯混元官方公众号：Hy4.1 flash 开放公测（2026 年 12 月 21 日）](https://mp.weixin.qq.com/s/URURdBeEfEbU5AUZYgT4sw)
- [Poixe AI 模型列表](https://api.poixe.com/v1/models)（188 个 ID）与 [价格页](https://poixe.com/pricing)，2026 年 12 月 22 日查询
- 站内相关：[Poixe 三种 Base URL 怎么填](/blog/posts/zh/poixe-base-url-guide/)、[2026 写代码最便宜的 LLM API](/blog/posts/zh/cheapest-llm-api-for-coding/)
