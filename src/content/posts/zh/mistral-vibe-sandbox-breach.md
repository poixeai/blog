---
title: "Mistral Vibe 沙箱在 11 月 3-4 日被入侵：用户 50 天后才收到邮件，现在该换哪些密钥"
pubDatetime: 2026-12-28T07:25:00Z
modDatetime: 2026-12-28T07:25:00Z
description: "Mistral 12 月 24 日给部分 Vibe 用户发邮件：一名身份不明的第三方访问了 11 月 3-4 日创建的 Vibe Code / Vibe Work 云沙箱，距事发已 50 天。GitHub 源码、上传的文件、会话记录，以及沙箱里任何 API Key 和令牌都可能被复制，而 Mistral 承认无法确认到底被拿走了什么。该轮换什么、撤销 GitHub App 授权到底管什么、以及怎么让下一次沙箱里的中转密钥不值钱。"
tags: [mistral, vibe, security, api-keys, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/mistral-vibe-sandbox-breach-cover.png"
---

![Cyberattaque.org：《Cyberattaque : Mistral AI confirme une intrusion dans Vibe》，2026 年 12 月 27 日](../../../assets/images/blog/mistral-vibe-sandbox-breach-cover.png)

*拿到那封客户邮件的 Cyberattaque.org 于 2026 年 12 月 27 日发布，标题意为「网络攻击：Mistral AI 确认 Vibe 遭入侵」。*

如果你在 **2026 年 11 月 3 日至 4 日**用过云端的 **Mistral Vibe Code** 或 **Vibe Work**，请认为那个沙箱里当时放着的所有东西都已经不安全。Mistral 在 **12 月 24 日**给受影响用户发了邮件（法语和英语两版），距离事发 50 天，邮件里写：内部调查「刚刚确认一名身份不明的第三方未经授权访问了 11 月 3 日和 4 日创建的有限数量 Vibe 沙箱」。

这封邮件由 Fuites Infos 公布、Cyberattaque.org 于 12 月 27 日拿到副本，同日 AFP 经彭博社和《解放报》向 Mistral 求证，公司确认：入侵**在数小时内被封堵**，被盗的系统凭据已吊销，所有受影响的沙箱环境已下线。但它没有发布公开公告。

## 时间线

| 时间 | 发生了什么 |
|---|---|
| 2026 年 11 月 3-4 日 | 一批 Vibe Code、Vibe Work 云沙箱被创建并在运行 |
| 数小时内（Mistral 说法） | 入侵被封堵、被盗系统凭据被吊销、受影响环境下线 |
| 2026 年 12 月 24 日 | Mistral 给受影响用户发邮件（法语、英语）；公司称无法确认每个沙箱里有什么 |
| 2026 年 12 月 27 日 | Fuites Infos 公布邮件截图；Cyberattaque.org 报道；AFP／彭博社、《解放报》刊出 Mistral 确认 |

从沙箱创建到通知，隔了 50 到 51 天。Mistral 说 11 月 3-4 日之前或之后创建的沙箱不受影响，**11 月 4 日之后**提交给 Vibe 的内容也不受影响。但它没说**什么时候**发现的入侵、多少用户和企业受影响、攻击者是谁、被拿走多少数据、也没有说入侵手法。邮件没有写地域限制；西班牙出现本地报道，也有用户在 Reddit 贴出通知。

## 可能泄露了什么

Mistral 的通知列了五类，「取决于用法和配置」：

- 沙箱克隆过的 GitHub 仓库里的**源代码**；
- 上传到 Vibe 的**文件和文档**；
- Vibe 会话的**内容和历史记录**；
- 这些对话里的**个人或工作信息**；
- 存在沙箱里的**凭据、API Key、身份令牌**和其他密钥。

邮件明确说「盗窃」本身尚未被确认：*「我们无法确切确认每个沙箱当时有哪些数据，也无法确认实际被复制了什么。」* 谁收到通知，谁就得自己做盘点。

## 「那只是一个虚拟机」为什么是错的反应

Mistral 自己的 Vibe Code Web 文档写了沙箱里有什么。每个会话开一个隔离的、单租户的云沙箱：一个受限的 shell、一条网络出口策略，以及**通过 Mistral GitHub App 的用户访问令牌**访问项目选中仓库的权限——足以替你克隆、建分支、提交、推送和开 PR。文档列了 Agent 能做的事：在沙箱里跑 shell 命令、跑测试和构建、提交并推送、开 PR。不能做的事：访问你的本地机器、碰未授权的仓库、绕过分支保护。这些限制里没有任何一条能阻止一个拿到 shell 的第三方去读 Agent 被要求使用的 `.env` 文件。

![ActuIA：《Mistral AI warns some Vibe users of an intrusion in early November》，Stephane Nachez，2026 年 12 月 27 日](../../../assets/images/blog/mistral-vibe-sandbox-breach-2.png)

*ActuIA 12 月 27 日的英文报道：代码、文件和密码可能被复制，「但公司无法说清是哪些」。*

## 如果你用过那两天的沙箱

1. **把所有可能的密钥换掉。** 模型 API Key、云厂商密钥、数据库连接串、webhook、bot token。轮换很便宜；几周后才发现旧 Key 还能用，就很贵了。
2. **撤销 GitHub 授权。** Mistral 文档给的入口是 `github.com/settings/installations`（仓库访问）和 `github.com/settings/applications`（账号授权）。但注意文档里那句原话的效果：撤销只阻止**新的** Vibe Code Web 会话访问仓库——**已经推送的分支、提交和 PR 仍然留在 GitHub 上**。所以还得审计：在授权过的仓库上跑 `git log --since=2026-11-03 --format='%h %an %s'`，再看看 11 月初前后新建的分支或 PR。
3. **查你没有预期到的用量。** 厂商日志、账单条目、新出现的 API Key、新会话。Mistral 说入侵数小时内被封堵，但被偷的令牌不一定非要在沙箱里用。
4. **翻一遍会话历史里贴过的密钥。** 在 Vibe 对话里贴过的 API Key 会进会话记录，而会话记录正是 Mistral 说可能被复制的类别之一。

## 更大的背景

Cyberattaque.org 把这件事放进 Wiz 称之为「**Black October**」的一波攻击里看：10 月至 11 月，**Railway**、**Trigger.dev** 被攻破，**Fireworks AI** 的事件还波及了 **Notion** 和 **Cursor**。目前没有技术证据把 Mistral 的入侵和这些事件联系起来。反复出现的模式很没意思：编程 Agent 在临时环境里拿着长期有效的凭据，而一旦别人进了这个环境，它就不「临时」了。

Mistral 在 12 月 24 日让用户替换受影响工作区里可能存在的密码和密钥，并留意账号异常活动。按法国 GDPR 的算法，合规时钟从控制者「知悉」泄露之日起算——所以那个缺失的「发现日期」比事发日期更要紧。

## 所以呢

如果你要让 Agent 拿着真实凭据干活，就把这件事最明显的结论做掉：**给沙箱一把「被偷了也不值钱」的 Key。** 在 Poixe AI 上，每个 API 令牌都能单独设过期时间、USD 授权额度、速率上限和允许调用的模型范围——一个沙箱或一个客户端建一个令牌，过期时间设成几天而不是几个月，任务结束就删掉。日志按令牌名记录，但要注意 Poixe 的日志只滚动保留**最近 3 天**，需要留档的请当场截图或导出。Poixe 上 188 个模型 ID 按官方价 **8.0 折**计费、$5 起充，OpenAI 兼容入口是 `https://api.poixe.com/v1`（Anthropic Messages 入口是 `https://api.poixe.com`，不带 `/v1`）。

一个被入侵、但里面只有 5 美元、3 天有效期令牌的沙箱，是麻烦；一个被入侵、里面躺着无限额、永不过期的 Key 的沙箱，是事故。

## 参考来源

- [Cyberattaque : Mistral AI confirme une intrusion dans Vibe — Cyberattaque.org，2026 年 12 月 27 日](https://www.cyberattaque.org/cyberattaque-mistral-ai-confirme-une-intrusion-dans-vibe/)
- [Mistral AI warns some Vibe users of an intrusion in early November — ActuIA，2026 年 12 月 27 日](https://www.actuia.com/en/news/mistral-ai-warns-some-vibe-users-of-an-intrusion-in-early-november/)
- [France's Mistral AI says it was hit by cyberattack in November — 彭博社，2026 年 12 月 27 日](https://www.bloomberg.com/news/articles/2026-12-27/france-s-mistral-ai-suffered-cyberattack-in-november-afp-says)
- [Mistral AI confirms security breach in Vibe sandboxes — Gadgets Now，2026 年 12 月 27 日](https://gadgetsnow.indiatimes.com/tech-news/mistral-ai-confirms-security-breach-in-vibe-sandboxes-tells-users-to-change-keys-and-passwords/articleshow/137097688.cms)
- [Vibe Code Web：GitHub repositories and permissions — Mistral 文档](https://docs.mistral.ai/vibe/code/web/github-repositories-permissions)
- [Vibe Code Web：Sandbox environment — Mistral 文档](https://docs.mistral.ai/vibe/code/web/sandbox-environment)
- [创建令牌（过期时间、授权额度、速率/模型限制）— Poixe AI 文档](https://docs.poixe.com/cn/docs/dashboard/create-tokens) · [查看日志（保留 3 天）](https://docs.poixe.com/cn/docs/dashboard/logs)
- [Poixe AI 价格](https://poixe.com/pricing)
