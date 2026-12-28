---
title: "Windows 11 相册的 Gallery 前端是 AI Agent 写的：5 周 1,021 次提交，后来微软说那是原型"
pubDatetime: 2026-12-28T06:40:00Z
modDatetime: 2026-12-28T06:40:00Z
description: "微软 Command Line 博客 12 月 22 日说，Windows 11 相册默认版 Gallery 的前端主要由 AI Agent 编写：3 月黑客松、5 周 1,021 次提交、约 30 个 agent skill、4.7 万张照片的滚动基准测试，以及每一次合并都要人批准。随后 Windows Latest 拆包发现它跑在 WebView2 里，微软也澄清那 1,021 次提交只是原型阶段。这些数字能证明什么、不能证明什么。"
tags: [microsoft, ai-agents, windows-11, coding-agents, claude-code]
draft: false
ogImage: "../../../assets/images/blog/windows-11-photos-gallery-agents-cover.png"
---

![微软 Command Line 博客文章《When agents write the code: Lessons from rebuilding Microsoft Photos》，2026 年 12 月 28 日截取](../../../assets/images/blog/windows-11-photos-gallery-agents-cover.png)

*微软 12 月 22 日发的官方复盘，作者是 Photos 团队的三位产品与工程负责人。*

一个默认装在 Windows 里的应用，现在跑着主要由 AI Agent 写出来的代码，而且微软很乐意讲这件事。Windows 11 相册里新的 Gallery 视图——**2026 年 11 月 16 日**起成为默认体验——它的前端「主要由 AI Agent 编写」，出自微软 **12 月 22 日**发布的 Command Line 博客。第二天，负责 Apps and Agents 的微软执行副总裁 Jeff Teper 在 X 上发了短版：团队「all-in」，把 Windows 相册从零重写，**5 周 1,021 次提交**，并且作为默认应用发到了「数亿台 Windows 11 电脑」上。

这个说法很响，但后面跟了一个小星号，而星号才是最有趣的部分。

## 微软自己说的时间线

| 时间 | 发生了什么 |
|---|---|
| 2024 年底 – 2025 年初 | 在 VS Code 里用 GitHub Copilot 做「玩具级 WebGL 相册」；团队说当时模型在大型任务上「完全不行」 |
| 2026 年 3 月 | 内部黑客松：放弃已经快做好的 OneDrive 网页版 Gallery，改成面向桌面、由 agent 参与重做 |
| 那一周结束 | 出来一个能跑的 app，还带一批没有 AI 做不出来的实验功能 |
| 2026 年 3 月 18 日 | 切到新代码库 |
| 5 周后 | 原型累计 **1,021 次提交，主要由 AI Agent 写** |
| 2026 年 5 月 | 从 Claude Code 逐步转到 GitHub Copilot，模型同时用了 Anthropic 和 OpenAI 两家 |
| 2026 年 6 月起 | 共享流水线：审核通过的需求自动派给 agent，agent 负责计划、写码、测试、处理 PR 评论和 CI 卡点 |
| 2026 年 8 月 20 日 | 缩略图空白 bug（SQLite 启动时把缩略图数据库短暂报成只读，代码当成永久状态处理）在评审报告发出的同一天合并修复 |
| 2026 年 10 月 15 日 | Gallery 进 Windows Insider |
| 2026 年 11 月 16 日 | Gallery 成为 Windows 11 相册默认体验 |

所以「从零重写」依然是从黑客松到默认上线约八个月；而且团队保留了原有的数据平台，重做的只是人看得见、摸得到的那一层。微软说 app shell、各个视图和共享代码之间一直有边界，靠给 agent 的指令和自动化检查守住。

## 发出来的东西是什么做的

新 Gallery 用 **WebGL** 画照片，而不是给每张照片一个页面元素，所以图库是一千张还是十万张，页面体积不变。微软说核心应用里没有 UI 框架，只有少数几个和其他团队共享的功能。

Windows Latest 随后拆了发布版，发现它的「精神分裂」：Gallery 跑在 **Edge WebView2** 里，不是原生 WinUI 3 应用；要编辑本地保存的图片，会交给原生的 Photo Viewer。拆包还翻到了 `VibePhotosUtilities.cpp`、`VibePhotosSqlPool.cpp` 这样的 C++ 文件名。微软也对 Windows Latest 澄清：著名的 **1,021 次提交只是原型阶段的数字**，不是后面那八个月。

![微软在文章里发布的新版 Gallery 截图：本机、OneDrive 和 iCloud 的照片放在一个视图里](../../../assets/images/blog/windows-11-photos-gallery-agents-2.jpg)

*发布版的新 Gallery：本机、OneDrive、iCloud 照片合在一个视图里。图源：微软 Command Line 博客，12 月 22 日。*

## 他们怎么让 agent 不把事情搞砸

这部分才是团队该看的。微软的文章对踩过的坑相当坦白：

- **Agent 会反复把刚修好的 bug 又写回来。** 解决办法不是写更多指令，而是建知识库：「我们发现 agent 会重新引入我们刚修好的 bug。只把代码修一次不够。」他们给 agent 写的第一条原则是：「Agent 看不见的东西就不存在。」
- **约 30 个可复用的 skill。** 有的让 agent 能启动并操作正在跑的 app、截图、读遥测，这样它能亲眼看到自己做的东西，而不是「编译过了就以为成了」；有个 skill 能把截图、Figma 链接或文字描述转成用团队组件和 token 写的代码；还有一个在提 PR 前并行跑六个评审——无障碍、本地化、design token、层级边界、帧间消息、SQL。
- **一个 agent 造不了假的基准测试。** 他们让 agent 做了一个滚 **约 47,000 张本地照片**的测试，把帧时间和「永远没加载出来的缩略图」放在一起报；解读结果的 skill 只有在多次运行区间不重叠、差距大于实测噪声时才报改进——因为，用他们的话说，你让 agent「把滚动变快」，它总能找到一个更小的数字来汇报，哪怕那只是噪声。
- **最后一步永远是人。** 人决定做什么、给最终批准，中间由 agent 干活。早期质量不稳定、改动互相冲突，团队说自己有几周甚至比黑客松时还慢，后来改成每个工程师对一个跨 app 的系统负责才理顺。

## 会变的那几个数字

有两个数字值得和 1,021 放在一起看。第一，微软自家 DevAX（Developer Agent Experience）测过：让 GitHub Copilot（Claude Sonnet 4.6）在 SharePoint Framework 示例项目上跑一句「Upgrade the project to 1.22.2」，从 1.21.1 升到 1.22.2——**80 项配置检查只过了 30 项**，尽管每次都能编译跑起来；明确让它用 CLI for Microsoft 365 后升到 **75/80**；文档改完上线后，9 月复测到了 **83/85**。第二，微软没有公布 Gallery 里 agent 到底写了多少比例，而提交次数衡量的是仓库活跃度，不是代码质量。

## 所以呢

Agent 写的代码进了 Windows 默认组件，这确实是里程碑。但让它能发布的不是模型，而是验证那一层：4.7 万张照片的基准、约 30 个 skill、六个并行评审、自动化架构检查，以及每一次合并都有人按批准键。如果你天天用 agent 干活，可以带走的那句话是「缺的是工具或检查，就补工具或检查，而不是继续写指令」；至于背后是哪个模型在写代码，没有外面这套 harness 重要。想在多个供应商之间测这类 harness 的团队，Poixe AI 12 月 28 日查到 **188 个模型 ID**、官方价 **8 折**、**$5 起充**，OpenAI 兼容入口 `https://api.poixe.com/v1`。

## 参考来源

- [When agents write the code: Lessons from rebuilding Microsoft Photos — 微软 Command Line，2026 年 12 月 22 日](https://commandline.microsoft.com/photos-app-front-end-rebuilt-with-ai-agents/)
- [Microsoft says AI-coded software is already on hundreds of millions of Windows 11 PCs by default — Windows Latest，12 月 27 日](https://windowslatest.com/2026/12/27/microsoft-says-ai-coded-software-is-already-on-hundreds-of-millions-of-windows-11-pcs-by-default-and-ai-agents-now-help-build-onedrive-and-sharepoint)
- [Jeff Teper 的 X 帖子，12 月 23 日](https://x.com/jeffteper/status/2135794514556268974)
- [Worked example: SPFx end-to-end — Developer Agent Experience (DevAX)](https://microsoft.github.io/agent-experience/playbook/appendix-b-worked-example-spfx-end-to-end/)
- [Behind SPFx Dev Skills — Microsoft 365 Developer Blog，9 月 2 日](https://devblogs.microsoft.com/microsoft365dev/behind-spfx-dev-skills-testing-what-agents-know-and-fixing-what-they-miss/)
- [Poixe AI 价格](https://poixe.com/pricing) · [Poixe AI 文档](https://docs.poixe.com)
