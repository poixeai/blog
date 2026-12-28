---
title: "Claude 桌面版的 umber-finch 设备检查：153 次本地查询、136 个字段，Anthropic 说是在抓账号农场"
pubDatetime: 2026-12-28T04:35:00Z
modDatetime: 2026-12-28T04:35:00Z
description: "LiteLoaderCC 一份 12 月 25 日的报告拆解了 Claude 桌面版里的 umber-finch 设备检查：只在 1p 登录模式触发，受远程开关和合规条件限制，离线运行执行了 153 次本地查询，生成 136 个字段的报告。Anthropic 的 Addy Osmani 回应说这是针对部分账号测试、用来抓账号农场和转卖访问，不读取聊天，测试已关闭。"
tags: [anthropic, claude, 隐私, 安全]
draft: false
ogImage: "../../../assets/images/blog/claude-desktop-umber-finch-device-check-cover.png"
---

![一次抓到的服务端响应点名了 26 项检查；另一次离线运行执行了 153 次本地查询，生成 136 个报告字段](../../../assets/images/blog/claude-desktop-umber-finch-device-check-cover.png)

*LiteLoaderCC 给 Windows 20.3155.1 做的结果卡片：抓到的服务端响应点名 26 项检查，解密后的组件在离线运行里做了 153 次本地系统查询，生成 136 个报告字段。来源：LiteLoaderCC 仓库（MIT 许可）。*

12 月 27 日凌晨，一个叫 @WildVariable01 的 X 账号贴出了一份 128 项的清单，说 Claude 桌面版会从 Windows 机器上采集这些信息。我们 12 月 28 日查看时，这条帖子有 7,627 个赞、1,124 次转帖、121 万浏览、4,636 个收藏。清单的内容和 **LiteLoaderCC** 公开的分析报告能对上：这是 Claude 桌面版的一个开源插件加载器（GitHub 上 1,243 star、165 fork，仓库 12 月 23 日创建）。报告写于 12 月 25 日，算是对 Windows 版 Claude 桌面端里代号 **umber-finch** 的设备检查的完整拆解。

16 个小时后——12 月 27 日 19:55 UTC，也就是北京时间 12 月 28 日 03:55——X 简介写着在 Anthropic 做 Claude Code 的 Addy Osmani 在同一串帖子里回复：

> "This was a test on some Claude Desktop accounts to help us catch account farms and people who resell access to Claude, which is against our policy. It didn't read your chats and we've turned off the test."

意思是：这是对部分 Claude 桌面账号做的测试，目的是抓账号农场和转卖访问权限的人，没有读取聊天内容，测试已经关掉。这条回复当时有 1,075 个赞、102 万浏览；Hacker News 上那条标题为 "Anthropic engineer confirms putting a trojan in Claude Desktop" 的帖子有 379 分、108 条评论。Anthropic 没有另行发布声明。

## umber-finch 是什么

按报告的说法，umber-finch 是 Claude 桌面版内置的设备检查，会向 `/api/organizations/{org}/device_check_token` 发请求，在登录前后触发。有几个细节让它不只是一份常规崩溃报告：

- **只在 1p 模式运行。** 只有第一方账号登录模式会触发，`3p` 模式不发请求；作者没有找到个人开关。
- **远程开关加合规条件。** 服务端开关 `4002574122` 得开着，账号和组织还得满足一串合规条件（没有合规标记、数据保留为默认值、没有 customer key）。
- **时间与频率。** 登录后大约 30 秒触发（OAuth 后约 45 秒），普通启动路径每个账号大约 24 小时最多一次；登录/授权路径不受这个节流限制。
- **载荷是加密的。** `resources/umber-finch.bin` 里是几个互斥的 AES-256-GCM 块：20.3155.1 版是 255,597 字节、4 块，19.39161.4 版是 191,337 字节、3 块。密钥来自服务端第一次响应里 `grant` 的前 32 字节。同一个 grant 能同时解开两个版本的第 1 块，所以不是每个版本一把钥匙。

客户端最后提交的是一段 8,291 字节的数据：P-256 ECDH 公钥、随机 IV、16 字节用途未知的校验值，以及 8,192 字节的 AES-256-CTR 密文。只有 Anthropic 能解开。

## 一次抓包加一次离线运行的数字

| 项目 | 数字 |
|---|---:|
| 抓到的服务端响应里点名的检查项 | 26 |
| Windows 外层组件实现的字段 | 约 38 |
| 解密组件离线运行时的本地系统查询 | 153 |
| 那次运行生成的报告 JSON 字段（32 布尔、30 整数、47 字符串、27 列表） | 136 |
| 加密输出的固定长度 | 8,291 字节 |
| 分析的 Windows 版本 | 19.39161.4、20.3155.1 |

那 153 次查询跑在解密出来的 wasm 模块里，通过应用的原生 addon 加载，环境是离线 harness。报告对「这能证明什么」写得很克制：harness 是以 `node.exe` 身份跑的、部分输入是占位值，而且输出长度是固定的——换一批假数据再跑一次，同样是 8,291 字节。

## 它都查些什么

报告把查询分成几类：设备标识（MachineGuid、SQM MachineId、Windows 产品 ID、安装日期、TPM 背书公钥和存储根公钥、硬件密钥）；硬件与固件（CPU 拓扑、显卡驱动、磁盘型号、主板、BIOS、ACPI/SMBIOS 表、显示器）；系统安全状态（Secure Boot、TPM、BitLocker、Defender 状态、代码完整性策略、许可、开发者模式、第三方安全软件）；虚拟机和云主机特征（VMware、VirtualBox、QEMU、Parallels、Xen、AWS、GCE、Azure）；进程状态（启动参数、已加载 DLL、调试状态，以及 frida、MinHook、EasyHook、Detours、Sandboxie、proxychains、Proxifier、faketime 这类注入和 Hook 工具的特征表）。

网络部分有两个细节值得看两遍。报告里的 `clash` 标签来自监听端口，不是进程名：代码读 TCP 连接表，匹配 7890 端口；作者测试机上是另一款代理占着 7890，照样被标成了 `clash`。`sing_box` 标签的来源没查清。检查 hosts 文件时只看有没有改写 Anthropic、Claude、Cloudflare、Sentry、Datadog、Statsig、Stripe 这几个域名。

## 报告没有发现什么

那次运行的 153 次查询里，没有读取聊天内容、文件或输入文字的调用；键鼠信息只在外层以「5 秒内次数」的形式出现。作者也列了还没解决的问题：153 次查询和 136 个字段的完整对应关系、部分单字母原生命令的含义、服务端把报告存多久，以及 macOS 是否走同一条路径——这次只跑了 Windows 分支。

仓库里还有一节单独讲 Claude Code 命令行版（对 2.1.308 版做静态分析）。那一节没有发现 umber-finch 的引用，讲的是另一套用量事件：可能包含设备 ID、账号 ID、会话 ID、工作目录、Shell、Git 分支与用户名、改动文件、最近提交、远程仓库地址的哈希、订阅类型、终端、包管理器，以及自定义服务地址的域名和网关软件类型。

![GitHub 上的报告页面：中文标题「Claude 桌面端设备检查 umber-finch 全流程分析报告」，日期 2026-12-25](../../../assets/images/blog/claude-desktop-umber-finch-device-check-2.png)

*12 月 25 日的报告在 GitHub 上的页面，截图里是一页结论的开头。来源：LiteLoaderCC 仓库。*

## Anthropic 的说法

Anthropic 在那条回复里的口径很窄：针对部分账号的测试，为了识别账号农场和转卖访问，不读取聊天，测试已关闭；如果决定把它纳入滥用防护，会再说明工作方式。报告自己的定性是风控：代理、虚拟机和 Hook 工具的标签，确实对应共享账号、转卖和自动化客户端这些目标。136 个字段是否与这个目标相称，是政策问题，报告没有下结论；报告自己也写明，离线跑出来的结果不等于真实登录的 Claude 桌面版实际上报的内容。

不想用会做这类检查的桌面客户端，走 API 就没有这一层：Poixe AI 截至 2026 年 12 月 28 日列表里有 188 个模型 ID，按官方价 8.0 折、$5 起充。OpenAI 兼容入口是 `https://api.poixe.com/v1`，Claude 模型走 Anthropic Messages 入口 `https://api.poixe.com`（不带 `/v1`）。

## 参考来源

- LiteLoaderCC，《Claude 桌面端设备检查 umber-finch 全流程分析报告》，2026-12-25（Windows 19.39161.4 静态分析，20.3155.1 抓包与离线运行）：https://github.com/LiteLoaderCC/LiteloaderCC/blob/main/docs/device-check-umber-finch-conclusions.md
- LiteLoaderCC，字段参考（26 项检查、153 次查询、136 个字段、CLI 一节）：https://github.com/LiteLoaderCC/LiteloaderCC/blob/main/docs/field-reference.md
- 原帖 @WildVariable01，2026-12-27 03:32 UTC：https://x.com/WildVariable01/status/2137028909870858703
- Addy Osmani 的回复，2026-12-27 19:55 UTC：https://x.com/addyosmani/status/2137276318526148657
- Hacker News 讨论（379 分、108 条评论，2026-12-28 查看）：https://news.ycombinator.com/item?id=51080837
- GitHub 仓库信息（1,243 star、165 fork，2026-12-23 创建；2026-12-28 查询）：https://api.github.com/repos/LiteLoaderCC/LiteloaderCC
- Poixe AI `/v1/models`（188 个 ID，2026-12-28 查看）与价格页：https://api.poixe.com/v1/models · https://poixe.com/pricing
