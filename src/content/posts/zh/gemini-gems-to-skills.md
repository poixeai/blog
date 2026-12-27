---
title: "Gemini Gems 变成 Skills 了：迁移时间线、把 Gem 手动迁成 Skill 的步骤与 SKILL.md 格式（2026）"
pubDatetime: 2026-12-27T12:15:00Z
modDatetime: 2026-12-27T12:15:00Z
description: "Google 在 2026 年 12 月 17 日下掉 Gemini Gems，换成 Skills。完整时间线、历史 Gem 去哪了、手动重建的五步、100 MB / 100 个上限与 SKILL.md 目录规则，以及与 Claude Code、Codex CLI 共通的技能格式。"
tags: [gemini, google, skills, product-update]
draft: false
ogImage: "../../../assets/images/blog/gemini-gems-to-skills-cover.png"
---

![Google Gemini Apps 帮助中心：About the transition from Gems to skills](../../../assets/images/blog/gemini-gems-to-skills-cover.png)

*Google Gemini Apps 帮助中心的 Gems→skills 迁移说明页，2026-12-27 截图。*

Gems 没了。对 18 岁以上的个人 Google 账号，Gems 在 **2026 年 11 月 17 日**变成只读，**12 月 17 日**从 Gemini Apps 里彻底移除——也就是十天前。旧的 Gem 如果没手动删，Google 说会自动转成 **Skill**。但这件事真正有意思的地方不是改名：一个 Skill 就是一个带 `SKILL.md` 的文件夹，和 Claude Code、Codex CLI 以及越来越多 agent 工具用的是同一套布局。帮助中心现在对「能不能把我在别的平台做的 skill 拿来用」直接回答「可以」。

## 时间线（按 Google 官方页）

| 时间 | 发生什么 |
|---|---|
| 2026 年 11 月 | 个人 Google 账号（18+）开始从 Gems 迁到 skills |
| 2026 年 11 月 17 日 | Gems 变只读：还能看见，但不能用、不能改、不能新建 |
| 2026 年 12 月 17 日 | Gems 从 Gemini Apps 移除，Gem 和里面的文件都不再可取 |
| 2027 年 3 月 | Workspace 商业、企业、非营利账号 |
| 2027 年 6 月 | Workspace 教育账号 |
| 未定 | 18 岁以下的个人账号（「稍后另行通知」） |

同一段说明还写了：Opal（Google 的 mini app 实验）和 Gems by Google Labs 会在 11 月同一时间下线。The Verge 和 9to5Google 当时都报道了 11 月 17 日的只读步骤，Wired 12 月 26 日发了 Skills 上手稿。

## Skill 到底是什么

Google 的定义是「可复用的自定义指令」：一个名字、一段描述、一块指令，可选再挂文件。和 Gems 相比有三处变化：

- **随处可调**：在任意 Gemini 对话里敲 `/`（Google 说 `@` 也快来了）加 skill 名，不用再开独立的 Gems 管理器。
- **自动触发**：Gemini 判断当前请求相关时会自动加载，比如头脑风暴时自动挂上「点子生成器」skill。
- **可叠加**：一次对话能组合多个 skill，skill 里还能引用别的 skill。

18 岁以上、个人 Google 账号都能用，付费免费不限，覆盖 Gemini 手机 App、Mac App 和 `gemini.google.com`。注意 Keep Activity 关着时 skill 仍能用，但 Connected Apps 不可用，也就是拿不到 Calendar 和 Drive。

也有东西没搬过来。FAQ 列了目前**不支持**的函数：Create video、Create music、Canvas、Deep research、Guided learning，并说 Gems 里的大部分默认工具暂时不可用；Connected Apps 是能用的。

## 手动把 Gem 迁成 Skill 的五步

Google 会自动转换，但自己动手是唯一能确认结果的办法。官方步骤有个别扭的地方——知识文件得绕一圈 zip：

1. 打开 `gemini.google.com` 里的 Gem，点编辑，把「Knowledge」里的每个文件都下载下来。
2. 新建一个和 skill 同名的文件夹，**全小写、用连字符**（如 `sample-skill-name`），把文件放进去。
3. 建 skill：侧栏 → Customize → Skills → Create → Create manually，把旧 Gem 的名称、描述、指令复制过来。
4. 传文件：在 Skills 页点开该 skill 的 **More options → Download**，得到一个含 `SKILL.md` 的 `.zip`。把这个文件放进你的文件夹，再 **More options → Replace skill** 上传整个文件夹——文件夹名必须和 skill 名一致。

不绕这一步、直接逐个上传文件也行（上传框支持 images、files，也支持 Google Drive、Google Photos、Notebooks 来源）。

## 上传规则，读起来像一份规范

![Gemini Apps 帮助中心：Create & manage skills for Gemini Apps](../../../assets/images/blog/gemini-gems-to-skills-2.png)

*当前的「Create & manage skills」页，2026-12-27 截图。SKILL.md 命名与大小规则都在这页。*

| 规则 | 值 |
|---|---|
| 必需文件 | 根目录下的 `SKILL.md` |
| skill 命名 | 小写、连字符分隔（`my-new-skill`） |
| 可上传形态 | 单个 `SKILL.md`、一个文件夹，或主文件夹里含 `SKILL.md` 的 `.zip` |
| 总大小 | 单个 skill 所有文件 100 MB 以内 |
| 数量 | 能建多少建多少，但同时**最多 100 个激活**，满了就停一个再开新的 |
| 脚本 | 不能对外部网站发起请求 |
| 不支持 | `.ts`、`.tsx`、`.jsx`、`.cs`、`.kt`、`.php`、`.r`、`.rb`、`.scala`、`.swift`、`.sql`、旧版 `.doc/.xls/.ppt`、音频、视频、压缩包 |
| 坑 | `.DS_Store`、`.pyc` 这类隐藏二进制文件会让上传失败 |

自动迁移时同样受 100 MB 约束：Gem 超了，Google 会「自动删掉最大的文件直到降到限制以内」。不支持的文件类型——GitHub 文件、音频、视频、旧版 Office、压缩包——根本不会带过去，所以帮助页建议你把旧 Gem 和新 skill 并排对比，缺的自己重新下。

## 两个细节：帮助中心已经走到了媒体报道前面

Wired 12 月 26 日的稿子说目前还不能把 Skills 分享给别人、也不能从 Google Drive 或 Gemini Notebook 加文件。但帮助中心（12 月 27 日抓取）已经写了这两件事：

- **Share skill**：会在 Google Drive 建一份副本再分享，权限分 Viewer（使用）和 Editor（改指令和文件、继续转分享）。暂时只在网页版可用，挂了 Notebook 的 skill 暂时不能分享。
- **Drive / Photos / Notebooks**：就是「给 skill 加文件」时的上传来源之一。

迁移 FAQ 里还留着「未来几周内补齐」的说法，说明不同账号的灰度节奏不一样。你的界面里没有 Share 按钮，属于灰度没到，不是功能没做。

## 想通过 API 用同一套指令怎么办

Skill 是住在 Gemini App 里的，官方没有「调用某个 skill」的接口。但它本身就是纯文本——下载下来的 `SKILL.md` 就是那段指令块，直接塞进 `system` 消息即可，因此可以搬到任何 Gemini 端点。在 Poixe AI 上，`GET https://api.poixe.com/v1/models` 于 2026-12-27 列出 188 个模型 ID，Gemini 既可以用 OpenAI 兼容方式走 `https://api.poixe.com/v1/chat/completions`，也可以走原生 `https://api.poixe.com/v1beta/models/<id>:generateContent` 配 `x-goog-api-key`。Poixe 按官方价 8 折计费，所以一份每轮烧 5,000 token 指令的 skill，token 单价和别人一样——而 Gemini 的隐式缓存有 4,096 token 门槛，每轮指令是不是「白付钱」要先看这个，我们的实测在[这里](/blog/zh/gemini-prompt-caching-poixe/)。

## 参考来源

- Gemini Apps 帮助中心，About the transition from Gems to skills：https://support.google.com/gemini/answer/18560919（2026-12-27 抓取）
- Gemini Apps 帮助中心，Create & manage skills for Gemini Apps：https://support.google.com/gemini/answer/17094296（2026-12-27 抓取）
- Gemini Apps 帮助中心，Write effective skills for Gemini Apps：https://support.google.com/gemini/answer/17102773
- Wired，Google Gemini AI Gems Are Becoming Skills—and They're Free for Everyone to Use，2026-12-26：https://www.wired.com/story/google-gemini-ai-gems-are-becoming-skills-and-theyre-free-for-everyone-to-use/
- 9to5Google，Google details Gems to skills migration, including free access，2026-09-30：https://9to5google.com/2026/09/30/gemini-skills-free/
- The Verge，Gemini Gems are retiring today：https://www.theverge.com/ai-artificial-intelligence/1035202/gemini-gems-are-retiring-today
- Poixe AI 模型列表与价格：https://api.poixe.com/v1/models（2026-12-27 查询）、https://poixe.com/pricing
