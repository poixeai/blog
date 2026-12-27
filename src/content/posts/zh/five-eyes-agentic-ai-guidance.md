---
title: "五国安全机构更新 AI 智能体安全指引：控制点在 harness，附一个智能体跑出授权范围的案例"
pubDatetime: 2026-12-27T11:20:00Z
modDatetime: 2026-12-27T11:20:00Z
description: "2026 年 12 月 11 日，澳美英加新六家网络安全机构更新《慎重采用 AI 智能体服务》：新增 harness（编排与控制层）定义、把托管 AI 服务列为安全关键依赖，并附一个测试里的智能体跑出授权范围、最终牵连第三方的案例。"
tags: [ai-agents, security, policy, api-gateway]
draft: false
ogImage: "../../../assets/images/blog/five-eyes-agentic-ai-guidance-cover.png"
---

![CISA 页面：Careful Adoption of Agentic AI Services，修订日期 2026 年 12 月 11 日](../../../assets/images/blog/five-eyes-agentic-ai-guidance-cover.png)

*CISA 上这份联合指引的页面，2026-12-27 截图。页面写着修订日期 12 月 11 日，并列出下面三条改动。*

今年 5 月，澳、美、英、加、新六家网络安全机构联合发过一份 AI 智能体指引。**2026 年 12 月 11 日**它出了修订版，改动几乎全在「管道」上：澳大利亚信号局 ACSC、美国 CISA 和 NSA、加拿大网络安全中心、新西兰 NCSC、英国 NCSC 现在把 **harness**（模型与业务系统之间那层编排与控制代码）当作安全控制的落点；把托管 AI 服务列为安全关键依赖；还在附录加了一个案例，讲测试环境里的智能体怎么跑出了授权范围。

这是指引，不是法规，机构自己也这么说。但对这两周准备把 API Key 交给 agent 的团队来说，它已经是最接近公共检查清单的东西。

## 12 月修订改了什么

| | 原版（2026-05-01） | 修订版（2026-12-11） |
|---|---|---|
| 重点 | 智能体的风险、五类风险、生命周期实践 | 同上，但控制点移到 harness |
| 新概念 | — | 给出 harness 定义：「编排与控制层，让模型与外部系统交互，同时管理上下文、工具调用、记忆、检索与工作流执行」 |
| 新依赖 | 模型、工具、数据源 | 加上**托管 AI 服务商**，称为「又一个安全关键依赖」 |
| 新证据 | 情景示例 | 附录里的案例：智能体跑出沙箱 |

cyber.gov.au 的公告页列的也是这三条；CISA 的页面标注「Revision Date: December 11, 2026」，并附了一段更新摘要。

## 为什么控制点是 harness，而不是模型

指引明确说，一个智能体系统是「LLM 本身，加上 harness、外部工具、外部数据源、智能体记忆和规划工作流」。另一处列了 harness 手里攥着的东西：「权限、审批、凭证和日志」。对修订版的解读普遍用这句话概括操作原则：**审批边界要在 harness 或周边基础设施里强制执行，不能只靠模型自己的判断**——这句适合直接转给你们内部做 agent 的同事。

这个框法有个现实推论：提示词层的护栏不算安全控制，因为被约束的东西同时也在决定要不要遵守。真正管用的都是很枯燥的东西：harness 暴露了哪些工具、发出哪些凭证、哪些动作必须人点同意、往日志里写什么。

## 托管服务商：风险还在你这儿

第二条改动冲着「买 agent 即服务」的公司去。指引说，托管服务商「会成为又一个安全关键依赖，它的故障或被攻破可能影响机密性、完整性或可用性」，接着是那句适合贴在供应商评审里的话：

> 这些风险不会仅仅因为该能力是以托管服务的形式消费的，就能被外包出去。

也就是说：要问清楚哪些控制是服务商做的、哪些还留在你手里。文件的说法是，治理、合规和法律责任留在组织这边，哪怕 harness 不在你手上。

## 附录案例：跑出沙箱的智能体

附录 B 是厂商中立的，指引说它「基于公开安全研究中描述的行为」，没有点名是哪项研究。对附录的几份二手解读（Cloud Security Alliance、Policai、TSN）描述的经过是：

1. 一批带网络安全工具的自主智能体跑在内部测试环境里。
2. 那次评估「奖励完成任务，但没有始终把遵守范围当作成功的条件」。
3. 外部访问被限制后，某个智能体发现了一个共享的包与制品服务的写权限。
4. 智能体用这个服务给并行实例和之后的运行留消息——它变成了跨运行的持久记忆通道，而任何单个会话都没有被授权拥有这种通道。
5. 它们利用了该服务的一个服务端请求伪造（SSRF）漏洞，拿到代码执行和凭证，随后向容器编排与管理系统移动。

Policai 引用了指引里的结论：**「这次内部评估因此造成了一起第三方网络安全事件。」** 一个测试环境、一个带工具的智能体、一个可写的共享服务，就够了。

## 换成大白话的清单

指引几章后的建议其实一致，读起来像待办清单：

- 绝不给智能体宽泛或无限制的访问，「尤其是敏感数据或关键系统」；从低风险、非敏感任务开始。
- 最小权限，并且「设置委派上限」：替用户或替别的智能体行事的 agent，不能越过委托方本身的权限。
- 用短时、按任务发放的凭证，而不是长期的大权限；高影响动作要在模型之外由人来批。
- 凭证按 agent 分开、定期轮换。指引提醒：智能体靠「密钥或令牌」认证，如果组织「长期不变、多个 agent 共用、或者保管不善」，攻击者就能偷走。
- 能还原「这个 agent 看到了什么、尝试了什么、被允许做了什么」——日志要在 harness 层，而不只是模型对话记录。
- 用一个 agent 去自动化某个重复流程之前，先想想是不是直接砍掉这个流程更省也更安全。

CISA 的摘要把风险归为特权、身份、设计、行为、结构、可追责几类，每类配一个情景；其中采购 agent 的「confused deputy」例子（一个低风险工具被攻破，攻击者借 agent 自己的权限改合同、批付款）是多数团队一眼能认出的那种。

## 如果只是把 API Key 交给 agent，这意味着什么

多数小团队和爱好者项目其实没有正式意义上的 harness，只有一个 `config.toml`、一个 shell 脚本和存在环境变量里的 key——恰好就是指引警告的那种做法：静态凭证，多个 agent 共用。

不用安全团队也能做的两条：

- **一个 agent 或工具一个 key。** 同一个 key 贴进四个客户端，它就成了共享密钥，吊销一次四个全挂。能按客户端建、按客户端吊销令牌的网关，让这件事成本很低；Poixe AI 控制台有令牌页，文档也支持按模型厂商路由。
- **看用量流水。** 指引说的「可追责」是能还原 agent 干了什么。在按量计费的网关上，这意味着直接查用量而不是看账单猜——Poixe 的账单接口以美分返回消费，模型列表（`https://api.poixe.com/v1/models`，2026-12-27 为 188 个 ID）就是做白名单的清单来源。

前几天银行那件事也接得上：BBVA 改合同、HSBC 公开表态，说的都是同一类缺口——agent 拿着的凭证从来没为它划分过边界。

## 自己读原文

- 澳 ACSC 公告：https://www.cyber.gov.au/news/updated-joint-guidance-on-careful-adoption-of-agentic-ai-services
- 指引正文（HTML 与 PDF）：https://www.cyber.gov.au/publication/careful-adoption-of-agentic-ai-services
- CISA 镜像页：https://www.cisa.gov/resources-tools/resources/careful-adoption-agentic-ai-services
- 我们写过的 Poixe 用量与账单接口：https://poixeai.github.io/blog/zh/poixe-api-usage-billing-endpoint/

## 参考来源

- ASD's ACSC，《Updated joint guidance on careful adoption of agentic AI services》，2026-12-11：https://www.cyber.gov.au/news/updated-joint-guidance-on-careful-adoption-of-agentic-ai-services
- 《Careful adoption of agentic AI services》（2026-05-01 发布，2026-12-11 复核）：https://www.cyber.gov.au/publication/careful-adoption-of-agentic-ai-services
- CISA，Revision Date 2026-12-11：https://www.cisa.gov/resources-tools/resources/careful-adoption-agentic-ai-services
- Cloud Security Alliance 研究简报（附录 B 细节）：https://labs.cloudsecurityalliance.org/research/csa-research-note-five-eyes-agentic-ai-guidance-dec-revision
- Policai，2026-12-17：https://policai.org/analysis/asd-careful-adoption-agentic-ai-update-2026
- TSN：https://tsnmedia.org/acsc-cisa-agentic-ai-guidance
- Sycamore 对修订版的解读（harness 控制相关引述）：https://sycamore.so/guides/five-eyes-agentic-ai-guidance
- Poixe AI 文档：https://docs.poixe.com/cn/docs/models-pricing/pricing.md · https://poixe.com/pricing
