---
title: "EleutherAI 打算把 Claude 换成 Gemini：Anthropic 研究限制后的第一批离开者"
pubDatetime: 2026-12-29T00:30:00Z
modDatetime: 2026-12-29T00:30:00Z
description: "The Information 报道，EleutherAI 1 月将试用 Gemini 订阅，并预计替换掉两个月前才给全员买的 Claude。Claude Opus 5.6 到底拦了什么、还有谁在走，以及这些变化对走 API 的开发者意味着什么。"
tags: [anthropic, claude, google, gemini, ai-safety, news]
draft: false
ogImage: "../../../assets/images/blog/eleutherai-claude-to-gemini-cover.jpg"
---

![TNW 报道配图：Claude 聊天窗口显示 safeguards 拦截提示与模型切换](../../../assets/images/blog/eleutherai-claude-to-gemini-cover.jpg)

*TNW 报道配图（图片署名：Brett Wharton on Unsplash）。*

12 月 28 日，The Information 的 Rocket Drew 报道：AI 安全研究组织 **EleutherAI 预计用 Google Gemini 替换 Claude**，下个月（2027 年 1 月）会先试用一份 Gemini 订阅。这个组织自己训练模型、维护开源训练软件，而 **Claude 是整个组织两个月前才买的**。

执行主任 Stella Biderman 把 Anthropic 新增的研究限制称为「**最后一根稻草**」。她此前就怀疑 Claude 对团队工作的帮助程度，并担心模型给出没人察觉的细微错误：「如果里面有未知的细微错误，或者设计得不够好，那可能在团队不知情的情况下，让这项工作的科学价值不成立。」

切换还没发生——1 月只是试用，不是割接——但这是该政策落地以来第一个被报道的「组织级」决定。

## Claude Opus 5.6 到底不再做什么

Anthropic 12 月 18 日宣布，12 月 21 日 Claude Opus 5.6 发布时执行。按 TNW 对政策的解读，拦截范围是**预训练**研究（构建大模型的第一阶段），覆盖训练数据、模型设计、规模扩展，不分模型大小。

| 项目 | 具体行为 |
|---|---|
| 拦截内容 | 大模型预训练研究：数据、分词器、架构、优化器、规模扩展 |
| 谁会被拦 | 默认所有用户，不只是研究者 |
| 用户看到什么 | 一条提示；在 Anthropic 自家应用里由旧版 Claude 接手 |
| 走 API 的 | 要自己 opt-in 才会自动回退 |
| 第二项改动 | 训练公开模型时让它们在这类研究上进步更慢 —— 不发提示、不由 prompt 触发 |
| Anthropic 自家模型 | 不受限制 |

Anthropic 联合创始人 Sam McCandlish 在 12 月 18 日的文章里承认：「这意味着一些正当研究会被拦，有时也会误伤无关工作……我们在提高拦截的准确度。」Anthropic 表示训练改动限制的是 Claude「知道什么」，不是「怎么做事」，并在 Fable 5.2 的内部测试里看到改动版至少和不改动一样诚实。批评者则把「自家模型豁免」理解为压制竞争对手。

## 不等试用期的人

EleutherAI 是最响的一个，但不是唯一：

- 卡内基梅隆大学副教授 **Chenyan Xiong** 在宣布当天取消了课题组的 Claude 订阅（TNW），并在 X 上写道：「学界反正不该把自己的 traces 交给 ANT。」
- 首尔国立大学教授 **Martin Steinegger** 对 The Indian Express 说，Claude 已经让他们团队的日常研究变得不可靠。团队 9 月就申请了 Anthropic 放宽生物学限制的项目，至今仍在等：「Anthropic 可以自由用我们的工具研究病毒蛋白，我们却常常不能用他们的工具做同样的事。」他的团队正在转向自己能跑的开源权重模型。

TNW 也提醒：这些个案无法推出有多少研究者正在离开，目前没有公开统计。Anthropic 说过宁可先管得过严、以后再放宽，但没有给出放宽日期。

## 换 Gemini 不等于换掉审查

Google 也有自己的限制。12 月 27 日（周日），Google 开始阻止最新 Gemini 模型帮助破解广泛使用的加密——就是 Gemini 4 Carbon 和 Neon 的密码分析防护，我们之前单独写过。TNW 说它没有找到 Google 像 Anthropic 那样限制预训练研究的迹象。真正让一个训练大模型的团队有替代方案的是这一点，而不是过滤规则多与少。

## 对走 API 的开发者意味着什么

抛开立场，有两件事是实际的：

**1. 模型字符串现在是一项采购决策。** 两个系列都在 Poixe AI 的模型列表里（2026-12-29 读取），换供应商就是改配置，不是迁移项目：

| Poixe AI 上的模型 | 官方刊例价（输入 / 输出，每百万） | Poixe 8.0 折 |
|---|---|---|
| `claude-opus-5-6` | $4 / $20 | $3.20 / $16 |
| `gemini-4-carbon` | $4 / $20 | $3.20 / $16 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12 |
| `gemini-4-hydrogen` | $1.50 / $7.50 | $1.20 / $6 |

Gemini 4 Carbon 和 Claude Opus 5.6 刊例价相同，Neon 只有一半。但温度参数、工具调用、`max_tokens` 行为都不一样，切换的工程成本不是零——Gemini 4 空回复就是你必须测的坑之一。

**2. 搞清楚拦截在哪一层出现。** 如果你的应用用 Claude 做 LLM 训练研究，拒绝会以可见提示 + 另一个模型的答案返回。想依赖自动回退，记得 API 调用方需要自行 opt-in；想自己控制，直接换模型 ID 就是最干净的 opt-in。

下个月 EleutherAI 的试用只是一个数据点。这件事之所以比「某位研究者退订」更值得记，是因为一个安全实验室在说：这个限制让它的工作更难被验证，而它现在有一条财务上可比、只差一行配置的替代路线。

## 参考来源

- The Information，《Anthropic Alienates Safety Researchers with Latest Blocks》（2026-12-28，Rocket Drew）：https://www.theinformation.com/newsletters/ai-agenda/anthropic-alienates-safety-researchers-latest-blocks
- The Next Web，《EleutherAI expects to swap Claude for Gemini, The Information reports》（2026-12-28）：https://thenextweb.com/news/eleutherai-claude-gemini-anthropic-research-limits
- Anthropic，《Expanding our safeguards on AI research》（2026-12-18）：https://www.anthropic.com/news/expanding-safeguards-ai-research
- Poixe AI 模型列表（2026-12-29）：https://api.poixe.com/v1/models ；价格页：https://poixe.com/pricing
