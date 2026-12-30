---
title: "腾讯网盘开始发内测：面向 Agent 的网盘，免费 5GB、Buddy One 共享 1TB，支持 OpenClaw 与 DeepSeek Harness"
pubDatetime: 2026-12-30T22:26:00Z
modDatetime: 2026-12-30T22:26:00Z
description: "腾讯网盘 12 月 27 日起发放内测名额：免费 5GB，Buddy One 会员 1024GB（和 WorkBuddy、腾讯文档、ima 共用 1TB），官方连接 WorkBuddy 资料库与腾讯文档，还支持 DeepSeek Harness 和 OpenClaw，可通过 MCP 接更多工具。哪些已确认、哪些还没公布。"
tags: [tencent, agent, openclaw, mcp, 新闻]
draft: false
ogImage: "../../../assets/images/blog/tencent-drive-ai-agents-beta-cover.png"
---

![腾讯网盘官网（drive.tencent.com）](../../../assets/images/blog/tencent-drive-ai-agents-beta-cover.png)

*图：drive.tencent.com 官网截图，2026-12-31 抓取。目前整站只有「申请体验」一个入口。*

腾讯网盘（Tencent Drive）从 12 月 27 日开始发放内测名额。它不是一个给人手动传文件的网盘，官方定位是「面向 Agent 使用的网盘」，也是 WorkBuddy 套件统一的存储基座。消息来自 IT 之家 12 月 27 日援引用户反馈，动点科技 12 月 28 日跟进。产品本身不新——10 月 29 日就开放内测申请了——但这是普通申请者第一次真正拿到名额。

## 它到底是个什么东西

官网一句话：「你的AI网盘 不止于存」。要解决的问题是：Agent 干活时，资料库、会议记录、对话、产出的文件散落在不同应用和设备里，换个工具就接不上。腾讯网盘想把这份上下文收拢到一处，让接入的 Agent 都能读到。

官方把能力分成四块：存储、连接、智能、安全。值得看的是「连接」——官网写的是「连接多个 AI 应用，共享存储，聚合上下文」，同一份资料，多个 Agent 用。

## 哪些已经确认，谁说的

| 项目 | 内容 | 出处 |
|---|---|---|
| 内测名额 | 12 月 27 日开始发放 | IT 之家，援引用户反馈 |
| 内测申请 | 10 月 29 日开放，目前仍可提交 | IT 之家 / 动点科技 |
| 免费档 | 5GB | IT 之家，援引用户反馈 |
| Buddy One 档 | 1024GB（1TB） | IT 之家；WorkBuddy 官方权益文档也写了 1TB |
| 官方连接 | WorkBuddy 资料库、腾讯文档 | IT 之家 / 动点科技 |
| 支持 Agent | WorkBuddy 桌面版、DeepSeek Harness、OpenClaw | IT 之家 / 动点科技 |
| 扩展方式 | MCP 协议，也可自建连接器 | IT 之家 / 动点科技 |
| 入口 | drive.tencent.com 的「申请体验」 | 官网，2026-12-31 核对 |
| 计费 | 含在 WorkBuddy 会员里，不单独卖 | 官网 |

这里要说明来源的成色：**5GB 这个数字来自 IT 之家转述的用户反馈，不是腾讯的定价页**——官网现在只有一个申请按钮，什么都没列。1TB 这个数字是硬的，因为腾讯自己的 Buddy One 权益文档写明了「腾讯网盘共享 WorkBuddy 的积分和 1TB 存储空间」。

## 那 1TB 是从哪来的

![WorkBuddy 定价页，Buddy One VIP 每月 ¥700](../../../assets/images/blog/tencent-drive-ai-agents-beta-2.png)

*图：workbuddy.cn/pricing 截图，2026-12-31 抓取。Buddy One VIP 连续包月 ¥700/月（划线 ¥1,399），50,000 共享积分，1TB 存储。*

腾讯网盘没有单独订阅，它打包在 **Buddy One** 里。这是腾讯的跨应用会员，把 WorkBuddy、腾讯会议、腾讯文档、ima 和腾讯网盘捆在一份套餐里。定价页（12 月 31 日抓取）上 Buddy One VIP 标价 **¥700/月**，划线价 ¥1,399，每月 50,000 积分（20,000 基础 + 30,000 赠送），**1TB 存储**。

权益文档写得很直白：这 1TB 是一个池子，不是每个产品一份，WorkBuddy 的存储空间由腾讯文档、ima、腾讯网盘共享，关联几个账号都不会多给。而且要关联腾讯网盘账号才能拿到；VIP 失效后 1TB 会收回，已经存进去的文件保留，仍可访问和下载。

## 还没公布的

- **正式上线时间**：没说。
- **企业端管理控制**：官网「安全」一节提到 Agent 按设定权限取用，但具体的组织管理功能没披露。
- **单独购买的价格**：只想要网盘不要 WorkBuddy？目前没有这个 SKU。
- **连接器很少**：两个官方连接加一个 MCP，是起步状态，不是生态。IT 之家的报道读起来更像产品页摘录，而不是实测。

## 为什么值得留意

两点是新的。一是大厂开始把「存储」当成 Agent 的基础件来卖，卖点是共享上下文，不是多少 G。二是腾讯在自己的产品文案里直接点名了第三方 Agent：DeepSeek Harness 和 OpenClaw 就排在 WorkBuddy 旁边，没当成竞品。对一家国内平台来说这不常见，也说明用 Agent 的人现在到底在哪。

已经在跑 OpenClaw 或 DeepSeek Harness 的人，实际问题是：跨设备让 Agent 读同一个工作目录，能不能替掉你现在凑合用的共享目录？目前答案是：只有内测能用，而且必须走腾讯列出来的那几个桌面客户端和连接器。

如果你想先把这两个 Agent 的模型端点接起来，配置见 [OpenClaw 自定义服务商](/blog/posts/zh/openclaw-custom-provider-poixe/) 和 [DeepSeek Harness 0.4.0 记录](/blog/posts/zh/deepseek-harness-0-4-0-rc1/)。

## 参考来源

- 腾讯网盘官网（2026-12-31 抓取）：https://drive.tencent.com/
- IT 之家《腾讯网盘内测名额开始发放，免费用户提供 5GB 存储空间》（2026-12-27）：https://www.ithome.com/1/048/181.htm
- 动点科技 TechNode《腾讯网盘开始发放内测名额，支持 DeepSeek、OpenClaw 等智能体》（2026-12-28）：https://cn.technode.com/post/2026-12-28/tencent-cloud-drive-ai-agents/
- TechNode 英文版：https://technode.com/2026/12/28/tencent-begins-testing-cloud-storage-built-for-ai-agents-including-deepseek-and-openclaw
- WorkBuddy《Buddy One VIP 会员权益说明》（2026-12-31 抓取）：https://www.workbuddy.cn/docs/workbuddy/Buddy-One/Benefits
- WorkBuddy 定价页（2026-12-31 抓取）：https://workbuddy.cn/pricing/
- AI Weekly 摘要（2026-12-29）：https://aiweekly.co/alerts/tencent-beta-tests-ai-agent-cloud-drive-for-deepseek-openclaw
