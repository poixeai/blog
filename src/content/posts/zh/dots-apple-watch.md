---
title: "ChatGPT 上 Apple Watch 了：只能跟 dots 聊，watchOS 26 起，免费版用不了（2026 年 12 月）"
pubDatetime: 2026-12-18T14:05:00Z
modDatetime: 2026-12-18T14:05:00Z
description: "OpenAI 12 月 18 日推送首个 Apple Watch App，但只服务于 dots：能看消息、语音通话，没有普通 ChatGPT 对话。谁能用、怎么装、哪些情况登不上。"
tags: [openai, dots, apple-watch, chatgpt]
draft: false
ogImage: "../../../assets/images/blog/dots-apple-watch-cover.jpg"
---

![OpenAI 12 月 2 日 dots 公告的官方配图](../../../assets/images/blog/dots-apple-watch-cover.jpg)

*OpenAI 给 dots 画的官方宣传图。dots 是它的常驻助手，现在有了独立的 Apple Watch App。来源：openai.com/index/bringing-dots-to-more-people-in-chatgpt/（2026 年 12 月 2 日）。*

OpenAI 在 2026 年 12 月 18 日开始推送 **ChatGPT 的 Apple Watch App**，但它不是把完整的 ChatGPT 搬到手表上——手表上根本没有普通的 ChatGPT 对话。这个 App 只为一件事存在：你的 **dot**，也就是 OpenAI 12 月 2 日刚推向全球 Plus 用户的常驻代理。下面说清楚它能干什么、谁能登录、哪里会碰壁。

## 手表 App 能做什么

按 [OpenAI 支持页](https://help.openai.com/en/articles/20001746-using-your-dot-on-apple-watch)的说明，只有三类操作：

- **看消息**：读取你的 dot 发来的消息；
- **回消息**：打字或口述回复；
- **语音通话**：在 App 里直接给 dot 打语音电话。

在支持的表盘上，你可以添加*复杂功能*（表盘角落的小快捷入口）：点一下打开与 dot 的对话、直接开始听写，或者直接发起语音通话。添加方式和 watchOS 其它快捷入口一样：长按表盘 → 编辑 → 滑到「复杂功能」屏 → 选一个位置 → 选 ChatGPT 的快捷方式。如果找不到复杂功能屏，换一个表盘试试。

FAQ 里还有两个容易踩的细节：

- **dot 的电话号码只能收文字消息**，语音通话必须在 App 里发起、走网络。
- **不需要蜂窝版手表**。在 iPhone 上批准登录后，手表连 Wi-Fi（或蜂窝网络）就能脱离 iPhone 使用。但通知仍然是从 iPhone 镜像过来的：配对的 iPhone 必须在线；iPhone 锁屏或休眠、手表已解锁时，通知才会落在手表上。

## 谁能用，谁用不了

条件不多，但卡得很死：

| 条件 | 要求 |
|---|---|
| 年龄 | 18 岁及以上 |
| 套餐 | ChatGPT Plus / Pro / Business，且账号有 dots 权限（所在地区支持） |
| 硬件 | **watchOS 26 或更高**的 Apple Watch，配对的 iPhone 装最新版 ChatGPT |
| 账号状态 | 已经创建好一个 dot |

App 是随 iPhone 版 ChatGPT 一起带过去的，所以没资格的时候手表上也可能看到图标，但登不进去。首发**不支持** ChatGPT Enterprise、Edu、Healthcare 工作区，也不支持任何强制 SSO 的工作区；开启了**高级账号安全（Advanced Account Security）**的账号也无法在手表上登录，普通多因素认证（MFA）没问题。

有意思的是，Enterprise 在 dot 本身上其实已经开放了——[dot 入门指南](https://help.openai.com/en/articles/20001530-getting-started-with-your-dot)现在写的是 Enterprise、Edu、Healthcare 工作区「普遍可用」，但手表 App 暂时把这几类排除在外。

## 怎么装

1. 在 iPhone 的 **Watch** App 里进入 **我的手表 → App**，在「可安装的 App」里找到 ChatGPT，点 **安装**。
2. 打开 iPhone 上的 ChatGPT，批准登录请求。
3. 手表提示选择工作区时，选 dot 所在的那个。
4. 如果手表提示要设置 dot，先在 iPhone 上完成（**Dot** 标签页，或侧栏里的 **Dots**），再回手表点 **重试**。

以后要换工作区：在手表 App 主屏长按 → 退出登录 → 重新登录并选择工作区，iPhone 端不受影响。

![Apple Watch Ultra 展示架上的天气表盘](../../../assets/images/blog/dots-apple-watch-2.jpg)

*Apple Watch Ultra（Wikimedia Commons，CC BY-SA 4.0，摄影 Pangalau）。这是硬件实拍，不是 ChatGPT 手表 App 截图——OpenAI 目前只在帮助页里放了说明，没有公开 App 界面图。*

## 顺便说清 dots 是什么

[dots](https://openai.com/index/bringing-dots-to-more-people-in-chatgpt/) 是 ChatGPT 里的主动型助手，能在对话之间持续推进任务：给它一个目标，它能用自己的「电脑」和你接入的 App 去查资料、做内容、把事办完。它从 ChatGPT 的记忆起步，有自己独立的已保存记忆（可以删），你也可以随时暂停它。

12 月 2 日的公告把 dots 推到了全球 Plus（含欧洲经济区、英国、瑞士）、Pro、Business Standard 和 Business Premium，并在 Enterprise 上默认开启。除了 ChatGPT 和 Slack，你还能在 ChatGPT 或 Apple CarPlay 里给 dot 打电话；符合条件的 Pro 用户可以通过 iMessage 或 RCS 给它发短信。它自己的邮箱地址「即将上线」。

价格方面，dots 包含在 Plus 里；OpenAI 说目前*临时*提高了 dot 每天能干多少活的额度，以后可能下调，碰到上限后还能继续聊天，但不能再开新任务。dot 自己干的活不占用 ChatGPT 与 Codex 共享额度，但它转交给 ChatGPT Work 或 Codex 的任务要算。Enterprise 版在 2027 年 1 月 13 日前免费，1 月 14 日起开始计费。

## 一句话总结

Apple Watch App 更像是 OpenAI 给 dots 铺的路：一个常驻代理，从 ChatGPT、Slack、CarPlay、iMessage 一路跟到你手腕上——而不是在手表上用 ChatGPT 的入口。免费套餐用户、开了 SSO 的 Enterprise 工作区，目前都还用不上。

## 参考来源

- OpenAI Help Center，[Using your dot on Apple Watch](https://help.openai.com/en/articles/20001746-using-your-dot-on-apple-watch)（2026-12-18 更新）
- OpenAI Help Center，[Getting started with your dot](https://help.openai.com/en/articles/20001530-getting-started-with-your-dot)（2026-12-18 更新）
- OpenAI Help Center，[Understanding ChatGPT and Codex shared usage limits](https://help.openai.com/en/articles/20001625-understanding-chatgpt-and-codex-shared-usage-limits)（2026-12-18 更新）
- OpenAI，[Bringing dots to more people in ChatGPT](https://openai.com/index/bringing-dots-to-more-people-in-chatgpt/)（2026 年 12 月 2 日）
- ChatGPT 更新日志，[help.openai.com](https://help.openai.com/en/articles/6825453-chatgpt-release-notes)（手表 App 条目日期为 2026 年 12 月 17 日）
- Apple Watch Ultra 图片：Wikimedia Commons，「Apple Watch Ultra 2.jpg」，CC BY-SA 4.0，Pangalau
