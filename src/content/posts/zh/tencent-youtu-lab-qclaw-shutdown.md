---
title: "腾讯撤销优图实验室、QClaw 同日停运：一年三次 AI 组织调整，和 Hy4 开源模型的关系（2026 年 12 月）"
pubDatetime: 2026-12-26T06:35:00Z
modDatetime: 2026-12-26T06:35:00Z
description: "2026 年 12 月 24 日，腾讯确认成立 14 年的优图实验室进行组织调整、业务并入 CSIG 云三等部门；同日混元否认「裁员 40%」传闻，3 月初上线的「龙虾」QClaw 在 0 点停运。腾讯一年内三次 AI 组织调整的时间线、关键数字，以及 Hy4 / Hy4.1 flash 对只用 API 的人意味着什么。"
tags: [tencent, hunyuan, ai-org, china-ai, news]
draft: false
ogImage: "../../../assets/images/blog/tencent-youtu-lab-qclaw-shutdown-cover.png"
---

![澎湃新闻 2026 年 12 月 24 日 17:34 的报道截图：腾讯回应「撤销优图实验室」：组织调整，加强研究和产品协同效率](../../../assets/images/blog/tencent-youtu-lab-qclaw-shutdown-cover.png)

*腾讯 12 月 24 日对媒体的回应：定调为「组织调整」，没有用「撤销」这个词。截图：澎湃新闻。*

2026 年 12 月 24 日这一天，腾讯对自己的 AI 组织做了两件事。一份全员通知撤销了 **优图实验室**——2012 年就开始做的计算机视觉实验室，相关业务和团队并入 CSIG 云三及其他部门；同一天 **0 点**，3 月初在「龙虾」热潮里上线的本地 AI 助理 **QClaw** 正式停止服务。

腾讯给澎湃、观察者网等媒体的回应措辞一致，全程没有用「撤销」两个字：「大模型技术快速发展，对 AI 研发效率和业务经营也提出了新的要求，优图实验室将进行组织调整，相关研究和业务将融入业务组织体系，进一步加强研究和产品协同效率，以实现更加健康的发展。」格隆汇看到内部通知后注明：内部说法是撤销，对外只讲调整。

## 优图实验室：14 年视觉研究，并进云三

优图实验室成立于 2012 年，和 AI Lab、微信 AI 实验室并称腾讯三大 AI 实验室。做的是计算机视觉：人脸识别、图像识别、OCR，能力用在微信、QQ 里，也通过腾讯云卖给金融、医疗、教育、零售等行业客户。据澎湃新闻，优图有超过 1600 项全球专利、400 多篇公开论文。

它从 2018 年 9 月的架构调整起就属于 CSIG；负责人是腾讯云副总裁吴运声，今年 3 月 22 日，腾讯云把他的汇报线划归腾讯副总裁、腾讯云 CTO 王慧星负责。Cryptobriefing 引用国内报道称，调整后吴运声转任云产品三部副总经理。

## 一年三次 AI 组织调整

| 时间 | 变化 | 报道方 |
|---|---|---|
| 2025-12-17 | 前 OpenAI 研究者姚顺雨出任腾讯首席 AI 科学家，兼管 AI Infra 部与大语言模型部 | 观察者网 |
| 2026-03 | 成立近十年的 AI Lab 撤销，人员分流转入大语言模型部（混元）与产学研合作中心 | 第一财经、观察者网 |
| 2026-07-23 | 大语言模型部与多模态模型部合并为基础模型部，由姚顺雨统一管理 | 观察者网 |
| 2026-12 | 混元团队「组织架构调整」，涉及少量岗位变动；「裁员超 40%」说法被否认，团队仍在招人 | 观察者网、第一财经 |
| 2026-12-24 | 优图实验室撤销、并入 CSIG；QClaw 0 点停运 | 澎湃新闻、第一财经 |

国内媒体画出的趋势是一致的：基础模型研发继续往上收拢到一个部门，应用型研究则被推进卖业务的事业群里。按腾讯的说法，优图的研究没有停，只是换到 CSIG 内部办公。

## 混元「裁 40%」的传闻

优图消息出来的前一天，网传腾讯混元团队裁掉超过 40% 的人。知情人士分别向观察者网和第一财经否认了这个数字：混元此前做过一轮组织架构调整，涉及部分员工岗位变动，加上正常的人员进出，合计占比仍是少数，团队也在继续招人。腾讯从未公开混元的团队人数，所以外部既核不了传闻，也核不了否认。

## QClaw 的九个月

QClaw 在 2026 年 3 月初上线，正好赶上 OpenClaw 的「养龙虾」热潮，阿里、腾讯、百度、字节、美团、京东、360 都在推「国产龙虾」。马化腾当时在朋友圈转发腾讯全系龙虾产品，列出「自研龙虾、本地虾、云端虾、企业虾、云桌面虾，安全隔离虾房、云保安、知识库」。有媒体报道它上线一周用户量就突破数百万，但它始终没有超过后来居上的 WorkBuddy。

**9 月 24 日**腾讯告知媒体，QClaw 会在 **12 月 24 日 0 点**停止服务；当天 0 点官网挂出停运公告。腾讯给了 WorkBuddy 迁移工具，并给完成迁移的用户 **1000 积分**补贴，之前是否注册过 WorkBuddy 都能领。按澎湃新闻，早在 4 月 OpenClaw 自己的访问量就腰斩到 1420 万，环比跌 50.67%。

接手的是 WorkBuddy。易观数据显示，11 月国内 20 款主流 AI 原生办公 Agent 产品多平台合计访问量 7.73 亿次，WorkBuddy 以 1.94 亿次排第一（第一财经引用）。

![WorkBuddy 官网首页，2026 年 12 月 26 日：腾讯出品的全场景 AI 办公工作台](../../../assets/images/blog/tencent-youtu-lab-qclaw-shutdown-2.png)

*12 月 26 日的 WorkBuddy 官网首页——吸收 QClaw 用户的 AI 办公 Agent。截图：workbuddy.cn。*

## 模型这一半：Hy4 和 Hy4.1 flash

混元 11 月发布 **Hy4**，770 亿参数；团队当时表示它是目前最强的开源模型之一，但和领先的闭源模型还有明显差距（第一财经）。**12 月 23—24 日**又开源了 **Hy4.1 flash**：220B 总参数、12B 激活、100 万 token 上下文，价格和 Hy4 flash 一样。第一财经引用 OpenRouter 数据：12 月 14—20 日这一周，调用量前十里有 6 个是中国模型，Hy4 Flash 排第八。

把两件事放一起看：闭源时代留下的习惯（独立实验室、独立面向消费者的助手）在往「一个模型部门 + 一个旗舰 Agent」收；而模型本身在走开源权重、拼调用量的路。

## 只用 API 的话，看这一节

截至 2026 年 12 月 26 日，Poixe AI 的 `/v1/models` 返回 **188 个模型 ID**，里面没有 Hy4 系列。国产模型在列表里是 Qwen（`qwen-max`、`qwen3-*`、`qwen-long`）、Kimi（`kimi-k3`、`kimi-k2.5`–`k2.7`）、DeepSeek（`deepseek-flash`、`deepseek-v4-flash`、`deepseek-v4-pro`）和豆包这几系。

同一把 key，只换 `model` 字段：Base URL 用 `https://api.poixe.com/v1`（OpenAI 兼容），平台目前按官方价 8 折，5 美元起充，单次请求 120 秒超时。等 Hy4 的 ID 上架，记得从 `/v1/models` 里抄 ID，别按 Hugging Face 仓库名写——Hy4.1 flash 就是 ID 和仓库名对不上的例子。

## 参考来源

- 澎湃新闻：[腾讯回应"撤销优图实验室"：组织调整，加强研究和产品协同效率](https://www.thepaper.cn/newsDetail_forward_34778175)（2026-12-24）；[腾讯"龙虾"QClaw正式停运，今年3月初上线](https://www.thepaper.cn/newsDetail_forward_34780465)（2026-12-24）
- 观察者网：[After Pony Ma's "Get on Board and Fight" Call, Tencent Reshuffles AI Organization](https://chinaonchina.com/article/after-pony-mas-get-on-board-and-fight-call-tencent-reshuffles-ai-organization)（2026-12-24）
- 第一财经：[Tencent AI Restructuring Continues: YouTu Lab Dissolved, Hunyuan Reshuffled, QClaw Shut Down](https://chinaonchina.com/article/tencent-ai-restructuring-continues-youtu-lab-dissolved-hunyuan-reshuffled-qclaw)（2026-12-24）
- 格隆汇：[团队划入腾讯云，年内已连撤两大AI实验室](https://www.aastocks.com/sc/mobile/news.aspx?newsid=GLH2828673L&newssource=GLH)（2026-12-25）；财联社：[腾讯确认优图实验室将进行组织调整](https://www.cls.cn/detail/2571870)（2026-12-24）
- South China Morning Post：[Tencent restructures Hunyuan AI team amid 'life and death' race](https://scmp.com/tech/big-tech/article/3379278/tencent-restructures-hunyuan-ai-team-amid-life-and-death-race-source)（2026-12-24）
- EqualOcean：[Tencent Restructures 14-Year-Old YouTu Lab as QClaw AI Assistant Ceases Operations](https://equalocean.com/news/2026122522500)（2026-12-25）
- Cryptobriefing：[Tencent folds YouTu Lab into its cloud business](https://cryptobriefing.com/tencent-folds-youtu-lab-into-cloud)
- GitHub：[Tencent-Hunyuan/Hy4.1-flash](https://github.com/Tencent-Hunyuan/Hy4.1-flash)；Poixe AI 模型列表：`GET https://api.poixe.com/v1/models`（2026-12-26，188 个 ID）
