---
title: "TRACE Act（H.R. 11301）到底写了什么：下载 Qwen、DeepSeek 权重前要实名登记，上传要政府证件"
pubDatetime: 2026-12-27T14:30:00Z
modDatetime: 2026-12-27T14:30:00Z
description: "12 月 9 日 Gottheimer 与 Moolenaar 提出的 H.R. 11301 要求 Hugging Face、GitHub 这类平台在用户下载「受涵盖模型」前收姓名、国家、单位、验证邮箱和电话，上传者要政府证件；违规平台每次最高罚 5 万美元，用户提供虚假信息最高罚 1 万美元。法案还没成法，参数门槛也不在条文里。"
tags: [policy, open-weights, trace-act, ai-policy]
draft: false
ogImage: "../../../assets/images/blog/trace-act-hr-11301-open-weights-id-check-cover.png"
---

![H.R. 11301 引入版截图：TRACE Act、2026 年 12 月 9 日，以及下载者要提交的信息清单](../../../assets/images/blog/trace-act-hr-11301-open-weights-id-check-cover.png)

*12 月 27 日从 GovInfo 截的 H.R. 11301 引入版。第 2(a) 条列着「下载受涵盖模型的用户」在下载前要交的东西。*

12 月 27 日，一段 Yann LeCun 说 TRACE Act 会变成「开源 AI 之死」的视频在 X 上又转了一轮（@rohanpaul_ai 的帖子当晚 476 赞、5.79 万浏览）。他说的版本很烈：下载「本质上是开源的」中国模型要挨巨额罚款，发散开源模型出了事，原厂还要担责。

法案原文比他说的窄，也无聊得多。一条条对着条文看，顺便把同一批人吵的另一份草案也理清楚。

## 一页看懂

| 问题 | 条文里的答案 |
|---|---|
| 状态 | 2026-12-09 由 Josh Gottheimer（D-NJ-5）代表自己和 John Moolenaar（R-MI）提出，交众议院能源与商业委员会。截至 12 月 27 日没有任何委员会动作，不是法律 |
| 谁要收集 | 「受涵盖平台」：托管或分发受涵盖模型供下载、设在美国或服务美国用户的在线服务（2(f)(6)）。提案人点名 Hugging Face 和 GitHub，条文里没点名任何一家 |
| 什么时候 | 商务部长（经 OICTS）须在法案生效后 1 年内要求平台收集（2(a)） |
| 下载者交 | 姓名、国家、单位/隶属、验证过的邮箱和电话，适用时还要付款信息（2(a)(1)） |
| 上传者交 | 个人：政府身份证件。组织：注册文件、雇主识别号（如有）、每位实际受益所有人的身份验证（2(a)(2)） |
| 罚款 | 平台每次违规最高 5 万美元；用户故意提供虚假信息每次最高 1 万美元（2(d)） |

条文里一次都没出现「中国」。它用的是「foreign entity of concern」，交叉引用到 42 U.S.C. §18741(a)，而那里的「covered nation」又指向 10 U.S.C. §2533c(d)（已重新编号为 §4872）：朝鲜、中国、俄罗斯、伊朗。国家是靠引用链带进来的。

## 哪些模型算「受涵盖」

「受涵盖模型」指由外国关注实体开发或提供的基础模型、AI 智能体和工具，**或者由它们「衍生」出来的东西**（2(f)(5)(A)）。「衍生」明确包括微调、蒸馏、合并、**量化**或任何改权重的操作（2(f)(8)）——所以你在美国把 Qwen 转成一份 GGUF 再传上网，也在这个定义里。

对基础模型还有第三个条件，也是今天最说不清的地方：参数量要达到商务部长**还没定**的门槛（生效后 1 年内定，至少每年更新），或者被部长随时点名，或者上传者自己声明这个模型是为「受涵盖用途」训练、微调或宣传的——即进攻性网络行动，或化生放核武器（2(c)、2(f)(5)(B)）。智能体和工具只看来源，没有规模门槛。

「下载」的定义是「把受涵盖模型的权重或文件转移给用户，包括通过网站、命令行工具或 API」（2(f)(9)）。这句说的是通过 API 把权重文件交出去，不是指推理请求。

## 记录与豁免

「注册信息」还包括每次上传下载的日期、时间、IP 地址和模型标识，账号最后访问起保存不超过 2 年（2(b)(6)、2(f)(13)）。平台只能为合规使用这些数据，不得出售、用于广告或训练模型，只能应传票、法院命令或搜查令交给商务部或执法机构，发生数据泄漏要在 30 天内通知（2(b)）。

它也挡住了几种常见的过度解读：不得据此拒绝合规用户访问，不得要求非受涵盖模型登记，不得在上架前审批模型（2(e)）。平台只要维持合规制度、收到报告后 10 个工作日内处理，就可免责（2(d)(3)）。

## 同一批人吵的另一份草案

LeCun 说的是 bills，复数。另一份是 **SAFE AI Act**：12 月 2 日由 Sara Jacobs（CA-51）、Celeste Maloy（UT-02）、Don Beyer（VA-08）放出的讨论稿，一百多页，还没正式提出，预计下一届国会才进场。它管的是训练算力不少于 10^26 次运算、且过去 12 个月在 AI 训练上花了至少 1 亿美元的开发者；条文写明「微调、蒸馏、量化、剪枝、合并」出来的模型本身就是前沿模型；第 802 条让开发者对可合理预见的第三方损害负责，且「不论尽到何种注意义务」。

## 反对声有多大

反对这份法案的公开信由 Open Intelligence Foundation 发出，开头一句是「Knowledge is not contraband. Code is expression.」。签名者从 Andrew Ng、Jeff Dean（12 月 16 日说他签了）、Clem Delangue，到 Yann LeCun、Percy Liang、Ion Stoica、Sebastian Raschka、Martin Casado、DHH、Chip Huyen。信里只求一件事：按现在的写法否掉 TRACE Act，并援引 Lamont v. Postmaster General（1965，收外国刊物）和 Bernstein v. U.S. Department of State（1996，源码属表达）两份判例。截至 12 月 27 日，Hugging Face 和 GitHub 都没有就这份法案公开表态。

## 只用 API 的人

这周什么都不用改：委员会里的法案没有效力，也没有什么登记系统。就算照现在的样子过了，麻烦落在拉权重、传权重的人身上；通过网关调模型仍然是一次普通的推理请求。12 月 27 日在 [Poixe AI](https://poixe.com/pricing) 上 `/v1/models` 有 188 个 ID，包含 `deepseek-v4-flash`、`deepseek-v4-pro`、`qwen3-coder-480b-a35b-instruct`、`kimi-k3`，标价 8 折、5 美元起充，base URL 是 `https://api.poixe.com/v1`——也是先把模型试两天再决定要不要往自己硬盘上放权重的最便宜办法。

![Open Intelligence Foundation 给美国国会的公开信，2026-12-27 截图，点名 TRACE Act（H.R. 11301）](../../../assets/images/blog/trace-act-hr-11301-open-weights-id-check-2.png)

*Open Intelligence Foundation 的公开信，2026-12-27 截图。页面上签名还在持续增加。*

## 参考来源

- H.R. 11301（TRACE Act）引入版全文，GovInfo，2026-12-09：https://www.govinfo.gov/content/pkg/BILLS-119hr11301ih/html/BILLS-119hr11301ih.htm
- Congress.gov，H.R. 11301（提案人、委员会、状态 Introduced）：https://www.congress.gov/bill/119th-congress/house-bill/11301
- 42 U.S.C. §18741(a)（foreign entity of concern 的定义）：https://www.law.cornell.edu/uscode/text/42/18741
- 10 U.S.C. §4872（covered nation 名单，原 §2533c）：https://www.law.cornell.edu/uscode/text/10/4872
- Open Intelligence Foundation 公开信：https://openintelligence.foundation/protect-open-models/
- Rohan Paul 在 X 发布的 LeCun 视频片段，2026-12-27：https://x.com/rohanpaul_ai/status/2136997996319703265
- Jacobs、Maloy、Beyer 发布 SAFE AI Act 讨论稿新闻稿，2026-12-02：https://sarajacobs.house.gov/news/press-releases/reps-sara-jacobs-celeste-maloy-don-beyer-release-discussion-draft-text-of-bold-bipartisan-ai-safety-legislation · 草案 PDF：https://sarajacobs.house.gov/imo/media/doc/safe_ai_act.pdf
- LLM Threats 对 H.R. 11301 的逐条解读（第三方）：https://llmthreats.com/guides/trace-act-explained-open-model-hosting
- Crypto Briefing 对 LeCun 发言与 12 月 18 日座谈的报道（第三方）：https://cryptobriefing.com/lecun-proposed-us-bills-chinese-ai-models/
- Poixe AI `/v1/models`（2026-12-27 共 188 个 ID）与价格页：https://api.poixe.com/v1/models · https://poixe.com/pricing
