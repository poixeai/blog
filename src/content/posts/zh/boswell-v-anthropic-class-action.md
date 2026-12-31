---
title: "Boswell 诉 Anthropic 集体诉讼：Claude Desktop 的 Umber Finch 检测被原告称为「间谍软件」，11 项指控、两个全国性集体（案号 3:26-cv-17205）"
pubDatetime: 2026-12-31T11:25:00Z
modDatetime: 2026-12-31T11:25:00Z
description: "12 月 30 日，德州 Claude Pro 用户 Ryan Boswell 与密歇根 Max 20x/Ultra 用户 James Downey 在加州北区联邦法院起诉 Anthropic，指控 Claude Desktop 里 12 月 15–27 日跑的 Umber Finch 设备指纹程序未经用户同意。起诉状 56 页、11 项加州/德州/密歇根州指控，提出 Installation Class 和 Inspection Class 两个全国性集体。"
tags: [anthropic, claude, lawsuit, privacy]
draft: false
ogImage: "../../../assets/images/blog/boswell-v-anthropic-cover.png"
---

![Boswell 诉 Anthropic 集体诉讼起诉状第 1 页：案号 3:26-cv-17205，Doc 1，2026 年 12 月 30 日提交，共 56 页，列有 11 项诉因与陪审团审判请求](../../../assets/images/blog/boswell-v-anthropic-cover.png)

*起诉状第 1 页：Case 3:26-cv-17205，Doc 1，Filed 12/30/26，共 56 页，加州北区联邦法院旧金山分庭。来源：Hall Attorneys。*

Anthropic 在帮助中心发文说正在移除 Claude Desktop 里一项「防欺诈检测」的两天后，针对同一个程序的集体诉讼递到了旧金山的联邦法院。**Boswell et al. v. Anthropic, PBC**，案号 **3:26-cv-17205**，2026 年 12 月 30 日提交至美国加州北区联邦地区法院。起诉状 56 页，案卷号 ECF No. 1，署名律师为 Cutter Law 的 Margot P. Cutter 和 Hall Attorneys 的 Nicholas Andrew Hall（pro hac vice forthcoming）。

## 谁在起诉，告的是什么

原告是两位付费的个人订阅用户。

- **Ryan Boswell**：住在德州 Colleyville，买了 Claude Pro，在德州的 Windows 电脑上用 Claude Desktop。起诉状特意写到，他 2026 年 12 月 19 日的账单日正好落在检测开始后的第四天。
- **James Downey**：住在密歇根 Flat Rock。订阅 Claude Max 20x，每月 200 美元，保留了 2026 年 3 月到 11 月共 9 张收据、合计 1,800 美元，后来转到 Ultra 套餐。知道检测的事之后，他取消了订阅并删掉了 App。

两人都表示从未同意过指纹采集，也没同意把对话或编码会话用于模型训练；Downey 说训练开关关掉后反复被发现又被打开。起诉状的核心指控是：Anthropic 通过**例行更新**分发 Umber Finch 这个组件、更新日志里只字未提；程序运行时是**向 Anthropic 自己的服务器要许可**，不是问用户；用户没有任何设置可以拒绝；Anthropic 给了用户一个「模型训练」开关，却把「指纹检测」的开关留在自己手里。第 5 段原话是 「Plaintiffs call this spyware because Anthropic buried a reporting program inside a trusted application」（原告称之为间谍软件，因为 Anthropic 把一个回传程序埋进了受信任的应用里）。

![起诉状第 3 页第 5–11 段：原告称该程序为间谍软件，并解释 Anthropic 为什么选择不告诉用户](../../../assets/images/blog/boswell-v-anthropic-2.png)

*起诉状第 3 页，第 5–11 段：「间谍软件」的指控，以及原告对 Anthropic 为何保持沉默的推断。来源：Hall Attorneys。*

## 11 项诉因

起诉状封面列出的指控：

1. 侵扰安宁（加州）
2. 侵犯宪法隐私权（加州）
3. 计算机数据访问与欺诈（加州）
4. 违反诚信与公平交易默示条款
5. 欺诈性隐瞒
6. 不正当竞争
7. 准合同返还
8. 侵扰安宁（德州）
9. 有害计算机访问（德州）
10. 侵扰安宁（密歇根州）
11. 违反密歇根州消费者保护法

并要求**陪审团审判**。

## 两个拟议的全国性集体

起诉状把「检测期」定义为 2026 年 12 月 15 日至 27 日（含首尾），「个人套餐」指 Anthropic 个人消费者条款下的 Free、Pro、Max、Ultra 账号。之后划了两个主集体：

| 集体 | 覆盖谁 |
|---|---|
| Installation Class | 检测期内在美国境内自购或租用的电脑上装了受影响 Claude Desktop 版本、使用付费个人套餐，并因此减少付费使用或花了钱去核实、处理、卸载的人 |
| Inspection Class | 检测期内在美国境内电脑上用个人套餐，Umber Finch 实际取得了一个机器标识符**加上**至少一项「配置事实」的人 |
| Reporting Subclass | Inspection Class 中 Anthropic 已收到报告的成员 |
| 德州 / 密歇根子集体 | 上述集体中居住在德州、密歇根的人 |

起诉状列出的「配置事实」包括：杀毒软件状态、磁盘加密、是否用 VPN 或代理、是否远程访问、是否受雇主或学校管理，以及是否存在某种用于伪装设备的工具。它还特意写明：检测到某项设置为**关闭**、或某个工具不存在，同样是对这台电脑的观察；只有「请求开始检查」的记录不算。

## 诉讼请求

除了实际损失、补偿性损失、惩罚性赔偿、返还和律师费，起诉状还请求法院下令：

- 禁止 Anthropic 用这些信息关联账号、给用户或设备分类、或限制访问；
- 要求它找出并更正由这次检测得出的持续分类；
- 按证据保全义务封存相关记录，并在义务结束后核实删除；
- 今后若要做同类检测，必须提前说明要看什么、怎么用结果、并取得**单独的、知情的同意**；拒绝必须被尊重，不能把继续使用、一次更新或一个无关的隐私设置当成同意。

## Anthropic 这边的说法

起诉状大量引用了 Anthropic 12 月 29 日那篇帮助中心文章。Anthropic 说检测 12 月 15 日至 27 日在 Claude Desktop 上运行，覆盖使用该 App 的 Free/Pro/Max/Ultra 账号**不到 10%**，从未在 Team、Enterprise、API 账号和终端里的 Claude Code 上运行，也没有读取对话、文档或用户输入的内容。它列出的采集项是：机器 ID、硬件序列号、TPM 安全芯片公钥等设备标识（在电脑上先哈希再上报）；处理器、内存、显卡、磁盘型号；系统版本、磁盘加密、杀毒状态；连接类型含是否走 VPN 或代理；时区、语言、国家；以及电脑是否被远程托管。Anthropic 还承认这段代码「比检测所需要的更宽」、可能允许访问它并未收集的数据，正在删除已收集数据，修复版本为 Claude Desktop 20.3155.2（stable）、20.9373.0（latest 通道）或 19.39161.8（staggered）；iOS 和 Android App 里的类似代码也已关闭。

这些目前都还不是法院认定。起诉状只是指控，集体尚未获认证，原告律所自己的页面上也写着这句免责。截至 12 月 31 日，律所公布的案卷页上只有这一份起诉状。

## 只用 API 的人要关心什么

Anthropic 那句「**从未在 API 账号上运行**」值得开发者多读一遍。如果你通过 API 网关调用 Claude 模型——比如 Poixe AI 上的 `claude-opus-5-6`、`claude-sonnet-5-6`、`claude-haiku-5-5` 等 `claude-*` 模型，走 `https://api.poixe.com` 的 Anthropic Messages 端点——Umber Finch 是 Claude Desktop 消费端 App 的问题，不在你的 API 调用链路上。桌面端用户的实际动作还是：把 App 更新掉，让那段失效代码从设备上移除（Linux 用 apt 装的话执行 `sudo apt update && sudo apt upgrade`）；如果你在 12 月 15 日至 27 日期间付费买过个人套餐、怀疑被抽中，把收据、版本号、和 Anthropic 的往来信息留好。律所自己的提示也写了：第一次咨询别发密码、登录码、API Key、私聊内容或日志文件。

## 参考来源

- Hall Attorneys，[Anthropic Claude Desktop Privacy Class Action Complaint](https://www.hallattorneys.com/dockets/anthropic)（N.D. Cal. No. 3:26-cv-17205，ECF No. 1，2026-12-30 提交）
- Hall Attorneys，[Boswell et al. v. Anthropic, PBC — 立案公告](https://www.hallattorneys.com/news/anthropic-class-action)（2026-12-30）
- [起诉状 PDF，56 页](https://www.hallattorneys.com/dockets/anthropic/01-complaint.pdf)（2026-12-30 提交）
- Anthropic，[Removing a fraud prevention test from Claude](https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude)（Claude 帮助中心，更新于 2026-12-29）
- Poixe AI，[`/v1/models`](https://api.poixe.com/v1/models)（Claude 模型 ID 核对于 2026-12-31）
