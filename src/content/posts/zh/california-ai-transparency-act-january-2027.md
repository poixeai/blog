---
title: "加州 AI 透明度法 1 月 1 日生效：模型下载站不得「明知」提供不带披露的模型、2M 用户大平台必须读来源标记、每天罚 5,000 美元"
pubDatetime: 2026-12-31T10:10:00Z
modDatetime: 2026-12-31T10:10:00Z
description: "AB 853 里两条义务在 2027 年 1 月 1 日生效：月活 200 万以上的平台要检测并展示来源数据，把模型权重或源码提供下载的托管站不得「明知」提供不带披露的生成式 AI 系统。SB 1000 已提前删掉 100 万用户门槛。原文怎么写的、罚多少、API 中转站算不算，一次说清。"
tags: [ai-policy, california, watermarking, image-generation]
draft: false
ogImage: "../../../assets/images/blog/california-ai-transparency-act-january-2027-cover.jpg"
---

![加州州议会大厦，萨克拉门托](../../../assets/images/blog/california-ai-transparency-act-january-2027-cover.jpg)

*加州州议会大厦（萨克拉门托）。摄影：Quintin Soloviev，CC BY 4.0，来自 Wikimedia Commons。*

2027 年 1 月 1 日，加州《AI 透明度法》里有两条新义务正式生效。条文写在 AB 853 里（2025 年 10 月 13 日签署，第 674 章），一直到 12 月 31 日 Hacker News 上有人把这条 deadline 顶上来，开源 AI 圈才又开始讨论它。

一句话版：**月活 200 万以上的大平台必须能读、能展示内容来源标记；而提供模型权重或源码下载的网站，不得明知还提供一个不带披露的生成式 AI 系统。** 下面按条文原文说：谁被管、谁不被管，以及立法者自己承认水印技术还差在哪。

## 1 月 1 日到底生效了什么

AB 853 在《商业与职业法典》里加了两节：

**§22757.3.1 —— 大型在线平台。**「大型在线平台」指对外的社交媒体、文件共享平台、大批量消息平台或独立搜索引擎，它们分发别人创作的内容，且过去 12 个月独立月活超过 200 万。从 1 月 1 日起必须：

- 检测平台上分发的内容里是否嵌入了「符合由成熟标准组织采纳的广泛采用规范的来源数据（provenance data）」；
- 提供界面，告知用户有没有来源数据、是哪个生成式 AI 系统或设备生成的、有没有数字签名；
- 让用户直接查看来源数据、下载带数据的版本，或跳到展示来源数据的链接；
- 在「技术可行的范围内」，不得明知而剥离这些来源数据和数字签名。

**§22757.3.2 —— 生成式 AI 系统托管平台。**「GenAI hosting platform」指把生成式 AI 系统的源代码或模型权重提供下载的网站或应用，条件是下载者是加州居民，「无论这种使用是否收费」。从 1 月 1 日起：

> "A GenAI system hosting platform shall not knowingly make available a GenAI system that does not place disclosures pursuant to Section 22757.3."

这一条被广泛理解为指向 Hugging Face、GitHub 以及各种模型站、LoRA 站：你转发的模型，必须本身就是会嵌披露的模型。

## SB 1000 之后，谁算「covered provider」

SB 1000（第 861 章，2026 年 9 月 30 日签署）改的是同一章，并且以紧急法案形式立即生效。它改掉了托管规则引用的那个定义。AB 853 原来的版本里，covered provider 是月访问/用户超过 100 万的生成式 AI 系统生产者；SB 1000 直接删掉了这个门槛：

> "'Covered provider' means a person that creates, codes, or otherwise produces a generative artificial intelligence system that is publicly accessible within the geographic boundaries of the state."

也就是说，在「技术可行范围内」嵌入隐式披露的义务，现在落到任何制作出加州人能用到的生成式 AI 系统的人头上，哪怕只有一个人。§22757.3 要求披露内容包含：提供者名称、系统名称与版本、生成或修改的时间日期、唯一标识符、是生成还是修改（2029 年 1 月 1 日起还要说明是否主要作为辅助技术）；必须「永久或极难移除/篡改」，和提供者的验证工具兼容，并符合或可互操作于广泛认可的行业标准。

SB 1000 还把「AI 检测工具」改名为「披露验证工具」，保留了几项要求：支持通过 API 调用（不用访问官网就能用）、接受上传文件或 URL、除必要之外不得收集个人信息。提供者也可以引导用户去用合规的第三方工具。

![AB 853 第 674 章第 4 页](../../../assets/images/blog/california-ai-transparency-act-january-2027-2.png)

*AB 853（第 674 章）第 4 页：§22757.3.2 与「This section shall become operative on January 1, 2027」，下面紧接着 §22757.4 的每次违规 5,000 美元罚则。*

## 罚则，以及 72/96 小时的许可链

§22757.4 规定民事罚款 **每次违规 5,000 美元**，并且「covered provider、大型在线平台或拍摄设备制造商每违规一天，都算一次独立违规」；胜诉原告还能拿律师费。SB 1000 新增 §22757.4.1：**每次违规 50,000 美元**，针对谎称自家系统主要作为辅助技术的行为——这一节 2029 年 1 月 1 日自动废止。

SB 1000 还在 §22757.3 里串了一条许可链：提供者许可他人使用时必须告知对方义务；如果知道被许可方改动导致不合规，要在 72 小时内终止授权或通知对方，被许可方有 96 小时整改或停止分发并回报；不回报，提供者就要向加州总检察长报告。

## 这条打到 API 中转站吗？

仔细看定义。托管平台的定义是**提供源代码或模型权重下载**，不是卖推理。把请求转发给上游模型的 API 中转，既不是托管平台，也不是「create, code, or otherwise produce」这个生成式 AI 系统的人，所以两条义务都不直接落在它头上。

API 用户拿到的披露其实来自厂商。Google 的 Gemini API 生图文档在 2026-12-31 原文写着「All generated images include a SynthID watermark」——像素级隐式水印，不是 C2PA 元数据，正好是 §22757.3 描述的那种难以移除的披露。你要是转售或再加工这些图，你自己的披露义务取决于你是在「生产系统」还是「分发输出」。

## 立法机构自己的分析怎么说

水印是个政策赌注，不是已解决的问题。加州众议院隐私委员会 2026 年 6 月 16 日对 SB 1000 的分析写道，「作为一项技术，水印还很稚嫩」，标记「很容易被常见的截图工具剥离」，而且真实照片过一遍 AI 系统也可能被错误标成 AI 生成。提出该案的参议员 Josh Becker 也承认，一些方法「还不够稳健，扛不住对抗性攻击」。法条里「技术可行范围内」这个豁免从没定义过，最后只能由法院来解释。

## 时间线

| 日期 | 发生什么 |
|---|---|
| 2025-10-13 | AB 853 签署（第 674 章）；该法生效日推迟到 2026-08-02 |
| 2026-09-30 | SB 1000 签署（第 861 章），紧急生效：删掉 100 万用户门槛、检测工具改名验证工具 |
| 2027-01-01 | §22757.3.1、§22757.3.2 生效：平台来源检测 + 托管平台义务 |
| 2028-01-01 | 此后首次在加州销售的拍摄设备（相机、手机、录音笔）须提供并默认嵌入隐式披露 |
| 2029-01-01 | 辅助技术豁免到期；§22757.4.1（50,000 美元罚则）废止 |

## 截止前该做什么

- 如果你对外发布图片、音频、视频输出，别把来源元数据洗掉。转码到会丢 C2PA 或 EXIF 的配置，是最省事的失去合规证据的方式。
- 如果你托管模型权重，盘点一下你镜像了什么、对方有没有嵌披露——法条罚的是「明知」，有记录的审计就是抗辩。
- 如果你做编辑类工具，不要把剥离来源数据设成默认；对达到用户门槛的平台来说，那就是被禁止的行为。

## 参考来源

- 加州 AB 853（Wicks），第 674 章，2025 年 10 月 13 日批准：https://leginfo.legislature.ca.gov/faces/billTextClient.xhtml?bill_id=202520260AB853
- 加州 SB 1000（Becker），第 861 章，2026 年 9 月 30 日批准：https://leginfo.legislature.ca.gov/faces/billTextClient.xhtml?bill_id=202520260SB1000
- Reclaim The Net 报道（2026 年 12 月，含众议院隐私委员会分析引文）：https://reclaimthenet.org/california-outlaws-ai-tools-without-image-tagging
- Google Gemini API 生图文档（「All generated images include a SynthID watermark」）：https://ai.google.dev/gemini-api/docs/image-generation
- Wikimedia Commons，File:California State Capitol building.jpg —— Quintin Soloviev，CC BY 4.0：https://commons.wikimedia.org/wiki/File:California_State_Capitol_building.jpg
