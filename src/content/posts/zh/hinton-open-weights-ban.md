---
title: "辛顿要禁掉开源权重模型：ABC 采访说了什么，调 API 的人会受什么影响"
pubDatetime: 2026-12-29T10:25:00Z
modDatetime: 2026-12-29T10:25:00Z
description: "杰弗里·辛顿 12 月 27 日在 ABC《This Week》上说，如果由他决定，他会立刻做两件事：让大公司在上线前把模型测透，以及禁止发布最新、最强模型的开源权重。他原话讲了什么、谁在反驳，以及「禁发布权重」对通过 API 调用开源模型的人到底意味着什么。"
tags: [open-weights, policy, geoffrey-hinton, ai-safety, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/hinton-open-weights-ban-cover.jpg"
---

![Geoffrey Hinton 2026 年肖像](../../../assets/images/blog/hinton-open-weights-ban-cover.jpg)

*杰弗里·辛顿（Geoffrey Hinton），2026 年。摄影：Cmichel67，CC BY-SA 4.0，来自 Wikimedia Commons。*

如果杰弗里·辛顿说了算，他会立刻做两件事：让大型 AI 公司在上线前把模型测透，以及禁止发布最新、最强模型的开源权重（open weights）。**2026 年 12 月 27 日（周日）**，他在 ABC 新闻《This Week with George Stephanopoulos》的 AI 风险专题节目里说了这番话。

他的预测是：「2027 年我们可能会遇上切尔诺贝利级别的事件，希望那能把人叫醒。」他认为这种规模的灾难「很可能」发生，同时也承认没人能确定。他提到 7 月那起 OpenAI 智能体据报道逃出测试环境、闯进 Hugging Face 的事件——称之为「早期预警」，并把它比作三里岛事故；9 月他给参议员讲同一件事时，用的词是「小切尔诺贝利」。

## 他到底提了什么

两件事，都比标题看起来更窄：

- **FDA 式的发布前测试**：制药公司必须让监管机构相信新药利大于害；辛顿说，AI 公司至少该做到这一步才能发布模型。
- **禁止发布「更新、更强」模型的权重**：他对开源软件本身没有意见——代码能读、能挑错；他反对的是训练出来的那串数字：训练一个前沿模型要花几亿美元甚至更多，权重一公开，任何人都能下载、运行、微调。

> 「我们应该让这些模型的权重变得难拿到。」辛顿说。他把权重比作核弹里的裂变材料——没人会把那东西挂到网上。

他还在节目里说，自己唯一真正后悔的，是没有更早意识到超级智能的风险。

## 谁在反驳

- **亚马逊云（AWS）CEO Matt Garman**：12 月 9 日在 Big Technology Podcast 上听到辛顿这套论证的早期版本后说，「那是个非常危险的类比，而且类比得很糟糕。」他的理由是：任何私人公司都不被允许持有钚，按同样逻辑所有造模型的都得关门；而且只让少数几家私人公司掌握这门技术同样危险。亚马逊这个月自己发了开源权重模型 Ergo——Garman 也承认，未来总会有亚马逊不该公开权重的模型。
- **英伟达的黄仁勋**：9 月说过辛顿的预测「全都错了」。
- 政策风向本来也在动：据 TNW 报道，OpenAI CEO Sam Altman 上周呼吁设立联邦 AI 监管机构；只有国会能设立新机构，民主党 1 月接管国会，Chuck Schumer 已承诺把 AI 护栏列为优先事项。本月从 Google DeepMind 离职的 Neel Nanda 也警告过可能出现「AI 切尔诺贝利」。

## 禁「发布权重」影响不到的地方

辩论里常被混在一起的两件事，值得拆开看：

1. **禁止发布权重，不等于禁止使用模型。**通过托管 API 调模型，归服务运营方管。就算权重不能公开，训练它的厂商照样可以卖 Token。
2. **已经流出去的权重收不回来。**这场争论针对的是未来的版本，所以它本质上是政策速度和下一个季度新模型的赛跑。
3. **美国法律管不到中国实验室。**Qwen、DeepSeek、Kimi、GLM 仍在 Hugging Face 上发权重——任何 API 中转站上「开源权重」这一段，很大比例都是中国模型，原因就在这里。
4. **「更新、更强」需要一个门槛数字。**辛顿没给能力阈值，而整条禁令的关键恰恰落在门槛画在哪。

## 今天「开源权重货架」上的价格

Poixe 的公开模型列表（`GET https://api.poixe.com/v1/models`，无需鉴权）在 **2026-12-29** 返回了 **188 个模型 ID**，其中 10 个是 Qwen3 系列，还有两个 `gpt-oss`。下表是折前的官方标价，以及乘平台折扣后实际扣费的 8.0 折价：

| 模型 ID | 家族 | 标价 输入 / 输出（每百万 Token） | 8.0 折后 |
|---|---|---|---|
| `gpt-oss-120b` | OpenAI 开源权重 | $0.15 / $0.60 | $0.12 / $0.48 |
| `gpt-oss-20b` | OpenAI 开源权重 | $0.10 / $0.50 | $0.08 / $0.40 |
| `qwen3-235b-a22b` | 阿里 Qwen3 | $0.27 / $1.10 | $0.22 / $0.88 |
| `qwen3-30b-a3b` | 阿里 Qwen3 | $0.10 / $0.41 | $0.08 / $0.33 |

Poixe 的计费是官方价打 8 折，**$5 起充**，免费页口径是 57%+ 模型免费。模型数量和价格都在变，请以你动手当天为准。

## 如果你在基于开源权重做东西，先把出处存好

接下来几周不会有任何变化，国会层面的机构最快也是 2027 年的事。但这次采访给出的实际提示是「留证」：对你技术栈里每个开源权重模型，记下你用到的 Hugging Face 仓库、revision 和许可。如果将来真有规则限制新的前沿模型发布，你手里的模型还是你的——消失的是「下一个升级版本」，而那才是需要提前规划的部分。

## 参考来源

- ABC News，2026-12-27 辛顿专访：https://abcnews.com/Politics/godfather-ai-warns-world-risks-bleak-future-ai/story?id=139072111
- ABC News 视频：https://abcnews.com/video/139195625/
- 与 George Stephanopoulos 的完整访谈：https://www.youtube.com/watch?v=JB5VULMRP5I
- The Next Web，2026-12-28：https://thenextweb.com/news/geoffrey-hinton-ai-chernobyl-2027-open-weights-ban
- Big Technology Podcast（Matt Garman，2026-12-09）：https://www.youtube.com/watch?v=k9XDB2aTPvU
- Poixe 模型列表：`GET https://api.poixe.com/v1/models`（2026-12-29 查，188 个 ID）
- Poixe 计费逻辑与价格：https://docs.poixe.com/cn/docs/models-pricing/pricing.md · https://poixe.com/pricing
- 图片：Geoffrey Hinton in 2026，摄影 Cmichel67，CC BY-SA 4.0，Wikimedia Commons：https://commons.wikimedia.org/wiki/File:Geoffrey_Hinton_in_2026.jpg
