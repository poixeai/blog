---
title: "删掉 Umber Finch 之后，Claude Desktop 里还剩 Sift 和 Glistening Summit 两项设备检查"
pubDatetime: 2026-12-30T10:55:00Z
modDatetime: 2026-12-30T10:55:00Z
description: "Anthropic 的 20.3155.2 移除了 Umber Finch，但 12 月 30 日有人拆包发现里面还有 Sift 的脚本地址 s-cdn.anthropic.com，以及自家第二项检查 Glistening Summit。它们各自读什么、Anthropic 哪些页面写了 Sift、77 个字段的测试结果，以及只用 API 的人要不要管。"
tags: [anthropic, claude-desktop, privacy, security]
draft: false
ogImage: "../../../assets/images/blog/claude-desktop-sift-glistening-summit-cover.png"
---

![Anthropic 信任中心的子处理者列表，搜索 Sift：Fraud and abuse detection，适用除 Claude for Government 之外的全部产品，美国](../../../assets/images/blog/claude-desktop-sift-glistening-summit-cover.png)

*2026-12-30 在 Anthropic 公开的子处理者列表里搜 "Sift" 的结果。来源：trust.anthropic.com。*

12 月 29 日，Anthropic 在帮助中心发了一篇关于 Claude Desktop 里防欺诈测试的说明：测试从 12 月 15 日跑到 27 日，覆盖不到 10% 的 Free、Pro、Max、Ultra 账号，代码已在 **20.3155.2** 里移除。[我们当天写过那篇说明](https://poixeai.github.io/blog/posts/zh/claude-desktop-fraud-test-statement/)。

一天之后，两家拆了安装包的媒体发现，这个"已经修好"的版本里还有另外两项设备检查：第三方 Sift 的指纹脚本，和 Anthropic 自己的 **Glistening Summit**。两项都不是新东西，那篇帮助中心里也一个字没提。

## 同一个版本里的三项检查

| 检查 | 谁写的 | 20.3155.2 里 | 什么时候开始出现 |
|---|---|---|---|
| Umber Finch | Anthropic | 已移除 | 12 月 15 日（测试到 12 月 27 日） |
| Sift | Sift | 设置里仍有脚本地址和 key；10 月审计时大多数启动都会加载 | 10 月 29 日 |
| Glistening Summit | Anthropic | 代码在；决定是否运行的函数恒返回否 | 12 月 1 日 |

MACCUS 打开了 20.3155.2 的 Linux 与 Windows 安装包，在设置里找到这一行 `siftCdnHost:"s-cdn.anthropic.com"`，还有一个叫 `sift_browser_script_kill_switch` 的远程开关。Mac 那边，Objective-See 的 Patrick Wardle 确认 Umber Finch 本身已经没了。

Sulat 的 JP Caparas 把脚本从那个地址下载下来，在一个空白页面里跑：没有登录 Claude 账号，所有对外请求都拦掉。脚本一次想发 **77 个字段**——屏幕尺寸、时区、显卡、内存，还有画一张测试图、算一段测试声音得到的编码。它还会检查是否在无痕窗口、有没有装广告拦截。他没有在代码里找到读键盘、鼠标、麦克风或摄像头的东西。

## 10 月那次审计看到了什么

合规公司 Kaamel 在 10 月 11 日到 20 日测了 Mac 版（版本号 2.31226.1），用 VPN 分别假装在美国、德国、日本。三地脚本都跑了：大多数启动都会加载，而且是在任何人登录之前；在 Kaamel 的 Free 和 Team 账号上，脚本把账号 ID 也发了出去——连测试者特意在 App 的"Your privacy choices"里选择退出的那一次也照发。这点之所以重要，是因为 Anthropic 说 12 月那次测试从没碰过 Team 与 Enterprise 账号。

![Sift 开发者文档《Device Fingerprinting API Guide》的 Overview 页](../../../assets/images/blog/claude-desktop-sift-glistening-summit-2.png)

*Sift 自己的开发者文档：给设备打指纹，并能在它的客户网络里标记同一台设备。来源：developers.sift.com。*

这个地址还藏着归属：按 MACCUS 的说法，`s-cdn.anthropic.com` 是一个指向 `b-0.hexagon-cdn.com` 的别名，所以看 App 流量的人只会看到 Anthropic 的名字，在拦截列表里加上 Sift 也拦不住它。

## Anthropic 自己的页面怎么写的

Sift 只在一个地方写了。在 Anthropic 公开的子处理者列表里搜它（上图，12 月 30 日查），那一行是：**Sift — Fraud and abuse detection — Products: All products except Claude for Government — United States**。按字面理解，Team 和 Enterprise 也包括在内。

另外两个页面都没有提名字。Cookie 表里 `__ssid` 的用途写着"Security"，域名 `.anthropic.com, .claude.ai`，有效期 13 个月，归在"无法拒绝"的必要 Cookie 里——没说是 Sift 的。（同一张表还有 `anthropic-device-id`，10 个月。）隐私政策只说会和帮助防欺诈的服务商共享数据，不点名。12 月 29 日那篇帮助中心文章里既没有 "Sift" 也没有 "Glistening Summit"——这是直接查的线上页面。

## Glistening Summit 是什么

Glistening Summit 是 Anthropic 自己的代码，放在 App 内置的网页里。文件里有一句说明叫它 "Anti-fraud control for claude.ai sign-in"，还提醒说公开写这些检查 "works as a fraud evasion guide"。它被写成读取 23 项浏览器与设备信息（包括显卡），默认大约每天往 Umber Finch 用过的那个地址报一次。在 20.3155.1 和 20.3155.2 随包发布的副本里，决定是否运行的那个函数恒返回否。claude.ai 网页上那份副本跑不跑，还没有人公开验证过。

有人在 X 上贴了自己的 macOS 日志：Claude Desktop 20.10192.1 里，在他提交提示词前 6 秒，有 78 个参数发往 `s-cdn.anthropic.com`；12 月 18 日到 30 日之间有 11 次成功请求，账号与会话 ID 在变，而音频指纹和 GPU 指纹 11 次完全一样。这组数字没有被第三方复现；他也说自己查了 OpenAI Codex 和 Sentinel，有遥测、有读设备信息，但没看到同等的音频或 GPU 指纹。

## 能做什么

- **还是该更新**。20.3155.2 移除了 Umber Finch，但没移除 Sift。
- **改 Cookie 设置没用**。`__ssid` 被列成必要 Cookie，"cannot be refused"。
- **可以要一份自己的数据**，按 Anthropic 隐私政策里的流程提。
- **管公司电脑的人**，把 Sift 记进你的清单里：供应商列表写的是除 Claude for Government 外的全部产品。

防欺诈本身很常见——Stripe 的结账页也读设备信号；英国监管机构举的例子里几乎就是这个场景：给设备打指纹，把信息发给外部安全公司，通常要同意，防欺诈是例外之一。目前没有哪个数据保护机构对 Anthropic 这两项检查下过结论，谁要说这已经是坐实的 GDPR 违规，都跑在证据前面。

## 只用 Claude API 的人

你的 key 和请求都不受影响。Anthropic 说 12 月那次测试从没在 API 账号或终端里的 Claude Code 上跑过，而 Sift 脚本在桌面 App 里。如果你是通过 [Poixe AI](https://poixe.com/pricing) 这类中转调 Claude——12 月 30 日站上 188 个模型 ID，Claude 系列在内，按官方价 0.8 折、$5 起充——那这次说的是客户端的事，跟 API 这条链路无关。

## 参考来源

- Anthropic，Removing a fraud prevention test from Claude（2026-12-29）：https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude
- Anthropic Trust Center，Subprocessors（2026-12-30 查询，按 Sift 过滤）：https://trust.anthropic.com/subprocessors
- Anthropic，What cookies does Anthropic use?（2026-12-30 查询）：https://privacy.claude.com/en/articles/10023541-what-cookies-does-anthropic-use
- Anthropic，Privacy Policy（2026-12-10）：https://www.anthropic.com/legal/privacy
- MACCUS，Claude Desktop dropped its hidden scanner but kept two device checks（2026-12-30）：https://maccus.fr/en/claude-desktop-sift-glistening-summit/
- Sulat AI + Tech News，Claude Desktop's other two device checks: Sift explained（2026-12-30）：https://news.sulat.com/2026/12/30/claude-desktop-sift/
- Kaamel，Claude Desktop privacy audit（2026-10-30）：https://www.kaamel.com/blog/en-claude-desktop-privacy-audit
- Objective-See，Umber Finch（2026-12-28）：https://objective-see.org/blog/blog_0x8B.html
- Sift，Device Fingerprinting API Guide：https://developers.sift.com/tutorials/device-fingerprinting-api
- X 帖 @kimmonismus（2026-12-30）：https://x.com/kimmonismus/status/2138187152961703945
