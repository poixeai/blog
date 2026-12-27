---
title: "Antigravity 现在能从远程 Agent 直接部署上线：10 个免费 Cloud Run 应用、.cloud.run 域名和 Google 登录（2026 年 12 月）"
pubDatetime: 2026-12-27T04:26:00Z
modDatetime: 2026-12-27T04:26:00Z
description: "Antigravity 的 Remote Agents 现在可以直接把应用部署成线上可访问的网页：Google Cloud Starter Tier 最多 10 个免费 Cloud Run 应用、自带 .cloud.run 子域名、Firestore 和 Google 登录，不用绑卡。谁能用、怎么开、官方文档里的 7 个坑。"
tags: [antigravity, google, cloud-run, deploy, vibecoding]
draft: false
ogImage: "../../../assets/images/blog/antigravity-deploy-apps-cloud-run-cover.png"
---

![Google Antigravity 文档「Deploy and host apps」页，正文写着最多 10 个免费线上应用](../../../assets/images/blog/antigravity-deploy-apps-cloud-run-cover.png)

*Google Antigravity 文档的「Deploy and host apps」页：Antigravity Apps 直接从 Remote Agents 发布网页、站点和 API，最多 10 个免费线上应用。截图：antigravity.google/docs/apps，2026-12-27。*

**2026 年 12 月 26 日**，Google DeepMind 的 Antigravity 工程师 Varun Mohan 在 X 上发了一条消息：「**所有 Antigravity 用户现在都可以直接从跑在 Google Cloud 上的远程 agent 部署自己的应用**」，还说会在这个帖子里给做得好的应用发点节日小礼物。两天前，Antigravity 官方博客已经用一篇「做个节日壁炉」的教程提前演示了这件事，文档里也多了一整页 **Deploy and host apps**。

说白一点：编程 agent 不再只停在对话窗口里的预览。它能直接给你一个公开的 HTTPS 链接，背后带数据库和登录，全程不用打开一次 Google Cloud 控制台。

## 它到底帮你建了什么

在 Remote Agents 会话里让它「构建并部署」，它会自己把整套东西配好：

- **托管**：Google Cloud Run，外加一个 `<名字>.cloud.run` 的 HTTPS 地址
- **数据库**：Cloud Firestore（默认按登录用户隔离的 scoped 规则，也可以要公开读），或者走 Firebase SQL Connect 的 PostgreSQL（Cloud SQL）
- **Google 登录**：Firebase Auth，自动和 Cloud Run 的地址对上

所有操作都在对话里完成。有 Apps 侧边栏的地方（Antigravity App 的 Remote 会话和 antigravity.google.com），可以在右侧面板切换项目、改 `.cloud.run` 地址、看配额或跳去控制台；手机和 CLI 上就直接跟 agent 说。

## 「所有用户」和文档写的有点不一样

这里有个细节值得先说。推文写的是*所有* Antigravity 用户，但文档页和 12 月 24 日那篇博客都写的是：Antigravity Apps 面向 **Google AI Pro 或 Google AI Ultra 的个人 Google 账号** —— Free 不行，AI Plus 不行，工作或学校账号也不行。Google 在 12 月 22 日的 v2.43.0 里刚刚把 *Remote Agents* 本身开放给了所有个人套餐，两件事很容易混：免费套餐也能开远程会话，但部署到免费 Starter Tier 时仍然会检查 Pro / Ultra。账号不符合条件的话，退路是接一个自己开了结算的 Google Cloud 项目。

![Varun Mohan 2026 年 12 月 26 日的 X 帖文：所有 Antigravity 用户都能直接从 Google Cloud 上的远程 agent 部署应用](../../../assets/images/blog/antigravity-deploy-apps-cloud-run-2.jpg)

*12 月 26 日 Varun Mohan（@_mohansolo）的公告。截图：X，2026-12-27。*

| | 免费 Starter Tier | 标准计费 Cloud 项目 |
|---|---|---|
| 线上应用（Cloud Run 服务） | 每个 Starter Tier 项目最多 **10** 个，与 Google AI Studio 等 Google 工具共用 | 标准 Cloud Run 配额 |
| 要不要绑卡 | **不用** | 要 |
| 地址 | HTTPS + 自定义 `.cloud.run` 子域名 | 同样，另外支持第三方自定义域名 |
| 伸缩 | 单一区域、缩到 0、每服务**最多 1 个实例**、无启动 CPU 加速、只能上传预构建产物（`--no-build`） | 多区域、完整自动伸缩、自定义 CPU/内存、服务端构建镜像 |
| 后端服务 | Cloud Firestore、Firebase Auth、Firebase SQL Connect（PostgreSQL） | 所有 Google Cloud API |

Starter Tier 项目可以直接在对话里（或侧边栏的 **Upgrade** 按钮）升级、接上计费，不用重新部署。

## 怎么开始

1. 开一个 **Remote Agents** 会话：Antigravity App 里把运行时从 **This Computer** 切到 **Remote**，CLI 跑 `agy --remote-agent`，或者直接用 antigravity.google.com / Antigravity Mobile。
2. 让它构建并部署——官方给了几个示例提示词可以直接抄：陶艺工作室预约页、报价单生成器、客户反馈看板、拼团旅行计划、轨道弹弓小游戏。
3. 它要你连 Google Cloud 时，用**和 Antigravity 登录时同一个个人 Google 账号**授权。CLI 里是 `/plugin` → 登录 **Google Cloud: Antigravity Apps**。
4. 接受条款、确认项目，打开返回的 HTTPS 地址。

注意部署只在 Remote Agents 里能用，本地会话不行。本地已经写好的应用，先推到 GitHub 仓库（或把文件当 Resource 传上去），再在远程会话里部署。

## 文档里挑出来的 7 个坑

1. **`.cloud.run` 名字挑得厉害。** 6–63 个小写字母、数字或连字符，首尾必须是字母或数字，全局唯一；`admin`、`api`、`auth`、`cloud`、`gcp`、`google`、`www` 这些词不能用，`staging`、`production`、`preview` 这类整段子域名也不行。改完地址大约 8–10 秒生效。
2. **换域名不会自动改登录配置。** 在侧边栏映射或改名 `.cloud.run` 之后，Firebase Auth 不会跟着变：让 agent 去授权新域名，最多等 1 分钟。
3. **Starter Tier 是上传预构建产物。** 走的是 `--no-build`，所以 `.gcloudignore` 里别把 `node_modules/` 或构建输出目录排掉，否则部署起来起不来。
4. **端口和运行时。** 程序必须监听 `0.0.0.0:${PORT:-8080}`。支持 Node.js `nodejs24` / `nodejs22`、Python `python314` / `python313`、Go `go126`（预编译二进制用 `osonly24`）。
5. **接了计费也不会自动解除 Firestore 每日配额。** 要去 Firebase 控制台升级数据库才行。
6. **在控制台删服务，域名还在。** `.cloud.run` 映射得另外删，最省事是让 agent 一起删掉。
7. **工作账号和学校账号不支持。** Starter Tier 要个人账号；Workspace 的托管远程 agent 默认关闭，要管理员打开。

两个小补充：Starter Tier 不够用时可以原地升级，但第三方域名、自定义 CPU/内存和多区域都要计费项目才有；想下线应用也只是在对话里说一句「删掉服务和它的域名」。

## 如果你只是要用模型

Antigravity 的远程会话和应用部署都算在 Google 套餐的额度里——在 Settings → Models → API Keys 里填的个人 API Key 只覆盖本地会话，远程会话不走它。如果你真正需要的是按 Token 调模型，[Poixe AI](https://poixe.com/pricing) 提供 OpenAI 兼容入口 `https://api.poixe.com/v1`（Anthropic Messages 是 `https://api.poixe.com`，不带 `/v1`）。2026 年 12 月 26 日接口列出 **188 个模型 ID**，按官方价 **8 折**计费，**$5** 起充，Gemini、Claude、GPT 和开源权重模型一把 Key 全都能调。

## 参考来源

- [Google Antigravity 文档 — Deploy and host apps](https://antigravity.google/docs/apps/)（2026-12-27 核对）
- [Antigravity 博客 — Build a holiday virtual fireplace with Antigravity Apps](https://antigravity.google/blog/holiday-virtual-fireplace-with-antigravity-apps/)（2026-12-24）
- [Antigravity Changelog](https://antigravity.google/changelog)（v2.43.0，2026-12-22：Remote Agents 开放给所有个人套餐）
- [Varun Mohan 的 X 帖文，2026-12-26](https://x.com/_mohansolo/status/2136898716070227969)
- [Poixe AI 价格页](https://poixe.com/pricing) 与 `https://api.poixe.com/v1/models`（2026-12-26 核对）
