---
title: "ChatGPT 和 Codex 共用一份额度：Chat 与 Work 合并后，Plus/Pro 变了什么（2026）"
pubDatetime: 2026-12-18T04:20:00Z
modDatetime: 2026-12-18T04:20:00Z
description: "OpenAI 2026 年 12 月的更新把 Work 的 Agent 能力并入 ChatGPT 主界面，去掉了 Chat 和 Work 两个标签页；同时 ChatGPT 与 Codex 在 Pro、符合条件的 Business 和共享额度的 Plus 上共用一份额度。哪些行为扣额度、哪些免费、对 API 用户意味着什么，一文说清。"
tags: [chatgpt, codex, openai, pricing]
draft: false
ogImage: "../../../assets/images/blog/chatgpt-codex-shared-usage-allowance-cover.jpg"
---

![ChatGPT 手机 App 深色界面](../../../assets/images/blog/chatgpt-codex-shared-usage-allowance-cover.jpg)

*ChatGPT 手机 App——现在已经没有单独的 Chat 和 Work 标签页了。图片：Digital Trends，经 Yahoo News，2026-12-17。*

OpenAI 在 12 月中旬悄悄改了两件事。看得见的那件：独立的 **Chat** 和 **Work** 标签页没了，Work 的 Agent 工具——建网站、做幻灯片、改云端文件、操作内置浏览器——全部搬进了同一个聊天框。会体现在账单上的那件：**ChatGPT 和 Codex 现在共用同一份包含额度**。细节来自 OpenAI 帮助中心文章《Bringing Chat and Work together in ChatGPT》（2026-12-18 更新）和 2026 年 12 月 15 日的 release notes。

## 具体变了什么

| 方面 | 现在的规则 |
|---|---|
| 界面 | 一个对话窗口。Chat 和 Work 标签页移除；Work 的工具（幻灯片、网站、云端文件、浏览器操作）在中等及以上推理档位解锁 |
| 起始档位 | 不再一上来选推理档。对话默认从 **Instant** 开始，ChatGPT 自行切到更高推理，或者先给你建议 |
| 适用范围 | Pro 和 Business，Enterprise 工作区 beta，正在向 Plus 推送。**Codex 在桌面端仍是独立入口** |
| 关闭自动切换 | 设置 → 通用 → 关掉 **Higher Intelligence**。Chat 和 Work 仍然合并，只是 ChatGPT 改成先建议再执行 |
| 用量 | ChatGPT 和 Codex 共用一份包含额度：Pro、符合条件的自助 Business 工作区的 Standard/Premium 席位，以及开启共享额度的 Plus 账号 |

## Plus 和 Pro 上的模型滑杆

在模型选择里选 **Default**，滑杆把两个模型串在一起：

- **Plus**：GPT-6.2 Sol 提供 Instant / Medium / High；GPT-6.3 Astra 提供 Light / Medium。
- **Pro**：在上面基础上多一档 GPT-6.3 Astra **Pro**——这一档在 Codex 里叫 **Ultra**。
- Business 的选项随工作区设置浮动。如果需要在 Sol 上用 Fast 或 Ultrafast，`GPT-6.2 Sol Work` 还留在「Older models」里。

## 哪些行为扣共享额度

帮助中心列得很细：

| 行为 | 是否扣共享额度 |
|---|---|
| Instant 上的文字对话（含联网搜索、问上传的文件、跑 Python） | 不扣。无限量（受防滥用条款约束） |
| 更高推理档位或高级模型 | 扣 |
| Voice 语音 | 扣 |
| 生成图片 | 扣 |
| Deep research 报告 | 扣——即使在 Instant 上发起也可能走共享额度 |
| 你的 dot 执行的任务 | 暂时不扣；除非它把任务放进 ChatGPT 或 Codex 里跑 |
| Codex 的活动 | 扣 |

用量按 token 计。重置周期按套餐不同：**Plus 和 Business Standard** 同时有 5 小时上限和每周上限，两个周期都得有余量；**Pro 和 Business Premium** 只有每周上限。随时在 **设置 → 用量（Settings → Usage）** 看剩余百分比和重置时间——这个百分比并不对应固定的图片数或消息数。

## 额度用完之后

Instant 聊天还能继续。想再用更高推理、GPT-6.3 Astra 这类高级模型或 Codex，只能等重置；Plus 和 Pro 可以升级套餐，或在符合条件的功能上购买个人额度。Business 用户要找工作区管理员确认消费上限和工作区额度余额。已购额度的消费记录在 Codex 桌面端：设置 → Usage & billing → Analytics。

## 写代码的人要关心什么

API 没有变化。API Key 依然按 token 从独立余额扣费，OpenAI 文档和之前的[《Codex API Key 还是 ChatGPT 订阅》](/blog/posts/zh/codex-api-key-vs-subscription/)都讲过。变的是**订阅**这条路径：用 ChatGPT 登录态跑 Codex，重度写一天代码，消耗的是和生图、Voice、Deep research 同一个池子——而且其它体验在合并，Codex 反而仍是独立 App。

三个实际做法：

- **先看设置 → 用量，再怪 Codex。** 用 Astra 高推理跑长时间的 Agent 会话，是这份额度里最贵的一项。
- **日常聊天留在 Instant。** Instant 的文字对话仍然无限，什么问题都强行拉高推理才是烧额度的元凶。
- **想把代码消耗隔开就换 API Key。** 在 [Poixe AI](/blog/posts/zh/chatgpt-api-key-how-to-get/) 上，同一个 GPT-6 系列按官方价 8.0 折计费，预付余额 5 美元起充，不和 Voice、图片共享额度池。

## 参考来源

- Bringing Chat and Work together in ChatGPT：https://help.openai.com/en/articles/20001733-bringing-chat-and-work-together-in-chatgpt
- ChatGPT rate card for Plus, Pro and Business：https://help.openai.com/en/articles/12642688-using-credits-for-flexible-usage-in-chatgpt-personal-plans
- OpenAI release notes（2026-12-15）：https://openai.com/products/release-notes
- Codex 定价与套餐额度：https://learn.chatgpt.com/docs/pricing
- Digital Trends / Yahoo 报道（2026-12-17）：https://tech.yahoo.com/ai/chatgpt/articles/chatgpt-combining-chat-won-t-192921730.html
- Poixe AI 价格页与模型列表：https://poixe.com/pricing · https://api.poixe.com/v1/models（2026-12-18）
