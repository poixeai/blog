---
title: "英伟达买 Hugging Face 被四名参议员要求叫停：12 月 20 日那封信写了什么（2026）"
pubDatetime: 2026-12-27T15:05:00Z
modDatetime: 2026-12-27T15:05:00Z
description: "Warren、Schumer、Cantwell、Schiff 四人 12 月 20 日致信司法部反垄断司，要求严查英伟达 129.3 亿美元收购 Hugging Face，若违反反垄断法则阻止交易。信中四条理由（搜索排序与默认硬件、切换成本、安全问责、国家安全）、关键数字，以及英伟达和 Hugging Face CEO 的回应。"
tags: [policy, antitrust, hugging-face, nvidia, open-weights]
draft: false
ogImage: "../../../assets/images/blog/nvidia-hugging-face-doj-antitrust-cover.jpg"
---

![英伟达官方博客：以 12,930,300,000 美元收购 Hugging Face](../../../assets/images/blog/nvidia-hugging-face-doj-antitrust-cover.jpg)

*英伟达 2026 年 9 月 3 日由黄仁勋署名的收购公告，第一句就是价格：$12,930,300,000。截图于 2026-12-27。*

四名民主党参议员想让司法部拦住英伟达收购 Hugging Face。**2026 年 12 月 20 日**的信（Warren 办公室 **12 月 21 日**公开）发给了司法部反垄断司，签名人是 Elizabeth Warren、Chuck Schumer、Maria Cantwell 和 Adam Schiff，要求"严查这笔交易对企业和消费者的反竞争伤害，若认定违反反垄断法应予阻止"。

这是一封信，不是起诉书，今天也不会改变交易。值得读的原因是签名的人：1 月民主党拿回参议院多数后，Warren 掌银行委员会、Cantwell 掌商业委员会、Schumer 当多数党领袖、Schiff 在司法委员会——接下来两年发监管信的就是这四个人。

## 这笔交易，一张表看完

| 项目 | 内容 |
|---|---|
| 宣布 | 2026 年 9 月 3 日，黄仁勋发博 |
| 价格 | 12,930,300,000 美元 |
| 结构 | 约 119 亿美元给 Hugging Face 股东，另外最多约 10 亿美元是留给加入英伟达的员工的股权保留计划 |
| 预计交割 | 2027 年上半年，需通过监管审批 |
| 目前进展 | 路透 10 月 28 日报道司法部已在问询；欧盟委员会 12 月 21 日表示将审查这笔交易 |
| 信里的诉求 | 司法部严查，认定违法则阻止 |

## 信里到底说了什么

核心是纵向一体化。信里写英伟达已占"高端数据中心 GPU 市场约 90%"，而 Hugging Face 是"AI 行业开发、分发开源与开放权重大模型、数据集和应用的主要平台"。两者合一，参议员原话是："说白了，英伟达会同时成为这个 AI 市场的所有者和其中一个卖家。"

![2026 年 12 月 20 日致司法部反垄断司的信，第 1 页](../../../assets/images/blog/nvidia-hugging-face-doj-antitrust-2.jpg)

*12 月 20 日致副总检察长 Stanley E. Woodward, Jr. 的信第 1 页。签名人依次是 Warren、Charles E. Schumer、Maria Cantwell、Adam B. Schiff。*

具体四条：

- **排序与默认项。** 英伟达可以让自家芯片上跑得最好的模型在搜索和推荐里排更前，或在模型页把自家 GPU 设成默认选项。
- **切换成本，不只是「还能不能用」。** 信里要求司法部查"切换成本的上升，以及使用英伟达替代方案在技术和经济上的门槛，而不只是替代方案是否仍在平台上提供"。
- **安全问责。** 与全行业的"越来越深的资金捆绑"可能"让公司彼此更难在安全故障上互相问责"。
- **国家安全。** 信中引用关于黄仁勋曾被疑似中国情报行动针对的报道，以及英伟达游说向中国出售先进芯片的记录，作为不应把这么多影响力集中在一家公司的理由。

## 反方怎么说

英伟达 9 月的承诺是："Hugging Face 将继续是整个 AI 生态的开放平台"，"在 Hugging Face 上构建或部署不需要英伟达的算力"。黄仁勋还说过平台会继续支持多云、多加速器开发——这句是公司法务最先会引用的。

Hugging Face CEO Clément Delangue 把参议员这波动作称为"一个错误"（a mistake），理由是破坏平台中立性反而会伤到英伟达买下的这门生意。a16z 合伙人 Martin Casado 和一些开源开发者也在批评这封信。反过来，Lorand Laskai 在 X 上指出：自愿守中立不是法律义务，而英伟达过去买过 OctoAI、Cumulus、Bright Computing、Mellanox，然后把产品线重新整合过。

信里要求的那些审查，其实已经在一半成型：路透 10 月 28 日报道司法部就这笔收购在问询，涉及英伟达的收购、投资和对客户施压；彭博 9 月报道司法部还在看英伟达与 Groq 的 200 亿美元授权安排是否被设计成绕开反垄断审查。

## 如果你只是调 API

这一周调用模型没有任何变化。可能慢慢变的只有分发环节：如果 Hugging Face 的目录和推理合作方开始按硬件做倾斜，开源用户"下载权重"这条路就没那么中立了。已经下载到手的权重是你的，MIT、Apache 2.0 或自定义许可也不会因为股东换人而失效。

走网关调模型两种情形都不受影响。[Poixe AI](https://poixe.com/pricing) 在 2026 年 12 月 27 日的 `/v1/models` 列出 188 个模型 ID，含 `deepseek-v4-flash`、`deepseek-v4-pro`、`qwen3-coder-480b-a35b-instruct`、`kimi-k3`，按官方价 8 折计费，$5 起充。OpenAI 兼容与 Responses 的 base URL 是 `https://api.poixe.com/v1`，Anthropic Messages 不带 `/v1`，用 `https://api.poixe.com`。想先试试某个新开放权重再决定要不要把权重拉到自己盘上，这也是最便宜的办法。

## 参考来源

- Warren 参议员办公室新闻稿（2026-12-21，附信件全文链接）：https://www.warren.senate.gov/newsroom/press-releases/warren-schumer-cantwell-schiff-call-on-doj-to-scrutinize-nvidias-acquisition-of-hugging-face-and-block-transaction-if-it-finds-violations-of-antitrust-law/
- 致副总检察长 Stanley E. Woodward, Jr. 的信（2026-12-20，PDF，7 页）：https://www.warren.senate.gov/wp-content/uploads/2026/12/2026.12.20-Letter-to-DOJ-re-NVIDIAs-Acquisition-of-Hugging-Face.pdf
- 参议院商业委员会民主党同封发布：https://www.commerce.senate.gov/press/dem/release/cantwell-warren-schumer-schiff-call-on-doj-to-scrutinize-nvidias-acquisition-of-hugging-face-block-transaction-if-it-finds-violations-of-antitrust-law/
- 黄仁勋《NVIDIA to Acquire Hugging Face》，英伟达博客，2026-09-03：https://blogs.nvidia.com/blog/nvidia-to-acquire-hugging-face
- 路透《US DOJ is inquiring about Nvidia's purchase of Hugging Face》（2026-10-28）：https://www.reuters.com/world/us-doj-is-inquiring-about-nvidias-purchase-hugging-face-sources-say-2026-10-28/
- 华尔街日报《EU Officials Set to Review Nvidia's $13 Billion Hugging Face Deal》（2026-12-21）：https://www.wsj.com/business/eu-officials-set-to-review-nvidias-13-billion-hugging-face-deal-bb7b204c
- PYMNTS/路透 关于司法部问询与 Groq 审查的整理：https://www.pymnts.com/cpi-posts/nvidias-12-9-billion-hugging-face-deal-draws-justice-department-questions/
- Dealroom《Senators urge DOJ to scrutinise Nvidia's $13B Hugging Face deal》（Delangue、Laskai 回应与交易条款，第三方）：https://dealroom.co/news/184224-senators-urge-doj-to-scrutinise-nvidia-s-13b-hugging-face-deal/
- The Verge 报道（第三方）：https://www.theverge.com/policy/1060563/top-democrats-warn-nvidias-hugging-face-deal-could-consolidate-its-power
- Poixe AI `/v1/models`（2026-12-27 为 188 个 ID）与价格页：https://api.poixe.com/v1/models · https://poixe.com/pricing
