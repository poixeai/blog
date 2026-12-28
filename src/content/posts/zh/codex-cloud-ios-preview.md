---
title: "Codex Cloud 现在能直接预览 iPhone/iPad App：哪些能用、哪些还得靠 Mac 和 Xcode"
pubDatetime: 2026-12-28T22:13:00Z
modDatetime: 2026-12-28T22:13:00Z
description: "2026 年 12 月 28 日 OpenAI 给 Codex Cloud 加了 iPhone/iPad 应用实时预览：哪些套餐能用、手机上怎么开私有链接预览，以及仍然绕不开 Mac 和 Xcode 的部分。"
tags: [codex, openai, coding-agents]
draft: false
ogImage: "../../../assets/images/blog/codex-cloud-ios-preview-cover.jpg"
---

![Codex Cloud 对话：输入「Add backflips to my iOS game」，修改 Tricks.swift，然后回复已加按钮](../../../assets/images/blog/codex-cloud-ios-preview-cover.jpg)

*OpenAI 官方演示（2026-12-28）：一句提示词、一个被改的 Swift 文件、一句回复。来源：@OpenAIDevs 演示视频。*

现在可以在 Codex 里直接描述一个 iOS 应用，在对话旁边看它跑起来，然后接着说「这里改一下」——不用装 Xcode。OpenAI 开发者账号 12 月 28 日宣布 Codex Cloud 支持 iPhone 和 iPad 应用实时预览，帮助中心页面当天同步更新。

这个功能比标题看起来更小，但对手边只有手机、想做原型的人来说确实挺实用。下面是目前能用的部分和边界。

## 官方到底加了什么

在 Codex 的云端任务里描述你要做的 App，让 Codex 给你预览。预览会渲染在浏览器里、贴在对话旁边，你点点控件，再用自然语言说改什么。OpenAI 公开的演示里，用户在名为 `powderline-ios` 的项目里选了 `GPT-6.3 Astra Medium` 模型，输入「Add backflips to my iOS game」，Codex 改了 `Tricks.swift`（+7 −1 行），并回了一句「I added a button! Tap Flip in midair.」

任务跑在 OpenAI 自己的机器上，所以电脑睡眠时它还在干活。云端环境（仓库、依赖、工具、凭据）在桌面端或网页端创建并发布一次，之后手机上复用。

## 哪些套餐能用

- **ChatGPT Plus、Pro 或 Business**，且需要有 Codex Cloud 权限。Free 不在名单里。
- 企业工作区里，管理员还能额外控制是否开放 Codex Cloud。你是工作区 owner 也不能越过套餐限制。
- 手机上的预览是对话里的一条**私有链接**，必须用拥有这个云端环境的账号登录后才能打开。

看不到云端控件时，帮助中心给的第一条排查建议很朴素但通常是对的：先确认登录的是对的账号和工作区，再确认套餐确实带 Codex Cloud。

## 这个预览是什么，不是什么

![实时预览在手机外框里跑：一个带 FLIP 按钮的滑雪游戏](../../../assets/images/blog/codex-cloud-ios-preview-2.jpg)

*预览在手机框里运行。它是浏览器渲染的 SwiftUI 应用，不是装到设备上的 App。*

它是浏览器预览，不是模拟器会话。9to5Mac 报道说预览只支持 SwiftUI 的一个子集——够做原型和界面迭代，但别指望它和真机编译结果完全一致。OpenAI 帮助中心写得很直接：打开预览链接不会安装 App，要构建、签名、安装原生包，仍然需要一台装了 Xcode 的 Mac。

几个规划前就该知道的限制：

- 不支持 Android 和 Apple Watch 预览。宣布帖下面有人问 Android，OpenAI 的 Codex 工程师回了「Coming soon!」。
- 导出到 TestFlight、上传 App Store、把 Xcode 工程交给你，这些在同一个帖子里都是「之后很快会有」，现在没有。
- 预览绑定在创建它的那个任务里。新建任务会开独立工作区，未提交的改动不会跟着走，换任务前记得 commit。
- 按帮助中心说明，保存下来的虚拟机状态在最后一次开始或恢复任务后可恢复**最多 7 天**。这个窗口说的是 VM 状态，不是对话历史。

## 怎么试

1. 在桌面端或网页端打开 Codex，选 **Work in > Cloud**，挑一个环境或先发布一个，然后发任务，例如「用 SwiftUI 做一个两屏的待办 App，并给我看预览」。
2. 预览出现在对话里后，直接在那儿操作。
3. 想在手机上玩：打开 ChatGPT App 里的 Codex，选同一个云端环境，继续这个任务，用同一个账号登录后打开私有的预览链接。

顺带的过渡期说明：Code Review、Security Review 以及现有的 Linear、GitHub 集成流程在过渡期仍跑在 Codex Cloud (Legacy) 上；迁移旧环境需要你自己发起，迁移不会改动原环境。

## 如果你用的是 API Key 而不是 ChatGPT 套餐

Codex Cloud 是 ChatGPT 套餐产品。自己配置的 Codex CLI 只认你给的端点和 Key：改 base URL 和密钥，从模型目录里选一个模型 ID，就绕开了套餐门槛。写稿时查了一个这类网关——Poixe AI 的 `/v1/models` 返回 188 个模型 ID，按官方价 8 折计费、$5 起充。但预览是另一回事：没有中转商会卖你 OpenAI 托管的 Mac 和 Xcode，所以「不用 Xcode」这部分只能靠 ChatGPT 套餐。

顺便说清楚：要在真机上构建、签名、安装，目前没人能绕开 macOS。Codex Cloud 的预览把「有个想法」到「能点的原型」之间的距离缩短了，最后那一公里还没被抹掉。

## 参考来源

- [OpenAI Developers 在 X 上的宣布帖，2026-12-28](https://x.com/OpenAIDevs/status/2137619257206976604)
- [OpenAI 帮助中心：Using Codex Cloud](https://help.openai.com/en/articles/20001545-using-codex-cloud)
- [OpenAI Codex Cloud 文档](https://learn.chatgpt.com/docs/cloud)
- [9to5Mac：Codex Cloud lets you preview iPhone apps without a Mac](https://9to5mac.com/2026/12/28/codex-cloud-iphone-ipad-app-previews/)
- [Poixe AI 模型价格页](https://poixe.com/pricing)
